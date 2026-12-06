# Deploying SusuCircle

Target: **onyx-1** testnet. RPC `https://rpc.latest.testnets.gno.land:443`, gnoweb `https://latest.testnets.gno.land`.

| | |
|---|---|
| Deployer address | `g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz` |
| Package | `gno.land/p/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v0` |
| Realm | `gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle` |
| Package admission status | https://gpas.latest.testnets.gno.land/?path=gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle |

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

Budget: the realm upload locks about 5.5 GNOT of storage deposit and burns at most 0.2 GNOT in gas. The package costs less than 1 GNOT. Seeding sends 10 GNOT to each of the three demo members and costs about 0.03 GNOT per call. 50 GNOT covers everything.

## 2. Deploy (package first, then realm)

```bash
cd susucircle
export KEY_HOME=/path/to/gnokey-home       # holds the "deployer" key
export PASS_FILE=/path/to/password-file    # optional; omit to be prompted
bash scripts/deploy.sh
```

The equivalent raw commands:

```bash
gnokey maketx addpkg -pkgpath gno.land/p/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle/v0 -pkgdir ./p/susucircle \
  -gas-fee 200000ugnot -gas-wanted 200000000 -max-deposit 50000000ugnot \
  -broadcast -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land:443 -home $KEY_HOME deployer

gnokey maketx addpkg -pkgpath gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle -pkgdir ./r/susucircle \
  -gas-fee 200000ugnot -gas-wanted 200000000 -max-deposit 50000000ugnot \
  -broadcast -chainid onyx-1 -remote https://rpc.latest.testnets.gno.land:443 -home $KEY_HOME deployer
```

Onyx checks new packages before enabling them. A "passed" verdict on gpas is not the same as being callable: there is usually a one- to two-minute wait after `addpkg` before `qfile`, `qrender` and calls work. `scripts/deploy.sh` waits for that enablement (up to 3 minutes) before exiting. If it times out, or a later call fails with an admission error, look the path up at the gpas link in the table above.

This realm was first deployed and seeded on onyx-1 on 6 December 2026 (Africa/Accra). The package landed in block 1673493, the realm in block 1673495; both passed admission and became queryable a couple of minutes later. The demo seed is live at the links in the README.

## 3. Seed the demo

```bash
bash scripts/seed-demo.sh
```

This needs four keys in `KEY_HOME`: `deployer`, `ama`, `kofi` and `esi`. The deployer funds the other three, then:

- **Circle 1, "Osu Friends Susu"** (4 members at 1 GNOT): round 1 is paid out to the organiser, and round 2 has 2 of 4 paid, so the pot is live.
- **Circle 2, "Makola Market Women"** (5 seats at 0.5 GNOT): 2 seats taken, still open.

The script assumes a freshly deployed realm, so the circle ids are 1 and 2.

## 4. Verify

```bash
gnokey query vm/qrender -data "gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle:c/1" -remote https://rpc.latest.testnets.gno.land:443
```

Then open https://latest.testnets.gno.land/r/g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz/susucircle.

## Local rehearsal

Everything above was rehearsed on a local chain:

```bash
cd $(mktemp -d) && touch gnowork.toml
gnodev local -node-rpc-listener 127.0.0.1:36657 -web-listener 127.0.0.1:38888 -no-watch \
  -add-account g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz=100000000000ugnot   # plus the three member addresses
# then, from the repo:
REMOTE=127.0.0.1:36657 CHAIN_ID=dev bash scripts/deploy.sh && REMOTE=127.0.0.1:36657 CHAIN_ID=dev bash scripts/seed-demo.sh
```

On that rehearsal the realm upload used 82M gas with a 55 KB storage delta, and each call used 7 to 10M gas.
