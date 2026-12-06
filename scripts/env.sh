# Shared settings for deploy.sh and the seed scripts. Override any of them from
# the environment, e.g. REMOTE=127.0.0.1:26657 CHAIN_ID=dev ./scripts/deploy.sh
#
# Keys are NEVER kept in this repository. KEY_HOME points at a gnokey home
# directory outside the repo; PASS_FILE holds the keybase password.

: "${REMOTE:=https://rpc.latest.testnets.gno.land:443}"
: "${CHAIN_ID:=onyx-1}"
: "${KEY_HOME:=$HOME/.config/gno}"
: "${PASS_FILE:=}"
: "${DEPLOYER:=deployer}"     # gnokey key name of the deployer
: "${DEPLOYER_ADDR:=g1zhfyrt7m9zcehhr6peuvnwms5u78gne0udfgxz}"
: "${GAS_FEE:=30000ugnot}"         # onyx-1 charges 1ugnot per 1000 gas wanted
: "${GAS_WANTED:=30000000}"         # plenty for a call (they use ~1-10M)
: "${ADDPKG_GAS_FEE:=200000ugnot}"
: "${ADDPKG_GAS_WANTED:=200000000}" # the v1 realm upload uses ~100M
: "${TX_PAUSE:=3}"                  # seconds between txs so sequences settle
: "${MAX_DEPOSIT:=50000000ugnot}" # storage deposit cap (locked, not spent)

# VERSION picks which release to deploy or talk to. Deployed code on
# gno.land is immutable, so each release lives at its own path and older
# ones stay live:
#   v0  gno.land/p/<addr>/susucircle/v0  +  gno.land/r/<addr>/susucircle
#   v1  gno.land/p/<addr>/susucircle/v1  +  gno.land/r/<addr>/susucircle/v1
: "${VERSION:=v1}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
case "$VERSION" in
v0)
	PKG_PATH="gno.land/p/${DEPLOYER_ADDR}/susucircle/v0"
	REALM_PATH="gno.land/r/${DEPLOYER_ADDR}/susucircle"
	PKG_DIR="$ROOT/p/susucircle"
	REALM_DIR="$ROOT/r/susucircle"
	;;
*)
	PKG_PATH="gno.land/p/${DEPLOYER_ADDR}/susucircle/${VERSION}"
	REALM_PATH="gno.land/r/${DEPLOYER_ADDR}/susucircle/${VERSION}"
	PKG_DIR="$ROOT/p/susucircle/${VERSION}"
	REALM_DIR="$ROOT/r/susucircle/${VERSION}"
	;;
esac

# sign runs a gnokey maketx subcommand as key $1, feeding the password from
# PASS_FILE when one is set (otherwise gnokey prompts).
sign() {
	local key="$1"; shift
	local fee="$GAS_FEE" wanted="$GAS_WANTED"
	if [ "$1" = addpkg ]; then fee="$ADDPKG_GAS_FEE" wanted="$ADDPKG_GAS_WANTED"; fi
	local common=(-gas-fee "$fee" -gas-wanted "$wanted"
		-broadcast -chainid "$CHAIN_ID" -remote "$REMOTE" -home "$KEY_HOME")
	if [ "$1" != send ]; then common+=(-max-deposit "$MAX_DEPOSIT"); fi
	if [ -n "$PASS_FILE" ]; then
		gnokey maketx "$@" "${common[@]}" -insecure-password-stdin "$key" < "$PASS_FILE"
	else
		gnokey maketx "$@" "${common[@]}" "$key"
	fi
	sleep "$TX_PAUSE"
}

call() { # call <key> <func> [send] [args...]
	local key="$1" fn="$2" send="$3"; shift 3
	local args=()
	for a in "$@"; do args+=(-args "$a"); done
	if [ -n "$send" ]; then
		sign "$key" call -pkgpath "$REALM_PATH" -func "$fn" -send "$send" "${args[@]}"
	else
		sign "$key" call -pkgpath "$REALM_PATH" -func "$fn" "${args[@]}"
	fi
}

# wait_until_available polls until a package or realm is enabled on chain.
# Onyx admits new packages automatically, but there is a short lag after
# addpkg (usually one or two minutes) before qfile/qrender and calls work.
wait_until_available() {
	local kind="$1" path="$2"
	local deadline=$((SECONDS + ${ADMIT_TIMEOUT:-180}))
	echo "==> waiting for $path to be enabled (up to ${ADMIT_TIMEOUT:-180}s)"
	while (( SECONDS < deadline )); do
		if [ "$kind" = realm ]; then
			if gnokey query vm/qrender -data "${path}:" -remote "$REMOTE" >/dev/null 2>&1; then
				echo "==> $path is live"
				return 0
			fi
		else
			if gnokey query vm/qfile -data "$path" -remote "$REMOTE" >/dev/null 2>&1; then
				echo "==> $path is live"
				return 0
			fi
		fi
		sleep 10
	done
	echo "timed out waiting for $path to be enabled." >&2
	echo "look it up at https://gpas.latest.testnets.gno.land/?path=$path" >&2
	return 1
}

# addr_of prints the address of a key in KEY_HOME.
addr_of() {
	gnokey list -home "$KEY_HOME" | sed -n "s/^[0-9]*\. $1 (local) - addr: \(g1[0-9a-z]*\).*/\1/p"
}
