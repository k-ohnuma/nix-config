{
  inputs,
  pkgs,
  system,
  ...
}:
let
  codecommitPkgs = import inputs.nixpkgs-codecommit {
    inherit system;
  };
  treeSitterPkgs = import inputs.nixpkgs-tree-sitter {
    inherit system;
    config.allowUnfree = true;
  };
in
{
  home.packages = with pkgs; [
    # Nix editing and formatting.
    nixd
    nixfmt

    # Core CLI utilities used across repos.
    awscli2
    codecommitPkgs.git-remote-codecommit
    gh
    bat
    curl
    dnsutils
    eza
    fd
    fzf
    httpie
    jq
    just
    nb
    w3m
    pandoc
    ripgrep
    taplo
    tree
    wget
    yamlfmt
    yamllint
    stylua
    yq
    zoxide
    biome
    prettier
    uv
    python3
    nodejs_26
    deno
    treeSitterPkgs.tree-sitter
    ngrok
    ffmpeg
    herdr

    # GNU userland replacements and extended shell tools.
    coreutils
    gawk
    findutils
    gnugrep
    gnused
    gnumake
    parallel
    time

    # Build and task execution tools.
    cargo-make
    cmake
    lua
    luarocks
    ninja
    pkg-config

    # Document and image processing utilities.
    ghostscript
    imagemagick
    tectonic
  ];
}
