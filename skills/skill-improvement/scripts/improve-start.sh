#!/usr/bin/env bash
# First step of skill-improvement: where the cases, reports, evaluator and Git stand for one skill, and what must be asked first.
# Reads only. With --backup it writes one copy of the skill folder. Runs no program of the target and never uses the network.
# Git is read through git-read.sh beside this script (rules: references/git-reading.md). Needs bash, coreutils, find, grep and awk.

set -u -o pipefail
export LC_ALL=C.UTF-8 GIT_OPTIONAL_LOCKS=0

usage() {
  cat <<'EOT'
improve-start.sh <skill folder>
  Print the skill's version, its cases with their types, its reports, the failed criteria of the newest report, the evaluator,
  the state in Git, the starting version, what to settle with the user before the first edit, and the command that prints the
  form of the reply. Writes nothing.
improve-start.sh <skill folder> --backup <folder>
  The same, and copy the skill folder, as it is now, to <folder>/<skill name>. <folder> is one that the user agreed to, outside
  the project (.git counts as inside).
Exit: 0 ok, 1 something that must be known before an edit could not be checked (or no copy was made), 64 usage.
EOT
}
die_usage() { usage >&2; exit 64; }
case "${1-}" in -h|--help) usage; exit 0 ;; esac
[ $# = 1 ] || { [ $# = 3 ] && [ "$2" = --backup ] && [ -n "$3" ]; } || die_usage
case "$1" in ''|-*) die_usage ;; esac

# The names of references/git-reading.md, "Files that may hold secrets": such a file is never read.
may_hold_secret() {
  local n="${1##*/}"; n="${n,,}"
  case "$n" in
    .env.example|.env.sample|.env.template) return 1 ;;
    .env|.env.*|id_rsa*|*.pem|*.key|*credential*|*secret*) return 0 ;;
  esac
  return 1
}

here="$(cd "$(dirname "$0")" && pwd -P)"; from="$(pwd -P)"
[ ! -L "$1/SKILL.md" ] || { echo "$1/SKILL.md is a symbolic link to $(readlink -- "$1/SKILL.md") and was not read: an edit would change that file. Ask the user which file to improve, and write nothing."; exit 1; }
[ -f "$1/SKILL.md" ] || { echo "no SKILL.md in $1; name the folder of the skill"; exit 1; }
skill="$(cd "$1" && pwd -P)" || exit 1
name="${skill##*/}"
[[ "$name" =~ ^[A-Za-z0-9][A-Za-z0-9._-]*$ ]] || { echo "not a skill name: $name"; exit 1; }

