return {
    {
        "nvim-telescope/telescope.nvim",
        tag = "v0.2.2",
        dependencies = { "nvim-lua/plenary.nvim" },
        config = function()
            require("telescope").setup({
                pickers = {
                    live_grep = {
                        file_ignore_patterns = { "node_modules", ".venv" },
                        additional_args = function(_)
                            return { "--hidden", "--glob", "!**/.git" }
                        end,
                    },
                    find_files = {
                        find_command = { "rg", "--files", "--color", "never", "--glob", "!**/.git" },
                        file_ignore_patterns = { "node_modules", ".venv" },
                        hidden = true,
                    },
                },
            })

            local builtin = require("telescope.builtin")
            vim.keymap.set("n", "<leader>ff", builtin.find_files, { desc = "Telescope find files" })
            vim.keymap.set("n", "<leader>fs", builtin.live_grep, { desc = "Telescope live grep" })
            vim.keymap.set("n", "<leader>fb", builtin.buffers, { desc = "Telescope buffers" })
            vim.keymap.set("n", "<leader>fh", builtin.help_tags, { desc = "Telescope help tags" })

            -- Jalankan picker setelah LSP siap. `fallback` dipakai bila LSP tidak tersedia.
            local function with_lsp(method, picker, fallback)
                local buf = vim.api.nvim_get_current_buf()
                local filetype = vim.bo[buf].filetype
                -- jdtls dijalankan oleh ftplugin/java.lua, bukan vim.lsp.enable
                local expected = filetype == "java"
                    or #vim.lsp.get_configs({ enabled = true, filetype = filetype }) > 0
                local deadline = vim.uv.now() + (expected and 5000 or 0)

                local function try()
                    if vim.api.nvim_get_current_buf() ~= buf then
                        return
                    end
                    if #vim.lsp.get_clients({ bufnr = buf, method = method }) > 0 then
                        picker()
                    elseif vim.uv.now() < deadline then
                        vim.defer_fn(try, 100)
                    else
                        fallback()
                    end
                end
                try()
            end

            vim.keymap.set("n", "<leader>fd", function()
                with_lsp("textDocument/documentSymbol", builtin.lsp_document_symbols, builtin.treesitter)
            end, { desc = "Telescope document symbols" })
            vim.keymap.set("n", "<leader>fw", function()
                with_lsp("workspace/symbol", builtin.lsp_dynamic_workspace_symbols, function()
                    vim.notify("Tidak ada LSP yang mendukung simbol workspace di berkas ini", vim.log.levels.WARN)
                end)
            end, { desc = "Telescope workspace symbols" })
            vim.keymap.set("n", "<leader>gn", builtin.git_files, { desc = "Telescope git files" })

            -- local actions = require("telescope.actions")
            local open_with_trouble = require("trouble.sources.telescope").open

            -- local add_to_trouble = require("trouble.sources.telescope").add

            local telescope = require("telescope")

            telescope.setup({
                defaults = {
                    mappings = {
                        i = { ["<c-t>"] = open_with_trouble },
                        n = { ["<c-t>"] = open_with_trouble },
                    },
                },
            })
        end,
    },
    {
        "nvim-telescope/telescope-ui-select.nvim",
        config = function()
            -- This is your opts table
            require("telescope").setup({
                extensions = {
                    ["ui-select"] = {
                        require("telescope.themes").get_dropdown({}),
                    },
                },
            })
            require("telescope").load_extension("ui-select")
        end,
    },
}
