#!/bin/sh
# Integration lane: full workspace test suite.
set -eu
cargo test --workspace --locked
