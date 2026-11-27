# Market

These four endpoints read the same Trove market data as the market pages of the Pyrodisc Trove site. Together they let you list the item categories, search the items, read one item with its price history and read the listings that are for sale right now. All of them need your key in the `Authorization` header, as described in [Authentication](authentication.md), and all of them use your [limits](limits-and-errors.md). Pages and errors work as explained in [Limits and errors](limits-and-errors.md), so this page does not repeat them.

**The data is sample data for now.** The items, prices, listings, sellers and price history are invented, and the real Trove market is not connected yet. The numbers are not real Trove numbers, and the items and prices will change when the real source arrives. Do not build anything on them yet.

## How the market data is shaped

- An **item** is something that can be bought on the market, such as a mount or a material. Every item has a `slug`, its short name for use in addresses (`ember-drake`), and belongs to one **category**.
- A **listing** is one offer to sell an item: a `quantity` of units, each for the same `price`. A listing is not an item. One item can have many listings, or none.
- All prices are in one placeholder currency. Every answer names it in the field `currency`, which is always `credits` for now.
- Every price is **per unit**, not for the whole listing. A listing of 4 units at a price of 55224 costs 4 times 55224 in total.
- Every answer has the field `as_of`, the time that the prices belong to. All the prices, listings and history in the answer are as they were at that time. In the sample data it is always `2026-11-20T12:00:00Z`.
- All times, `as_of` and `listed_at` included, are UTC text in the form `2026-11-20T12:00:00Z`.
- An item without any listings has the value `null` for `lowest_price` and `average_price`, because there is no price to report.

A bad `sort`, `category`, `page`, `limit` or `q` is refused with a 422 and is never cut down to fit. An empty value counts as a bad value, except for `q`, where an empty value means no search.

## List the categories

This is the list of the six categories. It takes no parameters. Use the `slug` of a category as the `category` of the items endpoint.

```http
GET /v1/trove/market/categories
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

```json
{
  "categories": [
    {
      "slug": "mounts",
      "name": "Mounts"
    },
    {
      "slug": "costumes",
      "name": "Costumes"
    },
    {
      "slug": "weapons",
      "name": "Weapons"
    },
    {
      "slug": "allies",
      "name": "Allies"
    },
    {
      "slug": "materials",
      "name": "Materials"
    },
    {
      "slug": "collectibles",
      "name": "Collectibles"
    }
  ]
}
```

| Field | Meaning |
| --- | --- |
| `slug` | The category's short name. Use it as the `category` parameter. |
| `name` | The category's name as the Trove site shows it. |

## Search the items

This lists the items of the market, one page at a time. You can narrow the list to one category or to names that contain some text, and you can choose the order.

```http
GET /v1/trove/market/items?category=mounts&sort=price-low&limit=2
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

The answer holds the two mounts with the lowest prices. The category has 8 items in all, which is the `total`.

```json
{
  "currency": "credits",
  "as_of": "2026-11-20T12:00:00Z",
  "total": 8,
  "page": 1,
  "limit": 2,
  "items": [
    {
      "slug": "lantern-moth",
      "name": "Lantern Moth",
      "category": "mounts",
      "lowest_price": 34112,
      "listing_count": 12
    },
    {
      "slug": "frost-stag",
      "name": "Frost Stag",
      "category": "mounts",
      "lowest_price": 40176,
      "listing_count": 3
    }
  ]
}
```

### Parameters

| Parameter | Where | Required | Allowed values | Meaning |
| --- | --- | --- | --- | --- |
| `q` | Query string | No | Up to 100 characters | Only items whose name contains this text, in any letter case. Spaces at the start and the end are ignored. A `q` that is empty or only spaces is the same as no `q`. A `q` is refused with a 422 if it is longer than 100 characters, has a control character or an invisible character inside the text (a zero-width space, for example), or is not valid UTF-8. |
| `category` | Query string | No | A `slug` from the category list above | Only the items of this category. Without it, all categories are listed. |
| `sort` | Query string | No | `name`, `price-low`, `price-high` or `listings`, default `name` | The order of the items. See below. |
| `page` | Query string | No | 1 to 20, default 1 | Which page to read. |
| `limit` | Query string | No | 1 to 50, default 25 | How many items a page holds. |

The values of `sort`:

| Value | Order |
| --- | --- |
| `name` | By name, A to Z, in any letter case. |
| `price-low` | By `lowest_price`, the cheapest first. Items without listings come last. |
| `price-high` | By `lowest_price`, the most expensive first. Items without listings come last. |
| `listings` | By `listing_count`, the item with the most listings first. |

