{ pkgs, ... }: {
  plugins.conform-nvim = {
    enable = true;
    settings.format_on_save = {
      lspFallback = true;
      timeoutMs = 2000;
    };
    formattersByFt = {
      asm = [ "asmfmt" ];
      c = [ "astyle" ];
      haskell = [ "hindent" ];
      cpp = [ "astyle" ];
      css = [ "prettierd" "prettier" ];
      cmake = [ "cmake_format" ];
      # not writing go atm
      #     go = [ "goimports" "gofumpt" "golines" ];
      html = [ "prettierd" "prettier" ];
      javascript = [ "prettierd" "prettier" ];
      javascriptreact = [ "prettier" ];
      json = [ "prettier" ];
      lua = [ "stylua" ];
      markdown = [ "prettier" ];
      nix = [ "nixfmt" ];
      python = [ "isort" "black" ];
      rust = [ "rustfmt" ];
      sh = [ "shfmt" ];
      typescript = [ "prettierd" "prettier" ];
      typescriptreact = [ "prettier" ];
      yaml = [ "prettierd" "prettier" ];
    };
    formatters = {
      asmfmt = {
        command = "asmfmt";
        stdin = true;
      };
    };

  };

  extraConfigLuaPre =
    # lua
    ''
      -- Formatting function for conform
      _G.format_with_conform = function()
      	local conform = require("conform")
      	conform.format({
      		lsp_fallback = true,
      		async = false,
      		timeout_ms = 2000,
      	})
      end
    '';
}
