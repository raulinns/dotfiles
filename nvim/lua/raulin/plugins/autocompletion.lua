-- File: lua/raulin/plugins/autocompletion.lua

return {
    -- 1. LUA SNIP (Engine untuk Snippets)
    {
        "L3MON4D3/LuaSnip",
        dependencies = { "rafamadriz/friendly-snippets" },
        config = function(_, opts)
            require("luasnip").setup(opts)
            -- Bagian ini sudah benar
            require("luasnip.loaders.from_lua").load({ paths = "~/.config/nvim/snippets" })
            require("luasnip.loaders.from_vscode").load({ paths = "~/.config/nvim/snippets" })
            require("luasnip.loaders.from_vscode").lazy_load()
        end,
    },

    -- 2. NVIM-CMP (Engine Autocompletion)
    {
        "hrsh7th/nvim-cmp",
        event = "InsertEnter",
        dependencies = {
            -- Sumber untuk nvim-cmp
            "hrsh7th/cmp-nvim-lsp", -- Untuk saran dari LSP
            "hrsh7th/cmp-buffer", -- Untuk saran dari buffer/file yang terbuka
            "hrsh7th/cmp-path", -- Untuk saran path file
            "saadparwaiz1/cmp_luasnip", -- WAJIB: agar snippet dari LuaSnip muncul
        },
        config = function()
            local cmp = require("cmp")
            local luasnip = require("luasnip")

            cmp.setup({
                -- Konfigurasi agar snippet bisa di-expand
                snippet = {
                    expand = function(args)
                        luasnip.lsp_expand(args.body)
                    end,
                },

                -- Konfigurasi sumber pelengkapan
                sources = cmp.config.sources({
                    { name = "nvim_lsp" },
                    { name = "luasnip" },

                    {
                        name = "buffer",
                        option = {
                            keyword_length = 1,
                            get_bufnrs = function()
                                return { vim.api.nvim_get_current_buf() }
                            end,
                        },
                    },

                    { name = "path" },
                }),

                -- Konfigurasi key mapping (sesuai niat 'super-tab' Anda)
                mapping = {
                    -- Tab: konfirmasi completion, atau lompat snippet
                    ["<Tab>"] = cmp.mapping(function(fallback)
                        if cmp.visible() then
                            cmp.confirm({ select = true })
                        elseif luasnip.jumpable(1) then
                            luasnip.jump(1)
                        else
                            fallback()
                        end
                    end, { "i", "s" }),

                    ["<S-Tab>"] = cmp.mapping(function(fallback)
                        if luasnip.jumpable(-1) then
                            luasnip.jump(-1)
                        else
                            fallback()
                        end
                    end, { "i", "s" }),

                    -- C-p/C-n untuk navigasi item completion
                    ["<C-p>"] = cmp.mapping.select_next_item(),
                    ["<C-n>"] = cmp.mapping.select_prev_item(),

                    -- Tolak saran dengan Ctrl + e
                    ["<C-e>"] = cmp.mapping.abort(),

                    -- Munculkan completion manual
                    ["<C-Space>"] = cmp.mapping.complete(),
                },
            })
        end,
    },
}
