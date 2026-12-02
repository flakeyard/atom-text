# End-to-end integration of passthru.flakeyard.toolConfigs with
# atom-workspace's workspace.forbidToolConfigs (FY-0044): projects with only
# .editorconfig or unrelated pyproject.toml/Cargo.toml tables pass
# checks.workspace-tool-configs, while fixtures with typos or
# editorconfig-checker configuration files fail at build time and name them.
{ fixture, ... }:
{
  perSystem =
    { pkgs, system, ... }:
    let
      forbid =
        name:
        (fixture {
          inherit name;
          module.workspace.forbidToolConfigs = true;
        }).checks.${system}.workspace-tool-configs;
      clean = forbid "good";
      otherTables = forbid "other-tables";
      typosConfig = pkgs.testers.testBuildFailure (forbid "typos-config");
      ecConfig = pkgs.testers.testBuildFailure (forbid "editorconfig-checker-config");
      ecrc = pkgs.testers.testBuildFailure (forbid "ecrc");
    in
    {
      checks.test-forbid-tool-configs = pkgs.runCommand "test-forbid-tool-configs" { } ''
        test -e ${clean}
        test -e ${otherTables}
        grep -F -- '- typos.toml' ${typosConfig}/testBuildFailure.log
        grep -F -- '- .editorconfig-checker.json' ${ecConfig}/testBuildFailure.log
        grep -F -- '- .ecrc' ${ecrc}/testBuildFailure.log
        touch $out
      '';
    };
}
