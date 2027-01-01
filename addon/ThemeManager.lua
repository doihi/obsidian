local cloneref = (cloneref or clonereference or function(instance: any)
    return instance
end)
local clonefunction = (clonefunction or copyfunction or function(func)
    return func
end)

local HttpService: HttpService = cloneref(game:GetService("HttpService"))
local isfolder, isfile, listfiles = isfolder, isfile, listfiles

if typeof(clonefunction) == "function" then
    -- Fix is_____ functions for shitsploits, those functions should never error, only return a boolean.

    local
        isfolder_copy,
        isfile_copy,
        listfiles_copy = clonefunction(isfolder), clonefunction(isfile), clonefunction(listfiles)

    local isfolder_success, isfolder_error = pcall(function()
        return isfolder_copy("test" .. tostring(math.random(1000000, 9999999)))
    end)

    if isfolder_success == false or typeof(isfolder_error) ~= "boolean" then
        isfolder = function(folder)
            local success, data = pcall(isfolder_copy, folder)
            return (if success then data else false)
        end

        isfile = function(file)
            local success, data = pcall(isfile_copy, file)
            return (if success then data else false)
        end

        listfiles = function(folder)
            local success, data = pcall(listfiles_copy, folder)
            return (if success then data else {})
        end
    end
end

local ThemeManager = {
    Folder = "Obsidian",
    Library = nil,
    AppliedToTab = false,
    Version = 2,
    DEFAULT_DAY_THEME = "GitHub Light",
    DEFAULT_NIGHT_THEME = "Default",
    BuiltInThemes = {
        ["Default"] = { 1, { FontColor = "ffffff", MainColor = "191919", AccentColor = "7d55ff", BackgroundColor = "0f0f0f", OutlineColor = "282828" } },
        ["BBot"] = { 2, { FontColor = "ffffff", MainColor = "1e1e1e", AccentColor = "7e48a3", BackgroundColor = "232323", OutlineColor = "141414" } },
        ["Fatality"] = { 3, { FontColor = "ffffff", MainColor = "1e1842", AccentColor = "c50754", BackgroundColor = "191335", OutlineColor = "3c355d" } },
        ["Jester"] = { 4, { FontColor = "ffffff", MainColor = "242424", AccentColor = "db4467", BackgroundColor = "1c1c1c", OutlineColor = "373737" } },
        ["Mint"] = { 5, { FontColor = "ffffff", MainColor = "242424", AccentColor = "3db488", BackgroundColor = "1c1c1c", OutlineColor = "373737" } },
        ["Tokyo Night"] = { 6, { FontColor = "ffffff", MainColor = "191925", AccentColor = "6759b3", BackgroundColor = "16161f", OutlineColor = "323232" } },
        ["Ubuntu"] = { 7, { FontColor = "ffffff", MainColor = "3e3e3e", AccentColor = "e2581e", BackgroundColor = "323232", OutlineColor = "191919" } },
        ["Quartz"] = { 8, { FontColor = "ffffff", MainColor = "232330", AccentColor = "426e87", BackgroundColor = "1d1b26", OutlineColor = "27232f" } },
        ["Nord"] = { 9, { FontColor = "eceff4", MainColor = "3b4252", AccentColor = "88c0d0", BackgroundColor = "2e3440", OutlineColor = "4c566a" } },
        ["Dracula"] = { 10, { FontColor = "f8f8f2", MainColor = "44475a", AccentColor = "ff79c6", BackgroundColor = "282a36", OutlineColor = "6272a4" } },
        ["Monokai"] = { 11, { FontColor = "f8f8f2", MainColor = "272822", AccentColor = "f92672", BackgroundColor = "1e1f1c", OutlineColor = "49483e" } },
        ["Gruvbox"] = { 12, { FontColor = "ebdbb2", MainColor = "3c3836", AccentColor = "fb4934", BackgroundColor = "282828", OutlineColor = "504945" } },
        ["Solarized"] = { 13, { FontColor = "839496", MainColor = "073642", AccentColor = "cb4b16", BackgroundColor = "002b36", OutlineColor = "586e75" } },
        ["Catppuccin"] = { 14, { FontColor = "d9e0ee", MainColor = "302d41", AccentColor = "f5c2e7", BackgroundColor = "1e1e2e", OutlineColor = "575268" } },
        ["One Dark"] = { 15, { FontColor = "abb2bf", MainColor = "282c34", AccentColor = "c678dd", BackgroundColor = "21252b", OutlineColor = "5c6370" } },
        ["Cyberpunk"] = { 16, { FontColor = "f9f9f9", MainColor = "262335", AccentColor = "00ff9f", BackgroundColor = "1a1a2e", OutlineColor = "413c5e" } },
        ["Oceanic Next"] = { 17, { FontColor = "d8dee9", MainColor = "1b2b34", AccentColor = "6699cc", BackgroundColor = "16232a", OutlineColor = "343d46" } },
        ["Material"] = { 18, { FontColor = "eeffff", MainColor = "212121", AccentColor = "82aaff", BackgroundColor = "151515", OutlineColor = "424242" } },
        ["Discord"] = { 19, { FontColor = "ffffff", MainColor = "1a1a1e", AccentColor = "5865f2", BackgroundColor = "1a1a1e", OutlineColor = "292a2d" } },

        -- Dark themes
        ["Rose Pine"] = { 20, { FontColor = "e0def4", MainColor = "1f1d2e", AccentColor = "c4a7e7", BackgroundColor = "191724", OutlineColor = "26233a" }, { Category = "Dark" } },
        ["Everforest"] = { 21, { FontColor = "d3c6aa", MainColor = "343f44", AccentColor = "a7c080", BackgroundColor = "2d353b", OutlineColor = "3d484d" }, { Category = "Dark" } },
        ["Kanagawa"] = { 22, { FontColor = "dcd7ba", MainColor = "2a2a37", AccentColor = "7e9cd8", BackgroundColor = "1f1f28", OutlineColor = "363646" }, { Category = "Dark" } },
        ["Ayu Dark"] = { 23, { FontColor = "bfbdb6", MainColor = "131721", AccentColor = "e6b450", BackgroundColor = "0b0e14", OutlineColor = "1c2029" }, { Category = "Dark" } },
        ["Synthwave '84"] = {
            24,
            { FontColor = "f4eee4", MainColor = "2a2139", AccentColor = "ff7edb", BackgroundColor = "241b2f", OutlineColor = "34294f" },
            { Category = "Dark", Window = { Gradient = true, GradientRotation = 35 } },
        },
        ["Vesper"] = { 25, { FontColor = "ffffff", MainColor = "161616", AccentColor = "ffc799", BackgroundColor = "101010", OutlineColor = "232323" }, { Category = "Dark" } },
        ["Nightfox"] = { 26, { FontColor = "cdcecf", MainColor = "212736", AccentColor = "719cd6", BackgroundColor = "192330", OutlineColor = "29394f" }, { Category = "Dark" } },
        ["Horizon"] = { 27, { FontColor = "d5d8da", MainColor = "232530", AccentColor = "e95678", BackgroundColor = "1c1e26", OutlineColor = "2e303e" }, { Category = "Dark" } },
        ["GitHub Dark"] = { 28, { FontColor = "c9d1d9", MainColor = "161b22", AccentColor = "58a6ff", BackgroundColor = "0d1117", OutlineColor = "30363d" }, { Category = "Dark", Colors = { RedColor = "f85149", BlueColor = "58a6ff", DestructiveColor = "da3633" } } },
        ["Cursor Dark"] = { 29, { FontColor = "d6d6d6", MainColor = "1f1f1f", AccentColor = "4daafc", BackgroundColor = "181818", OutlineColor = "2a2a2a" }, { Category = "Dark" } },
        ["Linear"] = { 30, { FontColor = "e6e8eb", MainColor = "17181a", AccentColor = "5e6ad2", BackgroundColor = "0f1011", OutlineColor = "242529" }, { Category = "Dark" } },
        ["Raycast"] = { 31, { FontColor = "f2f2f2", MainColor = "191a1c", AccentColor = "ff6363", BackgroundColor = "101112", OutlineColor = "27282b" }, { Category = "Dark" } },
        ["Sonokai"] = { 32, { FontColor = "e2e2e3", MainColor = "36373d", AccentColor = "ff6e8a", BackgroundColor = "2c2e33", OutlineColor = "44464e" }, { Category = "Dark" } },
        ["Palenight"] = { 33, { FontColor = "a6accd", MainColor = "32374d", AccentColor = "c792ea", BackgroundColor = "292d3e", OutlineColor = "3e4461" }, { Category = "Dark" } },
        ["Tomorrow Night"] = { 34, { FontColor = "c5c8c6", MainColor = "282a2e", AccentColor = "81a2be", BackgroundColor = "1d1f21", OutlineColor = "373b41" }, { Category = "Dark" } },
        ["Zenburn"] = { 35, { FontColor = "dcdccc", MainColor = "3f3f3f", AccentColor = "cc9393", BackgroundColor = "2b2b2b", OutlineColor = "4f4f4f" }, { Category = "Dark" } },
        ["Obsidian"] = { 36, { FontColor = "f0f0ff", MainColor = "14141c", AccentColor = "7d55ff", BackgroundColor = "0a0a0f", OutlineColor = "232333" }, { Category = "Dark" } },
        ["Carbon"] = { 37, { FontColor = "f4f4f4", MainColor = "1f1f1f", AccentColor = "00a3ff", BackgroundColor = "161616", OutlineColor = "2d2d2d" }, { Category = "Dark" } },
        ["Onyx"] = { 38, { FontColor = "ffffff", MainColor = "111111", AccentColor = "8b5cf6", BackgroundColor = "080808", OutlineColor = "1f1f1f" }, { Category = "Dark" } },

        -- Light themes
        ["GitHub Light"] = {
            39,
            { FontColor = "24292f", MainColor = "f6f8fa", AccentColor = "0969da", BackgroundColor = "ffffff", OutlineColor = "d0d7de" },
            { Light = true, Category = "Light", Colors = { RedColor = "d73a49", BlueColor = "0969da", DestructiveColor = "cf222e" } },
        },
        ["Solarized Light"] = {
            40,
            { FontColor = "586e75", MainColor = "eee8d5", AccentColor = "268bd2", BackgroundColor = "fdf6e3", OutlineColor = "d3cbb7" },
            { Light = true, Category = "Light", Colors = { RedColor = "dc322f", DestructiveColor = "dc322f" } },
        },
        ["Catppuccin Latte"] = {
            41,
            { FontColor = "4c4f69", MainColor = "e6e9ef", AccentColor = "8839ef", BackgroundColor = "eff1f5", OutlineColor = "ccd0da" },
            { Light = true, Category = "Light" },
        },
        ["One Light"] = {
            42,
            { FontColor = "383a42", MainColor = "f0f0f1", AccentColor = "4078f2", BackgroundColor = "fafafa", OutlineColor = "dcdcdc" },
            { Light = true, Category = "Light" },
        },
        ["Rose Pine Dawn"] = {
            43,
            { FontColor = "575279", MainColor = "fffaf3", AccentColor = "907aa9", BackgroundColor = "faf4ed", OutlineColor = "dfdad9" },
            { Light = true, Category = "Light" },
        },
        ["Gruvbox Light"] = {
            44,
            { FontColor = "3c3836", MainColor = "ebdbb2", AccentColor = "b57614", BackgroundColor = "fbf1c7", OutlineColor = "d5c4a1" },
            { Light = true, Category = "Light" },
        },
        ["Tokyo Night Day"] = {
            45,
            { FontColor = "343b58", MainColor = "d5d6db", AccentColor = "34548a", BackgroundColor = "e1e2e7", OutlineColor = "c4c8da" },
            { Light = true, Category = "Light" },
        },
        ["Discord Light"] = {
            46,
            { FontColor = "2e3338", MainColor = "f2f3f5", AccentColor = "5865f2", BackgroundColor = "ffffff", OutlineColor = "e3e5e8" },
            { Light = true, Category = "Light" },
        },
        ["Material Light"] = {
            47,
            { FontColor = "212121", MainColor = "ffffff", AccentColor = "6200ee", BackgroundColor = "fafafa", OutlineColor = "e0e0e0" },
            { Light = true, Category = "Light" },
        },
        ["Nord Light"] = {
            48,
            { FontColor = "2e3440", MainColor = "e5e9f0", AccentColor = "5e81ac", BackgroundColor = "eceff4", OutlineColor = "d8dee9" },
            { Light = true, Category = "Light" },
        },
        ["Ayu Light"] = {
            49,
            { FontColor = "5c6166", MainColor = "f3f4f5", AccentColor = "fa8d3e", BackgroundColor = "fafafa", OutlineColor = "e6e6e6" },
            { Light = true, Category = "Light" },
        },
        ["Everforest Light"] = {
            50,
            { FontColor = "5c6a72", MainColor = "f4f0d9", AccentColor = "8da101", BackgroundColor = "fdf6e3", OutlineColor = "e6e2cc" },
            { Light = true, Category = "Light" },
        },
    },
    Fonts = {
        "Antique",
        "Arcade",
        "Arial",
        "ArialBold",
        "Bodoni",
        "BuilderSans",
        "Cartoon",
        "Code",
        "Fantasy",
        "Garamond",
        "Gotham",
        "GothamBlack",
        "GothamBold",
        "GothamMedium",
        "Highway",
        "JosefinSans",
        "Jura",
        "Legacy",
        "LuckiestGuy",
        "Merriweather",
        "Nunito",
        "Roboto",
        "RobotoCondensed",
        "RobotoMono",
        "SciFi",
        "SourceSans",
        "SourceSansBold",
        "SourceSansItalic",
        "Ubuntu",
    },
    RegisteredThemes = {},
    CurrentThemeName = nil,
    Baseline = nil,
    Windows = {},
}

