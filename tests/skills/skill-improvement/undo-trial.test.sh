#!/usr/bin/env bash
# Tests of skills/skill-improvement/scripts/undo-trial.sh. Works only in a temporary folder; needs bash, coreutils, awk, diff, git.
# Run from anywhere: bash tests/skills/skill-improvement/undo-trial.test.sh

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-improvement/scripts/undo-trial.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
export HOME="$T" GIT_CONFIG_NOSYSTEM=1 GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@example.com GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@example.com
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "$out" | sed 's/^/  | /'; fi; }
run() { out="$(cd "$T" && bash "$S" "$@" 2>&1)"; rc=$?; }
has() { grep -q -F -- "$1" <<<"$out"; }
id() { sed -n 's/.*--apply \([0-9a-f]*\).*/\1/p' <<<"$out"; }
sum() { sha256sum < "$T/$1"; }

# A trial that removed step 4 and raised the version; the user edited the last line afterwards.
printf '%s\n' 'version: 0.1.0' '# Title' '1. one' '2. two' '3. three' '4. four' '' '## Output' 'Only the message.' > "$T/before"
now() { sed -e 's/0\.1\.0/0.1.1/' -e '/^4\. /d' -e 's/^Only the message/Only the requested message/' "$T/before" > "$T/f"; }
want="$(sed 's/^Only the message/Only the requested message/' "$T/before")"

now; h="$(sum f)"
run before f; t "lists every change, numbered" '[ $rc = 0 ] && has "since before: 3" && has "change 3 (line 8 now)" && has "before: 4. four" && has "now:    Only the requested message."'
run before f --undo 1,2 --keep none; t "a change in neither list is refused" '[ $rc = 1 ] && has "change 3 is in neither list"'
run before f --undo 1,2,3 --keep 3; t "a change in both lists is refused" '[ $rc = 1 ] && has "change 3 is named twice"'
run before f --undo 1,2,4 --keep 3; t "a change that does not exist is refused" '[ $rc = 1 ] && has "there is no change 4"'
run before f --undo 1,2,3 --keep none; t "when nothing is kept it warns about later edits of the user" '[ $rc = 0 ] && has "becomes identical to before" && has "one of the changes above is theirs"'
run before f --undo 1,2 --keep 3; a="$(id)"
t "the plan shows both lists and the question" '[ $rc = 0 ] && has "put back as before the trial: change 1,2" && has "not from the trial: change 3" && has "The undo: change \"version: 0.1.1\" back to \"version: 0.1.0\"; put back \"4. four\"." && has "May I undo the trial" && [ -n "$a" ]'
t "it names the form that closes with the question, by a path that works from here" 'has "reply-check.sh --draft measured" && (cd "$T" && eval "$(sed -n "s/.*below the table: \(bash .*\)/\1/p" <<<"$out")") | grep -q "Before / after"'
t "it asks for the result first, also for the cases that did not change" 'has "each case that changed, with the criterion, and each case that stayed the same" && has "Without saved answers, say that"'
t "nothing is written before the yes" '[ "$(sum f)" = "$h" ]'
run before f --undo 1,2 --keep 3 --apply 000000000000 --replay "Case 3"; t "another id is refused" '[ $rc = 1 ] && has "not those the user said yes to" && [ "$(sum f)" = "$h" ]'
run before f --undo 1 --keep 2,3 --apply "$a" --replay "Case 3"; t "the id covers only the lists that were shown" '[ $rc = 1 ] && [ "$(sum f)" = "$h" ]'
echo "added later" >> "$T/f"; run before f --undo 1,2 --keep 3 --apply "$a" --replay "Case 3"; t "a file that changed after the question is refused" '[ $rc = 1 ] && has "ask again" && grep -q "added later" "$T/f"'
now; chmod 640 "$T/f"; run before f --undo 1,2 --keep 3 --apply "$a" --replay "Case 3: Breaking change"
t "only the trial is undone, the later edit stays" '[ $rc = 0 ] && [ "$(cat "$T/f")" = "$want" ] && [ "$(stat -c %a "$T/f")" = 640 ]'
t "after the undo it names the form too" 'has "back at version ... after the undo" && has "--draft measured" && has "The column After keeps the results of the trial" && has "what the replay gave goes to Evidence"'
t "it says what the reply must say" 'has "Restored, behavior not verified. To replay on the restored skill: Case 3: Breaking change"'
for w in 3 "1, 3" case-3; do now; run before f --undo 1,2 --keep 3 --apply "$a" --replay "$w"; say="$say|$(sed -n 's/.*restored skill: //p' <<<"$out")"; done
t "bare numbers are named as cases" '[ "$say" = "|case 3|cases 1, 3|case-3" ]'
now; run before f --undo 1,2 --keep 3 --apply "$a" --replay none; t "a trial that broke nothing" '[ $rc = 0 ] && has "broke no measured case"'

