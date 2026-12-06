#!/usr/bin/env bash
# Seeds the v0 realm (kept live at gno.land/r/<addr>/susucircle). For the
# current release use seed-demo-v1.sh.
#
# Seeds a freshly deployed realm with a demo so visitors see a live pot,
# a round history and an open circle:
#
#   circle 1 "Osu Friends Susu"  4 members x 1 GNOT: round 1 paid out to the
#                                organiser, round 2 half funded
#   circle 2 "Makola Market Women" 5 seats x 0.5 GNOT: 2 seats taken
#
# Needs four keys in KEY_HOME: $DEPLOYER plus ama, kofi and esi. The
# deployer funds the other three from its own faucet balance.
set -euo pipefail
VERSION=v0
source "$(dirname "$0")/env.sh"
: "${MEMBERS:=ama kofi esi}"
: "${FUND_EACH:=10000000ugnot}"

for m in $MEMBERS; do
	addr=$(gnokey list -home "$KEY_HOME" | sed -n "s/^[0-9]*\. $m (local) - addr: \(g1[0-9a-z]*\).*/\1/p")
	echo "==> funding $m ($addr) with $FUND_EACH"
	sign "$DEPLOYER" send -to "$addr" -send "$FUND_EACH"
done

set -- $MEMBERS
A="$1" K="$2" E="$3"

echo "==> circle 1: create and fill"
call "$DEPLOYER" CreateCircle "" "Osu Friends Susu" 4 1000000
call "$A" Join "" 1
call "$K" Join "" 1
call "$E" Join "" 1

echo "==> circle 1, round 1: everyone pays, the organiser collects 4 GNOT"
for who in "$DEPLOYER" "$A" "$K" "$E"; do
	call "$who" Deposit 1000000ugnot 1
done

echo "==> circle 1, round 2: two of four pay"
call "$K" Deposit 1000000ugnot 1
call "$E" Deposit 1000000ugnot 1

echo "==> circle 2: open, two of five seats taken"
call "$A" CreateCircle "" "Makola Market Women" 5 500000
call "$K" Join "" 2

echo "==> seeded"