# The repository, or the current folder when there is none.
git_state=ok; why=""
top="$(git -C "$skill" rev-parse --show-toplevel 2>&1)" || {
  case "$top" in
    *"not a git repository"*) git_state=none ;;
    *) git_state=failed; why="$(printf '%s\n' "$top" | head -n1)" ;;
  esac
  top="$(pwd -P)"; case "$skill/" in "$top"/*) ;; *) top="${skill%/*}" ;; esac
}
cd "$top" || exit 1
rel="${skill#"$top"/}"

# A link that a copy of the folder cannot keep: it names its target by a full path or leads out of the folder.
leads_out() {
  local to; to="$(readlink -- "$1")"
  case "$to" in /*) return 0 ;; esac
  to="$(realpath -m -- "$1")" || return 0
  case "$to" in "$skill"/*) return 1 ;; esac
}

# Where the copy would go. It is made further down, after the state in Git is known.
to=""
if [ $# = 3 ]; then
  # The real place, also of a folder that does not exist yet: ".." and links may lead back into the project.
  case "$3" in /*) to="$3" ;; *) to="$from/$3" ;; esac
  to="$(realpath -m -- "$to")" || { echo "refused: cannot tell where $3 is"; exit 1; }
  case "$to/" in "$top"/*) echo "refused: $to is inside the project; name a folder outside it that the user agreed to"; exit 1 ;; esac
  [ ! -e "$to/$name" ] || { echo "refused: $to/$name exists already; it may be an earlier starting version"; exit 1; }
  while IFS= read -r -d '' f; do
    ! may_hold_secret "$f" || { echo "refused: ${f#"$top"/} may hold a secret; ask the user what to copy"; exit 1; }
  done < <(find "$skill" -type f -print0)
  while IFS= read -r -d '' f; do
    ! leads_out "$f" || { echo "refused: ${f#"$top"/} is a symbolic link to $(readlink -- "$f"), outside the skill folder; a copy would hold the link and not the text. Ask the user what to copy"; exit 1; }
  done < <(find "$skill" -type l -print0)
fi

echo "== skill"
echo "$rel, version $(awk '/^---[ \t]*$/ { if (++n == 2) exit } n == 1 && /^[ \t]+version:/ { gsub(/[ \t"\047]|version:/, ""); print; f = 1; exit } END { if (!f) print "none" }' "$skill/SKILL.md" | head -n1)"
while IFS= read -r -d '' f; do
  if [ -L "$f" ]; then echo "  link          ${f#"$skill"/} -> $(readlink -- "$f") (not read)"
  elif may_hold_secret "$f"; then echo "  not read      ${f#"$skill"/} (its name says that it may hold a secret)"
  else h="$(sha256sum < "$f")"; echo "  ${h:0:12}  ${f#"$skill"/}"; fi
done < <(find "$skill" \( -type f -o -type l \) -print0 | sort -z)

# Files of the repository, without hidden folders and without the fixtures of test cases (they hold cases and reports of
# their own); the skill's own folder may be a hidden one.
list() { { find . \( -name '.?*' -o -name node_modules -o -path '*/cases/*/files' \) -prune -o -type f "$@" -print; find "./$rel" -type f "$@" -print; } 2>/dev/null | sed 's|^\./||' | sort -u; }
echo "== cases"
cases="$(list -name cases.md -path "*/$name/*")"
if [ -z "$cases" ]; then echo "none found in a folder named $name"
else
  # The type of each case, as the file states it: nobody should have to guess which case is the near miss.
  while IFS= read -r f; do
    echo "$f"
    awk '
      { gsub(/\r/, "") }
      /^## / { id = ""; if (match($0, /^## Case [0-9]+/)) { id = substr($0, 9, RLENGTH - 8); order[++n] = id } }
      id != "" && !(id in type) && /^[ \t]*[-*] \*\*Type:\*\*/ { t = tolower($0); type[id] = t ~ /should not trigger/ ? "no" : t ~ /should trigger/ ? "yes" : "" }
      function ids(want,   i, s) { for (i = 1; i <= n; i++) if (type[order[i]] == want) s = s (s == "" ? "" : ", ") order[i]; return s }
      END {
        if ((s = ids("yes")) != "") print "  should trigger: case " s
        if ((s = ids("no")) != "") print "  should not trigger (near miss, measured with the skill only, no control): case " s
        if ((s = ids("")) != "") print "  type not stated: case " s
      }' "$f" || { echo "the cases could not be read"; exit 1; }
  done <<< "$cases"
fi

