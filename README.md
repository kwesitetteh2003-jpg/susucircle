# 🫙 SusuCircle

> ### ▶ [Watch the 2-minute demo](https://youtu.be/e0QXEcCeYtM)

<a href="https://youtu.be/e0QXEcCeYtM"><img src="https://img.youtube.com/vi/e0QXEcCeYtM/sddefault.jpg" alt="Watch the SusuCircle 2-minute demo on YouTube" width="480"></a>

**Save together, collect in turn.** SusuCircle puts the West African rotating savings circle (the *susu*, *esusu*, *ajo* or *tontine*) on a gno.land realm. The realm takes the place of the cash-holding collector: it holds each round's contributions and pays the whole pot to the right member as soon as the last person pays.

- **Live realm, v1 (onyx-1 testnet):** https://onyx.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1
- **Demo circles:** [a running round](https://onyx.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1:c/1) · [a round resolved after a missed deadline](https://onyx.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1:c/2) · [an invite-only circle](https://onyx.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1:c/3) · [an open circle anyone can join](https://onyx.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1:c/4)
- **A member's reliability page:** https://onyx.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1:u/g1jhngwuegp98gdhyrt5tpjhs7a3wee4g7puj9yh
- **First release, v0 (still live, unchanged):** https://onyx.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle
- **Demo video:** [Watch the 2-minute demo on YouTube](https://youtu.be/e0QXEcCeYtM)

> SusuCircle is an independent community project built for the Gnome Tavern hackathon. It is not affiliated with or endorsed by gno.land or any of its teams. It runs on a testnet with testnet coins only.

## Why a susu?

Hundreds of millions of people across Africa, the Caribbean and Asia save this way. Five market traders agree to pay 100 cedis every week. Each week one of them takes home 500 cedis, enough for stock, school fees or rent, and after five weeks everyone has put in and taken out the same amount. There's no bank, no interest and no paperwork.

The weak point has always been the person who holds the money. Collectors disappear, people argue about who has paid, and records live in an exercise book. SusuCircle keeps the social contract and replaces the collector with code anyone can read.

## Why Gno?

- **The contract is readable.** Gno code is published as source, so every member can read [the payout rules](p/susucircle/v1/schedule.gno) and [the money paths](r/susucircle/v1/actions.gno) on chain before joining. For a trust-based savings group, that matters more than anything else.
- **The UI is the contract.** `Render()` turns realm state into a markdown page that gnoweb serves directly, with no frontend, server or indexer. The members table, the live pot and the round history all come straight from state.
- **Native coins and a banker.** Members pay with `-send`, and the realm pays out with a `RealmSend` banker in the same transaction that completes the round.
- **Pure packages.** The money rules live in an importable `/p/` package with no state, so other realms can reuse them and test them on their own.
- **Block time as a shared clock.** Round deadlines are plain `time.Time` values compared with `time.Now()`, which in a realm is the block's time, so every node and every member agree on whether a payment was late.
- **Usernames.** Members show up by their `r/sys/users` name when they have one.

## Features

| | |
|---|---|
| **Create** | `CreateCircle(name, size, contribution, roundMinutes, inviteOnly)`: 3 to 12 members, from 0.001 GNOT per round, 1 minute to 92 days to fund each round. The organiser takes seat 1. |
| **Join / Leave** | Seats are taken in order, and your seat number is the round you collect in. Members can leave before the start. Taking the last seat starts round 1 and its clock. |
| **Invite-only** 🆕 | With `inviteOnly`, only addresses the organiser has added with `Invite(id, addr)` can join. `Uninvite` removes someone who hasn't taken a seat yet. The list is capped at 24 and frozen once the circle starts. |
| **Deposit** | Pay exactly the contribution, once per round. Wrong amounts, other denominations, double payments, outsiders, and payments to circles that haven't started or are finished are all rejected. |
| **Automatic payout** | The deposit that completes a round pays the full pot to that round's member and opens the next round, with a fresh deadline. A pot is never paid out early or in part. |
| **Deadlines** 🆕 | Every round is due `roundMinutes` after it opens. Paying late still counts and still completes the round, but it is recorded as late. |
| **ResolveRound** 🆕 | Once a round is past its deadline and still short, **anyone** can resolve it: everyone who paid that round is refunded, everyone who didn't is marked as defaulted, and the circle closes as `defaulted`. Pots already paid out stay paid. |
| **Reliability score** 🆕 | Every address carries a record across all circles: on-time, late and defaulted payments. The score counts on time as 1, late as ½ and a default as 0, shown as 🟢/🟡/🔴 on `:u/{address}`, in every members table and on invite lists. |
| **Cancel** | The organiser can cancel any time before the first payout, and every coin held is refunded to whoever paid it. |
| **Pages** | `/` lists open and running circles, `:c/{id}` shows members, the live pot and round history, and `:u/{address}` shows your reliability record, your seats, what you owe and what you've collected. Every action is a one-click GnoConnect tx link. |

### What happens when someone doesn't pay?

This is the question every real susu has to answer, so v1 answers it in code, in [`deadline.gno`](p/susucircle/v1/deadline.gno):

1. **Late is still better than never.** A payment after the deadline is accepted and recorded as late. If it is the last one, the pot pays out as normal and the circle carries on.
2. **After the deadline, anyone can close out a short round.** `ResolveRound` refunds every payment made into that round, marks every member who hadn't paid as defaulted, and closes the circle. Rounds already paid out are final.

Why not pay the recipient whatever was collected? A partial pot moves some members' money to another member on terms nobody agreed to, and leaves the recipient owed money the circle can never pay. Refunding the open round is the only outcome that moves no one's money without their consent. The cost of defaulting falls on the defaulter's public reliability score, which is how a real susu works too: people remember. Anyone can resolve, not just the organiser, because resolving gives nobody an advantage and a circle should never be stuck because its organiser went quiet. Collateral (a deposit that covers a member's remaining rounds) is the natural next step and is left for a later version.

**Why an allowlist and not an invite code?** Everything in realm state is public, including any "secret" code stored there. An address allowlist is the honest version of invite-only on a public chain.

### Architecture

Deployed code on gno.land is immutable, so each release lives at its own path. v1 is a new package and a new realm; v0 stays live as it was.

```
p/susucircle/v1/       gno.land/p/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1   (pure, no state)
  params.gno           terms validation, pot size, overflow-safe limits
  payment.gno          exact-payment checks on chain.Coins
  schedule.gno         payout order: round <-> seat
  status.gno           the whole state machine as one transition table
  deadline.gno         round deadlines, IsLate, CanResolve, and the timeout rationale
  invites.gno          allowlist limits and errors
  reliability.gno      ReliabilityScore and badges, pure functions
  text.gno             name cleaning, markdown escaping, GNOT and duration formatting

r/susucircle/v1/       gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1  (state, coins, UI)
  store.gno            private circle and reliability records, avl indexes
  actions.gno          CreateCircle, Join, Leave, Deposit, Cancel
  resolve.gno          ResolveRound
  invites.gno          Invite, Uninvite
  views.gno            read-only getters that return copies
  render.gno, names.gno  Render() pages, usernames, tx links

p/susucircle/, r/susucircle/   v0, the first release (still deployed)
```

```
Open ──(last seat taken)──▶ Active ──(final payout)──▶ Completed
  │                           │  │
  │                           │  └──(deadline passed, round short, anyone resolves)──▶ Defaulted
  │                           │                                  (open round refunded)
  └──(organiser cancels before any payout)──▶ Cancelled (held coins refunded)
```

## Using it

### From gnoweb (and Adena)

1. Open the [live realm](https://onyx.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1).
2. Click an action: **Start a circle**, **Take a seat**, or **Pay 1 GNOT for round 2**. Each one is a GnoConnect transaction link, so it opens the realm's Actions page with the function, the arguments and, for deposits, the exact `.send` amount already filled in.
3. Sign it:
   - **Adena:** Adena understands GnoConnect links. With the wallet set to the onyx-1 network, review the call it prepares and approve it.
   - **gnokey:** copy the command the Actions page generates, add your key name and run it.
4. Find your circles at `:u/<your address>`.

### From the command line

```bash
REALM=gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1
RPC=https://rpc.latest.testnets.gno.land:443
FLAGS="-gas-fee 30000ugnot -gas-wanted 30000000 -broadcast -chainid onyx-1 -remote $RPC"

# open a public 5-person circle at 1 GNOT per round, a week to pay each round
gnokey maketx call -pkgpath $REALM -func CreateCircle -args "Office susu" -args 5 -args 1000000 -args 10080 -args false $FLAGS mykey
# ...or an invite-only one, then invite a friend to it (say it became circle 7)
gnokey maketx call -pkgpath $REALM -func CreateCircle -args "Family" -args 4 -args 1000000 -args 10080 -args true $FLAGS mykey
gnokey maketx call -pkgpath $REALM -func Invite -args 7 -args g1friend... $FLAGS mykey
# take a seat in circle 1
gnokey maketx call -pkgpath $REALM -func Join -args 1 $FLAGS mykey
# pay this round (exact contribution)
gnokey maketx call -pkgpath $REALM -func Deposit -args 1 -send 1000000ugnot $FLAGS mykey
# close out a round that is past its deadline and still short
gnokey maketx call -pkgpath $REALM -func ResolveRound -args 2 $FLAGS mykey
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
gno test -v ./...          # v0 + v1: 83 test functions, 237 cases (v1 alone: 53 and 141)
gno lint ./...
gnodev local               # serves the realm at http://127.0.0.1:8888
```

The v1 tests add deadlines that follow each round, late payments that still complete a round, resolving with refunds checked to the coin, resolving when nobody paid, every reason a resolve is refused (too early, exactly at the deadline, open circle, coins attached), resolving one circle without touching another's coins, invite-only joins, uninvites, the invite cap, organiser-only list edits, reliability across completed, cancelled and defaulted circles, and every new page state. Mutation checks (removing the deadline check, the late flag or the invite check) make them fail. As in v0, the tests cover every money path: exact, short, over, double, wrong-denomination and outsider deposits, payments to open, finished and cancelled circles, a full rotation with balances checked after every deposit (no early payout), two circles sharing the realm's balance, every cancel and refund case, non-wallet callers, the per-user circle cap, copy-only views, and markdown injection in circle names.

## Deploy

See [DEPLOY.md](DEPLOY.md). In short: fund a key from the faucet, run `scripts/deploy.sh` (package first, then realm; `VERSION` picks the release, v1 by default), then `scripts/seed-demo-v1.sh` for the demo circles. The scripts were rehearsed end to end on a local gnodev chain before going to onyx-1.

## Security notes

Written against the [Gno security guide](https://docs.gno.land/resources/gno-security-guide):

- **Payments are only trusted from direct wallet calls.** Every action, including `Deposit`, which reads `unsafe.OriginSend()`, first requires `cur.Previous().IsUserCall()` behind a `cur.IsCurrent()` guard. This blocks the intermediate-realm and `maketx run` tricks where the attached coins are spent before the realm sees them (guide §5.5).
- **Exact amounts only.** Under- and overpayments are rejected, so no coin is ever held without an owner. Actions that don't take coins refuse any that are sent.
- **Checks, then effects, then transfers.** A payout records history, reduces `held` and advances the round before `SendCoins` runs, and coins only go to member wallets.
- **Solvency check.** After every money movement the realm asserts that its ugnot balance still covers `held`, the sum of all unpaid pots.
- **No leaked state.** Circle records are unexported types declared in the realm, getters return values or fresh copies, and nothing hands out an `*avl.Tree` or a pointer into state (§5.1). The `/p/` package exports no pointers or mutators, so importing it gives no write path into a caller's state.
- **Bounded work.** Circles have at most 12 members and 24 invites, each address can be in at most 10 open or active circles, and the home page lists capped windows from dedicated open and active indexes.
- **Resolving moves no one's money to anyone else.** `ResolveRound` only returns each payment to the member who made it, updates `held` before any coins move, and ends with the same solvency check.
- **Immutable-safe upgrades.** The `/p/` package exports only constants, errors and pure functions (the reliability score is a function, not a stored type), so nothing breaks if a later version changes the rules: a new release goes to a new path.
- **Sanitised UI.** Circle names are trimmed, length-limited and stripped of control characters, and every piece of user text is markdown-escaped at render time. There's a test for link, HTML and emphasis injection.

**Known limitations:** a member who has already collected their pot and then defaults has still been paid more than they put in; the circle stops the loss from growing, and their reliability score shows it, but only collateral could make the others whole. A reliability score can be padded by saving with your own second accounts, since every payment counts; each one costs real contributions and fees, and the "circles started" count shows how much history is behind a score.

## License

[MIT](LICENSE)