Items that are equal in the chosen order are listed by name, so the order of a request never changes between two calls. A page after the last item answers 200 with an empty `items` list and the real `total`.

### What the answer holds

| Field | Meaning |
| --- | --- |
| `currency` | The currency of every price, always `credits` for now. |
| `as_of` | The time the prices belong to. |
| `total` | How many items match. With `q` or `category`, this counts only the matching items. |
| `page`, `limit` | The page and page size that were used. |
| `items` | The items of this page, in the order of `sort`. |
| `slug` | The item's short name. Use it in the address of the next two endpoints. |
| `name` | The item's name. |
| `category` | The `slug` of the item's category. |
| `lowest_price` | The lowest price per unit among the item's listings right now, or `null` when the item has no listings. |
| `listing_count` | How many listings the item has right now. It can be 0. |

An item that nobody sells has no price. This search finds two such items:

```http
GET /v1/trove/market/items?q=shadow&limit=2
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

```json
{
  "currency": "credits",
  "as_of": "2026-11-20T12:00:00Z",
  "total": 2,
  "page": 1,
  "limit": 2,
  "items": [
    {
      "slug": "shadow-hood",
      "name": "Shadow Hood",
      "category": "costumes",
      "lowest_price": null,
      "listing_count": 0
    },
    {
      "slug": "shadow-pinata",
      "name": "Shadow Pinata",
      "category": "allies",
      "lowest_price": null,
      "listing_count": 0
    }
  ]
}
```

### Errors

| Status | Code | When it happens |
| --- | --- | --- |
| 401 | `unauthorized` | No key or a key that is not accepted. |
| 422 | `invalid` | `q`, `category`, `sort`, `page` or `limit` has a value that is not allowed, for example `sort=cheapest`, an empty `category=`, a `q` that is longer than 100 characters, has a control character or an invisible character inside it, or is not valid UTF-8, or a parameter given twice. `fields` names each one. |
| 429 | `rate_limited` | You are over a limit. |

An unknown `sort` is refused. The answer is a 422 that names the parameter in `fields`:

```http
GET /v1/trove/market/items?sort=cheapest
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

```json 422
{
  "error": {
    "code": "invalid",
    "message": "Some fields are not valid.",
    "fields": {
      "sort": "invalid"
    }
  }
}
```

## Read one item

This reads one item with its summary and its price history. It does not hold the listings, which are read with the next endpoint. It takes no parameters.

```http
GET /v1/trove/market/items/ember-drake
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

The answer is shortened here: `history` has 30 points and shows its first two.

```json
{
  "currency": "credits",
  "as_of": "2026-11-20T12:00:00Z",
  "item": {
    "slug": "ember-drake",
    "name": "Ember Drake",
    "category": "mounts",
    "lowest_price": 46800,
    "average_price": 56336,
    "listing_count": 40,
    "units": 120,
    "history": [
      {
        "day": "2026-10-22T00:00:00Z",
        "low": 48204,
        "average": 53024,
        "high": 59772,
        "sold": 8
      },
      {
        "day": "2026-10-23T00:00:00Z",
        "low": 46332,
        "average": 51428,
        "high": 59304,
        "sold": 13
      }
    ]
  }
}
```

### Parameters

| Parameter | Where | Required | Allowed values | Meaning |
| --- | --- | --- | --- | --- |
| `slug` | In the path | Yes | A `slug` from the items endpoint | Which item to read. |

### What the answer holds

| Field | Meaning |
| --- | --- |
| `slug`, `name` | The item's short name and its name. |
| `category` | The `slug` of the item's category. |
| `lowest_price` | The lowest price per unit among the item's listings right now, or `null` when it has no listings. |
| `average_price` | The average price per unit over all the units for sale, so a listing of many units counts more than a listing of one. It is rounded to a whole number. It is `null` when the item has no listings. |
| `listing_count` | How many listings the item has right now. |
| `units` | How many units are for sale in all the listings together. It is 0 when there are no listings. |
| `history` | The price history, always 30 points, the oldest first. There is one point for each UTC day, and the last point is the day of `as_of`. |
| `day` | The start of the UTC day the point belongs to, such as `2026-10-22T00:00:00Z`. |
| `low`, `average`, `high` | The lowest, the average and the highest price per unit on that day. `low` is never above `average`, and `average` is never above `high`. |
| `sold` | How many units were sold on that day. |

An item without listings still has its 30 points of history. Only the fields that describe the current listings are empty: `lowest_price` and `average_price` are `null`, and `listing_count` and `units` are 0.

### Errors

| Status | Code | When it happens |
| --- | --- | --- |
| 401 | `unauthorized` | No key or a key that is not accepted. |
| 404 | `not_found` | The `slug` does not belong to an item. A slug must be written exactly as the items endpoint gives it, in lower case. |
| 429 | `rate_limited` | You are over a limit. |

An unknown item:

```http
GET /v1/trove/market/items/no-such-item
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

