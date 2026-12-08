#!/usr/bin/env bash
# Build the isolated eval image for Agent Skills Foundation (VISION §3, §4.1).
set -euo pipefail
if [[ $# != 3 ]]; then
  printf 'Usage: bash %s <native-codex-bin-dir> <pinned-validator-python> <image-tag>\n' "$0" >&2
  exit 64
fi
native=$1 validator=$2 image=$3
[[ $("$native/codex" --version) == 'codex-cli 0.173.0' && -x $native/codex-code-mode-host ]]
context=$(mktemp -d)
trap 'rm -rf -- "$context"' EXIT
install -m 755 "$native/codex" "$native/codex-code-mode-host" "$context/"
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
for name in ('skills_ref', 'click', 'strictyaml', 'dateutil', 'six'):
    spec = util.find_spec(name)
    path = Path(spec.origin)
    if spec.submodule_search_locations:
        copytree(path.parent, out/name, ignore=ignore_patterns('__pycache__'))
    else:
        copyfile(path, out/path.name)
metadata_dir = out/'skills_ref-0.1.0.dist-info'
metadata_dir.mkdir()
(metadata_dir/'METADATA').write_text(distribution.read_text('METADATA'))
PY
printf '%s\n' '#!/bin/sh' 'export PYTHONPATH=/opt/skills-ref' 'exec /usr/bin/python3 -m skills_ref.cli "$@"' > "$context/skills-ref"
chmod 755 "$context/skills-ref"
docker build --pull=false -t "$image" -f - "$context" <<'DOCKERFILE'
FROM ubuntu:latest
RUN apt-get update && apt-get install -y --no-install-recommends bubblewrap ca-certificates curl git python3 ripgrep && rm -rf /var/lib/apt/lists/*
COPY codex codex-code-mode-host skills-ref /usr/local/bin/
COPY validator /opt/skills-ref/
DOCKERFILE
docker run --rm --network none --entrypoint /usr/local/bin/skills-ref "$image" --version
docker image inspect "$image" --format '{{.Id}}'
