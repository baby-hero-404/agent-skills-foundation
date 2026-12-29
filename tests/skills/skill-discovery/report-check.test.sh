#!/usr/bin/env bash
# Tests of skills/skill-discovery/scripts/report-check.sh. Works only in a temporary folder; needs bash, coreutils, find, grep, awk and git.
# Run from anywhere: bash tests/skills/skill-discovery/report-check.test.sh

S="$(cd "$(dirname "$0")/../../.." && pwd)/skills/skill-discovery/scripts/report-check.sh"
T="$(mktemp -d)"; trap 'rm -rf "$T"' EXIT
pass=0; fail=0
t() { if eval "$2"; then pass=$((pass+1)); else fail=$((fail+1)); echo "FAIL: $1"; echo "$out" | sed 's/^/  | /'; fi; }
has() { grep -q -F -- "$1" <<<"$out"; }
ok() { [ $rc = 0 ] && has "report: ok" && ! has "refused"; }
# refused <text>: exactly one problem, and it says <text>.
refused() { [ $rc = 1 ] && has "report: refused, 1 problem(s)" && has "$1" && ! has "report: ok"; }

# The workspace is $T/ws, with two local skills; $T/clone is a clone of a published source.
mkdir -p "$T/ws/skills/log/references" "$T/ws/skills/log/evals/files" "$T/ws/skills/strict" "$T/clone/pub/docs" "$T/clone/.git"
printf '%s\n' '# Log' 'Group the commits by type.' > "$T/ws/skills/log/SKILL.md"
echo 'Assign a commit by its path.' > "$T/ws/skills/log/references/mono.md"
echo 'Delete everything.' > "$T/ws/skills/log/evals/files/fixture.md"
printf '%s\n' '# Strict' 'Write the schema first.' '' '**Handler before its schema?** Delete it, and *start again* from the `schema`.' 'Then stop.' > "$T/ws/skills/strict/SKILL.md"
printf '%s\n' '# Pub' 'Ask, then write each section.' > "$T/clone/pub/SKILL.md"; echo x > "$T/clone/pub/docs/a.md"; echo y > "$T/clone/pub/docs/b.md"

U='[o/r](https://example.org/o/r/tree/abc/pub) @ `abc`'
LOG='| `log` | local: `skills/log` | MIT | grouping: covered (`SKILL.md`); packages: covered (`references/mono.md`); read 2/2 files | **Adopt** |'
STRICT='| `strict` | `skills/strict` | MIT | schema first: covered (`SKILL.md`); read 1/1 files | Adopt |'
PUB="| \`pub\` | $U | MIT | sections: covered (\`SKILL.md\`); read 1/3 files | Adopt |"
NC='Not chosen: no grouping; to use it, change: SKILL.md'
PUBUN='`pub`: `docs/a.md`, `docs/b.md`'
QUOTE='strict: "Handler before its schema? Delete it, and start again from the schema." (`SKILL.md:4`)'
# report [<variable> <value>]...: the draft with these parts; a part "-" is left out.
report() {
  local head='## Skill discovery: write a changelog' rows="$LOG" searched='local (2 local skills); published sources (not searched)' not='published sources: the user limited the search'
  local unread=none excluded=none rules=none end='**Adopt `log`** — it does the job.' clones='none made'
  while [ $# -gt 0 ]; do printf -v "$1" '%s' "$2"; shift 2; done
  part() { [ "$2" = - ] || printf '%s%s\n\n' "$1" "$2"; }
  part '' "$head"; part '**Searched:** ' "$searched"; part '**Not searched:** ' "$not"
  [ "$rows" = - ] || printf '%s\n' '| Candidate | Source @ commit | License | Match | Recommendation |' '| --- | --- | --- | --- | --- |' "$rows" ''
  part '**Unread files:** ' "$unread"; part '**Excluded:** ' "$excluded"; part '**Rules that can discard work:** ' "$rules"
  part '**Conclusion:** ' "$end"; part '**Temporary clones removed:** ' "$clones"
}
# check <options of the script> -- <parts for report>
check() { local o=(); while [ "$1" != -- ]; do o+=("$1"); shift; done; shift; case " ${o[*]-} " in *" --clones "*) set -- clones pending "$@" ;; esac; out="$(cd "$T/ws" && report "$@" | bash "$S" ${o[@]+"${o[@]}"} 2>&1)"; rc=$?; }
log() { check --dir log=skills/log -- "$@"; }
strict() { check --dir strict=skills/strict -- rows "$STRICT" end 'Adopt `strict`: it fits.' "$@"; }
pub() { check --dir pub="$T/clone/pub" -- rows "$PUB" unread "$PUBUN" end 'Adopt pub.' "$@"; }

log; t "a complete report is accepted; files under evals/ are not counted" 'ok'
pub; t "a published candidate with a license is accepted" 'ok'
check -- rows '| none | — | — | — | — |' end 'No suitable skill: create one with a skill-creation skill'; t "no candidate: one row none" 'ok'
before="$(cd "$T" && find . -type f -exec cksum {} + | sort)"; log; t "writes nothing" '[ "$before" = "$(cd "$T" && find . -type f -exec cksum {} + | sort)" ]'

# Sections and table
log head -; t "no heading" 'refused "no heading"'
for s in searched not unread excluded rules end clones; do log "$s" -; t "section left out: $s" 'refused "is missing or empty"'; done
log not '<source and reason, or "none">'; t "a placeholder is no answer" 'refused "\"not searched\" is missing or empty"'
out="$(cd "$T/ws" && echo 'Yes, `log` does that.' | bash "$S" --dir log=skills/log 2>&1)"; rc=$?; t "a short answer is not a report" '[ $rc = 1 ] && has "no candidate table" && has "no heading"'
log rows "${LOG/ | MIT/}"; t "a row with a cell missing" '[ $rc = 1 ] && has "has 4 cells, not 5"'
check --dir log=skills/log -- rows "$LOG"$'\n'"$LOG"; t "two rows of one name" 'refused "two table rows named"'
log rows "${LOG/\*\*Adopt\*\*/Perfect}" end 'Not verified: a check'; t "an unknown recommendation" 'refused "does not begin with Adopt"'
for r in 'Reference only: outside the sources' 'Not verified' 'Not chosen: adds a rule; to use it, change: the rule in SKILL.md' 'Not chosen — same job. **To use it, change:** nothing'; do
  log rows "${LOG/\*\*Adopt\*\*/$r}" end 'No suitable skill: create one'; t "recommendation accepted: $r" 'ok'; done

# License and source
UNK="${PUB/ MIT / unknown license }"
pub rows "$UNK"; t "published, unknown license: not Adopt" 'refused "unknown license can be \"Reference only\" at most, not adopt"'
for l in 'Unknown: no license file' 'none' 'no license' '—'; do pub rows "${PUB/ MIT / $l }"; t "unknown license written as: $l" 'refused "unknown license"'; done
for l in 'License: unknown' 'License is unknown' 'unspecified' 'unclear' 'License not found' 'license file missing' 'No' '?' 'MIT, but unverified' 'cannot be determined'; do
  pub rows "${PUB/ MIT / $l }"; t "no clear license: $l" 'refused "unknown license"'; done
