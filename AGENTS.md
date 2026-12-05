# Repository instructions

See [DEVELOPMENT.md](DEVELOPMENT.md) for repository layout, package and model manifest conventions, commit message style, and verification commands.

## Invariants

- Keep `README.md` consumer-facing; put contributor layout, manifest schema, and maintenance notes in `DEVELOPMENT.md`.
- Keep `pkgs/<name>/package.nix` and `pkgs/<name>/module.nix` as the exact auto-discovered entrypoints; do not hardcode individual packages or modules in `flake.nix`.
- Export `nixosModules` as file paths (`entryFiles "module.nix"`), not `import`ed functions, so NixOS module deduplication and error locations remain intact.
- In `flake.nix`, evaluate `overlays.default` packages with `final.callPackage` and merge models into `prev.models or { }`; evaluate `packages.*` via `lib.makeScope pkgs.newScope` filtered with `builtins.intersectAttrs` so sibling packages can depend on each other without leaking scope helpers.
- In `models/default.nix`, keep GGUF outputs as single files and safetensors checkpoints as `linkFarm` directories; pin all Hugging Face sources in `models/manifest/*.json` by full commit `rev` and SRI `sha256-...` hash.

## Verification

Run `nix flake check --no-build --all-systems` after editing Nix files or `models/manifest/*.json` (`checks.<system>.models` verifies `overlays.default` and all model manifests without downloading weights).
