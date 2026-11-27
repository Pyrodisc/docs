# Get a key

An API key is a long secret text that tells the API which account a request comes from. You make it yourself on the Pyrodisc site and it takes about a minute.

**The data behind the API is sample data for now.** The players, boards, delves and market items and prices are invented, and their numbers are not real. Use the API to build and test your program, but do not rely on any value yet.

## Make a key

You need a Pyrodisc account with a confirmed email address. If your address is not confirmed yet, the API keys section of your settings shows a link to confirm it, and the form to make a key appears afterwards.

1. Sign in at pyrodisc.one.
2. Open the account menu at the top right and choose **Settings**.
3. Scroll down to the section **API keys**.
4. Type a name for the key, for example `my-leaderboard-bot`, and press **Create key**. The name is only for you, so you can tell your keys apart. It can be 1 to 40 characters.
5. The page reloads and shows a green box with your new key. Press **Copy** and save the key somewhere safe, such as a password manager or the configuration of your program.

**The key is shown only once.** Pyrodisc stores only a hash of it, not the key itself, so a lost key cannot be shown again. If you lose it, revoke it and make a new one.

A key looks like `pd_live_` followed by 43 letters, digits, dashes and underscores, 51 characters in all. You can have at most 5 active keys at a time. A revoked key does not count, so revoking one frees a place. You can try to make at most 10 keys an hour.

## Send your first request

Replace `pd_live_YOUR_KEY` with your key and run this in a terminal. On Windows PowerShell, type `curl.exe` instead of `curl`, because `curl` there is a different command.

```sh
curl -H "Authorization: Bearer pd_live_YOUR_KEY" https://api.pyrodisc.one/v1/trove/leaderboards
```

This is the request that command sends, and the answer you get back. The answer is shortened here to the first three leaderboards; the real one lists all of them.

```http
GET /v1/trove/leaderboards
Host: api.pyrodisc.one
Authorization: Bearer pd_live_YOUR_KEY
```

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
    },
    {
      "slug": "paragon-level",
      "name": "Paragon Level",
      "group": "Player",
      "category": "Paragon",
      "metric": "Level"
    }
  ]
}
```

The same request in Python:

```python
import requests

response = requests.get(
    "https://api.pyrodisc.one/v1/trove/leaderboards",
    headers={"Authorization": "Bearer pd_live_YOUR_KEY"},
    timeout=10,
)
print(response.status_code)
print(response.json())
```

## If it does not work

A 401 answer means the API did not accept your key. Check that you copied the whole key, that the header is spelled `Authorization: Bearer ` followed by the key, and that the key still appears in your settings. [Authentication](authentication.md) lists every reason for a 401. Every other answer is explained in [Limits and errors](limits-and-errors.md).

## See your keys and revoke one

The **API keys** section lists each active key with its name, the first characters of the key (enough to recognise it), when it was made and when it was last used. Press **Revoke** next to a key to stop it for good. Anything that still uses it gets a 401 on its next request. A revoked key cannot be turned on again; make a new one instead.

A Pyrodisc admin can also revoke a key, and the key then answers 401 like any revoked key.
