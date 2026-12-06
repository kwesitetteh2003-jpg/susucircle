#!/usr/bin/env bash
# Deploys the pure package, then the realm that imports it, for the
# release named by VERSION (default v1; see env.sh).
set -euo pipefail
source "$(dirname "$0")/env.sh"

echo "==> deploying $PKG_PATH"
sign "$DEPLOYER" addpkg -pkgpath "$PKG_PATH" -pkgdir "$PKG_DIR"

echo "==> deploying $REALM_PATH"
sign "$DEPLOYER" addpkg -pkgpath "$REALM_PATH" -pkgdir "$REALM_DIR"

wait_until_available pkg "$PKG_PATH"
wait_until_available realm "$REALM_PATH"

echo "==> done: $(echo "$REALM_PATH" | sed 's#^gno.land##')"
