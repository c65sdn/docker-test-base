#!/bin/bash

# Pin the newest stable Open vSwitch and Mininet releases in the Dockerfile,
# and print a summary of what changed. Prints nothing if both are up to date.

set -euo pipefail

cd "$(dirname "$0")/.."

changes=()

bump() {
    local name=$1 var=$2 url=$3 pattern=$4 current stable newest
    current=$(sed -n "s/^ENV ${var}=\"\(.*\)\"$/\1/p" Dockerfile)
    stable=$(git ls-remote --tags --refs "${url}" | sed 's|.*refs/tags/||' | grep -E "${pattern}")
    if [ -z "${current}" ]; then
        echo "no ${var} in Dockerfile" >&2
        exit 1
    fi
    # The tilde makes a pre-release sort before its final release.
    newest=$(printf '%s\n' "${current}" "${stable}" | sed -E 's/([0-9])([a-z])/\1~\2/' | sort -V | tail -n 1 | tr -d '~')
    if [ "${newest}" != "${current}" ]; then
        sed -i "s/^ENV ${var}=.*/ENV ${var}=\"${newest}\"/" Dockerfile
        changes+=("${name} ${newest#v}")
    fi
}

bump "Open vSwitch" OVSV "${OVS_REPO:-https://github.com/openvswitch/ovs}" '^v[0-9]+\.[0-9]+\.[0-9]+$'
bump "Mininet" MININETV "${MININET_REPO:-https://github.com/mininet/mininet}" '^[0-9]+\.[0-9]+\.[0-9]+$'

if [ "${#changes[@]}" -gt 0 ]; then
    summary=$(printf ' and %s' "${changes[@]}")
    echo "Update to ${summary# and }"
fi
