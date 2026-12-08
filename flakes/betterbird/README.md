# betterbird

Pinned Betterbird flake for Linux and Darwin.

`metadata.json` stores committed `en-US` Betterbird release metadata for Linux `x86_64`, Windows `x86_64` installer and portable builds, and Darwin `x86_64` and `aarch64`.

The flake exposes installable package outputs for:

- `x86_64-linux`
- `x86_64-darwin`
- `aarch64-darwin`

Windows artifacts remain metadata-only.

## Outputs

- `lib.metadata`
- `lib.currentVersion`
- `lib.availableVersions`
- `packages.<system>.default`
- `packages.<system>.betterbird`

## Downstream Usage

```nix
{
  inputs.betterbird.url = "github:Heehaaw/nix-flakes?dir=flakes/betterbird";
}
```

Then consume:

```nix
betterbird.packages.${pkgs.stdenv.hostPlatform.system}.default
```

If you need the pinned metadata directly, use `betterbird.lib.metadata`.

To output the tracked Betterbird versions:

```bash
nix eval --json ./flakes/betterbird#lib.availableVersions
```

## Refreshing Metadata

`update.sh` updates `metadata.json` when Betterbird publishes a new `en-US` release for the tracked Linux, Windows, or Darwin artifacts, and refreshes the list of versions available in the current and previous release lines.
