{
  lib,
  stdenv,
  fetchzip,
  cmake,
  qt6,
  vulkan-loader,
}: let
  rev = "8619b495322e65c421e223c17b5393d069a1dae0";
in
  stdenv.mkDerivation {
    pname = "lsfg-vk";
    version = "2.0.0-unstable-${builtins.substring 0 7 rev}";
    src = fetchzip {
      url = "https://git.lsfg-vk.dev/lsfg-vk/snapshot/lsfg-vk-${rev}.tar.xz";
      hash = "sha256-tigYzcegg+trgDEeOCXqDsIlyAC1Y6C+bh/+GDBO1HY=";
    };
    nativeBuildInputs = [cmake qt6.wrapQtAppsHook];
    buildInputs = [qt6.qtdeclarative qt6.qtwayland vulkan-loader];
    cmakeFlags = [
      "-DLSFGVK_BUILD_UI=ON"
      "-DLSFGVK_MANAGED=ON"
      "-DCMAKE_DISABLE_FIND_PACKAGE_Git=ON"
    ];
    preConfigure = ''
      cmakeFlagsArray+=("-DLSFGVK_LAYER_LIBRARY_PATH=$out/lib/liblsfg-vk-layer.so")
    '';
    env.NIX_LDFLAGS = "-rpath ${lib.getLib vulkan-loader}/lib";

    doInstallCheck = true;
    installCheckPhase = ''
      runHook preInstallCheck
      test -x "$out/bin/lsfg-vk-ui"
      test -s "$out/lib/liblsfg-vk-layer.so"
      grep -F "$out/lib/liblsfg-vk-layer.so" "$out/share/vulkan/implicit_layer.d/VkLayer_LSFGVK_frame_generation.json"
      "$out/bin/lsfg-vk-cli" validate -c ${./scrgb.toml} -p > profile.txt 2>&1
      grep -F "Color space: scrgb" profile.txt
      grep -F "Transfer function: linear" profile.txt
      grep -F "Multiplier: 2" profile.txt
      runHook postInstallCheck
    '';

    meta = {
      description = "Lossless Scaling Vulkan frame generation with HDR support, Qt UI and CLI";
      homepage = "https://lsfg-vk.dev";
      license = lib.licenses.cc-by-nc-nd-40;
      platforms = ["x86_64-linux"];
      mainProgram = "lsfg-vk-ui";
    };
  }
