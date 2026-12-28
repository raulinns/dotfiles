return {
    "nvim-treesitter/nvim-treesitter",
    branch = "master",
    lazy = false,
    build = ":TSUpdate",
    init = function()
        -- Neovim 0.12 mengirim daftar node ke setiap handler query, sedangkan handler lama
        -- (all = false) mengharapkan satu node. Tanpa ini, blok kode Markdown memicu galat.
        local query = vim.treesitter.query
        for _, name in ipairs({ "add_predicate", "add_directive" }) do
            local original = query[name]
            query[name] = function(id, handler, opts)
                if type(opts) ~= "table" or opts.all ~= false then
                    return original(id, handler, opts)
                end
                return original(id, function(match, ...)
                    local nodes = {}
                    for capture, value in pairs(match) do
                        nodes[capture] = type(value) == "table" and value[#value] or value
                    end
                    return handler(nodes, ...)
                end, { force = opts.force })
            end
        end
    end,
    config = function()
        local treesitter = require("nvim-treesitter.configs")
        treesitter.setup({
            ensure_installed = {
                "javascript",
                "haskell",
                "c",
                "lua",
                "vim",
                "vimdoc",
                "query",
                "markdown",
                "markdown_inline",
                "java",
                "go",
                "php",
                "php_only",
            },

            -- Install parsers synchronously (only applied to `ensure_installed`)
            sync_install = false,
            auto_install = true,

            highlight = { enable = true },
            indent = {
                enable = true,
                disable = { "c", "cpp", "javascript", "javascriptreact", "typescript", "typescriptreact", "tsx" },
            },
        })
    end,
}
