# DoraHacks submission: SusuCircle

## Title

SusuCircle: West African rotating savings circles on gno.land

## Short description (one line)

A susu/tontine savings circle where a gno.land realm, not a person, holds each round's contributions, pays the full pot to the next member the moment the last one pays, and settles missed deadlines fairly with refunds and an on-chain reliability score.

## Long description

**The problem.** Across West Africa, and in diaspora communities worldwide, hundreds of millions of people save in rotating savings circles: the *susu* in Ghana, *esusu* or *ajo* in Nigeria, the *tontine* in francophone Africa. A group agrees on an amount, everyone pays it every round, and each round one member takes the whole pot. It works without banks or credit scores, but it relies on one collector holding everyone's cash and keeping records in a notebook. When that person disappears or makes a mistake, the circle falls apart.

**What SusuCircle does.** SusuCircle makes a gno.land realm the collector.

- `CreateCircle(name, size, contribution, roundMinutes, inviteOnly)` opens a circle of 3 to 12 seats with a deadline for every round, and the organiser takes seat 1.
- Members `Join` in order, and your seat number is the round you collect in. The last seat starts round 1. In an **invite-only** circle, only addresses the organiser added with `Invite` can join.
- Each round, every member calls `Deposit` with exactly the contribution attached. The deposit that completes the round pays the whole pot to that round's member with a realm banker, in the same transaction, and opens the next round with a new deadline.
- **Missed deadlines are settled fairly.** Paying late still counts (and still completes the round) but is recorded as late. Once a round is overdue and short, anyone can call `ResolveRound`: every payment made into that round goes back to whoever made it, the members who didn't pay are marked as defaulted, and the circle closes. Pots already collected stay collected. We chose this over paying out a partial pot because it is the only outcome that moves nobody's money without their consent.
- Every address builds a **reliability score** across all circles (on time = 1, late = ½, default = 0), shown on its member page, in every members table and on invite lists, a first on-chain savings history.
- Before anyone has collected, the organiser can `Cancel`, and every held coin goes back to whoever paid it.

**The UI is the contract.** Everything is rendered by the realm's `Render()` as gnoweb markdown, with no frontend or indexer. The home page lists open and running circles. Each circle page shows the members, who has paid this round, the live pot, who collects next and the full payout history with block heights. Each member page shows your reliability record, your seats, what you owe and what you've collected. Overdue rounds show how late they are and a one-click "resolve" link; resolved circles show who was refunded and who defaulted. Every action is a GnoConnect transaction link, pre-filled with arguments and the exact `-send` amount, that you can sign with Adena or gnokey. Registered `r/sys/users` names are shown instead of addresses.

**Technical design.**

- A **pure package** (`p/.../susucircle/v1`) holds the money rules with no state: terms validation with overflow-safe limits, exact-payment checks on `chain.Coins`, the payout schedule, block-time deadlines (`RoundDeadline`, `IsLate`, `CanResolve`), the reliability score as a pure function, and the whole lifecycle, including the new `Defaulted` status, as a single transition table (`Next(status, event, paidOut)`). Other realms can import it, and it exports no stored types, so it stays safe to depend on as releases change.
- A **realm** (`r/.../susucircle/v1`) owns state and coins: unexported circle and reliability records in avl trees, separate open and active indexes so pages never scan finished circles, crossing functions for every action, and copy-only getters.
- **Immutable upgrades done right.** Deployed code is immutable, so v1 is a new package and realm at `.../susucircle/v1`; the first release stays live and untouched at `.../susucircle`.
- **Security**, following the Gno security guide: payments are trusted only from direct wallet calls (`IsUserCall` behind `IsCurrent`, which closes the `OriginSend` laundering hole from intermediate realms and `maketx run`), exact amounts only, checks then effects then transfers (including in `ResolveRound`), a solvency assertion after every money movement, caps on live circles per address and on invite lists, and markdown escaping of all user text.
- **Tests:** 83 test functions with 237 cases across both releases (v1 alone: 53 functions, 141 cases), table-driven, covering every money path: short, over, double, wrong-denomination and outsider deposits, a full rotation with balances checked after every deposit, every cancel and refund case, late payments that still complete a round, resolving with every refund checked to the coin, every reason a resolve is refused (including exactly at the deadline), one circle's resolve leaving another's coins alone, invite-only joins and list edits, reliability across completed, cancelled and defaulted circles, non-wallet callers and injection in circle names. Mutation checks confirm the tests fail when the deadline, late or invite checks are removed. The deploy and seed scripts were rehearsed end to end on a local chain before going to onyx-1.

**Why it matters.** Informal savings groups are some of the most widely used financial tools in the world, and their biggest weakness is trust in a single person. On gno.land the rules are readable source code, the ledger is public, and the payout can't be delayed or redirected. It's a real use case for people who might never touch a DeFi protocol.

**What's next.** Optional collateral, so a member who defaults after collecting can't leave the others short; letting organisers require a minimum reliability score to join; and reminders before a deadline.

**Links**

- Live realm (v1): https://onyx.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1
- Demo: [running round](https://onyx.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1:c/1) · [resolved after a missed deadline](https://onyx.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1:c/2) · [invite-only](https://onyx.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1:c/3) · [open to join](https://onyx.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1:c/4)
- First release (v0, still live): https://onyx.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle
- Repository: https://github.com/kwesitetteh2003-jpg/susucircle
- Demo video (2 minutes): https://youtu.be/e0QXEcCeYtM

_Independent project. Not affiliated with or endorsed by gno.land._
