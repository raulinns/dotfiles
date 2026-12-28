return {
    "stevearc/conform.nvim",
    cmd = { "ConformInfo" },
    keys = {
        {
            "<leader>gF",
            function()
                require("conform").format({ async = true, lsp_fallback = true })
            end,
            mode = "n",
            desc = "Format file",
        },
    },
    opts = {
        formatters = {
            prettier = {
                stdin = true,
                args = {
                    "--stdin-filepath",
                    "$FILENAME",
                    "--tab-width=4",
                    "--use-tabs=false",
                },
            },

            prettier_javascript = {
                command = "prettier",
                stdin = true,
                args = {
                    "--stdin-filepath",
                    "$FILENAME",
                    "--tab-width=2",
                    "--use-tabs=false",
                },
            },

            ["clang-format"] = {
                stdin = true,
                args = { "--assume-filename", "$FILENAME" },
            },

            ["google-java-format"] = {
                stdin = true,
                prepend_args = { "--aosp" },
            },

            fourmolu = {
                stdin = true,
                args = {
                    "--stdin-input-file",
                    "$FILENAME",
                    "--if-style=hanging",
                },
            },

            stylua = {
                stdin = true,
                args = {
                    "--indent-type",
                    "Spaces",
                    "--indent-width",
                    "4",
                    "-",
                },
            },

            ["tex-fmt"] = {
                stdin = true,
                prepend_args = { "--tabsize", "4" },
            },
        },

        formatters_by_ft = {
            lua = { "stylua" },
            haskell = { "fourmolu" },
            java = { "google-java-format" },
            c = { "clang-format" },
            cpp = { "clang-format" },
            cs = { "clang-format" },

            javascript = { "prettier_javascript" },
            typescript = { "prettier_javascript" },
            javascriptreact = { "prettier_javascript" },
            typescriptreact = { "prettier_javascript" },
            css = { "prettier" },
            scss = { "prettier" },
            html = { "prettier" },
            json = { "prettier" },
            yaml = { "prettier" },
            markdown = { "prettier" },

            go = { "gofmt" },
            tex = { "tex-fmt" },
            php = { "php_cs_fixer" },
        },

        -- format_on_save = {
        --     timeout_ms = 1000,
        --     lsp_fallback = true,
        -- },
    },
}
