#!/usr/bin/env bash
# Print the form of a completed discovery report (skill-discovery Step 6), and check the filled-in form against the candidates'
# folders before it is sent. Reads the files of the folders given with --dir and, for a check, the report from standard input. Writes nothing, runs nothing from those
# folders, never uses the network. Needs bash, coreutils, find, grep and awk.

set -u -o pipefail
export LC_ALL=C.UTF-8

usage() {
  cat <<'EOT'
report-check.sh --draft [--dir <candidate>=<its folder>]...
  Prints the form of the report with one row for each --dir, its number of files and its lines that may discard work, and
  above the form its files and where it states a license.
  Without --dir: the form for a search that found no candidate.
report-check.sh [--dir <candidate>=<its folder>]... [--no-discard-rule <candidate>]... < report.md
  Checks the filled-in form.
  Give one --dir for each row of the candidate table (none for a row "none"), while the temporary clones still exist.
  <candidate>                the name in the SKILL.md of the folder; <owner>/<name> when two candidates have the same name
  --dir <candidate>=-        no folder on this machine; accepted only for a candidate that you do not recommend
  --no-discard-rule <name>   you read every line listed for this candidate; none that you do not quote tells the agent to
                             discard the user's work
  Refuses:
    - a "<fill: ...>" of the form that is still there
    - a section of the form that is missing or empty, or a table row without its 5 cells
    - a --dir whose candidate is not the name in the SKILL.md of its folder
    - a recommendation that is not Adopt, Configure, Extend, Reference only, Not verified, Not chosen or Excluded
    - Adopt, Configure or Extend for a published candidate with an unknown license; a source that is neither a URL nor local
    - a Conclusion that does not agree with the table
    - "read N/M files" that is missing or does not agree with the folder (files under evals/ are test fixtures, not counted), or
      that does not agree with the paths under Unread files
    - a recommended candidate whose Match names no file of its folder
    - a recommended candidate with a line that may discard work and is not quoted in the report
    - a rule under "Rules that can discard work" that is not written as "exact wording" (file:line), or is not on that line
    - a file or folder that cannot be read
  A file whose name says it may hold secrets (.env, *.pem, id_rsa, *credential*, *secret* and the like) is counted, never opened.
  Not checked: whether a Match is true, whether you read what you say you read, and whether the candidate is good. "ok" is no
  permission to install anything.
Exit: 0 form printed or report accepted, 1 refused (every problem is listed), 64 usage.
EOT
}
stop() { echo "report-check.sh: $1 (--help shows the usage)" >&2; exit 64; }

# Wording that may tell an agent to throw work away. A hit is only a line to read: the agent judges what it means.
DISCARD='(^|[^a-z])(delet(e|es|ed|ing)|overwr(ite|ites|iting|itten|ote)|discard(s|ed|ing)?|wip(e|es|ed|ing)|eras(e|es|ed|ing)|start(s|ed|ing)? (over|again|from scratch)|(throw(s|n|ing)?|threw) (it |them |that )?away|rm -r?f|reset --hard|git clean|force[ -]push|push (--force|-f))([^a-z]|$)'
TAB="$(printf '\t')"
# Files that may hold secrets, as in git-read.sh of project-analysis, with a few more names. Never opened.
SECRET_NAMES='(^|/)(\.env(\.[^/]*)?|id_(rsa|dsa|ecdsa|ed25519)[^/]*|[^/]*\.(pem|key|p12|pfx|kdbx)|\.(netrc|npmrc|pypirc|git-credentials)|[^/]*(credential|secret)[^/]*)$'

names=(); dirs=(); cleared=(); mode=check
while [ $# -gt 0 ]; do
  case "$1" in
    -h|--help) usage; exit 0 ;;
    --dir)
      [ $# -ge 2 ] || stop "--dir needs <candidate>=<folder>"
      case "$2" in ?*=?*) ;; *) stop "--dir needs <candidate>=<folder>" ;; esac
      d="${2#*=}"
      if [ "$d" != - ]; then d="$(cd -P -- "$d" 2>/dev/null && pwd)" || stop "no such folder: ${2#*=}"; fi
      names+=("${2%%=*}"); dirs+=("$d"); shift 2 ;;
    --draft) mode=draft; shift ;;
    --no-discard-rule) [ $# -ge 2 ] || stop "--no-discard-rule needs a candidate"; cleared+=("$2"); shift 2 ;;
    *) stop "unknown argument: $1" ;;
  esac
