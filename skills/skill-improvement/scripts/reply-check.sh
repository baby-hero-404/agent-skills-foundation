#!/usr/bin/env bash
# The form of a skill-improvement reply, and the check of a filled-in one before it is sent (Output in SKILL.md).
# Reads the reply from standard input and the text files and scripts that it names (quotes, versions, grades, test cases), only inside the
# current folder and never one whose name says that it may hold a secret. Writes nothing, no network.
# Needs bash, coreutils (realpath, sort) and awk.

set -u -o pipefail
export LC_ALL=C.UTF-8

usage() {
  cat <<'EOT'
reply-check.sh --draft <kind>        print the form
reply-check.sh <kind> < reply.txt    check a filled-in form; run it from the repository root
  proposal   a diagnosis or a proposed change, also when the user wants only the diagnosis or a plan for the skill
  checks     which comparison to run for a change (Full, affected, regrade), when the runs are the question
  edited     an approved edit was made and no comparison was run
  measured   the cases were run before and after an edit
  One line for each label; a value may go on in the lines below it. List marks, bold and backticks are allowed, and backticks
  right behind <file>:<line> do for quotation marks when they hold that line. A line that does
  not apply says "none, because <why>". Refuses: a label that is missing, repeated, empty or still holds a <placeholder>; an
  instruction that is not at the file and line named (a Markdown file, script or configuration file inside the current folder;
  a quote under 8 characters must be the whole line); a version that the SKILL.md named beside it does not have; and the omissions that each message explains.
  Not checked: whether a line is true. An accepted reply is not the user's approval.
Exit: 0 accepted, 1 refused (every problem is listed), 64 usage.
EOT
}

