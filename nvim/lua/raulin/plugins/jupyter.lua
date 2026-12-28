-- Notebook (.ipynb) editing.
-- jupytext.nvim: buka .ipynb sebagai teks (py:percent) lalu simpan kembali ke .ipynb.
-- molten-nvim: jalankan sel kode lewat kernel Jupyter dan tampilkan output.
-- Dependensi Python berada di venv khusus: ~/.local/share/nvim-venv
local venv = vim.fn.expand("~/.local/share/nvim-venv")
vim.g.python3_host_prog = venv .. "/bin/python3"
-- jupytext.nvim memanggil `jupytext` dari PATH, sehingga bin venv ditambahkan.
vim.env.PATH = venv .. "/bin:" .. vim.env.PATH

return {
    {
        "GCBallesteros/jupytext.nvim",
        lazy = false,
        opts = {
            style = "percent",
            output_extension = "auto",
            force_ft = nil,
            custom_language_formatting = {
                python = {
                    extension = "py",
                    style = "percent",
                    force_ft = "python",
                },
            },
        },
    },
    {
        "benlubas/molten-nvim",
        version = "^1.0.0",
        build = ":UpdateRemotePlugins",
        ft = { "python", "markdown", "quarto" },
        cmd = { "MoltenInit", "MoltenInfo" },
        init = function()
            vim.g.molten_auto_open_output = false
            vim.g.molten_output_win_max_height = 20
            vim.g.molten_virt_text_output = true
            vim.g.molten_wrap_output = true
        end,
        config = function()
            local map = function(lhs, rhs, desc)
                vim.keymap.set("n", lhs, rhs, { silent = true, desc = "Jupyter: " .. desc })
            end
            map("<leader>ji", ":MoltenInit<CR>", "init kernel")
            map("<leader>jl", ":MoltenEvaluateLine<CR>", "run line")
            map("<leader>jr", ":MoltenReevaluateCell<CR>", "re-run cell")
            map("<leader>jd", ":MoltenDelete<CR>", "delete cell output")
            map("<leader>jo", ":noautocmd MoltenEnterOutput<CR>", "show output")
            map("<leader>jh", ":MoltenHideOutput<CR>", "hide output")
            vim.keymap.set("v", "<leader>jv", ":<C-u>MoltenEvaluateVisual<CR>gv", {
                silent = true,
                desc = "Jupyter: run selection",
            })

            -- Jalankan sel "# %%" yang berisi kursor, lalu pindah ke sel berikutnya.
            local function cell_range()
                local last = vim.api.nvim_buf_line_count(0)
                local cur = vim.api.nvim_win_get_cursor(0)[1]
                local s, e = 1, last
                for l = cur, 1, -1 do
                    if vim.fn.getline(l):match("^# %%%%") then
                        s = l + 1
                        break
                    end
                end
                for l = cur + 1, last do
                    if vim.fn.getline(l):match("^# %%%%") then
                        e = l - 1
                        break
                    end
                end
                return s, e
            end

            vim.keymap.set("n", "<leader>jj", function()
                local s, e = cell_range()
                vim.fn.MoltenEvaluateRange(s, e)
            end, { silent = true, desc = "Jupyter: run cell" })

            local function jump(dir)
                local flag = dir > 0 and "W" or "bW"
                vim.fn.search("^# %%", flag)
            end
            vim.keymap.set("n", "]j", function() jump(1) end, { desc = "Jupyter: next cell" })
            vim.keymap.set("n", "[j", function() jump(-1) end, { desc = "Jupyter: previous cell" })

            vim.keymap.set("n", "<leader>jn", function()
                local _, e = cell_range()
                vim.api.nvim_buf_set_lines(0, e, e, false, { "", "# %%", "" })
                vim.api.nvim_win_set_cursor(0, { e + 3, 0 })
            end, { desc = "Jupyter: new cell below" })
        end,
    },
}
