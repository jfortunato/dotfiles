{ lib, config, pkgs, multiverse, ... }:

{
  options = {
    jujutsu.enable = lib.mkOption {
      type = lib.types.bool;
      default = true;
      description = "Wether to enable jujutsu";
    };
  };

  config = lib.mkIf config.jujutsu.enable {
    programs.jujutsu = {
      enable = true;
      package = multiverse.tip.jujutsu;
      settings = {
        user = {
          email = "developer@jfortunato.com";
          name = "Justin Fortunato";
        };
        ui = {
          # Plain `jj` hides "plan" commits and stashed branches; `jj log` keeps the standard view.
          # (This constructs the default `jj log` command, excluding "plan" commits and stashed branches)
          default-command = [ "log" "-r" "(present(@) | ancestors(immutable_heads().. ~ (plans | stashes), 2) | trunk()) & ~plans" ];
        };
        git = {
          # Prevent pushing "plan" commits to remotes
          private-commits = "plans";
        };
        remotes.origin = {
          auto-track-bookmarks = "*";
        };
        aliases = {
          dt = [ "diff" "--tool" "ghostty_launch_nvim" ];
          # Show all changes that are descendants of the working copy; shows similar output to my `git hist` alias
          hist = [ "log" "-r" "::@" ];
          # Mimic how git would create a merge commit.
          # e.g. `jj merge-commit staging develop` would create a merge commit on the staging branch, create the same
          # default message that git would, and move the staging bookmark to point to the new merge commit.
          merge-commit = [ "util" "exec" "--" "bash" "-c" ''
            set -euo pipefail
            # Git only appends " into <target-branch>" on branches other than main/master
            # See: https://git-scm.com/docs/git-fmt-merge-msg#Documentation/git-fmt-merge-msg.txt-mergesuppressDest
            if [[ "$1" == "master" || "$1" == "main" ]]; then
              MSG="Merge branch '$2'"
            else
              MSG="Merge branch '$2' into $1"
            fi
            jj new $1 $2
            jj commit -m "$MSG"
            jj bookmark move $1 -t @-
          '' "" ];
          # Create empty commit at the tip of the branch with a message. Adapted from https://github.com/jj-vcs/jj/discussions/8498 to
          # include the plan: prefix in the commit message.
          plan = [ "util" "exec" "--" "bash" "-c" ''
            set -euo pipefail
            jj new --no-edit 'heads(@::)' -m "plan: $1"
          '' "" ];
          # Move all "plan" commits back to the tip of the working copy.
          replan = [ "rebase" "-r" "plans" "-A" "@" ];
          l = [ "log" ];
        };
        revset-aliases = {
          plans = "description('plan:*')";
          # Stashed branches: a "stash:" commit plus the mutable commits under it that no other head or @ reaches
          stashes = "(::description('stash:*') & mutable()) ~ ::((visible_heads() ~ description('stash:*')) | @)";
          # Used with `bookmark advance` to move the bookmark to a better revision than the default "@".
          "closest_pushable(to)" = "heads(::to & mutable() & ~description(exact:'') & (~empty() | merges()))";
        };
        fileset-aliases = {
          lock = "**/package-lock.json | **/yarn.lock | **/composer.lock | **/flake.lock | **/devenv.lock";
          "not:x" = "~x";
        };
        revsets = {
          # Follow https://github.com/jj-vcs/jj/issues/9055 in case `bookmark-advance-to` gets a better default in the future
          bookmark-advance-to = "closest_pushable(@)";
        };
        # Use ghostty_launch_nvim (which is basically my custom gvim replacement) as the diff tool,
        # and ensure it launches more quickly by:
        # - Not loading any configuration or plugins
        # - Ensure evenly split windows when launching
        # - Basic syntax highlighting
        merge-tools.ghostty_launch_nvim = {
          diff-args = [ "-u" "NONE" "-c" "autocmd VimResized * wincmd =" "-c" "syntax enable" "-d" "$left" "$right" ];
          diff-invocation-mode = "file-by-file";
        };
        merge-tools.idea = {
          program = "idea";
          diff-args = [ "diff" "$left" "$right" ];
          edit-args = [ "diff" "$left" "$right" ];
          merge-args = [ "merge" "$left" "$right" "$base" "$output" ];
        };
      };
    };


    # Add the jujutsu starship module configuration
    # Keep an eye on https://github.com/starship/starship/issues/6076 for native jujutsu support
    programs.starship.settings = {
      git_status = { disabled = true; };
      git_commit = { disabled = true; };
      git_metrics = { disabled = true; };
      git_branch = { disabled = true; };
      custom.jj = {
        command = "prompt";
        format = "$output";
        ignore_timeout = true;
        shell = [ "starship-jj" "--ignore-working-copy" "starship" ];
        use_stdin = false;
        when = true;
      };
    };
    home.packages = [ pkgs.starship-jj ];
  };
}
