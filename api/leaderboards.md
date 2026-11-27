# Leaderboards

These two endpoints read the same leaderboards as the Pyrodisc Trove site. Both need your key in the `Authorization` header, as described in [Authentication](authentication.md), and both use your [limits](limits-and-errors.md).

**The data is sample data for now.** The boards, players and scores are invented and are not real Trove numbers. Do not build anything on them yet.

## List the leaderboards

This is the list of every leaderboard. It takes no parameters. Use the `slug` of a board to read it.

```http
GET /v1/trove/leaderboards
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

The answer is shortened here to the first two boards. The real one lists all eight, in the order the Trove site shows them.

```json
{
  "leaderboards": [
    {
      "slug": "power-rank",
      "name": "Power Rank",
      "group": "Player",
      "category": "Power Rank",
      "metric": "Power rank"
    },
    {
      "slug": "total-mastery",
      "name": "Total Mastery",
      "group": "Player",
      "category": "Stats",
      "metric": "Mastery"
    }
  ]
}
```

| Field | Meaning |
| --- | --- |
| `slug` | The board's short name. Use it in the address of the next endpoint. |
| `name` | The board's name as the Trove site shows it. |
| `group` | The kind of board, such as `Player`, `Delves` or `Clubs`. |
| `category` | The category the Trove site files the board under. |
| `metric` | What the score on this board measures. |

## Read one leaderboard

This reads the entries of one board, one page at a time.

```http
GET /v1/trove/leaderboards/power-rank?limit=3
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

The answer holds the first three entries of the board. The board has 60 entries in all, which is the `total`.

```json
{
  "leaderboard": {
    "slug": "power-rank",
    "name": "Power Rank",
    "group": "Player",
    "category": "Power Rank",
    "metric": "Power rank"
  },
  "total": 60,
  "page": 1,
  "limit": 3,
  "entries": [
    {
      "rank": 1,
      "player": {
        "id": 1056492,
        "name": "Krazzix",
        "club": "Emberwatch",
        "class": "Solarion"
      },
      "score": 48210,
      "change": 4
    },
    {
      "rank": 2,
      "player": {
        "id": 1064411,
        "name": "Mirelle",
        "club": null,
        "class": "Shadow Hunter"
      },
      "score": 48019,
      "change": 0
    },
    {
      "rank": 3,
      "player": {
        "id": 1072330,
        "name": "Oswin",
        "club": "Lanternfall",
        "class": "Ice Sage"
      },
      "score": 47828,
      "change": -4
    }
  ]
}
```

### Parameters

| Parameter | Where | Required | Allowed values | Meaning |
| --- | --- | --- | --- | --- |
| `slug` | In the path | Yes | A `slug` from the list above | Which board to read. |
| `page` | Query string | No | 1 to 20, default 1 | Which page to read. |
| `limit` | Query string | No | 1 to 50, default 25 | How many entries a page holds. |
| `q` | Query string | No | Up to 100 characters | Only entries whose player name contains this text, in any letter case. A `q` that is empty or only spaces is the same as no `q`. |

Pages are explained in [Limits and errors](limits-and-errors.md). With `limit=50` the pages stop at entry 1000. A page after the last entry answers 200 with an empty `entries` list and the real `total`.

### What the answer holds

| Field | Meaning |
| --- | --- |
| `leaderboard` | The board, with the same fields as in the list above. |
| `total` | How many entries match. With a `q`, this counts only the matching entries. |
| `page`, `limit` | The page and page size that were used. |
| `entries` | The entries of this page, best rank first. |
| `rank` | The player's place on the whole board, where 1 is the best. With a `q` the ranks of the entries skip, because every entry keeps its rank on the whole board. |
| `player` | The player: `id` (the number in the player's address on the Trove site, and what you use in the [players](players.md) endpoint), `name`, `club` (`null` when the player has no club) and `class`. |
| `score` | The player's value on this board. `metric` says what it measures. |
| `change` | The change in the player's rank, shown on the Trove site as an up or down arrow. A positive number is a climb, a negative number a fall and 0 no change. |

### Search by name

With `q`, only players whose name contains the text are listed. The `total` is the number of matches and `rank` stays the place on the whole board.

```http
GET /v1/trove/leaderboards/power-rank?page=2&limit=3&q=a
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

```json
{
  "leaderboard": {
    "slug": "power-rank",
    "name": "Power Rank",
    "group": "Player",
    "category": "Power Rank",
    "metric": "Power rank"
  },
  "total": 29,
  "page": 2,
  "limit": 3,
  "entries": [
    {
      "rank": 6,
      "player": {
        "id": 1096087,
        "name": "Tavira",
        "club": "Emberwatch",
        "class": "Dracolyte"
      },
      "score": 47256,
      "change": 2
    },
    {
      "rank": 9,
      "player": {
        "id": 1119844,
        "name": "Selvane",
        "club": null,
        "class": "Chloromancer"
      },
      "score": 46684,
      "change": -1
    },
    {
      "rank": 11,
      "player": {
        "id": 1135682,
        "name": "Vexa",
        "club": null,
        "class": "Gunslinger"
      },
      "score": 46303,
      "change": 0
    }
  ]
}
```

### Errors

Every answer below counts against your limits except 401 and 429.

| Status | Code | When it happens |
| --- | --- | --- |
| 401 | `unauthorized` | No key or a key that is not accepted. |
| 404 | `not_found` | The `slug` does not belong to a board. |
| 422 | `invalid` | `page`, `limit` or `q` has a value that is not allowed. `fields` names each one. A 422 is decided before a 404, so a wrong `slug` with a bad `page` answers 422. |
| 429 | `rate_limited` | You are over a limit. |

An unknown board:

```http
GET /v1/trove/leaderboards/nope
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
