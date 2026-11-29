{
  pkgs,
  inputs,
  ...
}: {
  imports = [
    inputs.nixvim.homeModules.nixvim
  ];

  # nixvim instantiates its own nixpkgs, so it cannot see the local packages in packages/default.nix.
  # Inject the opencode built from the official flake into the nixvim environment;
  # agentic.nix resolves the bare command "opencode" from PATH (ACP subprocesses inherit that PATH).
  programs.nixvim.extraPackages = [
    inputs.opencode.packages.${pkgs.system}.opencode
  ];

  programs.nixvim = {
    enable = true;

    # nixvim instantiates its own nixpkgs; system allowUnfree does not apply.
    nixpkgs.config.allowUnfree = true;

    imports = [
      ./config
    ];
  };
}
