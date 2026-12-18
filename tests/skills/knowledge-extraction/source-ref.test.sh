#!/usr/bin/env bash
# Tests of scripts/source-ref.sh: success and failure paths. Works only in a temporary folder.
S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/knowledge-extraction/scripts/source-ref.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
ok() { if [ "$1" = 0 ]; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $2"; fi; }
run() { out="$(cd "$T" && bash "$S" "$@" 2>&1)"; rc=$?; }
printf '# Title\n\nAttendees: team\n\n- We agreed on monthly invoices\n- "Settlement" means a transfer\n- monthly again, with a *star*\n' > "$T/a.md"
printf 'last line has no newline' > "$T/b.md"; mkdir "$T/d"; ln -s a.md "$T/link.md"
sum_a="$(sha256sum "$T/a.md" | cut -d' ' -f1)"
run a.md "We agreed on monthly invoices"; ok "$([ $rc = 0 ] && [ "$out" = "file a.md:5 sha256:$sum_a" ]; echo $?)" "the line is found from the quote, blank lines counted (got: $out)"
run a.md '"Settlement" means'; ok "$([ $rc = 0 ] && [ "$out" = "file a.md:6 sha256:$sum_a" ]; echo $?)" "a quote with quotation marks works (got: $out)"
run a.md '*star*'; ok "$([ $rc = 0 ] && echo "$out" | grep -q ':7 '; echo $?)" "the quote is plain text, not a pattern (got: $out)"
run b.md "no newline"; ok "$([ $rc = 0 ] && echo "$out" | grep -q 'b.md:1 '; echo $?)" "a last line without a newline is found"
printf '%s\n' 'Ticket: it'\''s `touch ran` $(touch ran) \n' > "$T/meeting notes.md"
run 'meeting notes.md' 'it'\''s `touch ran` $(touch ran) \n'
ok "$([ $rc = 0 ] && [ "$out" = "file meeting notes.md:1 sha256:$(sha256sum < "$T/meeting notes.md" | cut -d' ' -f1)" ] && [ ! -e "$T/ran" ]; echo $?)" "shell metacharacters and backslashes stay literal (got: $out)"
run a.md "monthly"; ok "$([ $rc = 1 ] && echo "$out" | grep -q 'on 2 lines'; echo $?)" "a quote on two lines is refused"
run a.md "not in the file"; ok "$([ $rc = 1 ] && echo "$out" | grep -q 'not in'; echo $?)" "a quote that is not there is refused"
run a.md $'one\ntwo'; ok "$([ $rc = 1 ]; echo $?)" "a quote with a line break is refused"
run a.md ""; ok "$([ $rc = 64 ]; echo $?)" "an empty quote exits 64"
run nope.md "x"; ok "$([ $rc = 1 ] && echo "$out" | grep -q 'no such file'; echo $?)" "missing file is refused"
run d "x"; ok "$([ $rc = 1 ]; echo $?)" "a folder is refused"
run link.md "Title"; ok "$([ $rc = 1 ] && echo "$out" | grep -q 'link'; echo $?)" "a link is refused"
run ../a.md "Title"; ok "$([ $rc = 1 ]; echo $?)" "a path with .. is refused"
run /etc/hostname "x"; ok "$([ $rc = 1 ]; echo $?)" "an absolute path is refused"
run a.md; ok "$([ $rc = 64 ]; echo $?)" "missing argument exits 64"
# ---- the form depends on git: a tracked, unchanged file gets the commit form
G="git -c user.name=t -c user.email=t@t"
gr() { out="$(cd "$T/g" && bash "$S" "$@" 2>&1)"; rc=$?; }
mkdir -p "$T/g/docs" && cd "$T/g" && git init -q && printf '# T\n\nAll amounts are minor units\n\nRetries: three\n' > docs/p.md && printf 'draft line\n' > docs/new.md
$G add docs/p.md && $G commit -qm one; head="$(git rev-parse HEAD)"; cd "$T"
gr docs/p.md "minor units"; ok "$([ $rc = 0 ] && [ "$out" = "file docs/p.md:3@$head" ]; echo $?)" "tracked and unchanged: the commit form with the full HEAD and the real line (got: $out)"
gr docs/new.md "draft"; ok "$([ $rc = 0 ] && echo "$out" | grep -q '^file docs/new.md:1 sha256:[0-9a-f]\{64\}$'; echo $?)" "untracked in a repository: the checksum form (got: $out)"
printf 'All amounts are minor units\n' >> "$T/g/docs/p.md"; gr docs/p.md "Retries"; ok "$([ $rc = 0 ] && echo "$out" | grep -q 'docs/p.md:5 sha256:'; echo $?)" "changed since HEAD: the checksum form (got: $out)"
(cd "$T/g" && $G commit -qam two); gr docs/p.md "Retries"; ok "$([ $rc = 0 ] && echo "$out" | grep -q "p.md:5@$(git -C "$T/g" rev-parse HEAD)"; echo $?)" "after a new commit the new HEAD is used (got: $out)"
gr docs/p.md "minor units"; ok "$([ $rc = 1 ] && echo "$out" | grep -q 'on 2 lines'; echo $?)" "a quote on two lines is refused in a repository too"
git -C "$T/g" config filter.x.clean cat; gr docs/p.md "Retries"; ok "$([ $rc = 0 ] && echo "$out" | grep -q 'sha256:'; echo $?)" "a filter setting: the checksum form"
echo "source-ref.sh tests: $pass passed, $fail failed"
[ "$fail" = 0 ]
