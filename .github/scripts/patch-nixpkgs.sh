#!/usr/bin/env bash
set -euxo pipefail

nixpkgs_rev="$(git ls-remote https://github.com/NixOS/nixpkgs refs/heads/nixos-unstable | cut -f1)"
[[ "$nixpkgs_rev" ]] || { echo "failed to resolve nixos-unstable rev" && exit 1; }

picks=(
  # TODO: Drop fastflowlm pick when PR is merged upstream
  # Issue URL: https://github.com/tlvince/nixos-config/issues/468
  # See: https://github.com/NixOS/nixpkgs/pull/513841
  # labels: host:framework, module:fastflowlm
  # 1/4 maintainers: add JohnMolotov
  https://github.com/NixOS/nixpkgs/commit/da9afb0baf3d5b16958ecd39593a3536d89ff15f
  # 2/4 tokenizers-cpp: init at 0.1.1
  https://github.com/NixOS/nixpkgs/commit/4658b045bbef546468ffa04ccfa0099db9379448
  # 3/4 xrt: init at 2.21.75
  https://github.com/NixOS/nixpkgs/commit/cb6e3ef15ef9b2b1144ac89740f9d3e51c84555e
  # 4/4 fastflowlm: init at 1.0.11
  https://github.com/NixOS/nixpkgs/commit/49c891728a3a9b5d8aee473d24aa369be9553c77
)

pipx run --spec ghcherry==1.6.0 ghcherry -- \
  --target tlvince/nixpkgs@nixos-config \
  --first-hard-reset-to "NixOS/nixpkgs/${nixpkgs_rev}" \
  "${picks[@]}"
