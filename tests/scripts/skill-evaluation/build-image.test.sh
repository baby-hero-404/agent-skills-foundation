#!/usr/bin/env bash
# Tests of build-image.sh with a fake docker: usage errors, a missing base image, and the build
# context and Dockerfile of a successful run. The success path needs the pinned skills-ref
# virtualenv (core/standards/skill-standard.md, "Using skills-ref"); without it that part is skipped.
# Run: bash scripts/skill-evaluation/build-image.test.sh. Needs bash and python3.

ROOT="$(cd "$(dirname "$0")/../../.." && pwd)"; D="$ROOT/scripts/skill-evaluation"; S="$D/build-image.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }

mkdir -p "$T/bin"
# Fake docker: logs every call; "image inspect" succeeds for the base image unless NO_BASE is set;
# "build" records the Dockerfile (stdin) and the build context listing.
cat > "$T/bin/docker" <<'EOF2'
#!/usr/bin/env bash
if [[ $1 == run && $* == *image-tools.py* && ${FAIL_BROWSER:-} == 1 ]]; then exit 1; fi
echo "$*" >> "$FAKE_LOG"
case "$1 $2" in
  "image inspect")
    if [[ $* == *Architecture* ]]; then echo "${FAKE_PLATFORM:-linux/amd64}"; exit 0; fi
    case " $* " in *" --format "*) echo sha256:builtimage; exit 0 ;; esac
    [ -n "${NO_BASE:-}" ] && exit 1; exit 0 ;;
esac
if [ "$1" = build ]; then
  ctx="${@: -1}"; cat > "$FAKE_LOG.dockerfile"; ls "$ctx" > "$FAKE_LOG.context"; ls "$ctx/validator" > "$FAKE_LOG.validator"
  while (( $# )); do if [[ $1 == --iidfile ]]; then echo sha256:builtimage > "$2"; break; fi; shift; done
fi
exit 0
EOF2
chmod +x "$T/bin/docker"
export PATH="$T/bin:$PATH" FAKE_LOG="$T/log"

t "no arguments is a usage error" 'bash "$S" 2>/dev/null; [ $? -eq 64 ]'
t "too many arguments is a usage error" 'bash "$S" a b c d 2>/dev/null; [ $? -eq 64 ]'
t "a validator that is not executable is refused" 'bash "$S" /nonexistent/python asf-eval:x 2>"$T/e"; [ $? -eq 64 ] && grep -q "not executable" "$T/e"'
t "a missing base image stops the build" 'NO_BASE=1 bash "$S" /bin/true asf-eval:x 2>"$T/e"; [ $? -eq 1 ] && grep -q "base image not found" "$T/e" && ! grep -q "^build" "$T/log"'
t "a validator that is not the pinned skills-ref is refused" 'PATH="$T/bin:$PATH" bash "$S" "$(command -v python3)" asf-eval:x >/dev/null 2>&1; [ $? -ne 0 ] && [ ! -e "$T/log.dockerfile" ]'

PIN="$ROOT/.tools/agentskills/skills-ref/.venv/bin/python"
if [ -x "$PIN" ]; then
  out="$(bash "$S" "$PIN" asf-eval:test custom/base:1 2>&1)"; rc=$?
  t "build succeeds with the pinned validator" '[ $rc -eq 0 ]'
  t "the image ID is the last line" '[ "$(tail -n1 <<<"$out")" = sha256:builtimage ]'
  t "unknown image variant is refused" 'bash "$S" "$PIN" asf-eval:bad custom/base:1 --other 2>/dev/null; [ $? -eq 64 ]'
  t "missing platform pins stop the build" 'FAKE_PLATFORM=linux/arm64 bash "$S" "$PIN" asf-eval:browser custom/base:1 --with-eval-tools >"$T/browser" 2>&1; [ $? -eq 1 ] && grep -q "linux/amd64" "$T/browser"'
  t "browser image fails if its offline runtime probe fails" 'FAIL_BROWSER=1 bash "$S" "$PIN" asf-eval:browser custom/base:1 --with-eval-tools >"$T/browser" 2>&1; [ $? -eq 1 ] && ! grep -q "^sha256:builtimage" "$T/browser"'
  t "a failed browser check leaves the old tag alone" '! grep -q "^image tag" "$T/log"'
  t "browser build reports its ID after offline validation" 'bash "$S" "$PIN" asf-eval:browser custom/base:1 --with-eval-tools >"$T/browser" 2>&1 && [ "$(tail -n1 "$T/browser")" = sha256:builtimage ]'
  t "Dockerfile starts from the given base and installs only tools" 'grep -q "^ARG BASE" "$T/log.dockerfile" && grep -q "^FROM \${BASE}" "$T/log.dockerfile" && grep -q "ripgrep" "$T/log.dockerfile" && grep -q "python3" "$T/log.dockerfile"'
  t "base image reaches the build as a build argument" 'grep -q "build-arg BASE=custom/base:1" "$T/log"'
  t "the image holds no agent CLI and no credential" '! grep -qiE "codex|claude|auth\.json|credential" "$T/log.dockerfile"'
  t "context has the validator, the wrapper and a sample skill" 'grep -qx validator "$T/log.context" && grep -qx skills-ref "$T/log.context" && grep -qx sample "$T/log.context"'
  t "validator copy has skills_ref and its dependencies" 'for n in skills_ref click strictyaml dateutil six; do grep -q "^$n" "$T/log.validator" || exit 1; done'
  t "the image is checked offline" 'grep -q "run --rm --network none" "$T/log" && ! grep -E "run .*--network (bridge|host)" "$T/log"'
  t "the default base image is aicli/base:latest" 'bash "$S" "$PIN" asf-eval:test >/dev/null 2>&1; grep -q "build-arg BASE=aicli/base:latest" "$T/log"'
else
  echo "skipped: pinned skills-ref virtualenv not found at $PIN"
fi

echo "build-image.test.sh: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
