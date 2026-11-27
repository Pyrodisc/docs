# Limits and errors

Every key has two limits. They protect the API for everyone, and they are the same for every key.

## Limits

- 60 requests per minute.
- 5000 requests per UTC day.

The minute is the minute on the clock in UTC: a new minute starts at second 0, and the count starts again then. Because the count restarts, up to 120 requests can get through in a short time if they straddle a minute change, but you should not plan for it. The day also follows UTC: it turns at 00:00 UTC, whatever time zone you live in.

Every request that carries a valid key and reaches an endpoint counts, whatever the answer is. A 404 for an id that does not exist and a 422 for a bad parameter use up your limit like a 200, so guessing ids or retrying a request with a wrong parameter is not free. These answers do not count: a 401 (the key was not accepted), a 403 and a 429 (a refused request is never counted).

Every answer that counts carries two headers that tell you what is left:

```text
X-RateLimit-Remaining: 59
X-Quota-Remaining: 4999
```

`X-RateLimit-Remaining` is how many requests you have left in the current minute. `X-Quota-Remaining` is how many you have left today.

## When you are over a limit

The API answers 429 and does not count the request. The answer has a `Retry-After` header with the number of whole seconds to wait, and the field `limit` inside `error` says which limit you hit, `minute` or `day`. For the minute limit the wait is at most 60 seconds. For the day limit it is the time until 00:00 UTC.

```json
{
  "error": {
    "code": "rate_limited",
    "message": "Too many requests. Try again later.",
    "limit": "minute"
  }
}
```

Wait for the number of seconds in `Retry-After` before you send the next request. Requests that are refused are not counted, so waiting is all it takes. Spread your requests over the minute instead of sending them in a burst.

If the API cannot count your request because a service it depends on is not reachable, it refuses the request with a 503 and `Retry-After: 30` instead of answering without counting. Try again after that many seconds.

```json
{
  "error": {
    "code": "unavailable",
    "message": "The API is unavailable right now. Try again later."
  }
}
```

During maintenance every request gets a 503 `maintenance` answer with `Retry-After: 300`, whoever sends it.

## Pages

Endpoints that return a long list take two parameters in the query string:

| Parameter | Allowed values | Default | Meaning |
| --- | --- | --- | --- |
| `limit` | 1 to 50 | 25 | How many entries one answer holds. |
| `page` | 1 to 20 | 1 | Which page of that size to read. |

With `limit=50` the 20 pages reach entry 1000, and no further. A page after the last entry is not an error: it answers 200 with an empty list and the real `total`.

A value must be plain digits without a sign, spaces or a leading zero. These are refused with a 422, and nothing is cut down to fit: `0`, `01`, `+1`, `-1`, `1.5`, `1e3`, `abc`, an empty value, `page=21` and `limit=51`. A parameter given twice, such as `page=1&page=2`, is refused too, and so is a request with more than 101 query parameters (101 are read, 102 are refused) on an endpoint that takes parameters. Other parameters that an endpoint does not know are ignored.

```http
GET /v1/trove/leaderboards/power-rank?page=0
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

```json 422
{
  "error": {
    "code": "invalid",
    "message": "Some fields are not valid.",
    "fields": {
      "page": "invalid"
    }
  }
}
```

The object `fields` lists every parameter that was refused, each with the value `invalid`.

## The shape of an error

Every error has the same shape: an object `error` with a `code` and a `message`. Your program should look at the HTTP status and the `code`; the `message` is written for people and its wording can change. `fields` appears only on a 422 and `limit` only on a 429.

| Status | Code | Message | When it happens |
| --- | --- | --- | --- |
| 400 | `bad_request` | The request is malformed. | The request could not be read, for example a broken request line or header. |
| 401 | `unauthorized` | A valid token is required. | No key, or a key the API does not accept. The word token here means your key. |
| 403 | `forbidden` | You are not allowed to do this. | The key is valid but may not read Trove data. Every key made today may, so you should not see this. Plain `http://` requests get it too. |
| 404 | `not_found` | Not found. | The path, the leaderboard, the player or the market item does not exist. |
| 405 | `method_not_allowed` | This method is not allowed here. | The path exists but only answers GET. The answer has an `Allow` header. |
| 422 | `invalid` | Some fields are not valid. | A parameter has a value that is not allowed. `fields` names it. |
| 429 | `rate_limited` | Too many requests. Try again later. | You are over a limit. See `Retry-After` and `limit`. |
| 500 | `server_error` | Something went wrong. | A fault on our side. Try again later. |
| 503 | `unavailable` | The API is unavailable right now. Try again later. | The request could not be counted. Try again after `Retry-After` seconds. |
| 503 | `maintenance` | Pyrodisc is down for maintenance. Try again later. | Pyrodisc is in maintenance. The message can carry a note from the team instead. |

## Plan for change

The API can grow. New fields can appear in answers and new endpoints can be added. Ignore any field you do not know instead of failing on it, and do not rely on the order of fields. Optional values are always present and are `null` when there is no value. Lists are always JSON arrays, empty when there is nothing in them.

All answers are JSON with `Content-Type: application/json`, are never cached and carry times, where there are any, as UTC text such as `2026-11-20T12:00:00Z`.