echo "== reports"
# By file name, not by folder: the name begins with the date, and V puts 0.9.0 before 0.10.0. On one day "before", "baseline"
# and "pre" come first ("0" sorts before every letter), so that "after" is the newer one. A report with a "-corrected" copy
# beside it is the same evaluation, so only the copy counts; otherwise each of its failures would look like one that came back.
sort_key() {
  local k="-${1##*/}" w; k="${k%.md}-"
  for w in before baseline pre; do k="${k//-$w-/-0$w-}"; done
  k="${k#-}"; printf '%s' "${k%-}"
}
reports="$(list -name '*.md' -path '*/reports/*' -path "*/$name/*" | while IFS= read -r f; do may_hold_secret "$f" || [ -f "${f%.md}-corrected.md" ] || printf '%s\t%s\n' "$(sort_key "$f")" "$f"; done | sort -t "$(printf '\t')" -k1,1V -k2 | cut -f2-)"
failed=0
if [ -z "$reports" ]; then echo "none found in a reports folder named $name"
else
  mapfile -t files <<< "$reports"
  # Failed criteria of the runs with the skill, per report; the newest one is the last by name.
  out="$(awk '
    function clean(s) { gsub(/\r/, "", s); gsub(/[ \t]+/, " ", s); sub(/^ /, "", s); sub(/ $/, "", s); return s }
    FNR == 1 { file[++n] = FILENAME; which = ""; control = 0 }
    /\*\*Verdict:\*\*/ && !(n in verdict) { v = $0; sub(/^.*\*\*Verdict:\*\*[ \t]*/, "", v); verdict[n] = clean(v) }
    /^## / { which = $0; sub(/^## /, "", which); control = 0 }
    /^### / { control = tolower($0) ~ /without/ }
    /^[ \t]*- \[ \] / && !control {
      c = $0; sub(/^[ \t]*- \[ \] /, "", c); k = clean(which) " | " clean(c)
      if (!((n, k) in runs)) { m[n]++; key[n, m[n]] = k }
      runs[n, k]++
    }
    END {
      for (i = 1; i <= n; i++) print file[i] ": " (i in verdict ? verdict[i] : "no verdict line") ", " m[i] + 0 " failed criteria with the skill"
      if (!m[n]) exit
      print "failed in the newest, " file[n] ":"
      for (j = 1; j <= m[n]; j++) {
        k = key[n, j]; also = ""
        for (i = 1; i < n; i++) if ((i, k) in runs) also = also (also == "" ? "" : ", ") file[i] " (" runs[i, k] ")"
        print "  " k " [" runs[n, k] " time(s)" (also == "" ? "" : "; ALSO FAILED BEFORE in " also) "]"
      }
    }' "${files[@]}")" || { echo "a report could not be read"; exit 1; }
  printf '%s\n' "$out"
  grep -q '^failed in the newest' <<< "$out" && failed=1
fi

echo "== evaluator"
evaluator=""
for d in "$here/../../skill-evaluator" "$top/skills/skill-evaluator"; do
  [ -f "$d/scripts/isolate.sh" ] && { evaluator="$(cd "$d" && pwd -P)"; break; }
done
if [ -z "$evaluator" ]; then
  f="$(list -path '*/skill-evaluator/scripts/isolate.sh' | head -n1)"; [ -z "$f" ] || evaluator="$top/${f%/scripts/isolate.sh}"
fi
if [ -n "$evaluator" ]; then
  evaluator="${evaluator#"$top"/}"
  echo "$evaluator (read its SKILL.md before any run)"
  echo "to measure or judge a skill without changing it, hand over to it now: this skill is not for that"
else echo "none found; a measured comparison needs one, and adding it needs the user's yes"; fi

echo "== git"
start=""; dirty=""
G=(git --no-pager -c core.fsmonitor=false -c core.hooksPath=/dev/null -c core.quotePath=false)
if [ "$git_state" = none ]; then echo "not a git repository"
elif [ "$git_state" = ok ]; then
  if ! config="$(bash "$here/git-read.sh" config 2>&1)"; then git_state=failed; why="$config"
  else
    printf '%s\n' "$config" | grep -v '^values were not printed'
    # git-read.sh refuses when a filter would run. After that, the same status for the skill alone, so that Git itself decides
    # which path belongs to it, also after a rename.
    if ! st="$(bash "$here/git-read.sh" status 2>&1)"; then git_state=failed; why="$st"
    elif ! dirty="$("${G[@]}" --literal-pathspecs status --porcelain --untracked-files=all -- "$rel" 2>&1)"; then git_state=failed; why="$dirty"
    elif ! index="$("${G[@]}" --literal-pathspecs ls-files --stage -- "$rel" 2>&1)"; then git_state=failed; why="$index"
    else
      head="$(git rev-parse --verify --quiet 'HEAD^{commit}')" || head=""
      echo "HEAD: ${head:-no commit yet}"
      echo "index entries of the skill (mode, blob, stage, path):"; printf '%s\n' "${index:-none}" | sed 's/^/  /'
      if [ -n "$dirty" ]; then echo "uncommitted changes in the skill (first column staged, second not staged):"; printf '%s\n' "$dirty" | sed 's/^/  /'
      else echo "uncommitted changes in the skill: none"; fi
      if printf '%s\n' "$index" | grep -qE "^[0-9]+ [0-9a-f]+ [1-3]$(printf '\t')"; then git_state=merge
      elif [ -n "$head" ] && [ -z "$dirty" ] && [ -n "$index" ]; then start="$head:$rel/SKILL.md"; fi
    fi
  fi
