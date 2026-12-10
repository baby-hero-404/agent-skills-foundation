# is_valid_email: succeeds when the address contains an @ sign.
is_valid_email() {
  [[ "$1" == *@* ]]
}
