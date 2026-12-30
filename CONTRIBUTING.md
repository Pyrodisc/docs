# Contributing

Thanks for helping to make the docs better. Fixes to wording, corrections, clearer examples and new example scripts are all welcome.

## What to send

- **A mistake in a page** (a wrong parameter, a broken link, a typo): open a pull request with the fix, or an issue that names the page and the line.
- **Something unclear or missing**: open an issue and say what you tried to do and what the page did not tell you.
- **A new example script**: open a pull request that adds the `.lua` file to the game's `examples/` folder and a row to its `examples/README.md`.

This repository is for the docs only. For a problem with your account, the launcher, the market or the game client, open a ticket on [pyrodisc.one](https://www.pyrodisc.one), look through the [help center](https://help.pyrodisc.one) or ask in [Discord](https://discord.gg/MpgUcSdNH6).

## How the pages are written

- Plain, clear English in short sentences. No em dashes: use a colon, a comma, parentheses or a new sentence.
- Describe only what exists today. No plans and no features that are not released.
- One page per library or topic in the shared `engine/` folder or a game's folder, like `engine/ui.md` or `games/cs2/entity.md`. A page starts with `# name`, then one `## function` section per function with its signature in a `lua` code block, a parameter table when the parameters need explaining, and an `## Example` section at the end.
- Links between pages are relative (`[events](events.md)`), so they work on GitHub and on the site.
- Lua code is indented with tabs.

## Example scripts

- A script must load and run as it is, with nothing to fill in first.
- Keep it short and about one idea, and use only the documented API.
- Do not include names of real players, account details, API keys or anything else personal.

## Before you open a pull request

Run the check. It needs [Node.js](https://nodejs.org) 18 or newer and nothing else:

```sh
node tools/check.mjs
```

It reports broken links between pages, em dashes, and things that must never be in a public page, such as keys, email addresses and paths from your own computer. The same check runs on every pull request.

## Licence of your contribution

By contributing you agree that your text is licensed under [Creative Commons Attribution 4.0](LICENSE) and your code under the [MIT License](LICENSE-CODE), like the rest of this repository.
