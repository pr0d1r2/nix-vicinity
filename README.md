# nix-vicinity

<!-- hallucinogen:autonomy-disclaimer start -->
> Read [LLM-DISCLAIMER](docs/LLM-DISCLAIMER.md) first. This repository is
> tended by an autonomous loop, and that file says what the loop may do here,
> what it may not, and what to check before trusting anything in this tree.
<!-- hallucinogen:autonomy-disclaimer end -->

[![CI](https://github.com/pr0d1r2/nix-vicinity/actions/workflows/ci.yml/badge.svg)](https://github.com/pr0d1r2/nix-vicinity/actions/workflows/ci.yml) [![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE) [![NixOS 26.05](https://img.shields.io/badge/NixOS-26.05-blue.svg?logo=nixos)](https://nixos.org)

Nix package for [vicinity](https://github.com/MinishLab/vicinity) — lightweight vector store with flexible backends. Pre-built binaries served via [cachix](https://pr0d1r2.cachix.org).

## Usage

### As a flake input

```nix
{
  inputs.nix-vicinity = {
    url = "github:pr0d1r2/nix-vicinity";
    inputs.nixpkgs.follows = "nixpkgs";
  };

  # In devShell packages:
  nix-vicinity.packages.${system}.default
}
```

## Binary cache

vicinity is cached via [cachix](https://pr0d1r2.cachix.org). The flake includes `nixConfig` with the substituter, so `nix build` pulls pre-built binaries instead of compiling.

To accept the cache without prompts, add to `~/.config/nix/nix.conf`:

```ini
trusted-substituters = https://pr0d1r2.cachix.org
trusted-public-keys = pr0d1r2.cachix.org-1:NfWjbhgAj41byXhCKiaE+av3Vnphm1fTezHXEGsiQIM=
```

## Architecture

```mermaid
flowchart LR
  nixpkgs["nixpkgs input"] --> pkg["packages default"]
  vicinity["vicinity-src input pinned v0.4.4"] --> build["vicinity.nix buildPythonPackage"]
  build --> pkg
  pkg -->|"nix build"| cachix["cachix pr0d1r2.cachix.org"]
  downstream["downstream flakes (nix-model2vec, nix-semble)"] -->|"flake input with nixpkgs.follows"| pkg
  cachix -->|pre-built binaries| downstream
```

## Development architecture

```mermaid
flowchart LR
  dev["nix develop"] --> shell["devShell default: vicinity + lefthook lint tools"]
  ci["devShell ci"] --> lint["lefthook pre-commit checks"]
  lint --> gates["nix flake check, markdownlint, yamllint, gitleaks"]
  actions["CI nix-lefthook-ci-action"] -->|"nix build per runner: x86_64-linux, aarch64-darwin, aarch64-linux"| cachix2["cachix push pr0d1r2"]
```

## License

MIT
