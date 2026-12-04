local M = {}

function M.register(mappings)
    local present, which_key = pcall(require, "which-key")

    if present then
        which_key.add(mappings)
    end
end

function M.setup()
    local keymap = vim.keymap

    -- Set leader key
    vim.g.mapleader = " "
    vim.g.maplocalleader = "\\"
    keymap.set("i", "jj", "<Esc>", { desc = "Exit insert mode" })

    keymap.set("n", "<Esc>", "<cmd>noh<CR>", { desc = "Clear search highlighting" })

    -- stay in visual mode when indenting
    keymap.set("v", "<", "<gv", { desc = "Indent left" })
    keymap.set("v", ">", ">gv", { desc = "Indent right" })

    -- line navigation (replaces default H/L screen-top/bottom jumps)
    keymap.set({ "n", "x", "o" }, "H", "^", { desc = "First non-blank character" })
    keymap.set({ "n", "x", "o" }, "L", "g_", { desc = "Last non-blank character" })

    -- text
    keymap.set("n", "<leader>u", "gUl", { desc = "Capitalise letter under cursor" })

    -- code
    keymap.set("n", "<leader>cf", function() require("conform").format({ lsp_format = "fallback" }) end,
        { desc = "Format" })
    keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { desc = "Code action" })
    keymap.set("n", "<leader>ce", vim.diagnostic.open_float, { desc = "Diagnostic float" })
    keymap.set("n", "<leader>cy", function()
        local diagnostics = vim.diagnostic.get(0, { lnum = vim.api.nvim_win_get_cursor(0)[1] - 1 })
        if vim.tbl_isempty(diagnostics) then
            vim.notify("No diagnostics on this line", vim.log.levels.WARN)
            return
        end
        local messages = vim.tbl_map(function(d) return d.message end, diagnostics)
        local text = table.concat(messages, "\n")
        vim.fn.setreg("+", text)
        vim.notify(text, vim.log.levels.INFO, { title = "Copied diagnostic" })
    end, { desc = "Yank diagnostic" })
    keymap.set("n", "<leader>cr", vim.lsp.buf.rename, { desc = "Rename symbol" })

    -- buffer
    keymap.set("n", "<leader>bb", "<C-^><CR>", { desc = "Alternative buffer" })
    keymap.set("n", "<leader>bd", "<cmd>bdelete<CR>", { desc = "Delete buffer" })
    local function copy_path(modifier)
        return function()
            local path = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(0), modifier)
            vim.fn.setreg("+", path)
            vim.notify(path, vim.log.levels.INFO, { title = "Copied path" })
        end
    end

    keymap.set("n", "<leader>byr", copy_path(":."), { desc = "Copy relative path" })
    keymap.set("n", "<leader>bya", copy_path(":p"), { desc = "Copy absolute path" })
    keymap.set("n", "<leader>byf", copy_path(":t"), { desc = "Copy filename" })
    keymap.set("n", "<leader>byb", ":%y+<CR>", { desc = "Yank buffer to clipboard" })
    keymap.set("n", "<leader>bv", function()
        if not vim.env.TMUX then
            vim.notify("glow view needs tmux", vim.log.levels.WARN)
            return
        end
        -- render the buffer as it stands, unsaved edits included
        local tmp = vim.fn.tempname() .. ".md"
        vim.fn.writefile(vim.api.nvim_buf_get_lines(0, 0, -1, false), tmp)
        local line = vim.api.nvim_win_get_cursor(0)[1]
        vim.system({ "tmux", "display-popup", "-E", "-w", "80%", "-h", "90%", "-T", " glow ",
            "glow-view " .. tmp .. " " .. line .. "; rm -f " .. tmp })
    end, { desc = "View in glow" })

    local nnp = require("plugins.no-neck-pain")
    keymap.set("n", "<leader>bcw", function() nnp.center(80) end, { desc = "Center buffer (writing width)" })
    keymap.set("n", "<leader>bcc", function() nnp.center(160) end, { desc = "Center buffer (code width)" })
    keymap.set("n", "<leader>bD", function()
        local dim = require("snacks").dim
        if dim.enabled then dim.disable() else dim.enable() end
    end, { desc = "Toggle dim" })
    keymap.set("n", "<leader>bz", function()
        local dim = require("snacks").dim
        local on = _G.NoNeckPain and _G.NoNeckPain.state and _G.NoNeckPain.state.enabled
        if on or dim.enabled then
            if on then require("no-neck-pain").disable() end
            dim.disable()
        else
            nnp.center(80)
            dim.enable()
        end
    end, { desc = "Toggle focus mode" })

    -- split navigation
    keymap.set("n", "<C-h>", "<C-w>h", { desc = "Move to left split" })
    keymap.set("n", "<C-j>", "<C-w>j", { desc = "Move to below split" })
    keymap.set("n", "<C-k>", "<C-w>k", { desc = "Move to above split" })
    keymap.set("n", "<C-l>", "<C-w>l", { desc = "Move to right split" })

    -- insert
    keymap.set(
        "n",
        "<leader>it",
        function() vim.api.nvim_put({ tostring(os.date("%H:%M")) }, "l", true, true) end,
        { desc = "Insert timestamp" }
    )
    keymap.set(
        "n",
        "<leader>id",
        function() vim.api.nvim_put({ tostring(os.date("%Y-%m-%d")) }, "l", true, true) end,
        { desc = "Insert date" }
    )
    keymap.set(
        "n",
        "<leader>idt",
        function() vim.api.nvim_put({ tostring(os.date("%a %Y-%m-%d - %H:%M")) }, "l", true, true) end,
        { desc = "Insert date and timestamp" }
    )
    keymap.set(
        "n",
        "<leader>ix",
        "o- [ ] ",
        { desc = "Insert checkbox" }
    )

    -- checkbox state (operates on the current line regardless of cursor column)
    local function set_checkbox(state)
        return function()
            local line = vim.fn.getline(".")
            vim.fn.setline(".", (line:gsub("%[.%]", "[" .. state .. "]", 1)))
        end
    end

    keymap.set("n", "<leader>xx", set_checkbox("x"), { desc = "Checkbox done" })
    keymap.set("n", "<leader>x-", set_checkbox("-"), { desc = "Checkbox in progress" })
    keymap.set("n", "<leader>x/", set_checkbox("/"), { desc = "Checkbox pending" })
    keymap.set("n", "<leader>x<Space>", set_checkbox(" "), { desc = "Checkbox clear" })
end

return M
