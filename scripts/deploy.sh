#!/usr/bin/env bash
# Deploys the pure package, then the realm that imports it.
set -euo pipefail
source "$(dirname "$0")/env.sh"

echo "==> deploying $PKG_PATH"
sign "$DEPLOYER" addpkg -pkgpath "$PKG_PATH" -pkgdir "$ROOT/p/susucircle"

echo "==> deploying $REALM_PATH"
sign "$DEPLOYER" addpkg -pkgpath "$REALM_PATH" -pkgdir "$ROOT/r/susucircle"

wait_until_available pkg "$PKG_PATH"
wait_until_available realm "$REALM_PATH"

echo "==> done: $(echo "$REALM_PATH" | sed 's#^gno.land##')"
