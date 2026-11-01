# AGENTS.md

This repo is a personal **flake-based NixOS configuration** for the host `nixos`
(user `ignatirabo`). It uses Home Manager integrated through the flake. The
primary use cases are **installing/removing packages** and **fixing bugs in the
system or config**.

## Layout

| File | Purpose |
|------|---------|
| `flake.nix` | Inputs, the custom `cline` package, and `nixosConfigurations.nixos`. Wires in Home Manager and passes `zen-browser` + `cline-pkg` as special args. |
| `configuration.nix` | System-wide config: bootloader, kernel, networking, KDE Plasma 6, NVIDIA Prime offload, users, system packages. |
| `hardware-configuration.nix` | Machine-generated hardware config. **Do not hand-edit** unless the user explicitly asks. |
| `home.nix` | User-level config (Home Manager): user packages, kitty, opencode, xdg mime apps, imports `nvim.nix`. |
| `nvim.nix` | LazyVim/Neovim declarative config + tool packages. |
| `flake.lock` | Pinned input revisions. Committed to git. |

## Golden rules

1. **Everything is declarative.** Never install packages via `nix-env`, `npm -g`,
   `pip install`, etc. Add them to the right `.nix` file and rebuild.
2. **Never run `nixos-rebuild` without being asked.** Rebuilding switches the
   live system. Prefer `nixos-rebuild build` / `nix flake check` to validate, and
   let the user decide when to switch (or ask before switching).
3. **Do not edit `hardware-configuration.nix`** unless explicitly requested.
4. **Keep `system.stateVersion` and `home.stateVersion` at `26.05`.** Never bump
   them; they are not version numbers to track.
5. **Preserve the flake structure.** New flake inputs must be added to
   `inputs` in `flake.nix` and threaded through to the modules that need them
   (system modules directly, Home Manager modules via `home-manager.extraSpecialArgs`).
6. **No comments unless requested** when editing Nix code, matching the existing
   style of the repo.

## Installing packages

Decide the scope first:

- **User tools / GUI apps / CLIs** → `home.nix` → `home.packages`.
- **System-wide services or tools, drivers, filesystem/networking utilities** →
  `configuration.nix` → `environment.systemPackages`.
- **Editor tooling for LazyVim** → `nvim.nix` → `home.packages`.

After editing, validate (does not touch the running system):

```bash
nix flake check                       # optional but useful
sudo nixos-rebuild build --flake .#nixos
```

Then, only when the user wants it applied:

```bash
sudo nixos-rebuild switch --flake .#nixos
```

To preview or test a config without making it the boot default:

```bash
sudo nixos-rebuild test --flake .#nixos     # activate until next rebuild/reboot
```

Notes:
- `nixpkgs.config.allowUnfree = true` is already set, so unfree packages work.
- The flake input is **`nixos-unstable`**; package names/options can drift. If an
  option is rejected, check `man configuration.nix` or
  <https://search.nixos.org/options> for the current name.
- Prefer upstream NixOS/Home Manager options (`programs.*`, `services.*`) over
  raw `environment.systemPackages` / `home.packages` when one exists.

## Fixing bugs

1. Reproduce/read the actual error from the build or the running system before
   changing anything (`journalctl -b`, `systemctl status <unit>`, build log).
2. Identify whether the fault is in system config (`configuration.nix`) or user
   config (`home.nix` / `nvim.nix`).
3. Make the **minimal** change. Avoid opportunistic refactors.
4. Validate with `nixos-rebuild build` before proposing a switch.
5. If a build fails, read the full error; the first error is usually the real one.
   For hash mismatches, see below.

### Custom `cline` package

`cline-pkg` in `flake.nix` downloads a fixed npm tarball and pins a `hash`.
When bumping `version`, the hash is expected to change. Get the new hash from the
build error (`got: sha256-...`) or with:

```bash
nix-prefetch-url --unpack "https://registry.npmjs.org/@cline/cli-linux-x64/-/cli-linux-x64-<version>.tgz"
```

Never invent a hash.

### KDE launcher missing installed apps

Symptom: a package installed via `home.packages` runs fine from the terminal
(e.g. `chromium`, `telegram-desktop`) but is absent from the KDE app launcher,
even though its `.desktop` file exists in
`/etc/profiles/per-user/ignatirabo/share/applications/` and that path is in
`XDG_DATA_DIRS`.

Cause: Plasma's cached application database (`ksycoca`) is stale. Its file
watcher does not reliably notice the atomically-replaced Home Manager profile
symlink, so newly added/changed `.desktop` files are not picked up.

Fix (user-level cache; no rebuild/switch needed):

```bash
kbuildsycoca6 --noincremental
```

Then confirm the entry is registered:

```bash
kbuildsycoca6 --menutest | grep -iE 'chromium|telegram'
```

If it still doesn't show, restart the shell (`kquitapp6 plasmashell && kstart
plasmashell`) or log out/in.

## Updating dependencies

```bash
nix flake update                     # update all inputs + flake.lock
nix flake update nixpkgs             # update a single input
```

`flake.lock` changes should be committed alongside config changes, but only once
the user has confirmed the updated system works. When the user asks to commit,
include `flake.lock` without asking again (see Git below).

## Git

- Repo is a git repo on branch `main`.
- **Only commit when explicitly asked.** Do not run `git commit`, `git push`, or
  amend on your own.
- Keep commits scoped to the change requested and match the existing short
  imperative commit style (e.g. "Add kitty config").

## Verification checklist

Before reporting a task done:

- [ ] Edited the correct file for the scope (system vs home).
- [ ] `sudo nixos-rebuild build --flake .#nixos` succeeds (or errors are explained).
- [ ] `flake.lock` only changed if an update was intended.
- [ ] No secrets/keys added to the repo.
- [ ] User was told whether the change is live or needs a `switch`.
