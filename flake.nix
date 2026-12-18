{
  description = "LSFG-VK with HDR color management, Qt UI and CLI for x86_64 Linux";

  inputs.nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

  outputs = {nixpkgs, ...}: let
    system = "x86_64-linux";
    pkgs = import nixpkgs {
      inherit system;
      config.allowUnfreePredicate = pkg: nixpkgs.lib.getName pkg == "lsfg-vk";
    };
    package = pkgs.callPackage ./package.nix {};
  in {
    packages.${system} = {
      default = package;
      lsfg-vk = package;
    };
    checks.${system}.package = package;
  };
}
