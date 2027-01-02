local cloneref = (cloneref or clonereference or function(instance: any)
    return instance
end)
local clonefunction = (clonefunction or copyfunction or function(func)
    return func
end)

local HttpService: HttpService = cloneref(game:GetService("HttpService"))
local Players: Players = cloneref(game:GetService("Players"))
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

local Base64Chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local Base64Values = {}
for index = 1, #Base64Chars do
    Base64Values[Base64Chars:sub(index, index)] = index - 1
end

local function TrimString(value)
    if typeof(value) ~= "string" then
        return ""
    end
    local trimmed = value:gsub("^%s+", "")
    trimmed = trimmed:gsub("%s+$", "")
    return trimmed
end

local function Base64Encode(input)
    local out = {}
    local length = #input
    local index = 1
    while index <= length do
        local byte1 = string.byte(input, index)
        local byte2 = string.byte(input, index + 1)
        local byte3 = string.byte(input, index + 2)
        local packed = byte1 * 65536 + (byte2 or 0) * 256 + (byte3 or 0)
        local c1 = math.floor(packed / 262144) % 64
        local c2 = math.floor(packed / 4096) % 64
        local c3 = math.floor(packed / 64) % 64
        local c4 = packed % 64
        out[#out + 1] = Base64Chars:sub(c1 + 1, c1 + 1)
            .. Base64Chars:sub(c2 + 1, c2 + 1)
            .. (if byte2 then Base64Chars:sub(c3 + 1, c3 + 1) else "=")
            .. (if byte3 then Base64Chars:sub(c4 + 1, c4 + 1) else "=")
        index += 3
    end
    return table.concat(out)
end

local function Base64Decode(input)
    if typeof(input) ~= "string" then
        return nil, "invalid code"
    end
    input = input:gsub("%s+", "")
    if #input == 0 or #input % 4 ~= 0 then
        return nil, "invalid code"
    end
    local out = {}
    for index = 1, #input, 4 do
        local a = Base64Values[input:sub(index, index)]
        local b = Base64Values[input:sub(index + 1, index + 1)]
        local cChar = input:sub(index + 2, index + 2)
        local dChar = input:sub(index + 3, index + 3)
        local c = if cChar == "=" then 0 else Base64Values[cChar]
        local d = if dChar == "=" then 0 else Base64Values[dChar]
        if not a or not b or not c or not d then
            return nil, "invalid code"
        end
        local packed = a * 262144 + b * 4096 + c * 64 + d
        local byte1 = math.floor(packed / 65536) % 256
        local byte2 = math.floor(packed / 256) % 256
        local byte3 = packed % 256
        out[#out + 1] = string.char(byte1)
        if cChar ~= "=" then
            out[#out + 1] = string.char(byte2)
        end
        if dChar ~= "=" then
            out[#out + 1] = string.char(byte3)
        end
    end
    return table.concat(out)
end

local SaveManager = {} do
    local ReservedNames = {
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

    SaveManager.Folder = "Obsidian"
    SaveManager.SubFolder = ""
    SaveManager.Ignore = {}
    SaveManager.Library = nil
    SaveManager.UseLoadingOrder = false
    SaveManager.LoadingOrder = {}
    SaveManager.ConfigVersion = 2
    SaveManager.Migrations = {}
    SaveManager.AutoloadScope = "Global"
    SaveManager.ConfigSort = "Name"
    SaveManager.SectionStyle = {}
    SaveManager.SortModes = {
        ["Name (A-Z)"] = "Name",
        ["Name (Z-A)"] = "NameDesc",
        ["Recently used"] = "Recent",
    }
    SaveManager.SectionIgnoreIndexes = {
        "SaveManager_ConfigList",
        "SaveManager_ConfigName",
        "SaveManager_ImportData",
        "SaveManager_ConfigSort",
    }
    SaveManager.ThemeIgnoreIndexes = {
        "FontFace",
        "ThemeManager_ThemeList",
        "ThemeManager_CustomThemeList",
        "ThemeManager_CustomThemeName",
        "ThemeManager_TransparentGUI",
        "ThemeManager_WindowGlow",
        "ThemeManager_WindowShadow",
        "ThemeManager_WindowGradient",
        "ThemeManager_ImportThemeData",
    }
    SaveManager.Settings = {
        SilentLoad = false,
        AutoSave = {
            Enabled = false,
            Interval = 60,
            Name = "autosave",
            OnUnload = true,
            OnlyIfDirty = false,
        },
    }
    SaveManager.Busy = false
    SaveManager.LoadedName = nil
    SaveManager.LastSavedName = nil
    SaveManager.Fingerprints = {}
    SaveManager.RecentConfigs = nil

    local function GetElementValue(object)
        if typeof(object.GetValue) == "function" then
            local ok, value = pcall(object.GetValue, object)
            if ok and value ~= nil then
                return value
            end
        end
        if object.Value ~= nil then
            return object.Value
        end
        if typeof(object.GetOptions) == "function" then
            local ok, value = pcall(object.GetOptions, object)
            if ok then
                return value
            end
        end
        return nil
    end

    local function ApplyElementValue(object, value)
        local setters = { "SetValue", "SetValues", "SetOptions", "SetText" }
        for _, name in ipairs(setters) do
            local setter = object[name]
            if typeof(setter) == "function" and (name ~= "SetText" or typeof(value) == "string") then
                if value ~= nil then
                    local ok = pcall(setter, object, value)
                    if ok then
                        return true
                    end
                end
            end
        end
        return false, "unsupported element setter"
    end

    local function MakeValueParser(typeName, validate, encode)
        return {
            Save = function(idx, object)
                local value = GetElementValue(object)
                if typeof(encode) == "function" then
                    value = encode(value, object)
                end
                return { type = typeName, idx = idx, value = value }
            end,
            Load = function(idx, data)
                local object = SaveManager.Library and SaveManager.Library.Options[idx]
                if not object then
                    return false, "missing element"
                end
                local value, err = validate(data, object)
                if err then
                    return false, err
                end
                local ok, setErr = ApplyElementValue(object, value)
                if not ok then
                    return false, setErr
                end
                return true
            end,
            Reset = function(idx, object)
                local default = object.Default
                if default == nil then
                    return false, "no default"
                end
                local ok, setErr = ApplyElementValue(object, default)
                if not ok then
                    return false, setErr
                end
                return true
            end,
        }
    end

    local function ValidateStringValue(data)
        if typeof(data.value) ~= "string" then
            return nil, "invalid string value"
        end
        return data.value
    end

    local function ValidateScalarOrTableValue(data)
        local valueType = typeof(data.value)
        if valueType ~= "string" and valueType ~= "number" and valueType ~= "boolean" and valueType ~= "table" then
            return nil, "invalid value"
        end
        return data.value
    end

    local function ValidateNumberValue(data)
        local value = tonumber(data.value)
        if not value then
            return nil, "invalid number value"
        end
        return value
    end

    local function ValidateStringArrayValue(data)
        if typeof(data.value) ~= "table" then
            return nil, "invalid list value"
        end
        local out = {}
        for _, item in ipairs(data.value) do
            if typeof(item) == "string" then
                out[#out + 1] = item
            end
        end
        return out
    end

    SaveManager.Parser = {
        Toggle = {
            Save = function(idx, object)
                return { type = "Toggle", idx = idx, value = object.Value }
            end,
            Load = function(idx, data)
                local object = SaveManager.Library and SaveManager.Library.Toggles[idx]
                if not object then
                    return false, "missing element"
                end
                if typeof(data.value) ~= "boolean" then
                    return false, "invalid toggle value"
                end
                if object.Value ~= data.value then
                    object:SetValue(data.value)
                end
                return true
            end,
            Reset = function(idx, object)
                if typeof(object.Default) ~= "boolean" then
                    return false, "no default"
                end
                if object.Value ~= object.Default then
                    object:SetValue(object.Default)
                end
                return true
            end,
        },
        Slider = {
            Save = function(idx, object)
                return { type = "Slider", idx = idx, value = tostring(object.Value) }
            end,
            Load = function(idx, data)
                local object = SaveManager.Library and SaveManager.Library.Options[idx]
                if not object then
                    return false, "missing element"
                end
                local value = tonumber(data.value)
                if not value then
                    return false, "invalid slider value"
                end
                if object.Value ~= value then
                    object:SetValue(value)
                end
                return true
            end,
            Reset = function(idx, object)
                if typeof(object.Default) ~= "number" then
                    return false, "no default"
                end
                if object.Value ~= object.Default then
                    object:SetValue(object.Default)
                end
                return true
            end,
        },
        RangeSlider = {
            Save = function(idx, object)
                return { type = "RangeSlider", idx = idx, low = tostring(object.Low), high = tostring(object.High) }
            end,
            Load = function(idx, data)
                local object = SaveManager.Library and SaveManager.Library.Options[idx]
                if not object then
                    return false, "missing element"
                end
                local low = tonumber(data.low)
                local high = tonumber(data.high)
                if not low or not high then
                    return false, "invalid range slider value"
                end
                if object.Low ~= low or object.High ~= high then
                    object:SetValue(low, high)
                end
                return true
            end,
            Reset = function(idx, object)
                local low = tonumber(object.Min)
                local high = tonumber(object.Max)
                if not low or not high then
                    return false, "no default"
                end
                object:SetValue(low, high)
                return true
            end,
        },
        Dropdown = {
            Save = function(idx, object)
                --// Library (1).lua SpecialType dropdowns hold Player/Team Instances;
                --// store their names so the config stays JSON-encodable
                local value = object.Value
                if typeof(value) == "Instance" then
                    value = tostring(value)
                elseif typeof(value) == "table" then
                    local normalized = {}
                    for key, active in pairs(value) do
                        if typeof(key) == "Instance" then
                            key = tostring(key)
                        end
                        normalized[key] = active
                    end
                    value = normalized
                end
                return { type = "Dropdown", idx = idx, value = value, multi = object.Multi }
            end,
            Load = function(idx, data)
                local object = SaveManager.Library and SaveManager.Library.Options[idx]
                if not object then
                    return false, "missing element"
                end
                local value = data.value
                if object.Multi then
                    if typeof(value) ~= "table" then
                        return false, "invalid dropdown value"
                    end
                elseif value == nil then
                    --// Library (1).lua single dropdowns represent "no selection" as nil
                    if object.Value ~= nil then
                        object:SetValue(nil)
                    end
                    return true
                elseif typeof(value) == "table" or typeof(value) == "boolean" then
                    return false, "invalid dropdown value"
                end
                --// Resolve saved SpecialType names back to Player/Team Instances
                if typeof(value) == "string" and typeof(object.SpecialType) == "string" and not object.Multi then
                    local resolved = nil
                    pcall(function()
                        if object.SpecialType == "Player" then
                            resolved = Players:GetPlayerFromName(value)
                        elseif object.SpecialType == "Team" then
                            for _, team in ipairs(Players:GetTeams()) do
                                if team.Name == value then
                                    resolved = team
                                    break
                                end
                            end
                        end
                    end)
                    if resolved then
                        value = resolved
                    else
                        object:SetValue(nil)
                        return true
                    end
                end
                if object.Value ~= value then
                    object:SetValue(value)
                end
                return true
            end,
            Reset = function(idx, object)
                --// Library (1).lua stores Dropdown.Default as an array of resolved values
                local default = object.Default
                if typeof(default) == "table" and not object.Multi then
                    default = default[1]
                end
                if default == nil and not object.Multi then
                    object:SetValue(nil)
                    return true
                end
                if default == nil then
                    return false, "no default"
                end
                object:SetValue(default)
                return true
            end,
        },
        ColorPicker = {
            Save = function(idx, object)
                return { type = "ColorPicker", idx = idx, value = object.Value:ToHex(), transparency = object.Transparency }
            end,
            Load = function(idx, data)
                local object = SaveManager.Library and SaveManager.Library.Options[idx]
                if not object then
                    return false, "missing element"
                end
                if typeof(data.value) ~= "string" then
                    return false, "invalid color value"
                end
                local okHex, color = pcall(Color3.fromHex, data.value)
                if not okHex or typeof(color) ~= "Color3" then
                    return false, "invalid color value"
                end
                local transparency = tonumber(data.transparency) or 0
                if object.Value ~= color or object.Transparency ~= transparency then
                    object:SetValueRGB(color, transparency)
                end
                return true
            end,
            Reset = function(idx, object)
                if typeof(object.Default) ~= "Color3" then
                    return false, "no default"
                end
                object:SetValueRGB(object.Default, tonumber(object.DefaultTransparency) or 0)
                return true
            end,
        },
        KeyPicker = {
            Save = function(idx, object)
                return { type = "KeyPicker", idx = idx, mode = object.Mode, key = object.Value, modifiers = object.Modifiers }
            end,
            Load = function(idx, data)
                local object = SaveManager.Library and SaveManager.Library.Options[idx]
                if not object then
                    return false, "missing element"
                end
                if typeof(data.key) ~= "string" then
                    return false, "invalid key value"
                end
                local mode = if typeof(data.mode) == "string" then data.mode else object.Mode
                local modifiers = if typeof(data.modifiers) == "table" then data.modifiers else {}
                object:SetValue({ data.key, mode, modifiers })
                return true
            end,
            Reset = function(idx, object)
                if typeof(object.Default) ~= "string" then
                    return false, "no default"
                end
                object:SetValue({ object.Default, object.Mode, {} })
                return true
            end,
        },
        Input = {
            Save = function(idx, object)
                return { type = "Input", idx = idx, text = object.Value }
            end,
            Load = function(idx, data)
                local object = SaveManager.Library and SaveManager.Library.Options[idx]
                if not object then
                    return false, "missing element"
                end
                if typeof(data.text) ~= "string" then
                    return false, "invalid input text"
                end
                if object.Value ~= data.text then
                    object:SetValue(data.text)
                end
                return true
            end,
            Reset = function(idx, object)
                local default = if typeof(object.Default) == "string" then object.Default else ""
                object:SetValue(default)
                return true
            end,
        },
        PriorityDropdown = {
            Save = function(idx, object)
                local values = {}
                if typeof(object.Value) == "table" then
                    for _, value in ipairs(object.Value) do
                        --// Keep the config JSON-encodable if values are Instances
                        values[#values + 1] = if typeof(value) == "Instance" then tostring(value) else value
                    end
                end
                return { type = "PriorityDropdown", idx = idx, value = values }
            end,
            Load = function(idx, data)
                local object = SaveManager.Library and SaveManager.Library.Options[idx]
                if not object then
                    return false, "missing element"
                end
                if typeof(data.value) ~= "table" then
                    return false, "invalid priority value"
                end
                object:SetValue(data.value)
                return true
            end,
            Reset = function(idx, object)
                if typeof(object.Default) ~= "table" then
                    return false, "no default"
                end
                object:SetValue(object.Default)
                return true
            end,
        },
        TextArea = MakeValueParser("TextArea", ValidateStringValue),
        Segmented = MakeValueParser("Segmented", ValidateScalarOrTableValue),
        Stepper = MakeValueParser("Stepper", ValidateNumberValue, function(value)
            return tonumber(value) or value
        end),
        RadioGroup = MakeValueParser("RadioGroup", ValidateScalarOrTableValue),
        TagInput = MakeValueParser("TagInput", ValidateStringArrayValue, function(value)
            if typeof(value) == "table" then
                local tags = {}
                for _, tag in ipairs(value) do
                    if typeof(tag) == "string" then
                        tags[#tags + 1] = tag
                    end
                end
                return tags
            end
            if typeof(value) == "string" and value ~= "" then
                return { value }
            end
            return {}
        end),
        ListBox = MakeValueParser("ListBox", ValidateScalarOrTableValue),
        SwatchGrid = {
            Save = function(idx, object)
                local value = GetElementValue(object)
                if typeof(value) == "Color3" then
                    return { type = "SwatchGrid", idx = idx, value = value:ToHex(), isColor = true }
                end
                return { type = "SwatchGrid", idx = idx, value = value, isColor = false }
            end,
            Load = function(idx, data)
                local object = SaveManager.Library and SaveManager.Library.Options[idx]
                if not object then
                    return false, "missing element"
                end
                local value = data.value
                if data.isColor == true then
                    if typeof(value) ~= "string" then
                        return false, "invalid color value"
                    end
                    local okHex, color = pcall(Color3.fromHex, value)
                    if not okHex or typeof(color) ~= "Color3" then
                        return false, "invalid color value"
                    end
                    if typeof(object.SetValueRGB) == "function" then
                        local transparency = tonumber(data.transparency)
                        if transparency == nil and typeof(object.Transparency) == "number" then
                            transparency = object.Transparency
                        end
                        transparency = transparency or 0
                        local okSet = pcall(function()
                            object:SetValueRGB(color, transparency)
                        end)
                        if okSet then
                            return true
                        end
                    end
                    value = color
                elseif typeof(value) ~= "string" and typeof(value) ~= "number" and typeof(value) ~= "table" then
                    return false, "invalid swatch value"
                end
                local ok, setErr = ApplyElementValue(object, value)
                if not ok then
                    return false, setErr
                end
                return true
            end,
            Reset = function(idx, object)
                if object.Default == nil then
                    return false, "no default"
                end
                local ok, setErr = ApplyElementValue(object, object.Default)
                if not ok then
                    return false, setErr
                end
                return true
            end,
        },
    }

    --// Helpers \\--
    function SaveManager:WithStyle(kind, info)
        local out = if typeof(info) == "table" then info else {}
        if out.Style == nil and typeof(self.SectionStyle) == "table" and typeof(self.SectionStyle[kind]) == "table" then
            out.Style = self.SectionStyle[kind]
        end
        return out
    end

    function SaveManager:Notify(title, description, icon, time)
        local library = self.Library
        if library and typeof(library.Notify) == "function" then
            local ok = pcall(library.Notify, library, {
                Title = title,
                Description = description,
                Icon = icon,
                Time = time or 3,
            })
            if ok then
                return true
            end
        end
        warn((tostring(title) or "Info") .. ": " .. tostring(description))
        return false
    end

    function SaveManager:CanUseNativeConfirm()
        local library = self.Library
        if library == nil then
            return false
        end
        if typeof(library.Confirm) == "function" then
            return true
        end
        --// Library (1).lua has no Confirm, but its Window dialogs can host one
        local window = library.Window
        return window ~= nil and typeof(window.AddDialog) == "function"
    end

    function SaveManager:Confirm(title, description, onConfirm)
        if typeof(onConfirm) ~= "function" then
            return false
        end
        local library = self.Library
        if library and typeof(library.Confirm) == "function" then
            local ok = pcall(function()
                library:Confirm({
                    Title = title,
                    Description = description,
                    ConfirmText = "Confirm",
                    CancelText = "Cancel",
                    OnConfirm = onConfirm,
                })
            end)
            if ok then
                return true
            end
        end

        local window = library and library.Window
        if window and typeof(window.AddDialog) == "function" then
            self._ConfirmDialogCounter = (self._ConfirmDialogCounter or 0) + 1
            local ok = pcall(function()
                window:AddDialog("SaveManager_Confirm_" .. tostring(self._ConfirmDialogCounter), {
                    Title = title,
                    Description = description,
                    FooterButtons = {
                        Confirm = {
                            Title = "Confirm",
                            Variant = "Primary",
                            Callback = function()
                                onConfirm()
                            end,
                        },
                        Cancel = {
                            Title = "Cancel",
                            Variant = "Secondary",
                            Callback = function() end,
                        },
                    },
                })
            end)
            if ok then
                return true
            end
        end
        onConfirm()
        return false
    end

    function SaveManager:FileExists(path)
        if typeof(isfile) ~= "function" then
            return false
        end
        local ok, exists = pcall(isfile, path)
        return ok and exists == true
    end

    function SaveManager:FolderExists(path)
        if typeof(isfolder) ~= "function" then
            return false
        end
        local ok, exists = pcall(isfolder, path)
        return ok and exists == true
    end

    function SaveManager:SafeReadFile(path)
        if typeof(readfile) ~= "function" then
            return false, "readfile unavailable"
        end
        local ok, content = pcall(readfile, path)
        if not ok then
            return false, "failed to read file"
        end
        return true, content
    end

    function SaveManager:SafeWriteFile(path, content)
        if typeof(writefile) ~= "function" then
            return false, "writefile unavailable"
        end
        local ok = pcall(writefile, path, content)
        if not ok then
            return false, "write error"
        end
        if typeof(isfile) == "function" then
            local verified, exists = pcall(isfile, path)
            if verified and exists ~= true then
                return false, "write not verified"
            end
        end
        return true
    end

    function SaveManager:SafeDeleteFile(path)
        if typeof(delfile) ~= "function" then
            return false, "delfile unavailable"
        end
        local ok = pcall(delfile, path)
        if not ok then
            return false, "delete file error"
        end
        return true
    end

    function SaveManager:SafeCopyToClipboard(text)
        if typeof(setclipboard) ~= "function" then
            return false
        end
        local ok = pcall(setclipboard, text)
        return ok
    end

    function SaveManager:SanitizeName(name)
        if typeof(name) ~= "string" then
            return nil, "invalid config name"
        end
        local clean = TrimString(name)
        if clean == "" then
            return nil, "invalid config name (empty)"
        end
        if clean:sub(-5) == ".json" then
            clean = TrimString(clean:sub(1, -6))
        end
        if clean == "" then
            return nil, "invalid config name (empty)"
        end
        if clean == "." or clean == ".." then
            return nil, "invalid config name"
        end
        if #clean > 64 then
            return nil, "config name is too long (max 64)"
        end
        if clean:find('[\\/:*?"<>|%c]') then
            return nil, "config name contains invalid characters"
        end
        if clean:sub(-1) == "." then
            return nil, "config name cannot end with a period"
        end
        local stem = clean:match("^[^%.]+") or clean
        if ReservedNames[stem:upper()] then
            return nil, "config name is a reserved name"
        end
        return clean
    end

    function SaveManager:IsValidName(name)
        local clean = self:SanitizeName(name)
        return clean ~= nil
    end

    function SaveManager:SetLibrary(library)
        self.Library = library
    end

    function SaveManager:RegisterParser(Type, parser)
        if typeof(Type) ~= "string" or Type == "" then
            return false, "invalid parser type"
        end
        if typeof(parser) ~= "table" or typeof(parser.Save) ~= "function" or typeof(parser.Load) ~= "function" then
            return false, "parser requires Save and Load functions"
        end
        self.Parser[Type] = parser
        return true
    end

    function SaveManager:GetParser(Type)
        return self.Parser[Type]
    end

    function SaveManager:SetLoadingOrder(enabled, order)
        self.UseLoadingOrder = enabled

        if typeof(order) == "table" then
            self.LoadingOrder = order
        end
    end

    function SaveManager:SetIgnoreIndexes(list)
        if typeof(list) ~= "table" then
            return
        end
        for _, key in pairs(list) do
            self.Ignore[key] = true
        end
    end

    function SaveManager:UnignoreIndexes(list)
        if typeof(list) ~= "table" then
            return
        end
        for _, key in pairs(list) do
            self.Ignore[key] = nil
        end
    end

    function SaveManager:ClearIgnore()
        self.Ignore = {}
    end

    function SaveManager:IgnoreThemeSettings()
        self:SetIgnoreIndexes(self.ThemeIgnoreIndexes)
        local library = self.Library
        if not library then
            return
        end
        --// Library (1).lua elements carry no NoSave flag, so ignore every
        --// ThemeManager control by index (palette color pickers are saved)
        local indexes = {
            "ThemeManager_FontFilter",
            "ThemeManager_GuiTransparency",
            "ThemeManager_GlowTransparency",
            "ThemeManager_GlowRadius",
            "ThemeManager_ShadowTransparency",
            "ThemeManager_ShadowSize",
            "ThemeManager_ShadowOffsetX",
            "ThemeManager_ShadowOffsetY",
            "ThemeManager_GradientFrom",
            "ThemeManager_GradientTo",
            "ThemeManager_GradientRotation",
            "ThemeManager_GradientTransparency",
            "ThemeManager_BackgroundImage",
            "ThemeManager_BgTransparency",
            "ThemeManager_BgScale",
            "ThemeManager_ThemeSearch",
            "ThemeManager_ThemeCategory",
            "ThemeManager_ThemeGalleryExpanded",
            "ThemeManager_CustomRename",
            "ThemeManager_ImportThemePath",
            "ThemeManager_ThemeMode",
            "ThemeManager_BindNext",
            "ThemeManager_BindRandom",
        }
        self:SetIgnoreIndexes(indexes)
    end

    --// Folders & paths \\--
    function SaveManager:CheckSubFolder(createFolder)
        if typeof(self.SubFolder) ~= "string" or self.SubFolder == "" then
            return false
        end

        if createFolder == true then
            local path = self.Folder .. "/settings/" .. self.SubFolder
            if not self:FolderExists(path) and typeof(makefolder) == "function" then
                pcall(makefolder, path)
            end
        end

        return true
    end

    function SaveManager:GetPaths()
        local paths = {}

        local parts = self.Folder:split("/")
        for idx = 1, #parts do
            local path = table.concat(parts, "/", 1, idx)
            if not table.find(paths, path) then
                paths[#paths + 1] = path
            end
        end

        paths[#paths + 1] = self.Folder .. "/themes"
        paths[#paths + 1] = self.Folder .. "/settings"

        if self:CheckSubFolder(false) then
            local subFolder = self.Folder .. "/settings/" .. self.SubFolder
            parts = subFolder:split("/")

            for idx = 1, #parts do
                local path = table.concat(parts, "/", 1, idx)
                if not table.find(paths, path) then
                    paths[#paths + 1] = path
                end
            end
        end

        return paths
    end

    function SaveManager:GetConfigDir()
        if self:CheckSubFolder(false) then
            return self.Folder .. "/settings/" .. self.SubFolder
        end
        return self.Folder .. "/settings"
    end

    function SaveManager:GetConfigFile(name)
        return self:GetConfigDir() .. "/" .. name .. ".json"
    end

    function SaveManager:GetAutoloadDir()
        return self:GetConfigDir() .. "/autoload"
    end

    function SaveManager:GetRecentFile()
        return self:GetConfigDir() .. "/recent.dat"
    end

    function SaveManager:GetPlaceId()
        local ok, placeId = pcall(function()
            return game.PlaceId
        end)
        return tostring(if ok and placeId ~= nil then placeId else 0)
    end

    function SaveManager:GetGameId()
        local ok, gameId = pcall(function()
            return game.GameId
        end)
        return tostring(if ok and gameId ~= nil then gameId else 0)
    end

    function SaveManager:GetAutoloadFile(scope)
        scope = scope or self.AutoloadScope or "Global"
        if scope == "Place" then
            return self:GetAutoloadDir() .. "/place_" .. self:GetPlaceId() .. ".txt"
        elseif scope == "Game" then
            return self:GetAutoloadDir() .. "/game_" .. self:GetGameId() .. ".txt"
        end
        return self:GetConfigDir() .. "/autoload.txt"
    end

    function SaveManager:SetAutoloadScope(scope)
        if typeof(scope) ~= "string" then
            return false
        end
        local normalized = scope:lower()
        if normalized == "place" then
            self.AutoloadScope = "Place"
        elseif normalized == "game" then
            self.AutoloadScope = "Game"
        else
            self.AutoloadScope = "Global"
        end
        return true
    end

    function SaveManager:BuildFolderTree()
        if typeof(makefolder) ~= "function" then
            return false
        end
        local paths = self:GetPaths()

        for index = 1, #paths do
            local path = paths[index]
            if not self:FolderExists(path) then
                pcall(makefolder, path)
            end
        end

        return true
    end

    function SaveManager:EnsureDirs()
        return self:BuildFolderTree()
    end

    function SaveManager:CheckFolderTree()
        self:EnsureDirs()
    end

    function SaveManager:SetFolder(folder)
        local value = tostring(folder or "Obsidian")
        value = value:gsub("\\", "/")
        value = value:gsub("/+", "/")
        value = value:gsub("^/", "")
        value = value:gsub("/+$", "")
        if value == "" then
            value = "Obsidian"
        end
        self.Folder = value
        self:EnsureDirs()
    end

    function SaveManager:SetSubFolder(folder)
        local value = tostring(folder or "")
        value = value:gsub("\\", "/")
        local parts = {}
        for part in value:gmatch("[^/]+") do
            if part ~= "." and part ~= ".." then
                local cleaned = part:gsub('[\\/:*?"<>|%c]', "")
                cleaned = TrimString(cleaned)
                cleaned = cleaned:gsub("%.+$", "")
                if cleaned ~= "" then
                    parts[#parts + 1] = cleaned
                end
            end
        end
        self.SubFolder = table.concat(parts, "/")
        self:EnsureDirs()
    end

    --// Decode / migrate \\--
    function SaveManager:ValidateDecoded(decoded)
        if typeof(decoded) ~= "table" then
            return false, "invalid config format"
        end
        local objects = decoded.objects
        if typeof(objects) ~= "table" then
            return false, "invalid config format"
        end

        local version = tonumber(decoded.version)
        if version ~= nil and version < 1 then
            return false, "invalid config version"
        end
        decoded.version = version or 1

        local clean = {}
        for _, entry in ipairs(objects) do
            if typeof(entry) == "table" and typeof(entry.type) == "string" then
                clean[#clean + 1] = entry
            end
        end
        decoded.objects = clean

        local migrated, migrateErr = self:Migrate(decoded)
        if not migrated then
            return false, migrateErr or "migration error"
        end

        if self.UseLoadingOrder == true and typeof(self.LoadingOrder) == "table" then
            table.sort(decoded.objects, function(a, b)
                local aIndex = table.find(self.LoadingOrder, a.type) or math.huge
                local bIndex = table.find(self.LoadingOrder, b.type) or math.huge
                if aIndex == bIndex then
                    return tostring(a.idx) < tostring(b.idx)
                end
                return aIndex < bIndex
            end)
        end

        return true, decoded
    end

    function SaveManager:Migrate(data)
        local version = tonumber(data.version) or 1
        while version < self.ConfigVersion do
            local migrate = self.Migrations[version]
            if typeof(migrate) ~= "function" then
                break
            end
            local ok, result, err = pcall(migrate, data)
            if not ok then
                return false, "migration error: " .. tostring(result)
            end
            if result == false then
                return false, err or "migration error"
            end
            if typeof(result) == "table" then
                data = result
            end
            version += 1
        end
        data.version = math.max(version, 1)
        return true, data
    end

    function SaveManager:DecodeConfig(raw)
        if typeof(raw) ~= "string" then
            return false, "decode error"
        end
        local ok, decoded = pcall(HttpService.JSONDecode, HttpService, raw)
        if not ok then
            return false, "decode error"
        end
        return self:ValidateDecoded(decoded)
    end

    --// Object collection / applier \\--
    function SaveManager:PassesEntryFilter(entry, opts)
        if typeof(opts) ~= "table" then
            return true
        end
        if typeof(opts.Types) == "table" and not opts.Types[entry.type] then
            return false
        end
        if typeof(opts.Include) == "function" then
            local ok, result = pcall(opts.Include, entry)
            if not ok or result == false then
                return false
            end
        end
        if typeof(opts.Exclude) == "function" then
            local ok, result = pcall(opts.Exclude, entry)
            if ok and result == true then
                return false
            end
        end
        return true
    end

    function SaveManager:CollectObjects(opts)
        opts = if typeof(opts) == "table" then opts else {}
        local objects = {}

        local function Collect(registry)
            if typeof(registry) ~= "table" then
                return
            end
            local keys = {}
            for idx, obj in pairs(registry) do
                if typeof(obj) == "table" then
                    keys[#keys + 1] = idx
                end
            end
            table.sort(keys, function(a, b)
                local objectA = registry[a]
                local objectB = registry[b]
                local orderA = if typeof(objectA) == "table" then tonumber(objectA._order) else nil
                local orderB = if typeof(objectB) == "table" then tonumber(objectB._order) else nil
                if orderA and orderB and orderA ~= orderB then
                    return orderA < orderB
                end
                if orderA and not orderB then
                    return true
                end
                if orderB and not orderA then
                    return false
                end
                return tostring(a) < tostring(b)
            end)

            for _, idx in ipairs(keys) do
                local obj = registry[idx]
                if typeof(obj.Type) == "string"
                    and self.Parser[obj.Type]
                    and not self.Ignore[idx]
                    and obj.NoSave ~= true
                then
                    local parser = self.Parser[obj.Type]
                    if typeof(parser.Save) == "function" then
                        local ok, entry = pcall(parser.Save, idx, obj)
                        if ok and typeof(entry) == "table" and self:PassesEntryFilter(entry, opts) then
                            objects[#objects + 1] = entry
                        end
                    end
                end
            end
        end

        if self.Library then
            Collect(self.Library.Toggles)
            Collect(self.Library.Options)
        end

        if opts.OnlyChanged == true and typeof(opts.Name) == "string" then
            local cleanName = self:SanitizeName(opts.Name)
            if cleanName then
                local file = self:GetConfigFile(cleanName)
                if self:FileExists(file) then
                    local okRead, content = self:SafeReadFile(file)
                    if okRead then
                        local okDecode, decoded = self:DecodeConfig(content)
                        if okDecode then
                            local existing = {}
                            for _, entry in ipairs(decoded.objects) do
                                local key = tostring(entry.type) .. ":" .. tostring(entry.idx)
                                local okEnc, encoded = pcall(HttpService.JSONEncode, HttpService, entry)
                                if okEnc then
                                    existing[key] = encoded
                                end
                            end
                            local changed = {}
                            for _, entry in ipairs(objects) do
                                local key = tostring(entry.type) .. ":" .. tostring(entry.idx)
                                local okEnc, encoded = pcall(HttpService.JSONEncode, HttpService, entry)
                                if not okEnc or existing[key] ~= encoded then
                                    changed[#changed + 1] = entry
                                end
                            end
                            objects = changed
                        end
                    end
                end
            end
        end

        return objects
    end

    function SaveManager:ApplyObjects(objects, opts)
        opts = if typeof(opts) == "table" then opts else {}
        local loaded, skipped = 0, 0
        local errors = {}

        local silent = opts.Silent
        if silent == nil then
            silent = self.Settings.SilentLoad
        end

        local token
        if self.Library and typeof(self.Library.BeginBatch) == "function" then
            local ok, result = pcall(self.Library.BeginBatch, self.Library, { Silent = silent })
            if ok then
                token = if result == nil then true else result
            end
        end

        local only = opts.Only
        local function IsAllowed(entry)
            if typeof(only) ~= "table" then
                return true
            end
            if only[entry.type] == true then
                return true
            end
            if only[tostring(entry.idx)] == true then
                return true
            end
            if only[entry.idx] == true then
                return true
            end
            return false
        end

        if typeof(objects) == "table" then
            for _, option in ipairs(objects) do
                local parser = if typeof(option) == "table" and typeof(option.type) == "string" then self.Parser[option.type] else nil
                if parser
                    and typeof(parser.Load) == "function"
                    and not self.Ignore[option.idx]
                    and IsAllowed(option)
                then
                    local ok, result, reason = pcall(parser.Load, option.idx, option)
                    if not ok then
                        errors[#errors + 1] = string.format("%s[%s]: %s", option.type, tostring(option.idx), tostring(result))
                    elseif result == false then
                        skipped += 1
                    else
                        loaded += 1
                    end
                else
                    skipped += 1
                end
            end
        end

        if token and self.Library and typeof(self.Library.EndBatch) == "function" then
            pcall(self.Library.EndBatch, self.Library, token)
        end

        return loaded, skipped, errors
    end

    --// Save, Load, Delete, Refresh \\--
    function SaveManager:BuildSaveData(name, opts)
        local libraryVersion = "unknown"
        if self.Library and self.Library.Version ~= nil then
            libraryVersion = tostring(self.Library.Version)
        end

        local data = {
            version = self.ConfigVersion,
            meta = {
                name = name,
                savedAt = os.time(),
                placeId = self:GetPlaceId(),
                gameId = self:GetGameId(),
                library = libraryVersion,
            },
            objects = self:CollectObjects(opts),
        }
        return data
    end

    function SaveManager:WriteConfigData(name, data)
        local cleanName, nameErr = self:SanitizeName(name)
        if not cleanName then
            return false, nameErr
        end
        self:EnsureDirs()
        local okEncode, encoded = pcall(HttpService.JSONEncode, HttpService, data)
        if not okEncode then
            return false, "failed to encode data"
        end
        local okWrite, writeErr = self:SafeWriteFile(self:GetConfigFile(cleanName), encoded)
        if not okWrite then
            return false, writeErr or "write error"
        end
        self.LastSavedName = cleanName
        self:RecordRecent(cleanName)
        return true
    end

    function SaveManager:Save(name, opts)
        if name == nil then
            return false, "no config file is selected"
        end
        local cleanName, nameErr = self:SanitizeName(name)
        if not cleanName then
            return false, nameErr or "invalid config name"
        end
        if not self.Library then
            return false, "library not set"
        end

        opts = if typeof(opts) == "table" then opts else {}
        if opts.Name == nil then
            opts.Name = cleanName
        end

        self:EnsureDirs()
        local data = self:BuildSaveData(cleanName, opts)
        local okEncode, encoded = pcall(HttpService.JSONEncode, HttpService, data)
        if not okEncode then
            return false, "failed to encode data"
        end

        local okWrite, writeErr = self:SafeWriteFile(self:GetConfigFile(cleanName), encoded)
        if not okWrite then
            return false, writeErr or "write error"
        end

        self.LastSavedName = cleanName
        self.Fingerprints[cleanName] = self:GetFingerprint()
        self:RecordRecent(cleanName)
        return true
    end

    function SaveManager:Load(name, opts)
        if name == nil then
            return false, "no config file is selected"
        end
        local cleanName, nameErr = self:SanitizeName(name)
        if not cleanName then
            return false, nameErr or "invalid config name"
        end

        self:EnsureDirs()
        local file = self:GetConfigFile(cleanName)
        if not self:FileExists(file) then
            return false, "invalid file"
        end

        local okRead, content = self:SafeReadFile(file)
        if not okRead then
            return false, "failed to read file"
        end

        local okDecode, decoded = self:DecodeConfig(content)
        if not okDecode then
            return false, decoded
        end

        local wasBusy = self.Busy
        self.Busy = true
        local loaded, skipped, errors = self:ApplyObjects(decoded.objects, opts)
        self.Busy = wasBusy

        self.LoadedName = cleanName
        self.Fingerprints[cleanName] = self:GetFingerprint()
        self:RecordRecent(cleanName)
        return true, { Loaded = loaded, Skipped = skipped, Errors = errors }
    end

    function SaveManager:Delete(name)
        if name == nil then
            return false, "no config file is selected"
        end
        local cleanName, nameErr = self:SanitizeName(name)
        if not cleanName then
            return false, nameErr or "invalid config name"
        end

        self:EnsureDirs()
        local file = self:GetConfigFile(cleanName)
        if not self:FileExists(file) then
            return false, "invalid file"
        end

        local okDelete, deleteErr = self:SafeDeleteFile(file)
        if not okDelete then
            return false, deleteErr or "delete file error"
        end

        local clearedAutoload = self:ClearAutoloadFor(cleanName)
        self:RemoveRecent(cleanName)
        if self.LoadedName == cleanName then
            self.LoadedName = nil
        end
        self.Fingerprints[cleanName] = nil

        if clearedAutoload then
            self:Notify("Info", string.format('Removed autoload for deleted config %q.', cleanName), "triangle-alert", 3)
        end
        return true
    end

    function SaveManager:ListConfigs()
        local names = {}
        local seen = {}
        local dir = self:GetConfigDir()
        if typeof(listfiles) ~= "function" or not self:FolderExists(dir) then
            return names
        end
        local ok, result = pcall(listfiles, dir)
        if not ok or typeof(result) ~= "table" then
            return names
        end
        for _, file in ipairs(result) do
            if typeof(file) == "string" then
                local clean = file:match("([^/\\]+)%.json$")
                if clean and clean ~= "" and not seen[clean] then
                    seen[clean] = true
                    names[#names + 1] = clean
                end
            end
        end
        table.sort(names, function(a, b)
            return string.lower(a) < string.lower(b)
        end)
        return names
    end

    function SaveManager:GetRecentConfigs(limit)
        if typeof(self.RecentConfigs) ~= "table" then
            local cached = {}
            local okRead, content = self:SafeReadFile(self:GetRecentFile())
            if okRead and typeof(content) == "string" and content ~= "" then
                local okDecode, decoded = pcall(HttpService.JSONDecode, HttpService, content)
                if okDecode and typeof(decoded) == "table" then
                    for _, name in ipairs(decoded) do
                        if typeof(name) == "string" then
                            cached[#cached + 1] = name
                        end
                    end
                end
            end
            self.RecentConfigs = cached
        end
        local out = {}
        for _, name in ipairs(self.RecentConfigs) do
            out[#out + 1] = name
            if limit and #out >= limit then
                break
            end
        end
        return out
    end

    function SaveManager:RecordRecent(name)
        if typeof(name) ~= "string" or name == "" then
            return
        end
        local existing = self:GetRecentConfigs()
        local out = { name }
        for _, value in ipairs(existing) do
            if value ~= name and #out < 10 then
                out[#out + 1] = value
            end
        end
        self.RecentConfigs = out
        local okEncode, encoded = pcall(HttpService.JSONEncode, HttpService, out)
        if okEncode then
            self:SafeWriteFile(self:GetRecentFile(), encoded)
        end
    end

    function SaveManager:RemoveRecent(name)
        if typeof(self.RecentConfigs) ~= "table" then
            return
        end
        local out = {}
        for _, value in ipairs(self.RecentConfigs) do
            if value ~= name then
                out[#out + 1] = value
            end
        end
        self.RecentConfigs = out
        local okEncode, encoded = pcall(HttpService.JSONEncode, HttpService, out)
        if okEncode then
            self:SafeWriteFile(self:GetRecentFile(), encoded)
        end
    end

    function SaveManager:GetSortedConfigs()
        local list = self:ListConfigs()
        local mode = self.ConfigSort or "Name"
        if mode == "NameDesc" then
            table.sort(list, function(a, b)
                return string.lower(a) > string.lower(b)
            end)
        elseif mode == "Recent" then
            local recent = self:GetRecentConfigs()
            local rank = {}
            for index, name in ipairs(recent) do
                rank[name] = index
            end
            table.sort(list, function(a, b)
                local rankA, rankB = rank[a], rank[b]
                if rankA and rankB then
                    return rankA < rankB
                end
                if rankA then
                    return true
                end
                if rankB then
                    return false
                end
                return string.lower(a) < string.lower(b)
            end)
        end
        return list
    end

    function SaveManager:RefreshConfigList()
        local ok, result = pcall(function()
            self:CheckFolderTree()
            return self:ListConfigs()
        end)
        if not ok then
            self:Notify("Error", "Failed to load config list: " .. tostring(result) .. ".", "circle-x")
            return {}
        end
        return result
    end

    function SaveManager:GetConfigInfo(name)
        local cleanName, nameErr = self:SanitizeName(name)
        if not cleanName then
            return nil, nameErr
        end
        local file = self:GetConfigFile(cleanName)
        if not self:FileExists(file) then
            return nil, "invalid file"
        end
        local okRead, content = self:SafeReadFile(file)
        if not okRead then
            return nil, "failed to read file"
        end
        local okDecode, decoded = self:DecodeConfig(content)
        if not okDecode then
            return nil, decoded
        end
        local meta = if typeof(decoded.meta) == "table" then decoded.meta else {}
        return {
            name = cleanName,
            version = decoded.version,
            savedAt = meta.savedAt,
            placeId = meta.placeId,
            gameId = meta.gameId,
            library = meta.library,
            count = #decoded.objects,
        }
    end

    function SaveManager:CopyConfig(source, destination, overwrite)
        local cleanSource, sourceErr = self:SanitizeName(source)
        if not cleanSource then
            return false, sourceErr
        end
        local cleanDestination, destinationErr = self:SanitizeName(destination)
        if not cleanDestination then
            return false, destinationErr
        end
        self:EnsureDirs()
        local sourceFile = self:GetConfigFile(cleanSource)
        if not self:FileExists(sourceFile) then
            return false, "invalid file"
        end
        local destinationFile = self:GetConfigFile(cleanDestination)
        if overwrite ~= true and self:FileExists(destinationFile) then
            return false, "config already exists"
        end
        local okRead, content = self:SafeReadFile(sourceFile)
        if not okRead then
            return false, "failed to read file"
        end
        local okWrite, writeErr = self:SafeWriteFile(destinationFile, content)
        if not okWrite then
            return false, writeErr or "write error"
        end
        self:RecordRecent(cleanDestination)
        return true
    end

    function SaveManager:RenameConfig(oldName, newName)
        local cleanOld, oldErr = self:SanitizeName(oldName)
        if not cleanOld then
            return false, oldErr
        end
        local cleanNew, newErr = self:SanitizeName(newName)
        if not cleanNew then
            return false, newErr
        end
        if cleanOld == cleanNew then
            return true
        end
        self:EnsureDirs()
        local oldFile = self:GetConfigFile(cleanOld)
        if not self:FileExists(oldFile) then
            return false, "invalid file"
        end
        if self:FileExists(self:GetConfigFile(cleanNew)) then
            return false, "config already exists"
        end
        local okRead, content = self:SafeReadFile(oldFile)
        if not okRead then
            return false, "failed to read file"
        end
        local okWrite, writeErr = self:SafeWriteFile(self:GetConfigFile(cleanNew), content)
        if not okWrite then
            return false, writeErr or "write error"
        end
        self:SafeDeleteFile(oldFile)

        for _, scope in ipairs({ "Place", "Game", "Global" }) do
            if self:ReadAutoloadName(scope) == cleanOld then
                self:SafeWriteFile(self:GetAutoloadFile(scope), cleanNew)
            end
        end

        if self.LoadedName == cleanOld then
            self.LoadedName = cleanNew
        end
        if self.Fingerprints[cleanOld] ~= nil then
            self.Fingerprints[cleanNew] = self.Fingerprints[cleanOld]
            self.Fingerprints[cleanOld] = nil
        end
        self:RemoveRecent(cleanOld)
        self:RecordRecent(cleanNew)
        return true
    end

    --// Dirty-state / fingerprint \\--
    function SaveManager:GetFingerprint()
        if not self.Library then
            return "0"
        end
        local objects = self:CollectObjects()
        local okEncode, encoded = pcall(HttpService.JSONEncode, HttpService, objects)
        if not okEncode then
            return "0"
        end
        local hash = 7
        for index = 1, #encoded do
            hash = (hash * 131 + string.byte(encoded, index)) % 2147483647
        end
        return string.format("%08x", hash)
    end

    function SaveManager:HasUnsavedChanges(name)
        name = name or self.LoadedName or self.LastSavedName
        if typeof(name) ~= "string" then
            return false
        end
        local cleanName = self:SanitizeName(name)
        if not cleanName then
            return false
        end
        local saved = self.Fingerprints[cleanName]
        if not saved then
            return true
        end
        return saved ~= self:GetFingerprint()
    end

    --// Import/Export \\--
    function SaveManager:ExportConfig(name, opts)
        local cleanName, nameErr = self:SanitizeName(name)
        if not cleanName then
            return false, nameErr or "invalid config name"
        end
        self:EnsureDirs()
        local file = self:GetConfigFile(cleanName)
        if not self:FileExists(file) then
            return false, "invalid file"
        end
        local okRead, content = self:SafeReadFile(file)
        if not okRead then
            return false, "failed to read file"
        end

        if typeof(opts) == "table" and (opts.Types ~= nil or opts.Include ~= nil or opts.Exclude ~= nil) then
            local okDecode, decoded = self:DecodeConfig(content)
            if not okDecode then
                return false, decoded
            end
            local filtered = {}
            for _, entry in ipairs(decoded.objects) do
                if self:PassesEntryFilter(entry, opts) then
                    filtered[#filtered + 1] = entry
                end
            end
            decoded.objects = filtered
            local okEncode, encoded = pcall(HttpService.JSONEncode, HttpService, decoded)
            if not okEncode then
                return false, "failed to encode data"
            end
            return true, encoded
        end

        return true, content
    end

    function SaveManager:ImportConfig(configData, opts)
        if typeof(configData) ~= "string" or TrimString(configData) == "" then
            return false, "no config data provided"
        end

        local trimmed = TrimString(configData)
        if trimmed:sub(1, 5) == "OBS2:" then
            return self:ImportCode(trimmed, opts)
        end

        local okDecode, decoded = self:DecodeConfig(trimmed)
        if not okDecode then
            if trimmed:sub(1, 1) ~= "{" and trimmed:sub(1, 1) ~= "[" then
                local okCode, result, codeErr = pcall(self.ImportCode, self, trimmed, opts)
                if okCode and result then
                    return result, codeErr
                end
            end
            return false, if decoded == "decode error" then "invalid JSON data" else decoded
        end

        if typeof(opts) == "table" and opts.SaveAs ~= nil then
            local cleanName, nameErr = self:SanitizeName(opts.SaveAs)
            if not cleanName then
                return false, nameErr
            end
            decoded.meta = {
                name = cleanName,
                savedAt = os.time(),
                placeId = self:GetPlaceId(),
                gameId = self:GetGameId(),
                library = if self.Library and self.Library.Version ~= nil then tostring(self.Library.Version) else "unknown",
                imported = true,
            }
            decoded.version = math.max(tonumber(decoded.version) or self.ConfigVersion, self.ConfigVersion)
            local okWrite, writeErr = self:WriteConfigData(cleanName, decoded)
            if not okWrite then
                return false, writeErr
            end
        end

        local wasBusy = self.Busy
        self.Busy = true
        local loaded, skipped, errors = self:ApplyObjects(decoded.objects, opts)
        self.Busy = wasBusy
        return true, { Loaded = loaded, Skipped = skipped, Errors = errors }
    end

    function SaveManager:ExportCode(name, opts)
        local cleanName, nameErr = self:SanitizeName(name)
        if not cleanName then
            return false, nameErr or "invalid config name"
        end
        local file = self:GetConfigFile(cleanName)
        if not self:FileExists(file) then
            return false, "invalid file"
        end
        local okRead, content = self:SafeReadFile(file)
        if not okRead then
            return false, "failed to read file"
        end
        local okDecode, decoded = self:DecodeConfig(content)
        if not okDecode then
            return false, decoded
        end

        local entries = {}
        for _, entry in ipairs(decoded.objects) do
            if self:PassesEntryFilter(entry, opts) then
                local compact = { t = entry.type, i = entry.idx }
                for key, value in pairs(entry) do
                    if key ~= "type" and key ~= "idx" then
                        compact[key] = value
                    end
                end
                entries[#entries + 1] = compact
            end
        end

        local payload = { v = self.ConfigVersion, o = entries }
        local okEncode, encoded = pcall(HttpService.JSONEncode, HttpService, payload)
        if not okEncode then
            return false, "failed to encode data"
        end
        return true, "OBS2:" .. Base64Encode(encoded)
    end

    function SaveManager:ImportCode(code, opts)
        if typeof(code) ~= "string" then
            return false, "no config data provided"
        end
        local trimmed = TrimString(code)
        if trimmed:sub(1, 5) == "OBS2:" then
            trimmed = trimmed:sub(6)
        end
        local decodedString, decodeErr = Base64Decode(trimmed)
        if not decodedString then
            return false, decodeErr or "invalid code"
        end
        local okJson, payload = pcall(HttpService.JSONDecode, HttpService, decodedString)
        if not okJson or typeof(payload) ~= "table" then
            return false, "invalid code"
        end

        local rawObjects = if typeof(payload.objects) == "table" then payload.objects else payload.o
        if typeof(rawObjects) ~= "table" then
            return false, "invalid code"
        end

        local entries = {}
        for _, entry in ipairs(rawObjects) do
            if typeof(entry) == "table" then
                if typeof(entry.type) == "string" then
                    entries[#entries + 1] = entry
                elseif typeof(entry.t) == "string" then
                    local normalized = { type = entry.t, idx = entry.i }
                    for key, value in pairs(entry) do
                        if key ~= "t" and key ~= "i" then
                            normalized[key] = value
                        end
                    end
                    entries[#entries + 1] = normalized
                end
            end
        end

        if typeof(opts) == "table" and opts.SaveAs ~= nil then
            local cleanName, nameErr = self:SanitizeName(opts.SaveAs)
            if not cleanName then
                return false, nameErr
            end
            local data = {
                version = self.ConfigVersion,
                meta = {
                    name = cleanName,
                    savedAt = os.time(),
                    placeId = self:GetPlaceId(),
                    gameId = self:GetGameId(),
                    library = if self.Library and self.Library.Version ~= nil then tostring(self.Library.Version) else "unknown",
                    imported = true,
                },
                objects = entries,
            }
            local okWrite, writeErr = self:WriteConfigData(cleanName, data)
            if not okWrite then
                return false, writeErr
            end
        end

        local wasBusy = self.Busy
        self.Busy = true
        local loaded, skipped, errors = self:ApplyObjects(entries, opts)
        self.Busy = wasBusy
        return true, { Loaded = loaded, Skipped = skipped, Errors = errors }
    end

    function SaveManager:Diff(nameA, nameB)
        local function readEntries(name)
            local cleanName, nameErr = self:SanitizeName(name)
            if not cleanName then
                return nil, nameErr
            end
            local file = self:GetConfigFile(cleanName)
            if not self:FileExists(file) then
                return nil, "invalid file"
            end
            local okRead, content = self:SafeReadFile(file)
            if not okRead then
                return nil, "failed to read file"
            end
            local okDecode, decoded = self:DecodeConfig(content)
            if not okDecode then
                return nil, decoded
            end
            local map = {}
            for _, entry in ipairs(decoded.objects) do
                local key = tostring(entry.type) .. ":" .. tostring(entry.idx)
                local okEncode, encoded = pcall(HttpService.JSONEncode, HttpService, entry)
                map[key] = { entry = entry, encoded = if okEncode then encoded else tostring(entry.idx) }
            end
            return map
        end

        local entriesA, errA = readEntries(nameA)
        if not entriesA then
            return nil, errA
        end
        local entriesB, errB = readEntries(nameB)
        if not entriesB then
            return nil, errB
        end

        local result = { changes = {}, onlyA = {}, onlyB = {} }
        for key, itemA in pairs(entriesA) do
            local itemB = entriesB[key]
            if not itemB then
                result.onlyA[#result.onlyA + 1] = itemA.entry
            elseif itemA.encoded ~= itemB.encoded then
                result.changes[#result.changes + 1] = {
                    type = itemA.entry.type,
                    idx = itemA.entry.idx,
                    a = itemA.entry,
                    b = itemB.entry,
                }
            end
        end
        for key, itemB in pairs(entriesB) do
            if not entriesA[key] then
                result.onlyB[#result.onlyB + 1] = itemB.entry
            end
        end
        return result
    end

    --// Reset to defaults \\--
    function SaveManager:ResetToDefaults(opts)
        if not self.Library then
            return false, "library not set"
        end
        opts = if typeof(opts) == "table" then opts else {}
        local reset, errors = 0, {}

        local token
        if typeof(self.Library.BeginBatch) == "function" then
            local ok, result = pcall(self.Library.BeginBatch, self.Library, { Silent = true })
            if ok then
                token = if result == nil then true else result
            end
        end

        local function ResetRegistry(registry)
            if typeof(registry) ~= "table" then
                return
            end
            local keys = {}
            for idx, obj in pairs(registry) do
                if typeof(obj) == "table" then
                    keys[#keys + 1] = idx
                end
            end
            table.sort(keys, function(a, b)
                return tostring(a) < tostring(b)
            end)
            for _, idx in ipairs(keys) do
                local obj = registry[idx]
                if typeof(obj.Type) == "string" and self.Parser[obj.Type] and not self.Ignore[idx] and obj.NoSave ~= true then
                    if self:PassesEntryFilter({ type = obj.Type, idx = idx }, opts) then
                        local parser = self.Parser[obj.Type]
                        local ok, result, reason
                        if typeof(parser.Reset) == "function" then
                            ok, result, reason = pcall(parser.Reset, idx, obj)
                        elseif typeof(obj.Reset) == "function" then
                            ok, result, reason = pcall(obj.Reset, obj)
                        else
                            ok, result, reason = false, false, "no reset support"
                        end
                        if ok and result ~= false then
                            reset += 1
                        elseif not ok then
                            errors[#errors + 1] = string.format("%s[%s]: %s", obj.Type, tostring(idx), tostring(result))
                        end
                    end
                end
            end
        end

        ResetRegistry(self.Library.Toggles)
        ResetRegistry(self.Library.Options)

        if token and typeof(self.Library.EndBatch) == "function" then
            pcall(self.Library.EndBatch, self.Library, token)
        end

        return true, { Reset = reset, Errors = errors }
    end

    --// Auto Load \\--
    function SaveManager:ReadAutoloadName(scope)
        local path = self:GetAutoloadFile(scope)
        if not self:FileExists(path) then
            return nil
        end
        local okRead, content = self:SafeReadFile(path)
        if not okRead then
            return nil, "failed to read autoload file"
        end
        if typeof(content) ~= "string" then
            return nil
        end
        local trimmed = TrimString(content)
        if trimmed == "" then
            return nil
        end
        return trimmed
    end

    function SaveManager:GetAutoloadConfig()
        self:CheckFolderTree()
        for _, scope in ipairs({ "Place", "Game", "Global" }) do
            local name = self:ReadAutoloadName(scope)
            if name then
                return name
            end
        end
        return "none"
    end

    function SaveManager:LoadAutoloadConfig(opts)
        self:CheckFolderTree()

        local autoloadName
        local readError
        for _, scope in ipairs({ "Place", "Game", "Global" }) do
            local name, err = self:ReadAutoloadName(scope)
            if name then
                autoloadName = name
                break
            end
            if err then
                readError = err
            end
        end

        if not autoloadName then
            if readError then
                self:Notify("Error", "Failed to load autoload config: " .. readError .. ".", "circle-x")
                return false, readError
            end
            return false, "no autoload config"
        end

        local success, err = self:Load(autoloadName, opts)
        if not success then
            self:Notify("Error", "Failed to load autoload config: " .. tostring(err) .. ".", "circle-x")
            return false, err
        end

        self:Notify("Success", string.format("Auto loaded config %q.", autoloadName), "circle-check")
        return true
    end

    function SaveManager:SaveAutoloadConfig(name, scope)
        local cleanName, nameErr = self:SanitizeName(name)
        if not cleanName then
            return false, nameErr or "invalid config name"
        end
        scope = scope or self.AutoloadScope or "Global"
        self:EnsureDirs()

        if not self:FileExists(self:GetConfigFile(cleanName)) then
            return false, "invalid file"
        end

        if scope ~= "Global" and typeof(makefolder) == "function" then
            local dir = self:GetAutoloadDir()
            if not self:FolderExists(dir) then
                pcall(makefolder, dir)
            end
        end

        local okWrite, writeErr = self:SafeWriteFile(self:GetAutoloadFile(scope), cleanName)
        if not okWrite then
            return false, writeErr or "write file error"
        end

        return true, ""
    end

    function SaveManager:DeleteAutoLoadConfig(scope)
        self:EnsureDirs()
        scope = scope or self.AutoloadScope or "Global"
        local scopes = if scope == "All" then { "Place", "Game", "Global" } else { scope }
        for _, entry in ipairs(scopes) do
            local path = self:GetAutoloadFile(entry)
            if self:FileExists(path) then
                local okDelete, deleteErr = self:SafeDeleteFile(path)
                if not okDelete then
                    return false, deleteErr or "delete file error"
                end
            end
        end
        return true, ""
    end

    function SaveManager:ClearAutoloadFor(name)
        local cleared = false
        for _, scope in ipairs({ "Place", "Game", "Global" }) do
            if self:ReadAutoloadName(scope) == name then
                local path = self:GetAutoloadFile(scope)
                if self:FileExists(path) then
                    self:SafeDeleteFile(path)
                    cleared = true
                end
            end
        end
        return cleared
    end

    --// Auto Save \\--
    function SaveManager:RegisterUnloadHook()
        if self.UnloadHooked then
            return
        end
        self.UnloadHooked = true
        local library = self.Library
        if library and typeof(library.OnUnload) == "function" then
            pcall(function()
                library:OnUnload(function()
                    local state = self.Settings.AutoSave
                    if state and state.Enabled and state.OnUnload and not self.Busy then
                        pcall(function()
                            self:Save(state.Name)
                        end)
                    end
                end)
            end)
        end
    end

    function SaveManager:StopAutoSave()
        self.AutoSaveGeneration = (self.AutoSaveGeneration or 0) + 1
        self.Settings.AutoSave.Enabled = false
    end

    function SaveManager:SetAutoSave(opts)
        local state = self.Settings.AutoSave
        if typeof(opts) == "table" then
            if opts.Enabled ~= nil then
                state.Enabled = opts.Enabled == true
            end
            if tonumber(opts.Interval) ~= nil then
                state.Interval = math.max(5, tonumber(opts.Interval))
            end
            if opts.Name ~= nil then
                local cleanName, nameErr = self:SanitizeName(opts.Name)
                if not cleanName then
                    return false, nameErr
                end
                state.Name = cleanName
            end
            if opts.OnUnload ~= nil then
                state.OnUnload = opts.OnUnload == true
            end
            if opts.OnlyIfDirty ~= nil then
                state.OnlyIfDirty = opts.OnlyIfDirty == true
            end
        end

        local shouldEnable = state.Enabled == true
        self:StopAutoSave()
        state.Enabled = shouldEnable
        if not shouldEnable then
            return true, state
        end

        self:RegisterUnloadHook()

        local generation = self.AutoSaveGeneration
        local hasTask = typeof(task) == "table" and typeof(task.delay) == "function"
        if not hasTask then
            return true, state
        end

        local function tick()
            if self.AutoSaveGeneration ~= generation or not self.Settings.AutoSave.Enabled then
                return
            end
            local autoState = self.Settings.AutoSave
            if not self.Busy then
                local shouldSave = true
                if autoState.OnlyIfDirty then
                    shouldSave = self:HasUnsavedChanges(autoState.Name)
                end
                if shouldSave then
                    local ok, err = self:Save(autoState.Name)
                    if not ok then
                        self:Notify("Error", "Auto-save failed: " .. tostring(err) .. ".", "circle-x")
                    end
                end
            end
            task.delay(math.max(1, tonumber(autoState.Interval) or 60), tick)
        end

        task.delay(math.max(1, tonumber(state.Interval) or 60), tick)
        return true, state
    end

    --// GUI \\--
    function SaveManager:UpdateAutoloadLabel()
        if self.AutoloadLabel and typeof(self.AutoloadLabel.SetText) == "function" then
            pcall(self.AutoloadLabel.SetText, self.AutoloadLabel, "Current autoload config: " .. self:GetAutoloadConfig())
        end
    end

    function SaveManager:BuildConfigSection(tab)
        assert(self.Library, "Must set SaveManager.Library")

        local section = tab:AddRightGroupbox("Configuration", "folder-cog")
        local nativeConfirm = self:CanUseNativeConfirm()

        local function RefreshAndSelect(select)
            local list = self:GetSortedConfigs()
            local option = self.Library.Options.SaveManager_ConfigList
            if not option then
                return list
            end
            local target = select
            if target == nil and typeof(option.Value) == "string" then
                target = option.Value
            end
            option:SetValues(list)
            if target and table.find(list, target) then
                option:SetValue(target)
            else
                option:SetValue(nil)
            end
            return list
        end

        local function GetSelected()
            local option = self.Library.Options.SaveManager_ConfigList
            if option and typeof(option.Value) == "string" and option.Value ~= "" then
                return option.Value
            end
            return nil
        end

        local function RequireSelection()
            local name = GetSelected()
            if not name then
                self:Notify("Warning", "No config selected.", "triangle-alert")
                return nil
            end
            return name
        end

        local function GetNameInput()
            local option = self.Library.Options.SaveManager_ConfigName
            if option and typeof(option.Value) == "string" then
                return option.Value
            end
            return ""
        end

        local function PerformCreate(cleanName)
            local existed = self:FileExists(self:GetConfigFile(cleanName))
            local success, err = self:Save(cleanName)
            if not success then
                self:Notify("Error", "Failed to create config: " .. tostring(err) .. ".", "circle-x")
                return
            end

            self:Notify(
                "Success",
                string.format("%s config %q.", if existed then "Overwrote" else "Created", cleanName),
                "circle-check"
            )
            RefreshAndSelect(cleanName)
        end

        section:AddInput("SaveManager_ConfigName", self:WithStyle("Input", { Text = "Config Name:", NoSave = true }))
        section:AddButton("Create Config", self:WithStyle("Button", {
            Text = "Create Config",
            NoSave = true,
            Func = function()
                local cleanName, nameErr = self:SanitizeName(GetNameInput())
                if not cleanName then
                    self:Notify("Warning", "Invalid config name: " .. tostring(nameErr) .. ".", "triangle-alert")
                    return
                end

                if self:FileExists(self:GetConfigFile(cleanName)) then
                    if nativeConfirm then
                        self:Confirm(
                            "Overwrite config",
                            string.format("A config named %q already exists. Overwrite it?", cleanName),
                            function()
                                PerformCreate(cleanName)
                            end
                        )
                    else
                        self:Notify(
                            "Warning",
                            string.format("A config named %q already exists. Select it and use Overwrite.", cleanName),
                            "triangle-alert"
                        )
                    end
                    return
                end

                PerformCreate(cleanName)
            end,
        }))

        section:AddDivider()

        section:AddDropdown("SaveManager_ConfigList", self:WithStyle("Dropdown", {
            Text = "Config List:",
            Values = self:GetSortedConfigs(),
            AllowNull = true,
            Searchable = true,
            NoSave = true,
        }))
        section:AddDropdown("SaveManager_ConfigSort", self:WithStyle("Dropdown", {
            Text = "Sort:",
            Values = { "Name (A-Z)", "Name (Z-A)", "Recently used" },
            Default = 1,
            NoSave = true,
            Callback = function(value)
                self.ConfigSort = self.SortModes[value] or "Name"
                RefreshAndSelect(GetSelected())
            end,
        }))

        section:AddButton("Load", self:WithStyle("Button", {
            Text = "Load",
            NoSave = true,
            Func = function()
                local name = RequireSelection()
                if not name then
                    return
                end

                local success, err = self:Load(name)
                if not success then
                    self:Notify("Error", "Failed to load config: " .. tostring(err) .. ".", "circle-x")
                    return
                end

                self:Notify("Success", string.format("Loaded config %q.", name), "circle-check")
                RefreshAndSelect(name)
            end,
        })):AddButton("Overwrite", self:WithStyle("Button", {
            Text = "Overwrite",
            NoSave = true,
            DoubleClick = false,
            Func = function()
                local name = RequireSelection()
                if not name then
                    return
                end

                local function PerformOverwrite()
                    local success, err = self:Save(name)
                    if not success then
                        self:Notify("Error", "Failed to overwrite config: " .. tostring(err) .. ".", "circle-x")
                        return
                    end

                    self:Notify("Success", string.format("Overwrote config %q.", name), "circle-check")
                    RefreshAndSelect(name)
                end

                if nativeConfirm then
                    self:Confirm("Overwrite config", string.format("Overwrite config %q with the current settings?", name), PerformOverwrite)
                else
                    PerformOverwrite()
                end
            end,
        }))

        section:AddButton(self:WithStyle("Button", {
            Text = "Delete",
            NoSave = true,
            DoubleClick = true,
            Func = function()
                local name = RequireSelection()
                if not name then
                    return
                end

                local function PerformDelete()
                    local success, err = self:Delete(name)
                    if not success then
                        self:Notify("Error", "Failed to delete config: " .. tostring(err) .. ".", "circle-x")
                        return
                    end

                    self:Notify("Success", string.format("Deleted config %q.", name), "circle-check")
                    RefreshAndSelect(nil)
                    self:UpdateAutoloadLabel()
                end

                if nativeConfirm then
                    self:Confirm("Delete config", string.format("Delete config %q? This cannot be undone.", name), PerformDelete)
                else
                    PerformDelete()
                end
            end,
        })):AddButton("Export", self:WithStyle("Button", {
            Text = "Export",
            NoSave = true,
            Func = function()
                local name = RequireSelection()
                if not name then
                    return
                end

                local success, data = self:ExportConfig(name)
                if not success then
                    self:Notify("Error", "Failed to export config: " .. tostring(data) .. ".", "circle-x")
                    return
                end

                if not self:SafeCopyToClipboard(data) then
                    self:Notify("Warning", "Clipboard is unavailable.", "triangle-alert")
                    return
                end

                self:Notify("Success", string.format("Exported config %q to clipboard.", name), "circle-check")
            end,
        }))

        section:AddButton("Share Code", self:WithStyle("Button", {
            Text = "Share Code",
            NoSave = true,
            Func = function()
                local name = RequireSelection()
                if not name then
                    return
                end

                local success, code = self:ExportCode(name)
                if not success then
                    self:Notify("Error", "Failed to create share code: " .. tostring(code) .. ".", "circle-x")
                    return
                end

                if not self:SafeCopyToClipboard(code) then
                    self:Notify("Warning", "Clipboard is unavailable.", "triangle-alert")
                    return
                end

                self:Notify("Success", string.format("Copied share code for %q to clipboard.", name), "circle-check")
            end,
        }))

        section:AddButton("Refresh List", self:WithStyle("Button", {
            Text = "Refresh List",
            NoSave = true,
            Func = function()
                RefreshAndSelect(nil)
                self:UpdateAutoloadLabel()
            end,
        }))

        section:AddButton("Rename", self:WithStyle("Button", {
            Text = "Rename",
            NoSave = true,
            Func = function()
                local oldName = RequireSelection()
                if not oldName then
                    return
                end
                local newName = GetNameInput()
                local success, err = self:RenameConfig(oldName, newName)
                if not success then
                    self:Notify("Error", "Failed to rename config: " .. tostring(err) .. ".", "circle-x")
                    return
                end
                local cleanNew = self:SanitizeName(newName) or oldName
                self:Notify("Success", string.format("Renamed config %q to %q.", oldName, cleanNew), "circle-check")
                RefreshAndSelect(cleanNew)
                self:UpdateAutoloadLabel()
            end,
        })):AddButton("Copy", self:WithStyle("Button", {
            Text = "Copy",
            NoSave = true,
            Func = function()
                local source = RequireSelection()
                if not source then
                    return
                end
                local cleanDestination, destinationErr = self:SanitizeName(GetNameInput())
                if not cleanDestination then
                    self:Notify("Warning", "Invalid config name: " .. tostring(destinationErr) .. ".", "triangle-alert")
                    return
                end

                local function PerformCopy()
                    local success, err = self:CopyConfig(source, cleanDestination, true)
                    if not success then
                        self:Notify("Error", "Failed to copy config: " .. tostring(err) .. ".", "circle-x")
                        return
                    end
                    self:Notify(
                        "Success",
                        string.format("Copied config %q to %q.", source, cleanDestination),
                        "circle-check"
                    )
                    RefreshAndSelect(cleanDestination)
                end

                if self:FileExists(self:GetConfigFile(cleanDestination)) then
                    if nativeConfirm then
                        self:Confirm(
                            "Overwrite config",
                            string.format("A config named %q already exists. Overwrite it?", cleanDestination),
                            PerformCopy
                        )
                    else
                        self:Notify(
                            "Warning",
                            string.format("A config named %q already exists. Choose another name.", cleanDestination),
                            "triangle-alert"
                        )
                    end
                    return
                end

                PerformCopy()
            end,
        }))

        section:AddDivider()

        -- Import functionality
        section:AddInput("SaveManager_ImportData", self:WithStyle("Input", { Text = "Import Data:", NoSave = true }))
        section:AddButton("Import Config", self:WithStyle("Button", {
            Text = "Import Config",
            NoSave = true,
            Func = function()
                local configData = self.Library.Options.SaveManager_ImportData.Value
                if typeof(configData) ~= "string" or TrimString(configData) == "" then
                    self:Notify("Warning", "No config data provided.", "triangle-alert")
                    return
                end

                local success, err = self:ImportConfig(configData)
                if not success then
                    self:Notify("Error", "Failed to import config: " .. tostring(err) .. ".", "circle-x")
                    return
                end

                self:Notify("Success", "Config imported and applied.", "circle-check")
            end,
        }))

        section:AddDivider()

        section:AddButton("Set Autoload", self:WithStyle("Button", {
            Text = "Set Autoload",
            NoSave = true,
            Func = function()
                local name = RequireSelection()
                if not name then
                    return
                end

                local success, err = self:SaveAutoloadConfig(name)
                if not success then
                    self:Notify("Error", "Failed to set autoload config: " .. tostring(err) .. ".", "circle-x")
                    return
                end

                self:UpdateAutoloadLabel()
                self:Notify("Success", string.format("Set %q to auto load.", name), "circle-check")
            end,
        })):AddButton(self:WithStyle("Button", {
            Text = "Reset Autoload",
            NoSave = true,
            DoubleClick = true,
            Func = function()
                local function PerformReset()
                    local success, err = self:DeleteAutoLoadConfig("All")
                    if not success then
                        self:Notify("Error", "Failed to reset autoload config: " .. tostring(err) .. ".", "circle-x")
                        return
                    end

                    self:Notify("Success", "Set autoload to none.", "circle-check")
                    self:UpdateAutoloadLabel()
                end

                if nativeConfirm then
                    self:Confirm("Reset autoload", "Remove the autoload config for all scopes?", PerformReset)
                else
                    PerformReset()
                end
            end,
        }))

        self.AutoloadLabel = section:AddLabel("Current autoload config: " .. self:GetAutoloadConfig(), true)

        -- self:LoadAutoloadConfig()
        self:SetIgnoreIndexes(self.SectionIgnoreIndexes)
    end
end

return SaveManager
