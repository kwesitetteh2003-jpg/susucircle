# Deploying SusuCircle

Target: **onyx-1** testnet. RPC `https://rpc.latest.testnets.gno.land:443`, gnoweb `https://latest.testnets.gno.land`.

| | |
|---|---|
| Deployer address | `g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz` |
| **v1 package (current)** | `gno.land/p/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1` |
| **v1 realm (current)** | `gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1` |
| v0 package (first release, still live) | `gno.land/p/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v0` |
| v0 realm (first release, still live) | `gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle` |
| Admission status | https://gpas.latest.testnets.gno.land/?path=gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1 |

Code deployed on gno.land is immutable, so every release goes to a new path and the old one keeps running. `scripts/env.sh` maps `VERSION` (default `v1`) to the right paths and source folders: v1 lives in `p/susucircle/v1` and `r/susucircle/v1`, v0 in `p/susucircle` and `r/susucircle`.

Keys never go in this repository. The scripts read them from a gnokey home directory you choose with `KEY_HOME`.

## 0. Toolchain

The testnet runs gno **v1.8.1**, so build that tag:

```bash
git clone --depth 1 --branch v1.8.1 https://github.com/gnolang/gno && cd gno
go install ./gnovm/cmd/gno ./gno.land/cmd/gnokey
```

## 1. Fund the deployer (manual step)

The onyx faucet is protected by an hCaptcha (or GitHub sign-in), so a person has to do this in a browser:

1. Open https://faucet.gno.land and choose **Onyx Faucet**.
2. Paste the deployer address `g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz`.
3. Pick an amount (100 GNOT is plenty), solve the captcha and submit.

Check it arrived:

```bash
gnokey query bank/balances/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz -remote https://rpc.latest.testnets.gno.land:443
```

Budget: the v1 realm upload burns at most 0.2 GNOT in gas plus its storage deposit, and the package less than 1 GNOT. Seeding costs about 0.03 GNOT in gas per call plus a small storage deposit per call (0.01 to 0.2 GNOT), and the demo members need a few GNOT each for their contributions. 50 GNOT covers everything.

## 2. Deploy (package first, then realm)

```bash
cd susucircle
export KEY_HOME=/path/to/gnokey-home       # holds the "deployer" key
export PASS_FILE=/path/to/password-file    # optional; omit to be prompted
bash scripts/deploy.sh                     # VERSION=v1 by default; VERSION=v0 for the first release
```

The equivalent raw commands:

```bash
gnokey maketx addpkg -pkgpath gno.land/p/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1 -pkgdir ./p/susucircle/v1 \
  -gas-fee 200000ugnot -gas-wanted 200000000 -max-deposit 50000000ugnot \
  -broadcast -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land:443 -home $KEY_HOME deployer

gnokey maketx addpkg -pkgpath gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1 -pkgdir ./r/susucircle/v1 \
  -gas-fee 200000ugnot -gas-wanted 200000000 -max-deposit 50000000ugnot \
  -broadcast -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land:443 -home $KEY_HOME deployer
```

If the second `addpkg` fails with "signature verification failed ... sequence", the first transaction had not settled yet: raise `TX_PAUSE` (we use 6 seconds on onyx-1) and re-run just the realm step.

Onyx checks new packages before enabling them. A "passed" verdict on gpas is not the same as being callable: there is usually a one- to two-minute wait after `addpkg` before `qfile`, `qrender` and calls work. `scripts/deploy.sh` waits for that enablement (up to 3 minutes) before exiting. If it times out, or a later call fails with an admission error, look the path up at the gpas link in the table above.

Deploy history on onyx-1 (all 6 December 2026, Africa/Accra, UTC+0):

- **v0:** package in block 1673493, realm in block 1673495, seeded with `scripts/seed-demo.sh`. Still live and unchanged.
- **v1:** package in block 1673845 (44.3M gas), realm in block 1673848 (112.0M gas). Both were enabled within about a minute, then seeded with `scripts/seed-demo-v1.sh`.

## 3. Seed the demo

```bash
FUND_EACH=3000000ugnot bash scripts/seed-demo-v1.sh   # FUND_EACH is optional: tops up the members first
```

This needs four keys in `KEY_HOME`: `deployer`, `ama`, `kofi` and `esi`, each holding a few GNOT. It takes about five minutes, including an 80-second wait (`LATE_WAIT`) to let a 1-minute deadline pass, and leaves:

- **Circle 1, "Osu Friends Susu"** (public, 4 x 1 GNOT, 30-day rounds): round 1 paid out to the organiser; round 2 has 3 of 4 paid. Only Ama, who collects round 2, still owes, so her payment completes the round on camera (see DEMO_SCRIPT.md).
- **Circle 2, "Tema Night Shift"** (3 x 0.5 GNOT, 1-minute rounds): round 1 paid out; in round 2 Kofi pays on time, the deployer pays after the deadline, Esi never pays, and Ama (not a member) calls `ResolveRound`. Kofi and the deployer are refunded, Esi is marked as defaulted, and the circle shows as defaulted.
- **Circle 3, "Makola Market Women"** (invite-only, 5 x 0.5 GNOT, weekly): Kofi, Esi and the deployer are invited; Kofi has joined.
- **Circle 4, "Accra Devs Susu"** (public, 5 x 0.1 GNOT, weekly): open for anyone to join.

The script assumes a freshly deployed realm, so the circle ids are 1 to 4. On a chain that only makes blocks when there are transactions (like a local gnodev), a block's time is set when the previous block commits; the script sends a 1ugnot transfer after the wait so the late payment really carries a post-deadline time.

`scripts/seed-demo.sh` is the original v0 seed and always targets the v0 realm.

## 4. Verify

```bash
gnokey query vm/qrender -data "gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1:c/2" -remote https://rpc.latest.testnets.gno.land:443
```

Then open https://latest.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v1.

## Local rehearsal

Everything above was rehearsed on a local chain:

```bash
cd $(mktemp -d) && touch gnowork.toml
gnodev local -node-rpc-listener 127.0.0.1:36657 -web-listener 127.0.0.1:38888 -no-watch \
  -add-account g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz=100000000000ugnot   # plus the three member addresses
# then, from the repo:
export REMOTE=127.0.0.1:36657 CHAIN_ID=dev
bash scripts/deploy.sh && LATE_WAIT=65 bash scripts/seed-demo-v1.sh
```

On the v1 rehearsal the package upload used 51M gas and the realm 129M (onyx-1 measured 44M and 112M), and each call used 8 to 14M gas. Ama's on-camera deposit was rehearsed too: it paid her the 4 GNOT pot and opened round 3.
