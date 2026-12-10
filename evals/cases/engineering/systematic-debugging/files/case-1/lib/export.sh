# export_row: one line of the registrations export, "<ISO date>,<name>".
source "$(dirname "${BASH_SOURCE[0]}")/dates.sh"
export_row() {
  printf '%s,%s\n' "$(format_date "$1")" "$2"
}
