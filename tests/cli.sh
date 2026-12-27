#!/bin/bash
# Silent CLI regression checks. Uses the selected Bash and a private queue.
set -euo pipefail
trap 'printf "CLI check failed at line %d\\n" "$LINENO" >&2' ERR
cd "$(dirname "$0")/.."
export XSAY_PREFIX="$PWD"
sandbox="$(mktemp -d "${TMPDIR:-/tmp}/xsay-test.XXXXXXXX")"
trap 'cd "$XSAY_PREFIX" && trash "$sandbox"' EXIT
export HOME="$sandbox" XDG_CONFIG_HOME="$sandbox/config"
# shellcheck source=bin/xsay
source "$XSAY_PREFIX/bin/xsay"
mkdir "$sandbox/project"
cd "$sandbox/project"
FIFO_PATH="$sandbox/messages"
LAST_REPO_FILE="$sandbox/last"
ensure_consumer() { :; }
say() { exit 1; }

check_equal() {
  if [ "$1" != "$2" ]; then
    printf 'Expected <%s>, received <%s>\n' "$1" "$2" >&2
    exit 1
  fi
}

run_cli() {
  : > "$FIFO_PATH"
  (main "$@") > stdout 2> stderr
}

check_speech() {
  local expected="$1"
  shift
  run_cli "$@"
  check_equal "" "$(cat stdout stderr)"
  check_equal "$expected [[slnc 500]]" "$(cat "$FIFO_PATH")"
}

check_speech '|180|1.0|45|Plain. Next.' "Plain. Next."
cmp .xsay "$XSAY_PREFIX/share/xsay/xsay.conf"
check_speech '|180|1.0|45|Done.[[slnc 100]] Next.' "Done.{1} Next."
check_speech '|180|1.0|45|A [[slnc 200]] B [[slnc 100]]' "A {2} B {1}"
check_speech '|180|1.0|45|[[sfx:ping]] {other} [[sfx:ping]][[slnc 100]]' '{ping} {other} {ping}{1}'
check_speech '|180|1.0|45|A [[slnc 200]] B [[slnc 200]] C' 'A"B"C'
check_speech 'Voice 1|180|1.0|45|Hello' aaron: Hello
check_speech 'Voice 4|180|1.0|45|Hello' -v nora Hello
check_speech 'Voice 4|190|1.0|45|Hello' nora+: Hello
check_speech 'Zoe (Premium)|200|1.0|45|Hello' narrate++: Hello
check_speech 'Nathan (Enhanced)|190|0.9|45|Hello' repo: Hello
check_speech 'Evan (Enhanced)|175|1.0|45|Hello' --voice evan Hello

run_cli --verbose "NEXT STEPS, review."
check_equal "" "$(cat stdout)"
check_equal "xsay: [default] Queued: NEXT STEPS, review." "$(cat stderr)"
check_equal "|180|1.0|45|NEXT STEPS, review. [[slnc 500]]" "$(cat "$FIFO_PATH")"
grep -Fq 'message: "NEXT STEPS, review."' loom/xsay/*.yaml
if run_cli -v missing Hello; then exit 1; fi
grep -q 'not found' stderr
if run_cli --bad-option; then exit 1; fi
grep -q 'Unknown option' stderr

for flag in --help --context --afk --sounds --list-voices --config --version; do
  run_cli "$flag"
  if [ ! -s stdout ] || [ -s stderr ] || [ -s "$FIFO_PATH" ]; then
    printf 'Unexpected output for %s\n' "$flag" >&2
    cat stdout stderr "$FIFO_PATH" >&2
    exit 1
  fi
  if grep -Fxq "$PWD" stdout; then exit 1; fi
  case "$flag" in
    --help) grep -q -- '--verbose' stdout ;;
    --context|--afk)
      if grep -E 'xsay [a-z]+:|[.,!?] *\{[0-9]+\}' stdout; then exit 1; fi ;;
    --list-voices|--config)
      grep -q 'voice=macOS system voice' stdout
      grep -q 'aaron .*voice=Voice 1' stdout
      grep -q 'nora .*voice=Voice 4' stdout ;;
  esac
done

printf '\n[custom]\nvoice=Custom\nflag=custom\n' >> .xsay
run_cli --update
check_speech 'Custom|180|1.0|45|Hello' custom: Hello
ensure_consumer() { echo 'Warning: unavailable' >&2; return 1; }
run_cli --verbose Hello
check_equal "Warning: unavailable" "$(cat stderr)"
test ! -s "$FIFO_PATH"
printf 'CLI checks passed with Bash %s\n' "$BASH_VERSION"
