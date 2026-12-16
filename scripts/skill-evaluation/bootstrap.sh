#!/usr/bin/env bash
# Prepare the isolated evaluation environment on any Linux machine with Docker: the pinned aicli release
# (scripts/skill-evaluation/aicli.pin) -> its base image -> aicli-run and aicli-tools -> the newest Codex ->
# the evaluation tool image. Idempotent: what already exists is reused. Spec: docs/openspecs/eval-docker-runner (D12).
# Writes outside the workspace: Docker images, ~/.cache/asf-eval (the aicli checkout and binaries), ~/.aicli/tools
# (Codex). Uses the network (git, Docker Hub, npm). Reads no credential. Run it only with the maintainer's consent.
# Needs: bash, docker, git, go (any 1.21+: go.mod's newer toolchain is fetched by go itself), python3, and the
# pinned skills-ref virtualenv (core/standards/skill-standard.md, "Using skills-ref").
# Exit: 0 ready; 1 a step failed; 64 usage.
set -euo pipefail
HERE="$(cd "$(dirname "$0")" && pwd)"; ROOT="$(cd "$HERE/../.." && pwd)"

usage() {
  cat <<'EOF2'
bootstrap.sh [options]
  --pin-file FILE          aicli pin (default: scripts/skill-evaluation/aicli.pin next to this script)
  --aicli-repo URL         override the repository in the pin (a private repo: its SSH URL; a local path works for tests)
  --cache DIR              where the aicli checkout and binaries go (default: ${XDG_CACHE_HOME:-~/.cache}/asf-eval)
  --validator-python PATH  python of the pinned skills-ref virtualenv (default: .tools/agentskills/skills-ref/.venv/bin/python)
  --with-eval-tools        build the separate local -browser image (Linux amd64, BuildKit, GitHub/PyPI/Google downloads)
  --update-codex           install the newest Codex even if one is already installed
  --force                  rebuild the images and the binaries even if they exist
  --dry-run                print what would be done; change nothing
Prints, at the end, the exact image name and paths to pass to smoke.sh and run-turn.sh.
EOF2
}
die_usage() { printf 'bootstrap.sh: %s\n' "$1" >&2; usage >&2; exit 64; }
die() { printf 'bootstrap.sh: %s\n' "$1" >&2; exit 1; }

pin_file="$HERE/aicli.pin" repo_override= cache="${XDG_CACHE_HOME:-$HOME/.cache}/asf-eval"
validator="$ROOT/.tools/agentskills/skills-ref/.venv/bin/python" update_codex=0 force=0 dry=0
image_args=()
while [ $# -gt 0 ]; do
  case $1 in
    -h|--help) usage; exit 0 ;;
    --update-codex) update_codex=1; shift ;;
    --with-eval-tools) image_args=(--with-eval-tools); shift ;;
    --force) force=1; shift ;;
    --dry-run) dry=1; shift ;;
    --pin-file|--aicli-repo|--cache|--validator-python)
      [ $# -ge 2 ] || die_usage "$1 needs a value"
      case $1 in --pin-file) pin_file=$2 ;; --aicli-repo) repo_override=$2 ;; --cache) cache=$2 ;; --validator-python) validator=$2 ;; esac
      shift 2 ;;
    *) die_usage "unknown argument: $1" ;;
  esac
done

pin() { sed -n "s/^$1=//p" "$pin_file" | head -n1; }
[ -r "$pin_file" ] || die_usage "pin file not readable: $pin_file"
repo=${repo_override:-$(pin repo)}; tag=$(pin tag); commit=$(pin commit)
[ -n "$repo" ] && [ -n "$tag" ] && [ -n "$commit" ] || die_usage "the pin file needs repo, tag and commit"
[[ $tag =~ ^[A-Za-z0-9._-]+$ && $tag != -* ]] || die_usage "unsafe tag in the pin file: $tag"
[[ $commit =~ ^[0-9a-f]{40}$ ]] || die_usage "commit in the pin file must be 40 hex characters"

