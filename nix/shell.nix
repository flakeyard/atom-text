# devShells.flakeyard-text: the tools of the domain for people (FY-0017);
# atom-workspace joins it into devShells.default and reads
# passthru.flakeyard.toolConfigs (FY-0044).
{ configs, warning }:
{
  _file = ./shell.nix;

  config.perSystem =
    { config, pkgs, ... }:
    let
      inherit (config.pre-commit.settings) hooks;
    in
    {
      devShells.flakeyard-text = warning pkgs.lib (
        pkgs.mkShellNoCC {
          packages = [
            hooks.typos.package
            hooks.editorconfig-checker.package
          ];
          passthru.flakeyard.toolConfigs = configs.typos.paths ++ configs.editorconfig-checker.paths;
        }
      );
    };
}