# ---- the version belongs to the trial that raised it ----
{ printf '%s\n' --- 'name: x' 'metadata:' '  version: 0.1.0' ---; sed 1d "$T/before"; } > "$T/vb"
vnow() { sed -e 's/0\.1\.0/0.1.1/' -e '/^4\. /d' -e 's/^Only the message/Only the requested message/' "$T/vb" > "$T/vf"; }
vnow; h="$(sum vf)"; run vb vf; t "the list says that a version line goes back with the trial" 'has "Change 1 is only the version line" && has "takes it back: --undo"'
run vb vf --undo 2 --keep 1,3; t "the text goes back and the version stays: refused" '[ $rc = 1 ] && has "change 1 is only the version line" && has "Move it to --undo" && ! has "--apply" && [ "$(sum vf)" = "$h" ]'
for w in " " "   " "$(printf '\t \n ')" "<who raised it, and what says so>"; do
  run vb vf --undo 2 --keep 1,3 --keep-version "$w"; t "a reason that says nothing is none: '$w'" '[ $rc = 64 ] && ! has "--apply 0" && ! has "the version stays" && [ "$(sum vf)" = "$h" ]'
done
W='the user raised it: "I bumped it"; $(touch pwned)'
run vb vf --undo 2 --keep 1,3 --keep-version "$W"; a="$(id)"; cmd="$(sed -n 's/^undo-trial.sh <before> <file> \(.*\) --replay .*/vb vf \1/p' <<<"$out")"
t "with a reason it is shown to the user" '[ $rc = 0 ] && has "the version stays, because: the user raised it" && [ -n "$a" ]'
run vb vf --undo 2 --keep 1,3 --apply "$a" --replay none; t "the yes does not cover an undo without that reason" '[ $rc = 1 ] && [ "$(sum vf)" = "$h" ]'
run vb vf --undo 2 --keep 1,3 --keep-version "another reason" --apply "$a" --replay none; t "nor one with another reason" '[ $rc = 1 ] && has "ask again" && [ "$(sum vf)" = "$h" ]'
eval "set -- $cmd"
for w in " " "<the cases that the trial broke>"; do run "$@" --replay "$w"; t "the cases to replay are named: '$w'" '[ $rc = 64 ] && [ "$(sum vf)" = "$h" ]'; done
run "$@" --replay none; t "the printed command applies it: the version stays, the step is back" '[ $rc = 0 ] && grep -q "0\.1\.1" "$T/vf" && grep -q "^4\. four" "$T/vf" && [ ! -e "$T/pwned" ]'
vnow; run vb vf --undo 1,2 --keep 3 --keep-version x; t "a reason without a kept version line" '[ $rc = 1 ] && has "holds no change of only the version line"'
run vb vf --keep-version x; t "usage: a reason without the lists" '[ $rc = 64 ]'
printf -- '---\nversion: 1\nname: a\n---\n1. one\n2. two\n' > "$T/mb"; printf -- '---\nversion: 2\nname: b\n---\n1. one\n' > "$T/mf"
run mb mf --undo 2 --keep 1; t "a version line changed together with another line" '[ $rc = 0 ]'
printf -- '---\nversion: 1\n---\n```yaml\nversion: 1\n```\nx\ny\n' > "$T/mb"; printf -- '---\nversion: 1\n---\n```yaml\nversion: 2\n```\nx\n' > "$T/mf"
run mb mf --undo 2 --keep 1; t "a version line in an example of the text" '[ $rc = 0 ]'
printf -- '---\nname: a\n---\nx\ny\n' > "$T/mb"; printf -- '---\nname: a\nversion: 2\n---\nx\n' > "$T/mf"
run mb mf --undo 2 --keep 1; t "a version line that the trial added to the frontmatter" '[ $rc = 1 ] && has "only the version line"'
printf -- '---\nname: a\n---\nx\ny\n' > "$T/mb"; printf -- '---\nname: a\n---\nversion: 2\nx\n' > "$T/mf"
run mb mf --undo 2 --keep 1; t "a version line added right below the frontmatter" '[ $rc = 0 ]'
printf 'version: 1\nx\ny\n' > "$T/mb"; printf 'version: 2\nx\n' > "$T/mf"; run mb mf --undo 2 --keep 1; t "a file without frontmatter" '[ $rc = 0 ]'