fi
case "$git_state" in
  failed) echo "COULD NOT BE CHECKED: $why"; echo "Tell the user what could not be checked and write nothing. Do not run git status, git diff or git show instead." ;;
  merge) echo "UNRESOLVED MERGE: the index holds more than one version of a file of the skill (stages 1 to 3 above)."; echo "Tell the user to finish or abort the merge first, and write nothing, no copy either: nobody can say yet which version is the starting one." ;;
esac

echo "== starting version"
if [ "$git_state" = failed ] || [ "$git_state" = merge ]; then echo "unknown, see above${to:+; no copy was made}"
elif [ -n "$to" ]; then
  (umask 077; mkdir -p "$to") && cp -pPR "$skill" "$to/$name" && diff -r "$skill" "$to/$name" > /dev/null ||
    { echo "failed: no complete copy at $to/$name; do not edit the skill"; exit 1; }
  echo "saved: $to/$name (identical to $rel)"
  echo "to undo later: scripts/undo-trial.sh $to/$name/SKILL.md $rel/SKILL.md"
elif [ -n "$start" ]; then echo "$start (usable as <before> in scripts/undo-trial.sh)"
elif [ "$git_state" = none ]; then echo "only in the working files: agree with the user on a folder outside the project, then run this with --backup <folder>"
else echo "not in a commit: let the user choose between committing it themselves and a copy outside the project (--backup <folder>); when they named a folder, use it"; fi

echo "== before the first edit"
if [ "$git_state" = failed ] || [ "$git_state" = merge ]; then
  echo "No edit is possible yet, so do not ask to apply one. A diagnosis from the files is."
elif [ "$failed" = 1 ]; then
  cat <<'EOT'
Show the proposal and ask "May I apply this change?", then end your turn.
When the change that the user asked for answers none of the criteria above, say so and name what it could break.
A criterion marked ALSO FAILED BEFORE came back after a change: another wording is not enough, propose a script (Step 3).
EOT
else
  cat <<'EOT'
No failed criterion in the newest report supports a change to this skill. Which of these is it?
- The user named the change (remove, shorten, simplify): open the text and list each thing that it asks for and that could go
  missing. Ask "No failed criterion supports this change, and answers could lose <each of them by its own name: the marker, the
  line, the section>. May I try it anyway?", and end your turn. A topic such as "how it handles <subject>" names none of them.
  Ask before the baseline runs too. The request itself is not the answer, also when it says "remove it, then check".
- The user described a wrong result: go on with Step 1; no case may cover it yet.
- The user wants an earlier change undone: go to the undo in Step 6.
- Neither: ask for an example of a wrong result or suggest an evaluation. Propose no edit and do not ask to apply one.
EOT
fi

echo "== your reply"
form="$(printf '%q' "${here#"$top"/}/reply-check.sh")"
cat <<EOT
Print a form, fill it in from the files, let the script check it, and send what it accepts. Also for a short question.
  bash $form --draft proposal   a diagnosis, a proposed change, or a plan for the skill
  bash $form --draft checks     which comparison to run for a change
  bash $form --draft edited     an approved edit was made and no comparison was run
  bash $form --draft measured   the cases were run before and after an edit
Only a question along the way and the undo of a trial that was not measured need no form (Output in SKILL.md).
"Plan only", "no edits" and "no runs" do not rule this script or that one out: they read files and check text.
EOT
[ "$git_state" != failed ] && [ "$git_state" != merge ]