do
    local LEGACY_FIELDS = { "FontColor", "MainColor", "AccentColor", "BackgroundColor", "OutlineColor" }
    local LEGACY_FIELDS_SET = {
        FontColor = true,
        MainColor = true,
        AccentColor = true,
        BackgroundColor = true,
        OutlineColor = true,
    }
    local PALETTE_ORDER = {
        "BackgroundColor",
        "MainColor",
        "AccentColor",
        "OutlineColor",
        "FontColor",
        "RedColor",
        "BlueColor",
        "DestructiveColor",
    }
    local PALETTE_LABELS = {
        BackgroundColor = "Background Color",
        MainColor = "Main Color",
        AccentColor = "Accent Color",
        OutlineColor = "Outline Color",
        FontColor = "Font Color",
        RedColor = "Red Error Color",
        BlueColor = "Blue Info Color",
        DestructiveColor = "Destructive Color",
    }
    local EXTRA_PALETTE_LABELS = {
        AccentHoverColor = "Accent Hover Color",
        AccentPressedColor = "Accent Pressed Color",
        AccentMutedColor = "Accent Muted Color",
        AccentTextColor = "Accent Text Color",
        SuccessColor = "Success Color",
        WarningColor = "Warning Color",
        HoverColor = "Hover Color",
    }
    local SYSTEM_KEYS = { DarkColor = true, WhiteColor = true }
    local NON_COLOR_KEYS = {
        Font = true,
        BackgroundImage = true,
        BackgroundImageTransparency = true,
        BackgroundImageScaleType = true,
        GuiTransparency = true,
    }
    local SCALE_TYPE_NAMES = { Stretch = true, Fit = true, Crop = true, Tile = true }
    local RESERVED_NAMES = {
        CON = true,
        PRN = true,
        AUX = true,
        NUL = true,
        COM1 = true,
        COM2 = true,
        COM3 = true,
        COM4 = true,
        COM5 = true,
        COM6 = true,
        COM7 = true,
        COM8 = true,
        COM9 = true,
        LPT1 = true,
        LPT2 = true,
        LPT3 = true,
        LPT4 = true,
        LPT5 = true,
        LPT6 = true,
        LPT7 = true,
        LPT8 = true,
        LPT9 = true,
    }
    local INTERNAL_PREFIX = "_"
    local MODE_FILE = "_mode.json"
    local DEFAULT_THEME_FILE = "_default_theme.json"
    local DEFAULT_THEME_NAME = "_default_theme"

    local DEFAULT_WINDOW = {
        TransparentGUI = false,
        GuiTransparency = 0.28,
        Glow = false,
        GlowTransparency = 0.22,
        GlowRadius = 24,
        Shadow = true,
        ShadowTransparency = 0.55,
        ShadowSize = 22,
        ShadowOffsetX = 0,
        ShadowOffsetY = 6,
        ShadowColor = "DarkColor",
        Gradient = false,
        GradientRotation = 35,
        GradientTransparency = nil,
        GlowColor = nil,
        GradientFrom = nil,
        GradientTo = nil,
    }
    local WINDOW_RECORD_KEYS = {
        "TransparentGUI",
        "GuiTransparency",
        "Glow",
        "GlowTransparency",
        "GlowRadius",
        "GlowColor",
        "Shadow",
        "ShadowTransparency",
        "ShadowSize",
        "ShadowOffsetX",
        "ShadowOffsetY",
        "ShadowColor",
        "Gradient",
        "GradientRotation",
        "GradientTransparency",
        "GradientFrom",
        "GradientTo",
    }
    local DEFAULT_BACKGROUND = {
        Image = "",
        ImageTransparency = 0.2,
        ScaleType = "Stretch",
    }
    local NOTIFY_ICONS = { Success = "circle-check", Error = "circle-x", Warning = "triangle-alert", Info = "info" }
    local NOTIFY_TITLES = { Success = "Success", Error = "Error", Warning = "Warning", Info = "Info" }

    local function TrimString(value)
        if type(value) ~= "string" then
            return ""
        end
        return (value:gsub("^%s+", ""):gsub("%s+$", ""))
    end

    local function ClampNumber(value, low, high)
        return math.clamp(value, low, high)
    end

    local function IsFiniteNumber(value)
        return type(value) == "number" and value == value and value ~= math.huge and value ~= -math.huge
    end

    local function IsColor3(value)
        return typeof(value) == "Color3"
    end

    local function ShallowCopy(source)
        local out = {}
        if type(source) == "table" then
            for key, value in pairs(source) do
                out[key] = value
            end
        end
        return out
    end

    local function Defer(fn)
        if task and type(task.defer) == "function" then
            pcall(task.defer, fn)
        else
            pcall(fn)
        end
    end

    local function Delay(seconds, fn)
        if task and type(task.delay) == "function" then
            pcall(task.delay, seconds, fn)
        else
            pcall(fn)
        end
    end

    local function SafeReadFile(path)
        if type(readfile) ~= "function" then
            return nil
        end
        local ok, data = pcall(readfile, path)
        if ok and type(data) == "string" then
            return data
        end
        return nil
    end

    local function SafeWriteFile(path, content)
        if type(writefile) ~= "function" then
            return false, "writefile is unavailable"
        end
        local ok, err = pcall(writefile, path, content)
        if ok then
            return true
        end
        return false, tostring(err or "write error")
    end

    local function SafeDeleteFile(path)
        if type(delfile) ~= "function" then
            return false
        end
        return pcall(delfile, path)
    end

    local function SafeListFiles(folder)
        if type(listfiles) ~= "function" then
            return {}
        end
        local ok, result = pcall(listfiles, folder)
        if ok and type(result) == "table" then
            return result
        end
        return {}
    end

    local function SafeFileExists(path)
        if type(isfile) ~= "function" then
            return false
        end
        local ok, result = pcall(isfile, path)
        return ok and result == true
    end

    local function SafeJsonDecode(text)
        if type(text) ~= "string" or text == "" then
            return nil
        end
        local ok, decoded = pcall(HttpService.JSONDecode, HttpService, text)
        if ok and type(decoded) == "table" then
            return decoded
        end
        return nil
    end

    local function ParseHex(value)
        if IsColor3(value) then
            return value:ToHex()
        end
        if type(value) ~= "string" then
            return nil
        end
        local text = TrimString(value):gsub("^#", "")
        if #text == 3 and text:match("^%x%x%x$") then
            text = text:sub(1, 1):rep(2) .. text:sub(2, 2):rep(2) .. text:sub(3, 3):rep(2)
        end
        if #text == 8 and text:match("^%x%x%x%x%x%x%x%x$") then
            text = text:sub(1, 6)
        end
        if #text == 6 and text:match("^%x%x%x%x%x%x$") then
            return text:lower()
        end
        return nil
    end

    local function HexToColor3(value)
        local hex = ParseHex(value)
        if not hex then
            return nil
        end
        local ok, color = pcall(Color3.fromHex, hex)
        if ok and IsColor3(color) then
            return color
        end
        return nil
    end

    local function NormalizeColor(value)
        if IsColor3(value) then
            return value
        end
        return HexToColor3(value)
    end

    local function IsValidFontName(name)
        if type(name) ~= "string" or name == "" then
            return false
        end
        local ok, font = pcall(function()
            return Enum.Font[name]
        end)
        return ok and font ~= nil
    end

    local function FuzzyScore(query, text)
        if type(query) ~= "string" or query == "" then
            return 1
        end
        if type(text) ~= "string" then
            return nil
        end
        local q = query:lower()
        local t = text:lower()
        if t == q then
            return 1000
        end
        local start = t:find(q, 1, true)
        if start then
            return 500 - start * 2 - (#t - #q)
        end
        local qi, score, streak = 1, 0, 0
        for i = 1, #t do
            if qi <= #q and q:sub(qi, qi) == t:sub(i, i) then
                qi = qi + 1
                streak = streak + 1
                score = score + 10 + streak * 5
            else
                streak = 0
            end
        end
        if qi <= #q then
            return nil
        end
        return score
    end

    local ColorLib = {}
    function ColorLib.Hex(color)
        if IsColor3(color) then
            return color:ToHex()
        end
        return nil
    end
    function ColorLib.FromHex(value)
        return HexToColor3(value)
    end
    function ColorLib.Luminance(color)
        if not IsColor3(color) then
            return 0
        end
        return 0.2126 * color.R + 0.7152 * color.G + 0.0722 * color.B
    end
    function ColorLib.IsLight(color)
        return ColorLib.Luminance(color) > 0.5
    end
    function ColorLib.Lighten(color, amount)
        amount = ClampNumber(tonumber(amount) or 0.1, 0, 1)
        return Color3.new(color.R + (1 - color.R) * amount, color.G + (1 - color.G) * amount, color.B + (1 - color.B) * amount)
    end
    function ColorLib.Darken(color, amount)
        amount = ClampNumber(tonumber(amount) or 0.1, 0, 1)
        return Color3.new(color.R * (1 - amount), color.G * (1 - amount), color.B * (1 - amount))
    end
    function ColorLib.Mix(a, b, t)
        t = ClampNumber(tonumber(t) or 0.5, 0, 1)
        return Color3.new(a.R + (b.R - a.R) * t, a.G + (b.G - a.G) * t, a.B + (b.B - a.B) * t)
    end
    function ColorLib.Saturate(color, amount)
        local h, s, v = color:ToHSV()
        s = ClampNumber(s + (tonumber(amount) or 0), 0, 1)
        return Color3.fromHSV(h, s, v)
    end
    function ColorLib.Contrast(a, b)
        local function relative(color)
            local function channel(x)
                if x <= 0.03928 then
                    return x / 12.92
                end
                return ((x + 0.055) / 1.055) ^ 2.4
            end
            return 0.2126 * channel(color.R) + 0.7152 * channel(color.G) + 0.0722 * channel(color.B)
        end
        local la = relative(a)
        local lb = relative(b)
        local high = math.max(la, lb)
        local low = math.min(la, lb)
        return (high + 0.05) / (low + 0.05)
    end
    function ColorLib.ForegroundFor(background)
        if not IsColor3(background) then
            return Color3.new(1, 1, 1)
        end
        local white = Color3.new(1, 1, 1)
        local black = Color3.new(0, 0, 0)
        if ColorLib.Contrast(background, white) >= ColorLib.Contrast(background, black) then
            return white
        end
        return black
    end
    ThemeManager.ColorLib = ColorLib

    local function NormalizeWindowState(source, base)
        local out = ShallowCopy(base)
        if type(source) ~= "table" then
            return out
        end
        local function copyBoolean(key)
            if type(source[key]) == "boolean" then
                out[key] = source[key]
            end
        end
        local function copyNumber(key, low, high)
            if IsFiniteNumber(source[key]) then
                out[key] = ClampNumber(source[key], low, high)
            end
        end
        local function copyColorRef(key)
            local value = source[key]
            if value == nil then
                return
            end
            if IsColor3(value) then
                out[key] = "#" .. value:ToHex()
            elseif type(value) == "string" then
                local hex = ParseHex(value)
                if hex then
                    out[key] = "#" .. hex
                elseif value:match("^[%a_][%w_]*$") then
                    out[key] = value
                end
            end
        end
        copyBoolean("TransparentGUI")
        copyNumber("GuiTransparency", 0, 0.95)
        copyBoolean("Glow")
        copyNumber("GlowTransparency", 0, 1)
        copyNumber("GlowRadius", 0, 128)
        copyColorRef("GlowColor")
        copyBoolean("Shadow")
        copyNumber("ShadowTransparency", 0, 1)
        copyNumber("ShadowSize", 0, 128)
        copyNumber("ShadowOffsetX", -64, 64)
        copyNumber("ShadowOffsetY", -64, 64)
        copyColorRef("ShadowColor")
        copyBoolean("Gradient")
        copyNumber("GradientRotation", -360, 360)
        copyNumber("GradientTransparency", 0, 1)
        copyColorRef("GradientFrom")
        copyColorRef("GradientTo")
        return out
    end

    local function NormalizeBackgroundState(source, base)
        local out = ShallowCopy(base)
        if type(source) ~= "table" then
            return out
        end
        if type(source.Image) == "string" then
            local trimmed = TrimString(source.Image)
            if #trimmed <= 512 then
                out.Image = trimmed
            end
        elseif type(source.Image) == "number" then
            out.Image = source.Image
        end
        if IsFiniteNumber(source.ImageTransparency) then
            out.ImageTransparency = ClampNumber(source.ImageTransparency, 0, 1)
        end
        if type(source.ScaleType) == "string" and SCALE_TYPE_NAMES[source.ScaleType] then
            out.ScaleType = source.ScaleType
        end
        return out
    end

    local function IsArray(tbl)
        local count = 0
        for key in pairs(tbl) do
            if type(key) ~= "number" then
                return false
            end
            count = count + 1
        end
        return count > 0
    end

    local function PrettyJson(value, level)
        level = level or 0
        local valueType = type(value)
        if valueType == "table" then
            local pad = string.rep("  ", level)
            local padInner = string.rep("  ", level + 1)
            if IsArray(value) then
                local items = {}
                for _, item in ipairs(value) do
                    items[#items + 1] = padInner .. PrettyJson(item, level + 1)
                end
                return "[\n" .. table.concat(items, ",\n") .. "\n" .. pad .. "]"
            end
            local keys = {}
            for key in pairs(value) do
                keys[#keys + 1] = key
            end
            table.sort(keys, function(a, b)
                return tostring(a) < tostring(b)
            end)
            local items = {}
            for _, key in ipairs(keys) do
                local item = value[key]
                if item ~= nil and type(item) ~= "function" then
                    local encodedKey = HttpService:JSONEncode(tostring(key))
                    items[#items + 1] = padInner .. encodedKey .. ": " .. PrettyJson(item, level + 1)
                end
            end
            return "{\n" .. table.concat(items, ",\n") .. "\n" .. pad .. "}"
        elseif valueType == "string" then
            local ok, encoded = pcall(HttpService.JSONEncode, HttpService, value)
            if ok and type(encoded) == "string" then
                return encoded
            end
            return '"' .. value .. '"'
        elseif valueType == "number" or valueType == "boolean" then
            return tostring(value)
        elseif value == nil then
            return "null"
        end
        return '"' .. tostring(value) .. '"'
    end

    function ThemeManager:HasFilesystem()
        return type(isfolder) == "function"
            and type(isfile) == "function"
            and type(listfiles) == "function"
            and type(readfile) == "function"
            and type(writefile) == "function"
    end

    --// Folders \\--
    function ThemeManager:GetPaths()
        local paths = {}
        local folder = tostring(self.Folder or "Obsidian"):gsub("\\", "/")
        local parts = {}
        for part in folder:gmatch("[^/]+") do
            parts[#parts + 1] = part
        end
        for idx = 1, #parts do
            paths[#paths + 1] = table.concat(parts, "/", 1, idx)
        end
        paths[#paths + 1] = table.concat(parts, "/") .. "/themes"
        return paths
    end

    function ThemeManager:BuildFolderTree()
        if not self:HasFilesystem() or type(makefolder) ~= "function" then
            return false
        end
        local paths = self:GetPaths()
        for i = 1, #paths do
            local path = paths[i]
            if not isfolder(path) then
                pcall(makefolder, path)
            end
        end
        return true
    end

    function ThemeManager:CheckFolderTree()
        if not self:HasFilesystem() then
            return false
        end
        if isfolder(self.Folder) then
            return true
        end
        self:BuildFolderTree()
        return true
    end

    function ThemeManager:SetFolder(folder)
        if type(folder) ~= "string" or TrimString(folder) == "" then
            return false
        end
        self.Folder = TrimString(folder):gsub("\\", "/")
        self:BuildFolderTree()
        self:_InvalidateCustomCache()
        return true
    end

    function ThemeManager:Refresh()
        self:CheckFolderTree()
        self:ReloadCustomThemes()
        if self._UiBuilt and self.Library then
            pcall(function()
                self:_RefreshCustomDropdown()
                self:_RefreshThemeList()
            end)
        end
        return true
    end

    --// Notify helper \\--
    function ThemeManager:Notify(kind, description)
        local Library = self.Library
        if not Library or type(Library.Notify) ~= "function" then
            return
        end
        pcall(Library.Notify, Library, {
            Title = NOTIFY_TITLES[kind] or "Theme",
            Description = tostring(description),
            Time = 3,
            Icon = NOTIFY_ICONS[kind] or "palette",
        })
    end

    --// Theme name sanitization \\--
    function ThemeManager:SanitizeThemeName(name, allowInternal)
        if type(name) ~= "string" then
            return nil, "theme name must be a string"
        end
        local clean = TrimString(name)
        if clean == "" then
            return nil, "theme name is empty"
        end
        if #clean > 64 then
            return nil, "theme name is too long (max 64 characters)"
        end
        if clean:find('[/\\:*?"<>|]') or clean:find("%c") then
            return nil, "theme name contains illegal characters"
        end
        if clean:find("%.%.") or clean:sub(1, 1) == "." then
            return nil, "theme name is not allowed"
        end
        local base = clean:upper():match("^([^%.]+)") or clean:upper()
        if RESERVED_NAMES[base] then
            return nil, "theme name is reserved"
        end
        if not allowInternal and clean:sub(1, 1) == INTERNAL_PREFIX then
            return nil, "theme name is reserved"
        end
        return clean
    end

    --// Validation / record normalization \\--
    function ThemeManager:NormalizeThemeRecord(data)
        if type(data) ~= "table" then
            return nil, "theme data must be a table"
        end
        local record = {
            Version = 2,
            Colors = {},
            Window = {},
            Background = {},
        }
        if type(data.Name) == "string" and TrimString(data.Name) ~= "" then
            record.Name = TrimString(data.Name)
        end

        local sourceColors = {}
        if type(data.Colors) == "table" then
            for key, value in pairs(data.Colors) do
                sourceColors[key] = value
            end
        end
        for _, field in ipairs(LEGACY_FIELDS) do
            if sourceColors[field] == nil and data[field] ~= nil then
                sourceColors[field] = data[field]
            end
        end
        for key, value in pairs(data) do
            if
                type(key) == "string"
                and sourceColors[key] == nil
                and key ~= "Colors"
                and key ~= "Window"
                and key ~= "Background"
                and key ~= "FontFace"
                and key ~= "Version"
                and key ~= "Name"
                and key ~= "Meta"
                and key ~= "VideoLink"
                and not NON_COLOR_KEYS[key]
            then
                if IsColor3(value) or (type(value) == "string" and ParseHex(value)) then
                    sourceColors[key] = value
                end
            end
        end

        for key, value in pairs(sourceColors) do
            if type(key) == "string" and not NON_COLOR_KEYS[key] then
                local hex = ParseHex(value)
                if hex then
                    record.Colors[key] = hex
                end
            end
        end

        if type(data.FontFace) == "string" and IsValidFontName(data.FontFace) then
            record.FontFace = data.FontFace
        elseif typeof(data.FontFace) == "EnumItem" and type(data.FontFace.Name) == "string" and IsValidFontName(data.FontFace.Name) then
            record.FontFace = data.FontFace.Name
        end

        record.Window = NormalizeWindowState(data.Window, nil)
        record.Background = NormalizeBackgroundState(data.Background, nil)

        if
            next(record.Colors) == nil
            and next(record.Window) == nil
            and next(record.Background) == nil
            and record.FontFace == nil
        then
            return nil, "theme contains no valid colors"
        end

        return record
    end

    function ThemeManager:ValidateThemeData(data)
        if type(data) ~= "table" then
            return false, "theme data must be a table"
        end
        local invalidKey, invalidValue = nil, nil
        local function checkColors(source)
            if type(source) ~= "table" then
                return
            end
            for key, value in pairs(source) do
                if type(key) == "string" and not NON_COLOR_KEYS[key] then
                    if IsColor3(value) then
                        -- valid
                    elseif ParseHex(value) == nil then
                        invalidKey = key
                        invalidValue = value
                    end
                end
            end
        end
        if type(data.Colors) == "table" then
            checkColors(data.Colors)
        end
        for _, field in ipairs(LEGACY_FIELDS) do
            local value = data[field]
            if value ~= nil and ParseHex(value) == nil then
                invalidKey = field
                invalidValue = value
            end
        end
        if invalidKey then
            return false, string.format("invalid color value for %s: %s", tostring(invalidKey), tostring(invalidValue))
        end
        if data.FontFace ~= nil then
            local face = data.FontFace
            if typeof(face) == "EnumItem" then
                face = face.Name
            end
            if not IsValidFontName(face) then
                return false, string.format("invalid font face: %s", tostring(data.FontFace))
            end
        end
        local record, err = self:NormalizeThemeRecord(data)
        if not record then
            return false, err
        end
        return true, record
    end

    --// Scheme helpers \\--
    function ThemeManager:GetSchemeColorKeys()
        local keys = {}
        local Library = self.Library
        if not (Library and Library.Scheme) then
            return keys
        end
        for key, value in pairs(Library.Scheme) do
            if type(key) == "string" and IsColor3(value) then
                keys[#keys + 1] = key
            end
        end
        table.sort(keys)
        return keys
    end

    function ThemeManager:GetPaletteKeys()
        local Library = self.Library
        local keys = {}
        local seen = {}
        local function add(key, kind)
            if type(key) ~= "string" or seen[key] or NON_COLOR_KEYS[key] or SYSTEM_KEYS[key] then
                return
            end
            if kind == "System" then
                return
            end
            local value = Library and Library.Scheme and Library.Scheme[key]
            if value ~= nil and not IsColor3(value) then
                return
            end
            seen[key] = true
            keys[#keys + 1] = key
        end

        local schemeKeys = nil
        if Library and type(Library.GetSchemeKeys) == "function" then
            local ok, list = pcall(Library.GetSchemeKeys, Library)
            if ok and type(list) == "table" then
                schemeKeys = list
            end
        elseif Library and type(Library.ThemeableKeys) == "table" then
            schemeKeys = Library.ThemeableKeys
        end

        if schemeKeys then
            for _, key in ipairs(PALETTE_ORDER) do
                add(key)
            end
            for key, entry in pairs(schemeKeys) do
                if type(entry) == "table" then
                    add(entry.Key or entry[1] or entry.Name, entry.Kind or entry[3])
                elseif type(entry) == "string" then
                    add(entry)
                elseif type(key) == "string" and entry == true then
                    add(key)
                end
            end
        end

        -- Anything not already listed (including color keys added by other modules)
        for _, key in ipairs(PALETTE_ORDER) do
            add(key)
        end
        if Library and Library.Scheme then
            local extras = {}
            for key, value in pairs(Library.Scheme) do
                if type(key) == "string" and IsColor3(value) and not seen[key] and not SYSTEM_KEYS[key] then
                    extras[#extras + 1] = key
                end
            end
            table.sort(extras)
            for _, key in ipairs(extras) do
                add(key)
            end
        end
        return keys
    end

    function ThemeManager:_PaletteControlIndex(key)
        if LEGACY_FIELDS_SET[key] then
            return key
        end
        return "ThemeManager_Palette_" .. key
    end

    function ThemeManager:CaptureBaseline()
        local Library = self.Library
        if not Library or not Library.Scheme then
            return
        end
        local colors = {}
        for _, key in ipairs(self:GetSchemeColorKeys()) do
            local value = Library.Scheme[key]
            if IsColor3(value) then
                colors[key] = value:ToHex()
            end
        end
        local fontFace = "Code"
        if Library.Options and Library.Options.FontFace then
            local value = Library.Options.FontFace.Value
            if type(value) == "string" and IsValidFontName(value) then
                fontFace = value
            end
        end
        local background = ShallowCopy(DEFAULT_BACKGROUND)
        if IsColor3(Library.Scheme.BackgroundColor) then
            Library.IsLightTheme = ColorLib.IsLight(Library.Scheme.BackgroundColor)
        end
        if type(Library.Scheme.BackgroundImage) == "string" then
            background.Image = Library.Scheme.BackgroundImage
        elseif type(Library.Scheme.BackgroundImage) == "number" then
            background.Image = Library.Scheme.BackgroundImage
        end
        if IsFiniteNumber(Library.Scheme.BackgroundImageTransparency) then
            background.ImageTransparency = ClampNumber(Library.Scheme.BackgroundImageTransparency, 0, 1)
        end
        if type(Library.Scheme.BackgroundImageScaleType) == "string" and SCALE_TYPE_NAMES[Library.Scheme.BackgroundImageScaleType] then
            background.ScaleType = Library.Scheme.BackgroundImageScaleType
        end
        self.Baseline = {
            Colors = colors,
            FontFace = fontFace,
            Window = ShallowCopy(DEFAULT_WINDOW),
            Background = background,
        }
        if not self.WindowState then
            self.WindowState = ShallowCopy(DEFAULT_WINDOW)
        end
        if not self.BackgroundState then
            self.BackgroundState = ShallowCopy(background)
        end
    end

    --// Fonts \\--
    function ThemeManager:_GetCurrentFontName()
        local Library = self.Library
        if not Library then
            return "Code"
        end
        if Library.Options and Library.Options.FontFace then
            local value = Library.Options.FontFace.Value
            if type(value) == "string" and IsValidFontName(value) then
                return value
            end
        end
        if self.Baseline and self.Baseline.FontFace then
            return self.Baseline.FontFace
        end
        return "Code"
    end

    function ThemeManager:GetFonts(filter)
        local out = {}
        local query = type(filter) == "string" and TrimString(filter):lower() or ""
        for _, name in ipairs(self.Fonts) do
            if query == "" or name:lower():find(query, 1, true) then
                out[#out + 1] = name
            end
        end
        return out
    end

    function ThemeManager:RegisterFont(name)
        if not IsValidFontName(name) then
            return false, "invalid font face"
        end
        if not table.find(self.Fonts, name) then
            table.insert(self.Fonts, name)
            table.sort(self.Fonts, function(a, b)
                return a:lower() < b:lower()
            end)
        end
        return true
    end

    function ThemeManager:UnregisterFont(name)
        local idx = table.find(self.Fonts, name)
        if not idx then
            return false
        end
        table.remove(self.Fonts, idx)
        return true
    end

    --// Listeners \\--
    function ThemeManager:OnThemeChanged(fn)
        if type(fn) ~= "function" then
            return nil
        end
        self._Listeners = self._Listeners or {}
        local entry = { Fn = fn, Active = true }
        table.insert(self._Listeners, entry)
        return {
            Connected = true,
            Disconnect = function()
                if not entry.Active then
                    return
                end
                entry.Active = false
                local idx = table.find(self._Listeners, entry)
                if idx then
                    table.remove(self._Listeners, idx)
                end
            end,
        }
    end

    function ThemeManager:_FireChanged(info)
        local listeners = self._Listeners
        if not listeners then
            return
        end
        for i = #listeners, 1, -1 do
            local entry = listeners[i]
            if entry and entry.Active then
                pcall(entry.Fn, info)
            end
        end
    end

    --// Applying scheme \\--
    function ThemeManager:_WithApply(fn)
        self._ApplyDepth = (self._ApplyDepth or 0) + 1
        self._Applying = true
        local ok, res1, res2 = pcall(fn)
        self._ApplyDepth = math.max(0, (self._ApplyDepth or 1) - 1)
        self._Applying = self._ApplyDepth > 0
        if not ok then
            return false, tostring(res1)
        end
        return true, res1, res2
    end

    function ThemeManager:_UpdateLightTheme()
        local Library = self.Library
        if not (Library and Library.Scheme) then
            return
        end
        if IsColor3(Library.Scheme.BackgroundColor) then
            Library.IsLightTheme = ColorLib.IsLight(Library.Scheme.BackgroundColor)
        end
    end

    function ThemeManager:ApplyScheme(partial, opts)
        opts = opts or {}
        local Library = self.Library
        if not Library or not Library.Scheme then
            return false, "no library set"
        end
        if type(partial) ~= "table" then
            return false, "partial scheme must be a table"
        end

        local colors = {}
        for key, value in pairs(partial) do
            if type(key) == "string" and not NON_COLOR_KEYS[key] then
                local color = NormalizeColor(value)
                if color then
                    colors[key] = color
                end
            end
        end
        if not next(colors) then
            return false, "no colors provided"
        end

        if not self.Baseline then
            self:CaptureBaseline()
        end

        if colors.BackgroundColor then
            Library.IsLightTheme = ColorLib.IsLight(colors.BackgroundColor)
        end

        local syncPickers = opts.SyncPickers ~= false
        local applied = false
        if type(Library.SetScheme) == "function" then
            applied = pcall(Library.SetScheme, Library, colors, {
                SyncPickers = syncPickers,
                Silent = opts.Silent == true or nil,
                NoUpdate = opts.NoUpdate == true or nil,
                ThemeName = opts.ThemeName,
                Transition = opts.Transition,
            })
        end

        if not applied then
            local Options = Library.Options
            local suppressed = {}
            local function Suppress(option)
                if option and suppressed[option] == nil and option.Changed ~= nil then
                    suppressed[option] = option.Changed
                    option.Changed = function() end
                end
            end
            local ok = pcall(function()
                for key, color in pairs(colors) do
                    Library.Scheme[key] = color
                    if syncPickers and Options then
                        local option = Options[self:_PaletteControlIndex(key)]
                        if option and IsColor3(option.Value) and type(option.SetValueRGB) == "function" then
                            Suppress(option)
                            option:SetValueRGB(color)
                        end
                        local direct = Options[key]
                        if direct and direct ~= option and IsColor3(direct.Value) and type(direct.SetValueRGB) == "function" then
                            Suppress(direct)
                            direct:SetValueRGB(color)
                        end
                    end
                end
                if not opts.NoUpdate then
                    Library:UpdateColorsUsingRegistry()
                end
            end)
            --// Restore the callbacks suppressed during picker sync (Library (1).lua
            --// elements must keep their Changed handlers after a theme apply)
            for option, changed in pairs(suppressed) do
                option.Changed = changed
            end
            if not ok then
                return false, "failed to apply scheme"
            end
        end

        if opts.Fire ~= false then
            self:_FireChanged({ Name = opts.ThemeName or self.CurrentThemeName, Source = opts.Source or "scheme", Partial = true })
        end
        return true
    end

    function ThemeManager:ApplyFont(face)
        local Library = self.Library
        if not Library then
            return false, "no library set"
        end
        if typeof(face) == "EnumItem" then
            face = face.Name
        end
        if not IsValidFontName(face) then
            return false, "invalid font face"
        end
        local fontEnum = Enum.Font[face]
        local previousSync = self._Syncing
        self._Syncing = true
        if Library.Options and Library.Options.FontFace then
            pcall(function()
                local option = Library.Options.FontFace
                if option.Value ~= face then
                    option:SetValue(face)
                end
            end)
        end
        self._Syncing = previousSync
        if type(Library.SetFont) == "function" then
            local ok = pcall(Library.SetFont, Library, fontEnum)
            if ok then
                return true
            end
        end
        if Library.Scheme then
            Library.Scheme.Font = Font.fromEnum(fontEnum)
        end
        return true
    end

    --// Window visuals \\--
    function ThemeManager:_ResolveColorReference(value, fallbackKey)
        local Library = self.Library
        if IsColor3(value) then
            return value
        end
        if type(value) == "string" then
            local hex = ParseHex(value)
            if hex then
                return HexToColor3(hex)
            end
            if Library and Library.Scheme and IsColor3(Library.Scheme[value]) then
                return Library.Scheme[value]
            end
        end
        if fallbackKey and Library and Library.Scheme and IsColor3(Library.Scheme[fallbackKey]) then
            return Library.Scheme[fallbackKey]
        end
        return nil
    end

    function ThemeManager:_RegisterWindowList()
        local list = {}
        local Library = self.Library
        if Library and Library.Window then
            list[#list + 1] = Library.Window
        end
        if self.Windows then
            for _, window in ipairs(self.Windows) do
                if window and window ~= Library.Window then
                    list[#list + 1] = window
                end
            end
        end
        return list
    end

    function ThemeManager:_ApplyWindowVisuals(window, state)
        if not window or type(state) ~= "table" then
            return
        end

        local glowColor = self:_ResolveColorReference(state.GlowColor)
        local glowInfo = { Transparency = state.GlowTransparency, Radius = state.GlowRadius }
        if glowColor then
            glowInfo.Color = glowColor
        end
        if type(window.SetGlow) == "function" then
            pcall(window.SetGlow, window, state.Glow == true, glowInfo)
        end

        local shadowRef = state.ShadowColor
        if type(shadowRef) == "string" then
            local hex = ParseHex(shadowRef)
            if hex then
                shadowRef = HexToColor3(hex)
            end
        end
        if shadowRef == nil then
            shadowRef = "DarkColor"
        end
        if type(window.SetShadow) == "function" then
            pcall(window.SetShadow, window, state.Shadow == true, {
                Transparency = state.ShadowTransparency,
                Size = state.ShadowSize,
                Offset = Vector2.new(state.ShadowOffsetX or 0, state.ShadowOffsetY or 0),
                Color = shadowRef,
            })
        end

        local gradientInfo = { Rotation = state.GradientRotation }
        if state.GradientTransparency ~= nil then
            gradientInfo.Transparency = NumberSequence.new(ClampNumber(state.GradientTransparency, 0, 1))
        end
        local gradientFrom = self:_ResolveColorReference(state.GradientFrom, "AccentColor")
        local gradientTo = self:_ResolveColorReference(state.GradientTo, "BackgroundColor")
        if gradientFrom and gradientTo then
            gradientInfo.ColorSequence = ColorSequence.new({
                ColorSequenceKeypoint.new(0, gradientFrom),
                ColorSequenceKeypoint.new(1, gradientTo),
            })
        end
        if type(window.SetGradient) == "function" then
            pcall(window.SetGradient, window, state.Gradient == true, gradientInfo)
        end

        if type(window.SetGUITransparency) == "function" then
            pcall(window.SetGUITransparency, window, state.TransparentGUI == true, state.GuiTransparency)
        end
    end

    function ThemeManager:ApplyWindowState(state)
        local Library = self.Library
        if not Library then
            return false
        end
        local merged = ShallowCopy(DEFAULT_WINDOW)
        if self.Baseline and self.Baseline.Window then
            for key, value in pairs(self.Baseline.Window) do
                merged[key] = value
            end
        end
        if type(state) == "table" then
            for key, value in pairs(state) do
                if value ~= nil then
                    merged[key] = value
                end
            end
        end
        self.WindowState = merged
        if Library.Scheme then
            Library.Scheme.GuiTransparency = merged.GuiTransparency
        end

        for _, window in ipairs(self:_RegisterWindowList()) do
            self:_ApplyWindowVisuals(window, merged)
        end
        return true
    end

    function ThemeManager:RegisterWindow(window)
        if type(window) ~= "table" then
            return false
        end
        self.Windows = self.Windows or {}
        if not table.find(self.Windows, window) then
            table.insert(self.Windows, window)
        end
        if self.WindowState then
            self:_ApplyWindowVisuals(window, self.WindowState)
        end
        return true
    end

    function ThemeManager:UnregisterWindow(window)
        if not self.Windows then
            return false
        end
        local idx = table.find(self.Windows, window)
        if idx then
            table.remove(self.Windows, idx)
            return true
        end
        return false
    end

    --// Background image options \\--
    function ThemeManager:_PatchBackgroundLabels(opacity, scaleName)
        local Library = self.Library
        if not (Library and Library.ScreenGui) then
            return
        end
        local scaleEnum = nil
        pcall(function()
            scaleEnum = Enum.ScaleType[scaleName]
        end)
        pcall(function()
            for _, descendant in ipairs(Library.ScreenGui:GetDescendants()) do
                if descendant.Name == "CustomBackground" and descendant:IsA("ImageLabel") then
                    descendant.ImageTransparency = 1 - opacity
                    if scaleEnum then
                        descendant.ScaleType = scaleEnum
                    end
                end
            end
        end)
    end

    function ThemeManager:ApplyBackgroundState(state)
        local Library = self.Library
        if not (Library and Library.Scheme) then
            return false
        end
        local merged = ShallowCopy(DEFAULT_BACKGROUND)
        if self.Baseline and self.Baseline.Background then
            for key, value in pairs(self.Baseline.Background) do
                merged[key] = value
            end
        end
        if type(state) == "table" then
            for key, value in pairs(state) do
                if value ~= nil then
                    merged[key] = value
                end
            end
        end
        self.BackgroundState = merged

        local image = merged.Image or ""
        local opacity = ClampNumber(tonumber(merged.ImageTransparency) or DEFAULT_BACKGROUND.ImageTransparency, 0, 1)
        local scaleName = merged.ScaleType or "Stretch"
        if not SCALE_TYPE_NAMES[scaleName] then
            scaleName = "Stretch"
        end

        Library.Scheme.BackgroundImage = image
        Library.Scheme.BackgroundImageTransparency = opacity
        Library.Scheme.BackgroundImageScaleType = scaleName
        Library.Scheme.BackgroundImageScale = scaleName

        if type(Library.SetBackgroundImageOptions) == "function" then
            pcall(Library.SetBackgroundImageOptions, Library, { Transparency = opacity, ScaleType = scaleName })
        end
        if type(Library.RefreshBackgroundTargets) == "function" then
            pcall(Library.RefreshBackgroundTargets, Library)
        end
        self:_PatchBackgroundLabels(opacity, scaleName)
        return true
    end

    --// Theme data access \\--
    function ThemeManager:_InvalidateCustomCache()
        self._CustomThemeCache = nil
    end

    function ThemeManager:GetBuiltInRecord(name)
        local entry = self.BuiltInThemes[name]
        if not entry then
            return nil
        end
        self._BuiltInRecordCache = self._BuiltInRecordCache or {}
        if self._BuiltInRecordCache[name] then
            return self._BuiltInRecordCache[name]
        end
        local scheme = entry[2]
        local meta = type(entry[3]) == "table" and entry[3] or {}
        local colors = {}
        if type(scheme) == "table" then
            for key, value in pairs(scheme) do
                if key ~= "FontFace" and key ~= "VideoLink" and not NON_COLOR_KEYS[key] then
                    local hex = ParseHex(value)
                    if hex then
                        colors[key] = hex
                    end
                end
            end
        end
        if type(meta.Colors) == "table" then
            for key, value in pairs(meta.Colors) do
                local hex = ParseHex(value)
                if hex then
                    colors[key] = hex
                end
            end
        end
        local record = {
            Version = 2,
            Name = name,
            Colors = colors,
            FontFace = (type(scheme) == "table" and type(scheme.FontFace) == "string" and IsValidFontName(scheme.FontFace) and scheme.FontFace)
                or (type(meta.FontFace) == "string" and IsValidFontName(meta.FontFace) and meta.FontFace)
                or nil,
            Window = NormalizeWindowState(meta.Window, nil),
            Background = NormalizeBackgroundState(meta.Background, nil),
        }
        self._BuiltInRecordCache[name] = record
        return record
    end

    function ThemeManager:ReadCustomThemeFile(name)
        if not self:HasFilesystem() then
            return nil
        end
        if type(name) ~= "string" or name == "" then
            return nil
        end
        local clean = self:SanitizeThemeName(name, true)
        if not clean then
            return nil
        end
        local path = self.Folder .. "/themes/" .. clean .. ".json"
        if not SafeFileExists(path) then
            return nil
        end
        local content = SafeReadFile(path)
        if not content then
            return nil
        end
        return SafeJsonDecode(content)
    end

    function ThemeManager:GetCustomTheme(file)
        return self:ReadCustomThemeFile(file)
    end

    function ThemeManager:GetThemeRecord(name)
        if type(name) == "table" then
            local record = self:NormalizeThemeRecord(name)
            return record
        end
        if type(name) ~= "string" or name == "" then
            return nil
        end
        local data = self:ReadCustomThemeFile(name)
        if data then
            local record = self:NormalizeThemeRecord(data)
            if record then
                record.Name = record.Name or name
                return record
            end
        end
        local builtin = self:GetBuiltInRecord(name)
        if builtin then
            return builtin
        end
        local registered = self.RegisteredThemes[name]
        if registered then
            return registered.Record
        end
        return nil
    end

    function ThemeManager:_SwatchFromRecord(record)
        local colors = (record and record.Colors) or {}
        local function toColor(key, fallback)
            local value = colors[key]
            local color = value and HexToColor3(value)
            return color or fallback
        end
        return {
            Background = toColor("BackgroundColor", Color3.fromRGB(15, 15, 15)),
            Main = toColor("MainColor", Color3.fromRGB(25, 25, 25)),
            Accent = toColor("AccentColor", Color3.fromRGB(125, 85, 255)),
            Outline = toColor("OutlineColor", Color3.fromRGB(40, 40, 40)),
            Font = toColor("FontColor", Color3.new(1, 1, 1)),
        }
    end

    function ThemeManager:_IsCustomTheme(name)
        if type(name) ~= "string" then
            return false
        end
        if name:sub(1, 1) == INTERNAL_PREFIX then
            return false
        end
        for _, custom in ipairs(self:_GetCachedCustomNames()) do
            if custom == name then
                return true
            end
        end
        return false
    end

    function ThemeManager:_GetCachedCustomNames()
        if not self._CustomThemeCache then
            self:ReloadCustomThemes()
        end
        return self._CustomThemeCache or {}
    end

    function ThemeManager:ReloadCustomThemes()
        local out = {}
        if self:HasFilesystem() then
            local seen = {}
            for _, entry in ipairs(SafeListFiles(self.Folder .. "/themes")) do
                local file = tostring(entry)
                local base = file:match("([^/\\]+)$") or file
                if base:lower():sub(-5) == ".json" then
                    local name = base:sub(1, #base - 5)
                    if name ~= "" and name:sub(1, 1) ~= INTERNAL_PREFIX and not seen[name] then
                        seen[name] = true
                        out[#out + 1] = name
                    end
                end
            end
        end
        table.sort(out, function(a, b)
            return a:lower() < b:lower()
        end)
        self._CustomThemeCache = out
        return out
    end

    function ThemeManager:ListCustomThemes()
        return self:ReloadCustomThemes()
    end

    function ThemeManager:GetThemeMetadata(name)
        if type(name) ~= "string" then
            return nil
        end
        local entry = self.BuiltInThemes[name]
        if entry then
            local record = self:GetBuiltInRecord(name)
            local meta = type(entry[3]) == "table" and entry[3] or {}
            local light = meta.Light
            if light == nil and record and record.Colors.BackgroundColor then
                light = ColorLib.IsLight(HexToColor3(record.Colors.BackgroundColor) or Color3.new(0, 0, 0))
            end
            return {
                Name = name,
                Source = "builtin",
                BuiltIn = true,
                Order = tonumber(entry[1]) or 9999,
                Category = meta.Category or (light and "Light" or "Dark"),
                Light = light == true,
                Swatch = self:_SwatchFromRecord(record),
            }
        end
        local registered = self.RegisteredThemes[name]
        if registered then
            local meta = registered.Meta or {}
            return {
                Name = name,
                Source = "registered",
                BuiltIn = meta.BuiltIn == true,
                Order = meta.Order or 5000,
                Category = meta.Category or (meta.Light and "Light" or "Dark"),
                Light = meta.Light == true,
                Swatch = self:_SwatchFromRecord(registered.Record),
            }
        end
        if self:_IsCustomTheme(name) then
            local record = self:GetThemeRecord(name)
            local light = false
            if record and record.Colors.BackgroundColor then
                light = ColorLib.IsLight(HexToColor3(record.Colors.BackgroundColor) or Color3.new(0, 0, 0))
            end
            return {
                Name = name,
                Source = "custom",
                BuiltIn = false,
                Order = 4000,
                Category = "Custom",
                Light = light,
                Swatch = self:_SwatchFromRecord(record),
            }
        end
        return nil
    end

    function ThemeManager:ListThemes(filter)
        local query, category, source, lightOnly = nil, nil, nil, nil
        if type(filter) == "string" then
            query = filter
        elseif type(filter) == "table" then
            query = filter.Query or filter.Search
            category = filter.Category
            source = type(filter.Source) == "string" and filter.Source:lower() or nil
            lightOnly = filter.Light
        end
        if type(query) == "string" then
            query = TrimString(query)
            if query == "" then
                query = nil
            end
        end

        local names = {}
        local seen = {}
        local function addName(name)
            if type(name) == "string" and not seen[name] then
                seen[name] = true
                names[#names + 1] = name
            end
        end
        for name in pairs(self.BuiltInThemes) do
            addName(name)
        end
        for name in pairs(self.RegisteredThemes) do
            addName(name)
        end
        for _, name in ipairs(self:_GetCachedCustomNames()) do
            addName(name)
        end

        local out = {}
        for _, name in ipairs(names) do
            local meta = self:GetThemeMetadata(name)
            if meta then
                local pass = true
                if category and category ~= "" and category ~= "All" then
                    if category == "Custom" then
                        pass = meta.Source == "custom"
                    elseif category == "Registered" then
                        pass = meta.Source == "registered"
                    else
                        pass = meta.Category == category
                    end
                end
                if pass and source and source ~= "all" then
                    if source == "builtin" then
                        pass = meta.BuiltIn
                    else
                        pass = meta.Source == source
                    end
                end
                if pass and lightOnly ~= nil and meta.Light ~= lightOnly then
                    pass = false
                end
                if pass and query then
                    pass = FuzzyScore(query, meta.Name) ~= nil
                end
                if pass then
                    out[#out + 1] = meta
                end
            end
        end
        table.sort(out, function(a, b)
            local aGroup = a.Source == "builtin" and 0 or (a.Source == "registered" and 1 or 2)
            local bGroup = b.Source == "builtin" and 0 or (b.Source == "registered" and 1 or 2)
            if aGroup ~= bGroup then
                return aGroup < bGroup
            end
            if a.Order ~= b.Order then
                return a.Order < b.Order
            end
            return a.Name:lower() < b.Name:lower()
        end)
        return out
    end

    function ThemeManager:SearchThemes(query)
        local metas = self:ListThemes()
        if type(query) ~= "string" or TrimString(query) == "" then
            return metas
        end
        local scored = {}
        for _, meta in ipairs(metas) do
            local score = FuzzyScore(query, meta.Name)
            if score then
                scored[#scored + 1] = { meta = meta, score = score }
            end
        end
        table.sort(scored, function(a, b)
            return a.score > b.score
        end)
        local out = {}
        for _, item in ipairs(scored) do
            out[#out + 1] = item.meta
        end
        return out
    end

    function ThemeManager:GetThemeInfo(name)
        local meta = self:GetThemeMetadata(name)
        if not meta then
            return nil
        end
        local record = self:GetThemeRecord(name)
        meta.Version = record and record.Version or 1
        if meta.Source == "custom" then
            meta.Path = self.Folder .. "/themes/" .. name .. ".json"
        end
        return meta
    end

    function ThemeManager:GetCurrentTheme()
        return self.CurrentThemeName
    end

    --// Registry API \\--
    function ThemeManager:_RegisteredCount()
        local count = 0
        for _ in pairs(self.RegisteredThemes) do
            count = count + 1
        end
        return count
    end

    function ThemeManager:_OnThemeRegistryChanged()
        if self._UiBuilt then
            pcall(function()
                self:_RefreshThemeList()
            end)
        end
    end

    function ThemeManager:RegisterTheme(name, record, opts)
        opts = opts or {}
        if type(name) ~= "string" then
            return false, "theme name must be a string"
        end
        local clean, err = self:SanitizeThemeName(name, true)
        if not clean then
            return false, err
        end
        local normalized, recErr = self:NormalizeThemeRecord(record)
        if not normalized then
            return false, recErr
        end
        normalized.Name = clean
        local light = false
        if normalized.Colors and normalized.Colors.BackgroundColor then
            light = ColorLib.IsLight(HexToColor3(normalized.Colors.BackgroundColor) or Color3.new(0, 0, 0))
        end
        self.RegisteredThemes[clean] = {
            Record = normalized,
            Meta = {
                Order = IsFiniteNumber(opts.Order) and opts.Order or (1000 + self:_RegisteredCount()),
                Category = type(opts.Category) == "string" and opts.Category or (light and "Light" or "Dark"),
                Light = opts.Light ~= nil and opts.Light == true or light,
                BuiltIn = opts.BuiltIn == true,
            },
        }
        self:_OnThemeRegistryChanged()
        return true
    end

    function ThemeManager:UnregisterTheme(name)
        if type(name) ~= "string" or not self.RegisteredThemes[name] then
            return false
        end
        self.RegisteredThemes[name] = nil
        self:_OnThemeRegistryChanged()
        return true
    end

    --// Capture current state \\--
    function ThemeManager:_CaptureWindowState()
        local state = ShallowCopy(self.WindowState or DEFAULT_WINDOW)
        if self._UiBuilt then
            local controls = self:_ReadWindowControls()
            for key, value in pairs(controls) do
                state[key] = value
            end
        end
        local record = {}
        for _, key in ipairs(WINDOW_RECORD_KEYS) do
            if state[key] ~= nil then
                record[key] = state[key]
            end
        end
        local Library = self.Library
        if Library and Library.Scheme then
            if type(record.GradientFrom) == "string" then
                local color = self:_ResolveColorReference(record.GradientFrom)
                if color and Library.Scheme.AccentColor == color then
                    record.GradientFrom = nil
                end
            end
            if type(record.GradientTo) == "string" then
                local color = self:_ResolveColorReference(record.GradientTo)
                if color and Library.Scheme.BackgroundColor == color then
                    record.GradientTo = nil
                end
            end
        end
        return record
    end

    function ThemeManager:_CaptureBackgroundState()
        local state = ShallowCopy(self.BackgroundState or DEFAULT_BACKGROUND)
        if self._UiBuilt then
            local controls = self:_ReadBackgroundControls()
            state.ImageTransparency = controls.ImageTransparency
            state.ScaleType = controls.ScaleType
        end
        return {
            Image = state.Image or "",
            ImageTransparency = state.ImageTransparency,
            ScaleType = state.ScaleType,
        }
    end

    function ThemeManager:CaptureCurrentTheme()
        local Library = self.Library
        if not Library then
            return nil
        end
        if not self.Baseline then
            self:CaptureBaseline()
        end
        local colors = {}
        for _, key in ipairs(self:GetSchemeColorKeys()) do
            local value = Library.Scheme[key]
            if IsColor3(value) then
                colors[key] = value:ToHex()
            end
        end
        local record = {
            Version = 2,
            Colors = colors,
            FontFace = self:_GetCurrentFontName(),
            Window = self:_CaptureWindowState(),
            Background = self:_CaptureBackgroundState(),
        }
        for _, field in ipairs(LEGACY_FIELDS) do
            if colors[field] then
                record[field] = colors[field]
            end
        end
        return record
    end

    function ThemeManager:GetState()
        local Library = self.Library
        if not Library then
            return nil
        end
        return {
            CurrentTheme = self.CurrentThemeName,
            Colors = self:GetSchemeColorKeys(),
            FontFace = self:_GetCurrentFontName(),
            Window = ShallowCopy(self.WindowState or DEFAULT_WINDOW),
            Background = ShallowCopy(self.BackgroundState or DEFAULT_BACKGROUND),
            Mode = self.ModeConfig and self.ModeConfig.Mode or "Dark",
        }
    end

    --// Apply theme record \\--
    function ThemeManager:ApplyThemeRecord(record, opts)
        opts = opts or {}
        if not self.Library then
            return false, "no library set"
        end
        if type(record) ~= "table" then
            return false, "invalid theme record"
        end
        local normalized, err = self:NormalizeThemeRecord(record)
        if not normalized then
            return false, err
        end
        if not self.Baseline then
            self:CaptureBaseline()
        end

        local ok, failure = self:_WithApply(function()
            local colors = {}
            for key, value in pairs(self.Baseline.Colors or {}) do
                colors[key] = value
            end
            for key, value in pairs(normalized.Colors or {}) do
                colors[key] = value
            end
            self:ApplyScheme(colors, {
                SyncPickers = true,
                Silent = opts.Silent,
                Fire = false,
                ThemeName = opts.Name or normalized.Name,
            })
            self:ApplyFont(normalized.FontFace or (self.Baseline and self.Baseline.FontFace) or "Code")

            local windowState = ShallowCopy(DEFAULT_WINDOW)
            for key, value in pairs(self.Baseline.Window or {}) do
                windowState[key] = value
            end
            for key, value in pairs(normalized.Window or {}) do
                windowState[key] = value
            end
            self:ApplyWindowState(windowState)

            local backgroundState = ShallowCopy(self.Baseline.Background or DEFAULT_BACKGROUND)
            for key, value in pairs(normalized.Background or {}) do
                backgroundState[key] = value
            end
            self:ApplyBackgroundState(backgroundState)
        end)
        if not ok then
            return false, failure
        end

        if opts.Name then
            self.CurrentThemeName = opts.Name
        elseif normalized.Name then
            self.CurrentThemeName = normalized.Name
        end
        self:SyncControlsFromState(normalized.FontFace)
        if not opts.Silent then
            self:_FireChanged({
                Name = self.CurrentThemeName,
                Source = opts.Source or "apply",
                Record = normalized,
            })
        end
        return true, normalized
    end

    function ThemeManager:ApplyTheme(theme, opts)
        opts = opts or {}
        if type(theme) == "table" then
            return self:ApplyThemeRecord(theme, opts)
        end
        if type(theme) ~= "string" or theme == "" then
            return false, "unknown theme"
        end
        local record = self:GetThemeRecord(theme)
        if not record then
            return false, string.format("unknown theme %q", theme)
        end
        local ok, result = self:ApplyThemeRecord(record, {
            Name = theme,
            Silent = opts.Silent,
            Source = opts.Source or "apply",
        })
        if not ok then
            return false, result
        end
        self:_SyncThemeListSelection(theme)
        return true, result
    end

    function ThemeManager:ResetScheme(opts)
        opts = opts or {}
        local Library = self.Library
        if not Library then
            return false, "no library set"
        end
        if not self.Baseline then
            self:CaptureBaseline()
        end
        local baseline = self.Baseline
        local ok, failure = self:_WithApply(function()
            self:ApplyScheme(baseline.Colors, { SyncPickers = true, Fire = false, Silent = true })
            self:ApplyFont(baseline.FontFace or "Code")
            self:ApplyWindowState(baseline.Window or DEFAULT_WINDOW)
            self:ApplyBackgroundState(baseline.Background or DEFAULT_BACKGROUND)
        end)
        if not ok then
            return false, failure
        end
        self.CurrentThemeName = "Default"
        self:SyncControlsFromState(baseline.FontFace)
        self:_SyncThemeListSelection("Default")
        if not opts.Silent then
            self:_FireChanged({ Name = "Default", Source = "baseline", Reset = true })
        end
        return true
    end

    ThemeManager.ResetToBaseline = ThemeManager.ResetScheme

    function ThemeManager:ThemeUpdate()
        local Library = self.Library
        if not Library then
            return
        end
        if self._Applying then
            return
        end
        local Options = Library.Options
        local changed = false
        if Options then
            for _, key in ipairs(self:GetPaletteKeys()) do
                local option = Options[self:_PaletteControlIndex(key)]
                if option and IsColor3(option.Value) then
                    if Library.Scheme[key] ~= option.Value then
                        Library.Scheme[key] = option.Value
                        changed = true
                    end
                end
            end
        end
        self:_UpdateLightTheme()
        Library:UpdateColorsUsingRegistry()
        if changed then
            self:_FireChanged({ Name = self.CurrentThemeName, Source = "interactive" })
        end
    end

    function ThemeManager:_ScheduleUpdate()
        if self._UpdatePending then
            return
        end
        self._UpdatePending = true
        Defer(function()
            self._UpdatePending = false
            pcall(function()
                self:ThemeUpdate()
            end)
        end)
    end

    --// Saving / loading custom themes \\--
    function ThemeManager:SaveCustomTheme(name, opts)
        opts = opts or {}
        local Library = self.Library
        if not Library then
            return false, "no library set"
        end
        local clean, err = self:SanitizeThemeName(name)
        if not clean then
            return false, err
        end
        if not self:HasFilesystem() then
            return false, "filesystem is unavailable"
        end
        self:BuildFolderTree()
        local path = self.Folder .. "/themes/" .. clean .. ".json"
        if opts.Overwrite == false and SafeFileExists(path) then
            return false, "theme already exists"
        end
        local record = opts.Record
        if not record then
            if not self.Baseline then
                self:CaptureBaseline()
            end
            record = self:CaptureCurrentTheme()
        else
            record = self:NormalizeThemeRecord(record)
        end
        if not record then
            return false, "failed to capture current theme"
        end
        record.Name = clean
        local encoded = self:_EncodeTheme(record, opts.Pretty)
        if not encoded then
            return false, "failed to encode theme"
        end
        local ok, writeErr = SafeWriteFile(path, encoded)
        if not ok then
            return false, tostring(writeErr or "write error")
        end
        self:_InvalidateCustomCache()
        if self._UiBuilt then
            pcall(function()
                self:_RefreshCustomDropdown()
            end)
        end
        return true
    end

    function ThemeManager:Delete(name)
        if not name then
            return false, "no config file is selected"
        end
        local clean, err = self:SanitizeThemeName(name)
        if not clean then
            return false, err
        end
        if not self:HasFilesystem() then
            return false, "filesystem is unavailable"
        end
        local file = self.Folder .. "/themes/" .. clean .. ".json"
        if not SafeFileExists(file) then
            return false, "invalid file"
        end
        local ok = SafeDeleteFile(file)
        if not ok then
            return false, "delete file error"
        end
        self:_InvalidateCustomCache()
        if self.CurrentThemeName == clean then
            self.CurrentThemeName = nil
        end
        return true
    end

    function ThemeManager:RenameCustomTheme(oldName, newName)
        if type(oldName) ~= "string" then
            return false, "no theme selected"
        end
        local oldClean, err = self:SanitizeThemeName(oldName)
        if not oldClean then
            return false, err
        end
        local newClean, newErr = self:SanitizeThemeName(newName)
        if not newClean then
            return false, newErr
        end
        if oldClean == newClean then
            return false, "theme names are identical"
        end
        local data = self:ReadCustomThemeFile(oldClean)
        if not data then
            return false, "invalid file"
        end
        local record = self:NormalizeThemeRecord(data)
        if not record then
            return false, "invalid theme data"
        end
        if not self:HasFilesystem() then
            return false, "filesystem is unavailable"
        end
        self:BuildFolderTree()
        record.Name = newClean
        local encoded = self:_EncodeTheme(record)
        if not encoded then
            return false, "failed to encode theme"
        end
        local ok, writeErr = SafeWriteFile(self.Folder .. "/themes/" .. newClean .. ".json", encoded)
        if not ok then
            return false, tostring(writeErr or "write error")
        end
        SafeDeleteFile(self.Folder .. "/themes/" .. oldClean .. ".json")
        local defaultPath = self.Folder .. "/themes/default.txt"
        local currentDefault = SafeReadFile(defaultPath)
        if type(currentDefault) == "string" and TrimString(currentDefault) == oldClean then
            SafeWriteFile(defaultPath, newClean)
        end
        if self.CurrentThemeName == oldClean then
            self.CurrentThemeName = newClean
        end
        self:_InvalidateCustomCache()
        return true
    end

    function ThemeManager:DuplicateCustomTheme(sourceName, newName)
        if type(sourceName) ~= "string" then
            return false, "no theme selected"
        end
        local sourceClean, err = self:SanitizeThemeName(sourceName)
        if not sourceClean then
            return false, err
        end
        local newClean, newErr = self:SanitizeThemeName(newName)
        if not newClean then
            return false, newErr
        end
        if sourceClean == newClean then
            return false, "theme names are identical"
        end
        local data = self:ReadCustomThemeFile(sourceClean)
        if not data then
            return false, "invalid file"
        end
        local record = self:NormalizeThemeRecord(data)
        if not record then
            return false, "invalid theme data"
        end
        if not self:HasFilesystem() then
            return false, "filesystem is unavailable"
        end
        self:BuildFolderTree()
        record.Name = newClean
        local encoded = self:_EncodeTheme(record)
        if not encoded then
            return false, "failed to encode theme"
        end
        local ok, writeErr = SafeWriteFile(self.Folder .. "/themes/" .. newClean .. ".json", encoded)
        if not ok then
            return false, tostring(writeErr or "write error")
        end
        self:_InvalidateCustomCache()
        return true
    end

    function ThemeManager:SaveDefault(theme)
        if type(theme) ~= "string" or TrimString(theme) == "" then
            return false, "invalid theme name"
        end
        if not self:HasFilesystem() then
            return false, "filesystem is unavailable"
        end
        self:BuildFolderTree()
        local ok, writeErr = SafeWriteFile(self.Folder .. "/themes/default.txt", TrimString(theme))
        if not ok then
            return false, tostring(writeErr or "write error")
        end
        self.DefaultTheme = TrimString(theme)
        return true
    end

    function ThemeManager:ClearDefault()
        if not self:HasFilesystem() then
            return false, "filesystem is unavailable"
        end
        local path = self.Folder .. "/themes/default.txt"
        if SafeFileExists(path) then
            if not SafeDeleteFile(path) then
                return false, "delete file error"
            end
        end
        self.DefaultTheme = nil
        return true
    end

    function ThemeManager:SetDefaultTheme(theme)
        assert(self.Library, "Must set ThemeManager.Library first!")
        if type(theme) == "string" then
            local clean, err = self:SanitizeThemeName(theme, true)
            if not clean then
                return false, err
            end
            return self:SaveDefault(clean)
        end
        if type(theme) ~= "table" then
            return false, "expected a theme table or name"
        end
        local record, err = self:NormalizeThemeRecord(theme)
        if not record then
            return false, err
        end
        if not self:HasFilesystem() then
            return false, "filesystem is unavailable"
        end
        if not self.Baseline then
            self:CaptureBaseline()
        end
        self:BuildFolderTree()
        local encoded = self:_EncodeTheme(record)
        if not encoded then
            return false, "failed to encode theme"
        end
        local path = self.Folder .. "/themes/" .. DEFAULT_THEME_FILE
        local ok, writeErr = SafeWriteFile(path, encoded)
        if not ok then
            return false, tostring(writeErr or "write error")
        end
        self:SaveDefault(DEFAULT_THEME_NAME)
        local applied, applyErr = self:ApplyThemeRecord(record, {
            Name = DEFAULT_THEME_NAME,
            Source = "default",
        })
        if not applied then
            return false, applyErr
        end
        return true
    end

    function ThemeManager:LoadDefault()
        local theme = nil
        if self:HasFilesystem() then
            local content = SafeReadFile(self.Folder .. "/themes/default.txt")
            if type(content) == "string" then
                theme = TrimString(content)
            end
        end
        if theme == "" then
            theme = nil
        end
        if theme and not self:GetThemeRecord(theme) then
            theme = nil
        end
        if not theme and type(self.DefaultTheme) == "string" and self:GetThemeRecord(self.DefaultTheme) then
            theme = self.DefaultTheme
        end
        if not theme then
            theme = "Default"
        end
        if self.ModeConfig and self.ModeConfig.Mode == "Auto" then
            self:ResolveAutoMode()
            return self.CurrentThemeName or theme
        end
        self:ApplyTheme(theme, { Source = "default" })
        return theme
    end

    --// Export / import \\--
    function ThemeManager:_OrderedColorKeys(colors)
        local keys = {}
        local seen = {}
        for _, key in ipairs(PALETTE_ORDER) do
            if colors[key] then
                keys[#keys + 1] = key
                seen[key] = true
            end
        end
        local extra = {}
        for key in pairs(colors) do
            if type(key) == "string" and not seen[key] then
                extra[#extra + 1] = key
            end
        end
        table.sort(extra)
        for _, key in ipairs(extra) do
            keys[#keys + 1] = key
        end
        return keys
    end

    function ThemeManager:_EncodeTheme(record, pretty)
        if type(record) ~= "table" then
            return nil
        end
        local out = {}
        for key, value in pairs(record) do
            out[key] = value
        end
        out.Version = 2
        out.Colors = out.Colors or {}
        for _, field in ipairs(LEGACY_FIELDS) do
            if out.Colors[field] then
                out[field] = out.Colors[field]
            end
        end
        if pretty then
            local ok, text = pcall(PrettyJson, out, 0)
            if ok and type(text) == "string" then
                return text
            end
        end
        local ok, encoded = pcall(HttpService.JSONEncode, HttpService, out)
        if ok and type(encoded) == "string" then
            return encoded
        end
        return nil
    end

    function ThemeManager:_EncodePalette(record)
        local colors = record.Colors or {}
        local lines = {}
        for _, key in ipairs(self:_OrderedColorKeys(colors)) do
            lines[#lines + 1] = key .. "=#" .. colors[key]
        end
        if record.FontFace then
            lines[#lines + 1] = "FontFace=" .. record.FontFace
        end
        return table.concat(lines, "\n")
    end

    function ThemeManager:_EncodeHexList(record)
        local colors = record.Colors or {}
        local lines = {}
        for _, key in ipairs(self:_OrderedColorKeys(colors)) do
            lines[#lines + 1] = "#" .. colors[key]
        end
        return table.concat(lines, "\n")
    end

    function ThemeManager:ExportTheme(name, opts)
        opts = opts or {}
        if type(name) ~= "string" or name == "" then
            return false, "no theme selected"
        end
        local record = nil
        local data = self:ReadCustomThemeFile(name)
        if data then
            record = self:NormalizeThemeRecord(data)
        end
        if not record then
            record = self:GetThemeRecord(name)
        end
        if not record then
            return false, "invalid file"
        end
        local format = type(opts.Format) == "string" and opts.Format:lower() or "json"
        local encoded = nil
        if format == "pretty" then
            encoded = self:_EncodeTheme(record, true)
        elseif format == "palette" then
            encoded = self:_EncodePalette(record)
        elseif format == "hexlist" then
            encoded = self:_EncodeHexList(record)
        else
            encoded = self:_EncodeTheme(record, false)
        end
        if not encoded then
            return false, "failed to encode theme"
        end
        return true, encoded
    end

    function ThemeManager:_ParseColorLiteral(raw)
        if type(raw) ~= "string" then
            return nil
        end
        local value = TrimString(raw)
        value = value:gsub('^["\']+', ""):gsub('["\',;%s]+$', "")
        if value == "" then
            return nil
        end
        local hex = ParseHex(value)
        if hex then
            return hex
        end
        local inner = value:match("^Color3%.fromHex%((.-)%)$")
        if inner then
            return ParseHex(inner)
        end
        local r, g, b = value:match("^Color3%.fromRGB%(%s*([%d%.]+)%s*,%s*([%d%.]+)%s*,%s*([%d%.]+)%s*%)$")
        if r then
            local ok, color = pcall(Color3.fromRGB, tonumber(r), tonumber(g), tonumber(b))
            if ok and IsColor3(color) then
                return color:ToHex()
            end
        end
        r, g, b = value:match("^Color3%.new%(%s*([%d%.]+)%s*,%s*([%d%.]+)%s*,%s*([%d%.]+)%s*%)$")
        if r then
            local ok, color = pcall(Color3.new, tonumber(r), tonumber(g), tonumber(b))
            if ok and IsColor3(color) then
                return color:ToHex()
            end
        end
        r, g, b = value:match("^%{?%s*([%d%.]+)%s*,%s*([%d%.]+)%s*,%s*([%d%.]+)%s*%}?$")
        if r then
            local rn, gn, bn = tonumber(r), tonumber(g), tonumber(b)
            if rn <= 1 and gn <= 1 and bn <= 1 and value:find("%.") then
                local ok, color = pcall(Color3.new, rn, gn, bn)
                if ok and IsColor3(color) then
                    return color:ToHex()
                end
            end
            local ok, color = pcall(Color3.fromRGB, rn, gn, bn)
            if ok and IsColor3(color) then
                return color:ToHex()
            end
        end
        return nil
    end

    function ThemeManager:ParseThemeData(data)
        if type(data) ~= "string" then
            return nil, "theme data must be a string"
        end
        local trimmed = TrimString(data)
        if trimmed == "" then
            return nil, "no theme data provided"
        end
        if trimmed:sub(1, 1) == "{" then
            local decoded = SafeJsonDecode(trimmed)
            if type(decoded) ~= "table" then
                return nil, "invalid JSON data"
            end
            return self:NormalizeThemeRecord(decoded)
        end

        local colors = {}
        local fontFace = nil
        local hexList = {}
        for line in trimmed:gmatch("[^\r\n]+") do
            line = TrimString(line)
            if line == "" or line:sub(1, 1) == "-" or line:sub(1, 2) == "//" or line:sub(1, 1) == ";" then
                continue
            end
            local key, value = line:match("^([%a_][%w_]*)%s*[=:]%s*(.+)$")
            if key then
                if key == "FontFace" then
                    local face = TrimString(value):gsub('^["\']', ""):gsub('["\']$', "")
                    if IsValidFontName(face) then
                        fontFace = face
                    end
                elseif key ~= "Version" and key ~= "Name" then
                    local hex = self:_ParseColorLiteral(value)
                    if hex then
                        colors[key] = hex
                    end
                end
            else
                for token in line:gmatch("[^,;%s]+") do
                    local hex = self:_ParseColorLiteral(token)
                    if hex then
                        hexList[#hexList + 1] = hex
                    end
                end
            end
        end

        if next(colors) == nil and #hexList > 0 then
            local order = { "BackgroundColor", "MainColor", "AccentColor", "OutlineColor", "FontColor" }
            for index, hex in ipairs(hexList) do
                local key = order[index]
                if key then
                    colors[key] = hex
                end
            end
        end
        if next(colors) == nil then
            return nil, "no valid colors found"
        end
        return self:NormalizeThemeRecord({ Colors = colors, FontFace = fontFace })
    end

    function ThemeManager:ImportTheme(themeData)
        if not self.Library then
            return false, "no library set"
        end
        local record, err = self:ParseThemeData(themeData)
        if not record then
            return false, err
        end
        local ok, applyErr = self:ApplyThemeRecord(record, {
            Name = self.CurrentThemeName,
            Silent = true,
            Source = "import",
        })
        if not ok then
            return false, applyErr
        end
        self:_FireChanged({ Name = self.CurrentThemeName, Source = "import", Record = record })
        return true
    end

    function ThemeManager:ExportToClipboard(name, opts)
        local ok, data = self:ExportTheme(name, opts)
        if not ok then
            return false, data
        end
        if type(setclipboard) ~= "function" then
            return false, "clipboard is unavailable"
        end
        local copied = pcall(setclipboard, data)
        if not copied then
            return false, "failed to copy to clipboard"
        end
        return true, data
    end

    function ThemeManager:ImportFromClipboard()
        if type(getclipboard) ~= "function" then
            return false, "clipboard is unavailable"
        end
        local ok, data = pcall(getclipboard)
        if not ok or type(data) ~= "string" or TrimString(data) == "" then
            return false, "clipboard is empty"
        end
        return self:ImportTheme(data)
    end

    function ThemeManager:ImportThemeFile(path)
        if type(path) ~= "string" or TrimString(path) == "" then
            return false, "no file path provided"
        end
        local ok, content = pcall(readfile, TrimString(path))
        if not ok or type(content) ~= "string" then
            return false, "failed to read file"
        end
        return self:ImportTheme(content)
    end

    --// Procedural themes \\--
    function ThemeManager:GenerateTheme(opts)
        opts = opts or {}
        local base = type(opts.Base) == "string" and opts.Base:lower() or "dark"
        local accent = NormalizeColor(opts.Accent)
        if not accent then
            if opts.Seed ~= nil then
                pcall(math.randomseed, tonumber(opts.Seed) or 1)
            end
            accent = Color3.fromHSV(math.random(), 0.65, 0.95)
        end
        local harmony = type(opts.Harmony) == "string" and opts.Harmony:lower() or nil
        local h, s, v = accent:ToHSV()
        local function shift(amount)
            return Color3.fromHSV((h + amount) % 1, s, v)
        end
        local accentAlt = accent
        if harmony == "complementary" then
            accentAlt = shift(0.5)
        elseif harmony == "triadic" then
            accentAlt = shift(1 / 3)
        elseif harmony == "analogous" then
            accentAlt = shift(0.0833)
        elseif harmony == "monochrome" then
            accentAlt = Color3.fromHSV(h, ClampNumber(s * 0.5, 0, 1), v)
        end

        local bg, main, outline, font
        if base == "light" then
            bg = Color3.fromHSV(h, ClampNumber(s * 0.06, 0, 0.1), 0.985)
            main = Color3.fromHSV(h, ClampNumber(s * 0.08, 0, 0.12), 0.94)
            outline = Color3.fromHSV(h, ClampNumber(s * 0.12, 0, 0.18), 0.85)
            font = Color3.fromHSV(h, ClampNumber(s * 0.25, 0, 0.3), 0.16)
        else
            bg = Color3.fromHSV(h, ClampNumber(s * 0.25, 0, 0.3), 0.075)
            main = Color3.fromHSV(h, ClampNumber(s * 0.22, 0, 0.28), 0.115)
            outline = Color3.fromHSV(h, ClampNumber(s * 0.2, 0, 0.25), 0.22)
            font = Color3.fromHSV(h, ClampNumber(s * 0.08, 0, 0.08), 0.96)
        end

        local colors = {
            BackgroundColor = bg:ToHex(),
            MainColor = main:ToHex(),
            OutlineColor = outline:ToHex(),
            FontColor = font:ToHex(),
            AccentColor = accent:ToHex(),
            AccentHoverColor = (base == "light" and ColorLib.Darken(accent, 0.1) or ColorLib.Lighten(accent, 0.14)):ToHex(),
            AccentPressedColor = ColorLib.Darken(accent, 0.18):ToHex(),
            AccentMutedColor = ColorLib.Mix(accent, main, 0.55):ToHex(),
            RedColor = Color3.fromRGB(255, 86, 86):ToHex(),
            BlueColor = Color3.fromRGB(86, 156, 255):ToHex(),
            DestructiveColor = Color3.fromRGB(220, 56, 56):ToHex(),
        }
        if harmony then
            colors.AccentAltColor = accentAlt:ToHex()
        end
        return self:NormalizeThemeRecord({
            Colors = colors,
            FontFace = opts.FontFace,
            Window = opts.Window,
            Background = opts.Background,
        })
    end

    function ThemeManager:AutoCompleteTheme(partial)
        partial = partial or {}
        local base = partial.Base
        if type(base) ~= "string" then
            local bg = nil
            if type(partial.Colors) == "table" then
                bg = NormalizeColor(partial.Colors.BackgroundColor)
            end
            if not bg then
                bg = NormalizeColor(partial.BackgroundColor)
            end
            base = (bg and ColorLib.IsLight(bg)) and "light" or "dark"
        end
        local accent = partial.Accent
        if not accent and type(partial.Colors) == "table" then
            accent = partial.Colors.AccentColor
        end
        if not accent then
            accent = partial.AccentColor
        end
        local generated = self:GenerateTheme({
            Base = base,
            Accent = accent,
            Harmony = partial.Harmony,
            FontFace = partial.FontFace,
            Window = partial.Window,
            Background = partial.Background,
        })
        local provided = self:NormalizeThemeRecord(partial)
        if provided and generated then
            for key, value in pairs(provided.Colors or {}) do
                generated.Colors[key] = value
            end
            if provided.FontFace then
                generated.FontFace = provided.FontFace
            end
            if provided.Window and next(provided.Window) then
                generated.Window = provided.Window
            end
            if provided.Background and next(provided.Background) then
                generated.Background = provided.Background
            end
        end
        return generated
    end

    ThemeManager.HarmonizeTheme = ThemeManager.AutoCompleteTheme

    --// Random / cycle \\--
    function ThemeManager:RandomTheme(opts)
        opts = opts or {}
        local filter = {}
        local source = opts.Source
        if source == "BuiltIn" or source == "builtin" then
            filter.Source = "builtin"
        elseif source == "Dark" then
            filter.Category = "Dark"
        elseif source == "Light" then
            filter.Category = "Light"
        elseif source == "Custom" then
            filter.Category = "Custom"
        elseif source == "Registered" then
            filter.Category = "Registered"
        end
        if opts.Procedural then
            local record = self:GenerateTheme({
                Base = opts.Base or (math.random() < 0.5 and "dark" or "light"),
                Harmony = opts.Harmony,
            })
            if record then
                local ok = self:ApplyThemeRecord(record, { Name = "Random", Source = "random" })
                if ok then
                    return "Random"
                end
            end
        end
        local metas = self:ListThemes(filter)
        local pool = {}
        for _, meta in ipairs(metas) do
            if not (opts.AvoidCurrent and meta.Name == self.CurrentThemeName) then
                pool[#pool + 1] = meta.Name
            end
        end
        if #pool == 0 then
            for _, meta in ipairs(metas) do
                pool[#pool + 1] = meta.Name
            end
        end
        if #pool == 0 then
            return nil
        end
        local choice = pool[math.random(1, #pool)]
        local ok = self:ApplyTheme(choice)
        if ok then
            return choice
        end
        return nil
    end

    function ThemeManager:CycleTheme(direction)
        direction = direction == -1 and -1 or 1
        local metas = self:ListThemes()
        if #metas == 0 then
            return nil
        end
        local index = 1
        for i, meta in ipairs(metas) do
            if meta.Name == self.CurrentThemeName then
                index = i
                break
            end
        end
        local nextIndex = ((index - 1 + direction) % #metas) + 1
        local name = metas[nextIndex].Name
        local ok = self:ApplyTheme(name)
        if ok then
            return name
        end
        return nil
    end

    function ThemeManager:ShuffleThemes()
        self._ShuffleMode = not self._ShuffleMode
        if self._GalleryHolder then
            pcall(function()
                self:_RebuildGallery()
            end)
        end
        return self._ShuffleMode
    end

    --// Auto light/dark mode \\--
    function ThemeManager:_CurrentHour()
        local hour = nil
        pcall(function()
            local now = DateTime.now()
            local localTime = now:ToLocalTime()
            hour = localTime.Hour
        end)
        if not IsFiniteNumber(hour) then
            local ok, t = pcall(function()
                return os.date("*t")
            end)
            if ok and type(t) == "table" and IsFiniteNumber(t.hour) then
                hour = t.hour
            end
        end
        if IsFiniteNumber(hour) then
            return hour
        end
        return 12
    end

    function ThemeManager:LoadModeConfig()
        local config = {
            Mode = "Dark",
            DayTheme = self.DEFAULT_DAY_THEME,
            NightTheme = self.DEFAULT_NIGHT_THEME,
            DayStart = 7,
            NightStart = 19,
        }
        if self:HasFilesystem() then
            local content = SafeReadFile(self.Folder .. "/themes/" .. MODE_FILE)
            local decoded = SafeJsonDecode(content)
            if type(decoded) == "table" then
                if type(decoded.Mode) == "string" and ({ Dark = true, Light = true, Auto = true })[decoded.Mode] then
                    config.Mode = decoded.Mode
                end
                if type(decoded.DayTheme) == "string" and decoded.DayTheme ~= "" then
                    config.DayTheme = decoded.DayTheme
                end
                if type(decoded.NightTheme) == "string" and decoded.NightTheme ~= "" then
                    config.NightTheme = decoded.NightTheme
                end
                if IsFiniteNumber(decoded.DayStart) then
                    config.DayStart = ClampNumber(decoded.DayStart, 0, 23)
                end
                if IsFiniteNumber(decoded.NightStart) then
                    config.NightStart = ClampNumber(decoded.NightStart, 0, 23)
                end
            end
        end
        self.ModeConfig = config
        self.Mode = config.Mode
    end

    function ThemeManager:SaveModeConfig()
        if not self:HasFilesystem() then
            return false
        end
        self:BuildFolderTree()
        local ok, encoded = pcall(HttpService.JSONEncode, HttpService, self.ModeConfig or {})
        if not ok or type(encoded) ~= "string" then
            return false
        end
        local written = SafeWriteFile(self.Folder .. "/themes/" .. MODE_FILE, encoded)
        return written
    end

    function ThemeManager:GetMode()
        return (self.ModeConfig and self.ModeConfig.Mode) or self.Mode or "Dark"
    end

    function ThemeManager:GetModeConfig()
        return ShallowCopy(self.ModeConfig)
    end

    function ThemeManager:_ScheduleAutoRefresh()
        self._AutoToken = (self._AutoToken or 0) + 1
        local token = self._AutoToken
        if not (task and type(task.delay) == "function") then
            return
        end
        local config = self.ModeConfig or {}
        local hour = self:_CurrentHour()
        local dayStart = tonumber(config.DayStart) or 7
        local nightStart = tonumber(config.NightStart) or 19
        local nextHour
        if hour < dayStart then
            nextHour = dayStart
        elseif hour < nightStart then
            nextHour = nightStart
        else
            nextHour = dayStart + 24
        end
        local waitSeconds = math.max(30, (nextHour - hour) * 3600)
        pcall(task.delay, waitSeconds, function()
            if self._AutoToken ~= token then
                return
            end
            if self.ModeConfig and self.ModeConfig.Mode == "Auto" then
                pcall(function()
                    self:ResolveAutoMode()
                end)
            end
        end)
    end

    function ThemeManager:ResolveAutoMode()
        local config = self.ModeConfig or {}
        if config.Mode ~= "Auto" then
            return false
        end
        local hour = self:_CurrentHour()
        local dayStart = tonumber(config.DayStart) or 7
        local nightStart = tonumber(config.NightStart) or 19
        local isDay
        if dayStart <= nightStart then
            isDay = hour >= dayStart and hour < nightStart
        else
            isDay = hour >= dayStart or hour < nightStart
        end
        local target = isDay and (config.DayTheme or self.DEFAULT_DAY_THEME) or (config.NightTheme or self.DEFAULT_NIGHT_THEME)
        if target and self:GetThemeRecord(target) then
            if self.CurrentThemeName ~= target then
                self:ApplyTheme(target, { Source = "auto" })
            end
        end
        self:_ScheduleAutoRefresh()
        return true, target
    end

    function ThemeManager:SetMode(mode, opts)
        opts = opts or {}
        local normalized = nil
        if type(mode) == "string" then
            local lower = mode:lower()
            if lower == "dark" then
                normalized = "Dark"
            elseif lower == "light" then
                normalized = "Light"
            elseif lower == "auto" then
                normalized = "Auto"
            end
        end
        if not normalized then
            return false, "invalid mode"
        end
        local previous = self.ModeConfig or {}
        self.ModeConfig = {
            Mode = normalized,
            DayTheme = type(opts.DayTheme) == "string" and opts.DayTheme or previous.DayTheme or self.DEFAULT_DAY_THEME,
            NightTheme = type(opts.NightTheme) == "string" and opts.NightTheme or previous.NightTheme or self.DEFAULT_NIGHT_THEME,
            DayStart = IsFiniteNumber(opts.DayStart) and opts.DayStart or previous.DayStart or 7,
            NightStart = IsFiniteNumber(opts.NightStart) and opts.NightStart or previous.NightStart or 19,
        }
        self.Mode = normalized
        self:SaveModeConfig()
        if self._UiBuilt then
            local previousSync = self._Syncing
            self._Syncing = true
            self:_SetControlValue("ThemeManager_ThemeMode", normalized)
            self._Syncing = previousSync
        end
        if normalized == "Auto" then
            self:ResolveAutoMode()
        elseif normalized == "Light" then
            if self.ModeConfig.DayTheme then
                self:ApplyTheme(self.ModeConfig.DayTheme, { Source = "mode" })
            end
        elseif normalized == "Dark" then
            if self.ModeConfig.NightTheme then
                self:ApplyTheme(self.ModeConfig.NightTheme, { Source = "mode" })
            end
        end
        return true
    end

    --// UI control helpers \\--
    function ThemeManager:_ControlValue(index)
        local Library = self.Library
        if not Library then
            return nil
        end
        local control = (Library.Options and Library.Options[index]) or (Library.Toggles and Library.Toggles[index])
        if control then
            return control.Value
        end
        return nil
    end

    function ThemeManager:_SetControlValue(index, value)
        local Library = self.Library
        if not Library or value == nil then
            return
        end
        local control = (Library.Options and Library.Options[index]) or (Library.Toggles and Library.Toggles[index])
        if not control then
            return
        end
        if type(control.SetValue) == "function" then
            pcall(control.SetValue, control, value)
        elseif IsColor3(value) and type(control.SetValueRGB) == "function" then
            pcall(control.SetValueRGB, control, value)
        end
    end

    function ThemeManager:_ReadWindowControls()
        local state = ShallowCopy(self.WindowState or DEFAULT_WINDOW)
        if not self._UiBuilt then
            return state
        end
        local function CopyBool(index, key)
            local value = self:_ControlValue(index)
            if type(value) == "boolean" then
                state[key] = value
            end
        end
        local function CopyNumber(index, key)
            local value = self:_ControlValue(index)
            if IsFiniteNumber(value) then
                state[key] = value
            end
        end
        local function CopyColor(index, key)
            local value = self:_ControlValue(index)
            if IsColor3(value) then
                state[key] = "#" .. value:ToHex()
            end
        end
        CopyBool("ThemeManager_TransparentGUI", "TransparentGUI")
        CopyNumber("ThemeManager_GuiTransparency", "GuiTransparency")
        CopyBool("ThemeManager_WindowGlow", "Glow")
        CopyNumber("ThemeManager_GlowTransparency", "GlowTransparency")
        CopyNumber("ThemeManager_GlowRadius", "GlowRadius")
        CopyBool("ThemeManager_WindowShadow", "Shadow")
        CopyNumber("ThemeManager_ShadowTransparency", "ShadowTransparency")
        CopyNumber("ThemeManager_ShadowSize", "ShadowSize")
        CopyNumber("ThemeManager_ShadowOffsetX", "ShadowOffsetX")
        CopyNumber("ThemeManager_ShadowOffsetY", "ShadowOffsetY")
        CopyBool("ThemeManager_WindowGradient", "Gradient")
        CopyNumber("ThemeManager_GradientRotation", "GradientRotation")
        CopyNumber("ThemeManager_GradientTransparency", "GradientTransparency")
        CopyColor("ThemeManager_GradientFrom", "GradientFrom")
        CopyColor("ThemeManager_GradientTo", "GradientTo")
        return state
    end

    function ThemeManager:_ReadBackgroundControls()
        local state = ShallowCopy(self.BackgroundState or DEFAULT_BACKGROUND)
        if not self._UiBuilt then
            return state
        end
        local visibility = self:_ControlValue("ThemeManager_BgTransparency")
        if IsFiniteNumber(visibility) then
            state.ImageTransparency = ClampNumber(visibility, 0, 1)
        end
        local scale = self:_ControlValue("ThemeManager_BgScale")
        if type(scale) == "string" and SCALE_TYPE_NAMES[scale] then
            state.ScaleType = scale
        end
        return state
    end

    function ThemeManager:_ScheduleVisualUpdate()
        if self._VisualUpdatePending then
            return
        end
        self._VisualUpdatePending = true
        Defer(function()
            self._VisualUpdatePending = false
            pcall(function()
                self:ApplyWindowState(self:_ReadWindowControls())
                self:ApplyBackgroundState(self:_ReadBackgroundControls())
            end)
        end)
    end

    function ThemeManager:SyncControlsFromState(fontFace)
        if not self._UiBuilt then
            return
        end
        local Library = self.Library
        if not Library then
            return
        end
        local previousSync = self._Syncing
        self._Syncing = true
        pcall(function()
            local Options = Library.Options or {}
            for _, key in ipairs(self:GetPaletteKeys()) do
                local option = Options[self:_PaletteControlIndex(key)]
                local color = Library.Scheme[key]
                if option and IsColor3(color) and type(option.SetValueRGB) == "function" then
                    option:SetValueRGB(color)
                end
            end
            local face = fontFace or self:_GetCurrentFontName()
            if Options.FontFace and type(face) == "string" then
                local filterValue = self:_ControlValue("ThemeManager_FontFilter")
                if type(filterValue) == "string" and filterValue ~= "" then
                    self:_SetControlValue("ThemeManager_FontFilter", "")
                    pcall(Options.FontFace.SetValues, Options.FontFace, self.Fonts)
                end
                local values = Options.FontFace.Values
                local exists = false
                if type(values) == "table" then
                    for _, name in pairs(values) do
                        if name == face then
                            exists = true
                            break
                        end
                    end
                end
                if exists then
                    pcall(Options.FontFace.SetValue, Options.FontFace, face)
                end
            end

            local state = self.WindowState or DEFAULT_WINDOW
            self:_SetControlValue("ThemeManager_TransparentGUI", state.TransparentGUI == true)
            self:_SetControlValue("ThemeManager_GuiTransparency", state.GuiTransparency)
            self:_SetControlValue("ThemeManager_WindowGlow", state.Glow == true)
            self:_SetControlValue("ThemeManager_GlowTransparency", state.GlowTransparency)
            self:_SetControlValue("ThemeManager_GlowRadius", state.GlowRadius)
            self:_SetControlValue("ThemeManager_WindowShadow", state.Shadow == true)
            self:_SetControlValue("ThemeManager_ShadowTransparency", state.ShadowTransparency)
            self:_SetControlValue("ThemeManager_ShadowSize", state.ShadowSize)
            self:_SetControlValue("ThemeManager_ShadowOffsetX", state.ShadowOffsetX)
            self:_SetControlValue("ThemeManager_ShadowOffsetY", state.ShadowOffsetY)
            self:_SetControlValue("ThemeManager_WindowGradient", state.Gradient == true)
            self:_SetControlValue("ThemeManager_GradientRotation", state.GradientRotation)
            self:_SetControlValue("ThemeManager_GradientTransparency", state.GradientTransparency)
            local fromColor = self:_ResolveColorReference(state.GradientFrom, "AccentColor")
            if IsColor3(fromColor) then
                self:_SetControlValue("ThemeManager_GradientFrom", fromColor)
            end
            local toColor = self:_ResolveColorReference(state.GradientTo, "BackgroundColor")
            if IsColor3(toColor) then
                self:_SetControlValue("ThemeManager_GradientTo", toColor)
            end

            local background = self.BackgroundState or DEFAULT_BACKGROUND
            self:_SetControlValue("ThemeManager_BgTransparency", background.ImageTransparency)
            self:_SetControlValue("ThemeManager_BgScale", background.ScaleType)

            local mode = (self.ModeConfig and self.ModeConfig.Mode) or "Dark"
            self:_SetControlValue("ThemeManager_ThemeMode", mode)

            local dropdown = Options.ThemeManager_ThemeList
            if dropdown and type(self.CurrentThemeName) == "string" then
                local values = dropdown.Values
                local exists = false
                if type(values) == "table" then
                    for _, name in pairs(values) do
                        if name == self.CurrentThemeName then
                            exists = true
                            break
                        end
                    end
                end
                if exists then
                    pcall(dropdown.SetValue, dropdown, self.CurrentThemeName)
                end
            end
        end)
        self._Syncing = previousSync
        self:_UpdateGalleryHeader()
    end

    function ThemeManager:_SyncThemeListSelection(name)
        local Library = self.Library
        if not (Library and Library.Options) then
            return
        end
        local dropdown = Library.Options.ThemeManager_ThemeList
        if dropdown then
            local values = dropdown.Values
            local exists = false
            if type(values) == "table" then
                for _, value in pairs(values) do
                    if value == name then
                        exists = true
                        break
                    end
                end
            end
            if exists then
                local previousSync = self._Syncing
                self._Syncing = true
                pcall(dropdown.SetValue, dropdown, name)
                self._Syncing = previousSync
            end
        end
        if self._GalleryHolder then
            pcall(function()
                self:_RebuildGallery()
            end)
        end
        self:_UpdateGalleryHeader()
    end

    function ThemeManager:_GetFilter()
        local query = self:_ControlValue("ThemeManager_ThemeSearch")
        local category = self:_ControlValue("ThemeManager_ThemeCategory")
        if type(query) ~= "string" then
            query = ""
        end
        if type(category) ~= "string" then
            category = "All"
        end
        return { Query = TrimString(query), Category = category }
    end

    function ThemeManager:_RefreshThemeList(selectName)
        local Library = self.Library
        if not Library then
            return
        end
        local filter = self:_GetFilter()
        if self._GalleryHolder and not self:_GalleryExpanded() then
            local activeFilter = filter.Query ~= "" or (type(filter.Category) == "string" and filter.Category ~= "" and filter.Category ~= "All")
            if activeFilter then
                self:_SetGalleryExpanded(true)
            end
        end
        local metas = self:ListThemes(filter)
        local names = {}
        for _, meta in ipairs(metas) do
            names[#names + 1] = meta.Name
        end
        local dropdown = Library.Options and Library.Options.ThemeManager_ThemeList
        if dropdown then
            local previousSync = self._Syncing
            self._Syncing = true
            pcall(dropdown.SetValues, dropdown, names)
            local target = selectName or self.CurrentThemeName
            if target and table.find(names, target) then
                pcall(dropdown.SetValue, dropdown, target)
            end
            self._Syncing = previousSync
        end
        self:_RebuildGallery(metas)
    end

    function ThemeManager:_RefreshCustomDropdown()
        local Library = self.Library
        if not (Library and Library.Options) then
            return
        end
        local dropdown = Library.Options.ThemeManager_CustomThemeList
        if not dropdown then
            return
        end
        local names = self:ReloadCustomThemes()
        local previousSync = self._Syncing
        self._Syncing = true
        pcall(dropdown.SetValues, dropdown, names)
        pcall(dropdown.SetValue, dropdown, nil)
        self._Syncing = previousSync
        self:_UpdateGalleryHeader()
    end

    function ThemeManager:_GalleryExpanded()
        local Library = self.Library
        local toggle = Library and Library.Toggles and Library.Toggles.ThemeManager_ThemeGalleryExpanded
        if toggle then
            return toggle.Value == true
        end
        return false
    end

    function ThemeManager:_UpdateGalleryHeader(count)
        if count == nil then
            count = self._GalleryCount
        end
        local name = self.CurrentThemeName
        if type(name) ~= "string" or name == "" then
            name = "Default"
        end
        local label = self._GalleryHeaderLabel
        if label and type(label.SetText) == "function" then
            local text = string.format("Current theme: %s", name)
            if type(count) == "number" then
                text = string.format("Current theme: %s (%d theme%s)", name, count, count == 1 and "" or "s")
            end
            pcall(label.SetText, label, text)
        end
        local Library = self.Library
        local toggle = Library and Library.Toggles and Library.Toggles.ThemeManager_ThemeGalleryExpanded
        if toggle and type(toggle.SetText) == "function" then
            local text = "Browse Themes"
            if toggle.Value == true then
                text = "Hide Theme Gallery"
            elseif type(count) == "number" then
                text = string.format("Browse Themes (%d)", count)
            end
            pcall(toggle.SetText, toggle, text)
        end
    end

    function ThemeManager:_SetGalleryExpanded(expanded)
        local Library = self.Library
        local toggle = Library and Library.Toggles and Library.Toggles.ThemeManager_ThemeGalleryExpanded
        local value = expanded == true
        if toggle and type(toggle.SetValue) == "function" then
            if toggle.Value ~= value then
                pcall(toggle.SetValue, toggle, value)
            end
            return
        end
        self:_ApplyGalleryExpanded()
    end

    function ThemeManager:_ApplyGalleryExpanded()
        local holder = self._GalleryHolder
        if not holder then
            return
        end
        local expanded = self:_GalleryExpanded()
        pcall(function()
            holder.Visible = expanded
            holder.AutomaticSize = expanded and Enum.AutomaticSize.Y or Enum.AutomaticSize.None
            holder.Size = expanded and UDim2.new(1, 0, 0, 0) or UDim2.fromOffset(0, 0)
            if not expanded then
                for _, child in ipairs(holder:GetChildren()) do
                    if child:IsA("Frame") or child:IsA("TextButton") then
                        child:Destroy()
                    end
                end
            end
        end)
        if expanded then
            pcall(function()
                self:_RebuildGallery()
            end)
        else
            self:_UpdateGalleryHeader(self._GalleryCount)
            if self._UiGroupbox and type(self._UiGroupbox.Resize) == "function" then
                pcall(self._UiGroupbox.Resize, self._UiGroupbox)
            end
        end
    end

    function ThemeManager:_ResolveFontFace(meta)
        local Library = self.Library
        local record = nil
        pcall(function()
            record = self:GetThemeRecord(meta.Name)
        end)
        if record and type(record.FontFace) == "string" and IsValidFontName(record.FontFace) then
            return Font.fromEnum(Enum.Font[record.FontFace])
        end
        if Library and Library.Scheme and Library.Scheme.Font ~= nil then
            return Library.Scheme.Font
        end
        return Font.fromEnum(Enum.Font.Code)
    end

    function ThemeManager:_CreateSwatchCard(meta)
        local swatch = meta.Swatch or {}
        local background = swatch.Background or Color3.fromRGB(20, 20, 20)
        local main = swatch.Main or Color3.fromRGB(40, 40, 40)
        local accent = swatch.Accent or Color3.fromRGB(125, 85, 255)
        local outline = swatch.Outline or Color3.fromRGB(60, 60, 60)
        local font = swatch.Font or Color3.new(1, 1, 1)
        local selected = meta.Name == self.CurrentThemeName

        local card = Instance.new("Frame")
        card.Name = "ThemeCard"
        card.BackgroundColor3 = background
        card.BorderSizePixel = 0
        card.Size = UDim2.new(1, 0, 1, 0)
        card.Parent = self._GalleryHolder

        local corner = Instance.new("UICorner")
        corner.CornerRadius = UDim.new(0, 6)
        corner.Parent = card

        local stroke = Instance.new("UIStroke")
        stroke.Color = selected and accent or outline
        stroke.Thickness = selected and 2 or 1
        stroke.Parent = card

        local inner = Instance.new("Frame")
        inner.Name = "MainBar"
        inner.BackgroundColor3 = main
        inner.BorderSizePixel = 0
        inner.Position = UDim2.new(0, 4, 1, -18)
        inner.Size = UDim2.new(1, -8, 0, 14)
        inner.Parent = card

        local innerCorner = Instance.new("UICorner")
        innerCorner.CornerRadius = UDim.new(0, 4)
        innerCorner.Parent = inner

        local pill = Instance.new("Frame")
        pill.Name = "AccentPill"
        pill.BackgroundColor3 = accent
        pill.BorderSizePixel = 0
        pill.Position = UDim2.new(0, 6, 0, 6)
        pill.Size = UDim2.fromOffset(16, 16)
        pill.Parent = card

        local pillCorner = Instance.new("UICorner")
        pillCorner.CornerRadius = UDim.new(1, 0)
        pillCorner.Parent = pill

        local label = Instance.new("TextLabel")
        label.Name = "ThemeName"
        label.BackgroundTransparency = 1
        label.Position = UDim2.new(0, 28, 0, 3)
        label.Size = UDim2.new(1, -32, 0, 22)
        label.Text = meta.Name
        label.TextColor3 = font
        label.TextSize = 13
        label.TextXAlignment = Enum.TextXAlignment.Left
        label.FontFace = self:_ResolveFontFace(meta)
        label.Parent = card

        local click = Instance.new("TextButton")
        click.Name = "Apply"
        click.BackgroundTransparency = 1
        click.Text = ""
        click.Size = UDim2.fromScale(1, 1)
        click.Parent = card
        pcall(function()
            click.MouseButton1Click:Connect(function()
                pcall(function()
                    self:ApplyTheme(meta.Name)
                end)
            end)
        end)
    end

    function ThemeManager:_RebuildGallery(metas)
        if not self._GalleryHolder then
            return
        end
        pcall(function()
            for _, child in ipairs(self._GalleryHolder:GetChildren()) do
                if child:IsA("Frame") or child:IsA("TextButton") then
                    child:Destroy()
                end
            end
        end)
        metas = metas or self:ListThemes(self:_GetFilter())
        self._GalleryCount = #metas
        self:_UpdateGalleryHeader(#metas)
        if not self:_GalleryExpanded() then
            return
        end
        if self._ShuffleMode then
            local copy = {}
            for index, meta in ipairs(metas) do
                copy[index] = meta
            end
            for i = #copy, 2, -1 do
                local j = math.random(1, i)
                copy[i], copy[j] = copy[j], copy[i]
            end
            metas = copy
        end
        local shown = 0
        for _, meta in ipairs(metas) do
            if shown >= 60 then
                break
            end
            local ok = pcall(function()
                self:_CreateSwatchCard(meta)
            end)
            if ok then
                shown = shown + 1
            end
        end
        if self._UiGroupbox and type(self._UiGroupbox.Resize) == "function" then
            pcall(self._UiGroupbox.Resize, self._UiGroupbox)
        end
    end

    function ThemeManager:_BuildThemeGallery(groupbox)
        local container = groupbox and groupbox.Container
        if not container or type(Instance) ~= "table" or type(Instance.new) ~= "function" then
            return false
        end
        local ok, result = pcall(function()
            local holder = Instance.new("Frame")
            holder.Name = "ThemeGallery"
            holder.BackgroundTransparency = 1
            holder.BorderSizePixel = 0
            holder.Size = UDim2.new(1, 0, 0, 0)
            holder.AutomaticSize = Enum.AutomaticSize.Y
            holder.Visible = self:_GalleryExpanded()
            holder.Parent = container

            local grid = Instance.new("UIGridLayout")
            grid.CellSize = UDim2.new(0.5, -4, 0, 46)
            grid.CellPadding = UDim2.fromOffset(8, 8)
            grid.SortOrder = Enum.SortOrder.LayoutOrder
            grid.Parent = holder

            self._GalleryHolder = holder
            return holder
        end)
        if not ok or not result then
            self._GalleryHolder = nil
            return false
        end
        return true
    end

    --// Public entry points \\--
    function ThemeManager:SetLibrary(library)
        self.Library = library
        if library then
            if not self.Baseline then
                self:CaptureBaseline()
            end
            if not self.ModeConfig then
                self:LoadModeConfig()
            end
            if not self._CustomThemeCache then
                self:ReloadCustomThemes()
            end
        end
    end

    --// GUI \\--
    function ThemeManager:CreateOptions(groupbox)
        assert(self.Library, "Must set ThemeManager.Library first!")
        if self._UiBuilt or not groupbox then
            return self._UiGroupbox
        end
        local Library = self.Library
        if not self.Baseline then
            self:CaptureBaseline()
        end
        if not self.ModeConfig then
            self:LoadModeConfig()
        end
        self._UiGroupbox = groupbox
        self._UiBuilt = true
        self._Syncing = true

        local function Guarded(fn)
            return function(...)
                if self._Syncing or self._Applying then
                    return
                end
                pcall(fn, ...)
            end
        end

        local function AddColorRow(key, label)
            local controlIndex = self:_PaletteControlIndex(key)
            local default = Library.Scheme[key]
            if not IsColor3(default) then
                default = Color3.new(1, 1, 1)
            end
            if type(groupbox.AddLabel) == "function" then
                groupbox:AddLabel(label):AddColorPicker(controlIndex, { Default = default })
            end
        end

        --// Palette \\--
        AddColorRow("BackgroundColor", "Background Color")
        AddColorRow("MainColor", "Main Color")
        AddColorRow("AccentColor", "Accent Color")
        AddColorRow("OutlineColor", "Outline Color")
        AddColorRow("FontColor", "Font Color")
        for _, key in ipairs(self:GetPaletteKeys()) do
            if not LEGACY_FIELDS_SET[key] then
                AddColorRow(key, PALETTE_LABELS[key] or EXTRA_PALETTE_LABELS[key] or key)
            end
        end

        groupbox:AddDropdown("FontFace", { Text = "Font Face:", Default = self:_GetCurrentFontName(), Values = self.Fonts })
        groupbox:AddInput("ThemeManager_FontFilter", { Text = "Filter Fonts:", Placeholder = "Type to filter fonts" })

        --// Window visuals \\--
        groupbox:AddDivider()
        groupbox:AddLabel("Window Style", true)
        groupbox:AddToggle("ThemeManager_TransparentGUI", { Text = "Transparent GUI", Default = false })
        groupbox:AddSlider("ThemeManager_GuiTransparency", {
            Text = "GUI Opacity",
            Default = DEFAULT_WINDOW.GuiTransparency,
            Min = 0,
            Max = 0.95,
            Rounding = 2,
        })
        groupbox:AddToggle("ThemeManager_WindowGlow", { Text = "Window Glow", Default = false })
        groupbox:AddSlider("ThemeManager_GlowTransparency", {
            Text = "Glow Transparency",
            Default = DEFAULT_WINDOW.GlowTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
        })
        groupbox:AddSlider("ThemeManager_GlowRadius", {
            Text = "Glow Radius",
            Default = DEFAULT_WINDOW.GlowRadius,
            Min = 0,
            Max = 96,
            Rounding = 0,
        })
        groupbox:AddToggle("ThemeManager_WindowShadow", { Text = "Window Shadow", Default = true })
        groupbox:AddSlider("ThemeManager_ShadowTransparency", {
            Text = "Shadow Transparency",
            Default = DEFAULT_WINDOW.ShadowTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
        })
        groupbox:AddSlider("ThemeManager_ShadowSize", {
            Text = "Shadow Size",
            Default = DEFAULT_WINDOW.ShadowSize,
            Min = 0,
            Max = 96,
            Rounding = 0,
        })
        groupbox:AddSlider("ThemeManager_ShadowOffsetX", {
            Text = "Shadow Offset X",
            Default = DEFAULT_WINDOW.ShadowOffsetX,
            Min = -48,
            Max = 48,
            Rounding = 0,
        })
        groupbox:AddSlider("ThemeManager_ShadowOffsetY", {
            Text = "Shadow Offset Y",
            Default = DEFAULT_WINDOW.ShadowOffsetY,
            Min = -48,
            Max = 48,
            Rounding = 0,
        })
        groupbox:AddToggle("ThemeManager_WindowGradient", { Text = "Window Gradient", Default = false })
        groupbox:AddLabel("Gradient From"):AddColorPicker("ThemeManager_GradientFrom", {
            Default = Library.Scheme.AccentColor,
        })
        groupbox:AddLabel("Gradient To"):AddColorPicker("ThemeManager_GradientTo", {
            Default = Library.Scheme.BackgroundColor,
        })
        groupbox:AddSlider("ThemeManager_GradientRotation", {
            Text = "Gradient Rotation",
            Default = DEFAULT_WINDOW.GradientRotation,
            Min = 0,
            Max = 360,
            Rounding = 0,
        })
        groupbox:AddSlider("ThemeManager_GradientTransparency", {
            Text = "Gradient Transparency",
            Default = 0,
            Min = 0,
            Max = 1,
            Rounding = 2,
        })

        --// Background image \\--
        groupbox:AddDivider()
        groupbox:AddLabel("Background Image", true)
        groupbox:AddInput("ThemeManager_BackgroundImage", {
            Text = "Image (id or URL):",
            Placeholder = "rbxassetid:// or https://",
        })
        groupbox:AddButton("Apply Background", Guarded(function()
            local value = self:_ControlValue("ThemeManager_BackgroundImage")
            if type(value) ~= "string" then
                value = ""
            end
            self.BackgroundState.Image = TrimString(value)
            self:ApplyBackgroundState(self:_ReadBackgroundControls())
        end)):AddButton("Clear Background", Guarded(function()
            self.BackgroundState.Image = ""
            self:_SetControlValue("ThemeManager_BackgroundImage", "")
            self:ApplyBackgroundState(self:_ReadBackgroundControls())
        end))
        groupbox:AddSlider("ThemeManager_BgTransparency", {
            Text = "Background Visibility",
            Default = DEFAULT_BACKGROUND.ImageTransparency,
            Min = 0,
            Max = 1,
            Rounding = 2,
        })
        groupbox:AddDropdown("ThemeManager_BgScale", {
            Text = "Background Fit:",
            Default = "Stretch",
            Values = { "Stretch", "Fit", "Crop", "Tile" },
        })

        --// Theme library \\--
        groupbox:AddDivider()
        local initialMetas = self:ListThemes()
        local initialNames = {}
        for _, meta in ipairs(initialMetas) do
            initialNames[#initialNames + 1] = meta.Name
        end
        self._GalleryCount = #initialMetas
        groupbox:AddInput("ThemeManager_ThemeSearch", { Text = "Search Themes:", Placeholder = "e.g. nord, light, catppuccin" })
        groupbox:AddDropdown("ThemeManager_ThemeCategory", {
            Text = "Category:",
            Values = { "All", "Dark", "Light", "Custom", "Registered" },
            Default = "All",
        })
        groupbox:AddDropdown("ThemeManager_ThemeList", { Text = "Theme List:", Values = initialNames, Default = 1 })

        local function ExpectedString(index)
            local value = self:_ControlValue(index)
            if type(value) == "string" then
                return value
            end
            return nil
        end

        local function SelectedCustomName()
            local value = ExpectedString("ThemeManager_CustomThemeList")
            if value ~= "" then
                return value
            end
            return nil
        end

        groupbox:AddButton("Set as Default", Guarded(function()
            local name = ExpectedString("ThemeManager_ThemeList")
            if not name then
                self:Notify("Warning", "No theme selected.")
                return
            end
            local ok, err = self:SaveDefault(name)
            if not ok then
                self:Notify("Error", "Failed to set default: " .. tostring(err) .. ".")
                return
            end
            self:Notify("Success", string.format("Set default theme to %q", name))
        end))
        groupbox:AddButton("Next Theme", Guarded(function()
            self:CycleTheme(1)
        end)):AddButton("Previous Theme", Guarded(function()
            self:CycleTheme(-1)
        end))
        groupbox:AddButton("Random Theme", Guarded(function()
            self:RandomTheme({ AvoidCurrent = true })
        end)):AddButton("Surprise Me", Guarded(function()
            self:RandomTheme({ Procedural = true })
        end))
        self._GalleryHeaderLabel = groupbox:AddLabel(
            string.format("Current theme: %s", type(self.CurrentThemeName) == "string" and self.CurrentThemeName or "Default")
        )
        groupbox:AddToggle("ThemeManager_ThemeGalleryExpanded", {
            Text = "Browse Themes",
            Default = false,
        })
        self:_BuildThemeGallery(groupbox)

        --// Custom themes \\--
        groupbox:AddDivider()
        groupbox:AddLabel("Custom Themes", true)
        groupbox:AddInput("ThemeManager_CustomThemeName", { Text = "Custom Theme Name:", Placeholder = "My Theme" })
        groupbox:AddButton("Create Theme", Guarded(function()
            local name = ExpectedString("ThemeManager_CustomThemeName")
            if not name or TrimString(name) == "" then
                self:Notify("Warning", "Invalid theme name (empty).")
                return
            end
            local ok, err = self:SaveCustomTheme(name)
            if not ok then
                self:Notify("Warning", "Failed to create theme: " .. tostring(err) .. ".")
                return
            end
            self:Notify("Success", string.format("Created theme %q", TrimString(name)))
            self:_RefreshCustomDropdown()
        end))
        groupbox:AddDropdown("ThemeManager_CustomThemeList", {
            Text = "Custom Themes:",
            Values = self:ReloadCustomThemes(),
            AllowNull = true,
            Default = 1,
        })
        groupbox:AddButton("Load", Guarded(function()
            local name = SelectedCustomName()
            if not name then
                self:Notify("Warning", "No theme selected.")
                return
            end
            local ok, err = self:ApplyTheme(name)
            if not ok then
                self:Notify("Error", "Failed to load theme: " .. tostring(err) .. ".")
                return
            end
            self:Notify("Success", string.format("Loaded theme %q", name))
        end)):AddButton("Overwrite", Guarded(function()
            local name = SelectedCustomName()
            if not name then
                self:Notify("Warning", "No theme selected.")
                return
            end
            local ok, err = self:SaveCustomTheme(name)
            if not ok then
                self:Notify("Error", "Failed to overwrite theme: " .. tostring(err) .. ".")
                return
            end
            self:Notify("Success", string.format("Overwrote theme %q", name))
        end))
        groupbox:AddButton({
            Text = "Delete",
            DoubleClick = true,
            Func = Guarded(function()
                local name = SelectedCustomName()
                if not name then
                    self:Notify("Warning", "No theme selected.")
                    return
                end
                local ok, err = self:Delete(name)
                if not ok then
                    self:Notify("Error", "Failed to delete theme: " .. tostring(err) .. ".")
                    return
                end
                self:Notify("Success", string.format("Deleted theme %q", name))
                self:_RefreshCustomDropdown()
            end),
        }):AddButton("Export", Guarded(function()
            local name = SelectedCustomName()
            if not name then
                self:Notify("Warning", "No theme selected.")
                return
            end
            local ok, data = self:ExportToClipboard(name)
            if not ok then
                self:Notify("Error", "Failed to export theme: " .. tostring(data) .. ".")
                return
            end
            self:Notify("Success", string.format("Exported theme %q to clipboard.", name))
        end))
        groupbox:AddButton("Refresh List", Guarded(function()
            self:_RefreshCustomDropdown()
        end))
        groupbox:AddInput("ThemeManager_CustomRename", {
            Text = "New Name (rename/duplicate):",
            Placeholder = "New theme name",
        })
        groupbox:AddButton("Rename", Guarded(function()
            local previous = SelectedCustomName()
            local newName = ExpectedString("ThemeManager_CustomRename")
            if not previous then
                self:Notify("Warning", "No theme selected.")
                return
            end
            local ok, err = self:RenameCustomTheme(previous, newName)
            if not ok then
                self:Notify("Warning", "Rename failed: " .. tostring(err) .. ".")
                return
            end
            self:Notify("Success", string.format("Renamed theme to %q", TrimString(newName)))
            self:_RefreshCustomDropdown()
        end)):AddButton("Duplicate", Guarded(function()
            local source = SelectedCustomName()
            local newName = ExpectedString("ThemeManager_CustomRename")
            if not source then
                self:Notify("Warning", "No theme selected.")
                return
            end
            local ok, err = self:DuplicateCustomTheme(source, newName)
            if not ok then
                self:Notify("Warning", "Duplicate failed: " .. tostring(err) .. ".")
                return
            end
            self:Notify("Success", string.format("Duplicated theme to %q", TrimString(newName)))
            self:_RefreshCustomDropdown()
        end))

        --// Import / export \\--
        groupbox:AddDivider()
        groupbox:AddLabel("Import & Export", true)
        groupbox:AddInput("ThemeManager_ImportThemeData", {
            Text = "Import Theme:",
            Placeholder = "JSON, palette lines, hex list or Color3",
        })
        groupbox:AddButton("Import Theme", Guarded(function()
            local data = ExpectedString("ThemeManager_ImportThemeData")
            if not data or TrimString(data) == "" then
                self:Notify("Warning", "No theme data provided.")
                return
            end
            local ok, err = self:ImportTheme(data)
            if not ok then
                self:Notify("Error", "Failed to import theme: " .. tostring(err) .. ".")
                return
            end
            self:Notify("Success", "Imported theme.")
        end))
        groupbox:AddInput("ThemeManager_ImportThemePath", {
            Text = "Import File Path:",
            Placeholder = "path/to/theme.json",
        })
        groupbox:AddButton("Import File", Guarded(function()
            local path = ExpectedString("ThemeManager_ImportThemePath")
            local ok, err = self:ImportThemeFile(path)
            if not ok then
                self:Notify("Error", "Failed to import file: " .. tostring(err) .. ".")
                return
            end
            self:Notify("Success", "Imported theme from file.")
        end))
        groupbox:AddButton("Import Clipboard", Guarded(function()
            local ok, err = self:ImportFromClipboard()
            if not ok then
                self:Notify("Error", "Clipboard import failed: " .. tostring(err) .. ".")
                return
            end
            self:Notify("Success", "Imported theme from clipboard.")
        end)):AddButton("Export Clipboard", Guarded(function()
            local name = self.CurrentThemeName or ExpectedString("ThemeManager_ThemeList")
            if type(name) ~= "string" then
                self:Notify("Warning", "No theme selected.")
                return
            end
            local ok, data = self:ExportToClipboard(name)
            if not ok then
                self:Notify("Error", "Export failed: " .. tostring(data) .. ".")
                return
            end
            self:Notify("Success", string.format("Exported theme %q to clipboard.", name))
        end))
        groupbox:AddButton("Set Default", Guarded(function()
            local name = SelectedCustomName() or self.CurrentThemeName
            if type(name) ~= "string" then
                self:Notify("Warning", "No theme selected.")
                return
            end
            local ok, err = self:SaveDefault(name)
            if not ok then
                self:Notify("Error", "Failed to set default: " .. tostring(err) .. ".")
                return
            end
            self:Notify("Success", string.format("Set default theme to %q", name))
        end)):AddButton({
            Text = "Reset Default",
            DoubleClick = true,
            Func = Guarded(function()
                local ok, err = self:ClearDefault()
                if not ok then
                    self:Notify("Error", "Failed to reset default: " .. tostring(err) .. ".")
                    return
                end
                self:Notify("Success", "Set default theme to nothing")
            end),
        })
        groupbox:AddButton("Reset to Baseline", Guarded(function()
            local ok, err = self:ResetScheme()
            if not ok then
                self:Notify("Error", "Failed to reset: " .. tostring(err) .. ".")
                return
            end
            self:Notify("Success", "Reset colors and visuals to the library baseline.")
        end))

        --// Auto mode & hotkeys \\--
        groupbox:AddDivider()
        groupbox:AddLabel("Auto & Hotkeys", true)
        groupbox:AddDropdown("ThemeManager_ThemeMode", {
            Text = "Theme Mode:",
            Values = { "Dark", "Light", "Auto" },
            Default = "Dark",
        })
        groupbox:AddLabel("Next Theme Hotkey"):AddKeyPicker("ThemeManager_BindNext", {
            Text = "Next Theme",
            Mode = "Press",
            Default = "None",
            Callback = Guarded(function()
                self:CycleTheme(1)
            end),
        })
        groupbox:AddLabel("Random Theme Hotkey"):AddKeyPicker("ThemeManager_BindRandom", {
            Text = "Random Theme",
            Mode = "Press",
            Default = "None",
            Callback = Guarded(function()
                self:RandomTheme({ AvoidCurrent = true })
            end),
        })

        self._Syncing = false

        --// Wiring \\--
        for _, key in ipairs(self:GetPaletteKeys()) do
            local option = Library.Options[self:_PaletteControlIndex(key)]
            if option and type(option.OnChanged) == "function" then
                option:OnChanged(Guarded(function()
                    self:_ScheduleUpdate()
                end))
            end
        end

        if Library.Options.FontFace and type(Library.Options.FontFace.OnChanged) == "function" then
            Library.Options.FontFace:OnChanged(Guarded(function(value)
                if type(value) == "string" then
                    self:ApplyFont(value)
                end
            end))
        end

        if Library.Options.ThemeManager_FontFilter and type(Library.Options.ThemeManager_FontFilter.OnChanged) == "function" then
            Library.Options.ThemeManager_FontFilter:OnChanged(Guarded(function(value)
                local filter = TrimString(tostring(value or "")):lower()
                local filtered = {}
                for _, name in ipairs(self.Fonts) do
                    if filter == "" or name:lower():find(filter, 1, true) then
                        filtered[#filtered + 1] = name
                    end
                end
                if #filtered == 0 then
                    filtered = ShallowCopy(self.Fonts)
                end
                local dropdown = Library.Options.FontFace
                if dropdown then
                    local current = dropdown.Value
                    local previousSync = self._Syncing
                    self._Syncing = true
                    pcall(dropdown.SetValues, dropdown, filtered)
                    if current and table.find(filtered, current) then
                        pcall(dropdown.SetValue, dropdown, current)
                    end
                    self._Syncing = previousSync
                end
            end))
        end

        for _, index in ipairs({
            "ThemeManager_TransparentGUI",
            "ThemeManager_GuiTransparency",
            "ThemeManager_WindowGlow",
            "ThemeManager_GlowTransparency",
            "ThemeManager_GlowRadius",
            "ThemeManager_WindowShadow",
            "ThemeManager_ShadowTransparency",
            "ThemeManager_ShadowSize",
            "ThemeManager_ShadowOffsetX",
            "ThemeManager_ShadowOffsetY",
            "ThemeManager_WindowGradient",
            "ThemeManager_GradientFrom",
            "ThemeManager_GradientTo",
            "ThemeManager_GradientRotation",
            "ThemeManager_GradientTransparency",
            "ThemeManager_BgTransparency",
            "ThemeManager_BgScale",
        }) do
            local control = (Library.Toggles and Library.Toggles[index]) or (Library.Options and Library.Options[index])
            if control and type(control.OnChanged) == "function" then
                control:OnChanged(Guarded(function()
                    self:_ScheduleVisualUpdate()
                end))
            end
        end

        if Library.Options.ThemeManager_ThemeList and type(Library.Options.ThemeManager_ThemeList.OnChanged) == "function" then
            Library.Options.ThemeManager_ThemeList:OnChanged(Guarded(function(value)
                if type(value) ~= "string" then
                    return
                end
                self:ApplyTheme(value)
            end))
        end

        local galleryToggle = Library.Toggles and Library.Toggles.ThemeManager_ThemeGalleryExpanded
        if galleryToggle and type(galleryToggle.OnChanged) == "function" then
            galleryToggle:OnChanged(Guarded(function()
                self:_ApplyGalleryExpanded()
            end))
        end

        local searchToken = 0
        if Library.Options.ThemeManager_ThemeSearch and type(Library.Options.ThemeManager_ThemeSearch.OnChanged) == "function" then
            Library.Options.ThemeManager_ThemeSearch:OnChanged(Guarded(function()
                searchToken = searchToken + 1
                local token = searchToken
                Delay(0.15, function()
                    if token ~= searchToken then
                        return
                    end
                    pcall(function()
                        self:_RefreshThemeList()
                    end)
                end)
            end))
        end
        if Library.Options.ThemeManager_ThemeCategory and type(Library.Options.ThemeManager_ThemeCategory.OnChanged) == "function" then
            Library.Options.ThemeManager_ThemeCategory:OnChanged(Guarded(function()
                pcall(function()
                    self:_RefreshThemeList()
                end)
            end))
        end
        if Library.Options.ThemeManager_ThemeMode and type(Library.Options.ThemeManager_ThemeMode.OnChanged) == "function" then
            Library.Options.ThemeManager_ThemeMode:OnChanged(Guarded(function(value)
                if type(value) == "string" then
                    self:SetMode(value)
                end
            end))
        end

        self:SyncControlsFromState()
        self:LoadDefault()
        self.AppliedToTab = true

        Defer(function()
            pcall(function()
                self:ApplyWindowState(self.WindowState)
                self:ApplyBackgroundState(self.BackgroundState)
            end)
        end)

        return groupbox
    end

    function ThemeManager:CreateGroupBox(tab)
        assert(self.Library, "Must set ThemeManager.Library first!")
        return tab:AddLeftGroupbox("Themes", "paintbrush")
    end

    function ThemeManager:AddThemeOptions(tab)
        assert(self.Library, "Must set ThemeManager.Library first!")
        local groupbox = self:CreateGroupBox(tab)
        self:CreateOptions(groupbox)
        return groupbox
    end

    function ThemeManager:ApplyToGroupbox(groupbox)
        assert(self.Library, "Must set ThemeManager.Library first!")
        self:CreateOptions(groupbox)
        return groupbox
    end

    ThemeManager:BuildFolderTree()
end

ThemeManager.SaveTheme = function(self, name, opts)
    return self:SaveCustomTheme(name, opts)
end
ThemeManager.LoadTheme = function(self, name, opts)
    return self:ApplyTheme(name, opts)
end
ThemeManager.RefreshCustomThemes = function(self)
    return self:ReloadCustomThemes()
end
ThemeManager.GetThemeName = function(self)
    return self.CurrentThemeName
end

getgenv().ObsidianThemeManager = ThemeManager
return ThemeManager
