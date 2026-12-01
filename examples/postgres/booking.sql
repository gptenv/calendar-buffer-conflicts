-- Apply to a disposable database for the worked examples.
CREATE EXTENSION IF NOT EXISTS btree_gist;

CREATE TABLE booking_example (
  id text PRIMARY KEY CHECK (char_length(id) BETWEEN 1 AND 60),
  room text NOT NULL CHECK (char_length(room) BETWEEN 1 AND 60),
  starts_minute integer NOT NULL CHECK (starts_minute BETWEEN 0 AND 1000000000),
  ends_minute integer NOT NULL CHECK (ends_minute BETWEEN 0 AND 1000000000),
  setup_minutes integer NOT NULL DEFAULT 0 CHECK (setup_minutes BETWEEN 0 AND 1440),
  teardown_minutes integer NOT NULL DEFAULT 0 CHECK (teardown_minutes BETWEEN 0 AND 1440),
  cancelled boolean NOT NULL DEFAULT false,
  CHECK (starts_minute < ends_minute),
  CONSTRAINT booking_example_no_active_overlap EXCLUDE USING gist (
    room WITH =,
    int4range(starts_minute - setup_minutes, ends_minute + teardown_minutes, '[)') WITH &&
  ) WHERE (NOT cancelled)
);
