{ lib, pkgs, nvf, ... }: {
  programs.nvf = {
    enable = true;
    settings = {
      vim = {
        theme = {
          enable = true;
          name = "tokyonight";
          style = "night";
        };

        statusline.lualine.enable = true; # statusline
        telescope = {
          enable = true;
          extensions = [{
            name = "fzf";
            packages = [ pkgs.vimPlugins.telescope-fzf-native-nvim ];
            setup = { fzf = { fuzzy = true; }; };
          }];
          setupOpts.defaults = {
            vimgrep_arguments = [
              "\${pkgs.ripgrep}/bin/rg"
              "--color=never"
              "--no-heading"
              "--with-filename"
              "--line-number"
              "--column"
              "--smart-case"
              "--hidden"
              "--no-ignore"
            ];
            file_ignore_patterns = [ "out/" "build/" ".git/" ];
          };
          # pickers.find_files.find_command =
          #   [ "\${pkgs.fd}/bin/fd" "--type=file" ];
        }; # fuzzy finder
        filetree.neo-tree.enable = true; # filetree
        binds.cheatsheet.enable = true; # telescope-searchable cheatsheet
        binds.hardtime-nvim.enable =
          true; # stops you using arrow keys for navigation and recommends vim motions
        binds.whichKey.enable = true;
        git = {
          enable = true;
          gitsigns.enable = true;
          gitsigns.codeActions.enable =
            false; # throws an annoying debug message
          git-conflict.enable = true;
        };
        utility = {
          preview.markdownPreview.enable = true;
          direnv.enable = true;
          diffview-nvim.enable = true;
          nix-develop.enable = true;
          undotree.enable = true;
          smart-splits.enable = true;
        };
        visuals = {
          nvimWebDevicons.enable = true;
          highlight-undo.enable = true;
        };

        viAlias = true;
        vimAlias = true;
        lsp.enable = true;
        globals.mapleader = " ";
        globals.maplocalleader = ",";
        utility.sleuth.enable =
          true; # makes vim use consistent indentations style
        clipboard = {
          enable = true;
          providers.wl-copy.enable = true;
          registers = "unnamedplus"; # uses system clipboard
        };
        languages = {
          enableDAP = true;
          enableExtraDiagnostics = true;
          enableFormat = true;
          enableTreesitter = true;
          # enable tressiter grammars
          ts.enable = false;
          rust.enable = true;
          haskell = {
            enable = true;
            lsp.enable = true;
                    };
          nix.enable = true;
          markdown.enable = true;
          java.enable = false;
        };
        autocomplete.blink-cmp = {
          enable = true;
          sourcePlugins = { emoji.enable = true; };
        };
        extraPlugins = with pkgs.vimPlugins;
          {
            # whatever tf isn't there
          };

        notes.neorg = {
          enable = true;
          treesitter = {
            enable = true;
            norgPackage = pkgs.tree-sitter-grammars.tree-sitter-norg;
          };
          setupOpts.load = {
            "core.defaults".enable = true;
            "core.concealer".config = { conceallevel = 3; };
            "core.dirman".config = {
              workspaces = { second-brain = "~/second-brain"; };
              default_workspace = "second-brain";
              index = "index.norg";
            };
            "core.journal".config = { workspace = "second-brain"; };
          };
        };
      };
    };
  };
}
