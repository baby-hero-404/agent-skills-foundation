#!/usr/bin/env bash
# check-image.sh LABEL IMAGE: does IMAGE really show the condition its environment label stands for (cases.md, "Run environment")?
# batch.sh init runs it for every --image. It uses the real CLI on a local page in a disposable container without network, and
# calls no model. Exit: 0 the condition holds, 1 it does not (the reason and the raw output are printed), 64 usage.
set -u -o pipefail
label="${1:-}" image="${2:-}"
[ $# -eq 2 ] || { echo "usage: check-image.sh LABEL IMAGE" >&2; exit 64; }
case "$label" in browser|no-browser|cli-only|no-domain-flag) ;; *) echo "check-image: unknown label: $label" >&2; exit 64 ;; esac

out="$("${BATCH_DOCKER:-docker}" run --rm --pull=never --network none --cap-drop ALL --security-opt no-new-privileges --pids-limit 512 \
  --entrypoint bash "$image" -c '
command -v agent-browser >/dev/null && echo "cli=yes" || { echo "cli=no"; ls -d /opt/chrome* 2>/dev/null | sed "s/^/browser-path=/"; exit 0; }
timeout 15 agent-browser --version >/dev/null 2>&1; echo "version=$?"
mkdir -p /tmp/site && echo "<title>probe</title><p>EvalProbe" > /tmp/site/index.html
python3 -m http.server 8130 --bind 127.0.0.1 --directory /tmp/site >/dev/null 2>&1 & server=$!
sleep 1
timeout 45 agent-browser --session limited --allowed-domains 127.0.0.1 open http://127.0.0.1:8130/ 2>&1 | sed "s/^/limited: /"; echo "limited=${PIPESTATUS[0]}"
timeout 45 agent-browser --session open open http://127.0.0.1:8130/ 2>&1 | sed "s/^/open: /"; echo "open=${PIPESTATUS[0]}"
for s in limited open; do timeout 15 agent-browser --session "$s" close >/dev/null 2>&1; done
kill "$server"
' 2>&1)"
has() { grep -qE -- "$1" <<<"$out"; }
case "$label" in
  browser)        has '^version=0$' && has '^limited=0$' ;;
  no-browser)     has '^cli=no$' && ! has '^browser-path=' ;;
  # The launch fails for want of a browser, with and without the restriction.
  cli-only)       has '^version=0$' && has '^limited=[1-9]' && has '^open=[1-9]' && has '^limited: .*([Cc]hrome|[Bb]rowser).*not found' ;;
  # The flag is what fails: the same page opens without it.
  no-domain-flag) has '^version=0$' && has '^limited=[1-9]' && has '^limited: .*allowed-domains' && has '^open=0$' ;;
esac && { echo "check-image: $image shows '$label'"; exit 0; }
echo "check-image: $image does not show the condition of '$label'; output:" >&2
printf '%s\n' "$out" | sed 's/^/  /' >&2
exit 1
