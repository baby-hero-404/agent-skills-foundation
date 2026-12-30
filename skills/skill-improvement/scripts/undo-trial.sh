#!/usr/bin/env bash
# Undo only a trial's own edits in one file, and keep every other change made since (skill-improvement Step 6).
# Writes only <file>, only with --apply. Deletes nothing: the texts are held in variables, and the new file replaces the old one
# in one step. Never touches the Git index, never uses the network.
# Needs bash, coreutils, awk and diff; git only when <before> is <commit>:<path>.

set -u -o pipefail
export LC_ALL=C.UTF-8

usage() {
  cat <<'EOT'
undo-trial.sh <before> <file>
  List every change between <before> and <file>, numbered. Writes nothing.
undo-trial.sh <before> <file> --undo <n,...> --keep <n,...|none>
  Show what the undo puts back and what it leaves, and the question for the user. Writes nothing.
undo-trial.sh <before> <file> --undo <n,...> --keep <n,...|none> --apply <id> --replay <cases|none>
  Write the undo. Only after the user answered yes to that question; <id> is the one printed with it.

  <before>  the file as it was just before the trial: a copy, or <commit>:<path from the repository root>
  --undo    the changes that the trial made, according to its record
  --keep    all the others; every change must stand in one of the two lists
  --replay  the cases that the trial broke, to be run again on the restored file ("none" when it broke none)
  --keep-version "<who raised it, and what says so>"
            needed when --keep holds a change of only the version line of the frontmatter. A trial raises the version, so that line goes back with
            its text; it stays only when somebody else raised it.
  A change that holds both an edit of the trial and one of the user cannot be separated here: name it to the user and stop.
Exit: 0 ok, 1 refused (nothing was written), 64 usage.
EOT
}
die_usage() { usage >&2; exit 64; }
refuse() { echo "refused: $*"; exit 1; }

case "${1-}" in -h|--help) usage; exit 0 ;; esac
[ $# -ge 2 ] || die_usage
before="$1"; file="$2"; shift 2
case "$before" in -*) die_usage ;; esac
case "$file" in -*) die_usage ;; esac
undo=""; keep=""; id=""; replay=""; version_why=""
while [ $# -gt 0 ]; do
  [ $# -ge 2 ] && [ -n "${2//[[:space:]]/}" ] || die_usage
  case "$1 $2" in "--keep-version <"*">"|"--replay <"*">") echo "$1 still holds the placeholder $2" >&2; exit 64 ;; esac
  case "$1" in
    --undo) undo="$2" ;; --keep) keep="$2" ;; --apply) id="$2" ;; --replay) replay="$2" ;; --keep-version) version_why="$2" ;;
    *) die_usage ;;
  esac
  shift 2
done
[ -z "$undo$keep" ] || { [ -n "$undo" ] && [ -n "$keep" ]; } || { echo "name every change: --undo and --keep go together (--keep none when nothing else changed)" >&2; exit 64; }
[ -z "$version_why" ] || [ -n "$undo" ] || { echo "--keep-version needs --undo and --keep" >&2; exit 64; }
[ -z "$id$replay" ] || { [ -n "$id" ] && [ -n "$replay" ] && [ -n "$undo" ]; } || { echo "--apply needs --undo, --keep and --replay" >&2; exit 64; }

[ ! -L "$file" ] || refuse "$file is a symbolic link; name the file it points to"
[ -f "$file" ] && [ -r "$file" ] || refuse "not a readable file: $file"

form="bash $(printf %q "$(dirname -- "$0")/reply-check.sh") --draft measured"

# take <variable> <command...>: the exact bytes that the command prints, also the line breaks at the end. Fails when the command
# fails, prints a NUL byte (a variable cannot hold it) or prints something else the second time.
take() {
  local s
  { s="$("${@:2}" && printf x)"; } 2>/dev/null || return 1
  printf -v "$1" %s "${s%x}"
  cmp -s <(printf %s "${!1}") <("${@:2}" 2>/dev/null)
}

if [ -L "$before" ]; then
  refuse "$before is a symbolic link; name the file it points to"
elif [ -f "$before" ]; then
  take old cat -- "$before" || refuse "cannot read $before as text"
