#!/usr/bin/env bash
# Build an isolated eval image. The opt-in browser target is local only (VISION §5, D21/D26).
# Both targets use the same pinned validator and aicli base (eval-docker-runner D9).
# The image holds tools only. The agent CLIs are not in it: aicli mounts the host-installed version
# (aicli-tools setup) read-only into each run. No credential is ever read or copied.
# Needs docker and bash. The base image (default aicli/base:latest) must exist: make image-base in aicli.
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd)
variant=basic
if [[ ${!#} == --with-eval-tools ]]; then
  variant=browser
  set -- "${@:1:$#-1}"
fi
if [[ $# -lt 2 || $# -gt 3 || ${3:-} == --* ]]; then
  printf 'Usage: bash %s <pinned-validator-python> <image-tag> [base-image] [--with-eval-tools]\n' "$0" >&2
  exit 64
fi
validator=$1 image=$2 base=${3:-aicli/base:latest}
[[ -x $validator ]] || { printf 'not executable: %s\n' "$validator" >&2; exit 64; }
docker image inspect "$base" >/dev/null 2>&1 || { printf 'base image not found: %s (build it with make image-base in aicli)\n' "$base" >&2; exit 1; }

context=$(mktemp -d)
trap 'rm -rf -- "$context"' EXIT
mkdir "$context/validator"
"$validator" - "$context/validator" <<'PY'
from importlib import metadata, util
from pathlib import Path
from shutil import copytree, copyfile, ignore_patterns
import sys
out = Path(sys.argv[1])
distribution = metadata.distribution('skills-ref')
if distribution.version != '0.1.0':
    raise ValueError('expected skills-ref 0.1.0 from the repository-pinned virtualenv')
# skills-ref and its pure-Python dependencies, copied from the pinned virtualenv.
for name in ('skills_ref', 'click', 'strictyaml', 'dateutil', 'six'):
    spec = util.find_spec(name)
    if spec is None:
        raise ValueError(f'dependency not found in the pinned virtualenv: {name}')
    path = Path(spec.origin) if spec.origin else None
    if spec.submodule_search_locations:
        copytree(list(spec.submodule_search_locations)[0], out/name, ignore=ignore_patterns('__pycache__'))
    else:
        copyfile(path, out/path.name)
metadata_dir = out/'skills_ref-0.1.0.dist-info'
metadata_dir.mkdir()
(metadata_dir/'METADATA').write_text(distribution.read_text('METADATA'))
PY
printf '%s\n' '#!/bin/sh' 'export PYTHONPATH=/opt/skills-ref' 'exec /usr/bin/python3 -m skills_ref.cli "$@"' > "$context/skills-ref"
chmod 755 "$context/skills-ref"
mkdir "$context/sample"
printf -- '---\nname: sample\ndescription: A tiny skill used only to check that the validator runs in the image.\n---\n# Sample\n' > "$context/sample/SKILL.md"

tag_args=(-t "$image")
if [[ $variant == browser ]]; then
  [[ $(docker image inspect --format '{{.Os}}/{{.Architecture}}' "$base") == linux/amd64 ]] ||
    { echo 'The browser image needs linux/amd64 (pinned wheel and Chrome).' >&2; exit 1; }
  echo 'Local eval only: fetching pinned GitHub, PyPI and Google assets; telemetry status unknown.' >&2
  mkdir "$context/tools"
  cp "$here/image-tools.py" "$here/../tools/catalog.json" "$context/tools/"
  # Do not replace an existing tag until the candidate passes the offline probe.
  tag_args=(--iidfile "$context/image-id")
fi

docker build --pull=false --build-arg "BASE=$base" --target "$variant" "${tag_args[@]}" -f - "$context" <<'DOCKERFILE'
ARG BASE=aicli/base:latest
FROM ${BASE} AS common
COPY validator /opt/skills-ref/
COPY skills-ref /usr/local/bin/skills-ref

FROM common AS basic
USER root
RUN apt-get update && apt-get install -y --no-install-recommends python3 ripgrep && rm -rf /var/lib/apt/lists/*
USER agent

FROM common AS browser
USER root
RUN apt-get update && apt-get install -y --no-install-recommends \
    python3 unzip ca-certificates fonts-dejavu-core libasound2 libatk-bridge2.0-0 libatk1.0-0 \
    libcups2 libdbus-1-3 libgbm1 libgtk-3-0 libnspr4 libnss3 libxcomposite1 libxdamage1 \
    libxfixes3 libxkbcommon0 libxrandr2 && rm -rf /var/lib/apt/lists/*
RUN --mount=type=bind,source=tools,target=/build-tools python3 -I /build-tools/image-tools.py install
USER agent
DOCKERFILE

# Checks inside the image, offline: the tools a case may need, and a real validation run (not only --version).
tag=$image
if [[ $variant == browser ]]; then
  image=$(<"$context/image-id")
  docker run --rm --network none --cap-drop ALL --security-opt no-new-privileges --pids-limit 512 \
    -v "$context/tools:/build-tools:ro" --entrypoint python3 "$image" -I /build-tools/image-tools.py check
fi
docker run --rm --network none --entrypoint bash "$image" -c 'for t in git rg python3 awk sed skills-ref; do command -v "$t" >/dev/null || { echo "missing in image: $t" >&2; exit 1; }; done'
docker run --rm --network none --entrypoint /usr/local/bin/skills-ref "$image" --version
docker run --rm --network none -v "$context/sample:/tmp/sample:ro" --entrypoint /usr/local/bin/skills-ref "$image" validate /tmp/sample
if [[ $variant == browser ]]; then docker image tag "$image" "$tag"; fi
docker image inspect "$image" --format '{{.Id}}'
