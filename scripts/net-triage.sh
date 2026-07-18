#!/usr/bin/env bash
# Network fault isolation in the order that finds the failing layer:
#   1. default gateway reachable   (local L2/L3)
#   2. DNS resolves                (resolver path)
#   3. external IP reachable      (routing/WAN, no DNS involved)
#   4. HTTPS to a known host      (full path incl. TLS)
set -uo pipefail

pass(){ printf '  PASS  %s\n' "$1"; }
fail(){ printf '  FAIL  %s\n' "$1"; failed=1; }
failed=0

# 1 — gateway
gw="$(ip route 2>/dev/null | awk '/^default/{print $3; exit}')"
[ -z "${gw}" ] && gw="$(route -n get default 2>/dev/null | awk '/gateway/{print $2}')"  # macOS
echo "── 1. Default gateway: ${gw:-none found}"
if [ -n "${gw}" ] && ping -c 2 -W 2 "$gw" >/dev/null 2>&1; then
  pass "gateway $gw responds"
else
  fail "no response from gateway — check link/interface/DHCP first"
fi

# 2 — DNS
echo "── 2. DNS resolution"
if command -v dig >/dev/null; then
  ms="$(dig +tries=1 +time=2 example.com 2>/dev/null | awk '/Query time/{print $4}')"
  [ -n "${ms}" ] && pass "example.com resolved in ${ms} ms" || fail "resolution failed"
else
  getent hosts example.com >/dev/null 2>&1 && pass "example.com resolved" || fail "resolution failed"
fi

# 3 — external IP (bypasses DNS)
echo "── 3. External reachability (1.1.1.1)"
ping -c 2 -W 2 1.1.1.1 >/dev/null 2>&1 && pass "1.1.1.1 responds" || fail "no external ICMP — WAN or upstream filtering"

# 4 — HTTPS
echo "── 4. HTTPS (https://www.cloudflare.com)"
curl -fsSI --max-time 5 https://www.cloudflare.com >/dev/null 2>&1 && pass "TLS handshake + HTTP OK" || fail "HTTPS failed — proxy/TLS/captive portal?"

echo
[ "$failed" -eq 0 ] && echo "RESULT: all layers PASS" || echo "RESULT: failure above marks the layer to investigate"
exit "$failed"
