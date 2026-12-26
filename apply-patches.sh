#!/bin/bash
#
# SPDX-FileCopyrightText: 2026 RatmuX
# SPDX-License-Identifier: Apache-2.0
#
# Applies patches/<project path>/*.patch to the source tree. Run it after every
# repo sync: sync resets the patched projects. Running it twice is safe.

LOCAL_MANIFESTS="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
TOP="${1:-$(cd "$LOCAL_MANIFESTS/../.." && pwd)}"

if [ ! -f "$TOP/build/envsetup.sh" ]; then
    echo "error: $TOP is not an Android source tree" >&2
    exit 1
fi

# git am needs a committer, do not depend on the git configuration of the server.
export GIT_COMMITTER_NAME="local_manifests"
export GIT_COMMITTER_EMAIL="local_manifests@localhost"

failed=0

while IFS= read -r -d '' patch; do
    project="$(dirname "${patch#"$LOCAL_MANIFESTS"/patches/}")"
    name="$project: $(basename "$patch" .patch)"

    if ! cd "$TOP/$project" 2> /dev/null; then
        echo "FAILED   $name (project not found)"
        failed=1
    elif git apply --check --reverse "$patch" 2> /dev/null; then
        echo "already  $name"
    elif ! git apply --check "$patch" 2> /dev/null; then
        # Checked first so that a conflict never leaves the project half patched.
        echo "FAILED   $name (does not apply)"
        failed=1
    elif git am --quiet "$patch"; then
        echo "applied  $name"
    else
        git am --abort
        echo "FAILED   $name"
        failed=1
    fi
done < <(find "$LOCAL_MANIFESTS/patches" -name '*.patch' -print0 | sort -z)

if [ "$failed" -ne 0 ]; then
    echo "Some patches were not applied, do not build yet." >&2
fi
exit "$failed"
