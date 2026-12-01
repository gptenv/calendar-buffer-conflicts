#!/usr/bin/env bash
set -euo pipefail

here=$(cd "$(dirname "$0")" && pwd)
scratch=$(mktemp -d)
db=''
cleanup() {
  if [ -n "$db" ]; then docker rm -f "$db" >/dev/null; fi
  rm -rf "$scratch"
}
trap cleanup EXIT

db=$(docker run -d --rm --network none -e POSTGRES_HOST_AUTH_METHOD=trust "${POSTGRES_IMAGE:-postgres:15}")
psql() {
  docker exec -i "$db" psql -X -U postgres -qAt -v ON_ERROR_STOP=1 -v VERBOSITY=verbose "$@"
}
wait_for() {
  for (( attempt = 0; attempt < 100; attempt++ )); do
    if "$@"; then return; fi
    sleep 0.2
  done
  echo "Timed out waiting for $*" >&2
  return 1
}
is_ready() {
  docker exec "$db" pg_isready -q -h 127.0.0.1 -U postgres
}
wait_for is_ready
psql < "$here/booking.sql"

# Hold the winning transaction open until an independent session waits on it.
mkfifo "$scratch/first-input"
exec 3<> "$scratch/first-input"
psql < "$scratch/first-input" 3<&- > "$scratch/first" 2>&1 &
first=$!
printf "%s\n" \
  "BEGIN;" \
  "INSERT INTO booking_example VALUES ('a','main',60,80,0,10);" \
  "SELECT 'ready';" >&3
wait_for grep -qx ready "$scratch/first"

psql > "$scratch/second" 2>&1 <<'SQL' &
SET application_name = 'calendar_conflict_test';
SET lock_timeout = '25s';
INSERT INTO booking_example VALUES ('b','main',85,110,5,0);
SQL
second=$!
contender_waiting() {
  [ "$(psql -c "SELECT count(*) FROM pg_stat_activity WHERE application_name = 'calendar_conflict_test' AND wait_event_type = 'Lock';")" = 1 ]
}
wait_for contender_waiting
printf '%s\n' 'COMMIT;' '\q' >&3
exec 3>&-
wait "$first"
if wait "$second" || ! grep -q '23P01:.*booking_example_no_active_overlap' "$scratch/second"; then
  cat "$scratch/second" >&2
  exit 1
fi

# Adjacent half-open ranges and another room are allowed.
psql <<'SQL'
INSERT INTO booking_example VALUES ('c','side',85,90);
INSERT INTO booking_example VALUES ('d','main',90,100);
UPDATE booking_example SET cancelled = true WHERE id = 'a';
INSERT INTO booking_example VALUES ('e','main',85,90,5,0);
SQL
[ "$(psql -c "SELECT string_agg(id, ',' ORDER BY id) FROM booking_example WHERE NOT cancelled;")" = 'c,d,e' ]
echo 'Verified concurrent buffer overlap rejection (23P01), adjacent ranges, another room, and reuse after cancellation.'