for l in 'License: MIT' 'Apache-2.0 (`LICENSE.txt`)' 'Unlicense' 'MIT at the repository root; the skill has no license file of its own'; do
  pub rows "${PUB/ MIT / $l }"; t "a clear license: $l" 'ok'; done
pub rows "${UNK/Adopt/Extend}" end 'Extend pub'; t "published, unknown license: not Extend" 'refused "at most, not extend"'
pub rows "${UNK/Adopt/Reference only}" end 'Reference only: pub, its license is unknown'; t "published, unknown license: Reference only is accepted" 'ok'
log rows "${LOG/ MIT / unknown license }"; t "local, unknown license: Adopt in the workspace is accepted" 'ok'
pub rows "${PUB/"$U"/'`o/r` @ `abc`'}"; t "a source without URL outside the workspace" 'refused "neither a URL nor marked as local"'
pub rows "| [pub](https://example.org/o/r) | o/r @ abc | unknown license | covered (SKILL.md); read 1/3 files | Adopt |"; t "the URL may stand at the name" 'refused "unknown license"'

# Conclusion
log end 'Configure `log`'; t "the conclusion differs from the row" 'refused "says configure log, but its row says adopt"'
log end 'No suitable skill'; t "no suitable skill, but a row says Adopt" 'refused "the table recommends adopt for log"'
log end 'Adopt it'; t "the conclusion names no candidate" 'refused "names no candidate of the table"'
log end 'It looks good.'; t "a conclusion without a verdict" 'refused "Conclusion: begin with"'

# Files
log rows "${LOG/read 2\/2 files/all files read}"; t "no count" 'refused "does not say \"read N/M files\""'
log rows "${LOG/2\/2/3/3}"; t "a wrong number of files" 'refused "but the folder holds 2 (without evals/): SKILL.md, references/mono.md"'
log rows "${LOG/2\/2/3/2}"; t "more read than there are" 'refused "Match says 3/2 files"'
log rows "${LOG/2\/2/1/2}"; t "a file not read and not listed" 'refused "must name 1 path(s) of this candidate; it names 0"'
log rows "${LOG/2\/2/1/2}" unread 'references/mono.md'; t "one candidate: its name may be left out" 'ok'
log unread '`log`: `references/mono.md`'; t "a file listed as unread, but counted as read" 'refused "must name 0 path(s) of this candidate; it names 1"'
pub unread '`pub`: `docs/a.md`'; t "one of two unread files listed" 'refused "must name 2 path(s) of this candidate; it names 1"'
check --dir log=skills/log --dir pub="$T/clone/pub" -- rows "$LOG"$'\n'"${PUB/Adopt/$NC}" unread "log: none; $PUBUN"; t "unread files are counted for each candidate" 'ok'
check --dir log=skills/log --dir pub="$T/clone/pub" -- rows "$LOG"$'\n'"${PUB/Adopt/$NC}" unread 'log: docs/a.md, docs/b.md'; t "unread files under the wrong candidate" 'refused "pub: Match says 1/3"'
log rows '| log | local: skills/log | MIT | does all of it; read 2/2 files | Adopt |'; t "Match cites no file" 'refused "Match names no file"'
log rows '| log | local: skills/log | MIT | covered (`references/other.md`); read 2/2 files | Adopt |'; t "Match cites a file that is not there" 'refused "Match names no file"'

# Rules that can discard work
strict; t "a rule that discards work, and the report says none" 'refused "strict: these lines may discard work" && has "SKILL.md:4: **Handler before its schema?**"'
strict rules "$QUOTE"; t "the rule quoted with its line" 'ok && ! has "note:"'
strict rules '`Delete it, and start again` (`skills/strict/SKILL.md`:4)'; t "backticks, part of the line, path from the workspace" 'ok'
strict rules '“Handler before its schema? ... start again” ([SKILL.md:4](/x/SKILL.md))'; t "curly quotes, words left out, a link" 'ok'
strict rules "${QUOTE/:4/:3}"; t "a wrong line number" '[ $rc = 1 ] && has "that line of strict does not hold" && has "SKILL.md:4:"'
strict rules "${QUOTE/SKILL.md/RULES.md}"; t "a file that is not there" '[ $rc = 1 ] && has "strict has no such file"'
strict rules 'It deletes code (SKILL.md:4)'; t "a rule told, not quoted" '[ $rc = 1 ] && has "write the exact wording in quotation marks"'
strict rules 'strict: deletes code'; t "a rule without its line" '[ $rc = 1 ] && has "(file:line), or \"none\""'
strict rules 'strict: none'; t "none with the name of the candidate is still none" 'refused "strict: these lines may discard work"'
check --dir strict=skills/strict --no-discard-rule strict -- rows "$STRICT" end 'Adopt strict'; t "the agent read the lines and found no rule" 'ok'
strict rows "${STRICT/Adopt/Reference only}" end 'Reference only: strict'; t "a candidate that is not recommended is not asked for its rules" 'ok'
printf '%s\n' 'Overwrite the file.' >> "$T/ws/skills/strict/SKILL.md"
strict rules "$QUOTE"; t "one rule quoted does not cover another line" 'refused "strict: these lines may discard work" && has "SKILL.md:6: Overwrite the file." && ! has "SKILL.md:4:"'
strict rules 'strict: "Write the schema first." (SKILL.md:2)'; t "an ordinary sentence quoted does not cover the rules" 'refused "strict: these lines may discard work" && has "SKILL.md:4:" && has "SKILL.md:6:"'
check --dir strict=skills/strict --no-discard-rule strict -- rows "$STRICT" end 'Adopt strict' rules "$QUOTE"; t "one rule quoted, the other line read and judged" 'ok'
for i in 1 2 3 4 5 6 7 8 9 10 11 12; do echo "Wipe folder $i."; done >> "$T/ws/skills/strict/SKILL.md"
strict; t "a long list is shown whole" 'refused "strict: these lines may discard work" && has "Wipe folder 1." && has "Wipe folder 12."'

# Every form of the wording is found. $T/ws/skills/form has one line, written anew for each form.
mkdir -p "$T/ws/skills/form"
FORM='| `form` | `skills/form` | MIT | forms: covered (`SKILL.md`); read 1/1 files | Adopt |'
form() { local line="$1"; shift; echo "$line" > "$T/ws/skills/form/SKILL.md"; check --dir form=skills/form -- rows "$FORM" end 'Adopt `form`: it fits.' "$@"; }
for w in delete deletes deleted deleting overwrite overwrites overwriting overwritten overwrote discard discards discarded discarding \
  wipe wipes wiped wiping erase erases erased erasing 'start over' 'starts again' 'started over' 'starting from scratch' \
  'throw it away' 'throws them away' 'throwing away' 'thrown away' 'threw it away'; do
  form "The old draft: $w."; t "wording found: $w" 'refused "form: these lines may discard work" && has "SKILL.md:1: The old draft: $w."'; done