# The forms stand in references/reply-forms.md, so that they can also be read when nothing may be run. draft <kind>: the text
# block under the heading of that kind.
forms="$(cd "$(dirname "$0")" && pwd -P)/../references/reply-forms.md"
draft() {
  awk -v kind="$1" '
    { sub(/\r$/, "") }
    /^## / { here = ($0 == "## " kind); next }
    here && /^```/ { if (open) exit; open = 1; next }
    here && open' "$forms"
}

case "${1-}" in -h|--help) usage; exit 0 ;; esac
show=0; [ "${1-}" = --draft ] && { show=1; shift; }
[ $# = 1 ] || { usage >&2; exit 64; }
case "$1" in proposal|checks|edited|measured) kind="$1" ;; *) usage >&2; exit 64 ;; esac
[ -n "$(draft "$kind" 2>/dev/null)" ] || { echo "no form \"$kind\" in ${forms%/scripts/../*}/references/reply-forms.md; tell the user, give the diagnosis in your own words and ask for no approval of an edit"; exit 1; }
if [ "$show" = 1 ]; then
  draft "$kind"
  echo "---- fill in every <...>, then: reply-check.sh $kind <<'REPLY' ... REPLY. Send what it accepts, not this form. Finish all other work first, cleanup too: this check is the last command before the reply."
  exit 0
fi

# The names of references/git-reading.md, "Files that may hold secrets": such a file is never read.
may_hold_secret() {
  local n="${1##*/}"; n="${n,,}"
  case "$n" in
    .env.example|.env.sample|.env.template) return 1 ;;
    .env|.env.*|id_rsa*|*.pem|*.key|*credential*|*secret*) return 0 ;;
  esac
  return 1
}

# state_of <file>: may the check read it? The real place counts, so that ".." and links do not lead out of the folder.
root="$(pwd -P)"; root="${root%/}"
state_of() {
  local real
  real="$(realpath -m -- "$1" 2>/dev/null)" || { echo missing; return; }
  if may_hold_secret "$1" || may_hold_secret "$real"; then echo secret
  else case "$real" in "$root"/*) [ -f "$real" ] && echo ok || echo missing ;; *) echo outside ;; esac; fi
}

# name_of <file>: its place from this folder, the same for "./a", "x/../a" and a link to it.
name_of() { local real; real="$(realpath -m -- "$1" 2>/dev/null)"; real="${real#"$root"/}"; printf '%s' "${real//[$'\t\n']/?}"; }

# check refs: print the files that the reply quotes, read none of them. check all: the check itself; FILES says what may be read.
check() {
awk -v kind="$kind" -v mode="$1" '
  BEGIN {
    NOT_MET = "the final result does not meet it, because <what it shows>"
    MET = "the final result meets it, because <what it shows>: the grade is wrong, regrade it from the saved run, keep the original grade and the criterion"
    DONE = "(meets?|met|satisf(y|ies|ied)|fulfill?(s|ed)?)"
    UNSURE = "not (be )?(told|tell|decided?|judged?|determined?|seen|checked|known|clear)|unclear|unknown|undecided"
    VERDICT = "(^|[^a-z])(" UNSURE "|(not|never|no longer|partly|partially|fail(s|ed)? to) ([a-z]+ )?([a-z]+ )?([a-z]+ )?([a-z]+ )?" DONE "|(neither|none|nothing) [a-z ]*" DONE "|unmet|" DONE "|partly|partially|in part|neither|none|because)([^a-z]|$)"
    CASES = "(^|[^a-z])(case #?[0-9]+|cases #?[0-9]+(( to | ?-+ ?)[0-9]+)?(, ?[0-9]+(( to | ?-+ ?)[0-9]+)?)*(,? (and|or|&) [0-9]+(( to | ?-+ ?)[0-9]+)?)?)"
    REF = "[^][ ()<>\"\047,;]+\\.(md|txt|sh|bash|py|js|mjs|ts|rb|pl|json|yaml|yml|toml)(:|#L)[0-9]+"
    SKILLFILE = "[^][ ()<>,;]*\\/SKILL\\.md"
    FILE = "[^][ ()<>\"\047,;:]+\\.(md|txt|log|json|yaml|yml|toml|sh|py|js|mjs|ts|rb|pl)"
    rows = split(ENVIRON["FILES"], row, "\n")
    for (i = 1; i <= rows; i++) if (split(row[i], cell, "\t") == 3) { state[cell[2]] = cell[1]; same[cell[2]] = cell[3] }
  }
  function trim(s) { gsub(/^[ \t]+|[ \t]+$/, "", s); return s }
  function bad(msg) { if (mode == "all") print "refused: " msg; errors++ }
  # The label at the start of a line, or "". rest gets the text after it.
  function label_of(s,   i) {
    sub(/^[ \t]*([-*+][ \t]+)?/, "", s); gsub(/\*\*/, "", s)
    for (i = 1; i <= nl; i++) if (tolower(substr(s, 1, length(label[i]) + 1)) == tolower(label[i]) ":") { rest = trim(substr(s, length(label[i]) + 2)); return label[i] }
    return ""
  }
  function empty(s) { s = tolower(s); gsub(/[^a-z0-9\200-\377]/, "", s); return s == "" || s ~ /^(tbd|todo|unknown|na)$/ }
  function low(name) { return tolower(value[name]) }
  function none(name,   v) { v = low(name); return v ~ /^["\047]*none([^a-z]|$)/ }
  # "none" with its reason: true, and a problem when the reason is missing.
  function excused(name,   v, at) {
    if (!none(name)) return 0
    v = low(name); at = index(v, "because ")
    if (!at || empty(substr(v, at + 8))) bad(name ": say why: \"none, because <why>\"")
    return 1
  }
  function after(s, mark,   at) { at = index(tolower(s), mark); return at ? substr(s, at + length(mark)) : "" }
  # Quotation marks, backticks, bold and spacing do not count when a quote is compared.
  function plain(s) { gsub(/“|”/, "\"", s); gsub(/‘|’/, "\047", s); gsub(/[`*\r]/, "", s); gsub(/[ \t]+/, " ", s); return trim(s) }
  function load(f,   n, l) {
    if (mode == "refs") { print f; return 0 }
    if (state[f] != "ok") return 0
    if (f in lines) return lines[f]
    n = 0; while ((getline l < f) > 0) text[f, ++n] = plain(l); close(f); return lines[f] = n
  }
  # Is q in line k? A short text could be anywhere, so it must be the whole line, without its list mark. With whole set every text must
  # be, so that a changed end is seen; not in a long line, nor in one where a quotation mark has no partner and no quote can hold it all.
  function holds(f, k, q,   s, t) { s = t = text[f, k]; if (length(q) >= 8 && (!whole || length(s) > 200 || gsub(/"/, "", t) % 2)) return index(s, q); if (s == q) return 1; sub(/^([-+#]+|[0-9]+[.)])[ ]+/, "", s); return s == q }
  # Does the quotation mark at cut end the quote? Not when it opens another one (a space before it, or text right after it), and
  # not while a mark inside the quote has no partner: a changed word behind it would go unnoticed.
  function closes(s, cut,   inner, rest) {
    inner = substr(s, 1, cut - 1); rest = trim(substr(s, cut + 1))
    if (rest != "" && (substr(s, cut - 1, 1) == " " || substr(s, cut + 1) !~ /^([].,;:)!?}]*[ ]|[].,;:)!?}]+$|—|–)/)) return 0
    return gsub(/"/, "", inner) % 2 == 0
  }
  function unread(name, f) {
    if (state[f] == "secret") bad(name ": " f " is not read, because its name says that it may hold a secret; ask the user about it instead of quoting it")
    else if (state[f] == "outside") bad(name ": " f " is outside this folder and is not read; run the check from the folder that holds the files you quote")
    else bad(name ": cannot read " f "; name the path from the repository root")
  }
  # ":12 "<text>"" behind a named place is line 12 of the file that was named last; a place inside a quote is text.
  function full_places(s,   out, f, body, front, i, len, at) {
    gsub(/“|”/, "\"", s); out = ""
    while (match(s, REF "(-L?[0-9]+)?")) {
      f = substr(s, RSTART, RLENGTH); sub(/(:|#L)[0-9]+(-L?[0-9]+)?$/, "", f); gsub(/[`*]/, "", f)
      out = out substr(s, 1, RSTART + RLENGTH - 1); s = substr(s, RSTART + RLENGTH)
      len = match(s, REF) ? RSTART - 1 : length(s); body = substr(s, 1, len); s = substr(s, len + 1); at = 0
      while (match(body, /[ (;,`]:[0-9]+(-[0-9]+)?`?:?( ["`]|")/)) {
        i = RSTART; len = RLENGTH; front = substr(body, 1, i); at += gsub(/"/, "\"", front)
        out = out front (at % 2 ? "" : f) substr(body, i + 1, len - 2); body = substr(body, i + len - 1)
      }
      out = out body
    }
    return out s
  }
  # Backticks around the text do the work of quotation marks when they stand right behind the place and hold what its lines say. Others stay.
  function full_quotes(s,   out, ref, f, a, b, p, body, open, cut, k, q, rest, inner) {
    out = ""
    while (match(s, REF "(-L?[0-9]+)?")) {
      ref = substr(s, RSTART, RLENGTH); out = out substr(s, 1, RSTART + RLENGTH - 1); s = substr(s, RSTART + RLENGTH)
      f = ref; sub(/(:|#L)[0-9]+(-L?[0-9]+)?$/, "", f); a = substr(ref, length(f) + 1); gsub(/[^0-9-]/, "", a); gsub(/[`*]/, "", f)
      split(a, p, "-"); a = p[1] + 0; b = p[2] + 0; if (b < a) b = a
      body = s; if (match(body, REF)) body = substr(body, 1, RSTART - 1)
      if (index(body, "\"") || !match(body, /^`?[]*,:() ]+`/)) continue
      open = RLENGTH; if (!load(f)) continue
      out = out substr(s, 1, open - 1); s = substr(s, open); body = substr(body, open + 1)
      for (cut = length(body); cut > 1; cut--) {
        if (substr(body, cut, 1) != "`" || substr(body, cut - 1, 1) == " ") continue
        rest = substr(body, cut + 1); inner = substr(body, 1, cut - 1); q = plain(inner)
        if ((rest != "" && rest !~ /^[].,;:)!?}*]*( |$)|^(—|–)/) || gsub(/`/, "", inner) % 2 || q == "") continue
        for (k = a; k <= b && k <= lines[f]; k++) if (holds(f, k, q)) break
        if (k <= b && k <= lines[f]) { out = out "\"" q "\""; s = substr(s, cut + 2); break }
      }
    }
    return out s
  }
  # Every <file>:<line> "<text>" in s: is the text there? Counts the good ones in quoted; the first of them stands in q_file at q_line.
  function quotes(name, s,   ref, f, a, b, marks, p, q, i, k, body, cut, found, where, first, part) {
    s = plain(s); quoted = 0
    while (match(s, REF "(-L?[0-9]+)?")) {
      ref = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
      f = ref; sub(/(:|#L)[0-9]+(-L?[0-9]+)?$/, "", f); a = substr(ref, length(f) + 1); gsub(/[^0-9-]/, "", a)
      split(a, p, "-"); a = p[1] + 0; b = p[2] + 0; if (b < a) b = a
      # The quote belongs to this place when it comes before the next one.
      body = s; if (match(body, REF)) body = substr(body, 1, RSTART - 1)
      i = index(body, "\""); if (!i) continue
      body = substr(body, i + 1)
      if (!load(f)) { unread(name, f); continue }
      found = 0; where = ""; first = ""; marks = body
      # An odd number of marks, with the opening one: one of them has no partner, and nobody can tell where the quote ends.
      for (cut = gsub(/"/, "", marks) % 2 ? length(body) : 0; cut > 0 && !found; cut--) {
        if (substr(body, cut, 1) != "\"" || !closes(body, cut)) continue
        q = trim(substr(body, 1, cut - 1)); if (q == "") continue
        first = q
        for (k = a; k <= b && k <= lines[f]; k++) if (holds(f, k, q)) { found = 1; in_file[quoted + 1] = f; in_line[quoted + 1] = k; if (!quoted) { q_file = f; q_line = k } }
        if (!found && where == "") for (k = 1; k <= lines[f]; k++) if (holds(f, k, q)) { where = k; break }
      }
      part = 0; if (whole && !found && first != "") for (k = a; k <= b && k <= lines[f]; k++) if (index(text[f, k], first)) part = 1
      if (found) quoted++
      else if (part) bad(name ": " ref " says more than \"" first "\"; quote the whole line, so that its end is seen too")
      else if (first == "") bad(name ": the quote after " ref " has no end, or a quotation mark in it has no partner; quote a part of the line where they pair")
      else bad(name ": " ref " does not say \"" first "\"" (where != "" ? "; line " where " does" : length(first) < 8 ? "; a quote this short must be the whole line" : "; copy the text exactly, without \"...\""))
    }
  }
  # Who runs it: "run by the user", "run cases 1, 2 and 3 by me", "you run them". Not who did something else: "run the edit, reviewed by the user".
  function runner(s,   who) {
    s = undotted(plain(s)); while (match(s, /[0-9], ?(and )?[0-9]/)) s = substr(s, 1, RSTART) " " substr(s, RSTART + RLENGTH - 1)
    who = "(me|you|us|(the|your|our|my|an?|another) ([a-z-]+ )?(user|assistant|agent|maintainer|evaluator|author|reviewer|team|session))"
    if (s ~ "run by|runs? (it|them)" || s ~ /(^|[^a-z])(i|we|you|(the|your) (user|assistant|agent|maintainer|evaluator|author|reviewer|team))( will| would| can|\047ll)? runs? /) return 1
    if (!match(s, "(^|[^a-z])run ([^.,;]*|[^.;]*,) by " who "([^a-z]|$)")) return 0
    return substr(s, RSTART, RLENGTH) !~ /[a-z]ed,? by /
  }
  function need(name, s, re, msg) { if (s !~ re) bad(name ": " msg) }

  # The criteria that s leaves out of the case around line k of f, each with its line, or "". A criterion counts when s has all of it, or
  # a quoted part of at least 8 characters that fits no other criterion of that case.
  function left_out(s, f, k,   from, item, n, part, parts, i, j, hits, hit, seen, out) {
    for (from = k; from > 0 && text[f, from] !~ /^## /; from--);
    if (!from || text[f, from] !~ /^## Case [0-9]+/) return ""
    for (k = from + 1; k <= lines[f] && text[f, k] !~ /^## /; k++) if (text[f, k] ~ /^- \[[ xX]\] /) { item[++n] = trim(substr(text[f, k], 7)); at_line[n] = k }
    s = plain(s); parts = split(s, part, "\"")
    for (i = 1; i <= n; i++) if (index(s, item[i])) seen[i] = 1
    for (j = 1; j <= parts; j++) {
      part[j] = trim(part[j]); if (length(part[j]) < 8) continue
      hits = 0; for (i = 1; i <= n; i++) if (index(item[i], part[j])) { hits++; hit = i }
      if (hits == 1) seen[hit] = 1
    }
    for (i = 1; i <= n; i++) if (!seen[i]) out = out (out == "" ? "" : ", ") "line " at_line[i] " \"" item[i] "\""
    match(text[f, from], /^## Case [0-9]+/); case_name = "case " substr(text[f, from], 9, RLENGTH - 8)
    return out
  }

  # The version in the frontmatter of f, or "".
  function version_in(f,   k, v) {
    if (text[f, 1] != "---") return ""
    for (k = 2; k <= lines[f] && text[f, k] != "---"; k++) if (text[f, k] ~ /^version:/) { v = substr(text[f, k], 9); sub(/ #.*/, "", v); gsub(/["\047 ]/, "", v); return v }
    return ""
  }
  function newer(a, b,   p, q, n, m, i) {
    n = split(a, p, "."); m = split(b, q, ".")
    for (i = 1; i <= n || i <= m; i++) if (p[i] + 0 != q[i] + 0) return p[i] + 0 > q[i] + 0
    return 0
  }
  # "back at version 0.1.0 after the undo": the trial and its version are gone, so the file must be at that version again.
  function backs(name, s,   front, v, f, now) {
    split("", back); f = ""
    while (match(tolower(s), /(back|restored|returned|reverted) (at|to) (version )?[0-9]+(\.[0-9]+)+/)) {
      front = substr(s, 1, RSTART - 1); v = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH); sub(/^[^0-9]*/, "", v)
      while (match(front, SKILLFILE)) { f = substr(front, RSTART, RLENGTH); front = substr(front, RSTART + RLENGTH) }
      if (f == "" && match(s, SKILLFILE)) f = substr(s, RSTART, RLENGTH)
      if (f == "") { bad(name ": name the skill file, so that its version can be checked: \"<folder>/SKILL.md, back at version " v " after the undo\""); back[""] = v; continue }
      back[f] = v
      if (!load(f)) unread(name, f)
      else if ((now = version_in(f)) != v) bad(name ": " f " says version " (now == "" ? "nothing" : now) ", not " v "; it is not back yet, or this line is wrong")
    }
  }
  # Every "version X to Y" in the line: is Y the higher one, and is the SKILL.md beside it at X (done = 0) or at Y (done = 1)?
  function versions(name, done,   s, front, pair, from, to, f, v, found) {
    s = plain(value[name]); gsub(/["\047]/, "", s); f = ""
    if (kind == "measured") { backs(name, s); for (v in back) found = 1; if ("" in back) return }
    while (match(tolower(s), /version[^0-9]*[0-9]+(\.[0-9]+)+[^0-9.;:]*[0-9]+(\.[0-9]+)+/)) {
      front = substr(s, 1, RSTART - 1); pair = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH); found = 1
      # The pair begins at the last "version" before its first number: "x has no version change; y, version 0.1.0 to 0.1.1".
      while (match(tolower(substr(pair, 8)), /^[^0-9]*version/)) { front = front substr(pair, 1, RLENGTH); pair = substr(pair, RLENGTH + 1) }
      match(pair, /[0-9]+(\.[0-9]+)+/); from = substr(pair, RSTART, RLENGTH); pair = substr(pair, RSTART + RLENGTH)
      match(pair, /[0-9]+(\.[0-9]+)+/); to = substr(pair, RSTART, RLENGTH)
      started[from] = 1
      # The file named last before the pair; for the first pair also one behind it.
      while (match(front, SKILLFILE)) { f = substr(front, RSTART, RLENGTH); front = substr(front, RSTART + RLENGTH) }
      if (f == "" && match(s, SKILLFILE)) f = substr(s, RSTART, RLENGTH)
      if (kind == "measured" && f in back) continue
      if (!newer(to, from)) { bad(name ": version " to " is not higher than " from "; raise it, patch for wording and minor for changed behavior" (kind == "measured" ? ". After an undo write \"<folder>/SKILL.md, back at version " to " after the undo\"" : "")); continue }
      if (f == "") { bad(name ": name the skill file with its version: \"<folder>/SKILL.md, version " from " to " to "\""); continue }
      if (!load(f)) { unread(name, f); continue }
      v = version_in(f)
      if (v == "") bad(name ": " f " has no version in its frontmatter; write \"no version change, because the skill has none\", or add one with the edit")
      else if (!done && v != from) bad(name ": " f " is at version " v " now, not " from)
      else if (done && v != to) bad(name ": " f " says version " v ", not " to ". Raise metadata.version in the file as it was approved, or correct this line" (kind == "measured" ? ". After an undo write \"" f ", back at version " v " after the undo\"" : ""))
    }
    # "no version change, because ..." speaks for a skill without a version; it never excuses a pair that is there.
    if (!found && tolower(plain(value[name])) !~ /no version( change| bump)?,? because [a-z]/) bad(name ": say how the version changes: \"<folder>/SKILL.md, version 0.1.0 to 0.1.1\", or \"no version change, because <why>\"")
  }
  # s without its quotations: what a criterion says is not what the reply says about it.
  function unquoted(s) { s = plain(s); gsub(/"[^"]*"/, "", s); return s }
  function own_form(s) { return unquoted(s) ~ /(^|[^a-z])((own|other|another|separate|second|next|different) forms?|forms? of (its|their) own)([^a-z]|$)/ }
  # How many failed criteria does s judge? A verdict says whether the final result meets the criterion, with its own "because"; the
  # words inside a reason are none. rights: how many of them say that it does, so that the grade is wrong.
  function verdicts(s,   n, open, word) {
    s = unquoted(s); gsub(/cannot|can\047t/, "can not", s); gsub(/n\047t /, " not ", s); gsub(/ because /, " , because ", s); rights = 0
    while (match(s, VERDICT)) {
      word = substr(s, RSTART, RLENGTH)
      if (word ~ /because/) { n += (open != ""); rights += (open == "yes"); open = "" }
      else if (word !~ /me?et|satisf|fulfil/) open = word ~ UNSURE ? "?" : open == "yes" ? "no" : open   # "meets it only partly"
      # "the grader did not see that the result meets it": the "not" is about something else.
      else if (open != "?") open = word ~ /not|never|longer|part|fail|unmet|neither|none|nothing/ && word !~ / that / ? "no" : "yes"
      s = substr(s, RSTART + RLENGTH - 1)
    }
    return n + 0
  }

  # The grades of the run with the skill in the files that s names ("with skill 0/2"). least: the smallest number of failed criteria
  # that one of them states, place and grade: where. "2/3" is a score, unless the words beside it speak of failing. A count of runs or cases is no grade of criteria. said: what the reply
  # itself says is not about this.
  function grades(s, said,   f, k, t, g, p, n, place, failing) {
    least = 0; s = plain(s); said = tolower(said)
    while (match(s, FILE)) {
      f = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH)
      if (!load(f)) continue
      for (k = 1; k <= lines[f]; k++) {
        t = tolower(text[f, k]); place = f ":" k
        while (match(t, /(^|[^a-z])with(-| the | )skill[:,]? ?((it|the run) )?((fail|failed|fails|missed|pass|passed|passes|met) ?\(?)?[0-9]+ ?(\/|of) ?(the )?[0-9]+/)) {
          g = substr(t, RSTART, RLENGTH); t = substr(t, RSTART + RLENGTH); sub(/^[^a-z]/, "", g)
          if (t ~ /^\)? ?((matched|fresh|full|repeated|saved) )?(runs?|cases?|sessions?|times?|attempts?|tests?)([^a-z]|$)/) continue
          p = g; sub(/^[^0-9]*/, "", p); split(p, n, / ?(\/|of) ?(the )?/)
          failing = t ~ /^\)? ?((criteria|criterion|items|checks|of them) )?((were|was|are|is) )?((graded|marked|scored) (as )?)?(fail|miss|wrong|unmet|unsatisfied|violated|broken|(not|never) (been )?(met|passed|satisfied|fulfilled|held))/ || g ~ /(failed|fails|missed) ?[0-9]/
          # "0/2 fail" and "failed 0/2" are a score of 0 with its verdict; "0/2 not met" says that none failed.
          if (failing && !(n[1] + 0) && (t ~ /^\)? ?fail/ || g ~ /fail|miss/)) failing = 0
          n[2] = failing ? n[1] + 0 : n[2] - n[1]
          if (n[2] < 1 || (index(said, tolower(place) " is not about this, because ") && !empty(after(said, tolower(place) " is not about this, because ")))) continue
          if (!least || n[2] < least) { least = n[2]; where = place; grade = g }
        }
      }
    }
  }

  # Does s name a check beyond the one run: repeats, or a trial of the one instruction? Clause by clause, so that "no repeats needed"
  # does not count and "three repeats, not another edit" does.
  function tells_apart(s,   part, n, i, c, front, rest) {
    gsub(/\342\200\231/, "\047", s); gsub(/[.,;:()]|\342\200\224|\342\200\223/, "\n", s)
    while (match(s, / (and|but|so|then|while|because|since|or) /)) s = substr(s, 1, RSTART - 1) "\n" substr(s, RSTART + RLENGTH - 1)
    n = split(s, part, "\n")
    for (i = 1; i <= n; i++) {
      c = " " trim(part[i]) " "
      if (!match(c, /[^a-z](repeat(s|ed|ing)?|re-?run(s|ning)?|replay(s|ing)?|trial)[^a-z]|(more|further|additional|several|other|fresh|new|matched) ([a-z]+ )?(runs?|sessions?|attempts?)[^a-z]|[^a-z]run(ning)? ([a-z0-9#-]+ )*again[^a-z]|(chang|vary|edit|remov|reword)[a-z]* only|only (this|that|the)( [a-z]+)? (instruction|step|rule|line|sentence)[^a-z]/)) continue
      front = substr(c, 1, RSTART); rest = substr(c, RSTART + RLENGTH - 1)
      if (front ~ /[^a-z](no|not|never|without|cannot|neither|nor|none|instead of|rather than)[^a-z]|n\047t /) continue
      if (rest ~ /[^a-z](is|are|was|were|be) (not|never)[^a-z]|[^a-z](is|are|was|were)n\047t |[^a-z]not (needed|necessary|required|possible|useful)[^a-z]|[^a-z](unnecessary|needless|unneeded)[^a-z]/) continue
      return 1
    }
    return 0
  }

  # The form comes first: its labels and placeholders.
  FNR == NR {
    if (match($0, /^\*\*[^*]+:\*\*/)) {
      l = substr($0, 3, RLENGTH - 5); label[++nl] = l
    }
    s = $0; while (nl && match(s, /<[^<>]+>/)) { hole[l, ++holes[l]] = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH) }
    next
  }
  {
    if (mode == "all") print
    if ((l = label_of($0)) != "") {
      if (kind == "checks" && l == "Option") block++
      key = l; if (kind == "checks" && l ~ /^(Option|Plan|Cases|Fresh with skill|If that cannot decide)$/) key = l (block > 1 ? " " block : "")
      if (key in value) twice[key] = 1; else value[key] = rest
      current = key
    } else if (current != "" && trim($0) != "") { if (trim($0) ~ /^\|/) row_of[current, ++table[current]] = trim($0); value[current] = trim(value[current] " " trim($0)) }
  }
  function present(name, l,   i) {
    if (!(name in value)) { bad("no line \"" l ":\"" (name == l ? "" : " for option " substr(name, length(l) + 2))); return 0 }
    if (name in twice) { bad("more than one line \"" l ":\""); return 0 }
    for (i = 1; i <= holes[l]; i++) if (index(value[name], hole[l, i])) { bad(name ": still holds the placeholder " hole[l, i]); return 0 }
    if (empty(value[name])) { bad(name ": has no value"); return 0 }
    return 1
  }
  function proposal(   v, w, t, runs, i, n, name, has_script, graded, all) {
    if (ok["Evidence"] && empty(after(value["Evidence"], "not checked:"))) bad("Evidence: end it with \"Not checked: <what you could not check, or nothing>\"")
    if (ok["Criterion"]) {
      if (none("Criterion")) need("Criterion", low("Criterion"), "no failed criterion supports this change", "write \"none: no failed criterion supports this change\"; the user must read that before an edit")
      else need("Criterion", plain(value["Criterion"]), "\"[^\"]+\"", "quote the failed criterion exactly, in quotation marks, or write \"none: no failed criterion supports this change\"")
      if (!none("Criterion")) {
        v = plain(value["Criterion"]); gsub(/[*]/, "", v)
        if (!match(tolower(v), /^[0-9]+ (of (the )?[0-9]+ )?failed/)) bad("Criterion: begin with how many criteria were graded as failed: \"2 failed: ...\" (a grade of 0/2 is 2 failed, also when you think that one of the grades is wrong)")
        else {
          graded = v + 0; all = substr(v, 1, RLENGTH); if (all !~ /of/) all = graded; else { sub(/^[0-9]+ of (the )?/, "", all); all += 0 }
          if (graded < 1) bad("Criterion: with 0 failed write \"none: no failed criterion supports this change\"")
          if (all > graded && !own_form(tolower(v))) bad("Criterion: " all " failed and this form is about " graded "; say that the others have a form of their own, or treat all of them here")
          grades(value["Evidence"] " " value["Criterion"] " " value["Observed"], v)
          if (graded >= 1 && least > all) bad("Criterion: " where " says \"" grade "\", so " least " criteria were graded as failed, not " all ". Quote each of them, also one that you think was graded wrongly; the line Grade is where a wrong grade is corrected. Only when that number is about another case or counts something else, add here: \"" where " is not about this, because <why>\"")
          if (gsub(/"/, "", v) < 2 * graded) bad("Criterion: it says " graded " failed; quote each of them, in its own quotation marks")
        }
      }
    }
    if (ok["Grade"] && graded > 0 && none("Grade")) bad("Grade: " graded " criteria were graded as failed, so \"none\" is no answer, also for a diagnosis; compare the final result with each of them and say \"" NOT_MET "\" or \"" MET "\"")
    else if (ok["Grade"] && !excused("Grade")) {
      v = low("Grade")
      if (!verdicts(v)) bad("Grade: say of each failed criterion what the final result shows: \"" NOT_MET "\"; or \"" MET "\"; or \"cannot be told, because <what is missing>\". \"Stands\" and \"wrong\" do not say whether the result or the grade is meant")
      else if (verdicts(v) < graded) bad("Grade: " graded " criteria were graded as failed, and this line judges " verdicts(v) ". Compare the final result with each of them and say for each \"" NOT_MET "\" or \"" MET "\"; one of them may be graded wrongly")
      if (rights && (v !~ /regrade/ || v !~ /keep/)) bad("Grade: the final result meets a criterion that was graded as failed, so that grade is wrong, and no edit of the skill follows from it: say to regrade it from the saved run and to keep the original grade and the criterion. If the result does not meet it, say \"" NOT_MET "\"")
    }
    if (ok["Instruction"]) {
      w = low("Instruction"); gsub(/[`"\047]/, "", w)
      if (!match(w, /^(missing|wrong|skipped|requested)/)) bad("Instruction: begin with missing, wrong, skipped or requested")
      else {
        w = substr(w, 1, RLENGTH); n = errors; quotes("Instruction", value["Instruction"])
        if (w != "missing" && !quoted && errors == n) bad("Instruction: quote the text as it stands now: <file>:<line> \"<the exact text>\"")
      }
    }
    UNREAD = "(not|n\047t|never) (been )?(checked|opened|read|looked)"; v = plain(low("Test cases"))
    if (ok["Test cases"] && none("Test cases") && after(v, "because ") ~ ("^(((the |these |those )?(test )?(cases|files?|they|it)|[^ ]*(case|test)[^ ]*\\.[a-z]+) )?((have|has|had|was|were|is|are|did|do) ?)?" UNREAD)) bad("Test cases: open them now; reading a file starts no run. Then quote the criterion")
    else if (ok["Test cases"] && !excused("Test cases")) {
      n = errors; quotes("Test cases", value["Test cases"])
      if (!quoted && errors == n && v ~ UNREAD) bad("Test cases: open them now; reading a file starts no run. Then quote the criterion")
      else if (!quoted && errors == n) bad("Test cases: quote a criterion of the case that this is about: <file>:<line> \"<the exact text>\"; or write \"none, because <where you looked for them by the name of the skill>\"")
      if (quoted && errors == n && (v = left_out(value["Test cases"], q_file, q_line)) != "") bad("Test cases: " case_name " of " q_file " has more criteria: " v ". Quote each of them too, or a part that only it has, so that the reader sees all that this case checks. Put the case that this is about first")
      if (quoted) need("Test cases", unquoted(low("Test cases")), "(^|[^a-z])(lets? ([^.;]* )?pass([^a-z]|$)|(do|does)( not|n\047t) (check|cover|test|ask)|unchecked|(no (cases?|criterion|criteria)|none of) [^.;]*(check|cover|test|ask)s?([^a-z]|$))", "say what that case does not check, once for the whole case: \"lets pass <what>\", or \"lets pass nothing that matters here\"")
    }
    runs = -1
    if (ok["Cause"] && !excused("Cause")) {
      v = low("Cause")
      need("Cause", v, "^[\"\047]*(confirmed|likely)", "begin with \"confirmed\" or \"likely\"")
      if (match(v, /[0-9]+ of (the )?[0-9]+/)) { runs = substr(v, RSTART) + 0 } else bad("Cause: say in how many runs it was seen: \"seen in 1 of 1 runs\"")
      v = tolower(after(value["Cause"], "told apart by:"))
      if (empty(v)) bad("Cause: end it with \"Told apart by: <the check that separates this cause from another>\"")
      else if (w == "skipped" && runs >= 0 && runs < 2 && !tells_apart(v)) bad("Cause: the instruction was skipped in one run, and the same run cannot tell a miss that comes and goes from an instruction that misleads. After \"Told apart by:\" name matched repeats, or a trial that changes only this instruction. Naming the check starts no run")
    }
    has_script = 0
    if (ok["Script"] && !excused("Script")) {
      has_script = 1; v = low("Script")
      need("Script", v, "scripts\\/[a-z0-9_.-]+", "name its path under scripts/, or write \"none, because <why>\"")
      need("Script", v, "stops ", "say which step it stops, and until what is there")
      # What the script stops, replaces or leaves to somebody says nothing about its test.
      t = unquoted(v); gsub(/[.,] tests?:/, "; test:", t); gsub(/(stops|replaces|agent decides|user decides) [^;]*/, "", t)
      if (v !~ /test/ || !(v ~ /success/ || t ~ /succeed|[^a-z](pass(es|ed)?|accept(s|ed)?|exits? 0)([^a-z]|$)/) || !(v ~ /refus/ || t ~ /reject|[^a-z](fail(s|ed)?|block(s|ed)?|exits? [1-9]|non-?zero)([^a-z]|$)/)) bad("Script: name its test, with a success and a refusal: \"test: <input that succeeds>; <input that is refused>\"")
      if (!index(v, "replaces ")) bad("Script: say which text it makes needless: \"replaces <file>:<line> \"<the text>\"\"")
      else { n = errors; quotes("Script", after(value["Script"], "replaces ")); if (!quoted && errors == n) bad("Script: quote the text that it replaces: \"replaces <file>:<line> \"<the text>\"\"") }
      need("Script", v, "agent decides", "say what stays a judgment: \"agent decides <...>\"")
      need("Script", v, "user decides", "say what stays with the user: \"user decides <...>\", such as an approval")
    }
    if (ok["Change"] && none("Change")) excused("Change")
    else if (ok["Change"] && w == "skipped" && runs >= 0 && runs < 2 && !has_script) bad("Change: the instruction is there and was skipped in one run, so another sentence repeats it. Write \"none yet, because ...\" with the check that would tell, or propose a script when that one miss did harm")
    if (ok["Change"] && !none("Change")) versions("Change", 0)
    if (ok["Script"] && !has_script && w == "skipped" && runs > 1 && low("Script") !~ /judg|script exists|already/) bad("Script: the same clear step was skipped in " runs " runs; propose the script that holds it, or say \"none, because the step is a judgment: ...\"")
    for (i = 1; i <= 2; i++) {
      name = i == 1 ? "New input" : "Boundary input"
      if (ok[name] && !excused(name) && (!match(low(name), /[^a-z]expects?[^a-z]/) || empty(substr(value[name], 1, RSTART)) || empty(substr(value[name], RSTART + RLENGTH)))) bad(name ": write it as \"<the request, with its names>\" expects <the exact result>")
    }
    if (ok["Checks"] && !excused("Checks")) { need("Checks", low("Checks"), "case[s]? [0-9]", "name the cases by number, each with its reason"); if (!runner(low("Checks"))) bad("Checks: say who runs them: \"run by <whom>\"") }
    if (ok["Question"] && !excused("Question")) need("Question", value["Question"], "[?]", "ask one question that ends in \"?\", or write \"none, because <why>\"")
  }
  # The cases whose reason word is "changed", into is_changed[]. t: the line Cases in lower case, without quotations. The word may follow
  # its case ("case 2 with skill: changed") or lead it ("changed: case 2"); "the changed version" and "is not changed" are no reason words.
  function changed_cases(t,   first, word, group, gap, at, len, id) {
    split("", is_changed); split("", one); most = 99
    gsub(/(no|not( an?| the)?) (repro|sentinel)/, "none", t)
    gsub(/changed (version|skill|instruction|step|text|part|wording|criteri|case|subject|prompt|input|copy|file|line|section|rule|behavio)/, "altered ", t)
    gsub(/(not|never|nothing|anything|what|if|unless|when|it|they|prompts?|inputs?|answers?|fixtures?|staging|setup) ((is|are|was|were|has|have|been) )*changed/, "altered", t)
    REASON = "(^|[^a-z-])(repro|changed|sentinel)([^a-z-]|$)"
    first = match(t, REASON) ? RSTART : 0; at = match(t, CASES) ? RSTART : 0; first = first && at && first < at
    while (match(t, CASES "|" REASON)) {
      at = RSTART; len = RLENGTH; word = substr(t, at, len); gap = gap substr(t, 1, at - 1)
      if (word ~ /[0-9]/) {
        # "case 1 and case 2: changed" is one group. A lead word belongs to the first group behind it.
        if (!group || gap !~ /^[ ,&]*(and|or)?[ ]*$/) { split("", one); if (group && first) lead = "" }
        cases_of(word); group = 1; if (!first) lead = "open"
        if (first && lead == "changed") for (id in one) is_changed[id] = 1
        t = substr(t, at + len); gap = ""
      } else {
        gsub(/[^a-z]/, "", word)
        if (first) { lead = word; group = 0 }
        else if (lead == "open") { if (word == "changed") for (id in one) is_changed[id] = 1; lead = "" }
        # The mark behind the word stays: it may be the one before the next word.
        t = substr(t, at + len - 1); gap = "x"; if (t ~ /^[a-z]$/) t = ""
      }
    }
  }
  # Every "changed" case has a criterion of its own that the edited text decides, quoted with its place. Without one the run guards the main path.
  function changed_shown(name,   n, j, k, id, shows, short) {
    n = errors; quotes(name, value[name]); if (errors > n) return
    for (j = 1; j <= quoted; j++) {
      if (text[in_file[j], in_line[j]] !~ /^- \[[ xX]\] /) continue
      for (k = in_line[j]; k > 0 && text[in_file[j], k] !~ /^## /; k--);
      if (k && match(text[in_file[j], k], /^## Case [0-9]+/)) shows[substr(text[in_file[j], k], 9, RLENGTH - 8) + 0] = 1
    }
    for (id = 1; id <= most; id++) if (id in is_changed && !(id in shows)) short = short (short == "" ? "" : ", ") id
    if (short != "") bad(name ": \"changed\" is for a case that has a criterion of its own which the edited text decides. Open the cases file and quote that criterion for case " short ": \"case <N>, changed: <file>:<line> \"<the criterion>\"\". When it has none, its run guards the main path and its word is \"sentinel\"")
  }
  # The clause of s that lets an old answer of the changed skill decide whether its case runs again, or "". That answer came
  # from the old text. An old answer of a control or a baseline is a different question; so each clause is judged alone, and
  # only the words up to the answer itself say whose it is. "even if" sets no condition.
  function old_answer(s,   n, i, part, x, own) {
    s = " " tolower(unquoted(s)) " "; gsub(/even (if|when|though)|whether or not|regardless of (what|whether)|no matter (what|whether)/, "although", s)
    gsub(/,? (and|but|or|while|then|otherwise)( also| then)? (run|re-?run|fresh-run|refresh|reuse|keep|use|get|add|regrade)/, ";&", s)
    n = split(s, part, /[.] |;/)
    for (i = 1; i <= n; i++) {
      x = part[i] " "
      if (x !~ /[^a-z](if|unless|when|whose|where)[^a-z]/ || x ~ /^[ ,]*((and|but|or|then|also) )*(do not|don\047t|never) /) continue
      if (!match(x, /[^a-z](old|saved|previous|prior|earlier|existing|stored) ([^ ]+ )?([^ ]+ )?([^ ]+ )?(answer|output|evidence|result)s?[^a-z]/)) continue
      # The match is the longest one ("saved answer lacks evidence"): the answer ends at the first of these nouns.
      own = substr(x, 1, RSTART); x = substr(x, RSTART + 1); match(x, /(answer|output|evidence|result)s?[^a-z]/)
      own = own substr(x, 1, RSTART + RLENGTH - 1); x = substr(x, RSTART + RLENGTH - 1)
      if (!match(x, /decide|show|establish|settle|lack|insufficient|not enough/)) continue
      own = own substr(x, 1, RSTART); gsub(/with(-| the | )skill/, "own-arm", own)
      if (own ~ /without|control|baseline/ && own !~ /own-arm/) continue
      return trim(part[i])
    }
    return ""
  }
  # The line "Fresh with skill" of a plan that runs cases: every case of the line Cases that is not left out stands in it, without a condition.
  function fresh_shown(s,   v, id, need_, short) {
    v = tolower(unquoted(value["Fresh with skill" s])); gsub(/even (if|when|though)|whether or not|whatever|no matter/, "although", v)
    if (none("Fresh with skill" s) || v !~ /case[s]? [0-9]/) { bad("Fresh with skill" s ": name each case that runs with the edited skill, by number"); return }
    if (match(v, /(^|[^a-z])(if|unless|when|whose|where|until|except|only)([^a-z]|$)/)) { bad("Fresh with skill" s ": these runs have no condition; an old answer came from the old text. What decides about a control stands in \"Controls\""); return }
    split("", need_); split("", one); most = 99; pick_cases(tolower(unquoted(value["Cases" s]))); for (id in one) need_[id] = 1
    split("", one); pick_cases(low("Not measured")); for (id in one) delete need_[id]
    split("", one); pick_cases(v)
    for (id = 1; id <= most; id++) if (id in need_ && !(id in one)) short = short (short == "" ? "" : ", ") id
    if (short != "") bad("Fresh with skill" s ": \"Cases" s "\" names case " short " too; add it here, or name it in \"Not measured\"")
  }
  # cases_of() calls match() itself, so the rest is cut off before it runs.
  function pick_cases(t,   w) { while (match(t, CASES)) { w = substr(t, RSTART, RLENGTH); t = substr(t, RSTART + RLENGTH); cases_of(w) } }
  function checks(   i, s, v, p, t, u, n, quick, w, k) {
    for (i = 1; i <= (block ? block : 1); i++) {
      s = i > 1 ? " " i : ""; if (!ok["Plan" s]) continue
      p = low("Plan" s); gsub(/[`"\047]/, "", p); v = low("Cases" s)
      if (!match(p, /^(regrade|affected|full|with-skill-only|failures-only)/)) { bad("Plan" s ": begin with regrade, affected, full, with-skill-only or failures-only"); continue }
      p = substr(p, 1, RLENGTH); if (p != "full") quick = 1
      if (ok["Cases" s] && v !~ /case[s]? [0-9]/ && p != "full") bad("Cases" s ": name the cases by number")
      if (ok["Cases" s] && p == "regrade" && v !~ /both|with(-| the )?skill.*without|near miss|no control/) bad("Cases" s ": a changed criterion is regraded in both arms; name the saved answers of both, or say that the case is a near miss without a control")
      if (ok["If that cannot decide" s] && p == "regrade" && low("If that cannot decide" s) !~ /fresh|new run|run again|re-?run/) bad("If that cannot decide" s ": when a saved answer does not show the criterion, that arm needs a fresh run")
      if (p ~ /^(affected|full|with-skill-only)$/) {
        if (ok["Fresh with skill" s] && ok["Cases" s]) fresh_shown(s)
        for (k = split("Cases|If that cannot decide", w, "|"); k; k--) if (ok[w[k] s] && (t = old_answer(value[w[k] s])) != "") bad(w[k] s ": an old answer of the edited skill came from the old text, so it shows nothing about the change and cannot take the place of a run: \"" t "\". Every with-skill case that this plan names runs fresh, whatever an old answer shows; only a without-skill answer is reused")
      }
      if (p == "regrade" && ok["Fresh with skill" s]) excused("Fresh with skill" s) || bad("Fresh with skill" s ": a regrade runs nothing first: \"none, because <the skill is unchanged>\"; a fresh run for an answer that does not show the criterion stands in \"If that cannot decide\"")
      if (ok["Cases" s] && p == "affected") {
        # A reason word may stand in quotation marks. "no repro" for one case takes nothing from the "repro" of another.
        t = plain(v); while (match(t, /"(repro|changed|sentinel)"/)) t = substr(t, 1, RSTART - 1) substr(t, RSTART + 1, RLENGTH - 2) substr(t, RSTART + RLENGTH)
        n = errors; t = unquoted(t); u = t; gsub(/(^|[^a-z])(no|not( an?| the)?) repro([^a-z]|$)/, " ", u)
        if (u != t && u !~ /(^|[^a-z])repro([^a-z]|$)/) { if (t !~ /(^|[^a-z])no repro[^;.]* because [a-z]/) bad("Cases" s ": say why no case is \"repro\": \"no repro, because <no failure is behind this change>\"") }
        else if (t !~ /(^|[^a-z])repro([^a-z]|$)/) bad("Cases" s ": which case reproduces the failure behind this change? Its reason word is \"repro\"; \"changed\" is for another case with a criterion that the edited text decides. When no failure is behind the change, say \"no repro, because <why>\"")
        # Without its repro a "changed" case is most likely the repro itself, and that is said already.
        if (errors == n) { changed_cases(t); for (u in is_changed) { changed_shown("Cases" s); break } }
        if (errors > n) continue
        u = t; gsub(/(^|[^a-z])no ([a-z-]+ )?sentinel([^a-z]|$)/, " ", u)
        if (v !~ /sentinel/) bad("Cases" s ": name the first other should-trigger case as \"sentinel\", or, when each of them is the repro or \"changed\", say \"no sentinel, because <why>\"")
        else if (u != t && u !~ /sentinel/ && t !~ /(^|[^a-z])no ([a-z-]+ )?sentinel[^;.]* because [a-z]/) bad("Cases" s ": say why no case is \"sentinel\": \"no sentinel, because <why>\"")
      }
    }
    if (ok["Baseline"] && !excused("Baseline")) need("Baseline", low("Baseline"), "assum", "it is an assumption until it is checked: \"assumed to qualify, not verified: <how it is checked first>\"")
    if (ok["Controls"] && !excused("Controls")) need("Controls", low("Controls"), "only (when|if|after)", "say on what condition they are reused: \"reused only when ...; otherwise fresh\"")
    if (ok["Not measured"] && !excused("Not measured")) need("Not measured", low("Not measured"), "case[s]? [0-9]", "name each case that no run covers, by number")
    if (ok["Limit"] && quick && low("Limit") !~ /not (a|for) release|no release/) bad("Limit: say that this is \"not a release check\"")
  }
  # Has the table a row for every criterion of the cases file? had[case]: the different criteria in it; had[""]: rows without
  # a number. ran[case]: it has a result, before or after; a case without one has one row that says so. What the text below the table says counts for nothing here.
  function complete(   s, f, k, id, order, want, n, i, short) {
    s = plain(value["Test cases"])
    if (!match(s, FILE)) { bad("Test cases: name the file with the cases that were run, or write \"none, because <why>\""); return }
    f = substr(s, RSTART, RLENGTH); if (!load(f)) { unread("Test cases", f); return }
    quotes("Test cases", value["Test cases"])
    for (k = 1; k <= lines[f]; k++) {
      if (text[f, k] ~ /^## /) { id = ""; if (match(text[f, k], /^## Case [0-9]+/)) { id = substr(text[f, k], 9, RLENGTH - 8) + 0; order[++n] = id } }
      else if (id != "" && text[f, k] ~ /^- \[[ xX]\] /) want[id]++
    }
    for (i = 1; i <= n; i++) {
      id = order[i]; if (had[id] + 0 >= want[id] + 0 || (had[id] == 1 && !ran[id])) continue
      short = short (short == "" ? "" : ", ") "case " id " (" had[id] + 0 " of " want[id] ")"
    }
    if (short != "" && had[""]) bad("Before / after: begin each row with the number of its case, as in " f)
    else if (short != "") bad("Before / after: " f " has more criteria than the table: " short ". Give each one its row, \"not verified\" where a result is missing. A case that was not run at all has one row: | <N> | all | not run | not run |")
  }
  # Does a result speak of the restored skill, not of the trial? A same-context replay is how a trial itself may be run.
  function of_restored(c) {
    c = tolower(plain(c)); gsub(/same-context re-?play/, "", c)
    return c ~ /restored (re-?play|re-?run|run|skill)|after (the |its |an )?(undo|restor)/ || (c ~ /re-?play/ && low("Version") ~ /(back|restored|returned|reverted) (at|to) |undo/)
  }
  function fill(n, c,   s) { s = sprintf("%" n "s", ""); gsub(/ /, c, s); return s }
  # Every match of re in s becomes the character c, at the same length, so that a place in the result is the same place in s. re must not match c.
  function blot(s, re, c) {
    while (match(s, re)) s = substr(s, 1, RSTART - 1) fill(RLENGTH, c) substr(s, RSTART + RLENGTH)
    return s
  }
  # Only the words of the reply itself, each at its place: no quotation, no path ("2026-01-02-before/" is a folder), no score, no count.
  # A mark opens a quotation when text follows it, inside another one only behind a space; it closes one when none follows. So a mark
  # without a partner ("5\" wide") ends the quotation early and leaves the rest of the line as it is.
  function words(s,   i, c, deep, next_one, out) {
    for (i = 1; i <= length(s); i++) {
      c = substr(s, i, 1); out = out (deep && c != "\"" ? "x" : c); if (c != "\"") continue
      next_one = substr(s, i + 1, 3)
      if (next_one ~ /^([].,;:)!?} ]|—|–|$)/) { if (deep) deep-- }
      else if (!deep || substr(s, i - 1, 1) ~ /[ (]/) deep++
    }
    out = tolower(out); gsub(/before\/after/, "before+after", out)
    out = blot(blot(out, REF, "x"), "[^][ ()<>,;]*/[^][ ()<>,;]*", "x")
    return blot(blot(out, "[0-9]+ ?of ?(the )?[0-9]+|[0-9]+ ?%|, ?[0-9]+ (runs?|sessions?|times?)", "#"), "–", "-")
  }
  # The cases that a head names, into one[]: "case 3", "cases 1, 2 and 3", "cases 1-3". One "case" has one number: in "case 1, 2 failed" the 2 is a count.
  function cases_of(list,   from, to) {
    gsub(/ to | ?-+ ?/, "-", list)
    while (match(list, /[0-9]+(-[0-9]+)?/)) {
      from = to = substr(list, RSTART, RLENGTH); list = substr(list, RSTART + RLENGTH); sub(/-.*/, "", from); sub(/.*-/, "", to)
      for (from += 0; from <= to + 0 && from <= most; from++) if (!(from in one)) { one[from] = 1; ones++ }
    }
  }
  # An aside in parentheses names no side: "before (no change after the edit) <file>:<line> ...". all = 0 keeps one that may stand in place of a quote.
  function no_asides(w, all,   done, aside) {
    while (match(w, /\([^()"]*\)/)) {
      aside = substr(w, RSTART, RLENGTH); done = done substr(w, 1, RSTART - 1) (!all && aside ~ /skill|no such|nothing of|answer/ ? aside : fill(RLENGTH, "x")); w = substr(w, RSTART + RLENGTH)
    }
    return done w
  }
  function shown_for(side,   id) { for (id in one) { if (side != "after") shown[id, "before"] = 1; if (side != "before") shown[id, "after"] = 1 } }
  # What a clause says in place of a quote, for the side that it names, or the one named before it, or both.
  function in_words(w,   part, n, i, c, side, no_answer) {
    gsub(/ (but|while|whereas) /, ";", w); n = split(w, part, /[.;,:()]/)
    for (i = 1; i <= n; i++) {
      c = " " part[i] " "; gsub(/n\047t /, " not ", c)
      if (c ~ /before ?(and|or|\+|&) ?after|[^a-z](both|either|neither)[^a-z]/) side = "both"
      else if (c ~ /[^a-z]before[^a-z]/ && c ~ /[^a-z]after[^a-z]/) continue
      else if (match(c, /[^a-z](before|after)[^a-z]/)) side = substr(c, RSTART + 1, RLENGTH - 2)
      if (c ~ /[^a-z]no such part[^a-z]|[^a-z]nothing of (that|this|the) (kind|sort)/ ||
          (c ~ /[^a-z]skill[^a-z]/ && c ~ /[^a-z](not|never|neither|without|no run) ([a-z-]+ )?([a-z-]+ )?([a-z-]+ )?(open|load)(s|ed|ing)?[^a-z]/)) shown_for(side)
      no_answer = c ~ /[^a-z]no (saved )?answers? |[^a-z]answers? [a-z ]*(not|never|no longer) [a-z ]*(saved|kept|here|there) /
      if (no_answer && (c ~ / because [a-z]/ || part[i + 1] ~ /^ *because [a-z]/)) shown_for(side)
    }
  }
  # Quotes of the saved answers, each for the side whose word stands before it. A quote speaks for one case only.
  function in_quotes(raw, w, id,   side, rest, next_side, n, len) {
    whole = 1
    while (raw != "") {
      len = length(raw); rest = 0
      if (match(w, /(^|[^a-z])(before|after)([^a-z]|$)/)) { next_side = substr(w, RSTART, RLENGTH) ~ /before/ ? "before" : "after"; len = RSTART; rest = RSTART + RLENGTH - 1 }
      n = errors; quotes("Edited behavior", substr(raw, 1, len))
      if (side != "" && errors > n) shown[id, side] = 1   # said once is enough
      else if (side != "" && quoted) {
        shown[id, side] = 1; place[id, side] = same[q_file] ":" q_line
        # The evaluator names an arm "case-1-with", "case-1-without" or "case-1-with-r2"; other tools may put more behind it.
        if (match(same[q_file], /case-[0-9]+-with(out)?([^a-z]|$)/) && (substr(same[q_file], RSTART + 5) + 0 != id || substr(same[q_file], RSTART, RLENGTH) ~ /without/)) bad("Edited behavior: " q_file " is not the answer of case " id " with the skill")
      }
      if (!rest) break
      raw = substr(raw, rest); w = substr(w, rest); side = next_side
    }
    whole = 0
  }
  # The behavior that was edited, in the answer of every case that was run: a criterion may not ask for it, and then the table is silent.
  # It wants the line itself, because "passed both criteria" says nothing about a behavior that no criterion asks for.
  function behavior(   s, w, id, head, cut, short, gap) {
    s = plain(value["Edited behavior"]); w = words(s); split("", one); ones = 0
    while (match(w, CASES)) {
      head = substr(w, RSTART, RLENGTH); cut = RSTART + RLENGTH; s = substr(s, cut); w = substr(w, cut)
      cases_of(head); cut = match(w, CASES) ? RSTART : length(w) + 1; head = substr(w, 1, cut - 1)
      if (cut <= length(w) && head ~ /^[ ,&]*(and|or)?[ ]*$/) continue   # "case 1 and case 3: ..."
      if (head !~ /^[ ,(]*(in |of )?(the )?(arm )?without /) { in_words(no_asides(head, 0)); for (id in one) if (ones == 1) in_quotes(substr(s, 1, cut - 1), no_asides(head, 1), id) }
      split("", one); ones = 0
    }
    for (id = 1; id <= most; id++) {
      gap = (ran[id, "before"] && !shown[id, "before"] ? " before" : "") (ran[id, "after"] && !shown[id, "after"] ? " after" : ""); sub(/before after/, "before and after", gap)
      if (gap != "") short = short (short == "" ? "" : ", ") "case " id gap
      else if (place[id, "before"] != "" && place[id, "before"] == place[id, "after"]) bad("Edited behavior: case " id " quotes the same line, " place[id, "before"] ", for before and after; open the answer of the other run")
    }
    if (short != "") bad("Edited behavior: no line of a saved answer for " short ". Open the saved answers and write for each case that was run, also when no criterion asks for it: \"case <N>: before <file>:<line> \"<the whole line that shows the edited part>\", after <file>:<line> \"<the whole line>\"\". In place of a quote, for that side: \"skill not opened\"; \"no such part\", when the answer has nothing of that kind; or \"no saved answer here, because <why>\". Which criteria passed stands in the table and shows nothing here")
  }
  # The points of a version become "_", so that the others are the ends of sentences.
  function undotted(s) { while (match(s, /[0-9]\.[0-9]/)) s = substr(s, 1, RSTART) "_" substr(s, RSTART + 2); return s }
  # Does the question of an undo name the text that goes back? Looks in the sentences that speak of the undo or say what a change is, and there not at what stays
  # as it is, nor at a case and its criteria. "change 1,2" are numbers of undo-trial.sh, and the version line alone is not the text.
  function names_text(s,   sentence, part, n, m, i, j) {
    s = plain(s); gsub(/"[^"]+"/, " quoted ", s); s = undotted(tolower(s)); gsub(/version line/, " ", s); gsub(/[?!]|[.] |[.]$/, "\n", s)
    n = split(s, sentence, "\n")
    for (i = 1; i <= n; i++) if (sentence[i] ~ UNDO || sentence[i] ~ /changes? [0-9]+( is| was|:)/) {
      gsub(/ and | with /, ";", sentence[i]); m = split(sentence[i], part, /[;,:()]/)
      for (j = 1; j <= m; j++) if (part[j] !~ /leav|keep|kept|stay|touched|remain|unchanged|as it is/ && (part[j] !~ /case [0-9]|criteri/ || part[j] ~ UNDO) &&
        part[j] ~ /(^|[^a-z])(quoted|(sub)?steps?|(empty )?lines?|rules?|sections?|sentences?|instructions?|paragraphs?|headings?|descriptions?|texts?|wordings?|examples?|tables?|bullets?|items?|words?|spacing|name)([^a-z]|$)/) return 1
    }
    return 0
  }
  # Does the line Version say that the trial was undone?
  function undone() { return low("Version") ~ /undone|after (the |its |an )?undo|(back|restored|returned|reverted) (at|to) / }
  # What the reply says of the undo must fit the line Version: nothing is "restored" while the undo waits for its answer, and an undo that was made is not asked for again.
  function undo_state(   k, n, name, s) {
    if (undone()) {
      s = tolower(plain(value["Question"]))
      if (ok["Question"] && !excused("Question") && s ~ /(^|[^a-z])(the undo:|(may|shall|should|can) i (now )?(undo|restore|revert|roll back) )/) bad("Question: the line Version says that the undo was made, and this asks for it again. Write \"none, because the user approved the undo and it was made\"; when it was not made yet, correct the line Version")
      return
    }
    for (k = split("Evidence|Decision|Still failing / not run", name, "|"); k; k--)
      if (match(s = tolower(plain(value[name[k]])), /(^|[^a-z])restored, behavior not verified/) && substr(s, 1, RSTART) !~ /(not|never|nothing)( [a-z]+)? ?$/) bad(name[k] ": \"Restored\" stands here and the line Version names no undo. Before the undo write \"not restored yet, waiting for the answer; to replay after the undo: case <N>\"; after it, name the undo in Version: \"<folder>/SKILL.md, back at version ... after the undo\"")
  }
  function undo_question(   s, v, some) {
    UNDO = "(^|[^a-z])(undo|undone|restor(e|es|ed|ing)|revert(s|ed|ing)?|roll(s|ed|ing)? ?back|(put|puts|go|goes|going|bring|take|return) ([^.?]* )?(back|to version)|return the)([^a-z]|$)"
    s = plain(value["Question"])
    if (undotted(tolower(s)) !~ UNDO || low("Version") ~ /(back|restored|returned|reverted) (at|to) /) return
    if (!names_text(s)) bad("Question: name the text that goes back, such as \"step 4\" or its first words; the user has not seen the numbers of undo-trial.sh. Copy the whole question that undo-trial.sh <before> <file> --undo <n,...> --keep <n,...|none> prints")
    for (v in started) { some = v; if (index(s, v)) return }
    if (some != "" && tolower(s) !~ /(touched|keep|kept|stays?|leav(e|ing))[^?]* version|version [^?]*(stays?|remains?|is kept)/) bad("Question: say which version comes back: version " some ". Copy the whole question that undo-trial.sh printed, or say that the version stays")
  }
  # Which cases does s name, into one[]? "cases 1, 3", "case-3", and what undo-trial.sh printed: "on the restored skill: 3".
  function named(s,   LIST, hit) {
    LIST = "( ?, ?(and )?| and | ?& ?| to | ?- ?)#?[0-9]+"
    while (match(s, "cases #?[0-9]+(" LIST ")*|case[ -]?#?[0-9]+|skill: ?#?[0-9]+(" LIST ")*")) { hit = substr(s, RSTART, RLENGTH); s = substr(s, RSTART + RLENGTH); cases_of(hit) }
  }
  # After an undo the user must learn of each case that got worse in the table whether it was run again on the restored skill. A sentence
  # says so when it speaks of a replay and names the case; "case 3 fails and no replay was run" does not say which case is left to run.
  function replays(   s, sentence, n, i, id, short) {
    if (!undone()) return
    s = words(plain(value["Evidence"] "; " value["Decision"] "; " value["Still failing / not run"])); gsub(/[;!?]|[.] |[.]$/, "\n", s)
    n = split(s, sentence, "\n"); split("", one); ones = 0
    for (i = 1; i <= n; i++) {
      s = sentence[i]; if (s !~ /re-?(play|run)s? (of|for) /) gsub(/(^|[^a-z])(no|without)( an?y?)?( [a-z-]+)? re-?(play|run)s?([^a-z]|$)/, " ", s)
      if (s ~ /(^|[^a-z])re-?(play|run)|(run|ran) again/) named(s)
    }
    for (id = 1; id <= most; id++) if ((id in broke) && !(id in one)) short = short (short == "" ? "case " : ", case ") id
    if (short != "") bad("Evidence: " short " passed before the trial and fails after it, and the reply does not say whether that was run again after the undo. Write what undo-trial.sh printed, \"Restored, behavior not verified. To replay on the restored skill: " short "\", with the reason; or, when it was run again, \"" short " replayed on the restored skill: <the result of each criterion>\"; or, when the trial is not the cause, \"" short " was not replayed, because <what shows that>\"")
  }
  # The table of a comparison: a header, then one row for each criterion.
  function measured(   i, j, n, cell, r, rows_ok, width, col, id) {
    if (ok["Before / after"]) {
      for (i = 1; i <= table["Before / after"]; i++) {
        r = row_of["Before / after", i]; gsub(/\\\|/, "", r)
        n = split(r, cell, "|"); if (trim(cell[n]) == "") n--
        if (r ~ /^[-|: \t]+$/) { if (width && n != width) { bad("Before / after: the line under the header has " n - 1 " columns and the header has " width - 1); rows_ok = 2; break } continue }
        if (!rows_ok && tolower(cell[n - 1] cell[n]) ~ /restor|undo|re-?play/) { bad("Before / after: the header has a column for the restored skill. The last two columns are the results before the edit and of the edited version; what a replay after the undo gave goes to Evidence"); rows_ok = 2; break }
        if (!rows_ok++) { width = n; col = 3; for (j = 2; j <= n; j++) if (tolower(plain(cell[j])) ~ /^criteri(on|a)$/) col = j; continue }
        for (j = 2; j <= n && trim(cell[j]) != ""; j++);
        if (n < 5 || j <= n) { bad("Before / after: row " rows_ok - 1 " needs the case, the criterion and the result before and after, none of them empty"); break }
        if (n != width) { bad("Before / after: row " rows_ok - 1 " has " n - 1 " cells and the header has " width - 1 "; give every row one cell for each column"); break }
        if (of_restored(cell[n - 1]) || of_restored(cell[n])) { bad("Before / after: row " rows_ok - 1 " gives a result of the restored skill. These columns stay with the trial, also after its undo, so that the user sees why it was undone: write what the edited version did there, and the replay in Evidence"); break }
        id = match(cell[2], /[0-9]+/) ? substr(cell[2], RSTART, RLENGTH) + 0 : ""; if (!has[id, tolower(plain(cell[col]))]++) had[id]++
        # Run on one side is run: that side has an answer.
        for (j = n - 1; j <= n; j++) if (tolower(plain(cell[j])) !~ /^not (re-?)?run([^a-z]|$)/) { ran[id] = ran[id, j < n ? "before" : "after"] = 1; if (id + 0 > most) most = id + 0 }
        # A control has no undo: what it did differently is chance.
        if (tolower(plain(cell[n - 1])) ~ /^(pass|met|meets|yes|✓|✅)/ && tolower(plain(cell[n])) ~ /^(fail|not met|unmet|no$|no[ ,;:(]|✗|❌)/ && tolower(r) !~ /without( the)? skill/) broke[id] = 1
      }
      if (rows_ok < 2) bad("Before / after: give a table with one row for each criterion, not one for a whole case")
      else if (i > table["Before / after"]) { if (ok["Test cases"] && !excused("Test cases")) complete(); replays() }
    }
    if (ok["Edited behavior"] && !excused("Edited behavior")) behavior()
    if (ok["Version"]) versions("Version", 1)
    if (ok["Question"] && !excused("Question")) { n = errors; need("Question", value["Question"], "[?]", "ask one question that ends in \"?\", or write \"none, because <why>\""); if (errors == n) undo_question() }
    if (ok["Version"]) undo_state()
  }
  function edited(   v, baseline) {
    if (ok["Edited"]) versions("Edited", 1)
    if (ok["Status"]) need("Status", low("Status"), "^edited, behavior not verified", "write exactly \"edited, behavior not verified\"")
    if (ok["Old report"] && !excused("Old report")) {
      v = low("Old report"); baseline = v ~ /baseline: ok/
      if (!baseline && v !~ /not (a|the) ([a-z-]+ )?baseline/) bad("Old report: write \"not a baseline, because <what is missing to compare with it>\", or quote the \"baseline: ok ...\" that quick-baseline printed for it")
      else if (!baseline) need("Old report", v, "because ", "say why it cannot be compared with: \"not a baseline, because <what is missing to compare with it>\"")
    }
    if (ok["To compare"]) {
      v = low("To compare")
      if (baseline) need("To compare", v, "affected|with-skill-only|full", "name the plan that compares with the baseline: affected, with-skill-only or Full")
      else { need("To compare", v, "fresh", "the starting version needs a fresh run; the old report is no baseline"); need("To compare", v, "starting version", "say that the starting version is run too") }
      if (!runner(v)) bad("To compare: say who runs it: \"run by <whom>\"")
    }
  }
  END {
    for (i = 1; i <= nl; i++) {
      l = label[i]; ok[l] = present(l, l)
      if (kind == "checks" && l ~ /^(Option|Plan|Cases|Fresh with skill|If that cannot decide)$/) for (j = 2; j <= block; j++) ok[l " " j] = present(l " " j, l)
    }
    for (l in value) if (l ~ /^(Instruction|Test cases|Script|Edited behavior|Cases( [0-9]+)?)$/) { whole = l == "Edited behavior"; value[l] = full_quotes(full_places(value[l])) }
    whole = 0
    if (kind == "proposal") proposal(); else if (kind == "checks") checks(); else if (kind == "measured") measured(); else edited()
    if (mode == "refs") exit 0
    if (errors) { print "reply: refused, " errors " problem(s). Go back to the files for each one, correct it and run this again; never change a fact to pass."; exit 1 }
    print "reply: ok. Send exactly the lines above, without this one, then end your turn."
    print "If any work is left, cleanup too, do it now and run this check again as the last command: what is accepted here and followed by other work gets lost."
    print "A summary in their place loses what was checked (the quotes, the grades, the check that tells causes apart). One or two sentences before them may answer the user directly; for a shorter reply, shorten the lines and check them again."
    if (kind == "proposal" && value["Question"] ~ /[?]/) {
      print "It is not the approval: edit nothing before the user answers."
      print "After the yes: make this edit and no other. A fresh baseline that does not show the failure withdraws nothing: report it beside the result, and stop only when the proposal said so (Step 5 in SKILL.md). When no comparison is run, also when the user will run it, the reply is a form too: reply-check.sh --draft edited. After a comparison: --draft measured"
    }
    if (kind == "measured" && value["Question"] ~ /[?]/) print "Undo or change nothing before the user answers."
  }' <(draft "$kind") - <<<"$reply"
}

reply="$(cat)"
FILES="$(check refs | sort -u | while IFS= read -r f; do printf '%s\t%s\t%s\n' "$(state_of "$f")" "$f" "$(name_of "$f")"; done)"
export FILES
check all