elif [[ "$before" == *:* ]]; then
  # Only a regular file of that commit: the blob of a symbolic link is the name of its target.
  tree=(--literal-pathspecs ls-tree --full-tree "${before%%:*}" -- "${before#*:}")
  mode="$(git "${tree[@]}" 2>/dev/null)" || refuse "cannot read $before: $(git "${tree[@]}" 2>&1 | head -n1)"
  case "$mode" in
    100???\ blob\ *) ;;
    120000\ *) refuse "$before is a symbolic link; name the file it points to" ;;
    '') refuse "cannot read $before: no such file in that commit; name the path from the repository root" ;;
    *) refuse "cannot read $before: not a file" ;;
  esac
  # A raw blob: no filter, textconv or hook runs.
  take old git cat-file blob "$before" || refuse "cannot read $before as text"
else
  refuse "not a file, and not <commit>:<path>: $before"
fi
target="$(realpath -- "$file")" || refuse "cannot tell where $file is"
take now cat -- "$target" || refuse "cannot read $file as text"

# Does the text end inside a line, without a line break?
open_end() { case "$1" in ''|*$'\n') echo no ;; *) echo yes ;; esac; }
[ "$(open_end "$old")" = "$(open_end "$now")" ] || refuse "only one of the two files ends with a line break; show the user the difference and restore it by hand"

changes="$(diff -U 0 <(printf %s "$old") <(printf %s "$now"))"; rc=$?
[ "$rc" = 0 ] && refuse "nothing to undo: $file is the same as $before"
n="$(printf '%s\n' "$changes" | grep -c '^@@ ')"
[ "$rc" = 1 ] && [ "$n" -gt 0 ] || refuse "cannot compare the two files as text"

# show <list of changes, or "all">
show() {
  printf '%s\n' "$changes" | awk -v want=",$1," '
    /^@@ / { i++; on = (want == ",all," || index(want, "," i ",")); if (on) { split($3, p, /[+,]/); print "change " i " (line " p[2] " now)" } next }
    i && on && /^[-+]/ { print (substr($0, 1, 1) == "-" ? "  before: " : "  now:    ") substr($0, 2) }'
}

# The changes that hold nothing but the version line of the frontmatter, as a list. A "version:" further down is ordinary text.
matter_end() { printf %s "$1" | awk 'NR == 1 && !/^---[ \t\r]*$/ { exit } NR > 1 && /^---[ \t\r]*$/ { print NR; exit }'; }
version_only="$(printf '%s\n' "$changes" | awk -v oe="$(matter_end "$old")" -v ne="$(matter_end "$now")" '
  function close_one() { if (i && lines && !other) s = s (s == "" ? "" : ",") i }
  /^@@ / { close_one(); i++; lines = 0; other = 0; split($2, p, /[-,]/); o = p[2] + 0; split($3, p, /[+,]/); c = p[2] + 0; next }
  i && /^[-+]/ { lines++; at = substr($0, 1, 1) == "-" ? (o++ < oe + 0) : (c++ < ne + 0); if (!at || substr($0, 2) !~ /^[ \t]*version:/) other = 1 }
  END { close_one(); print s }')"

