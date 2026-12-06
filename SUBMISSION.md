# DoraHacks submission: SusuCircle

## Title

SusuCircle: West African rotating savings circles on gno.land

## Short description (one line)

A susu/tontine savings circle where a gno.land realm, not a person, holds each round's contributions and pays the full pot to the next member the moment the last one pays.

## Long description

**The problem.** Across West Africa, and in diaspora communities worldwide, hundreds of millions of people save in rotating savings circles: the *susu* in Ghana, *esusu* or *ajo* in Nigeria, the *tontine* in francophone Africa. A group agrees on an amount, everyone pays it every round, and each round one member takes the whole pot. It works without banks or credit scores, but it relies on one collector holding everyone's cash and keeping records in a notebook. When that person disappears or makes a mistake, the circle falls apart.

**What SusuCircle does.** SusuCircle makes a gno.land realm the collector.

- `CreateCircle(name, size, contribution)` opens a circle of 3 to 12 seats, and the organiser takes seat 1.
- Members `Join` in order, and your seat number is the round you collect in. The last seat starts round 1.
- Each round, every member calls `Deposit` with exactly the contribution attached. The deposit that completes the round pays the whole pot to that round's member with a realm banker, in the same transaction, and opens the next round.
- Before anyone has collected, the organiser can `Cancel`, and every held coin goes back to whoever paid it.

**The UI is the contract.** Everything is rendered by the realm's `Render()` as gnoweb markdown, with no frontend or indexer. The home page lists open and running circles. Each circle page shows the members, who has paid this round, the live pot, who collects next and the full payout history with block heights. Each member page shows your seats, what you owe and what you've collected. Every action is a GnoConnect transaction link, pre-filled with arguments and the exact `-send` amount, that you can sign with Adena or gnokey. Registered `r/sys/users` names are shown instead of addresses.

**Technical design.**

- A **pure package** (`p/.../susucircle/v0`) holds the money rules with no state: terms validation with overflow-safe limits, exact-payment checks on `chain.Coins`, the payout schedule, and the whole lifecycle as a single transition table (`Next(status, event, paidOut)`). Other realms can import it.
- A **realm** (`r/.../susucircle`) owns state and coins: unexported circle records in avl trees, separate open and active indexes so pages never scan finished circles, crossing functions for every action, and copy-only getters.
- **Security**, following the Gno security guide: payments are trusted only from direct wallet calls (`IsUserCall` behind `IsCurrent`, which closes the `OriginSend` laundering hole from intermediate realms and `maketx run`), exact amounts only, checks then effects then transfers, a solvency assertion after every money movement, a per-address cap on live circles, and markdown escaping of all user text.
- **Tests:** 30 test functions with 96 cases, table-driven, covering every money path. That includes short, over, double, wrong-denomination and outsider deposits, payments to open, finished and cancelled circles, a full rotation with balances checked after every deposit to prove there's no early payout, two circles sharing the realm balance, every cancel and refund case, non-wallet callers, and injection in circle names. The deploy and seed scripts were rehearsed end to end on a local chain before going to onyx-1.

**Why it matters.** Informal savings groups are some of the most widely used financial tools in the world, and their biggest weakness is trust in a single person. On gno.land the rules are readable source code, the ledger is public, and the payout can't be delayed or redirected. It's a real use case for people who might never touch a DeFi protocol.

**What's next.** A missed-round timeout based on block time, invite-only circles for real friend groups, and a reliability score built from each member's on-time payments across circles, which could work as a first on-chain credit history.

**Links**

- Live realm: https://latest.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle
- Repository: https://github.com/kwesitetteh2003-jpg/susucircle
- Demo video: _add link_

_Independent project. Not affiliated with or endorsed by gno.land._
