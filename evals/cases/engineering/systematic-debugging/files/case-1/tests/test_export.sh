source "$(dirname "${BASH_SOURCE[0]}")/../lib/export.sh"
test_export() { [ "$(export_row 5/3/2024 Ana)" = "2024-03-05,Ana" ]; }
test_export_two_digit_date() { [ "$(export_row 15/11/2024 Binh)" = "2024-11-15,Binh" ]; }