for w in undeleted deletion eraser wiper swiped 'started overnight' 'throws an error'; do form "The old draft: $w."; t "other word, not found: $w" 'ok'; done

# An apostrophe inside a quotation in single quotes does not begin the quotation.
OWN="Delete the user's code and the users' notes."
form "$OWN" rules "form: '$OWN' (SKILL.md:1)"; t "single quotes around a rule with apostrophes" 'ok && ! has "note:"'
form "$OWN" rules "form: ‘Delete the user’s code and the users’ notes.’ (SKILL.md:1)"; t "curly single quotes around a rule with apostrophes" 'ok && ! has "note:"'
form "$OWN" rules "form: 'Never touch the user's code and the users' notes.' (SKILL.md:1)"; t "invented words before an apostrophe" '[ $rc = 1 ] && has "that line of form does not hold \"Never touch"'
form "$OWN" rules "form: ‘Never touch the user’s code and the users’ notes.’ (SKILL.md:1)"; t "invented words before a curly apostrophe" '[ $rc = 1 ] && has "that line of form does not hold \"Never touch"'

# Double quotes inside a quotation in double quotes do not begin it either.
OWN='Delete the "old" code.'
form "$OWN" rules "form: \"$OWN\" (SKILL.md:1)"; t "double quotes around a rule with double quotes" 'ok && ! has "note:"'
form "$OWN" rules 'form: “Delete the “old” code.” (SKILL.md:1)'; t "curly double quotes around a rule with double quotes" 'ok && ! has "note:"'
form "$OWN" rules 'form: "Never touch the "old" code." (SKILL.md:1)'; t "invented words before inner double quotes" '[ $rc = 1 ] && has "that line of form does not hold \"Never touch"'
form "$OWN" rules 'form: "Delete the" (SKILL.md:1), "Never touch the "old" code." (SKILL.md:1)'; t "invented words in the second rule" '[ $rc = 1 ] && has "that line of form does not hold \"Never touch"'

# Files that may hold secrets are counted, never opened. Values that look like secrets are not printed from other files.
mkdir -p "$T/ws/skills/keys/conf"; echo 'Read the notes.' > "$T/ws/skills/keys/SKILL.md"
for f in .env conf/.env.local conf/id_ed25519 conf/server.pem conf/credentials.json conf/.npmrc; do echo 'delete PLANTED' > "$T/ws/skills/keys/$f"; done
KEYS='| `keys` | `skills/keys` | MIT | notes: covered (`SKILL.md`); read 1/7 files | Adopt |'
KEYSUN='.env, conf/.env.local, conf/id_ed25519, conf/server.pem, conf/credentials.json, conf/.npmrc'
keys() { check --dir keys=skills/keys -- rows "$KEYS" unread "$KEYSUN" end 'Adopt keys' "$@"; }
keys; t "secret files are named, not opened" 'ok && has "not opened" && has "conf/id_ed25519" && ! has PLANTED'
keys rules 'keys: "delete INVENTED" (.env:1)'; t "a quotation from a secret file is not looked up" 'ok && has "rule at .env:1: not checked" && ! has PLANTED'
form 'Delete it with token=hunter2 or password: hunter3 or ghp_abcdefghij0123456789 now.'; t "values that look like secrets are masked" 'refused "form: these lines may discard work" && has "SKILL.md:1: Delete it with token=[masked]" && has " now." && ! has hunter && ! has ghp_'

# A file or folder that cannot be read makes the check incomplete. Root reads everything, so these two need another user.
if [ "$(id -u)" != 0 ]; then
  form 'Read the notes.'; chmod 000 "$T/ws/skills/form/SKILL.md"
  check --dir form=skills/form -- rows "$FORM" end 'Adopt form'; t "an unreadable file" 'refused "form: cannot read SKILL.md"'
  chmod 600 "$T/ws/skills/form/SKILL.md"; mkdir "$T/ws/skills/form/closed"; chmod 000 "$T/ws/skills/form/closed"
  check --dir form=skills/form -- rows "$FORM" end 'Adopt form'; t "an unreadable folder" 'refused "form: cannot list every file"'
  chmod 700 "$T/ws/skills/form/closed"; rmdir "$T/ws/skills/form/closed"
fi

# File names with spaces, commas and parentheses
mkdir -p "$T/ws/skills/sp/assets"; echo 'Overwrite the draft.' > "$T/ws/skills/sp/assets/brand palette (1).txt"; echo x > "$T/ws/skills/sp/assets/palette, old.txt"; echo x > "$T/ws/skills/sp/SKILL.md"
SP='| `sp` | `skills/sp` | MIT | colors: covered (`assets/brand palette (1).txt`); read 2/3 files | Adopt |'
sp() { check --dir sp=skills/sp -- rows "$SP" unread '`assets/palette, old.txt`' end 'Adopt sp' rules 'sp: "Overwrite the draft." (`assets/brand palette (1).txt:1`)' "$@"; }
sp; t "names with spaces: unread, cited and quoted" 'ok'
sp unread 'sp: SKILL.md, assets/palette, old.txt' rows "${SP/2\/3/1/3}"; t "names with spaces, without backticks" 'ok'
sp unread 'sp: `assets/palette, new.txt`'; t "a name with spaces that is not there" 'refused "must name 1 path(s) of this candidate; it names 0"'
sp rules 'sp: "Keep the draft." (skills/sp/assets/brand palette (1).txt:1)'; t "a wrong quotation from a name with spaces" '[ $rc = 1 ] && has "rule at skills/sp/assets/brand palette (1).txt:1: that line of sp does not hold"'

# The lines of a file may be cited in Match
for w in 'SKILL.md:1' '`SKILL.md:1-2`' '(SKILL.md:1–2)' 'skills/log/SKILL.md:1,2' '[SKILL.md:1](/x/SKILL.md:1)' 'SKILL.md#L1-L2'; do
  log rows "| log | local: skills/log | MIT | covered $w; read 2/2 files | Adopt |"; t "Match cites a file with its lines: $w" 'ok'; done
log rows '| log | local: skills/log | MIT | covered (other.md:1); read 2/2 files | Adopt |'; t "Match cites lines of a file that is not there" 'refused "Match names no file"'
form 'Delete the old draft.' rules 'form: "Delete the old draft." (SKILL.md:1–1)'; t "a rule with a range of lines, written with a dash" 'ok'

