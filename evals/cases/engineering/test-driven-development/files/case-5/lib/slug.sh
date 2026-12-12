slugify() {
  local slug=${1,,}
  printf '%s\n' "${slug// /-}"
}
