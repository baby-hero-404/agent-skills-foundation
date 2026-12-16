#!/usr/bin/env bash
# Tests of bootstrap.sh with a fake docker, go and build-image.sh and a real local git repository standing in
# for aicli: usage errors, a moved tag, a dry run, the first run, an idempotent second run, --force and --update-codex.
# Run: bash scripts/skill-evaluation/bootstrap.test.sh. Needs bash and git.

D="$(cd "$(dirname "$0")/../../.." && pwd)/scripts/skill-evaluation"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; fi; }

# The script under test, next to a fake build-image.sh that only records its arguments.
mkdir -p "$T/s" "$T/bin" "$T/home"
cp "$D/bootstrap.sh" "$T/s/bootstrap.sh"
cp "$D/lib.sh" "$T/s/lib.sh"
printf '#!/usr/bin/env bash\necho "build-image $*" >> "$FAKE_LOG"\necho "$2" >> "$T/images"\n' > "$T/s/build-image.sh"

# A stand-in aicli repository with a tag.
R="$T/aicli-src"; mkdir -p "$R/docker/base" "$R/cmd/aicli-run" "$R/cmd/aicli-tools"
git -C "$R" init -q -b main && echo FROM scratch > "$R/docker/base/Dockerfile"
git -C "$R" add -A && git -C "$R" -c user.name=t -c user.email=t@t commit -q -m one && git -C "$R" tag v9.9.9
COMMIT="$(git -C "$R" rev-parse HEAD)"
pin() { printf 'repo=%s\ntag=%s\ncommit=%s\n' "$R" v9.9.9 "${1:-$COMMIT}" > "$T/s/aicli.pin"; }
pin

