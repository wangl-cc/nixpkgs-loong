# Development

## Layout

- `pkgs/<name>/package.nix` — auto-discovered packages, exposed via `overlays.default` (`pkgs.<name>`) and `packages.<system>.<name>` (filtered by `meta.platforms`).
- `pkgs/<name>/module.nix` — optional NixOS modules, auto-discovered and exported as paths via `nixosModules.<name>`.
- `models/manifest/<family>.json` — pinned Hugging Face model manifests, auto-discovered by `models/default.nix` and exposed via `overlays.default` as `pkgs.models.<family>`.

## Adding a package

Create `pkgs/<name>/package.nix` as a `callPackage`-style function. `flake.nix` discovers directories under `pkgs/` automatically and ignores files that are not named `package.nix` or `module.nix`.

If the package also ships a NixOS module, add `pkgs/<name>/module.nix`. Resolve the package with a fallback such as `pkgs.<name> or (pkgs.callPackage ./package.nix { })` so the module works even when `overlays.default` is not enabled.

`packages` is generated across `lib.systems.flakeExposed` and filtered per system with `lib.meta.availableOn`, so set `meta.platforms` accurately on platform-specific packages.

## Adding or updating models

Create or edit `models/manifest/<family>.json`. The filename (without `.json`) becomes the attribute name under `pkgs.models.<family>`.

Each top-level key is a model size (for example, `"1.8b"`, `"7b"`, `"30b-a3b"`), containing optional `gguf` and `safetensors` sections:

- `gguf`: a list of `{ repo, rev, files }` objects. Each file is fetched as a standalone derivation (suitable for passing directly to `llama-server -m`). Its attribute name is derived from the last `-`-delimited segment before `.gguf`, lowercased (for example, `Hy-MT3-7B-Q4_K_M.gguf` becomes `q4_k_m`).
- `safetensors`: an attribute set of variant names (for example, `bf16`, `fp8`) to `{ repo, rev, files }` objects. Each variant is assembled as a `linkFarm` directory containing its weights, config, and tokenizer.

Pin every source to a full Git commit `rev` and every file to an SRI `sha256-...` hash.

## Verification

Check all flake outputs (including `checks.<system>.models`, which evaluates `overlays.default` and all model manifests without downloading weights):

```sh
nix flake check --no-build --all-systems
nix flake show --all-systems
```

On the current system, `nix flake check` also runs the lightweight `models` check directly.

## CI and binary cache

- `.github/workflows/ci.yml` runs `nix flake check --no-build --all-systems` and builds `.#checks.x86_64-linux.models` on `ubuntu-latest` (`check` job), then with `needs: check` builds `packages.<system>.*` on `ubuntu-latest` (`x86_64-linux`) and `macos-latest` (`aarch64-darwin`) in the `build` matrix job, skipping `models/` weights. On non-PR runs (`main` pushes or `workflow_dispatch`), it explicitly pushes built package outputs to `nixpkgs-loong.cachix.org` via `cachix push` using `CACHIX_AUTH_TOKEN` (with `cachix-action` set to `skipPush: true` for pull-only setup).
- `.github/workflows/update-flake-lock.yml` runs `nix flake update` weekly (`cron: "0 3 * * 1"`) or on manual dispatch, opens or updates a PR from `chore/update-flake-lock`, and enables auto-merge (`--squash`). It requires `AUTO_UPDATE_TOKEN` (a fine-grained PAT on this repository with `Contents: Read & write` and `Pull requests: Read & write`) so created PRs trigger `ci.yml` and merges trigger cache pushes.
- Repository settings required on GitHub: enable **Allow auto-merge** under **Settings → General**, and require the `check`, `build (ubuntu-latest, x86_64-linux)`, and `build (macos-latest, aarch64-darwin)` status checks on `main`.

## Commit messages

Use nixpkgs-style `<component>: <summary>` subjects rather than Conventional Commits (`feat:`, `refactor:`, `chore:`), naming the package, model family, or area being changed (for example, `rgbctl: 0.2.0 -> 0.3.0`, `hy-mt3: add q6_k quant`, `flake: auto-discover packages`, `models: support optional formats`, `docs: split maintainer guide out of README`).
