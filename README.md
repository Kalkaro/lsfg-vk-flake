# LSFG-VK for NixOS

An unofficial x86_64 Linux flake for [LSFG-VK](https://lsfg-vk.dev/). It builds the Vulkan layer, Qt 6 configuration UI and CLI from [upstream revision 8619b49](https://git.lsfg-vk.dev/lsfg-vk/commit/?id=8619b495322e65c421e223c17b5393d069a1dae0). This development revision supports 16-bit floating-point buffers and per-game color management. The binaries still report version 2.0.0.

You need your own [Lossless Scaling](https://store.steampowered.com/app/993090/Lossless_Scaling/) installation. The flake fetches the unmodified upstream source at build time. It does not include `lsfg-vk.dll`. Upstream uses [CC BY-NC-ND 4.0](https://git.lsfg-vk.dev/lsfg-vk/tree/LICENSE.txt).

## Install on NixOS

Add the input inside your flake's `inputs` block.

```nix
lsfg-vk = {
  url = "github:Kalkaro/lsfg-vk-flake";
  inputs.nixpkgs.follows = "nixpkgs";
};
```

Pass `inputs` to your NixOS modules using `specialArgs`. Include the package once in your system packages, replacing any previous LSFG-VK package.

```nix
{inputs, pkgs, ...}: {
  environment.systemPackages = [
    inputs.lsfg-vk.packages.${pkgs.stdenv.hostPlatform.system}.default
  ];
}
```

Rebuild NixOS, restart Steam and open `lsfg-vk-ui`. If auto-detection fails, select the DLL from your Lossless Scaling installation. Run `lsfg-vk-cli healthcheck` to check the installation.

## HDR profiles

Choose the color space of the game's Vulkan swapchain. A game can present linear scRGB even when the monitor receives HDR10 over HDMI.

For a game using linear scRGB, set **Color space** to **scRGB** and **Transfer function** to **Linear**. See [scrgb.toml](scrgb.toml) for a 2× example. To use it with existing profiles, copy only the `[[profile]]` block into `~/.config/lsfg-vk/conf.toml` and replace `ExampleGame.exe` with the rendering executable. Use a single matching profile per game. Run `lsfg-vk-cli validate -p` to inspect the parsed settings.

## Build and verify

```sh
nix build github:Kalkaro/lsfg-vk-flake
nix flake check github:Kalkaro/lsfg-vk-flake
```

The install check verifies the UI executable, Vulkan manifest and shared library, then parses the example HDR profile with the packaged CLI. Checking frame generation on a display requires a running game.