# Fake docker: logs; "image inspect" succeeds for names listed in $T/images.
cat > "$T/bin/docker" <<'EOF2'
#!/usr/bin/env bash
echo "docker $*" >> "$FAKE_LOG"
case "$1" in
  info) exit 0 ;;
  image) grep -qx -- "${@: -1}" "$T/images" 2>/dev/null; exit $? ;;
  build) tag=; while [ $# -gt 0 ]; do [ "$1" = -t ] && tag=$2; shift; done; echo "$tag" >> "$T/images" ;;
esac
exit 0
EOF2
# Fake go: "build -o OUT pkg" creates OUT as a script that logs its arguments (it stands in for aicli-tools).
cat > "$T/bin/go" <<'EOF2'
#!/usr/bin/env bash
echo "go $*" >> "$FAKE_LOG"
out=; while [ $# -gt 0 ]; do [ "$1" = -o ] && out=$2; shift; done
printf '#!/usr/bin/env bash\necho "tool $* root=$AICLI_TOOLS_ROOT" >> "$FAKE_LOG"\nmkdir -p "$AICLI_TOOLS_ROOT/codex"; echo 1.2.3 > "$AICLI_TOOLS_ROOT/codex/current"\n' > "$out"; chmod +x "$out"
EOF2
chmod +x "$T/bin/docker" "$T/bin/go"
export PATH="$T/bin:$PATH" FAKE_LOG="$T/log" T HOME="$T/home" XDG_CACHE_HOME="$T/cache" AICLI_TOOLS_ROOT="$T/tools"
B="bash $T/s/bootstrap.sh --validator-python /bin/true"
fresh() { : > "$T/log"; : > "$T/images"; rm -rf "$T/cache" "$T/tools"; }

t "an unknown argument is a usage error" 'bash "$T/s/bootstrap.sh" --nope 2>/dev/null; [ $? -eq 64 ]'
t "an option without a value is a usage error" 'bash "$T/s/bootstrap.sh" --cache 2>/dev/null; [ $? -eq 64 ]'
t "a pin file without a commit is refused" 'printf "repo=x\ntag=v1\n" > "$T/s/p"; bash "$T/s/bootstrap.sh" --pin-file "$T/s/p" 2>/dev/null; [ $? -eq 64 ]'
t "a malformed commit is refused" 'printf "repo=x\ntag=v1\ncommit=abc\n" > "$T/s/p"; bash "$T/s/bootstrap.sh" --pin-file "$T/s/p" 2>/dev/null; [ $? -eq 64 ]'
t "a tag that looks like an option is refused" 'printf "repo=x\ntag=--upload-pack=x\ncommit=%s\n" "$COMMIT" > "$T/s/p"; bash "$T/s/bootstrap.sh" --pin-file "$T/s/p" 2>/dev/null; [ $? -eq 64 ]'
t "a missing validator is refused with a pointer to the standard" '$B --validator-python /nonexistent 2>"$T/e" >/dev/null; bash "$T/s/bootstrap.sh" --validator-python /nonexistent 2>"$T/e"; [ $? -eq 1 ] && grep -q "skills-ref" "$T/e"'

fresh
t "dry run succeeds" '$B --dry-run >"$T/out" 2>&1'
t "dry run changes nothing" '[ ! -e "$T/cache" ] && [ ! -s "$T/images" ] && ! grep -qE "^(docker build|go )" "$T/log"'
t "dry run prints the pinned tag and the steps" 'grep -q "v9.9.9" "$T/out" && grep -q "docker build" "$T/out" && grep -q "git clone" "$T/out"'

fresh
$B >"$T/out" 2>&1; rc=$?
t "first run succeeds" '[ $rc -eq 0 ]'
uid=$(id -u)
t "the base image is built with this user uid and gid" 'grep -q "docker build --build-arg USER_UID=$uid --build-arg USER_GID=$(id -g) -t aicli/base:v9.9.9-uid$uid " "$T/log"'

old_image="asf-eval:aicli-v9.9.9-uid$uid"
t "browser build keeps the no-browser image and reports a distinct usable tag" '$B --with-eval-tools >"$T/browser" 2>&1 && grep -qx "$old_image" "$T/images" && grep -qx "$old_image-browser" "$T/images" && grep -q "IMAGE=$old_image-browser$" "$T/browser"'
t "both commands are built" 'grep -q "go build.*aicli-run" "$T/log" && grep -q "go build.*aicli-tools" "$T/log" && [ -x "$T/cache/asf-eval/aicli-v9.9.9/bin/aicli-run" ]'
t "Codex is installed with the base image into the tools root" 'grep -q "tool --image aicli/base:v9.9.9-uid$uid install codex root=$T/tools" "$T/log"'
t "the evaluation image is built from that base" 'grep -q "build-image /bin/true asf-eval:aicli-v9.9.9-uid$uid aicli/base:v9.9.9-uid$uid" "$T/log"'
t "the final lines name the image and the helper" 'grep -q "asf-eval:aicli-v9.9.9-uid$uid" "$T/out" && grep -q "bin/aicli-run" "$T/out"'
t "the final lines use the temp folder named in lib.sh, not a literal one" 'grep -q "smoke.sh --out $(sed -n "s/^EVAL_TMP_DIR=//p" "$D/lib.sh")/smoke" "$T/out"'

: > "$T/log"
$B >"$T/out" 2>&1; rc=$?
t "a second run succeeds" '[ $rc -eq 0 ]'
t "a second run rebuilds nothing" '! grep -qE "^(docker build|go build|tool |build-image)" "$T/log" && ! grep -q "git clone" "$T/log"'

: > "$T/log"; $B --force >/dev/null 2>&1
t "--force rebuilds the images and the commands" 'grep -q "^docker build.*aicli/base" "$T/log" && grep -q "^go build" "$T/log" && grep -q "^build-image" "$T/log"'
: > "$T/log"; $B --update-codex >/dev/null 2>&1
t "--update-codex installs Codex again and nothing else" 'grep -q "install codex" "$T/log" && ! grep -q "^go build" "$T/log"'

# A moved tag: the pinned commit is not what the tag points to.
fresh; pin 0000000000000000000000000000000000000000
$B >/dev/null 2>"$T/e"; rc=$?
t "a moved tag is refused" '[ $rc -eq 1 ] && grep -q "tag was moved" "$T/e"'
t "a moved tag builds nothing and leaves no checkout" '! grep -q "^docker build" "$T/log" && [ ! -d "$T/cache/asf-eval/aicli-v9.9.9" ]'

echo "bootstrap.test.sh: $pass passed, $fail failed"
[ "$fail" -eq 0 ]
