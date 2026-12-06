# 🫙 SusuCircle

**Save together, collect in turn.** SusuCircle puts the West African rotating savings circle (the *susu*, *esusu*, *ajo* or *tontine*) on a gno.land realm. The realm takes the place of the cash-holding collector: it holds each round's contributions and pays the whole pot to the right member as soon as the last person pays.

- **Live realm (onyx-1 testnet):** https://latest.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle
- **Demo circle:** https://latest.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle:c/1
- **Demo video:** _coming soon (2½ minutes, link added here before submission)_

> SusuCircle is an independent community project built for the Gnome Tavern hackathon. It is not affiliated with or endorsed by gno.land or any of its teams. It runs on a testnet with testnet coins only.

## Why a susu?

Hundreds of millions of people across Africa, the Caribbean and Asia save this way. Five market traders agree to pay 100 cedis every week. Each week one of them takes home 500 cedis, enough for stock, school fees or rent, and after five weeks everyone has put in and taken out the same amount. There's no bank, no interest and no paperwork.

The weak point has always been the person who holds the money. Collectors disappear, people argue about who has paid, and records live in an exercise book. SusuCircle keeps the social contract and replaces the collector with code anyone can read.

## Why Gno?

- **The contract is readable.** Gno code is published as source, so every member can read [the payout rules](p/susucircle/schedule.gno) and [the money paths](r/susucircle/actions.gno) on chain before joining. For a trust-based savings group, that matters more than anything else.
- **The UI is the contract.** `Render()` turns realm state into a markdown page that gnoweb serves directly, with no frontend, server or indexer. The members table, the live pot and the round history all come straight from state.
- **Native coins and a banker.** Members pay with `-send`, and the realm pays out with a `RealmSend` banker in the same transaction that completes the round.
- **Pure packages.** The money rules live in an importable `/p/` package with no state, so other realms can reuse them and test them on their own.
- **Usernames.** Members show up by their `r/sys/users` name when they have one.

## Features

| | |
|---|---|
| **Create** | `CreateCircle(name, size, contribution)`: 3 to 12 members, from 0.001 GNOT per round. The organiser takes seat 1. |
| **Join / Leave** | Seats are taken in order, and your seat number is the round you collect in. Members can leave before the start. Taking the last seat starts round 1. |
| **Deposit** | Pay exactly the contribution, once per round. Wrong amounts, other denominations, double payments, outsiders, and payments to circles that haven't started or are finished are all rejected. |
| **Automatic payout** | The deposit that completes a round pays the full pot to that round's member and opens the next round. A pot is never paid out early or in part. |
| **Cancel** | The organiser can cancel any time before the first payout, and every coin held is refunded to whoever paid it. |
| **Pages** | `/` lists open and running circles, `:c/{id}` shows members, the live pot and round history, and `:u/{address}` shows your seats, what you owe and what you've collected. Every action is a one-click GnoConnect tx link. |

### Architecture

```
p/susucircle/          gno.land/p/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v0   (pure, no state)
  params.gno           terms validation, pot size, overflow-safe limits
  payment.gno          exact-payment checks on chain.Coins
  schedule.gno         payout order: round <-> seat
  status.gno           the whole state machine as one transition table
  text.gno             name cleaning, markdown escaping, GNOT formatting

r/susucircle/          gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle      (state, coins, UI)
  store.gno            private circle records and avl indexes
  actions.gno          crossing functions: CreateCircle, Join, Leave, Deposit, Cancel
  views.gno            read-only getters that return copies
  render.gno, names.gno  Render() pages, usernames, tx links
```

```
Open ──(last seat taken)──▶ Active ──(final payout)──▶ Completed
  │                           │
  └──(organiser cancels before any payout)──▶ Cancelled (held coins refunded)
```

## Using it

### From gnoweb (and Adena)

