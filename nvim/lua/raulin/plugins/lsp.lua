return {
    {
        "mason-org/mason-lspconfig.nvim",
        dependencies = {
            { "mason-org/mason.nvim", opts = {} },
        },

        opts = {
            servers = {
                lua_ls = {
                    settings = {
                        Lua = {
                            diagnostics = { globals = { "vim" } },
                        },
                    },
                },
                hls = {
                    cmd = { "haskell-language-server-wrapper", "--lsp", "--log-level", "Error" },
                    settings = {
                        haskell = {
                            plugin = {
                                rename = {
                                    config = { crossModule = true },
                                },
                            },
                        },
                    },
                },
                clangd = { cmd = { "clangd", "--log=error" } },
                ts_ls = {},
                cssls = {},
                html = {},
                jsonls = {},
                gopls = {},
                pyright = {},
                intelephense = {},
            },
        },

        config = function(_, opts)
            require("mason").setup()
            require("mason-lspconfig").setup({
                ensure_installed = {
                    "lua_ls",
                    "jdtls",
                    "clangd",
                    "ts_ls",
                    "cssls",
                    "html",
                    "jsonls",
                    "gopls",
                    "pyright",
                    "intelephense",
                },
                automatic_enable = false,
            })

            -- Pasang capabilities nvim-cmp ke semua LSP server secara global
            vim.lsp.config("*", {
                capabilities = require("cmp_nvim_lsp").default_capabilities(),
            })

            for server, config in pairs(opts.servers) do
                vim.lsp.config(server, config)
                vim.lsp.enable(server)
            end

            vim.keymap.set("n", "<leader>m", ":Mason<CR>")
            vim.keymap.set("n", "<leader>M", ":MasonUpdate<CR>")
        end,
    },

    {
        "neovim/nvim-lspconfig",
        config = function()
            local lsp_augroup = vim.api.nvim_create_augroup("UserLspConfig", {})

            vim.api.nvim_create_autocmd("LspAttach", {
                group = lsp_augroup,
                callback = function(ev)
                    vim.bo[ev.buf].omnifunc = "v:lua.vim.lsp.omnifunc"

                    local opts = { buffer = ev.buf }
                    vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
                    vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
                    vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
                    vim.keymap.set("n", "<leader><space>", vim.lsp.buf.hover, opts)
                    vim.keymap.set("n", "<leader>D", vim.lsp.buf.type_definition, opts)
                    vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, opts)
                    vim.keymap.set({ "n", "v" }, "<leader>ca", vim.lsp.buf.code_action, opts)

                    vim.keymap.set("n", "<leader>d", function()
                        vim.diagnostic.open_float({ border = "rounded" })
                    end, opts)

                    -- Winbar navic hanya aktif di window yang punya LSP
                    vim.wo.winbar = "%{%v:lua.require'nvim-navic'.get_location()%}"
                end,
            })

            -- Bersihkan winbar saat semua LSP di buffer terlepas
            vim.api.nvim_create_autocmd("LspDetach", {
                group = lsp_augroup,
                callback = function()
                    local clients = vim.lsp.get_clients({ bufnr = 0 })
                    if #clients == 0 then
                        vim.wo.winbar = ""
                    end
                end,
            })

            vim.diagnostic.config({
                virtual_text = {
                    format = function(diagnostic)
                        local message = diagnostic.message:gsub("%s+", " ")
                        if vim.fn.strchars(message) > 60 then
                            return vim.fn.strcharpart(message, 0, 57) .. "..."
                        end
                        return message
                    end,
                },
                virtual_lines = false,
                underline = true,
            })
        end,
    },
}
