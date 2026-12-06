#!/usr/bin/env bash
# Seeds the v1 realm with a demo that shows every feature:
#
#   1 "Osu Friends Susu"    public, 4 x 1 GNOT, 30-day rounds. Round 1 paid
#                           out to the organiser. Round 2 has 3 of 4 paid:
#                           only Ama (who collects it) is left, so paying on
#                           camera completes the round and pays her 4 GNOT.
#   2 "Tema Night Shift"    3 x 0.5 GNOT, 1-minute rounds. Round 1 paid out.
#                           In round 2 Kofi pays on time, the deployer pays
#                           late, Esi never pays; after the deadline Ama (not
#                           even a member) resolves it: both payers are
#                           refunded, Esi is marked as defaulted.
#   3 "Makola Market Women" invite-only, 5 x 0.5 GNOT, weekly. Kofi, Esi and
#                           the deployer are invited; Kofi has joined.
#   4 "Accra Devs Susu"     public, 5 x 0.1 GNOT, weekly, open for anyone.
#
# Needs four keys in KEY_HOME: $DEPLOYER plus ama, kofi and esi, each with a
# few GNOT. Set FUND_EACH (e.g. 5000000ugnot) to top them up from the
# deployer first.
set -euo pipefail
source "$(dirname "$0")/env.sh"
: "${MEMBERS:=ama kofi esi}"
: "${FUND_EACH:=}"
: "${LATE_WAIT:=75}" # seconds to wait past circle 2's 1-minute deadline

if [ -n "$FUND_EACH" ]; then
	for m in $MEMBERS; do
		echo "==> funding $m with $FUND_EACH"
		sign "$DEPLOYER" send -to "$(addr_of "$m")" -send "$FUND_EACH"
	done
fi

set -- $MEMBERS
A="$1" K="$2" E="$3"

echo "==> 1: Osu Friends Susu, public, 4 x 1 GNOT, 30-day rounds"
call "$DEPLOYER" CreateCircle "" "Osu Friends Susu" 4 1000000 43200 false
for who in "$A" "$K" "$E"; do call "$who" Join "" 1; done
echo "==> 1, round 1: everyone pays, the organiser collects 4 GNOT"
for who in "$DEPLOYER" "$A" "$K" "$E"; do call "$who" Deposit 1000000ugnot 1; done
echo "==> 1, round 2: three of four pay; Ama's payment is left for the demo"
for who in "$K" "$E" "$DEPLOYER"; do call "$who" Deposit 1000000ugnot 1; done

echo "==> 2: Tema Night Shift, 3 x 0.5 GNOT, 1-minute rounds"
call "$DEPLOYER" CreateCircle "" "Tema Night Shift" 3 500000 1 false
call "$K" Join "" 2
call "$E" Join "" 2
echo "==> 2, round 1: everyone pays on time, the organiser collects 1.5 GNOT"
for who in "$DEPLOYER" "$K" "$E"; do call "$who" Deposit 500000ugnot 2; done
echo "==> 2, round 2: Kofi pays on time"
call "$K" Deposit 500000ugnot 2
echo "==> 2, round 2: waiting ${LATE_WAIT}s, past the deadline"
sleep "$LATE_WAIT"
# A block's time is set when the previous block commits, so on a chain
# that only makes blocks for transactions (like a local gnodev), push one
# block first so the next payment really carries a post-deadline time.
sign "$DEPLOYER" send -to "$(addr_of "$A")" -send 1ugnot
echo "==> 2, round 2: the deployer pays late; Esi never pays"
call "$DEPLOYER" Deposit 500000ugnot 2
echo "==> 2: Ama resolves the overdue round"
call "$A" ResolveRound "" 2

echo "==> 3: Makola Market Women, invite-only"
call "$A" CreateCircle "" "Makola Market Women" 5 500000 10080 true
for who in "$K" "$E" "$DEPLOYER"; do call "$A" Invite "" 3 "$(addr_of "$who")"; done
call "$K" Join "" 3

echo "==> 4: Accra Devs Susu, public and open"
call "$E" CreateCircle "" "Accra Devs Susu" 5 100000 10080 false

echo "==> seeded $(echo "$REALM_PATH" | sed 's#^gno.land##')"
