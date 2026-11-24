# SPDX-License-Identifier: MIT OR Apache-2.0
{
  description = "cspd: clean-room browser-native KVM viewer client for AMI MegaRAC-family BMCs (ASPEED VQ+JPEG+RC4 codec). Pre-alpha; deployed through nixbmc.";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs =
    { self, nixpkgs }:
    let
      lib = nixpkgs.lib;
      systems = [
        "x86_64-linux"
        "aarch64-linux"
      ];
      forAll = f: lib.genAttrs systems (s: f s nixpkgs.legacyPackages.${s});
      # Only the codec sources: docs and CI edits do not rebuild the package.
      src = lib.fileset.toSource {
        root = ./.;
        fileset = lib.fileset.unions [
          ./client/codec
          ./LICENSE-APACHE
          ./LICENSE-MIT
        ];
      };
    in
    {
      packages = forAll (
        _: pkgs: rec {
          cspd-codec = pkgs.runCommand "cspd-codec" { } ''
            mkdir -p $out/share/cspd $out/share/licenses/cspd
            cp -r ${src}/client/codec $out/share/cspd/codec
            cp ${src}/LICENSE-* $out/share/licenses/cspd/
          '';
          default = cspd-codec;
        }
      );

      checks = forAll (
        system: pkgs: {
          # Every ES module must parse and import cleanly under node.
          codec-imports =
            pkgs.runCommand "cspd-codec-imports" { nativeBuildInputs = [ pkgs.nodejs ]; }
              ''
                for f in ${self.packages.${system}.cspd-codec}/share/cspd/codec/*.js; do
                  node --input-type=module -e "await import('$f')"
                done
                touch $out
              '';
        }
      );
    };
}
