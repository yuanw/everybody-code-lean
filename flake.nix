{
  description = "Lean 4 project built by nixpkgs leanPackages (Mathlib prebuilt)";

  inputs = {
    lean-flakes.url = "github:yuanw/lean-flakes";
    nixpkgs.follows = "lean-flakes/nixpkgs";
    flake-parts.follows = "lean-flakes/flake-parts";
  };

  outputs = inputs @ { flake-parts, ... }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      systems = [ "aarch64-darwin" "aarch64-linux" "x86_64-darwin" "x86_64-linux" ];
      imports = [ inputs.lean-flakes.flakeModule ];

      perSystem = { pkgs, system, ... }: {
        _module.args.pkgs = import inputs.nixpkgs {
          inherit system;
          config.allowUnfreePredicate = pkg:
            builtins.elem (inputs.nixpkgs.lib.getName pkg) [ "vscode" ];
        };

        lean = {
          src = ./.;
          packageName = "Quests";
          # Set to false for core Lean, and drop the `import Mathlib` lines.
          mathlib = true;
          repl = true;
          devShellPackages = [
            (pkgs.vscode-with-extensions.override {
              vscodeExtensions = [
                pkgs.vscode-extensions.leanprover.lean4
              ];
            })
          ];
        };
      };
    };

  # --- Flake Local Nix Configuration -------------------------------
  # Substitute the Mathlib closure instead of rebuilding it. Nix asks once
  # before trusting a new substituter; `accept-flake-config = true` in
  # nix.conf skips the prompt.
  nixConfig = {
    extra-substituters = [ "https://lean4math.cachix.org" ];
    extra-trusted-public-keys = [ "lean4math.cachix.org-1:lo4ur+c1M7f5i9VqM0YzEdZ1KpzXdlVqmFfrqfxmY5g=" ];
  };
}
