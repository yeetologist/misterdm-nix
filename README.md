# misterdm-nix

Nix flake for [Mister Download Manager](https://misterdownloadmanager.com) (`v0.6.1`), built from source with all four Linux binaries (`misterdownloadmanager`, `misterdownloadmanager-cli`, `misterdownloadmanager-nmhost`, `misterdownloadmanager-mcp`), desktop entry, icons, and NixOS runtime wrapping (`ffmpeg`, `yt-dlp`, Wayland/X11/Vulkan libs).

Upstream nixpkgs PR: https://github.com/NixOS/nixpkgs/pull/607250

## Binary cache (Cachix)

Prebuilt binaries for `x86_64-linux` and `aarch64-linux` are built on GitHub Actions and cached at `https://misterdm-nix.cachix.org`.

To use the cache on NixOS (or pass `--accept-flake-config` to `nix run`):

```nix
nix.settings = {
  extra-substituters = [ "https://misterdm-nix.cachix.org" ];
  extra-trusted-public-keys = [
    "misterdm-nix.cachix.org-1:Zo3/6B+Q7El7I98iLMFC0g9iuEranzR9OznuH/9RwB4="
  ];
};
```

## Run directly

```sh
nix run --accept-flake-config github:yeetologist/misterdm-nix
```

## NixOS flake input

```nix
{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    misterdm-nix.url = "github:yeetologist/misterdm-nix";
  };

  outputs = { nixpkgs, misterdm-nix, ... }: {
    nixosConfigurations.host = nixpkgs.lib.nixosSystem {
      modules = [
        ./configuration.nix
        ({ pkgs, ... }: {
          nixpkgs.overlays = [ misterdm-nix.overlays.default ];
          environment.systemPackages = [ pkgs.misterdownloadmanager ];
        })
      ];
    };
  };
}
```

Or without an overlay:

```nix
environment.systemPackages = [
  misterdm-nix.packages.${pkgs.stdenv.hostPlatform.system}.misterdownloadmanager
];
```
