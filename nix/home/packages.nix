# home-manager profile. Per Architecture — ONLY `home.packages` (packages),
# no `programs.*`, so Nix never generates configs and never fights dotter.
{ pkgs, inputs, ... }:
{
  home.packages = [
    pkgs.git
    pkgs.vim

    # Neovim + what LazyVim needs around it. The config itself lives in
    # shared/nvim/ and is owned by dotter (no programs.neovim, per Architecture).
    #
    # 0.12.4 from stable is enough: LazyVim refuses to start below 0.11.2.
    pkgs.neovim
    # nvim-treesitter is on its `main` branch in current LazyVim, which COMPILES
    # parsers on :TSUpdate instead of shipping them — hence a C compiler and the
    # tree-sitter CLI. Without these, highlighting silently stays off.
    pkgs.gcc
    pkgs.tree-sitter
    # GNU make. gcc above does NOT bring it in — nixpkgs keeps the compiler and
    # the build tooling as separate packages, so `make` was absent from PATH while
    # cc was there. Needed by anything that builds from source outside Nix. Only
    # named for this OS: macOS ships it with the Xcode command line tools, and the
    # Windows set has no equivalent toolchain at all.
    pkgs.gnumake
    # Pickers and the grep/files sources behind <leader><space> and <leader>sg.
    pkgs.ripgrep
    pkgs.fd
    # The Brewfile and windows/packages.ps1 both carry fzf as part of the shared
    # CLI set; this was the one OS missing it.
    pkgs.fzf

    # Shell: zsh itself comes from programs.zsh in modules/base.nix (it has to,
    # to land in /etc/shells); these are the pieces ~/.zshrc looks for. They are
    # plain data — scripts under share/ — so Nix only installs them and
    # shared/zshrc decides whether and in what order to source them.
    #
    # starship: the prompt, shared with bash here and with PowerShell on Windows
    # through one ~/.config/starship.toml.
    pkgs.starship
    # Inline grey completion from history (the headline fish feature).
    pkgs.zsh-autosuggestions
    # Red/green command-line coloring as you type. shared/zshrc sources it last,
    # which upstream requires.
    pkgs.zsh-syntax-highlighting
    # fzf picker instead of zsh's completion menu. Uses the fzf above.
    pkgs.zsh-fzf-tab
    # Extra completions for tools that ship none. Adds to fpath only, hence the
    # compinit ordering in shared/zshrc and enableGlobalCompInit = false.
    pkgs.zsh-completions
    # <leader>gg opens this.
    pkgs.lazygit
    # GitHub CLI — PRs/issues/releases from the terminal, and the auth it stores
    # doubles as the git credential helper for HTTPS remotes (`gh auth login`,
    # then `gh auth setup-git`).
    pkgs.gh

    # Language servers, formatters and linters. These come from Nix rather than
    # mason.nvim, which is disabled on NixOS — it downloads FHS binaries that
    # cannot exec here. See shared/nvim/lua/plugins/nixos.lua for the gate.
    #
    # lua-language-server + stylua: LazyVim core (it configures lua_ls itself).
    pkgs.lua-language-server
    pkgs.stylua
    # shfmt: LazyVim core formats shell with it (relevant — shared/bashrc).
    pkgs.shfmt
    # nil + nixfmt + statix: the lang.nix extra, imported in config/lazy.lua.
    # That extra asks for nil_ls, not nixd; the package is `nil`. And nixfmt is
    # the RFC-style formatter now — nixfmt-rfc-style is an alias for it in 26.05
    # and warns on evaluation.
    pkgs.nil
    pkgs.nixfmt
    pkgs.statix

    # Zed — the GUI editor, alongside Neovim rather than instead of it.
    #
    # The FHS-wrapped variant, not plain `pkgs.zed-editor`, and that is the whole
    # point of the line: Zed downloads prebuilt language servers itself at runtime
    # (rust-analyzer and friends), and on NixOS those ELFs find no dynamic loader.
    # nixpkgs ships this wrapper for exactly that case — its own description says
    # it "should allow for easy usage of extensions without nix-specific
    # modifications". Plain zed-editor starts fine but breaks on the first
    # downloaded server. Same problem mason.nvim has, different fix: Neovim can be
    # fed servers from Nix, Zed insists on fetching its own.
    #
    # The command is `zeditor`, NOT `zed`. The upstream .desktop entry calls a bare
    # `zeditor` (not an absolute store path), so the launcher resolves it to this
    # wrapper and there is no reason to install both variants.
    #
    # Auto-updates are disabled by the package itself (it sets
    # ZED_UPDATE_EXPLANATION); version bumps come from `nix flake update`. Stable
    # 26.05 has 1.25.3 while the locked unstable has 1.25.2 — older — so the
    # unstable overlay buys nothing here. Homebrew and winget both carry 1.28.1,
    # so unlike Zen the three OSes are NOT in step on this one; nixpkgs lags.
    (pkgs.zed-editor.fhsWithPackages (_: [ ]))

    # No shell package here on purpose. The desktop shell is DMS, and its
    # home-manager module installs the package itself along with its services —
    # see programs.dank-material-shell in modules/home.nix.

    # Standard GTK file manager.
    pkgs.nautilus

    # dotter — owns all dotfiles per the README. Replaced chezmoi, whose source
    # layout had to encode every target path in the filename (dot_config/...) and
    # could not be configured otherwise; see .dotter/global.toml for the mapping.
    pkgs.dotter

    # X11 apps under niri. niri 25.08 spawns this from PATH by itself
    # (log showed "error spawning xwayland-satellite, disabling integration").
    pkgs.xwayland-satellite

    # Real cursor theme — config.kdl referenced a non-existent "default".
    pkgs.adwaita-icon-theme

    # KVM: Synergy-1-protocol client with a uinput backend — the only Linux client
    # that injects below Wayland, so niri's own keybinds work from remote input.
    # Pairs with Deskflow (or Synergy 1) as the server; Synergy 3 speaks only to
    # Synergy 3 and cannot be used here.
    pkgs.waynergy

    # waynergy shells out to wl-copy/wl-paste for clipboard sync; without it it
    # logs "wl-clipboard not found, no clipboard synchronization support".
    pkgs.wl-clipboard

    # Claude Code — from stable 26.05 (unfree, allowed via allowUnfreePredicate).
    pkgs.claude-code

    # Needed on PATH by local tooling kept outside this repo: jq by engram's setup
    # command, python3 by a hook that parses JSON payloads (without it the fallback
    # greps the whole blob and over-matches).
    pkgs.python3
    pkgs.jq

    # engram — MCP memory server over SQLite. Pinned release tarball, not in nixpkgs;
    # see ../pkgs/engram.nix.
    (pkgs.callPackage ../pkgs/engram.nix { })

    # Zen browser — "beta" is Zen's public release channel (NOT a pre-release; twilight is the
    # nightly). Package only (no programs.*), so dotter keeps owning the config.
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.beta

    # Google Chrome — the stable channel (nixpkgs has no beta/dev attribute for
    # it; `google-chrome` IS stable, 151.0.7922.71 in the locked 26.05). Unfree,
    # so it also needs an entry in allowUnfreePredicate (modules/gpu-nvidia.nix).
    # Second browser alongside Zen, not a replacement. Package only (no
    # programs.*), same as every other entry here.
    pkgs.google-chrome

    # Messengers. Discord is the official client (unfree — listed in
    # allowUnfreePredicate, modules/gpu-nvidia.nix). Since Jan 2025 it screen
    # shares on Wayland, audio included, via xdg-desktop-portal + PipeWire —
    # both already provided here by the niri module (xdg-desktop-portal-gnome),
    # so no vesktop needed. Telegram is the official Qt client.
    #
    # Native Wayland instead of the default X11/xwayland-satellite path — that
    # extra copy is a known source of janky stream playback under niri.
    # WebRTCPipeWireCapturer makes the Chromium capturer go through the portal
    # in native-Wayland mode (default-on in recent Chromium; pinned here since
    # Discord's bundled Electron version is not verified). Decode stays
    # software either way: Discord's Electron does not do NVDEC/VAAPI on
    # NVIDIA.
    (pkgs.discord.override {
      commandLineArgs = "--ozone-platform-hint=auto --enable-features=WaylandWindowDecorations,WebRTCPipeWireCapturer";
    })
    pkgs.telegram-desktop

    # WhatsApp has NO official Linux client (Windows/macOS/web only), so this
    # is a wrapper around WhatsApp Web. zapzap is what stable 26.05 carries —
    # whatsapp-for-linux/wasistlos is not in this release.
    pkgs.zapzap
  ];
}
