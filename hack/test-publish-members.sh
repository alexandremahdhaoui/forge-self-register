#!/bin/sh

# Copyright 2026 Alexandre Mahdhaoui
#
# Licensed under the Apache License, Version 2.0 (the "License");
# you may not use this file except in compliance with the License.
# You may obtain a copy of the License at
#
#     http://www.apache.org/licenses/LICENSE-2.0
#
# Unless required by applicable law or agreed to in writing, software
# distributed under the License is distributed on an "AS IS" BASIS,
# WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
# See the License for the specific language governing permissions and
# limitations under the License.

set -eu

SCRIPT="$(cd "$(dirname "$0")" && pwd)/publish-members.sh"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

RIGHT=1e5cfafa22fb
NEWEST_FILE=d8332f9e9aa8
MEMBERS="forge forge-ci forge-factory forge-register forge-ci-spec forge-revision-spec forge-register-spec forge-dev-codegen forge-engine-kubernetes forge-engine-container testenv-vm"

fail() {
    echo "test-publish-members: $1" >&2
    cat "$WORK/out" >&2
    exit 1
}

mkdir -p "$WORK/bin" "$WORK/root/forge-self-state/revisions"
printf '#!/bin/sh\necho "$*" >> "%s/calls"\n' "$WORK" > "$WORK/bin/forge-register"
chmod +x "$WORK/bin/forge-register"

for repo in $MEMBERS forge-self-factory; do
    git init -q "$WORK/root/$repo"
    git -C "$WORK/root/$repo" -c user.name=t -c user.email=t@example.com commit -q --allow-empty -m first
    git -C "$WORK/root/$repo" -c user.name=t -c user.email=t@example.com tag -a -m v1.2.3 v1.2.3
done

for revision in $RIGHT $NEWEST_FILE; do
    echo '{"repos":{"forge":"abc"}}' > "$WORK/root/forge-self-state/revisions/$revision.json"
done
touch -d '2020-01-01' "$WORK/root/forge-self-state/revisions/$RIGHT.json"

run() {
    : > "$WORK/calls"
    PATH="$WORK/bin:$PATH" sh "$SCRIPT" "$WORK/root" > "$WORK/out" 2>&1
}

unset FORGE_CI_REVISION
! run || fail "a run without FORGE_CI_REVISION passed"
grep -q FORGE_CI_REVISION "$WORK/out" || fail "the refusal does not name FORGE_CI_REVISION"
[ ! -s "$WORK/calls" ] || fail "a refused run published a version"

export FORGE_CI_REVISION=000000000000
! run || fail "a run with a revision that has no record passed"
grep -q 000000000000 "$WORK/out" || fail "the refusal does not name the revision"
[ ! -s "$WORK/calls" ] || fail "a refused run published a version"

export FORGE_CI_REVISION=$RIGHT
run || fail "a run with the right revision failed"

for repo in $MEMBERS; do
    grep -qxF -- "publish --provenance $RIGHT --source git@github.com:alexandremahdhaoui/$repo.git internal:github.com/alexandremahdhaoui/$repo v1.2.3" "$WORK/calls" \
        || fail "$repo is not published with the revision $RIGHT"
done

grep -qxF -- "publish --provenance $RIGHT internal:ghcr.io/alexandremahdhaoui/forge v1.2.3" "$WORK/calls" \
    || fail "the image is not published with the revision $RIGHT"
[ "$(tail -1 "$WORK/calls")" = evaluate ] || fail "nobody asks for the known security problems after the last version"

echo "every version names the revision of its own run, and the public service gets asked for each version"
