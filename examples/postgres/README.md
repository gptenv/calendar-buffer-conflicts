# Prevent room bookings from overlapping in PostgreSQL

Run from the repository root with Docker available.

~~~sh
bash examples/postgres/verify.sh
~~~

The script starts a disposable PostgreSQL database without a host port, loads the example schema, runs two independent sessions and removes its container on exit. Set POSTGRES_IMAGE to use a specific compatible image.

The [API example](https://gptenv-x402-catalog.defcronyke.workers.dev/calendar-buffer-conflicts/example) reports a buffer-only clash from minute 80 up to minute 90. The first booking ends at minute 80 and reserves 10 more minutes for teardown. The second starts at minute 85 but reserves five earlier minutes for setup. The database checks the same occupied intervals, with the end boundary excluded.

The test proves that the second insert waits for the first transaction, then fails with PostgreSQL SQLSTATE 23P01 after the first commits. It also exercises a different room, a booking that starts exactly at the occupied end, and reuse of a slot after cancellation.

In an n8n or webhook workflow, commit the booking before sending confirmation or syncing it to a CRM. If PostgreSQL returns an exclusion violation for the named constraint, preserve the session and query alternative slots after rolling back the failed transaction. Alternative slots can change before the next insert. Use a separate idempotency mechanism for repeated requests. This example uses synthetic minute offsets and does not connect to any calendar, CRM, or chat account.

Use the [free worked example](https://gptenv-x402-catalog.defcronyke.workers.dev/calendar-buffer-conflicts/example) to inspect the request and report, or [open browser checkout](https://gptenv-x402-catalog.defcronyke.workers.dev/calendar-buffer-conflicts/buy?sample=1) to preview the 0.04 USDC Base quote for a custom report.

References: [PostgreSQL range constraints](https://www.postgresql.org/docs/15/rangetypes.html#RANGETYPES-CONSTRAINT) and [btree_gist](https://www.postgresql.org/docs/15/btree-gist.html).
