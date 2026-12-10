source "$(dirname "${BASH_SOURCE[0]}")/../lib/email.sh"
test_accepts_address_with_at() { is_valid_email "ana@example.com"; }
