{ lib, config, pkgs, multiverse, ... }:

let
  # Every coding agent shares one set of personal instructions, but each looks
  # for them at a different hard-coded path.
  agents = {
    claude = {
      package = multiverse.tip.claude-code;
      instructionPath = ".claude/CLAUDE.md";
    };
    copilot = {
      package = pkgs.github-copilot-cli;
      instructionPath = ".copilot/copilot-instructions.md";
    };
  };

  enabled = lib.filterAttrs (name: _: config.${name}.enable) agents;
in
{
  options = lib.mapAttrs (name: _: {
    enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Whether to enable the ${name} agent";
    };
  }) agents;

  config = {
    home.packages = lib.mapAttrsToList (_: agent: agent.package) enabled;

    home.file = lib.mapAttrs' (_: agent: lib.nameValuePair agent.instructionPath { source = ./AGENTS.md; }) enabled;
  };
}