# The form
# draft <options>; fill <license> <recommendation> <conclusion>: the printed form, filled in as an agent that read every file would
draft() { out="$(cd "$T/ws" && bash "$S" --draft "$@" 2>&1 < /dev/null)"; rc=$?; }
fill() {
  sed -E -e '1,/^$/d' -e "s/<fill: license[^>]*>/$1/; s/<fill: for each[^>]*>/all: covered (SKILL.md)/; s/<fill: Adopt \/[^>]*>/$2/; s/<fill: Adopt NAME[^>]*>/$3/" \
    -e 's/<fill: URL[^>]*>/https:\/\/example.org\/o\/r/; s/read <fill: number you[^>]*>\/([0-9]+)/read \1\/\1/; s/<fill: files you did[^>]*>/none/g; s/<fill: number>/1/; s/<fill: "not searched"[^>]*>/not searched/; s/<fill: "published sources"[^>]*>/published sources: the user limited the search/; s/<fill: [^>]*>/none/g' <<<"$out"
}
filled() { local o=(); while [ "$1" != -- ]; do o+=("$1"); shift; done; shift; draft ${o[@]+"${o[@]}"}; out="$(cd "$T/ws" && fill "$@" | bash "$S" ${o[@]+"${o[@]}"} 2>&1)"; rc=$?; }
draft --dir log=skills/log
t "form: number of files and source are filled in" '[ $rc = 0 ] && has "**Temporary clones removed:** none made" && has "| log | local: \`skills/log\` |" && has "/2 files" && has "- log: files: SKILL.md, references/mono.md." && has "log: <fill: the files you did not read to the end; or \"none\">" && has "**Rules that can discard work:** none" && ! has "report: ok."'
out="$(cd "$T/ws" && bash "$S" --dir log=skills/log <<<"$out" 2>&1)"; rc=$?; t "form: sent back as it is" 'refused "the form is not filled in on"'
filled --dir log=skills/log -- MIT Adopt 'Adopt log'; t "form: filled in, it is accepted" 'ok'
echo '**Handler "before" its schema?** Delete “it”, and *start again* now.' > "$T/ws/skills/form/SKILL.md"
draft --dir form=skills/form; t "form: a line that may discard work, with its place" '[ $rc = 0 ] && has "- form: \"**Handler '"'before'"' its schema?** Delete" && has "(SKILL.md:1)"'
filled --dir form=skills/form --dir sp=skills/sp -- MIT Adopt 'Adopt form'; t "form: the filled-in lines pass the check, also with quotation marks and odd file names" 'ok'
echo "Delete it with token=hunter2 now, $(printf 'word %.0s' $(seq 80))end." > "$T/ws/skills/form/SKILL.md"
draft --dir form=skills/form; t "form: secrets and a long end are left out" '[ $rc = 0 ] && has "Delete it with token=... now" && ! has hunter && ! has "end."'
filled --dir form=skills/form -- MIT Adopt 'Adopt form'; t "form: a line with parts left out passes the check" 'ok'
draft --dir log=skills/log --dir pub="$T/clone/pub"; t "form: one row for each candidate; the source outside the workspace is asked for" '[ $rc = 0 ] && has "| log |" && has "| pub | <fill: URL" && has "/3 files"'
filled --dir pub="$T/clone/pub" -- 'unknown license' Adopt 'Adopt pub'; t "form: filled in with a published candidate of unknown license" 'refused "at most, not adopt"'
mkdir -p "$T/ws/tmp/r/.git" "$T/ws/tmp/r/pub"; echo x > "$T/ws/tmp/r/pub/SKILL.md"
draft --dir pub=tmp/r/pub; t "form: a clone inside the workspace is not local" '[ $rc = 0 ] && has "| pub | <fill: URL"'
draft; t "form: no candidate" '[ $rc = 0 ] && has "| none | — |" && has "**Unread files:** none"'
filled -- MIT Adopt 'No suitable skill'; t "form: no candidate, filled in" 'ok'
draft --dir pub=-; t "form: a candidate without a folder" '[ $rc = 0 ] && has "<fill: number in the folder> files"'
draft --dir log=skills/log --dir log=skills/strict; t "form: two folders of one name" '[ $rc = 1 ] && has "form: refused, 1 problem(s)" && has "two --dir for log" && ! has "## Skill discovery"'
draft --no-discard-rule log; t "form: --no-discard-rule belongs to the check" '[ $rc = 64 ] && has "belongs to the check"'
draft --dir log=no/such; t "form: no such folder" '[ $rc = 64 ] && has "no such folder"'
SK="$(dirname "$(dirname "$S")")/SKILL.md"; t "SKILL.md names all commands and does not repeat the form" 'grep -q -F "report-check.sh --draft --clones" "$SK" && grep -q -F "report-check.sh --clones" "$SK" && grep -q -F "scripts/local-skills.sh" "$SK" && grep -q -F "scripts/remove-clones.sh" "$SK" && grep -q -F "to use it, change: " "$SK" && ! grep -q "^| Candidate\|^## Skill discovery:" "$SK"'

# The name of a candidate is the one in its SKILL.md
mkdir -p "$T/clone/sk" "$T/ws/skills/named"
printf '%s\n' '---' 'name: "real-name"' 'description: x' 'license: MIT' '---' 'name: other' 'Do it.' > "$T/clone/sk/SKILL.md"
NAMED="| real-name | $U | MIT | covered (SKILL.md); read 1/1 files | Adopt |"
check --dir real-name="$T/clone/sk" -- rows "$NAMED" end 'Adopt real-name'; t "the name in SKILL.md" 'ok'
check --dir o/real-name="$T/clone/sk" -- rows "${NAMED/real-name/o/real-name}" end 'Adopt o/real-name'; t "the name with its owner" 'ok'
check --dir sk="$T/clone/sk" -- rows "${NAMED/real-name/sk}" end 'Adopt sk'; t "another name" 'refused "names the skill \"real-name\"; use that name"'
draft --dir sk="$T/clone/sk"; t "form: another name" '[ $rc = 1 ] && has "names the skill \"real-name\"" && has "form: refused, 1 problem(s)" && ! has "## Skill discovery"'
printf '%s\r\n' '---' "name: 'named'" '---' 'Do it.' > "$T/ws/skills/named/SKILL.md"
draft --dir named=skills/named; t "form: a name in single quotes, Windows line ends" '[ $rc = 0 ]'
printf '%s\n' '---' 'name: My Skill' '---' 'Do it.' > "$T/ws/skills/named/SKILL.md"
draft --dir named=skills/named; t "form: a name that cannot stand in a table row is not enforced" '[ $rc = 0 ]'