1. Open the [live realm](https://latest.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle).
2. Click an action: **Start a circle**, **Take a seat**, or **Pay 1 GNOT for round 2**. Each one is a GnoConnect transaction link, so it opens the realm's Actions page with the function, the arguments and, for deposits, the exact `.send` amount already filled in.
3. Sign it:
   - **Adena:** Adena understands GnoConnect links. With the wallet set to the onyx-1 network, review the call it prepares and approve it.
   - **gnokey:** copy the command the Actions page generates, add your key name and run it.
4. Find your circles at `:u/<your address>`.

### From the command line

```bash
REALM=gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle
RPC=https://rpc.latest.testnets.gno.land:443
FLAGS="-gas-fee 30000ugnot -gas-wanted 30000000 -broadcast -chainid onyx-1 -remote $RPC"

# open a 5-person circle at 1 GNOT per round
gnokey maketx call -pkgpath $REALM -func CreateCircle -args "Office susu" -args 5 -args 1000000 $FLAGS mykey
# take a seat in circle 1
gnokey maketx call -pkgpath $REALM -func Join -args 1 $FLAGS mykey
# pay this round (exact contribution)
gnokey maketx call -pkgpath $REALM -func Deposit -args 1 -send 1000000ugnot $FLAGS mykey
# read a page
gnokey query vm/qrender -data "$REALM:c/1" -remote $RPC
```

## Develop and test

Requires the gno toolchain at the version the testnet runs (v1.8.1):

```bash
git clone --branch v1.8.1 https://github.com/gnolang/gno && cd gno
go install ./gnovm/cmd/gno ./gno.land/cmd/gnokey ./contribs/gnodev
```

Then, from this repo (the `gnowork.toml` links the two packages):

```bash
gno test -v ./...          # 30 tests, 96 cases including subtests
gno lint ./...
gnodev local               # serves the realm at http://127.0.0.1:8888
```

The tests cover every money path: exact, short, over, double, wrong-denomination and outsider deposits, payments to open, finished and cancelled circles, a full rotation with balances checked after every deposit (no early payout), two circles sharing the realm's balance, every cancel and refund case, non-wallet callers, the per-user circle cap, copy-only views, and markdown injection in circle names.

## Deploy

See [DEPLOY.md](DEPLOY.md). In short: fund a key from the faucet, run `scripts/deploy.sh` (package first, then realm), then `scripts/seed-demo.sh` for the demo circles. The scripts were rehearsed end to end on a local gnodev chain.

## Security notes

Written against the [Gno security guide](https://docs.gno.land/resources/gno-security-guide):

- **Payments are only trusted from direct wallet calls.** Every action, including `Deposit`, which reads `unsafe.OriginSend()`, first requires `cur.Previous().IsUserCall()` behind a `cur.IsCurrent()` guard. This blocks the intermediate-realm and `maketx run` tricks where the attached coins are spent before the realm sees them (guide §5.5).
- **Exact amounts only.** Under- and overpayments are rejected, so no coin is ever held without an owner. Actions that don't take coins refuse any that are sent.
- **Checks, then effects, then transfers.** A payout records history, reduces `held` and advances the round before `SendCoins` runs, and coins only go to member wallets.
- **Solvency check.** After every money movement the realm asserts that its ugnot balance still covers `held`, the sum of all unpaid pots.
- **No leaked state.** Circle records are unexported types declared in the realm, getters return values or fresh copies, and nothing hands out an `*avl.Tree` or a pointer into state (§5.1). The `/p/` package exports no pointers or mutators, so importing it gives no write path into a caller's state.
- **Bounded work.** Circles have at most 12 members, each address can be in at most 10 open or active circles, and the home page lists capped windows from dedicated open and active indexes.
- **Sanitised UI.** Circle names are trimmed, length-limited and stripped of control characters, and every piece of user text is markdown-escaped at render time. There's a test for link, HTML and emphasis injection.

**Known limitation:** if a member stops paying after round 1, the circle waits for them. The organiser can only cancel before the first payout, so nobody who has collected can walk away with everyone else's money. A missed-round timeout using block time, invite-only circles and a reliability score are next on the roadmap.

## License

[MIT](LICENSE)
