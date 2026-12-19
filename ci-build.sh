#!/usr/bin/env bash
set -euo pipefail
W=$HOME/work
cd "$W"
REF="${CALLER_REF:-main}"
git clone --depth 1 --branch "$REF" https://github.com/noctalia-dev/luciole src
git -C src rev-parse HEAD > REV
rm -rf src/.git
bash "$W/build.sh"