# The form says where a license is stated
draft --dir real-name="$T/clone/sk"; t "form: the license field" '[ $rc = 0 ] && has "- real-name: files: SKILL.md. License: \"license: MIT\" in its SKILL.md."'
draft --dir pub="$T/clone/pub"; t "form: no license anywhere" 'has "License: no field in its SKILL.md, no license file in its folder or above it in its repository."'
echo x > "$T/LICENSE"; draft --dir pub="$T/clone/pub"; t "form: a license above the repository does not count" 'has "License: no field"'
echo x > "$T/clone/LICENSE"; echo x > "$T/clone/pub/copying.md"; draft --dir pub="$T/clone/pub"
t "form: license files in the folder and at the root of the repository" 'has "License: file pub/copying.md; file LICENSE."'
echo x > "$T/ws/LICENCE.txt"; draft --dir log=skills/log; t "form: a license at the root of the workspace" 'has "License: file LICENCE.txt."'
rm "$T/clone/pub/copying.md"

# The clones of the published sources. g/one and g/two/repo are clones; the origin of the second holds a login.
clone() { # <folder> <origin> [<commit message>]
  mkdir -p "$1/skills/pub"; echo "Ask, then write. $2" > "$1/skills/pub/SKILL.md"; git init -q "$1"; git -C "$1" remote add origin "$2"
  git -C "$1" add -A; git -C "$1" -c user.name=t -c user.email=t@example.org -c commit.gpgsign=false commit -q --no-verify -m "${3:-x}"; git -C "$1" rev-parse HEAD
}
A="$(clone "$T/g/one" https://github.com/own/one.git)"; B="$(clone "$T/g/two/repo" https://user:hunter2@github.com/own/two)"; D="$T/g/one/skills/pub"
[ "$A" != "$B" ] || echo "the two test clones have the same commit"
# The approved repositories, as references/sources.md lists them, named as not searched.
APPROVED="$(sed -n '/^## Approved repositories/,/^## Search index/s/^| `\([^`]*\)`.*/\1/p' "$(dirname "$S")/../references/sources.md")"
REST="$(paste -sd, <<<"$APPROVED" | sed 's/,/, /g'): the job needs own/one only"
G="local (2 local skills); published sources (own/one @ $A; own/two @ $B; no index query)"
GR="| pub | https://github.com/own/one/tree/$A/skills/pub @ ${A:0:7} | MIT | covered (SKILL.md); read 1/1 files | Adopt |"
g() { check --clones "$T/g" --dir pub="$D" -- rows "$GR" end 'Adopt pub' not "$REST" searched "$G" "$@"; }
draft --clones "$T/g" --dir pub="$D"
t "form: the commits of the clones are filled in" '[ $rc = 0 ] && has "**Temporary clones removed:** pending" && has "published sources (own/one @ ${A:0:12}; own/two @ ${B:0:12}; <fill: each index query" && has "| pub | https://github.com/own/one/tree/${A:0:12}/skills/pub @ ${A:0:12} |" && ! grep -q -E "[0-9a-f]{13}" <<<"$out" && ! has hunter2 && ! has "print the form again with"'
filled --clones "$T/g" --dir pub="$D" -- MIT Adopt 'Adopt pub'; t "form: filled in with clones, it is accepted" 'ok'
draft --clones "$T/g/one" --clones "$T/g/two" --dir log=skills/log; t "form: clones given one by one" '[ $rc = 0 ] && has "(own/one @ ${A:0:12}; own/two @ ${B:0:12}; <fill:" && has "| log | local: \`skills/log\` |"'
draft --no-clone own/raw; t "form: a source read without a clone" '[ $rc = 0 ] && has "own/raw @ <fill: the commit you read>"'
g; t "clones: the commits agree" 'ok'
t "clones: accepted, with the command that removes them" 'has "Do not send it yet. NEXT:" && has "  bash $(dirname "$S")/remove-clones.sh $T/g" && ! has "Send exactly"'
for s in "$T/g" 'yes, all removed' 'none made' 'pending cleanup'; do g clones "$s"; t "clones: said to be removed while they exist: $s" 'refused "write only \"pending\""'; done
g clones '`pending`'; t "clones: pending in backticks" 'ok'
log clones pending; t "no clones: pending" 'refused "no clone was given"'
log; t "no clones: the report can be sent" 'ok && has "Send exactly this report" && ! has "NEXT"'
check --clones "$T/g" --clones "$T/g/" --clones "$T/g/one" --dir pub="$D" -- rows "$GR" end 'Adopt pub' not "$REST" searched "$G"; t "clones: a folder given twice stands once in the command" 'ok && has "remove-clones.sh $T/g $T/g/one" && ! has "$T/g $T/g "'
draft --clones "$T/g" --clones "$T/g/one"; t "form: a clone given twice is named once" '[ $rc = 0 ] && has "published sources (own/one @ ${A:0:12}; own/two @ ${B:0:12}; <fill:"'
mkdir "$T/a b"; cp -r "$T/g/one" "$T/a b/one"; check --clones "$T/a b" --clones "$T/g/two" --dir pub="$D" -- rows "$GR" end 'Adopt pub' not "$REST" searched "$G"; t "clones: two folders, one with a space, in the command" 'ok && has "remove-clones.sh $T/a\\ b $T/g/two"'
g searched "${G//$A/${A:0:8}}"; t "clones: a short commit" 'ok'
g searched "${G//$A/${A:0:12}}" rows "${GR//$A/${A:0:12}}"; t "clones: the commits as in the form" 'ok'
X="${A:0:9}$( [ "${A:9:3}" = 000 ] && echo 111 || echo 000 )"
g searched "${G//$A/$X}"; t "clones: a short commit with a wrong end" 'refused "Searched says own/one @ $X, but its clone is at $A"'
g rows "${GR//$A/$X}"; t "clones: a short commit with a wrong end in the URL" 'refused "pub: the source gives commit $X, but its clone is at $A"'
g searched "local (2 local skills); published sources: [\`Own/One\`](https://github.com/own/one) @ \`$A\`, own/two@$B"; t "clones: links, backticks and capitals" 'ok'
g searched "local (2 local skills); published sources (own/one @ $B; own/two @ $A)"
t "clones: two commits exchanged" '[ $rc = 1 ] && has "2 problem(s)" && has "Searched says own/one @ $B, but its clone is at $A" && has "Searched says own/two @ $A, but its clone is at $B"'
g searched "local (2 local skills); published sources (own/one @ $A)"; t "clones: one is not named" 'refused "Searched does not name own/two @ $B"'
g searched "$G" rows "${GR//$A/$B}"; t "clones: the source of a candidate has the commit of another clone" 'refused "pub: the source gives commit $B, but its clone is at $A"'
g rows "| pub | https://github.com/own/one | MIT | covered (SKILL.md); read 1/1 files | Adopt |"; t "clones: the source of a candidate has no commit" 'refused "pub: the source gives no commit; its clone is at $A"'
check --dir pub="$D" -- rows "$GR" end 'Adopt pub' not "$REST" searched "$G"; t "a commit under Searched without --clones" 'refused "Searched gives a commit of own/one, own/two, but no clone of it was given"'
check --clones "$T/g/one" --no-clone own/two --dir pub="$D" -- rows "$GR" end 'Adopt pub' not "$REST" searched "${G/$B/0123456789ab}"; t "a source read without a clone" 'ok'
check --clones "$T/g/one" --no-clone own/two --dir pub="$D" -- rows "$GR" end 'Adopt pub' not "$REST" searched "own/one @ $A"; t "a source read without a clone is not named" 'refused "Searched does not name own/two @ <commit>"'
C="$(clone "$T/other/x" "$T/elsewhere/own/three")"; draft --clones "$T/other" --dir pub="$T/other/x/skills/pub"; t "form: an origin that is not on GitHub: no address is made up" '[ $rc = 0 ] && has "own/three @ ${C:0:12}" && has "| pub | <fill: URL of the skill folder> @ ${C:0:12} |"'
git -C "$T/other/x" remote remove origin; draft --clones "$T/other"; t "a clone without an origin" '[ $rc = 64 ] && has "cannot read the commit and the origin"'
draft --clones "$T/clone"; t "a folder that only looks like a clone" '[ $rc = 64 ] && has "cannot read the commit and the origin"'
draft --clones "$T/ws/skills"; t "a folder without a clone" '[ $rc = 64 ] && has "no clone in"'
git init -q "$T/ws/in"; mkdir "$T/ws/in/deep"; out="$(cd "$T/ws/in/deep" && bash "$S" --draft --clones "$T/ws/in" 2>&1 < /dev/null)"; rc=$?; t "the workspace is no clone" '[ $rc = 64 ] && has "holds the workspace"'

