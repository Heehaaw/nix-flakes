# nix-flakes

Pinned flakes for apps that nixpkgs does not ship, or ships too late.

Each flake lives in its own directory under `flakes/` with its own `flake.nix` and `flake.lock`. Consumers lock each flake separately, so updating one app does not move the others.

| Flake | Systems | Source |
| --- | --- | --- |
| [`betterbird`](flakes/betterbird) | `x86_64-linux`, `aarch64-darwin`, `x86_64-darwin` | betterbird.eu release checksums |
| [`bettertouchtool`](flakes/bettertouchtool) | `aarch64-darwin`, `x86_64-darwin` | folivora.ai Sparkle appcast |

## Layout

```text
flakes/<name>/
├── flake.nix       # outputs: packages.<system>.{default,<name>}, lib.metadata, lib.currentVersion
├── flake.lock      # this flake's own nixpkgs lock
├── package.nix     # derivation, reads metadata.json
├── metadata.json   # pinned version and hashes, refreshed by update.sh
└── update.sh       # rewrites metadata.json from upstream
```

Flakes don't share code. Copy an existing flake to start a new one, then add it to the matrix in `.github/workflows/update.yml`.

## Consuming a flake

Nix flake references take a `dir` parameter for a flake in a subdirectory:

```nix
{
  inputs = {
    betterbird.url = "github:Heehaaw/nix-flakes?dir=flakes/betterbird";
    bettertouchtool = {
      url = "github:Heehaaw/nix-flakes?dir=flakes/bettertouchtool";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };
}
```

Each input locks its own revision of this repository, so `nix flake update bettertouchtool` updates only BetterTouchTool.

Then use the package:

```nix
environment.systemPackages = [
  inputs.bettertouchtool.packages.${pkgs.stdenv.hostPlatform.system}.default
];
```

From the command line:

```bash
nix build 'github:Heehaaw/nix-flakes?dir=flakes/bettertouchtool'
nix eval 'github:Heehaaw/nix-flakes?dir=flakes/betterbird#lib.currentVersion'
```

## Updates

A daily GitHub Actions workflow runs each flake's `update.sh` one at a time and commits only changed `metadata.json` files.

To update locally:

```bash
bash flakes/<name>/update.sh
nix build ./flakes/<name>
```
