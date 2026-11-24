# cspd

Clean-room JavaScript client for the browser KVM viewer of AMI MegaRAC-family
BMCs (ASPEED VQ + JPEG + RC4 codec), replacing the flaky bundled H5Viewer.
Pre-alpha: only the codec (`client/codec/`) exists so far.

Deployed through [nixbmc-corbet-ch](https://forge.corbet.ch/corbet-nix/nixbmc-corbet-ch),
which owns the NixOS/Arch modules and consumes this repo as a flake input.

History of `client/codec` was extracted from nixbmc-corbet-ch.

Licence: MIT OR Apache-2.0 (see `LICENSE-MIT`, `LICENSE-APACHE`).

```
nix flake check   # imports every codec module under node
nix build         # packages the codec
```
