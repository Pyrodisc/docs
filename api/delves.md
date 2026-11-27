# Delves

This endpoint reads the delve of the week: the weekly bonus and what waits at each depth, the same table the Pyrodisc Trove site shows. It needs your key in the `Authorization` header, as described in [Authentication](authentication.md), and it uses your [limits](limits-and-errors.md).

**The data is sample data for now.** The week, its depths, bosses and objectives are invented. Do not build anything on them yet.

## Read the delve of the week

The answer holds the whole week in one go: all of its depths, not a page of them. This is the one endpoint with more than 50 items in an answer, and it takes no `page` or `limit`.

```http
GET /v1/trove/delves
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

The answer is shortened here to the first three depths. The real one lists 60 depths, from 101 to 160.

```json
{
  "week": {
    "bonus": "Double Star Bar",
    "deepest": 160,
    "depths": [
      {
        "depth": 101,
        "biome": "Primordial Pit",
        "boss": {
          "name": "Shadow Hydrakken",
          "buffs": []
        },
        "objective": "Destroy 4 shadow pinatas",
        "vault": false
      },
      {
        "depth": 102,
        "biome": "The Understacks",
        "boss": {
          "name": "Flakbeard",
          "buffs": ["Enraged"]
        },
        "objective": "Survive for 60 seconds",
        "vault": false
      },
      {
        "depth": 103,
        "biome": "Forbidden Depths",
        "boss": {
          "name": "Malformed Cube",
          "buffs": []
        },
        "objective": "Collect 13 crystals",
        "vault": true
      }
    ]
  }
}
```

### Parameters

This endpoint takes no parameters. Any you add are ignored.

### What the answer holds

| Field | Meaning |
| --- | --- |
| `bonus` | The weekly bonus. |
| `deepest` | The deepest depth recorded this week. |
| `depths` | Every recorded depth, from the shallowest to the deepest. |
| `depth` | The depth's number. |
| `biome` | The biome of the depth. |
| `boss` | The boss of the depth: its `name` and its `buffs`, a list of the buffs it has. The list is empty when the boss has none. |
| `objective` | What the player has to do to clear the depth. |
| `vault` | `true` when the depth has a vault. |

### Errors

Every answer below counts against your limits except 401 and 429.

| Status | Code | When it happens |
| --- | --- | --- |
| 401 | `unauthorized` | No key or a key that is not accepted. |
| 429 | `rate_limited` | You are over a limit. |