done
if [ $mode = draft ]; then [ ${#cleared[@]} = 0 ] || stop "--no-discard-rule belongs to the check, not to --draft"
else [ ! -t 0 ] || stop "the report is read from standard input; for the form, add --draft"; fi

here="$(pwd -P)"
# A field of the frontmatter of a SKILL.md, without quotes; nothing when there is none.
field() { # <file> <field>
  awk -v f="$2:" '{ sub(/\r$/, "") } NR == 1 && !/^---[ \t]*$/ { exit } NR > 1 && /^---[ \t]*$/ { exit }
    index($0, f) == 1 { s = substr($0, length(f) + 1); gsub(/\t/, " ", s); gsub(/^ +| +$/, "", s); gsub(/^["\047]|["\047]$/, "", s); print s; exit }' "$1" 2>/dev/null
}
# The license files in a folder and in the folders above it, up to the root of its repository (without one: the workspace, or the folder itself).
license_files() { # <folder> <inside or outside the workspace>
  local root="$1" up f
  [ "$2" = outside ] || root="$here"
  up="$1"; while [ -n "$up" ]; do [ ! -e "$up/.git" ] || { root="$up"; break; }; up="${up%/*}"; done
  up="$1"
  while :; do
    for f in "$up"/*; do
      case "${f##*/}" in [Ll][Ii][Cc][Ee][NnCc][SsCc][Ee]*|[Cc][Oo][Pp][Yy][Ii][Nn][Gg]*) [ ! -f "$f" ] || printf '%s\n' "${f#"$root"/}" ;; esac
    done
    [ "$up" != "$root" ] && [ -n "$up" ] || break
    up="${up%/*}"
  done
}
# One record for each folder (D), name in its SKILL.md (M), statement of a license (L), file (F), file not opened (S), failure to read (E), line that may discard work (H) and cleared candidate (N), then the draft.
records() {
  local i name dir place up real f hit files hits rc
  for i in ${names[@]+"${!names[@]}"}; do
    name="${names[$i]}"; dir="${dirs[$i]}"; place=outside
    # Inside the workspace, but not in a clone that was put there.
    case "$dir/" in "$here"/*) place=inside; up="$dir"; while [ "$up" != "$here" ]; do [ ! -e "$up/.git" ] || place=outside; up="${up%/*}"; done ;; esac
    printf 'D\t%s\t%s\t%s\t%s\n' "$name" "$dir" "$place" "${dir#"$here"/}"
    [ "$dir" != - ] || continue
    real="$(field "$dir/SKILL.md" name)"
    [[ ! "$real" =~ ^[A-Za-z0-9_.:-]+$ ]] || printf 'M\t%s\t%s\n' "$name" "$real"
    if [ $mode = draft ]; then
      f="$(field "$dir/SKILL.md" license)"; [ -z "$f" ] || printf 'L\t%s\t"license: %s" in its SKILL.md\n' "$name" "$f"
      license_files "$dir" "$place" | while IFS= read -r f; do printf 'L\t%s\tfile %s\n' "$name" "${f//$TAB/ }"; done
    fi
    files="$(cd -- "$dir" && find . \( -name .git -o -name evals -o -name node_modules \) -prune -o -type f -print 2>/dev/null | sed 's|^\./||' | sort)" ||
      printf 'E\t%s\tcannot list every file of its folder\n' "$name"
    while IFS= read -r f; do
      [ -n "$f" ] || continue
      printf 'F\t%s\t%s\n' "$name" "$f"
      if grep -q -i -E -e "$SECRET_NAMES" <<<"$f"; then printf 'S\t%s\t%s\n' "$name" "$f"; continue; fi
      hits="$(grep -n -I -i -E -e "$DISCARD" -- "$dir/$f" 2>/dev/null)"; rc=$?
      if [ $rc -gt 1 ]; then printf 'E\t%s\tcannot read %s\n' "$name" "$f"; continue; fi
      [ $rc = 0 ] || continue
      while IFS= read -r hit; do printf 'H\t%s\t%s\t%s\n' "$name" "$f" "${hit//$TAB/ }"; done <<<"$hits"
    done <<<"$files"
  done
  for name in ${cleared[@]+"${cleared[@]}"}; do printf 'N\t%s\n' "$name"; done
  printf 'DRAFT\n'
  [ $mode = draft ] || cat
}

records | awk -F '\t' -v mode="$mode" '
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  function bad(msg) { print "refused: " msg; errors++ }
  # Straight quotes, no bold, and the text of a link in place of the link.
  function plain(s,   out, link, at) {
    gsub(/\\["\047]/, "\047", s); gsub(/“|”/, "\"", s); gsub(/‘|’/, "\047", s); gsub(/\*/, "", s)
    out = ""
    while (match(s, /\[[^]]*\]\([^)]*\)/)) {
      link = substr(s, RSTART, RLENGTH); at = index(link, "](")
      out = out substr(s, 1, RSTART - 1) substr(link, 2, at - 2)
      s = substr(s, RSTART + RLENGTH)
    }
    s = out s; out = ""
    # Lines 11 to 13, written with a dash.
    while (match(s, /:[0-9]+–[0-9]/)) { link = substr(s, RSTART, RLENGTH); sub(/–/, "-", link); out = out substr(s, 1, RSTART - 1) link; s = substr(s, RSTART + RLENGTH) }
    return out s
  }
  function bare(s) { s = plain(s); gsub(/`/, "", s); return trim(s) }
  # Text to compare a quotation with: no marks, one space, lower case.
  function flat(s) { s = plain(s); gsub(/[`"\047_]/, "", s); gsub(/[ \t]+/, " ", s); return tolower(trim(s)) }
  function empty(s) { s = bare(s); return s == "" || s ~ /^<[^>]*>$/ }
  # A file name with a space, comma or parenthesis stands in the text as one word: its number in odd[] between two \001.
  function add_odd(rel,   i) {
    if (rel !~ /[ ,;()]/ || (rel in is_odd)) return
    is_odd[rel] = 1
    for (i = ++no; i > 1 && length(odd[i - 1]) < length(rel); i--) odd[i] = odd[i - 1]
    odd[i] = rel
  }
  function pack(s,   i, k, out) {
    for (i = 1; i <= no; i++) {
      out = ""
      while (k = index(s, odd[i])) { out = out substr(s, 1, k - 1) "\001" i "\001"; s = substr(s, k + length(odd[i])) }
      s = out s
    }
    return s
  }
  function unpack(s,   out) {
    out = ""
    while (match(s, /\001[0-9]+\001/)) { out = out substr(s, 1, RSTART - 1) odd[substr(s, RSTART + 1, RLENGTH - 2) + 0]; s = substr(s, RSTART + RLENGTH) }
    return out s
  }
  # The line without values that look like secrets.
  function mask(s,   k, word, i, low, out, after) {
    k = split(s, word, " "); out = ""
    for (i = 1; i <= k; i++) {
      low = tolower(word[i])
      if (after) { word[i] = "[masked]"; after = 0 }
      else if (match(low, /(key|token|secret|password|passwd|pwd)["\047`]?[:=]/)) {
        if (RSTART + RLENGTH > length(low)) after = 1; else word[i] = substr(word[i], 1, RSTART + RLENGTH - 1) "[masked]"
      } else if (length(low) >= 20 && low ~ /[0-9]/ && low ~ /[a-z]/) word[i] = "[masked]"
      out = out (i > 1 ? " " : "") word[i]
    }
    return out
  }
  # The file of candidate c that a word of the report names, or "": as in the folder, or with leading folders of its path.
  function file_of(c, word,   i, rel, full) {
    sub(/^[("\047]+/, "", word); sub(/[)"\047.,;:]+$/, "", word); sub(/^(\.?\/)+/, "", word); word = unpack(word)
    if (word == "") return ""
    for (i = 1; i <= nf[c]; i++) {
      rel = file[c, i]
      if (word == rel) return rel
      full = dir[c] "/" rel
      if (length(word) > length(rel) && length(full) > length(word) && substr(full, length(full) - length(word)) == "/" word) return rel
    }
    return ""
  }
  function use(rec) { return rec == "adopt" || rec == "configure" || rec == "extend" }
  function verdict(s,   i) {
    s = tolower(bare(s))
    for (i = 1; i <= nv; i++) if (substr(s, 1, length(v[i])) == v[i] && substr(s, length(v[i]) + 1, 1) !~ /[a-z]/) return v[i]
    return ""
  }

  function add_row(line,   cell, k, name, i) {
    gsub(/\\\|/, "/", line); sub(/^[ \t]*\|/, "", line); sub(/\|[ \t]*$/, "", line)
    k = split(line, cell, "|")
    name = bare(cell[1]); sub(/[ (].*$/, "", name)
    if (tolower(name) == "none") return
    if (k != 5) { bad("table row \"" name "\": has " k " cells, not 5"); return }
    if (name in row) { bad("two table rows named \"" name "\": write <owner>/<name> for the published one"); return }
    row[name] = ++nr; cand[nr] = name
    source[name] = cell[1] " " cell[2]; license[name] = tolower(bare(cell[3])); match_[name] = cell[4]; rec[name] = verdict(cell[5])
    if (rec[name] == "") bad(name ": the recommendation \"" bare(cell[5]) "\" does not begin with Adopt, Configure, Extend, Reference only, Not verified, Not chosen or Excluded")
  }

  function no_license(s) {
    sub(/^licen[cs]es?( *(:|=|is|file))? */, "", s)
    return s ~ /^(none|(no|not|missing|absent|without|cannot|can\047t|could not|to be|tbd)([^a-z]|$)|n\/a|-|—|[?]|$)/ ||
      s ~ /(^|[^a-z])(unknown|unspecified|unclear|undetermined|unstated|undeclared|unverified|uncertain|unlicensed)([^a-z]|$)/
  }
  function check_source(c,   s, unknown) {
    s = tolower(source[c])
    published[c] = index(s, "://") > 0
    if (!published[c] && place[c] != "inside" && s !~ /(^|[^a-z])local([^a-z]|$)/)
      bad(c ": the source is neither a URL nor marked as local; give the URL at the commit you read, or \"local: <path>\"")
    unknown = no_license(license[c])
    if (published[c] && unknown && use(rec[c]))
      bad(c ": a published candidate with an unknown license can be \"Reference only\" at most, not " rec[c] ". License says \"" license[c] "\"; when the files do name one, give its name alone")
  }

  function check_files(c,   s, n, m, k, word, i, cited) {
    s = tolower(bare(match_[c]))
    if (!match(s, /read [0-9]+\/[0-9]+ file/)) { bad(c ": Match does not say \"read N/M files\""); return }
    s = substr(s, RSTART + 5, RLENGTH - 5); n = s + 0; m = substr(s, index(s, "/") + 1) + 0
    if (m != nf[c]) { bad(c ": Match says " n "/" m " files, but the folder holds " nf[c] " (without evals/): " listing(c)); return }
    if (n > m) { bad(c ": Match says " n "/" m " files"); return }
    if (unread_n[c] + 0 != m - n) bad(c ": Match says " n "/" m " files, so Unread files must name " m - n " path(s) of this candidate; it names " unread_n[c] + 0)
    if (!use(rec[c])) return
    s = pack(bare(match_[c])); k = split(s, word, /[ ,;()]+/)
    for (i = 1; i <= k; i++) {
      sub(/[)"\047.,;:]+$/, "", word[i])
      if (file_of(c, word[i]) == "") sub(/(:|#L)[0-9]+(-L?[0-9]+)?$/, "", word[i])   # the lines of the file may be given too
      if (file_of(c, word[i]) != "") cited = 1
    }
    if (!cited) bad(c ": Match names no file of the candidate; cite the file that holds the rule for each requirement")
  }
  function listing(c,   i, s) {
    for (i = 1; i <= nf[c] && i <= 12; i++) s = s (i > 1 ? ", " : "") file[c, i]
    return s (nf[c] > 12 ? ", ..." : "")
  }

  # Which paths does Unread files give for each candidate?
  function read_unread(   s, k, word, i, w, c, rel) {
    s = value["unread files"]; gsub(/`/, "", s); s = pack(plain(s))
    c = nr == 1 ? cand[1] : ""
    k = split(s, word, /[ ,;()]+/)
    for (i = 1; i <= k; i++) {
      w = word[i]; sub(/:$/, "", w)
      if (w in row) { c = w; continue }
      if (c == "") continue
      rel = file_of(c, w)
      if (rel != "" && !((c, rel) in seen)) { seen[c, rel] = 1; unread_n[c]++ }
    }
  }

  # The text of lines a to b of a file.
  function lines_of(path, a, b,   l, i, s) {
    while ((getline l < path) > 0) { i++; if (i >= a && i <= b) s = s " " l; if (i > b) break }
    close(path); return s
  }
  # Every part of the quotation (parts are divided by "...") stands in the text.
  function holds(text, quote,   part, k, i, p, some) {
    text = flat(text); gsub(/…/, "...", quote); k = split(quote, part, /\.\.\./)
    for (i = 1; i <= k; i++) { p = flat(part[i]); if (p == "") continue; some = 1; if (!index(text, p)) return 0 }
    return some
  }
  function named_last(s, before,   k, word, i, c) {
    c = before; k = split(s, word, /[ ,;()`"]+/)
    for (i = 1; i <= k; i++) { sub(/:$/, "", word[i]); if (word[i] in row) c = word[i] }
    return c
  }
  function check_rules(   s, loc, before, c, mark, i, open, quote, path, a, b, rel, found) {
    s = pack(plain(value[RULES])); c = nr == 1 ? cand[1] : ""
    while (match(s, /\([^()]*:[0-9]+(-[0-9]+)?`?\)/)) {
      before = trim(substr(s, 1, RSTART - 1)); loc = substr(s, RSTART + 1, RLENGTH - 2); s = substr(s, RSTART + RLENGTH)
      found++; gsub(/[` ]/, "", loc); path = loc; loc = unpack(loc)
      sub(/[ .,;:]+$/, "", before)
      mark = substr(before, length(before)); before = substr(before, 1, length(before) - 1)
      if (mark != "\"" && mark != "`" && mark != "\047") { bad("rule at " loc ": write the exact wording in quotation marks right before (" loc ")"); continue }
      # Find the mark that opens the quotation. A mark opens only at the start of a word. Any other single quote is an apostrophe,
      # as in "the user\047s code"; any other mark closes an inner quotation, whose own opening mark is then passed over.
      open = 1
      for (i = length(before); i > 0; i--) {
        if (substr(before, i, 1) != mark) continue
        if (i == 1 || substr(before, i - 1, 1) ~ /[ \t(:,;[]/) { if (mark == "\047" || --open == 0) break }
        else if (mark != "\047") open++
      }
      quote = unpack(substr(before, i + 1)); c = named_last(substr(before, 1, i - 1), c)
      if (c == "") { bad("rule at " loc ": name its candidate before the wording"); continue }
      if (dir[c] == "" || dir[c] == "-") continue
      b = path; sub(/:[0-9]+(-[0-9]+)?$/, "", path); b = substr(b, length(path) + 2)
      a = b + 0; sub(/^[0-9]+-/, "", b); b += 0
      rel = file_of(c, path)
      if (rel == "") { bad("rule at " loc ": " c " has no such file"); continue }
      if ((c, rel) in closed) { print "note: rule at " loc ": not checked, because the script does not open a file that may hold secrets"; continue }
      if (!holds(lines_of(dir[c] "/" rel, a, b), quote)) { bad("rule at " loc ": that line of " c " does not hold \"" substr(quote, 1, 80) "\"; take the number from: grep -n -F -- \"<wording>\" <file>"); continue }
      for (i = a; i <= b; i++) told[c, rel ":" i] = 1
    }
    s = value[RULES]
    if (!found && !all_none(s)) bad("Rules that can discard work: write each rule as <candidate>: \"exact wording\" (file:line), or \"none\"")
  }
  # Only candidate names and "none" are left.
  function all_none(s,   k, word, i, w) {
    s = bare(s); k = split(s, word, /[ ,;()]+/)
    for (i = 1; i <= k; i++) { w = word[i]; sub(/[.:]+$/, "", w); if (w != "" && w != "-" && tolower(w) != "none" && !(w in row)) return 0 }
    return 1
  }
  function check_hits(c,   i, shown) {
    if (!use(rec[c]) || (c in clear)) return
    for (i = 1; i <= nh[c]; i++) if (!((c, at[c, i]) in told)) {
      if (!shown++) bad(c ": these lines may discard work, and the report does not quote them. Read each one; quote those that are such a rule. When no other line is one, add --no-discard-rule " c)
      print "  " at[c, i] ": " substr(mask(hit[c, i]), 1, 160)
    }
  }

  function check_conclusion(   s, r, c, i, word, k, some) {
    s = tolower(bare(value["conclusion"]))
    for (i = 1; i <= nr; i++) if (use(rec[cand[i]])) some = cand[i]
    r = substr(s, 1, 17) == "no suitable skill" ? "none" : verdict(value["conclusion"])
    if (r == "" || r == "not chosen" || r == "excluded") { bad("Conclusion: begin with Adopt, Configure or Extend <name>, Reference only: <name>, Not verified, or No suitable skill"); return }
    if (!use(r)) {
      if (some != "" && r != "not verified") bad("Conclusion: says \"" (r == "none" ? "no suitable skill" : r) "\", but the table recommends " rec[some] " for " some)
      if (r != "reference only") return
    }
    k = split(bare(value["conclusion"]), word, /[ ,;:()]+/)
    for (i = 1; i <= k && c == ""; i++) { sub(/\.$/, "", word[i]); if (word[i] in row) c = word[i] }
    if (c == "") bad("Conclusion: names no candidate of the table")
    else if (rec[c] != r) bad("Conclusion: says " r " " c ", but its row says " rec[c])
  }

  # The form. Every "<fill: ...>" is for the agent; the check refuses one that is left.
  function write_form(   i, j, c, d, src, s, some) {
    print "Fill in every <fill: ...> of the form below. Then give it to this command again, with the same --dir and without --draft."
    print "Keep every word that stands outside <fill: ...>, such as \"files\" after a number. Send it only after that prints \"report: ok\"."
    if (nd) print "Under \"Rules that can discard work\" stand lines that were found by their wording. Read each one in its file, leave out those"
    if (nd) print "that do not tell the agent to discard the user\047s work, add any that is missing, and write \"none\" when nothing is left."
    if (nd) print "Found in the folders, for you to read and not part of the form (a license file is given with its path in the repository):"
    for (i = 1; i <= nd; i++) if (dir[order[i]] != "-") {
      c = order[i]; print "- " c ": files: " listing(c) ". License: " (lic[c] == "" ? "no field in its SKILL.md, no license file in its folder or above it in its repository" : lic[c]) "."
    }
    print ""
    print "## Skill discovery: <fill: the need in one line>"
    print ""
    print "**Searched:** local (<fill: number> local skills); published sources (<fill: each owner/repo @ commit and index query with its result count; or \"not searched\">)"
    print "**Not searched:** <fill: source and reason; or \"none\">"
    print ""
    print "| Candidate | Source @ commit | License | Match | Recommendation |"
    print "| --- | --- | --- | --- | --- |"
    if (!nd) print "| none | — | — | — | — |"
    for (i = 1; i <= nd; i++) {
      c = order[i]; d = dir[c]
      src = place[c] == "inside" ? "local: `" path_[c] "`" : "<fill: URL of the skill folder at the commit you read; or \"local: path\"> @ <fill: short commit>"
      print "| " c " | " src " | <fill: license; or \"unknown license\"> | read <fill: number you read to the end>/" (d == "-" ? "<fill: number in the folder>" : nf[c]) " files; <fill: for each required outcome: covered (file) / promised only (file) / missing / not checked; what it depends on> | <fill: Adopt / Configure / Extend / Reference only / Not verified / Not chosen / Excluded, and why if not adopted> |"
    }
    print ""
    s = ""
    for (i = 1; i <= nd; i++) s = s (i > 1 ? "; " : "") order[i] ": <fill: the files you did not read to the end; or \"none\">"
    print "**Unread files:** " (nd ? s : "none")
    print ""
    print "**Excluded:** " (nd ? "<fill: candidate, reason, file and lines; or \"none\">" : "none")
    print ""
    for (i = 1; i <= nd; i++) some += nh[order[i]]
    print "**Rules that can discard work:**" (some ? "" : " none")
    for (i = 1; i <= nd; i++) { c = order[i]; for (j = 1; j <= nh[c]; j++) print "- " c ": \"" wording(hit[c, j]) "\" (" at[c, j] ")" }
    print ""
    print "**Conclusion:** <fill: Adopt NAME | Configure NAME | Extend NAME | Reference only: NAME, what blocks using it | Not verified: the missing check | No suitable skill: create one with a skill-creation skill> — <fill: the decisive reason>"
    print ""
    print "**Temporary clones removed:** <fill: their paths; or \"none made\">"
  }
  # A line as a quotation that the check accepts: secrets and a long end left out, no double quotes inside.
  function wording(s) {
    s = mask(s); gsub(/\[masked\]/, "...", s); gsub(/"|“|”/, "\047", s)
    if (length(s) > 200) { s = substr(s, 1, 200); sub(/ [^ ]*$/, "", s) }
    return s
  }

  BEGIN {
    RULES = "rules that can discard work"
    ns = split("searched|not searched|unread files|excluded|" RULES "|conclusion|temporary clones removed", section, "|")
    nv = split("adopt|configure|extend|reference only|not verified|not chosen|excluded", v, "|")
  }
  !draft && $0 == "DRAFT" { draft = 1; next }
  !draft && $1 == "D" { if ($2 in dir) { bad("two --dir for " $2) } else order[++nd] = $2; dir[$2] = $3; place[$2] = $4; path_[$2] = $5; nf[$2] += 0; next }
  !draft && $1 == "M" { s = $2; sub(/^.*\//, "", s); if (s != $3) bad($2 ": the SKILL.md in this folder names the skill \"" $3 "\"; use that name in --dir and in the report (or <owner>/" $3 " when two candidates have it)"); next }
  !draft && $1 == "L" { lic[$2] = lic[$2] (lic[$2] == "" ? "" : "; ") ($3 ~ /^file / ? $3 : substr(mask($3), 1, 160)); next }
  !draft && $1 == "F" { file[$2, ++nf[$2]] = $3; add_odd($3); next }
  !draft && $1 == "S" { closed[$2, $3] = 1; print "note: " $2 ": " $3 " may hold secrets and was not opened; ask the user before you read it"; next }
  !draft && $1 == "E" { bad($2 ": " $3 ", so the check is incomplete. Tell the user, do not recommend this candidate, and give --dir " $2 "=-"); next }
  !draft && $1 == "H" { nh[$2]++; k = index($4, ":"); at[$2, nh[$2]] = $3 ":" substr($4, 1, k - 1); hit[$2, nh[$2]] = trim(substr($4, k + 1)); next }
  !draft { clear[$2] = 1; next }
  { sub(/\r$/, ""); if (index($0, "<fill:")) { left++; if (left == 1) hole = substr($0, index($0, "<fill:"), 60) } }
  /^[ \t]*\|/ {
    current = ""
    if (!table) { first = $0; sub(/^[ \t]*\|/, "", first); sub(/\|.*$/, "", first); table = tolower(bare(first)) == "candidate"; next }
    if ($0 !~ /^[ \t|:-]+$/ && !index($0, "<fill:")) add_row($0)
    next
  }
  {
    line = trim($0); gsub(/\*/, "", line); low = tolower(line)
    if (low ~ /^#+ *skill discovery:/) { title = 1; current = ""; next }
    for (i = 1; i <= ns; i++) if (substr(low, 1, length(section[i]) + 1) == section[i] ":") {
      current = section[i]; value[current] = trim(substr(line, length(current) + 2)); next
    }
    if (current != "") value[current] = value[current] " " line
  }
  END {
    if (mode == "draft") {
      if (errors) { print "form: refused, " errors " problem(s)"; exit 1 }
      write_form(); exit 0
    }
    if (left) { bad("the form is not filled in on " left " line(s), the first at " hole "..."); print "report: refused, " errors " problem(s)"; exit 1 }
    if (!title) bad("no heading \"## Skill discovery: <the need>\"")
    if (!table) bad("no candidate table; with no candidate, give one row \"none\"")
    for (i = 1; i <= ns; i++) if (empty(value[section[i]])) bad("section \"" section[i] "\" is missing or empty; write \"none\" when there is nothing to say")
    read_unread()
    for (i = 1; i <= nr; i++) {
      c = cand[i]; check_source(c)
      if (!(c in dir)) bad(c ": no --dir " c "=<its folder>")
      else if (dir[c] != "-") check_files(c)
      else if (use(rec[c])) bad(c ": to recommend it, give the folder that holds its files")
    }
    for (c in dir) if (!(c in row)) bad("--dir " c ": no table row has this name")
    for (c in clear) if (!(c in row)) bad("--no-discard-rule " c ": no table row has this name")
    check_rules()
    for (i = 1; i <= nr; i++) check_hits(cand[i])
    if (!empty(value["conclusion"])) check_conclusion()
    if (errors) { print "report: refused, " errors " problem(s)"; exit 1 }
    print "report: ok. Remove the temporary clones, then send exactly this report. Not checked: whether each Match is true."
  }
'
