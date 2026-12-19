{ config, pkgs, ... }:
let
  inherit (pkgs.vscode-utils) extensionFromVscodeMarketplace;

  mkExt =
    publisher: name: version: hash:
    extensionFromVscodeMarketplace {
      inherit
        publisher
        name
        version
        hash
        ;
    };

  extDir = ext: "${ext}/share/vscode/extensions/${ext.vscodeExtUniqueId}";

  # --- STM32Cube for VS Code (pinned to the versions used on Fedora) ---
  stCore = extensionFromVscodeMarketplace {
    publisher = "stmicroelectronics";
    name = "stm32cube-ide-core";
    version = "1.5.0";
    arch = "linux-x64";
    hash = "sha256-cVyaImNSlJLvWp1PJvnKMUKchNrdYl24r0m/QIhy2KQ=";
  };
  stBuildCmake = extensionFromVscodeMarketplace {
    publisher = "stmicroelectronics";
    name = "stm32cube-ide-build-cmake";
    version = "1.47.0";
    arch = "linux-x64";
    hash = "sha256-3PeM7dBIWlKoL/+nfrL/iQm0k6/2dMac605K2iihRZc=";
  };

  st = mkExt "stmicroelectronics";
  stm32Extensions = [
    stCore
    stBuildCmake
    (st "stm32-vscode-extension" "3.11.0" "sha256-GNhX9uclUcutozlx68OtlQpKseT00998Rl07ct3KMdA=")
    (st "stm32cube-ide-build-analyzer" "1.5.0" "sha256-13spEaqQXMJ7Is7W79svIKrsmA2HLsfwYeZLoWBh/5k=")
    (st "stm32cube-ide-bundles-manager" "1.5.1" "sha256-hrX9wNkyUaC8IpY35NKs6NEePD/qesdD+i+9at6v5KA=")
    (st "stm32cube-ide-clangd" "1.1.0" "sha256-1tyzWWjf91DxzkaDzqRJv0PPIdboGtBHtqgn7gnDCHM=")
    (st "stm32cube-ide-debug-core" "1.5.1" "sha256-jNZ5cFUg+JKWEWw8XITqCLvxiuhz3CIBoynUkPeWfAg=")
    (st "stm32cube-ide-debug-generic-gdbserver" "1.5.1"
      "sha256-5U8U9x7/cD8e8aTb8dmliQYr2JT8V+Zwc6tlsINIwoc="
    )
    (st "stm32cube-ide-debug-jlink-gdbserver" "1.5.1"
      "sha256-hDg9Zf09oonQfCqYbN3Rdn99eucts8qtIHa6quJGvDA="
    )
    (st "stm32cube-ide-debug-stlink-gdbserver" "1.5.1"
      "sha256-C6Mqd6WWhsnpcZ/Xg5KaXwOWM65+khtDzaFIPvh5g/g="
    )
    (st "stm32cube-ide-project-manager" "1.5.1" "sha256-t22CBgkkgeR75BEblGwdHYKLrWm62gBmk+8hHxkAXNA=")
    (st "stm32cube-ide-registers" "1.5.0" "sha256-xyz8+0DqNZ134EoK7Q3XIckLbw76oLmqt9WzsH5UGDo=")
    (st "stm32cube-ide-rtos" "1.5.0" "sha256-7aca1ksaqKb3OP2xWppvip2PujIkhghiAoPY8vZbLPQ=")
    (mkExt "eclipse-cdt" "serial-monitor" "2.0.0" "sha256-CyYTZ0Xek26r/0TBMmdFCSjLo/bnBIrK4EvX2LtyBW4=")
    (mkExt "eclipse-cdt" "memory-inspector" "1.3.0"
      "sha256-F7Fq4lvuVosfYa2bLWRZTpkYvekaLnCaye4jrWamLi4="
    )
    pkgs.vscode-extensions.ms-vscode.cmake-tools
  ];
in
{
  programs.vscodium = {
    enable = true;

    # Keep ~/.vscode-oss/extensions Nix-managed so marketplace auto-updates
    # can't shadow the pinned ST extensions (whose store paths are baked into
    # cmake.environment.PATH below).
    mutableExtensionsDir = false;

    # Run VSCodium in an FHS env so the prebuilt binaries shipped in the ST
    # extensions and downloaded into ~/.local/share/stm32cube/bundles
    # (arm-none-eabi gcc/gdb, cube-cmake, ST-Link gdbserver, clangd, ...) work.
    package = pkgs.vscodium.fhsWithPackages (
      ps: with ps; [
        libusb1
        systemdLibs # libudev
        openssl
        zlib
        zstd
        brotli
        glib
        krb5
        pcsclite
        alsa-lib
        freetype
        fontconfig
        libx11
        libxext
        libxi
        libxrender
        libxtst
        libxcb
        ncurses
      ]
    );

    profiles.default = {
      extensions = stm32Extensions ++ [
        pkgs.vscode-extensions.vscodevim.vim
        pkgs.vscode-extensions.github.github-vscode-theme
        (mkExt "gustavoinacio" "oled-neon-theme" "0.0.9"
          "sha256-Jjl4GBidxhd95uCb4iBcnNGXBxAG21rNB7JdZpd0phY="
        )
      ];

      userSettings = {
        "workbench.colorTheme" = "Oled Neon Theme Black";
        "editor.minimap.enabled" = false;
        "terminal.integrated.enableImages" = true;
        "debug.allowBreakpointsEverywhere" = true;
        "vim.useSystemClipboard" = true;
        "extensions.autoUpdate" = "off";
        "extensions.autoCheckUpdates" = false;

        "[c]" = {
          "editor.formatOnSave" = true;
        };

        # STM32
        "stm32cube-ide-clangd.enableFormatting" = true;
        "stm32cube-ide-core.configuration.productSTM32CubeMX.executablePath" =
          "${pkgs.stm32cubemx}/bin/stm32cubemx";
        "cmake.environment" = {
          "PATH" =
            "${extDir stBuildCmake}/resources/cube-cmake/linux/x86_64:"
            # core resolves its location through the ~/.vscode-oss symlink, not
            # the store path, so this must match that exactly or it rewrites it.
            + "${config.home.homeDirectory}/.vscode-oss/extensions/${stCore.vscodeExtUniqueId}"
            + "/resources/binaries/linux/x86_64:\${env.PATH}";
        };
      };
    };
  };

  # Use the Microsoft marketplace (like on Fedora) so ST extensions can be
  # browsed/installed from inside VSCodium.
  xdg.configFile."VSCodium/product.json".text = builtins.toJSON {
    extensionsGallery = {
      serviceUrl = "https://marketplace.visualstudio.com/_apis/public/gallery";
      itemUrl = "https://marketplace.visualstudio.com/items";
      cacheUrl = "https://vscode.blob.core.windows.net/gallery/index";
      controlUrl = "";
    };
  };

  home.packages = [ pkgs.stm32cubemx ];
}
