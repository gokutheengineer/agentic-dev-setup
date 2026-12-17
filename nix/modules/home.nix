# Shared user environment (home-manager). Applies to both hosts.
# This owns the BASE packages. The bespoke agentic tools and the
# wezterm/tmux/nvim config symlinks stay with the bash setup.sh layer (run afterwards).
{ pkgs, username, ... }:
let
  # Unwrapped LLVM tools that read Apple's compile commands against the macOS SDK.
  # The wrapped clang-tools look for Nix's headers instead and fail on macOS.
  llvm = pkgs.llvmPackages_21.clang-unwrapped;
  llvmTool = name: pkgs.writeShellScriptBin name ''
    export SDKROOT="''${SDKROOT:-$(/usr/bin/xcrun --show-sdk-path)}"
    exec ${llvm}/bin/${name} "$@"
  '';
in
{
  home.username = username;
  home.homeDirectory = "/Users/${username}";
  # Bump only when home-manager instructs; keep stable otherwise.
  home.stateVersion = "25.05";

  # Base CLI toolchain (the stuff our bash scripts used to brew-install).
  home.packages = with pkgs; [
    tmux
    neovim
    ripgrep
    fd
    fzf
    jq
    gh
    fnm          # node version manager (Pi runs on node 22 via this)
    nodejs_22    # default node >=20 -> satisfies gnhf; Pi still uses fnm's node 22
    starship

    # aether-exchange toolchains (Java comes per project through Gradle; Rust through rustup)
    go
    golangci-lint
    cmake
    (llvmTool "clang-tidy")
    (llvmTool "run-clang-tidy")
    (llvmTool "clang-format")
    (llvmTool "clangd")         # editor language server
    kubectl
    kubernetes-helm
    k3d             # Kubernetes in Docker
    tilt            # rebuild and redeploy on save
    ninja           # fast CMake backend
    k9s             # terminal UI to watch the cluster
  ];

  # Shell and git config stay in the configurations repo (symlinked ~/.zshrc, ~/.gitconfig).
  # Nix only installs packages here.
}
