#!/usr/bin/env sh
# usage: ./run.sh day01
NAME="$1"

mkdir -p obj bin &&
gnatmake -q -gnat2022 -gnatwa -gnata -gnato -g -D obj -o "bin/$NAME" "$NAME.adb" &&
"./bin/$NAME"