# ---- what the yes covers, and a write that cannot lose anything ----
# plan <file>: the id for the undo of the trial in that file; do_it <file>: apply it.
plan() { run before "$1" --undo 1,2 --keep 3; a="$(id)"; }
do_it() { run before "$1" --undo 1,2 --keep 3 --apply "$a" --replay "Case 3"; }
now; mkdir -p "$T/twin"; cp "$T/f" "$T/twin/f"; h="$(sum twin/f)"; plan f
do_it twin/f; t "a yes for one file does not cover another with the same text" '[ $rc = 1 ] && has "not those the user said yes to" && [ "$(sum twin/f)" = "$h" ]'
ino="$(stat -c %i "$T/f")"; do_it "$T/twin/../f"; t "the same file by another path is the same file" '[ $rc = 0 ] && [ "$(cat "$T/f")" = "$want" ]'
t "the new file takes the place of the old one in one step, and nothing else stays" '[ "$(stat -c %i "$T/f")" != "$ino" ] && [ -z "$(find "$T" -name ".undo-trial.*")" ]'
# shim <command>: the user saves the file while the script runs that command, right after it did its work.
shim() { mkdir -p "$T/bin.$1"; printf '#!/bin/sh\n%s "$@"; r=$?\n[ -e "%s" ] || { : > "%s"; echo "saved meanwhile" >> "%s"; }\nexit $r\n' "$(command -v "$1")" "$T/did.$1" "$T/did.$1" "$T/f" > "$T/bin.$1/$1"; chmod +x "$T/bin.$1/$1"; }
for c in sha256sum mktemp cp; do
  now; plan f; shim $c; PATH="$T/bin.$c:$PATH" do_it f
  t "an edit saved while the undo runs is kept: during $c" '[ -e "$T/did.$c" ] && [ $rc = 1 ] && has "ask again" && [ "$(tail -n1 "$T/f")" = "saved meanwhile" ] && [ "$(wc -l < "$T/f")" = 9 ]'