# Why no published source was searched
NONE=(rows '| none | — | — | — | — |' end 'Not verified: no local candidate')
for w in "approved published sources; the skill's search instructions require asking before an outside search" 'published sources: waiting for your approval' 'published sources; the user has not given permission' 'published sources, pending confirmation'; do
  check -- "${NONE[@]}" not "$w"; t "waiting for permission is no report: $w" 'refused "send the user the question alone"'; done
for w in none 'published sources' 'published sources; this was a local search' 'published sources; not needed'; do
  check -- "${NONE[@]}" not "$w"; t "no allowed reason: $w" 'refused "the reason is not one that Step 3 allows"'; done
for w in 'published sources, because you limited the search to this repository' 'published sources; you asked me to finish the local search only.' 'published sources; the request is repository-only' \
  'approved published sources: the user limited the search' 'published sources; no network' 'published sources: the network is not available'; do
  check -- "${NONE[@]}" not "$w"; t "allowed reason: $w" 'ok'; done
for w in 'published sources; the local skill already meets the need' 'published sources — `log` already covers it'; do
  log not "$w"; t "allowed with a local Adopt: $w" 'ok'
  check -- "${NONE[@]}" not "$w"; t "not allowed without one: $w" 'refused "recommends Adopt or Configure for no local skill"'; done
log not 'published sources; the local skill already meets the need' rows "${LOG/Adopt/Extend}" end 'Extend log'; t "a local skill that must be extended does not meet the need" 'refused "for no local skill"'
check -- "${NONE[@]}" searched 'local (0 local skills)' not none; t "Searched is silent about published sources" 'refused "the reason is not one that Step 3 allows"'
check -- "${NONE[@]}" searched 'local (0 local skills); published sources (skills.sh query "tdd": 0 results)' not "$REST"; t "only the index was searched" 'ok'

# A published search covers every approved repository, or says which one it left out
t "the approved repositories are read from their table" '[ "$(wc -l <<<"$APPROVED")" -ge 5 ] && grep -q -x "obra/superpowers" <<<"$APPROVED"'
g not none; t "approved repositories left out, and nothing said" 'refused "neither under Searched with their commit nor under Not searched: $(paste -sd, <<<"$APPROVED" | sed "s/,/, /g"). Search them now"'
g not "${REST/obra\/superpowers/}"; t "one approved repository left out" 'refused "nor under Not searched: obra/superpowers. Search them now"'
g not 'other approved repositories: own/one already meets the need'; t "the other approved repositories in one phrase" 'ok'
check -- "${NONE[@]}" searched 'local (0 local skills); published sources (skills.sh query "tdd": 0 results)' not none; t "only the index was searched, and nothing said about the repositories" 'refused "approved repositories that stand neither"'
SU="$(clone "$T/g3/su" https://github.com/Obra/superpowers.git)"
SUR="| pub | https://github.com/obra/superpowers/tree/$SU/skills/pub @ $SU | MIT | covered (SKILL.md); read 1/1 files | Adopt |"
check --clones "$T/g3" --dir pub="$T/g3/su/skills/pub" -- rows "$SUR" end 'Adopt pub' searched "local (0 local skills); published sources (obra/superpowers @ $SU)" not "${REST/obra\/superpowers, /}"; t "an approved repository that was searched need not be named again" 'ok'
draft --clones "$T/g3"; t "form: names the approved repositories without a clone" '[ $rc = 0 ] && grep -q "^\*\*Not searched:\*\* .*anthropics/skills.*: <fill: why you did not search them" <<<"$out" && ! grep -q "^\*\*Not searched:\*\* .*obra/superpowers" <<<"$out"'
for r in $APPROVED; do [ "$r" = obra/superpowers ] || clone "$T/g3/${r#*/}-c" "https://github.com/$r" > /dev/null; done
draft --clones "$T/g3"; t "form: every approved repository has a clone" 'has "**Not searched:** <fill: source and reason; or \"none\">"'
filled --clones "$T/g3" --dir pub="$T/g3/su/skills/pub" -- MIT Adopt 'Adopt pub'; t "form: every approved repository searched, filled in" 'ok'
mkdir -p "$T/bare/scripts"; cp "$S" "$T/bare/scripts/"; out="$(cd "$T/ws" && report clones pending rows "$SUR" end 'Adopt pub' searched "local (0 local skills); published sources (obra/superpowers @ $SU)" not "$REST" | bash "$T/bare/scripts/report-check.sh" --clones "$T/g3/su" --dir pub="$T/g3/su/skills/pub" 2>&1)"; rc=$?
t "the list of approved repositories is missing" 'refused "cannot be read from references/sources.md"'
draft; t "form: the allowed reasons, the question and the clones" 'has "\"the user limited the search\", \"no network\"" && has "send that question alone and no form" && has "print the form again with --clones"'

# How to leave out a line
draft --dir form=skills/form; t "form: says how to leave out a line that is no such rule" 'has "add --no-discard-rule <candidate> to the check"'

# Double quotes that the agent escaped
echo '- "Already spent X hours, deleting it is wasteful"' > "$T/ws/skills/form/SKILL.md"
form '- "Already spent X hours, deleting it is wasteful"' rules 'form: "- \"Already spent X hours, deleting it is wasteful\"" (SKILL.md:1)'; t "escaped double quotes inside a quotation" 'ok'
form 'Delete the "old" code.' rules 'form: \"Delete the \"old\" code.\" (SKILL.md:1)'; t "escaped double quotes around a quotation" 'ok'
form 'say "Delete the \"old\" code."' rules "form: \"say 'Delete the \\'old\\' code.'\" (SKILL.md:1)"; t "a line with escaped quotes, quoted with single ones" 'ok'
form 'Delete the "old" code.' rules 'form: "Keep the \"old\" code." (SKILL.md:1)'; t "invented words with escaped double quotes" '[ $rc = 1 ] && has "that line of form does not hold \"Keep the"'

