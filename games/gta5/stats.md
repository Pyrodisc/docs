# Stats, tunables and transactions

## Stats

As Recovery uses it, a name starting with `MPX_` is rewritten to the active character (`MP0_` / `MP1_`),
other names are used as is.

- `gta.stats.get_int(name)`, `get_float`, `get_bool`, `get_string`: waiting calls.
- `gta.stats.set_int(name, v)`, `set_float`, `set_bool`, `set_string`: queued writes.
- `gta.stats.get_packed_int(index)`, `get_packed_bool(index)`, `set_packed_int(index, v)`,
  `set_packed_bool(index, v)`
- `gta.stats.get_masked_int(name, offset, bits)`, `set_masked_int(name, value, offset, bits)`,
  `get_masked_bool(name, offset)`, `set_masked_bool(name, offset, value)`

Stat writes reach the game's servers online; use them as carefully as Recovery.

## Tunables

The tunables table (built once per session from the game's tunables registration). The first argument
is the tunable's name (hashed with joaat) or its hash.

- `gta.tunables.get_int(name)`, `get_float`, `get_bool`: waiting calls; `nil` while the table is not
  built or for an unknown name.
- `gta.tunables.set_int(name, v)`, `set_float`, `set_bool`: queued writes, dropped when unknown.

## Transactions

> **Ban risk:** these are real GTA Online network-shop (money and item) transactions that reach
> Rockstar's servers. A wrong item, price or category can get the account flagged or banned; use a
> character you can afford to lose.

The `gta.transactions` functions follow the Recovery page's transactions. Transactions are always for
the local player. Category,
action and item arguments are names (hashed with joaat, e.g. `"CATEGORY_SERVICE"`,
`"NET_SHOP_ACTION_SPEND"`, `"SERVICE_EARN_..."`) or hashes.

- `gta.transactions.can_use_transactions(callback?) -> bool` (alias `can_use`): the shop catalog is
  loaded (`NET_GAMESERVER_CATALOG_IS_VALID`). Waiting call.
- `gta.transactions.create_basket(category, action) -> basket`: immediate, nothing is sent yet.
- `basket:add_item(primary, secondary, value, stat_value, quantity) -> basket`: immediate. `secondary`
  may be `nil` (0); `value` is the price; `quantity` at least 1; at most 16 items per basket.
- `basket:run(callback?) -> ok, reason, status`: waiting call. Starts the basket checkout as
  `shop_controller` and waits up to 30 s for the server's answer.
- `gta.transactions.run_service(category, action, item, value, callback?) -> ok, reason`: waiting call.
  Starts a service transaction; `category` must be `CATEGORY_SERVICE`, `CATEGORY_SERVICE_WITH_LIMIT`
  or `CATEGORY_SERVICE_WITH_THRESHOLD`, `action` `NET_SHOP_ACTION_EARN` or `NET_SHOP_ACTION_SPEND`.
  As in YimMenuV2 it is not followed: `ok` means the checkout started.

Checks, as on the Recovery page: the debug and bonus earn services (`SERVICE_EARN_DEBUG`,
`SERVICE_EARN_JBONUS*`, `SERVICE_EARN_EVOLVE`, `SERVICE_EARN_IMPULSE`) raise an error at the call,
in a basket too; before anything is sent every item must be in the catalog, and an earn service's
value may not exceed the item's catalog price.

The results: `ok` is `true` or `false` (`nil` if the batch never ran, see Threading), `reason` one of

| reason | meaning |
| --- | --- |
| `complete` | basket: the server accepted it (`ok` true) |
| `started` | service: the checkout started (`ok` true) |
| `catalog_not_valid` | the catalog is not loaded (not online yet) |
| `item_not_found` | an item is not in the catalog |
| `price_above_max` | an earn service's value is above its catalog price |
| `no_shop_controller` | the `shop_controller` script is not running |
| `basket_start_failed`, `add_item_failed`, `service_start_failed`, `checkout_failed` | the game refused that step |
| `not_running` | the basket did not start running after checkout |
| `failed` | the server refused the basket |
| `timeout` | still pending after 30 s |
| `out_of_memory` | |

and `status` the basket's status number when it was followed (3 done, 0/1 pending, others failed).
The wait does not hold up other calls: the checkout starts in the normal batch and a script-thread
loop follows it, so other `gta` calls keep answering while a basket is pending.

The names and prices below are placeholders: check a real item, its category and price on
Recovery > Transactions first (inventory categories take the inventory slot as the primary item).

```lua
local CATEGORY, ITEM, PRICE = "CATEGORY_WEAPON", "SOME_CATALOG_ITEM", 100
local SERVICE, COST = "SOME_SPEND_SERVICE", 500

gta.run(function()
	if not gta.transactions.can_use() then return gta.notify("Catalog not loaded", nil, "error") end
	local basket = gta.transactions.create_basket(CATEGORY, "NET_SHOP_ACTION_BUY_ITEM")
	basket:add_item(ITEM, nil, PRICE, 0, 1)
	local ok, reason, status = basket:run()
	print("basket", ok, reason, status)
end)

gta.transactions.run_service("CATEGORY_SERVICE", "NET_SHOP_ACTION_SPEND", SERVICE, COST,
	function(ok, reason) print("service", ok, reason) end)
```
