local function current_directory()
  local filename = vim.api.nvim_buf_get_name(0)

  if filename ~= "" then
    return vim.fn.fnamemodify(filename, ":p:h")
  end

  return vim.fn.getcwd()
end

local function open_superfile(start_directory)
  if vim.fn.executable("spf") ~= 1 then
    vim.notify("Superfile tidak ditemukan di PATH", vim.log.levels.ERROR)
    return
  end

  start_directory = start_directory or current_directory()

  local origin_window = vim.api.nvim_get_current_win()
  local chooser_file = vim.fn.tempname()
  local buffer = vim.api.nvim_create_buf(false, true)

  local width = math.max(1, math.min(math.floor(vim.o.columns * 0.90), vim.o.columns - 4))
  local height = math.max(1, math.min(math.floor(vim.o.lines * 0.85), vim.o.lines - 4))

  local window = vim.api.nvim_open_win(buffer, true, {
    relative = "editor",
    style = "minimal",
    border = "rounded",
    title = " Superfile ",
    title_pos = "center",
    width = width,
    height = height,
    row = math.floor((vim.o.lines - height) / 2),
    col = math.floor((vim.o.columns - width) / 2),
  })

  vim.bo[buffer].bufhidden = "wipe"

  vim.fn.jobstart({
    "spf",
    "--chooser-file",
    chooser_file,
    start_directory,
  }, {
    term = true,
    on_exit = function()
      vim.schedule(function()
        local selected = {}

        if vim.fn.filereadable(chooser_file) == 1 then
          selected = vim.fn.readfile(chooser_file)
        end

        vim.fn.delete(chooser_file)

        if vim.api.nvim_win_is_valid(window) then
          vim.api.nvim_win_close(window, true)
        end

        local path = selected[1]
        if not path or path == "" then
          return
        end

        if vim.api.nvim_win_is_valid(origin_window) then
          vim.api.nvim_set_current_win(origin_window)
        end

        vim.cmd.edit(vim.fn.fnameescape(path))
      end)
    end,
  })

  vim.cmd.startinsert()
end

return {
  name = "superfile.nvim",
  dir = vim.fn.stdpath("config"),
  lazy = true,
  cmd = { "Superfile", "SuperfileCwd" },
  keys = {
    {
      "<leader>-",
      function()
        open_superfile(current_directory())
      end,
      mode = { "n", "v" },
      desc = "Open Superfile at current file",
    },
    {
      "<leader>cw",
      function()
        open_superfile(vim.fn.getcwd())
      end,
      desc = "Open Superfile at working directory",
    },
  },
  config = function()
    vim.api.nvim_create_user_command("Superfile", function(options)
      local directory = options.args ~= "" and vim.fn.expand(options.args) or current_directory()
      open_superfile(directory)
    end, {
      nargs = "?",
      complete = "dir",
      desc = "Open Superfile at the current file",
    })

    vim.api.nvim_create_user_command("SuperfileCwd", function()
      open_superfile(vim.fn.getcwd())
    end, {
      desc = "Open Superfile at Neovim's working directory",
    })
  end,
}
