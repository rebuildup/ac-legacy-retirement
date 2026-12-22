#!/bin/sh
# Fast lane: workspace resolves and all targets type-check.
set -eu
cargo check --workspace --all-targets --locked
