local M = {}

local function apply_highlights()
    local style = vim.g.colors_name and vim.g.colors_name:match("^teide%-(.+)")
    if not style then return end
    local c = require("teide.colors").setup({ style = style })

    local hl = {
        ["RenderMarkdownH1Bg"] = { bg = c.dark3 },
        ["RenderMarkdownH1"] = { fg = "#ffffff", bg = c.purple, bold = true },
        ["@markup.heading.1.markdown"] = { fg = "#ffffff", bold = true },
        ["RenderMarkdownH6"] = { fg = c.green2 },
        ["@markup.heading.6.markdown"] = { fg = c.green2 },

        ["RenderMarkdownCodeInline"] = { fg = c.red, bg = c.bg_highlight },
        ["@markup.raw.markdown_inline"] = { fg = c.red },
        ["RenderMarkdownCode"] = { bg = c.bg_dark },
        ["RenderMarkdownCodeBorder"] = { bg = c.bg_dark },

        ["@markup.link.label.markdown_inline"] = { fg = c.green1, bold = true },
        ["@markup.link.markdown_inline"] = { fg = c.green1, bold = true },
        ["@markup.link.url.markdown_inline"] = { fg = c.green2, underline = true },
        ["RenderMarkdownLink"] = { fg = c.green1, bold = true },

        ["RenderMarkdownDash"] = { fg = c.fg_gutter },
        ["RenderMarkdownQuote"] = { fg = c.fg_gutter },
        ["RenderMarkdownTableHead"] = { fg = c.fg_gutter },
        ["RenderMarkdownTableRow"] = { fg = c.fg_gutter },
    }
    for i = 2, 5 do
        hl["RenderMarkdownH" .. i .. "Bg"] = {}
        hl["RenderMarkdownH" .. i] = { fg = c.blue, bold = true }
        hl["@markup.heading." .. i .. ".markdown"] = { fg = c.blue, bold = true }
    end
    hl["RenderMarkdownH6Bg"] = {}
    for i = 1, 6 do
        hl["RenderMarkdownQuote" .. i] = "RenderMarkdownQuote"
    end
    require("highlights").register_hls(hl)
end

function M.setup()
    local icons = require("icons")

    require("render-markdown").setup({
        sign = {
            enabled = false
        },

        link = {
            enabled = false,
        },

        heading = {
            icons = { "", "## ", "### ", "#### ", "##### ", "###### " },
            position = "inline",
            width = "block",
            left_pad = { 1, 0 },
            right_pad = { 1, 0 },
        },
        code = {
            inline_pad = 1,
        },
        dash = {
            icon = icons.bar.horizontal_thin,
        },
        quote = {
            icon = icons.bar.vertical_center_thin,
        },
        pipe_table = {
            style = "normal",
        },
        bullet = {
            icons = { icons.bullet, icons.bullet, icons.bullet, icons.bullet },
        },
        checkbox = {
            checked = { icon = icons.checkbox.checked },
            unchecked = { icon = icons.checkbox.unchecked },
            custom = {
                todo = {
                    raw = '[-]',
                    rendered = icons.checkbox.todo,
                    highlight = 'RenderMarkdownCancelled',
                    scope_highlight = 'RenderMarkdownCancelledScope',
                },
                in_progress = {
                    raw = '[/]',
                    rendered = icons.checkbox.in_progress,
                },
            },
        },
    })

    apply_highlights()
    vim.api.nvim_create_autocmd("ColorScheme", { callback = apply_highlights })
end

return M
