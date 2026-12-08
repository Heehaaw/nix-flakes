{
  description = "Pinned BetterTouchTool flake for Darwin";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";

  outputs = { nixpkgs, ... }:
    let
      metadata = builtins.fromJSON (builtins.readFile ./metadata.json);
      systems = [ "aarch64-darwin" "x86_64-darwin" ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
    in
    {
      lib = {
        metadata = metadata;
        currentVersion = metadata.version;
      };

      packages = forAllSystems (system:
        let
          # This flake evaluates with its own nixpkgs instance, so the consumer's allowUnfree
          # does not reach it. Allow only BetterTouchTool, the paid app this flake exists to ship.
          pkgs = import nixpkgs {
            inherit system;
            config.allowUnfreePredicate = pkg: nixpkgs.lib.getName pkg == "bettertouchtool";
          };
          bettertouchtool = pkgs.callPackage ./package.nix { inherit metadata; };
        in
        {
          inherit bettertouchtool;
          default = bettertouchtool;
        });
    };
}
