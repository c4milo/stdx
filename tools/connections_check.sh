#!/usr/bin/env bash
#
# connections_check.sh: src/rate_limit/connections.nft limits real connections as its header says
# (decision 106). Two network namespaces of Linux hold a server and its clients, so the rules of the
# computer itself do not change. IPv6 is checked where the kernel has it.
#
# Usage: sudo tools/connections_check.sh. It needs nft, ip, ss and python3.

set -euo pipefail
here="$(cd "$(dirname "$0")" && pwd)"
readonly rules="$here/../src/rate_limit/connections.nft"
readonly server="connections-server-$$" client="connections-client-$$"

server_pid=""
finish() {
  [[ -z "$server_pid" ]] || kill "$server_pid" 2>/dev/null || true
  ip netns delete "$server" 2>/dev/null || true
  ip netns delete "$client" 2>/dev/null || true
}
trap finish EXIT

ip netns add "$server"
ip netns add "$client"
ip -n "$server" link add wire type veth peer name wire netns "$client"
ip -n "$server" address add 192.0.2.1/24 dev wire
ip -n "$client" address add 192.0.2.2/24 dev wire
ip -n "$client" address add 192.0.2.3/24 dev wire
families=(ipv4)
if [[ -e /proc/net/if_inet6 ]]; then
  families+=(ipv6)
  ip -n "$server" address add 2001:db8:1::1/32 dev wire nodad
  # One network of another site, ten networks of one site, and three of one more.
  ip -n "$client" address add 2001:db8:2::2/32 dev wire nodad
  for network in {0..9}; do ip -n "$client" address add "2001:db8:3:$network::2/32" dev wire nodad; done
  for network in {0..2}; do ip -n "$client" address add "2001:db8:4:$network::2/32" dev wire nodad; done
else
  echo "connections_check: this kernel has no IPv6, so only IPv4 is checked"
fi
ip -n "$server" link set wire up
ip -n "$client" link set wire up

ip netns exec "$server" nft --define port=443 --file "$rules"
# It loads again in place of itself.
ip netns exec "$server" nft --define port=443 --file "$rules"
ip netns exec "$server" python3 -I "$here/connections_check.py" serve "${families[@]}" &
server_pid=$!
for _ in {1..50}; do
  listeners="$(ip netns exec "$server" ss --no-header --listening --numeric --tcp | wc -l)"
  [[ "$listeners" -lt "${#families[@]}" ]] || break
  sleep 0.1
done
ip netns exec "$client" python3 -I "$here/connections_check.py" connect "${families[@]}" || {
  ip netns exec "$server" nft list ruleset | head -n 60 >&2
  exit 1
}
