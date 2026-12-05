#!/usr/bin/env sh
# usage: ./prove.sh [extra gnatprove switches]
DIR="$(cd "$(dirname "$0")" && pwd)"

gnatprove -P "$DIR/day02_spark.gpr" "$@"
