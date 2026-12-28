return {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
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
        local treesitter = require("nvim-treesitter")
        treesitter.setup({ install_dir = vim.fn.stdpath("data") .. "/site" })

        treesitter.install({
            "bash",
            "c",
            "cpp",
            "css",
            "go",
            "haskell",
            "html",
            "java",
            "javascript",
            "json",
            "latex",
            "lua",
            "markdown",
            "markdown_inline",
            "php",
            "php_only",
            "python",
            "query",
            "tsx",
            "typescript",
            "vim",
            "vimdoc",
            "yaml",
        })

        -- Bahasa yang tetap memakai indentasi bawaan Neovim
        local no_indent = { c = true, cpp = true, javascript = true, typescript = true, tsx = true }

        local function start(buf, lang)
            if not vim.api.nvim_buf_is_valid(buf) or not vim.treesitter.language.add(lang) then
                return
            end
            vim.treesitter.start(buf, lang)
            if not no_indent[lang] and vim.treesitter.query.get(lang, "indents") then
                vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
            end
        end

        vim.api.nvim_create_autocmd("FileType", {
            group = vim.api.nvim_create_augroup("RaulinTreesitter", { clear = true }),
            callback = function(ev)
                local lang = vim.treesitter.language.get_lang(ev.match)
                local parser = lang and require("nvim-treesitter.parsers")[lang]
                if not parser then
                    return
                end
                if vim.list_contains(treesitter.get_installed("parsers"), lang) then
                    start(ev.buf, lang)
                    return
                end
                -- Parser belum ada: pasang di latar belakang, lalu aktifkan
                treesitter.install({ lang }):await(vim.schedule_wrap(function(err)
                    if not err then
                        start(ev.buf, lang)
                    end
                end))
            end,
        })
    end,
}
