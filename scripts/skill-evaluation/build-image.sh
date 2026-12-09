#!/usr/bin/env bash
# Build the tool image for isolated skill evaluation runs: aicli's base image plus ripgrep, python3
# and the pinned skills-ref. Spec: docs/openspecs/eval-docker-runner (D9).
# The image holds tools only. The agent CLIs are not in it: aicli mounts the host-installed version
# (aicli-tools setup) read-only into each run. No credential is ever read or copied.
# Needs docker and bash. The base image (default aicli/base:latest) must exist: make image-base in aicli.
set -euo pipefail
if [[ $# -lt 2 || $# -gt 3 ]]; then
  printf 'Usage: bash %s <pinned-validator-python> <image-tag> [base-image]\n' "$0" >&2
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

docker build --pull=false --build-arg "BASE=$base" -t "$image" -f - "$context" <<'DOCKERFILE'
ARG BASE=aicli/base:latest
FROM ${BASE}
USER root
RUN apt-get update && apt-get install -y --no-install-recommends python3 ripgrep && rm -rf /var/lib/apt/lists/*
COPY validator /opt/skills-ref/
COPY skills-ref /usr/local/bin/skills-ref
USER agent
DOCKERFILE

# Checks inside the image, offline: the tools a case may need, and a real validation run (not only --version).
docker run --rm --network none --entrypoint bash "$image" -c 'for t in git rg python3 awk sed skills-ref; do command -v "$t" >/dev/null || { echo "missing in image: $t" >&2; exit 1; }; done'
docker run --rm --network none --entrypoint /usr/local/bin/skills-ref "$image" --version
docker run --rm --network none -v "$context/sample:/tmp/sample:ro" --entrypoint /usr/local/bin/skills-ref "$image" validate /tmp/sample
docker image inspect "$image" --format '{{.Id}}'
