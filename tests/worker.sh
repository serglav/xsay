#!/bin/bash
# Exercise a real isolated worker. A gated say records completion without audio.
set -euo pipefail
cd "$(dirname "$0")/.."
cli="$PWD/bin/xsay"
work="$(mktemp -d "${TMPDIR:-/tmp}/xsay-worker.XXXXXXXX")"
export USER="${work##*/}" XDG_CONFIG_HOME="$work/config"
pidfile="/tmp/xsay-$USER.pid"
fifo="/tmp/xsay-$USER.fifo"
test ! -e "$pidfile" && test ! -e "$fifo" || exit 1
trap 'printf "Worker check failed at line %s in %s\n" "$LINENO" "$work" >&2' ERR
cd "$work"
export PATH="$work:$PATH"
cat > say <<'STUB'
#!/bin/bash
for ((i=0; i<200; i++)); do
  if [ -e release ]; then
    printf '%s %s\n' "$PPID" "$*" >> played
    exit 0
  fi
  sleep 0.05
done
exit 1
STUB
chmod +x say

# Return from both producer shells before letting playback complete.
"$BASH" "$cli" first
worker="$(cat "$pidfile")"
test "$(ps -o pgid= -p "$worker" | tr -d ' ')" = "$worker"
"$BASH" "$cli" second
test "$(cat "$pidfile")" = "$worker"
touch release
for ((i=0; i<100; i++)); do
  if [ -f played ] && grep -q second played; then break; fi
  sleep 0.05
done
test "$(wc -l < played | tr -d ' ')" = 2
sed -n '1p' played | grep -q "^$worker .*first"
sed -n '2p' played | grep -q "^$worker .*second"

# The worker should stay available until its normal 30-second idle timeout.
start=$SECONDS
while kill -0 "$worker" 2>/dev/null && ((SECONDS - start < 40)); do
  sleep 1
done
test "$((SECONDS - start))" -ge 29
test ! -e "$pidfile"
if kill -0 "$worker" 2>/dev/null; then exit 1; fi
cd /
trash "$fifo" "$work"
printf 'Worker lifecycle passed with Bash %s\n' "$BASH_VERSION"
