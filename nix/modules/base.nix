# Reusable system base — shared by all NixOS hosts/roles.
{
  config,
  lib,
  pkgs,
  ...
}:
{
  nixpkgs.hostPlatform = "x86_64-linux";

  # Default machine name. Overridden by the generated hosts/<role>/machine.nix
  # (written by the installer) — renaming a machine is a one-line change.
  networking.hostName = lib.mkDefault "nixos";

  # Locale and time
  time.timeZone = "Europe/Kyiv";
  i18n.defaultLocale = "en_US.UTF-8";

  # Networking
  networking.networkmanager.enable = true;

  # Primary user. Name comes from config.my.username (set by the installer's user.nix).
  # The password hash is written by the installer to a file on the installed system,
  # never committed to this repo.
  users.users.${config.my.username} = {
    isNormalUser = true;
    # Display name (GECOS) shown by the greeter. Empty -> the login name is shown.
    description = config.my.fullName;
    extraGroups = [
      "wheel"
      "networkmanager"
      # waynergy's uinput backend needs to open /dev/uinput. See hardware.uinput below.
      "uinput"
    ];
    hashedPasswordFile = "/etc/secrets/user-password";
    # Login shell. Requires programs.zsh.enable below — without it zsh is not in
    # /etc/shells and the account would be left with a shell the system does not
    # consider valid.
    shell = pkgs.zsh;
  };

  # zsh as the interactive shell. This is a SYSTEM-level programs.* and the one
  # exception to the "no programs.*, dotter owns configs" rule in Architecture —
  # it is what puts zsh in /etc/shells and generates the /etc/zshrc that sets up
  # the nix profile paths. It writes nothing into ~, so dotter keeps owning
  # ~/.zshrc. The home-manager programs.zsh, which WOULD generate ~/.zshrc, stays
  # unused.
  programs.zsh = {
    enable = true;
    # Off because shared/zshrc extends fpath (zsh-completions) and must run
    # compinit itself afterwards; the generated /etc/zshrc runs compinit before
    # ~/.zshrc is read, so those completions would never be picked up — and
    # calling compinit twice costs a few hundred ms on every shell start.
    enableGlobalCompInit = false;
    # Off because the NixOS default here is `prompt suse`, which sets a pile of
    # prompt variables that then fight starship. Upstream's own comment says to
    # run `prompt off` before setting your own prompt; emptying this is that.
    promptInit = "";
  };

  # Make the plugin files reachable from /etc/profiles/per-user/$USER, which is
  # where home.packages lands when home-manager runs as a NixOS module. That
  # profile is NOT a full copy of the packages: it only links the subtrees listed
  # here, and the default list covers /share/zsh (added by programs.zsh) but
  # nothing else. Caught by building the system and looking: starship and
  # zsh-autosuggestions (which installs under share/zsh/plugins/) showed up,
  # while zsh-syntax-highlighting and fzf-tab — each with its own top-level
  # share/ directory — were silently absent, so shared/zshrc would have found
  # two of its four plugins and said nothing.
  environment.pathsToLink = [
    "/share/zsh-syntax-highlighting"
    "/share/fzf-tab"
    # fzf's shell integration (the ^R / ^T bindings shared/zshrc sources), not
    # the binary — that is in /bin and always linked.
    "/share/fzf"
  ];

  # This system is built from a flake, so the flake CLI has to work without
  # passing --extra-experimental-features on every invocation.
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  services.openssh.enable = true;

  # sudo for the wheel group, password required
  security.sudo.wheelNeedsPassword = true;

  # Hardware basics (this machine: AMD Ryzen 7800X3D).
  hardware.enableRedistributableFirmware = true;
  hardware.cpu.amd.updateMicrocode = true;

  # Compressed RAM swap (no disk swap, no hibernation).
  zramSwap.enable = true;

  # Do not change after the system's first install.
  system.stateVersion = "26.05";
}
