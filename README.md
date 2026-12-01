# Calendar Buffer Conflicts

Find room bookings that conflict once setup and teardown buffers are applied, including otherwise nonoverlapping bookings.

[Live service](https://gptenv-x402-catalog.defcronyke.workers.dev/calendar-buffer-conflicts) · [Free worked example](https://gptenv-x402-catalog.defcronyke.workers.dev/calendar-buffer-conflicts/example) · [OpenAPI](https://gptenv-x402-catalog.defcronyke.workers.dev/calendar-buffer-conflicts/openapi.json)

The paid route accepts JSON at `POST https://gptenv-x402-catalog.defcronyke.workers.dev/calendar-buffer-conflicts/v1/check`. One successful call costs **0.04 USDC on Base**. Use the `request` object from the example to preview the x402 V2 terms without signing a payment. Review the quote before using a funded client. Keep a successful settlement receipt before retrying an uncertain call.

## Check concurrent writes in PostgreSQL

Run the [reproducible booking example](examples/postgres) when a scheduler needs to prevent two independent requests from reserving the same room. It uses the same minute-based setup and teardown rules as the API. The API reports conflicts in a supplied schedule, and the database example enforces the rule when writes race.

## Run locally

Use Node.js 22 or later. Run `npm ci` and `npm test`. The pure operation in `service.mjs` runs offline. Its inputs are defined in `request.schema.json`. The included Cloudflare Worker requires a `PAY_TO` binding containing the seller’s authorized Base receiving address.

Support: [jeremy@jeremycarter.ca](mailto:jeremy@jeremycarter.ca).
