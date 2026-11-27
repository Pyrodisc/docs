# Authentication

Every request to the API must carry your key. The API uses the key to find your account and to count your requests against your [limits](limits-and-errors.md).

## Send the key in a header

Put the key in the `Authorization` header, after the word `Bearer` and a space:

```text
Authorization: Bearer pd_live_YOUR_KEY
```

The API only reads this one header. The key does not work in any other place, so these all fail with a 401, exactly as if you had sent no key at all: in the address (`?key=...`, `?api_key=...` or anywhere else in the URL), in a cookie, in another header such as `X-Api-Key`, or in the body of the request.

## Never put the key in a URL

Addresses are saved in many places that headers are not: browser history, the logs of proxies and of your own server, error reports and screenshots. That is why the API ignores a key in an address, and why you should never build one.

Only use `https://`. The API refuses plain `http://` requests with a 403 and never answers them with data. A key that has been sent over plain HTTP was visible on the way, so revoke it and make a new one.

The API does not accept requests from web pages: browsers are not allowed to read its answers from JavaScript on another site. Use it from a program that runs on your computer or your server. This also keeps your key out of a web page, where everyone could read it.

## What a request without a valid key gets

A request without a key, or with a key the API does not accept, gets the same answer every time, so the answer never tells you which of the reasons below applied:

```http
GET /v1/trove/leaderboards
Host: api.pyrodisc.one
```

```json 401
{
  "error": {
    "code": "unauthorized",
    "message": "A valid token is required."
  }
}
```

The API answers 401 when:

- there is no `Authorization` header, or it does not have the form `Bearer <key>`;
- the key is mistyped, cut short or was never made;
- the key was revoked;
- the owner of the key is banned;
- the owner of the key has no confirmed email address.

A 401 answer does not count against your limits.

## A key is not a sign-in

A key can only read the Trove data in these guides, and nothing else. It cannot sign in to the site, change an account or read anything private. The tokens that the Nexus desktop app uses are a different thing: they do not work with these endpoints, and an API key does not work anywhere else.

Every key made today has one permission, `trove:read`, which allows the endpoints in these guides. A key without that permission would get a 403 answer, but you cannot make one today.

## If a key leaks

If you pasted a key somewhere public, committed it to a repository or sent it to someone, open **Settings**, go to **API keys** and press **Revoke** next to it. The key stops working on its next request. Then make a new one. Nobody at Pyrodisc can show you a key again, so there is nothing to ask for: revoking and making a new key is the whole fix.

## Your account and your keys

- If your account is banned, your keys stop working at once and answer 401. If the ban is lifted, the same keys work again.
- If you delete your account, its keys are deleted with it.
- Changing your password or signing out everywhere does not affect your keys, because a key is not a sign-in. Revoke a key by hand if you want it gone.
- Two-factor authentication on your account does not change how a key works: a key is not a sign-in, so it never asks for a code. Making or revoking a key in the settings does need you to be signed in, and that sign-in uses your code.