done
t "the unfinished copy is named, not deleted" '[ -f "$(sed -n "s/.*stays at \([^:]*\):.*/\1/p" <<<"$out")" ]'
find "$T" -maxdepth 1 -name '.undo-trial.*' -exec rm {} +
now; plan f; h="$(sum f)"; out="$(cd "$T" && trap '' XFSZ && ulimit -f 0 && bash "$S" before f --undo 1,2 --keep 3 --apply "$a" --replay none 2>/dev/null)"; rc=$?
t "a write that fails leaves the file whole" '[ $rc = 1 ] && has "could not be written completely" && [ "$(sum f)" = "$h" ]'
find "$T" -maxdepth 1 -name '.undo-trial.*' -exec rm {} +
ln "$T/f" "$T/second"; do_it f; t "a file with a second name is refused" '[ $rc = 1 ] && has "second name" && [ "$(sum f)" = "$h" ]'; rm "$T/second"
# No scratch files, so nothing to delete: it works without a folder for them, and never calls rm.
mkdir "$T/norm"; printf '#!/bin/sh\ntouch "%s"\n' "$T/rm-ran" > "$T/norm/rm"; chmod +x "$T/norm/rm"
now; TMPDIR="$T/none" PATH="$T/norm:$PATH" plan f; TMPDIR="$T/none" PATH="$T/norm:$PATH" do_it f; t "it makes no scratch files and deletes nothing" '[ $rc = 0 ] && [ "$(cat "$T/f")" = "$want" ] && [ ! -e "$T/rm-ran" ]'
now; run before f --undo 1,2 --keep 3; a="$(id)"

# ---- the question names what goes back: the numbers stand only in this output, which the user does not see ----
q() { sed -n 's/^  \(.*May I undo .*\)/\1/p' <<<"$out"; }
# ask <before> <now> <undo> <keep> [<more options>]: the printed question in $ask
ask() { printf '%b' "$1" > "$T/qb"; printf '%b' "$2" > "$T/qf"; run qb qf --undo "$3" --keep "$4" "${@:5}"; ask="$(q)"; }
FM='---\nversion: "0.1.0"\n---\n'; FN='---\nversion: 0.1.1 # raised\n---\n'; W="May I undo the trial's changes and leave everything else as it is?"
vnow; run vb vf --undo 1,2 --keep 3; ask="$(q)"
t "the version, the text that goes back and what is not touched" '[ "$ask" = "The undo: version 0.1.1 back to 0.1.0; put back \"4. four\". Not touched, because the trial did not make it: the edit \"Only the requested message.\". $W" ]'
t "no bare number of a change is in the question" '! grep -qiE "changes? [0-9]" <<<"$ask" && ! has "May I undo change 1"'
ask "$FM"'a\nb\n' "$FN"'a\n' 1,2 none; t "nothing kept: only the question, the version without its quotation marks and comment" '[ "$ask" = "The undo: version 0.1.1 back to 0.1.0; put back \"b\". $W" ]'
ask 'a\n' 'a\nadded\n' 1 none; t "an added line is taken out" 'grep -qF "The undo: take out \"added\"." <<<"$ask"'
ask 'a\nold words\n' 'a\nnew words\n' 1 none; t "a changed line shows both texts" 'grep -qF "The undo: change \"new words\" back to \"old words\"." <<<"$ask"'
ask 'a\n1\n2\n3\n4\n5\n' 'a\n' 1 none; t "many lines: three of them and the count of the others" 'grep -qF "put back \"1\", \"2\", \"3\" and 2 more lines." <<<"$ask"'
ask 'a\n\n\n1\nb\n' 'a\nb\n' 1 none; t "empty lines are not quoted" 'grep -qF "put back \"1\"." <<<"$ask"'
ask 'a\n\nb\n' 'a\nb\n' 1 none; t "a change of only an empty line" 'grep -qF "put back an empty line." <<<"$ask"'
ask 'a\n  b\n' 'a\nb\n' 1 none; t "a change of only the spacing" 'grep -qF "change the spacing of \"b\" back." <<<"$ask"'
L='Write the subject in the imperative mood, at most 72 characters, with a type and a scope before the colon'
ask "$L. Always end it with a period.\n" "$L. Never end it with a period, please.\n" 1 none
t "two long lines that begin alike: the part that differs is shown" 'grep -qF "Never end it" <<<"$ask" && grep -qF "Always end it" <<<"$ask" && ! grep -qF "Write the subject" <<<"$ask" && grep -qF "\"…" <<<"$ask"'
ask "$L with ẩn dụ\nb\n" 'b\n' 1 none; t "a long line is cut between two words and says so" 'grep -qE "put back \"Write the subject in the [^\"]*[a-z0-9,]…\"\." <<<"$ask" && [ ${#ask} -lt 200 ]'
ask "$(printf 'ệ%.0s' {1..90})\nb\n" 'b\n' 1 none; t "a cut never splits a character" 'iconv -f UTF-8 -t UTF-8 <<<"$ask" >/dev/null && grep -q "ệ…" <<<"$ask"'
ask "x$(printf 'y%.0s' {1..90})1\nb\n" "x$(printf 'y%.0s' {1..90})2\nb\n" 1 none; t "two long words that differ only at the end are shown whole" 'grep -qF "y2\" back to \"" <<<"$ask" && grep -qF "y1\"." <<<"$ask"'
ask '$(touch pwned) `touch pwned` %s \\\\n\nb\n' 'b\n' 1 none; t "the text is never run or used as a format" 'grep -qF "\$(touch pwned) \`touch pwned\` %s" <<<"$ask" && [ ! -e "$T/pwned" ]'
ask "$FM"'a\nb\n' "$FN"'a\n' 2 1 --keep-version "the user raised it"; t "a version that stays is named as not touched" 'grep -qF "Not touched, because the trial did not make it: version 0.1.1. May I" <<<"$ask" && ! grep -qF "back to 0.1.0" <<<"$ask"'
ask '---\nname: a\n---\nb\n' '---\nname: a\nversion: 0.1.0\n---\n' 1,2 none; t "a version line that the trial added" 'grep -qF "The undo: take out version 0.1.0; put back \"b\"." <<<"$ask"'
ask 'a\n-- b\n@@ c\n' 'a\n' 1 none; t "lines that look like the marks of a diff" 'grep -qF "put back \"-- b\", \"@@ c\"." <<<"$ask"'
ask 'a\nb\nc\n' 'a\nx\ny\n' 1 none; t "several lines on both sides" 'grep -qF "change \"x\", \"y\" back to \"b\", \"c\"." <<<"$ask"'

