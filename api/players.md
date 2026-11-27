# Players

This endpoint reads the record of one player, the same one the Pyrodisc Trove site shows on a player's page. It needs your key in the `Authorization` header, as described in [Authentication](authentication.md), and it uses your [limits](limits-and-errors.md).

**The data is sample data for now.** The players and all their numbers are invented. The player ids will change when the real data arrives. Do not build anything on them yet.

## Read one player

The `id` is the number in a player's address on the Trove site (`/players/1056492`) and the `id` in the entries of a [leaderboard](leaderboards.md). There is no endpoint that lists all players: a request for `/v1/trove/players` without an id answers 404. To find players, read the leaderboards.

```http
GET /v1/trove/players/1056492
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

The answer is shortened here: `history` has 30 numbers and shows its first five, and `entries` has one entry for each of the eight leaderboards and shows its first two.

```json
{
  "player": {
    "id": 1056492,
    "name": "Krazzix",
    "club": "Emberwatch",
    "class": "Solarion",
    "previous_names": ["Krazz", "xKrazzix"],
    "global_rank": 1,
    "total_points": 6731,
    "first_spots": 2,
    "appearances": 313,
    "history": [6235, 6219, 6291, 6275, 6259],
    "entries": [
      {
        "board": {
          "slug": "power-rank",
          "name": "Power Rank",
          "category": "Power Rank"
        },
        "rank": 1,
        "score": 48210,
        "points": 1000,
        "change": 4
      },
      {
        "board": {
          "slug": "total-mastery",
          "name": "Total Mastery",
          "category": "Stats"
        },
        "rank": 11,
        "score": 1181,
        "points": 833,
        "change": 3
      }
    ]
  }
}
```

### Parameters

| Parameter | Where | Required | Allowed values | Meaning |
| --- | --- | --- | --- | --- |
| `id` | In the path | Yes | Digits without a leading zero | The player's id. |

The endpoint takes no query parameters. Any you add are ignored.

### What the answer holds

| Field | Meaning |
| --- | --- |
| `id`, `name`, `class` | The player's id, name and class. |
| `club` | The player's club, or `null` when the player has none. |
| `previous_names` | The names the player used before, as a list. The list is empty when there are none. |
| `global_rank` | The player's place among all players by `total_points`, where 1 is the best. |
| `total_points` | The points the player has earned across all leaderboards. |
| `first_spots` | On how many leaderboards the player is in first place. |
| `appearances` | How many times the player has appeared on the leaderboards. |
| `history` | The player's `total_points` on each of the last 30 days, as a list of 30 numbers with the oldest day first and today last. |
| `entries` | One entry for each leaderboard the player is on. |
| `board` | The leaderboard of an entry: its `slug` (use it with the [leaderboards](leaderboards.md) endpoint), `name` and `category`. |
| `rank` | The player's place on that board. |
| `score` | The player's value on that board. |
| `points` | The points this place earns the player. |
| `change` | The change in the player's rank on that board. A positive number is a climb, a negative number a fall and 0 no change. |

### Errors

Every answer below counts against your limits except 401 and 429.

| Status | Code | When it happens |
| --- | --- | --- |
| 401 | `unauthorized` | No key or a key that is not accepted. |
| 404 | `not_found` | There is no player with this id. An id that is not plain digits, such as `0123`, `-5` or `12abc`, answers 404 too, and so does `/v1/trove/players` without an id. |
| 429 | `rate_limited` | You are over a limit. |

A player that does not exist:

```http
GET /v1/trove/players/1
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

```json 404
{
  "error": {
    "code": "not_found",
    "message": "Not found."
  }
}
```
