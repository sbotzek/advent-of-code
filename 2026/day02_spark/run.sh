#!/usr/bin/env sh
# Runs from 2026/ so the day02.* input paths resolve.
DIR="$(cd "$(dirname "$0")" && pwd)"

gprbuild -q -P "$DIR/day02_spark.gpr" &&
cd "$DIR/.." &&
"$DIR/bin/day02"
