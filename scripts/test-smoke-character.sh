#!/usr/bin/env bash
# Tests de la matemática pura de SmokeCharacter (sesión 18).
# En la Mac: swiftc con el SDK resuelve CoreGraphics/Foundation.
# En la VM no hay toolchain Swift: el script no corre ahí.
set -euo pipefail
cd "$(dirname "$0")/.."
TEST_DIR="$(mktemp -d "${TMPDIR:-/tmp}/coucou-smoke.XXXXXX")"
trap 'rm -rf "$TEST_DIR"' EXIT
swiftc NotchBuddy/Sources/JeslyIsland/Character/SmokeCharacter.swift \
    tests/SmokeCharacterTests.swift -o "$TEST_DIR/smoke-character-tests"
"$TEST_DIR/smoke-character-tests"
