{ config, pkgs, ... }: {
  home.packages = with pkgs; [
    neovim
    tree-sitter
    gcc
    cargo
    rustc
    bun
    pkgs.kdePackages.qtdeclarative
    nixfmt
    prettierd
    ruff
    stylua
    clang-tools
    jdt-language-server
    jdk
    ripgrep
    fd
    lua-language-server
    librsvg
  ];
  home.sessionVariables.EDITOR = "nvim";
  xdg.configFile."nvim".source =
    config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/nixos-config/dotfiles/nvim";

  # java stuff
  home.file.".local/share/java/java-debug".source =
    "${pkgs.vscode-extensions.vscjava.vscode-java-debug}/share/vscode/extensions/vscjava.vscode-java-debug/server";
  home.file.".local/share/java/java-test".source =
    "${pkgs.vscode-extensions.vscjava.vscode-java-test}/share/vscode/extensions/vscjava.vscode-java-test/server";
  programs.npm.enable = true;

}
