-- ~/.config/nvim/lua/config/autocmds.lua

local api = vim.api

-- Automatically set spell for diary files
api.nvim_create_autocmd({ 'BufRead', 'BufNewFile' }, {
  pattern = vim.fn.expand('~/Dropbox') .. '/diary*',
  command = 'setlocal spell',
})

-- Make scripts executable on save
api.nvim_create_autocmd('BufWritePost', {
  pattern = '*',
  callback = function(args)
    if vim.fn.getline(1):match('^#!') then
      vim.fn.system({ 'chmod', '+x', vim.api.nvim_buf_get_name(args.buf) })
    end
  end,
})

-- Set spell for markdown files
api.nvim_create_autocmd({ 'BufRead', 'BufNewFile' }, {
  pattern = '*.md',
  command = 'setlocal spell',
})

-- Format options for mail filetype
api.nvim_create_autocmd('FileType', {
  pattern = 'mail',
  callback = function()
    vim.keymap.set('i', '<CR>', '<ESC>gqqo', { buffer = true })
    vim.opt_local.formatprg = 'par -w65 -j1'
    vim.opt_local.textwidth = 0
  end,
})

-- View GitHub issue under cursor in a split text buffer
api.nvim_create_autocmd('FileType', {
  pattern = 'markdown',
  callback = function()
    local function open_issue(split)
      local line = vim.api.nvim_get_current_line()
      local col = vim.api.nvim_win_get_cursor(0)[2]
      for start, number in line:gmatch('()#(%d+)') do
        if col >= start - 1 and col <= start + #number - 1 then
          local chunks = {}
          vim.fn.jobstart({ 'gh', 'issue', 'view', number }, {
            cwd = vim.fn.getcwd(),
            pty = true,
            width = 100,
            env = { NO_COLOR = '1', GH_PAGER = 'cat' },
            stdout_buffered = true,
            on_stdout = function(_, data) chunks = data end,
            on_exit = function()
              local text = table.concat(chunks, '\n'):gsub('\27%[[0-9;?]*[a-zA-Z]', ''):gsub('\r', '')
              local lines = vim.split(text, '\n')
              lines = vim.tbl_filter(function(line) return line ~= 'Working...' end, lines)
              while lines[1]:sub(1, 3):match('^\226[\160-\163][\128-\191]$') do
                lines[1] = lines[1]:sub(4)
              end
              vim.cmd(split == 'v' and 'botright vsplit' or 'belowright split')
              local buf = vim.api.nvim_create_buf(true, false)
              vim.api.nvim_buf_set_lines(buf, 0, -1, false, lines)
              vim.api.nvim_win_set_buf(0, buf)
              vim.bo[buf].swapfile = false
              vim.bo[buf].filetype = 'text'
              vim.bo[buf].modifiable = false
              vim.bo[buf].modified = false
            end,
          })
          return
        end
      end
      vim.notify('No issue number under cursor', vim.log.levels.WARN)
    end

    vim.keymap.set('n', '<leader>vi', function() open_issue('v') end, { buffer = true, desc = 'View issue in vertical split' })
    vim.keymap.set('n', '<leader>hi', function() open_issue('h') end, { buffer = true, desc = 'View issue in horizontal split' })
    vim.keymap.set('n', '<leader>i', function() open_issue('v') end, { buffer = true, desc = 'View issue in split' })
  end,
})

-- Set spell for tex files
api.nvim_create_autocmd({ 'BufRead', 'BufNewFile' }, {
  pattern = '*.tex',
  command = 'setlocal spell',
})

api.nvim_create_autocmd({ 'TermOpen' }, {
  pattern = 'term://*',
  callback = function()
    if vim.fn.exists(':SendHere') == 2 then
      vim.cmd.SendHere()
    end
  end,
})