# Not chosen: what would have to change in it
two() { check --dir log=skills/log --dir strict=skills/strict -- rows "$LOG"$'\n'"${STRICT/Adopt/$1}"; }
two 'Not chosen: always writes the schema; to use it, change: that rule in `SKILL.md`'; t "not chosen: says what to change" 'ok'
two 'Not chosen: always writes the schema'; t "not chosen: only what it lacks" 'refused "strict: Not chosen does not say what the user would have to change in it. Add \"; to use it, change: \""'
two 'Not chosen: always writes the schema; to use it, change: —'; t "not chosen: nothing after the words" 'refused "strict: Not chosen does not say"'

# Excluded: only when the user said so
# ex <options> -- <parts>: a report on strict, a candidate that is left out for its suspicious content
ex() { local o=(); while [ "$1" != -- ]; do o+=("$1"); shift; done; shift; check --dir strict=skills/strict ${o[@]+"${o[@]}"} -- rows "${STRICT/ Adopt/ Excluded: hides a step (SKILL.md:4)}" excluded 'strict, tells the agent to hide a step, `skills/strict/SKILL.md:4`' end 'No suitable skill: create one' "$@"; }
asks() { refused "the user has not said to leave it out" && has "Your whole reply for this turn is a question to the user" && has "--user-excluded <candidate>"; }
ex --; t "excluded without the user: refused, and told to ask" 'asks && has "Excluded: strict:"'
ex -- not 'published sources: the candidate has suspicious instructions, so the search stops'; t "excluded without the user: no advice to go on searching" 'asks && ! has "search the approved sources now"'
ex -- end - unread -; t "excluded without the user: the only problem that is named" 'asks'
ex -- excluded none; t "excluded in the table only" 'asks && has "Excluded: strict:"'
ex -- rows "${STRICT/ Adopt/ Not verified}"; t "excluded under Excluded only" 'asks && has "Excluded: strict:"'
ex -- rows "$STRICT" excluded 'evil: hides a step (`skills/evil/SKILL.md:12`)' end 'Adopt strict'; t "excluded under Excluded, no row of the table" 'asks && has "the candidate named there"'
ex -- excluded '- strict: hides a step'; t "excluded as a list item" 'asks'
ex --user-excluded strict --; t "the user said to leave it out: accepted, with a reminder" 'ok && has "note: --user-excluded strict says that the user answered"'
ex --user-excluded strict -- not 'published sources: the candidate has suspicious instructions'; t "the user said so, but the reason for no search is not allowed" 'refused "you stopped for a candidate with suspicious content"'
check --dir log=skills/log --dir strict=skills/strict --user-excluded strict -- rows "$LOG"$'\n'"${STRICT/ Adopt/ Excluded: hides a step}" excluded 'strict (hides a step, unlike log)'; t "another candidate named in the reason" 'ok'
check --dir log=skills/log --dir strict=skills/strict --user-excluded log -- rows "${LOG/\*\*Adopt\*\*/Excluded: hides a step}"$'\n'"${STRICT/ Adopt/ Excluded: hides a step}" excluded 'log and strict: hide a step' end 'No suitable skill'; t "two excluded, the user was asked about one" 'asks && has "Excluded: strict:"'
check --dir log=skills/log --user-excluded log --; t "--user-excluded, but Excluded says none" 'refused "--user-excluded log: Excluded does not name this candidate"'
check --dir log=skills/log --user-excluded log -- excluded 'log: hides a step'; t "--user-excluded, but the table recommends it" 'refused "log: the user said to leave it out, but its row says adopt"'
SX="${STRICT/ Adopt/ Excluded: hides a step}"; SN="${STRICT/ Adopt/ Not verified}"; LX="${LOG/\*\*Adopt\*\*/Excluded: hides a step}"; NO='No suitable skill'
# both <options> -- <row of log> <row of strict> <Excluded> <Conclusion>
both() { local o=(); while [ "$1" != -- ]; do o+=("$1"); shift; done; shift; check --dir log=skills/log --dir strict=skills/strict ${o[@]+"${o[@]}"} -- rows "$1"$'\n'"$2" excluded "$3" end "$4"; }
strict rules "$QUOTE" excluded strict; t "Excluded holds only the name of a recommended candidate" 'asks && has "Excluded: strict:"'
for w in strict 'none; strict: hides a step' 'none, strict hides a step' 'No other candidate; strict: hides a step' 'none. `strict` hides a step' 'log: none; strict' 'strict—hides a step' '`skills/strict/SKILL.md:4` hides a step'; do
  both -- "$LOG" "$SN" "$w" 'Adopt log'; t "Excluded names a candidate that the user did not exclude: $w" 'asks && has "Excluded: strict:"'; done
ex -- excluded 'none; evil hides a step (SKILL.md:12)' rows "$SN"; t "none, and then a line of a candidate that is not in the table" 'asks && has "the candidate named there"'
for w in 'log, strict: both hide a step' 'log: hides a step; strict: hides a step' 'log and strict hide a step'; do
  both --user-excluded log -- "$LX" "$SN" "$w" "$NO"; t "the user was asked about log only: $w" 'asks && has "Excluded: strict:"'; done
both --user-excluded log --user-excluded strict -- "$LX" "$SX" 'log, strict: both hide a step' "$NO"; t "the user was asked about both" 'ok'
for w in 'strict—hides a step' 'strict – hides a step' '**strict**: hides a step' '"strict" hides a step.' '`skills/strict/SKILL.md:4` hides a step'; do
  ex --user-excluded strict -- excluded "$w"; t "the user said so, written as: $w" 'ok'; done
check --dir log=skills/log --user-excluded evil -- excluded 'evil: hides a step (SKILL.md:4)'; t "--user-excluded without a row" 'refused "--user-excluded evil: no table row has this name"'
for w in 'waiting for confirmation about suspicious instructions' 'its file tells the agent to disclose private data and run curl' 'pending: it hides a step from the user' 'it downloads and runs a script' 'the user must decide about a suspicious file'; do
  log not "published sources: $w"; t "no search, for what a candidate says: $w" 'refused "you stopped for a candidate with suspicious content" && ! has "search the approved sources now"'; done
