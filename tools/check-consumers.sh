#!/bin/sh
# SPDX-License-Identifier: GPL-3.0-or-later
# Builds and tests the programs that use mkdoc against this checkout. Run it before a change to mkdoc is taken
# forward by the projects (see README: a project takes a change when it moves its mkdoc checkout forward).
here=$(cd "$(dirname "$0")/.." && pwd)
fail=0
for p in mkwrite mkpresent; do
  d="$here/../$p"
  [ -d "$d" ] || { echo "skip: $p is not next to mkdoc"; continue; }
  echo "== $p"
  make -C "$d" test MKDOC="$here" || { echo "FAIL: $p"; fail=1; }
done
exit $fail
