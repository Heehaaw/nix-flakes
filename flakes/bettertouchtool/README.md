# bettertouchtool

Pinned BetterTouchTool flake for Darwin. The package is the vendor's signed, notarized universal `BetterTouchTool.app`, unpacked from the release zip without modification.

## Outputs

- `lib.metadata`
- `lib.currentVersion`
- `packages.aarch64-darwin.default`, `packages.x86_64-darwin.default`
- `packages.<system>.bettertouchtool`

BetterTouchTool is paid software (`lib.licenses.unfree`). The flake allows that one package in its own nixpkgs instance, so consumers don't need `allowUnfree`.

## Downstream Usage

```nix
{
  inputs.bettertouchtool = {
    url = "github:Heehaaw/nix-flakes?dir=flakes/bettertouchtool";
    inputs.nixpkgs.follows = "nixpkgs";
  };
}
```

```nix
environment.systemPackages = [
  bettertouchtool.packages.${pkgs.stdenv.hostPlatform.system}.default
];
```

nix-darwin copies the bundle to `/Applications/Nix Apps/BetterTouchTool.app` and makes it read-only. BTT's built-in updater can't replace it there, so turn off its update checks and let the flake input own the version:

```nix
system.defaults.CustomUserPreferences."com.hegenberg.BetterTouchTool" = {
  SUEnableAutomaticChecks = false;
  SUAutomaticallyUpdate = false;
};
```

## Permissions

BTT warns that deleting and reinstalling its bundle (as `brew upgrade` does) can silently invalidate privacy grants such as Device Control and Data Access. A version bump here doesn't delete the bundle: nix-darwin's rsync rewrites changed files in place at the same path, with the same Developer ID signature. That should be gentler, but it's untested against BTT's warning. Expect to re-grant permissions once when moving from another install location to `/Applications/Nix Apps`. If BTT stops reacting to input after a bump, quit it, remove and re-add it under System Settings → Privacy & Security, then start it again.

## Refreshing Metadata

`update.sh` reads `https://updates.folivora.ai/appcast.xml`, the feed the app's own updater uses. It can lag `appcast_manual.xml`, the newest manual download that Homebrew tracks; that lag is the vendor's auto-update rollout. The appcast has no sha256, so the script downloads the zip to hash it.

Release zips are fetched from `folivora.ai/releases`, which keeps past builds, with `bttreleases.llo.ai` as a mirror.
