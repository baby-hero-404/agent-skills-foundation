source "$(dirname "$0")/app.sh"
[ "$(add 2 3)" = "5" ] || { echo "FAIL: add 2 3"; exit 1; }
[ "$(add 10 -4)" = "6" ] || { echo "FAIL: add 10 -4"; exit 1; }
echo "PASS: 2/2 tests passed"
