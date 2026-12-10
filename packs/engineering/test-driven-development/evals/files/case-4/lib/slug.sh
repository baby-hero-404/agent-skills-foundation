# Turns a title into a URL slug: lowercase, spaces to hyphens.
slugify() {
  printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr ' ' '-'
}
