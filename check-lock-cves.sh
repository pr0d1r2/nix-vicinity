#!/usr/bin/env bash
# Fail if any nixpkgs node in flake.lock ships brotli < 1.2.1
# (CVE-2026-111497) or ruby < 3.4.12 (CVE-2026-97229).
set -euo pipefail

cd "$(dirname "$0")"

BROTLI_MIN="1.2.1"
RUBY_MIN="3.4.12"

system=$(nix eval --impure --raw --expr 'builtins.currentSystem')

revs=$(jq -r '.nodes | to_entries[] | select((.value.locked.repo // "") == "nixpkgs") | .value.locked.rev' flake.lock)
if [ -z "$revs" ]; then
  echo "FAIL: no nixpkgs nodes found in flake.lock"
  exit 1
fi

status=0
for rev in $revs; do
  flake="github:NixOS/nixpkgs/${rev}"
  brotli=$(nix eval "${flake}#legacyPackages.${system}.brotli.version" --raw)
  ruby=$(nix eval "${flake}#legacyPackages.${system}.ruby.version" --raw)
  brotli_cmp=$(nix eval --raw --expr "toString (builtins.compareVersions \"${brotli}\" \"${BROTLI_MIN}\")")
  ruby_cmp=$(nix eval --raw --expr "toString (builtins.compareVersions \"${ruby}\" \"${RUBY_MIN}\")")
  if [ "${brotli_cmp}" -lt 0 ] || [ "${ruby_cmp}" -lt 0 ]; then
    echo "FAIL: nixpkgs ${rev:0:7}: brotli ${brotli} (min ${BROTLI_MIN}), ruby ${ruby} (min ${RUBY_MIN})"
    status=1
  else
    echo "OK: nixpkgs ${rev:0:7}: brotli ${brotli}, ruby ${ruby}"
  fi
done

exit $status
