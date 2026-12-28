return {
  "startup-nvim/startup.nvim",
  dependencies = {
    "nvim-telescope/telescope.nvim",
    "nvim-lua/plenary.nvim",
    "nvim-telescope/telescope-file-browser.nvim",
  },
  config = function()
    vim.g.startup_disable_on_startup = true

    require("startup").setup({
      header = {
        type = "text",
        align = "center",
        fold_section = false,
        title = "Header",
        content = {
          "  ",
          " ███╗   ██╗███████╗ ██████╗ ██╗   ██╗██╗███╗   ███╗ ",
          " ████╗  ██║██╔════╝██╔═══██╗██║   ██║██║████╗ ████║ ",
          " ██╔██╗ ██║█████╗  ██║   ██║██║   ██║██║██╔████╔██║ ",
          " ██║╚██╗██║██╔══╝  ██║   ██║╚██╗ ██╔╝██║██║╚██╔╝██║ ",
          " ██║ ╚████║███████╗╚██████╔╝ ╚████╔╝ ██║██║ ╚═╝ ██║ ",
          " ╚═╝  ╚═══╝╚══════╝ ╚═════╝   ╚═══╝  ╚═╝╚═╝     ╚═╝ ",
          "  ",
        },
        highlight = "Statement",
        default_color = "",
        oldfiles_amount = 0,
      },
      bookmarks = {
        type = "mapping",
        align = "center",
        fold_section = false,
        title = "  Bookmarks",
        content = {
          { "N  Neovim Config", "e ~/.config/nvim/", "N" },
          { "T  Tmux Config",   "e ~/.tmux.conf",    "T" },
          { "Z  Zshrc",         "e ~/.zshrc",         "Z" },
          { "H  Hyprland",      "e ~/.config/hypr/hyprland.lua", "H" },
        },
        highlight = "TSString",
        default_color = "",
        oldfiles_amount = 0,
      },
      keymaps = {
        type = "mapping",
        align = "center",
        fold_section = false,
        title = "  Keymaps",
        content = {
          { "  Find File",    "Telescope find_files",  "<leader>ff" },
          { "  Live Grep",    "Telescope live_grep",   "<leader>fs" },
          { "  Buffers",      "Telescope buffers",     "<leader>fb" },
          { "  Git Files",    "Telescope git_files",   "<leader>gn" },
          { "  LazyGit",      "LazyGit",               "<leader>lg" },
          { "  File Tree",    "Neotree float toggle",  "<leader>e" },
          { "  Superfile",    "Superfile",             "<leader>-" },
          { "  Lazy",         "Lazy",                  "<leader>l" },
        },
        highlight = "TSFunction",
        default_color = "",
        oldfiles_amount = 0,
      },
      options = {
        mapping_keys = true,
        cursor_column = 0.5,
        empty_lines_between_mappings = true,
        disable_statuslines = true,
        paddings = { 1, 2, 2 },
      },
      mappings = {
        execute_command = "<CR>",
        open_file = "o",
        open_file_split = "<c-o>",
        open_section = "<TAB>",
        open_help = "?",
      },
      colors = {
        background = "#1f2227",
        folded_section = "#56b6c2",
      },
      parts = { "header", "bookmarks", "keymaps" },
    })

    local startup_group = vim.api.nvim_create_augroup("RaulinStartup", { clear = true })

    vim.api.nvim_create_autocmd("VimEnter", {
      group = startup_group,
      callback = function()
        if vim.fn.argc() ~= 0 then
          return
        end

        local current_buf = vim.api.nvim_get_current_buf()
        if vim.bo[current_buf].buftype ~= "" or vim.api.nvim_buf_get_name(current_buf) ~= "" then
          return
        end

        vim.schedule(function()
          require("startup").display()
        end)
      end,
    })

    vim.api.nvim_create_autocmd({ "VimResized", "BufEnter" }, {
      group = startup_group,
      callback = function()
        if vim.bo.filetype == "startup" then
          pcall(require("startup").redraw)
        end
      end,
    })
  end,
}