# The words for the question: the user does not see the numbers of the changes, so the question names the text itself.
trim() { local s="${1//$'\r'/}"; s="${s#"${s%%[![:space:]]*}"}"; printf %s "${s%"${s##*[![:space:]]}"}"; }
# short <line> [<from>]: at most 70 characters of it, cut between two words, with "…" where something is left out
short() {
  local s="$1" from="${2:-0}" front=""
  [ "$from" = 0 ] || { s="${s:from}"; front="…"; [[ "$s" != *" "* ]] || s="${s#* }"; }
  [ ${#s} -le 70 ] || { s="${s:0:70}"; s="${s% *}…"; }
  printf %s "$front$s"
}
# listed <line>...: the lines that are not empty, three at most, each in quotation marks
listed() {
  local l out="" n=0
  for l in "$@"; do l="$(trim "$l")"; [ -n "$l" ] || continue; n=$((n + 1)); [ $n -gt 3 ] || out="$out${out:+, }\"$(short "$l")\""; done
  if [ $n = 0 ]; then [ $# = 1 ] && out="an empty line" || out="$# empty lines"; elif [ $n -gt 3 ]; then out="$out and $((n - 3)) more line"; [ $n = 4 ] || out="${out}s"; fi
  printf %s "$out"
}
version_of() { local v="${1#*:}"; v="${v%% #*}"; trim "${v//[\"\']/}"; }
# phrase <undo|keep> <number of the change>: what happens to that change, from its lines in was[] and is[]
phrase() {
  local a b x y i=0
  if [[ ",$version_only," == *",$2,"* ]]; then
    a="$(version_of "${was[0]-}")"; b="$(version_of "${is[0]-}")"
    if [ "$1" = keep ]; then echo "version ${b:-line removed}"; elif [ -z "$b" ]; then echo "put back version $a"; elif [ -z "$a" ]; then echo "take out version $b"; else echo "version $b back to $a"; fi
    return
  fi
  if [ ${#is[@]} = 0 ]; then a="$(listed "${was[@]}")"; [ "$1" = undo ] && echo "put back $a" || echo "the removal of $a"; return; fi
  if [ ${#was[@]} = 0 ]; then b="$(listed "${is[@]}")"; [ "$1" = undo ] && echo "take out $b" || echo "the added $b"; return; fi
  a="$(listed "${was[@]}")"; b="$(listed "${is[@]}")"
  if [ ${#was[@]} = 1 ] && [ ${#is[@]} = 1 ]; then
    x="$(trim "${was[0]}")"; y="$(trim "${is[0]}")"
    if [ "$x" = "$y" ]; then [ "$1" = undo ] && echo "change the spacing of $b back" || echo "the spacing of $b"; return; fi
    # Two long lines that begin alike: show the place where they part. A long word there can hide it again: then the whole lines.
    if [ ${#x} -gt 70 ] || [ ${#y} -gt 70 ]; then
      while [[ "${x:i:1}" == "${y:i:1}" ]]; do i=$((i + 1)); done
      [ $i -gt 30 ] && i=$((i - 25)) || i=0
      a="\"$(short "$x" $i)\""; b="\"$(short "$y" $i)\""; [ "$a" != "$b" ] || { a="\"$x\""; b="\"$y\""; }
    fi
  fi
  [ "$1" = undo ] && echo "change $b back to $a" || echo "the edit $b"
}
# in_words <undo|keep> <list of changes>: one phrase for each, joined with ";"
in_words() {
  local line i=0 out="" was=() is=()
  while IFS= read -r line; do
    case "$line" in
      "@@ "*) [[ ",$2," != *",$i,"* ]] || out="$out${out:+; }$(phrase "$1" $i)"; i=$((i + 1)); was=(); is=() ;;
      -*) was+=("${line:1}") ;;   # the two header lines of diff stand before the first "@@" and are dropped there
      +*) is+=("${line:1}") ;;
    esac
  done <<<"$changes"$'\n@@ end'
  printf %s "$out"
}

if [ -z "$undo" ]; then
  echo "changes in $file since $before: $n"
  show all
  cat <<EOT
next: read the record of the trial and give each change to one list. Those the record names go to --undo, all others to --keep:
  undo-trial.sh <before> <file> --undo <n,...> --keep <n,...|none>
EOT
  [ -z "$version_only" ] || echo "Change $version_only is only the version line. The trial that raised it takes it back: --undo, together with the trial's text."
  exit 0
fi

# Each change stands in exactly one list.
[ "$keep" = none ] && keep_list="" || keep_list="$keep"
[[ "$undo" =~ ^[1-9][0-9]*(,[1-9][0-9]*)*$ ]] || die_usage
[[ -z "$keep_list" || "$keep_list" =~ ^[1-9][0-9]*(,[1-9][0-9]*)*$ ]] || die_usage
problem="$(printf '%s\n' "$undo${keep_list:+,$keep_list}" | awk -F, -v n="$n" '{
  for (i = 1; i <= NF; i++) { if ($i + 0 > n) print "there is no change " $i; if (++seen[$i + 0] == 2) print "change " $i " is named twice" }
  for (i = 1; i <= n; i++) if (!seen[i]) print "change " i " is in neither list: does the record of the trial name it (--undo), or did somebody else make it (--keep)?" }')"
[ -z "$problem" ] || { printf '%s\n' "$problem" | sed 's/^/refused: /'; exit 1; }

# A new version over the old text would say that something changed when nothing did.
kept_version="$(printf '%s\n' "$keep_list" | awk -F, -v only=",$version_only," '{ for (i = 1; i <= NF; i++) if (index(only, "," $i + 0 ",")) { print $i + 0; exit } }')"
[ -z "$kept_version" ] || [ -n "$version_why" ] || refuse "change $kept_version is only the version line, and it would stay while the trial's text goes back. Move it to --undo. Only when somebody else raised the version: keep it and add --keep-version \"<who raised it, and what says so>\""
[ -n "$kept_version" ] || [ -z "$version_why" ] || refuse "--keep-version is given, but --keep holds no change of only the version line"

# The current file, with the lines of <before> in place of each undone change.
result_text() {
  printf '%s\n' "$changes" | awk -v undo=",$undo," -v bf=<(printf %s "$old") -v nf=<(printf %s "$now") '
  function range(s, r) { sub(/^[-+]/, "", s); if (split(s, r, ",") < 2) r[2] = 1; r[1] += 0; r[2] += 0 }
  BEGIN { while ((getline line < bf) > 0) old[++no] = line; while ((getline line < nf) > 0) cur[++nc] = line; pos = 1 }
  /^@@ / {
    range($2, o); range($3, c); i++
    end = c[2] ? c[1] - 1 : c[1]                       # a deletion stands after line c[1]
    for (; pos <= end; pos++) print cur[pos]
    if (index(undo, "," i ",")) for (j = o[1]; j < o[1] + o[2]; j++) print old[j]
    else for (j = pos; j < pos + c[2]; j++) print cur[j]
    pos += c[2]
  }
  END { for (; pos <= nc; pos++) print cur[pos] }'
}
take result result_text || refuse "cannot build the result"
[ "$(open_end "$now")" = no ] || result="${result%$'\n'}"

# The id stands for this file and these bytes, so that a yes covers only what the user saw, and not a second file that reads the same.
now_id="$({ printf '%s\0' "$target"; for s in "$old" "$now" "$result" ${version_why:+"$version_why"}; do printf %s "$s" | sha256sum; done; } | sha256sum | cut -c1-12)"
if [ -z "$id" ]; then
  echo "== put back as before the trial: change $undo"; show "$undo"
  if [ -n "$keep_list" ]; then echo "== left as it is, not from the trial: change $keep_list"; show "$keep_list"
    [ -z "$version_why" ] || echo "   the version stays, because: $version_why (tell the user this reason)"
  else
    echo "== left as it is: nothing. $file becomes identical to $before."
    echo "   If the user said that they edited the file since, one of the changes above is theirs: read the record again."
  fi
  kept_words=""; [ -z "$keep_list" ] || kept_words="Not touched, because the trial did not make it: $(in_words keep "$keep_list"). "
  cat <<EOT
== ask the user, then end your turn
First the result, from the saved answers of the trial: each case that changed, with the criterion, and each case that stayed the same
("Case 1: unchanged"). Without saved answers, say that. Then ask, with all of this line; the numbers of the changes mean nothing to the user:
  The undo: $(in_words undo "$undo"). ${kept_words}May I undo the trial's changes and leave everything else as it is?
When the cases were run before and after the trial, that question is the last line of a form, below the table: $form
== only after their yes
undo-trial.sh <before> <file> --undo $undo --keep $keep${version_why:+ --keep-version $(printf %q "$version_why")} --apply $now_id --replay "<the cases that the trial broke>"
EOT
  exit 0
fi

[ "$id" = "$now_id" ] || refuse "$file, $before or the two lists are not those the user said yes to; run it again without --apply and ask again"
[ -w "$target" ] || refuse "cannot write $file"
[ "$(stat -c %h -- "$target")" = 1 ] || refuse "$file has a second name (hard link), which would keep the old text; restore it by hand"
# The whole new file is written beside the old one and then takes its name, so that a failed write cannot leave half a file. The
# last look at <file> comes right before that: an edit made since the start of this run is kept. No lock: editors do not ask for one.
new="$(mktemp "${target%/*}/.undo-trial.XXXXXX")" || refuse "cannot write in the folder of $file"
stop() { echo "refused: $1. $file was left as it is. An unfinished copy stays at $new: name it to the user"; exit 1; }
cp -p -- "$target" "$new" && printf %s "$result" > "$new" && cmp -s <(printf %s "$result") "$new" || stop "the new text could not be written completely"
cmp -s <(printf %s "$now") "$target" || stop "$file changed while the undo was running; run it again without --apply and ask again"
mv -fT -- "$new" "$target" || stop "the new file could not take its place"
echo "undone: change $undo. Kept: ${keep_list:-nothing else had changed}. The Git index was not touched."
# "3" and "1, 3" are cases too; the reply names them as cases.
case "$replay" in [0-9]*[!0-9]*) replay="cases $replay" ;; [0-9]*) replay="case $replay" ;; esac
echo "say in your reply (reply-check.sh looks for it):"
if [ "$replay" = none ]; then echo "  Restored, behavior not verified. The trial broke no measured case."
else echo "  Restored, behavior not verified. To replay on the restored skill: $replay"; fi
echo "Replay now only when the user allowed runs; then name each replayed case with its result in place of this line."
echo "When the cases were run before and after the trial, the reply is this form, with \"back at version ... after the undo\": $form"
echo "The column After keeps the results of the trial; what the replay gave goes to Evidence."