# ---- places of a change ----
undo() { # undo <before> <now> <undo> <keep>: the resulting text in $res
  printf "$1" > "$T/b"; printf "$2" > "$T/g"; run b g --undo "$3" --keep "$4"; local i; i="$(id)"; [ -n "$i" ] || { res="(no id)"; return; }
  run b g --undo "$3" --keep "$4" --apply "$i" --replay none; res="$(cat "$T/g"; echo x)"
}
undo 'a\nb\nc\n' 'b\nc\n' 1 none; t "a first line that was removed" '[ "$res" = "$(printf "a\nb\nc\nx")" ]'
undo 'a\nb\nc\n' 'a\nb\n' 1 none; t "a last line that was removed" '[ "$res" = "$(printf "a\nb\nc\nx")" ]'
undo 'a\nb\n' 'new\na\nb\nend\n' 1 2; t "an added first line goes, an added last line stays" '[ "$res" = "$(printf "a\nb\nend\nx")" ]'
undo 'a\nb\nc\nd\n' 'a\nB1\nB2\nc\nD\n' 1 2; t "one line replaced by two" '[ "$res" = "$(printf "a\nb\nc\nD\nx")" ]'
undo 'a\nb\nc' 'A\nb\nC' 1 2; t "no line break at the end: none is added" '[ "$res" = "$(printf "a\nb\nCx")" ]'
undo 'a %%s\n' 'b $(touch pwned) \\\\n\n' 1 none; t "text is never run or used as a format" '[ "$res" = "$(printf "a %%s\nx")" ] && [ ! -e "$T/pwned" ]'

