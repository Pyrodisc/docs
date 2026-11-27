# Pyrodisc API

The Pyrodisc API lets your own program read the Trove data that the Pyrodisc Trove site shows: leaderboards, player records, the delve of the week and the items, listings and price history of the Trove market. Your program sends a request to `api.pyrodisc.one` with your personal API key and gets the answer as JSON. The API is read-only, so nothing you send can change any data.

## The data is sample data for now

Every endpoint answers with invented players, leaderboards, delves and market items, listings and prices, the same ones the Trove site shows until the real source is connected. The numbers are not real, and the player ids, the market items and all values will change when real data arrives. Do not build anything on them yet.

## Start here

- [Get a key](getting-a-key.md): Make an API key in your account settings and send your first request.
- [Authentication](authentication.md): How to send the key, and what to do if it leaks.
- [Limits and errors](limits-and-errors.md): How many requests a key may make, how pages work and what every error means.

## Endpoints

- [Leaderboards](leaderboards.md): List the leaderboards and read one of them, page by page.
- [Players](players.md): Read one player's record.
- [Delves](delves.md): Read the delve of the week.
- [Market](market.md): Items, listings and price history of the Trove market.
