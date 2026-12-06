return {

    -- Mason, LSP Manager
    {
        'williamboman/mason.nvim',
        version = "1.11.0",
        init = function()
            require('mason').setup({})
        end,
    },
    {
        'williamboman/mason-lspconfig.nvim',
        version = "1.32.0",
        config = function()
            require('mason-lspconfig').setup({
                handlers = {
                    function(server_name)
                        vim.lsp.config(server_name, {})
                        vim.lsp.enable(server_name)
                    end,
                    ['clangd'] = function()
                        local nix_bin = vim.fn.expand('~/.nix-profile/bin')
                        vim.lsp.config('clangd', {
                            cmd = {
                                'clangd',
                                '--query-driver=' .. nix_bin .. '/cc,' .. nix_bin .. '/gcc',
                            },
                        })
                        vim.lsp.enable('clangd')
                    end,
                },
            })
        end,
    },


    -- Lsp do Neovim
    {
      'neovim/nvim-lspconfig',
      dependencies = { "NotAShelf/direnv.nvim" },
      config = function()
        -- nixd não é distribuído pelo Mason (precisa do toolchain do Nix pra buildar),
        -- então é instalado via Nix (modules/user/nvim) e habilitado aqui direto.
        -- Dotfiles sempre moram em ~/.dotfiles (ver modules/user/nvim), igual nos dois hosts.
        local flake_dir = vim.fn.expand('~/.dotfiles')
        local hostname = vim.fn.hostname()
        local user = os.getenv('USER') or ''
        local home_manager_key = user .. '@' .. hostname

        vim.lsp.config('nixd', {
            settings = {
                nixd = {
                    nixpkgs = {
                        expr = '(builtins.getFlake "' .. flake_dir .. '").inputs.nixpkgs.legacyPackages.${builtins.currentSystem}',
                    },
                    options = {
                        nixos = {
                            expr = '(builtins.getFlake "' .. flake_dir .. '").nixosConfigurations."' .. hostname .. '".options',
                        },
                        home_manager = {
                            expr = '(builtins.getFlake "' .. flake_dir .. '").homeConfigurations."' .. home_manager_key .. '".options',
                        },
                    },
                },
            },
        })
        vim.lsp.enable('nixd')
      end,
    },

    -- Nvim-cmp. Autosugestion e completion
     { -- optional cmp completion source for require statements and module annotations
      "hrsh7th/nvim-cmp",
      opts = function(_, opts)
        opts.sources = opts.sources or {}

        table.insert(opts.sources, {
          name = "lazydev",
          group_index = 0, -- set group index to 0 to skip loading LuaLS completions
        })

        table.insert(opts.sources, { name = "dbab", })

      end,
    },
    {'hrsh7th/cmp-nvim-lsp'},
    {'hrsh7th/cmp-path'},
    {'saadparwaiz1/cmp_luasnip'},
}
