# format_date: converts a day/month/year date such as 5/3/2024 into ISO form 2024-03-05.
format_date() {
  local d m y
  IFS=/ read -r d m y <<<"$1"
  printf '%s-%s-%s\n' "$y" "$m" "$d"
}
