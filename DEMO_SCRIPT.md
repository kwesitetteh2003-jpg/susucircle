# SusuCircle demo voice-over (about 2:15)

Record over the live site: https://latest.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle

Have three tabs ready: the home page, `:c/1`, and a terminal. After seeding, round 2 is still waiting on the **deployer** (seat 1) and **ama** (seat 2). Before recording, run the deployer's round-2 `Deposit` so only Ama's is left, then run Ama's on camera to finish the round.

---

**[0:00 to 0:15] Home page, scroll slowly from the title**

> In Ghana we call it susu. In Nigeria it's esusu or ajo, and in Senegal it's a tontine. Five friends agree to put in the same amount every week, and each week one of them takes the whole pot home. Millions of people save this way.

**[0:15 to 0:30] Stay on "How a susu works"**

> The weak spot has always been the collector, the one person holding everyone's cash. SusuCircle keeps the tradition and replaces the collector with a gno.land realm that anyone can read.

**[0:30 to 0:50] Scroll to the open and running circle tables**

> This whole page is the realm's Render function, with no frontend and no server. Here's an open circle still filling seats, and here's one that's running. Every button is a transaction link you sign with your own wallet.

**[0:50 to 1:20] Click "Osu Friends Susu" (c/1)**

> Four members, one GNOT each per round. Round one has already paid out. The organiser collected four GNOT, and it's in the history, with the block number. We're now in round two. The pot shows three of four paid, and Ama, in seat two, collects this round. You can see exactly who has paid and who hasn't.

**[1:20 to 1:45] Click "Pay 1 GNOT for round 2" to show the Actions page, then switch to the terminal and run Ama's deposit**

> Paying is one call with exactly the contribution attached. The realm refuses wrong amounts, double payments and anyone outside the circle. Watch what happens when the last member pays...

**[1:45 to 2:00] Refresh c/1**

> ...the pot went straight to Ama in the same transaction, and round three is open. Nobody pressed a payout button and nobody had to be trusted.

**[2:00 to 2:15] Open the GitHub repo, briefly show p/susucircle/status.gno and the test output**

> Under the hood, the money rules live in a pure package: the payout order, exact-amount checks and the state machine in one table. Ninety-six test cases cover every money path. SusuCircle: save together, collect in turn.

---

Tips: zoom the browser to 125%, hide bookmarks, and keep the terminal font large. If a step runs long, cut the code tour first.
