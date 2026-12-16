#!/usr/bin/env bash
set -euxo pipefail

nixpkgs_rev="${NIXPKGS_REV:-$(git ls-remote https://github.com/NixOS/nixpkgs refs/heads/nixos-unstable | cut -f1)}"
[[ "$nixpkgs_rev" ]] || { echo "failed to resolve nixos-unstable rev" && exit 1; }

picks=(
  # TODO: Drop fastflowlm pick when PR is merged upstream
  # Issue URL: https://github.com/tlvince/nixos-config/issues/468
  # See: https://github.com/NixOS/nixpkgs/pull/513841
  # labels: host:framework, module:fastflowlm
  # 1/4 maintainers: add JohnMolotov
  https://github.com/NixOS/nixpkgs/commit/f65894bcbcf23cf87808e4d31711f4de19b03be9
  # 2/4 tokenizers-cpp: init at 0.1.1-unstable-2026-02-20
  https://github.com/NixOS/nixpkgs/commit/e5be4cbdf97344a9e261720b109627bf7f5ff69f
  # 3/4 xrt: init at 2.21.75
  https://github.com/NixOS/nixpkgs/commit/13bea4084a5852acde4daf5a73bdcfd8f9670abd
  # 4/4 fastflowlm: init at 1.0.14
  https://github.com/NixOS/nixpkgs/commit/6186a901e820a072454a9dd76958dcc248ab78f0
  # TODO: Drop clearvideo pick when merged
  # See: https://github.com/tlvince/nixpkgs/tree/clearvideo
  # labels: host:framework
  https://github.com/tlvince/nixpkgs/commit/6ebddb85e211f44117b95eb3de856e8270689f8a
  https://github.com/tlvince/nixpkgs/commit/227c1497c3b50ab127b6d033004f46629f0b376e
)

pipx run --spec ghcherry==1.6.0 ghcherry -- \
  --target tlvince/nixpkgs@nixos-config \
  --first-hard-reset-to "NixOS/nixpkgs/${nixpkgs_rev}" \
  "${picks[@]}"
