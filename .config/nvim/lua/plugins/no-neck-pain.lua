local M = {}

local WRITING_WIDTH = 80

-- true only while centering was switched on by the markdown autocmd,
-- so manual toggles are never undone when leaving a markdown buffer
local auto_enabled = false

local function is_enabled()
    return _G.NoNeckPain and _G.NoNeckPain.state and _G.NoNeckPain.state.enabled
end

function M.center(width)
    local nnp = require("no-neck-pain")
    auto_enabled = false

    if not is_enabled() then
        if _G.NoNeckPain.config == nil then
            _G.NoNeckPain.config = require("no-neck-pain.config").options
        end
        _G.NoNeckPain.config.width = width
        nnp.enable()
    elseif _G.NoNeckPain.config.width == width then
        nnp.toggle()
    else
        nnp.resize(width)
    end
end

local function is_normal_win(win)
    return vim.api.nvim_win_get_config(win).relative == "" and not vim.wo[win].diff
end

-- a real markdown file alone in its tab, not a hover, preview or diff
local function should_auto_center(buf, win)
    if vim.bo[buf].filetype ~= "markdown" or vim.bo[buf].buftype ~= "" then return false end
    if not is_normal_win(win) then return false end

    local normal_wins = vim.tbl_filter(is_normal_win, vim.api.nvim_tabpage_list_wins(0))
    return #normal_wins == 1
end

function M.setup()
    require("no-neck-pain").setup({
        width = 100,
        autocmds = {},
    })

    vim.api.nvim_create_autocmd("BufEnter", {
        group = vim.api.nvim_create_augroup("NoNeckPainMarkdown", { clear = true }),
        callback = function(args)
            local buf, win = args.buf, vim.api.nvim_get_current_win()
            vim.schedule(function()
                if not vim.api.nvim_win_is_valid(win) or vim.api.nvim_win_get_buf(win) ~= buf then return end

                if not is_enabled() then
                    if should_auto_center(buf, win) then
                        M.center(WRITING_WIDTH)
                        auto_enabled = true
                    end
                    return
                end

                local ft = vim.bo[buf].filetype
                if auto_enabled and is_normal_win(win) and ft ~= "markdown" and ft ~= "no-neck-pain" then
                    auto_enabled = false
                    require("no-neck-pain").disable()
                end
            end)
        end,
    })
end

return M