## Read the listings of an item

This reads the listings of one item, one page at a time. A listing is one offer: a number of units, each for the same price, from one seller.

```http
GET /v1/trove/market/items/ember-drake/listings?sort=newest&limit=2
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

The answer holds the two newest listings of the item. The item has 40 listings in all, which is the `total`.

```json
{
  "currency": "credits",
  "as_of": "2026-11-20T12:00:00Z",
  "item": {
    "slug": "ember-drake",
    "name": "Ember Drake"
  },
  "total": 40,
  "page": 1,
  "limit": 2,
  "listings": [
    {
      "price": 55224,
      "quantity": 4,
      "seller": {
        "id": 1088168,
        "name": "Brannoc"
      },
      "listed_at": "2026-11-20T10:12:32Z"
    },
    {
      "price": 61308,
      "quantity": 1,
      "seller": {
        "id": 1111925,
        "name": "Rookwyn"
      },
      "listed_at": "2026-11-20T08:41:21Z"
    }
  ]
}
```

### Parameters

| Parameter | Where | Required | Allowed values | Meaning |
| --- | --- | --- | --- | --- |
| `slug` | In the path | Yes | A `slug` from the items endpoint | Which item's listings to read. |
| `sort` | Query string | No | `price-low`, `price-high` or `newest`, default `price-low` | The order of the listings. See below. |
| `page` | Query string | No | 1 to 20, default 1 | Which page to read. |
| `limit` | Query string | No | 1 to 50, default 25 | How many listings a page holds. |

The values of `sort`:

| Value | Order |
| --- | --- |
| `price-low` | By `price`, the cheapest first. Listings with the same price are listed oldest first. |
| `price-high` | By `price`, the most expensive first. Listings with the same price are listed oldest first. |
| `newest` | By `listed_at`, the most recently listed first. |

A page after the last listing answers 200 with an empty `listings` list and the real `total`. An item without listings answers 200 with an empty `listings` list and a `total` of 0. The parameters are checked before the `slug`, so a wrong `slug` together with a bad `page` answers 422.

### What the answer holds

| Field | Meaning |
| --- | --- |
| `currency`, `as_of` | The currency of every price and the time the listings belong to. |
| `item` | The item the listings belong to, with its `slug` and `name`. |
| `total` | How many listings the item has. |
| `page`, `limit` | The page and page size that were used. |
| `listings` | The listings of this page, in the order of `sort`. |
| `price` | The price of one unit in this listing. The listing costs `price` times `quantity` in all. |
| `quantity` | How many units this listing sells. |
| `seller` | The seller: `id` and `name`. |
| `listed_at` | The time the listing was put on the market. |

The seller's `id` is a player id that you can use in the [players](players.md) endpoint. It is `null` when the seller is not a player that the leaderboards track, and then only the `name` is known. This example reads three listings of the item, the last of them from such a seller:

```http
GET /v1/trove/market/items/ember-drake/listings?sort=price-high&page=3&limit=3
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

```json
{
  "currency": "credits",
  "as_of": "2026-11-20T12:00:00Z",
  "item": {
    "slug": "ember-drake",
    "name": "Ember Drake"
  },
  "total": 40,
  "page": 3,
  "limit": 3,
  "listings": [
    {
      "price": 62712,
      "quantity": 3,
      "seller": {
        "id": 1230710,
        "name": "Kelwick"
      },
      "listed_at": "2026-11-19T08:22:25Z"
    },
    {
      "price": 62244,
      "quantity": 2,
      "seller": {
        "id": 1230710,
        "name": "Kelwick"
      },
      "listed_at": "2026-11-17T22:56:23Z"
    },
    {
      "price": 61776,
      "quantity": 4,
      "seller": {
        "id": null,
        "name": "Zorik"
      },
      "listed_at": "2026-11-19T03:48:52Z"
    }
  ]
}
```

### Errors

| Status | Code | When it happens |
| --- | --- | --- |
| 401 | `unauthorized` | No key or a key that is not accepted. |
| 404 | `not_found` | The `slug` does not belong to an item. |
| 422 | `invalid` | `sort`, `page` or `limit` has a value that is not allowed, for example `sort=name` (that is a sort of the items endpoint, not of this one). `fields` names each one. A 422 is decided before a 404. |
| 429 | `rate_limited` | You are over a limit. |
