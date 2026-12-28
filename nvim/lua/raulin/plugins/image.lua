-- Tampilkan gambar, video, PDF, dan rumus LaTeX di dalam Neovim (perlu Ghostty atau Kitty).

-- Halaman PDF yang sedang tampil, per buffer
local pages = {}

local function page_count(file)
    local result = vim.system({ "pdfinfo", file }, { text = true }):wait()
    return tonumber((result.stdout or ""):match("Pages:%s+(%d+)")) or 1
end

local function show_page(buf, page)
    local state = pages[buf]
    page = math.max(1, math.min(page, state.total))
    if page == state.current then
        return
    end
    state.current = page
    Snacks.image.placement.clean(buf)
    Snacks.image.placement.new(buf, state.file .. "#page=" .. page, { conceal = true, auto_resize = true })
    vim.api.nvim_echo({ { ("Halaman %d dari %d"):format(page, state.total) } }, false, {})
end

local function open_external(file)
    vim.system({ "Stirling-PDF", file }, { detach = true })
end

local function setup_pdf(buf)
    local file = vim.api.nvim_buf_get_name(buf)
    pages[buf] = { file = file, current = 1, total = page_count(file) }

    -- Indikator pemuatan mengisi buffer, sehingga PDF tampak "berubah" dan menahan :q
    vim.bo[buf].modified = false
    vim.api.nvim_create_autocmd("BufModifiedSet", {
        buffer = buf,
        callback = function()
            vim.bo[buf].modified = false
        end,
    })

    local function map(lhs, action, desc)
        vim.keymap.set("n", lhs, action, { buffer = buf, nowait = true, desc = "PDF: " .. desc })
    end
    local function move(step)
        return function()
            show_page(buf, pages[buf].current + step * vim.v.count1)
        end
    end
    map("n", move(1), "halaman berikutnya")
    map("p", move(-1), "halaman sebelumnya")
    map("<Right>", move(1), "halaman berikutnya")
    map("<Left>", move(-1), "halaman sebelumnya")
    map("gg", function()
        show_page(buf, 1)
    end, "halaman pertama")
    map("G", function()
        show_page(buf, vim.v.count > 0 and vim.v.count or pages[buf].total)
    end, "halaman terakhir atau halaman [count]")
    map("o", function()
        open_external(file)
    end, "buka di Stirling PDF")
end

return {
    "folke/snacks.nvim",
    lazy = false,
    priority = 900,
    opts = {
        image = {
            enabled = true,
            convert = {
                magick = {
                    -- Bawaan snacks memakai -trim, sehingga ukuran tiap halaman berubah-ubah
                    pdf = { "-density", 192, "{src}[{page}]", "-background", "white", "-alpha", "remove" },
                },
            },
        },
    },
    config = function(_, opts)
        require("snacks").setup(opts)

        local group = vim.api.nvim_create_augroup("RaulinImage", { clear = true })
        vim.api.nvim_create_autocmd("FileType", {
            group = group,
            pattern = "image",
            callback = function(ev)
                if vim.api.nvim_buf_get_name(ev.buf):lower():match("%.pdf$") then
                    setup_pdf(ev.buf)
                end
            end,
        })
        vim.api.nvim_create_autocmd("BufWipeout", {
            group = group,
            callback = function(ev)
                pages[ev.buf] = nil
            end,
        })
    end,
}
