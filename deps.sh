#!/usr/bin/env bash
# Copyright (c) the JPEG XL Project Authors.
#
# Use of this source code is governed by a BSD-style
# license that can be found in the LICENSE file or at
# https://developers.google.com/open-source/licenses/bsd
# Keep SHA-1 dependency checkouts independent of the parent repository format.
set -eu
cd "$(dirname "$0")"
while read -r revision directory url; do
  if [[ ! -e "$directory/.git" ]]; then
    if [[ -d "$directory" && -n "$(ls -A "$directory")" ]]; then
      echo "Refusing to overwrite existing files in $directory" >&2
      exit 1
    fi
    git init -q --object-format=sha1 "$directory"
    git -C "$directory" remote add origin "$url"
  fi
  if [[ "$(git -C "$directory" remote get-url origin)" != "$url" ]]; then
    echo "Unexpected dependency remote in $directory" >&2
    exit 1
  fi
  if [[ "$(git -C "$directory" rev-parse --verify HEAD 2>/dev/null || true)" != "$revision" ]]; then
    git -C "$directory" fetch --depth=1 --no-tags origin "$revision" </dev/null
    git -C "$directory" checkout -q --detach "$revision"
  fi
done < deps.lock
