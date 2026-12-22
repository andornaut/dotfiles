#!/bin/bash
# List the hosts that run gog, from the ansible-ctrl inventory, one per line:
#   local ADDRESS   this machine
#   ssh ADDRESS     every other host
# In a file because a harness replaces $1 and the like in SKILL.md with the skill's arguments.
set -euo pipefail

inventories=(~/src/github.com/*/ansible-ctrl/hosts)
if ((${#inventories[@]} != 1)) || [[ ! -r ${inventories[0]} ]]; then
    echo "expected one readable inventory, found: ${inventories[*]}" >&2
    exit 1
fi

# A host is listed with its settings once and bare under each group, so everything is
# collected before it is printed.
awk '
    /^\[/ { group = substr($0, 2, index($0, "]") - 2); next }
    /^#/ || !NF || $1 ~ /=/ { next }
    group == "routers" { skip[$1] = 1; next }
    {
        seen[$1] = 1
        for (i = 2; i <= NF; i++) {
            if ($i ~ /^ansible_host=/) { split($i, pair, "="); address[$1] = pair[2] }
            if ($i == "ansible_connection=local") { is_local[$1] = 1 }
        }
    }
    END {
        for (host in seen) {
            if (host in skip) { continue }
            print (host in is_local ? "local" : "ssh"), (host in address ? address[host] : host)
        }
    }
' "${inventories[0]}" | sort
