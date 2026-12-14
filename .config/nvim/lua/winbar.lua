local M = {}

function M.setup()
    local icons = require("icons")
    local hls = require("highlights")

    vim.api.nvim_set_hl(0, "WinBarPath", {
        fg = hls.fromhl("Comment").fg,
        bg = hls.fromhl("WinBar").bg,
    })
    vim.api.nvim_set_hl(0, "WinBarFileName", {
        fg = hls.fromhl("WinBar").fg,
        bg = hls.fromhl("WinBar").bg,
        bold = true,
    })

    local function get_winbar()
        local buftype = vim.bo.buftype
        if buftype ~= "" and buftype ~= "nofile" then
            return ""
        end

        local filepath = vim.fn.expand("%:.")
        if filepath == "" then
            return ""
        end

        local filename = vim.fn.expand("%:t")
        local path = filepath:match("(.+)/[^/]+$")

        local result = ""

        if path and path ~= "" then
            path = path:gsub("^/+", "")
            path = path:gsub("/", " " .. icons.arrow.right_tall .. " " .. icons.folder.default .. " ")
            path = icons.folder.default .. " " .. path .. " " .. icons.arrow.right_tall .. " "

            result = "%#WinBarPath#" .. path
        end

        result = result .. "%#WinBarFileName#" .. filename

        if vim.bo.readonly then
            result = result .. " " .. icons.lock
        end

        return " " .. result
    end

    local function set_winbar(win)
        if vim.api.nvim_win_get_config(win).relative ~= "" then
            return
        end
        vim.api.nvim_win_call(win, function()
            vim.api.nvim_set_option_value("winbar", get_winbar(), { win = win })
        end)
    end

    local function update()
        set_winbar(vim.api.nvim_get_current_win())
    end

    vim.api.nvim_create_autocmd({ "BufEnter", "WinEnter" }, {
        callback = update,
    })

    vim.api.nvim_create_autocmd("OptionSet", {
        pattern = { "modified", "readonly", "buftype" },
        callback = function(ev)
            local buf = (ev.buf ~= nil and ev.buf ~= 0) and ev.buf or vim.api.nvim_get_current_buf()
            for _, win in ipairs(vim.api.nvim_list_wins()) do
                if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf then
                    set_winbar(win)
                end
            end
        end,
    })
end

return M
