{config, pkgs, inputs, ...}: {
  programs.neovim = {
    enable = true;
    withRuby = false;
    withPython3 = false;
    plugins = [
      # nvim-treesitter is not currently managed like the rest of the plugins with the native plugin manager & lockfile.
      pkgs.vimPlugins.nvim-treesitter.withAllGrammars
    ];
    extraConfig = builtins.readFile ./vimrc;
  };

  xdg.configFile = {
      # The neovim home-manager module uses ~/config/nvim/init.lua, but we want the main entrypoint to be vimscript so that it is compatible
      # with IdeaVim and can be sourced from ideavimrc.
      "nvim/vimrc".source = ./vimrc;
      # Allow nvim to write to it's lock file.
      "nvim/nvim-pack-lock.json".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/nix/modules/home-manager/neovim/nvim-pack-lock.json";
      "nvim/options.vim".source = ./options.vim;
      "nvim/autocmds.vim".source = ./autocmds.vim;
      "nvim/keymaps.vim".source = ./keymaps.vim;
      "nvim/lua/config/init.lua".source = ./lua/config/init.lua;
      # For faster iteration, utilize mkOutOfStoreSymlink
      "nvim/iteration.vim".source = config.lib.file.mkOutOfStoreSymlink "${config.home.homeDirectory}/.dotfiles/nix/modules/home-manager/neovim/iteration.vim";
      "nvim/lua/config/plugins.lua".source = ./lua/config/plugins.lua;
      "nvim/lua/config/theme.lua".source = ./lua/config/theme.lua;
      "nvim/lua/config/lsp.lua".source = ./lua/config/lsp.lua;
      "nvim/lua/config/nvim-cmp.lua".source = ./lua/config/nvim-cmp.lua;
      # Generate the language servers config from a Nix expression to avoid hardcoding paths to language server binaries.
      "nvim/lua/config/language-servers.lua".text = import ./nvim-language-servers.nix { inherit pkgs inputs; };
      "nvim/colors/tomorrow_night.vim".source = ./colors/tomorrow_night.vim;
      "nvim/snippets/html.snippets".source = ./snippets/html.snippets;
      "nvim/snippets/javascript.snippets".source = ./snippets/javascript.snippets;
      "nvim/snippets/php.snippets".source = ./snippets/php.snippets;
  };
}

