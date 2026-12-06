# SusuCircle demo voice-over (about 2:45)

Record over the live v1 realm: https://latest.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1

Have these tabs ready: the home page, `:c/1`, `:c/2`, `:c/3`, Esi's member page (`:u/g1jhngwuegp98gdhyrt5tpjhs7a3wee4g7puj9yh`) and a terminal.

**Before recording, check `:c/1`.** `scripts/seed-demo-v1.sh` leaves round 2 of "Osu Friends Susu" at **3 of 4 paid**: the deployer, Kofi and Esi have paid, and only **Ama** (seat 2, who collects this round) has not. Her payment on camera completes the round. Do not run any other round-2 deposit first. Have this command ready in the terminal (her key is `ama` in the demo key home):

```bash
gnokey maketx call -pkgpath gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1 \
  -func Deposit -args 1 -send 1000000ugnot \
  -gas-fee 30000ugnot -gas-wanted 30000000 -max-deposit 50000000ugnot \
  -broadcast -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land:443 -home $KEY_HOME ama
```

If you need a second take after Ama has paid, round 3 of circle 1 needs all four members again; use circle 4 ("Accra Devs Susu") for a fresh take instead, or re-run the seed on a new realm path.

---

**[0:00 to 0:15] Home page, scroll slowly from the title**

> In Ghana we call it susu. In Nigeria it's esusu or ajo, and in Senegal it's a tontine. Friends agree to put in the same amount every week, and each week one of them takes the whole pot home. Millions of people save this way.

**[0:15 to 0:30] Stay on "How a susu works"**

> The weak spot has always been the collector, the one person holding everyone's cash, and the member who stops paying. SusuCircle replaces the collector with a gno.land realm anyone can read, and it has a fair answer for the member who stops paying.

**[0:30 to 0:45] Scroll to the open and running circle tables**

> This whole page is the realm's Render function, with no frontend and no server. Open circles, one of them invite-only, a running circle with its deadline counting down, and one that closed after a missed deadline. Every button is a transaction link you sign with your own wallet.

**[0:45 to 1:10] Click "Osu Friends Susu" (c/1)**

> Four members, one GNOT each per round, thirty days to pay each round. Round one already paid out four GNOT to the organiser, with the block number. In round two, three of four have paid. Ama, in seat two, is the only one left, and she's the one who collects. Every member also carries a reliability score.

**[1:10 to 1:35] Click "Pay 1 GNOT for round 2" to show the Actions page, then switch to the terminal and run Ama's deposit**

> Paying is one call with exactly the contribution attached. Wrong amounts, double payments and outsiders are refused. Ama pays the last share...

**[1:35 to 1:50] Refresh c/1**

> ...and the pot went straight to Ama in the same transaction: four GNOT in the history, and round three is open with a new deadline. Nobody pressed a payout button.

**[1:50 to 2:15] Open "Tema Night Shift" (c/2)**

> Now the hard case. This circle had one-minute rounds. In round two Kofi paid on time, the organiser paid late, and Esi never paid. After the deadline, anyone can resolve the round, and here someone who isn't even a member did. Both payments came back to the people who made them, Esi is marked as defaulted, and the round-one payout stays where it went. Nobody's money was handed to anyone else.

**[2:15 to 2:30] Open Esi's member page, then c/3**

> Defaulting has a cost: Esi's reliability score now shows it, across every circle she's in. That's what an organiser sees before inviting her. "Makola Market Women" is invite-only: only the addresses on this list can take a seat.

**[2:30 to 2:45] Open the GitHub repo: p/susucircle/v1/deadline.gno, then the test output**

> The rules live in a pure, importable package, including why we refund instead of paying out a partial pot. Two hundred and thirty-seven test cases cover every money path. SusuCircle: save together, collect in turn.

---

Tips: zoom the browser to 125%, hide bookmarks, and keep the terminal font large. If a step runs long, cut the code tour first.
