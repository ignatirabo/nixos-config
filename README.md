# nixos-config

My personal [NixOS](https://nixos.org) configuration, which also includes a flake package for the [Cline CLI](https://cline.bot) — an AI coding agent for your terminal.

## Install Cline CLI

If you just want the Cline CLI, use the flake:

```bash
# Run directly (no install)
nix run github:ignatirabo/nixos-config#cline

# Or try it in a temporary shell
nix shell github:ignatirabo/nixos-config#cline
```

### Add it to your own NixOS flake

```nix
{
  inputs = {
    cline.url = "github:ignatirabo/nixos-config";
  };

  outputs = { nixpkgs, cline, ... }: {
    nixosConfigurations.your-host = nixpkgs.lib.nixosSystem {
      modules = [
        {
          environment.systemPackages = [
            cline.packages.x86_64-linux.cline
          ];
        }
      ];
    };
  };
}
```

### Add it with home-manager

```nix
{
  home.packages = [
    (builtins.getFlake "github:ignatirabo/nixos-config").packages.x86_64-linux.cline
  ];
}
```

> **Note:** The package is currently built for `x86_64-linux`.

## My setup

- **OS:** NixOS 26.11 (Zokor)
- **DE:** KDE Plasma 6
- **Shell:** Kitty + Zsh + Oh My Zsh
- **GPU:** NVIDIA (Prime offload with Intel iGPU)