uid=$(id -u); gid=$(id -g)
src="$cache/aicli-$tag"
base_image="aicli/base:$tag-uid$uid"
eval_image="asf-eval:aicli-$tag-uid$uid"
if (( ${#image_args[@]} )); then eval_image+=-browser; fi
tools_root=${AICLI_TOOLS_ROOT:-$HOME/.aicli/tools}

say() { printf '== %s\n' "$*"; }
run() { printf '+ %s\n' "$*"; [ "$dry" = 1 ] || "$@"; }

# ---- 0. prerequisites
missing=
for c in docker git go python3; do command -v "$c" >/dev/null 2>&1 || missing="$missing $c"; done
[ -z "$missing" ] || die "missing tools:$missing"
if [ "$dry" != 1 ]; then docker info >/dev/null 2>&1 || die "the Docker daemon is not reachable by this user"; fi
[ -x "$validator" ] || die "the pinned skills-ref python is missing: $validator (see core/standards/skill-standard.md, \"Using skills-ref\")"

say "aicli $tag ($commit) from $repo"
# ---- 1. the pinned source
if [ -d "$src/.git" ] && [ "$(git -C "$src" rev-parse HEAD 2>/dev/null)" = "$commit" ] && [ -z "$(git -C "$src" status --porcelain --untracked-files=no 2>/dev/null)" ]; then
  say "reusing the checkout at $src"
else
  [ "$dry" = 1 ] || rm -rf -- "$src"
  run mkdir -p "$cache"
  run git clone --quiet --depth 1 --branch "$tag" "$repo" "$src"
  if [ "$dry" != 1 ]; then
    got=$(git -C "$src" rev-parse HEAD)
    [ "$got" = "$commit" ] || { rm -rf -- "$src"; die "tag $tag points to $got, not the pinned $commit: the tag was moved; refusing to build it"; }
  fi
fi

# ---- 2. the base image, with this user's uid so that the agent can write the mounted workspace
if [ "$force" = 0 ] && docker image inspect "$base_image" >/dev/null 2>&1; then say "base image exists: $base_image"
else run docker build --build-arg "USER_UID=$uid" --build-arg "USER_GID=$gid" -t "$base_image" "$src/docker/base"; fi

# ---- 3. the two commands
bin="$src/bin"
if [ "$force" = 0 ] && [ -x "$bin/aicli-run" ] && [ -x "$bin/aicli-tools" ]; then say "binaries exist: $bin"
else
  run mkdir -p "$bin"
  if [ "$dry" = 1 ]; then echo "+ (cd $src && go build -trimpath -o $bin/aicli-run ./cmd/aicli-run && go build -trimpath -o $bin/aicli-tools ./cmd/aicli-tools)"
  else
    (cd "$src" && go build -trimpath -o "$bin/aicli-run" ./cmd/aicli-run && go build -trimpath -o "$bin/aicli-tools" ./cmd/aicli-tools)
  fi
fi

# ---- 4. Codex on the host (mounted read-only into every run)
if [ "$update_codex" = 0 ] && [ -r "$tools_root/codex/current" ]; then say "Codex $(tr -d '[:space:]' < "$tools_root/codex/current") is installed under $tools_root"
else run env "AICLI_TOOLS_ROOT=$tools_root" "$bin/aicli-tools" --image "$base_image" install codex; fi

# ---- 5. the evaluation tool image
# Let Docker cache the opt-in build by its actual inputs, including catalog pins.
if (( !force && !${#image_args[@]} )) && docker image inspect "$eval_image" >/dev/null 2>&1; then say "evaluation image exists: $eval_image"
else run bash "$HERE/build-image.sh" "$validator" "$eval_image" "$base_image" "${image_args[@]}"; fi

eval_tmp="$(sed -n 's/^EVAL_TMP_DIR=//p' "$HERE/lib.sh")"   # the temp folder is named once, in lib.sh
say "ready. Offline smoke test, then --live (see the guide, appendix A.2):"
cat <<EOT
  make eval-smoke IMAGE=$eval_image
  bash scripts/skill-evaluation/smoke.sh --out $eval_tmp/smoke --image $eval_image --aicli-run $bin/aicli-run --live --model <model> --effort <effort>
  bash scripts/skill-evaluation/run-turn.sh --image $eval_image --aicli-run $bin/aicli-run --tools-root $tools_root ...
  make eval-clean   # clean $eval_tmp/ and prune leftover worktrees when finished
EOT