# ---- <commit>:<path> ----
G="$T/repo"; mkdir -p "$G/s"; cp "$T/before" "$G/s/f"; git -C "$G" init -q; git -C "$G" add .; git -C "$G" commit -qm x
now; cp "$T/f" "$G/s/f"; git -C "$G" add .; ix="$(git -C "$G" ls-files --stage)"
git -C "$G" config core.fsmonitor "touch $T/ran"; git -C "$G" config diff.external "touch $T/ran"
run_g() { out="$(cd "$G" && bash "$S" "$@" 2>&1)"; rc=$?; }
run_g HEAD:s/f s/f --undo 1,2 --keep 3; i="$(id)"; run_g HEAD:s/f s/f --undo 1,2 --keep 3 --apply "$i" --replay "Case 3"
t "before from a commit; the index is untouched and no configured program runs" '[ $rc = 0 ] && [ "$(cat "$G/s/f")" = "$want" ] && [ "$(git -C "$G" -c core.fsmonitor=false ls-files --stage)" = "$ix" ] && [ ! -e "$T/ran" ]'
run_g HEAD:s/none s/f; t "a path that the commit does not have" '[ $rc = 1 ] && has "cannot read HEAD:s/none"'

# ---- refusals ----
run before before; t "nothing to undo" '[ $rc = 1 ] && has "nothing to undo"'
# <before> gets the same care as <file>: a link names another file than the one that the user said yes to.
ln -s before "$T/blink"; run blink f; t "before is a symbolic link" '[ $rc = 1 ] && has "blink is a symbolic link"'
ln -s nowhere "$T/broken"; run broken f; t "before is a link to nothing" '[ $rc = 1 ] && has "symbolic link"'
ln -s f "$G/s/l"; printf 'g' > "$G/s/t"; git -C "$G" -c core.fsmonitor=false add s/l; git -C "$G" -c core.fsmonitor=false commit -qm l
run_g HEAD:s/l s/t; t "before is a symbolic link in the commit" '[ $rc = 1 ] && has "HEAD:s/l is a symbolic link" && ! has "change 1"'
run_g HEAD:s s/f; t "before is a folder in the commit" '[ $rc = 1 ] && has "not a file"'
run_g nope:s/f s/f; t "no such commit" '[ $rc = 1 ] && has "cannot read nope:s/f"'
run_g :s/f s/f; t "the index is not a commit" '[ $rc = 1 ] && ! has "change 1"'
cp "$T/f" "$T/-file"; run before -file; t "usage: a file that begins with -" '[ $rc = 64 ]'
run -file before; t "usage: a before that begins with -" '[ $rc = 64 ]'
run before ./-file; t "such a file by its path" '[ $rc = 0 ] && has "change 1"'
run missing missing2; t "neither is there" '[ $rc = 1 ] && has "refused"'
run missing f; t "no such before" '[ $rc = 1 ] && has "not a file"'
run before missing; t "no such file" '[ $rc = 1 ] && has "not a readable file"'
ln -s f "$T/link"; run before link; t "a symbolic link" '[ $rc = 1 ] && has "symbolic link"'
printf 'a\0b\n' > "$T/bin"; run before bin; t "a binary file" '[ $rc = 1 ] && has "cannot read bin as text"'
printf 'version: 0.1.0' > "$T/nl"; run before nl; t "only one file ends with a line break" '[ $rc = 1 ] && has "line break"'
run before; t "usage: one argument" '[ $rc = 64 ]'
run before f --undo 1; t "usage: --undo without --keep" '[ $rc = 64 ] && has "go together"'
run before f --undo 1,2 --keep 3 --apply "$a"; t "usage: --apply without the cases to replay" '[ $rc = 64 ] && has "needs --undo, --keep and --replay"'
run before f --undo "1;ls" --keep 2; t "usage: not a list of numbers" '[ $rc = 64 ]'
run --help; t "help" '[ $rc = 0 ] && has "undo-trial.sh <before> <file>"'

echo "undo-trial: $pass passed, $fail failed"; [ "$fail" = 0 ]
