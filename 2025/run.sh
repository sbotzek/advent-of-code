#!/usr/bin/env sh
#
FILE="$1"
NAME="${FILE%.adb}"

OBJ_DIR="obj"
BIN_DIR="bin"

mkdir -p "$OBJ_DIR" "$BIN_DIR" &&
gnatmake "$FILE" -D"$OBJ_DIR" -o "$BIN_DIR/$NAME" &&
"./$BIN_DIR/$NAME"