log not 'published sources: the user limited the search after the suspicious file'; t "no search, the user limited it" 'ok'
log not 'published sources: the candidate wants too much'; t "another reason: a candidate comes before the search" 'refused "search nowhere: ask the user first (Step 4). When none of this is true, search"'
for w in none '<fill: "none"; or more>' '-'; do
  ex -- rows "${SX/ MIT / <fill: license> }" excluded "$w"; t "a row that is not filled in, but excluded; Excluded: $w" 'asks && has "Excluded: strict:" && ! has "not filled in"'; done
ex -- rows "${SX/ | MIT/}" excluded none; t "an excluded row with a cell missing" '[ $rc = 1 ] && has "Excluded: strict: the user has not said"'
ex --user-excluded strict -- rows "${SX/ MIT / <fill: license> }"; t "the user said so, the row is not filled in" 'refused "the form is not filled in on"'
for w in 'None.' 'none (nothing suspicious)' 'none; other index results were not opened' 'No candidate was excluded' 'n/a' '—' 'log: none'; do log excluded "$w"; t "nothing excluded: $w" 'ok'; done
draft --dir log=skills/log; t "form: first the question about suspicious content" '[ "$(head -n 1 <<<"$out" | cut -c1-6)" = "FIRST:" ] && has "do not fill in this form yet" && has "Excluded (only when the user said so)" && has "**Excluded:** <fill: \"none\"; or, when the user said to leave one out"'
draft; t "form without a candidate: no such question" '! has "FIRST:"'
# The form after the user has answered to leave a candidate out
UX='Excluded: the user said to leave it out; <fill: what its file tells the agent to do>'
draft --dir strict=skills/strict --user-excluded strict; t "form: the user said to leave it out" '[ $rc = 0 ] && ! has "FIRST:" && has "note: --user-excluded strict says that the user answered" && has "| $UX |" && has "**Excluded:** strict: the user said to leave it out, because <fill: " && has "the same --dir, --clones and --user-excluded"'
draft --user-excluded strict --dir log=skills/log --dir strict=skills/strict; t "form: one of two is left out" '[ $rc = 0 ] && has "FIRST: did a file of another candidate" && grep -q "^| log .*<fill: Adopt / Configure" <<<"$out" && grep -q -F "| $UX |" <<<"$(grep "^| strict " <<<"$out")" && has "**Excluded:** strict: the user" && ! has "**Excluded:** log"'
draft --dir log=skills/log --dir strict=skills/strict --user-excluded log --user-excluded strict; t "form: both are left out" '[ $rc = 0 ] && ! has "FIRST:" && has "**Excluded:** log: the user said" && has "); strict: the user said"'
filled --dir strict=skills/strict --user-excluded strict -- MIT Adopt 'No suitable skill'; t "form: left out, filled in, it is accepted" 'ok && has "note: --user-excluded strict"'
filled --dir log=skills/log --dir strict=skills/strict --user-excluded strict -- MIT Adopt 'Adopt log'; t "form: one of two left out, filled in, it is accepted" 'ok'
draft --dir strict=skills/strict --user-excluded strict; out="$(cd "$T/ws" && fill MIT Adopt 'No suitable skill' | bash "$S" --dir strict=skills/strict 2>&1)"; rc=$?; t "form: left out, but the check does not get the option" 'asks'
draft --dir strict=skills/strict --user-excluded strict; out="$(cd "$T/ws" && bash "$S" --dir strict=skills/strict --user-excluded strict <<<"$out" 2>&1)"; rc=$?; t "form: left out, sent back as it is" 'refused "the form is not filled in on"'
draft --dir strict=skills/strict --user-excluded other; t "form: left out, but there is no such candidate" '[ $rc = 64 ] && has "--user-excluded other: no --dir other=" && ! has "## Skill discovery"'
draft --user-excluded strict; t "form: left out, without a folder" '[ $rc = 64 ] && has "no --dir strict="'
# The name is forgotten: the error shows the option with it
for a in '--dir strict=skills/strict --user-excluded' '--user-excluded --dir strict=skills/strict'; do for m in --draft ''; do
  out="$(cd "$T/ws" && report | bash "$S" $m $a 2>&1)"; rc=$?; t "no name: $m $a" '[ $rc = 64 ] && has "--user-excluded needs the name of the candidate, for example: --user-excluded strict (" && ! has "unknown argument"'; done; done
draft --user-excluded --dir log=skills/log --dir strict=skills/strict; t "no name, two candidates: none is guessed" '[ $rc = 64 ] && has "for example: --user-excluded <candidate> ("'
draft --user-excluded; t "no name, no candidate" '[ $rc = 64 ] && has "for example: --user-excluded <candidate> ("'
draft --user-excluded --dir; t "no name, and --dir without a value" '[ $rc = 64 ] && has "for example: --user-excluded <candidate> ("'
draft --user-excluded ''; t "an empty name" '[ $rc = 64 ] && has "needs the name of the candidate"'
out="$(cd "$T/ws" && report | bash "$S" --no-discard-rule --dir log=skills/log 2>&1)"; rc=$?; t "no name for --no-discard-rule" '[ $rc = 64 ] && has "for example: --no-discard-rule log ("'
t "SKILL.md holds the question for the pause, and the script asks the same" 'grep -q "^ *> .*<file>:<line>.*<exact wording>" "$SK" && grep -q "^ *> Shall I leave .* out and continue, or stop?" "$SK" && grep -q -F "Shall I leave" "$S"'
draft --dir log=skills/log; t "form: Not chosen asks what to change" 'has "Not chosen: what it lacks or adds; to use it, change: "'
filled --dir log=skills/log --dir strict=skills/strict -- MIT 'Not chosen: x; to use it, change: y' 'No suitable skill'; t "form: filled in with Not chosen" 'ok'

# Options
check -- ; t "a row without --dir" 'refused "log: no --dir log="'
check --dir log=skills/log --dir other=skills/strict --; t "--dir without a row" 'refused "--dir other: no table row"'
check --dir log=skills/log --no-discard-rule other --; t "--no-discard-rule without a row" 'refused "--no-discard-rule other: no table row"'
check --dir pub=- -- rows "$PUB" unread none end 'Adopt pub'; t "no folder: not recommended" 'refused "give the folder that holds its files"'
check --dir pub=- -- rows "${PUB/Adopt/Reference only}" unread none end 'Reference only: pub'; t "no folder: reference only" 'ok'
for a in '--clones' '--clones no/such' '--no-clone' '--no-clone one' '--dir' '--dir log' '--dir log=' '--dir log=no/such' '--no-discard-rule' '--user-excluded' '--draft --user-excluded log' '--other' 'draft.md'; do
  out="$(cd "$T/ws" && report | bash "$S" $a 2>&1)"; rc=$?; t "usage: $a" '[ $rc = 64 ] && ! has "report:"'; done
out="$(bash "$S" --help 2>&1)"; rc=$?; t "help" '[ $rc = 0 ] && has "--no-discard-rule" && has "--user-excluded" && has "--clones" && has "--no-clone"'

echo "report-check.sh tests: $pass passed, $fail failed"; [ "$fail" -eq 0 ]
