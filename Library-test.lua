local cloneref = (cloneref or clonereference or function(instance: any)
    return instance
end)
local CoreGui: CoreGui = cloneref(game:GetService("CoreGui"))
local GuiService: GuiService = cloneref(game:GetService("GuiService"))
local Players: Players = cloneref(game:GetService("Players"))
local RunService: RunService = cloneref(game:GetService("RunService"))
local SoundService: SoundService = cloneref(game:GetService("SoundService"))
local UserInputService: UserInputService = cloneref(game:GetService("UserInputService"))
local TextService: TextService = cloneref(game:GetService("TextService"))
local Teams: Teams = cloneref(game:GetService("Teams"))
local TweenService: TweenService = cloneref(game:GetService("TweenService"))

local getgenv = getgenv or function()
    return shared
end
local setclipboard = setclipboard or nil
local SetClipboard = setclipboard or toclipboard or (syn and syn.write_clipboard) or nil
local protectgui = protectgui or (syn and syn.protect_gui) or function() end
local gethui = gethui or function()
    return CoreGui
end

local LocalPlayer = Players.LocalPlayer or Players.PlayerAdded:Wait()
local Mouse = cloneref(LocalPlayer:GetMouse())

local Labels = {}
local Buttons = {}
local Toggles = {}
local Options = {}
local Tooltips = {}

local BaseURL = "https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/"
local CustomImageManager = {}
local CustomImageManagerAssets = {
    TransparencyTexture = {
        RobloxId = 139785960036434,
        Path = "Obsidian/assets/TransparencyTexture.png",
        URL = BaseURL .. "assets/TransparencyTexture.png",

        Id = nil,
    },

    SaturationMap = {
        RobloxId = 4155801252,
        Path = "Obsidian/assets/SaturationMap.png",
        URL = BaseURL .. "assets/SaturationMap.png",

        Id = nil,
    },

    LoadingIcon = {
        RobloxId = 97544096941083,
        Path = "Obsidian/assets/LoadingIcon.png",
        URL = BaseURL .. "assets/LoadingIcon.png",

        Id = nil,
    },

    CheckIcon = {
        RobloxId = 97682394690683,
        Path = "Obsidian/assets/CheckIcon.png",
        URL = BaseURL .. "assets/CheckIcon.png",

        Id = nil,
    },

    GlowTexture = {
        RobloxId = 0,
        Path = "Obsidian/assets/GlowTexture.png",
        URL = "https://raw.githubusercontent.com/doihi/obsidian/main/asset/glow_texture.png",

        Id = nil,
    },
}
do
    local function RecursiveCreatePath(Path: string, IsFile: boolean?)
        if not isfolder or not makefolder then
            return
        end

        local Segments = Path:split("/")
        local TraversedPath = ""

        if IsFile then
            table.remove(Segments, #Segments)
        end

        for _, Segment in ipairs(Segments) do
            if not isfolder(TraversedPath .. Segment) then
                makefolder(TraversedPath .. Segment)
            end

            TraversedPath = TraversedPath .. Segment .. "/"
        end

        return TraversedPath
    end

    function CustomImageManager.AddAsset(
        AssetName: string,
        RobloxAssetId: number,
        URL: string,
        ForceRedownload: boolean?
    )
        if CustomImageManagerAssets[AssetName] ~= nil then
            error(string.format("Asset %q already exists", AssetName))
        end

        assert(typeof(RobloxAssetId) == "number", "RobloxAssetId must be a number")

        CustomImageManagerAssets[AssetName] = {
            RobloxId = RobloxAssetId,
            Path = string.format("Obsidian/custom_assets/%s", AssetName),
            URL = URL,

            Id = nil,
        }

        CustomImageManager.DownloadAsset(AssetName, ForceRedownload)
    end

    function CustomImageManager.GetAsset(AssetName: string)
        if not CustomImageManagerAssets[AssetName] then
            return nil
        end

        local AssetData = CustomImageManagerAssets[AssetName]
        if AssetData.Id then
            return AssetData.Id
        end

        local AssetID = string.format("rbxassetid://%s", AssetData.RobloxId)

        if getcustomasset then
            local Success, NewID = pcall(getcustomasset, AssetData.Path)

            if Success and NewID then
                AssetID = NewID
            end
        end

        AssetData.Id = AssetID
        return AssetID
    end

    function CustomImageManager.DownloadAsset(AssetName: string, ForceRedownload: boolean?)
        if not getcustomasset or not writefile or not isfile then
            return false, "missing functions"
        end

        local AssetData = CustomImageManagerAssets[AssetName]

        RecursiveCreatePath(AssetData.Path, true)

        if ForceRedownload ~= true and isfile(AssetData.Path) then
            return true, nil
        end

        local success, errorMessage = pcall(function()
            writefile(AssetData.Path, game:HttpGet(AssetData.URL))
        end)

        return success, errorMessage
    end

    for AssetName, _ in CustomImageManagerAssets do
        CustomImageManager.DownloadAsset(AssetName)
    end
end

local Library = {
    LocalPlayer = LocalPlayer,
    IsRobloxFocused = true,

    --// Device \\--
    DevicePlatform = nil,
    IsMobile = false,

    --// Obsidian Windows \\--
    ScreenGui = nil,
    Floats = nil,
    Overlay = nil,

    Window = nil,
    WindowContainer = nil,

    --// Window ready gate (blocks callback dispatch until the splash reveal finishes)
    WindowReady = false,
    SplashReadyQueue = {},

    --// Search \\--
    SearchText = "",
    Searching = false,
    GlobalSearch = false,
    FuzzySearch = true,
    SearchValues = true,
    LastSearchTab = nil,

    --// Tabs \\--
    ActiveTab = nil,
    PreviousTab = nil,
    Tabs = {},
    TabButtons = {},

    --// Dependency Boxes \\--
    DependencyBoxes = {},

    --// Keybinds Frame \\--
    KeybindFrame = nil,
    KeybindContainer = nil,
    KeybindToggles = {},

    --// Notifications \\--
    Notifications = {},
    NotifySide = "Right",
    NotifyTweenInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    NotificationHistory = {},
    NotificationHistoryLimit = 30,
    NotificationHistoryKeybind = Enum.KeyCode.RightAlt,
    NotificationHistoryFrame = nil,
    NotificationHistoryContainer = nil,
    NotificationHistoryOpen = false,
    NotificationHistorySearchText = "",
    NotificationHistorySearchBox = nil,
    NotificationHistoryRestPos = nil,
    NotificationUnreadCount = 0,
    NotificationBadge = nil,
    NotificationBadges = {},
    NotificationBell = nil,
    NotificationBellMini = nil,
    NotificationTypeColors = {
        Error = Color3.fromRGB(255, 76, 76),
        Warning = Color3.fromRGB(255, 176, 32),
        Success = Color3.fromRGB(96, 216, 118),
        Info = Color3.fromRGB(96, 165, 255),
    },

    Popups = {},
    PopupCounter = 0,
    ActiveExpandedDropdown = nil,

    --// Dialogues \\--
    Dialogues = {},
    ActiveDialog = nil,
    MainFrame = nil,

    --// Loading Window \\--
    ActiveLoading = nil,

    --// Context Menu \\--
    ContextMenus = {}, 

    --// Corners \\--
    Corners = {},
    SpecificCorners = {},
    PillCorners = {},

    --// Animations \\--
    TweenInfo = TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    TabTransitionInfo = TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    TabSwipeOffset = 26,
    TabSwipeFrom = "bottom",

    WindowAnimationInfo = TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    DropdownTransitionInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    KeyPickerTransitionInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),

    GroupboxTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    RotatingChevronTweenInfo = TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out),
    TabIconSpinInfo = TweenInfo.new(0.5, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    SmoothScrollInfo = TweenInfo.new(0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    SmoothScrollDistance = 120,

    Animations = {
        ToggleWindow = false,
        TabSwitch = false,
        Groupbox = false,
        Dropdown = false,
        KeyPicker = false,
        ButtonClick = true,
    },

    --// States \\--
    Toggled = false,
    Unloaded = false,

    --// Elements \\--
    Labels = Labels,
    Buttons = Buttons,
    Toggles = Toggles,
    Options = Options,

    --// Options \\--
    ToggleKeybind = Enum.KeyCode.RightControl,
    ShowToggleFrameInKeybinds = true,

    NotifyOnError = false,
    ShowCustomCursor = true,
    ForceCheckbox = false,

    CantDragForced = false,
    DraggableElements = {},

    --// Pop Out \\--
    PopOutSnapDistance = 80,
    PopOutDragThreshold = 8,
    PopOutHoldTime = 0.15,

    --// Signals \\--
    Signals = {},
    UnloadSignals = {},

    OriginalMinSize = Vector2.new(480, 360),
    MinSize = Vector2.new(480, 360),
    DPIScale = 1,
    CornerRadius = 4,

    --// Scheme \\--
    IsLightTheme = false,
    Scheme = {
        BackgroundColor = Color3.fromRGB(15, 15, 15),
        MainColor = Color3.fromRGB(25, 25, 25),
        AccentColor = Color3.fromRGB(125, 85, 255),
        SecondaryAccentColor = Color3.fromRGB(180, 200, 255),
        OutlineColor = Color3.fromRGB(40, 40, 40),
        FontColor = Color3.new(1, 1, 1),
        Font = Font.fromEnum(Enum.Font.Code),

        RedColor = Color3.fromRGB(255, 50, 50),
        BlueColor = Color3.fromRGB(80, 155, 255),
        DestructiveColor = Color3.fromRGB(220, 38, 38),
        DarkColor = Color3.new(0, 0, 0),
        WhiteColor = Color3.new(1, 1, 1),

        BackgroundImage = ""
    },

    --// Registry \\--
    Registry = {},
    Scales = {},
    ScalesOffset = {},

    --// Mouse \\--
    OriginalMouseIconEnabled = UserInputService.MouseIconEnabled,
    ShowCursorBinding = string.sub(tostring({}), 10),

    --// Image Manager \\--
    ImageManager = CustomImageManager,

    --// Misc \\--
    Notify = nil, Toggle = nil -- we love luau lsp
}

if RunService:IsStudio() then
    if UserInputService.TouchEnabled and not UserInputService.MouseEnabled then
        Library.IsMobile = true
        Library.OriginalMinSize = Vector2.new(480, 240)
    else
        Library.IsMobile = false
        Library.OriginalMinSize = Vector2.new(480, 360)
    end
else
    pcall(function()
        Library.DevicePlatform = UserInputService:GetPlatform()
    end)

    Library.IsMobile = (Library.DevicePlatform == Enum.Platform.Android or Library.DevicePlatform == Enum.Platform.IOS)
    Library.OriginalMinSize = Library.IsMobile and Vector2.new(480, 240) or Vector2.new(480, 360)
end

local Templates = {
    --// UI \\--
    Frame = {
        BorderSizePixel = 0,
    },
    ImageLabel = {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
    },
    ImageButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
    },
    ScrollingFrame = {
        BorderSizePixel = 0,
    },
    TextLabel = {
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextButton = {
        AutoButtonColor = false,
        BorderSizePixel = 0,
        FontFace = "Font",
        RichText = true,
        TextColor3 = "FontColor",
    },
    TextBox = {
        BorderSizePixel = 0,
        FontFace = "Font",
        PlaceholderColor3 = function()
            local H, S, V = Library.Scheme.FontColor:ToHSV()
            return Color3.fromHSV(H, S, V / 2)
        end,
        Text = "",
        TextColor3 = "FontColor",
    },
    UIListLayout = {
        SortOrder = Enum.SortOrder.LayoutOrder,
    },
    UIStroke = {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
    },

    --// Library \\--
    Window = {
        Title = "No Title",
        --// Startup splash overlay. Off by default; pass Splash = true to enable.
        Splash = false,
        --// Name shown on the splash overlay only; defaults to Title
        SplashTitle = nil,
        Footer = "No Footer",
        CopyableFooter = true,

        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(720, 600),
        IconSize = UDim2.fromOffset(30, 30),

        AutoShow = true,
        Center = true,
        Resizable = true,
        AlwaysOnTop = false,

        --// Window Snapping \\--
        Snapping = false,
        SnapDistance = 28,
        SnapMargin = 8,
        SnapAvoidCoreGui = true,

        SearchbarSize = UDim2.fromScale(1, 1),
        GlobalSearch = false,
        FuzzySearch = true,
        SearchValues = true,
        SearchKeybind = Enum.KeyCode.F,
        DisableSearchKeybind = false,

        Minimizable = true,
        MinimizeKeybind = nil,
        MinimizedWidth = 300,
        MinimizedSubtitle = "",
        AutoMinimize = false,

        CornerRadius = 4,
        NotifySide = "Right",
        DisableNotificationBell = false,
        ShowCustomCursor = true,

        --// Glow (halo around the whole window): solid red by default.
        --// Set Glow = false to turn it off, or GlowGradient = true for a
        --// red -> black gradient halo (GlowColorSequence / GlowGradientRotation).
        Glow = true,
        GlowGradient = false,
        GlowColor = Color3.fromRGB(255, 45, 45),
        GlowColorSequence = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 45, 45)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
        }),
        GlowGradientRotation = 45,

        --// Soft drop shadow behind the window (low-risk visual polish)
        Shadow = true,
        ShadowTransparency = 0.55,
        ShadowSize = 22,
        ShadowOffset = Vector2.new(0, 6),
        ShadowColor = "DarkColor",

        --// Gradient overlay on the main window background: black -> a hint of dark red.
        --// Set Gradient = false for the plain background.
        Gradient = true,
        GradientColorSequence = ColorSequence.new({
            ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
            ColorSequenceKeypoint.new(1, Color3.fromRGB(140, 20, 26)),
        }),
        GradientTransparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.7),
            NumberSequenceKeypoint.new(1, 0.85),
        }),
        GradientRotation = 35,

        --// Background video (VideoFrame)
        BackgroundVideo = nil,
        BackgroundVideoTransparency = 0.15,
        BackgroundVideoLooped = true,
        BackgroundVideoPlaying = true,
        BackgroundVideoVolume = 0,

        --// Fullscreen backdrop behind everything
        FullscreenBackground = false,
        FullscreenBackgroundColor = Color3.fromRGB(0, 0, 0),
        FullscreenBackgroundTransparency = 0.35,
        FullscreenBackgroundImage = nil,
        FullscreenBackgroundImageTransparency = 0.2,

        Font = Enum.Font.Code,
        ToggleKeybind = Enum.KeyCode.RightControl,

        ShowMobileButtons = true,
        MobileButtonsSide = "Left",

        UnlockMouseWhileOpen = true,

        EnableSidebarResize = false,
        EnableCompacting = true,
        DisableCompactingSnap = false,
        SidebarCompacted = false,
        MinContainerWidth = 256,

        --// Tab placement: "Top" (default, pill row under the title bar, content
        --// takes the full width) or "Sidebar" (the original left tab column).
        TabPlacement = "Top",

        --// Snapping \\--
        --// Fixed width of the left tab column (no longer 30% of the window)
        SidebarWidth = 180,
        MinSidebarWidth = 128,
        SidebarCompactWidth = 52,
        SidebarCollapseThreshold = 0.5,

        --// Dragging \\--
        CompactWidthActivation = 128,

        --// Background \\--
        BackgroundImage = "",

        --// Animations \\--
        Animations = {
            ToggleWindow = false,
            TabSwitch = false,
            Groupbox = false,
            Dropdown = false,
            KeyPicker = false,
            SubTabUnderline = true,
        },

        TabTransitionTime = 0.22,
        TabSwipeOffset = 26,
        TabSwipeFrom = "bottom",
          TabButtonsStyle = {
              Gap = 4,
              Padding = 6,
              CornerRadius = 6,
            Indicator = false,
            IndicatorOrientation = "horizontal",
            IndicatorWidth = 2,
            IndicatorHeight = 20,
            --// Active main-tab aura: no fill inside the tab. A red -> black gradient
            --// ring sits just outside the tab edge (like an outline), with a soft
            --// glow spilling further out. Set ActiveAura = false to disable it.
            ActiveAura = true,
            ActiveAuraRotation = 45,
            ActiveAuraGlowSize = 1,
            ActiveAuraColorSequence = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 45, 45)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
            }),
            ActiveAuraTransparency = NumberSequence.new({
                NumberSequenceKeypoint.new(0, 0.2),
                NumberSequenceKeypoint.new(1, 0.5),
            }),
        },
    },
    Groupbox = {
        Side = 1,
        Name = "Groupbox",
        IconName = nil,
        Description = nil,
        Visible = true,
        Collapsed = false,
        DisableCollapsing = false,
        PopOut = true,
    },
    Tabbox = {
        Side = 1,
        Name = nil,
        PopOut = true,
    },
    Dialog = {
        Title = "Dialog",
        Description = "Description",
        AutoDismiss = true,
        OutsideClickDismiss = true,
        FooterButtons = {}
    },
    Popup = {
        Title = "Popup",
        Description = "Description",
        Icon = nil,
        Time = 4,
        Persist = false,
        AutoDismiss = true,
        Dismissible = true,
        CloseButton = true,
        ShowOverlay = false,
        OutsideClickDismiss = true,
        OverlayTransparency = 0.74,
        Width = 360,
        MaxWidth = 460,
        Position = nil,
        AnchorPoint = nil,
        AccentColor = nil,
        IconColor = nil,
        TitleColor = nil,
        DescriptionColor = nil,
        Actions = {},
    },
    Loading = {
        Title = "mspaint",
        Icon = 95816097006870,
        IconSize = UDim2.fromOffset(30, 30),

        LoadingIcon = CustomImageManager.GetAsset("LoadingIcon"),
        LoadingIconColor = nil,
        LoadingIconTweenTime = 1,

        CurrentStep = 0,
        TotalSteps = 10,

        ShowSidebar = false,
        AutoResizeHeight = false,
        AlwaysOnTop = true,

        WindowWidth = 450,
        WindowHeight = 275,

        ContentWidth = 450,
        SidebarWidth = 250,
    },
    Toggle = {
        Text = "Toggle",
        Default = false,

        Callback = function() end,
        Changed = function() end,

        Risky = false,
        Disabled = false,
        Visible = true,
    },
    Input = {
        Text = "Input",
        Default = "",
        Finished = false,
        Numeric = false,
        ClearTextOnFocus = true,
        ClearTextOnBlur = false,
        Placeholder = "",
        AllowEmpty = true,
        EmptyReset = "---",

        Callback = function() end,
        Changed = function() end,
        VerifyValue = nil,

        Disabled = false,
        Visible = true,
    },
    Slider = {
        Text = "Slider",
        Default = 0,
        Min = 0,
        Max = 100,
        Rounding = 0,

        Prefix = "",
        Suffix = "",

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,

        AllowRightClickInput = true
    },
    Dropdown = {
        Values = {},
        DisabledValues = {},
        ValueImages = {},

        Multi = false,
        DragSelect = false,
        MaxVisibleDropdownItems = 8,

        SelectAllButtons = false,

        Expandable = true,
        ExpandColumns = 2,

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    PriorityDropdown = {
        Values = {},

        Default = {},

        MaxVisibleDropdownItems = 8,
        Searchable = true,

        Expandable = true,

        FormatDisplayValue = nil,

        Callback = function() end,
        Changed = function() end,

        Disabled = false,
        Visible = true,
    },
    Viewport = {
        Object = nil,
        Camera = nil,
        Clone = true,
        AutoFocus = true,
        Interactive = false,
        Height = 200,
        Visible = true,
    },
    Image = {
        Image = "",
        Transparency = 0,
        BackgroundTransparency = 0,
        Color = Color3.new(1, 1, 1),
        RectOffset = Vector2.zero,
        RectSize = Vector2.zero,
        ScaleType = Enum.ScaleType.Fit,
        Height = 200,
        Visible = true,
    },
    PlayerInfo = {
        Player = nil,
        UserId = nil,
        Title = "",
        Description = "",
        Thumbnail = nil,
        ThumbnailType = nil,
        Height = nil,
        Visible = true,
    },
    Video = {
        Video = "",
        Looped = false,
        Playing = false,
        Volume = 1,
        Height = 200,
        Visible = true,
    },
    UIPassthrough = {
        Instance = nil,
        Height = 24,
        Visible = true,
    },

    --// Addons \\-
    KeyPicker = {
        Text = "KeyPicker",

        Default = "None",
        DefaultModifiers = {},

        Blacklisted = {},
        BlacklistedModifiers = {},
        Whitelisted = {},
        WhitelistedModifiers = {},

        Mode = "Toggle",
        Modes = { "Always", "Toggle", "Hold" },
        SyncToggleState = false,

        Callback = function() end,
        ChangedCallback = function() end,
        Changed = function() end,
        Clicked = function() end,
    },
    ColorPicker = {
        Default = Color3.new(1, 1, 1),

        Resizable = true,

        Callback = function() end,
        Changed = function() end,
    },
}

local Places = {
    Bottom = { 0, 1 },
    Right = { 1, 0 },
}
local Sizes = {
    Left = { 0.5, 1 },
    Right = { 0.5, 1 },
}
local SideIndex = {
    left = 1,
    right = 2,
}

--// Scheme Functions \\--
local SchemeReplaceAlias = {
    RedColor = "Red",
    WhiteColor = "White",
    DarkColor = "Dark"
}

local SchemeAlias = {
    Red = "RedColor",
    Blue = "BlueColor",
    White = "WhiteColor",
    Dark = "DarkColor"
}

local function GetSchemeValue(Index)
    if not Index then
        return nil
    end

    local ReplaceAliasIndex = SchemeReplaceAlias[Index]
    if ReplaceAliasIndex and Library.Scheme[ReplaceAliasIndex] ~= nil then
        Library.Scheme[Index] = Library.Scheme[ReplaceAliasIndex]
        Library.Scheme[ReplaceAliasIndex] = nil

        return Library.Scheme[Index]
    end

    local AliasIndex = SchemeAlias[Index]
    if AliasIndex and Library.Scheme[AliasIndex] ~= nil then
        warn(string.format("Scheme Value %q is deprecated, please use %q instead.", Index, AliasIndex))
        return Library.Scheme[AliasIndex]
    end

    return Library.Scheme[Index]
end

--// Secondary accent color (Corvus-style): returns SecondaryAccentColor or lerps AccentColor toward white
function Library:GetSecondaryAccent(): Color3
    local Secondary = Library.Scheme.SecondaryAccentColor
    if typeof(Secondary) == "Color3" then
        return Secondary
    end
    return Library.Scheme.AccentColor:Lerp(Color3.fromRGB(236, 242, 255), 0.6)
end

--// Basic Functions \\--
local function WaitForEvent(Event, Timeout, Condition)
    local Bindable = Instance.new("BindableEvent")
    local Connection = Event:Once(function(...)
        if not Condition or typeof(Condition) == "function" and Condition(...) then
            Bindable:Fire(true)
        else
            Bindable:Fire(false)
        end
    end)
    task.delay(Timeout, function()
        Connection:Disconnect()
        Bindable:Fire(false)
    end)

    local Result = Bindable.Event:Wait()
    Bindable:Destroy()

    return Result
end

local function IsMouseInput(Input: InputObject, IncludeM2: boolean?)
    return Input.UserInputType == Enum.UserInputType.MouseButton1
        or (IncludeM2 == true and Input.UserInputType == Enum.UserInputType.MouseButton2)
        or Input.UserInputType == Enum.UserInputType.Touch
end
local function IsClickInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and Input.UserInputState == Enum.UserInputState.Begin
        and Library.IsRobloxFocused
end
local function IsHoverInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Input.UserInputState == Enum.UserInputState.Change
end
local function IsDragInput(Input: InputObject, IncludeM2: boolean?)
    return IsMouseInput(Input, IncludeM2)
        and (Input.UserInputState == Enum.UserInputState.Begin or Input.UserInputState == Enum.UserInputState.Change)
        and Library.IsRobloxFocused
end
local function IsMouseClickInput(Input: InputObject)
    return Input.UserInputType == Enum.UserInputType.MouseButton1 or
        Input.UserInputType == Enum.UserInputType.MouseButton2 or
        Input.UserInputType == Enum.UserInputType.MouseButton3
end
local function IsMovementInput(Input: InputObject)
    return (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch)
        and Library.IsRobloxFocused
end

local function GetTableSize(Table: { [any]: any })
    local Size = 0

    for _, _ in Table do
        Size += 1
    end

    return Size
end
local function IsSequentialArray(Table: { [any]: any })
    for Key in Table do
        if typeof(Key) ~= "number" or Key < 1 or Key % 1 ~= 0 then
            return false
        end
    end

    return true
end

local function StopTween(Tween: TweenBase, Destroy: boolean?)
    if not Tween then
        return
    end

    if Tween.PlaybackState == Enum.PlaybackState.Playing then
        Tween:Cancel()
    end

    if Destroy == true then
        pcall(Tween.Destroy, Tween)
    end
end

function Library:ApplySmoothScroll(ScrollingFrame: ScrollingFrame, PixelsPerTick: number?)
    if typeof(ScrollingFrame) ~= "Instance" then
        return
    end
    if not ScrollingFrame:IsA("ScrollingFrame") then
        return
    end
    if ScrollingFrame:GetAttribute("SmoothScrollApplied") then
        return
    end
    ScrollingFrame:SetAttribute("SmoothScrollApplied", true)

    local Distance = PixelsPerTick or Library.SmoothScrollDistance or 120
    local ActiveTween: Tween? = nil

    local function SmoothScroll(Delta: number)
        if not ScrollingFrame.Parent then
            return
        end

        local Target = ScrollingFrame.CanvasPosition + Vector2.new(0, Delta)
        local MaxY = math.max(0, ScrollingFrame.AbsoluteCanvasSize.Y - ScrollingFrame.AbsoluteWindowSize.Y)
        Target = Vector2.new(Target.X, math.clamp(Target.Y, 0, MaxY))

        if ActiveTween then
            StopTween(ActiveTween)
        end
        ActiveTween = TweenService:Create(ScrollingFrame, Library.SmoothScrollInfo, {
            CanvasPosition = Target,
        })
        ActiveTween:Play()
    end

    ScrollingFrame.MouseWheelForward:Connect(function()
        SmoothScroll(-Distance)
    end)
    ScrollingFrame.MouseWheelBackward:Connect(function()
        SmoothScroll(Distance)
    end)
end

local function Trim(Text: string)
    return Text:match("^%s*(.-)%s*$")
end
local function Round(Value, Rounding)
    assert(Rounding >= 0, "Invalid rounding number.")

    if Rounding == 0 then
        return math.floor(Value)
    end

    return tonumber(string.format("%." .. Rounding .. "f", Value))
end

--// Fuzzy Search \\--
local function FuzzyScore(Text: string, Search: string): (boolean, number)
    if Search == "" then
        return true, 0
    end
    if Text == "" then
        return false, 0
    end

    --// Fast path: literal substring match (also the best possible score) \\--
    local ExactIdx = Text:find(Search, 1, true)
    if ExactIdx then
        local PrevChar = ExactIdx > 1 and Text:sub(ExactIdx - 1, ExactIdx - 1) or ""
        local AtBoundary = ExactIdx == 1 or PrevChar:match("[%s%p_]") ~= nil

        return true, 1e5 - ExactIdx + (AtBoundary and 500 or 0) + (Search:len() * 5)
    end

    --// Fallback: fuzzy, in-order, non-consecutive character matching \\--
    local TextLen, SearchLen = Text:len(), Search:len()
    if SearchLen > TextLen then
        return false, 0
    end

    local SearchIdx = 1
    local Score = 0
    local RunLength = 0
    local LastMatchIdx = 0

    for TextIdx = 1, TextLen do
        if SearchIdx > SearchLen then
            break
        end

        if Text:sub(TextIdx, TextIdx) == Search:sub(SearchIdx, SearchIdx) then
            local PrevChar = TextIdx > 1 and Text:sub(TextIdx - 1, TextIdx - 1) or ""
            local AtBoundary = TextIdx == 1 or PrevChar:match("[%s%p_]") ~= nil

            RunLength = (LastMatchIdx == TextIdx - 1) and (RunLength + 1) or 1
            Score += 1 + (AtBoundary and 6 or 0) + math.min(RunLength - 1, 5) * 3

            LastMatchIdx = TextIdx
            SearchIdx += 1
        end
    end

    if SearchIdx <= SearchLen then
        return false, 0 --// Not every Search character was found, in order
    end

    Score -= (LastMatchIdx - SearchLen) * 0.05 --// Slightly favour tighter matches
    return true, Score
end

local function NormalizeSearch(Search: string): string
    return (Search:gsub("%s+", ""))
end

local function TryFuzzyMatch(Text: any, Search: string): (boolean, number)
    if typeof(Text) ~= "string" or Text == "" then
        return false, 0
    end

    return FuzzyScore(Text:lower(), Search)
end

local function FuzzyMatchScore(Text: any, Search: string): number
    if typeof(Text) ~= "string" or Text == "" then
        return 0
    end

    local Normalized = NormalizeSearch(Text:lower())
    local Matched, Score = FuzzyScore(Normalized, Search)
    if not Matched then
        return 0
    end

    if Normalized == Search then
        Score += 1000
    end

    return Score
end

local function MatchesSearch(ElementInfo, Search: string, ForceMatch: boolean?): boolean
    if not ElementInfo then
        return false
    end
    if ForceMatch then
        return true
    end

    if TryFuzzyMatch(ElementInfo.Text, Search) then
        return true
    end
    if TryFuzzyMatch(ElementInfo.Tooltip, Search) then
        return true
    end
    if TryFuzzyMatch(ElementInfo.DisabledTooltip, Search) then
        return true
    end

    --// Optional: search inside Dropdown value lists, so e.g. searching a specific option name reveals the Dropdown that contains it \\--
    if typeof(ElementInfo.Values) == "table" then
        local Checked = 0
        for Key, Value in ElementInfo.Values do
            Checked += 1
            if Checked > 200 then
                break
            end

            if TryFuzzyMatch(Value, Search) or (typeof(Value) ~= "string" and TryFuzzyMatch(tostring(Value), Search)) then
                return true
            end
            if typeof(Key) == "string" and TryFuzzyMatch(Key, Search) then
                return true
            end
        end
    end

    return false
end

local function GetPlayers(ExcludeLocalPlayer: boolean?)
    local PlayerList = Players:GetPlayers()

    if ExcludeLocalPlayer then
        local Idx = table.find(PlayerList, LocalPlayer)
        if Idx then
            table.remove(PlayerList, Idx)
        end
    end

    table.sort(PlayerList, function(Player1, Player2)
        return Player1.Name:lower() < Player2.Name:lower()
    end)

    return PlayerList
end
local function GetTeams()
    local TeamList = Teams:GetTeams()

    table.sort(TeamList, function(Team1, Team2)
        return Team1.Name:lower() < Team2.Name:lower()
    end)

    return TeamList
end

--// Returns the scrolling sides currently on screen (Sub Tab aware)
function Library:GetActiveSides(): { ScrollingFrame }
    local Tab = Library.ActiveTab
    if not Tab then
        return {}
    end

    if Tab.ActiveSubTab then
        return Tab.ActiveSubTab.Sides
    end

    return Tab.Sides or {}
end

function Library:UpdateDependencyBoxes()
    for _, Depbox in Library.DependencyBoxes do
        Depbox:Update(true)
    end

    if Library.Searching then
        Library:UpdateSearch(Library.SearchText)
    end
end

function Library:UpdateAddons(Parent)
    if not Parent or not Parent.Addons then
        return
    end

    for _, Addon in Parent.Addons do
        Addon:Update()
    end
end

local function CheckDepbox(Box, Search, ForceVisible: boolean?)
    local VisibleElements = 0
    local BestScore = 0

    for _, ElementInfo in Box.Elements do
        if ElementInfo.Type == "Divider" then
            ElementInfo.Holder.Visible = false
            continue
        elseif ElementInfo.SubButton then
            --// Check if any of the Buttons Name matches with Search
            local Visible = false

            --// Check if Search matches Element's Name and if Element is Visible
            if MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible then
                Visible = true
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
            else
                ElementInfo.Base.Visible = false
            end
            if MatchesSearch(ElementInfo.SubButton, Search, ForceVisible) and ElementInfo.SubButton.Visible then
                Visible = true
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.SubButton.Text, Search))
            else
                ElementInfo.SubButton.Base.Visible = false
            end
            ElementInfo.Holder.Visible = Visible
            if Visible then
                VisibleElements += 1
            end

            continue
        end

        --// Check if Search matches Element's Name and if Element is Visible
        if ElementInfo.Text and MatchesSearch(ElementInfo, Search, ForceVisible) and ElementInfo.Visible then
            ElementInfo.Holder.Visible = true
            VisibleElements += 1
            BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
        else
            ElementInfo.Holder.Visible = false
        end
    end

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        local DepVisible, DepScore = CheckDepbox(Depbox, Search, ForceVisible)
        VisibleElements += DepVisible
        if DepScore > BestScore then
            BestScore = DepScore
        end
    end

    Box.Holder.Visible = VisibleElements > 0
    return VisibleElements, BestScore
end
local function RestoreDepbox(Box)
    for _, ElementInfo in Box.Elements do
        ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

        if ElementInfo.SubButton then
            ElementInfo.Base.Visible = ElementInfo.Visible
            ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
        end
    end

    Box:Resize()
    Box.Holder.Visible = true

    for _, Depbox in Box.DependencyBoxes do
        if not Depbox.Visible then
            continue
        end

        RestoreDepbox(Depbox)
    end
end

--// Pop Out
function SyncPopOutVisibility(Box: any)
    if not Box.PopOutFloat then
        return
    end

    Box.PopOutFloat.Visible = Box.BoxHolder.Visible ~= false and Box.Visible ~= false
end

local function DimPopOutClone(Root: GuiObject)
    for _, Descendant in Root:QueryDescendants("TextLabel, TextButton, TextBox") do
        Descendant.TextTransparency = math.max(Descendant.TextTransparency, 0.45)
    end

    for _, Descendant in Root:QueryDescendants("ImageLabel, ImageButton") do
        Descendant.ImageTransparency = math.max(Descendant.ImageTransparency, 0.45)
    end

    for _, Descendant in Root:QueryDescendants("GuiButton") do
        Descendant.Active = false
        Descendant.AutoButtonColor = false
    end
end

local function IsScreenPointOutsideMain(Point: Vector2): boolean
    local MainFrame = Library.Window and Library.Window.MainFrame
    if not MainFrame or not Library.Toggled or not MainFrame.Visible then
        return true
    end

    return not Library:MouseIsOverFrame(MainFrame, Point)
end

local function GetTopFloatAt(Point: Vector2): GuiObject?
    local Best: GuiObject? = nil
    local BestOrder = -math.huge
    local Floats = Library.Floats

    for _, Surface in Library.DraggableElements do
        if not Surface or not Surface.Parent or not Surface.Visible then
            continue
        end
        if Floats and Surface.Parent ~= Floats then
            continue
        end
        if not Library:MouseIsOverFrame(Surface, Point) then
            continue
        end

        local SiblingIndex = tonumber(select(2, pcall(function() return Surface:GetSiblingIndex() end))) or 0
        local Order = Surface.ZIndex * 100000 + SiblingIndex
        if Order >= BestOrder then
            BestOrder = Order
            Best = Surface
        end
    end

    return Best
end

local function GetPopOutBodyMaxHeight(Box: any, Reserved: number): number
    local Float = Box.PopOutFloat
    local ScreenGui = Library.ScreenGui
    if not Float or not ScreenGui then
        return math.huge
    end

    local Gap = 12 * Library.DPIScale
    local MaxBottom = ScreenGui.AbsolutePosition.Y + ScreenGui.AbsoluteSize.Y - Gap
    local Available = math.min(MaxBottom - Float.AbsolutePosition.Y, ScreenGui.AbsoluteSize.Y * 0.9)

    return math.max(0, Available / Library.DPIScale - Reserved)
end

--// Search
local function ApplySearchToTab(Tab, Search)
    if not Tab then
        return false, 0
    end

    local HasVisible = false
    local BestScore = 0

    --// If the Tab itself matches Search (by name/description), don't filter out its contents -- pull everything in the Tab along with it \\--
    local TabMatches = TryFuzzyMatch(Tab.Name, Search) or TryFuzzyMatch(Tab.Description, Search)
    BestScore = math.max(BestScore, FuzzyMatchScore(Tab.Name, Search), FuzzyMatchScore(Tab.Description, Search))

    for _, Groupbox in Tab.Groupboxes do
        if Groupbox.Visible == false then
            continue
        end

        --// Optional: matching the Groupbox's own name/description reveals every element inside it, without needing each one to match too
        local GroupboxMatches = TabMatches or (TryFuzzyMatch(Groupbox.Name, Search) or TryFuzzyMatch(Groupbox.Description, Search))
        BestScore = math.max(BestScore, FuzzyMatchScore(Groupbox.Name, Search), FuzzyMatchScore(Groupbox.Description, Search))

        local VisibleElements = 0
        for _, ElementInfo in Groupbox.Elements do
            if ElementInfo.Type == "Divider" then
                ElementInfo.Holder.Visible = GroupboxMatches and ElementInfo.Visible ~= false
                continue
            elseif ElementInfo.SubButton then
                --// Check if any of the Buttons Name matches with Search
                local Visible = false
                if MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible then
                    Visible = true
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
                else
                    ElementInfo.Base.Visible = false
                end

                if MatchesSearch(ElementInfo.SubButton, Search, GroupboxMatches) and ElementInfo.SubButton.Visible then
                    Visible = true
                    BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.SubButton.Text, Search))
                else
                    ElementInfo.SubButton.Base.Visible = false
                end

                ElementInfo.Holder.Visible = Visible
                if Visible then
                    VisibleElements += 1
                end

                continue
            end

            --// Check if Search matches Element's Name and if Element is Visible
            if ElementInfo.Text and MatchesSearch(ElementInfo, Search, GroupboxMatches) and ElementInfo.Visible then
                ElementInfo.Holder.Visible = true
                VisibleElements += 1
                BestScore = math.max(BestScore, FuzzyMatchScore(ElementInfo.Text, Search))
            else
                ElementInfo.Holder.Visible = false
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            if not Depbox.Visible then
                continue
            end

            local DepVisible, DepScore = CheckDepbox(Depbox, Search, GroupboxMatches)
            VisibleElements += DepVisible
            if DepScore > BestScore then
                BestScore = DepScore
            end
        end

        --// Update Groupbox Size and Visibility if found any element
        if VisibleElements > 0 then
            Groupbox:Resize()
            HasVisible = true
        end
        Groupbox.BoxHolder.Visible = VisibleElements > 0
        SyncPopOutVisibility(Groupbox)
    end

    for _, Tabbox in Tab.Tabboxes do
        local VisibleTabs = 0
        local VisibleElements = {}
        local SubTabScores = {}

        for _, SubTab in Tabbox.Tabs do
            VisibleElements[SubTab] = 0

            --// Optional: matching a Tabbox sub-tab's own name reveals every element inside it, without needing each one to match too
            local SubTabMatches = TabMatches or TryFuzzyMatch(SubTab.Name, Search)
            local SubScore = FuzzyMatchScore(SubTab.Name, Search)
            BestScore = math.max(BestScore, SubScore)

            for _, ElementInfo in SubTab.Elements do
                if ElementInfo.Type == "Divider" then
                    ElementInfo.Holder.Visible = SubTabMatches and ElementInfo.Visible ~= false
                    continue
                elseif ElementInfo.SubButton then
                    --// Check if any of the Buttons Name matches with Search
                    local Visible = false
                    if MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible then
                        Visible = true
                        local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
                    else
                        ElementInfo.Base.Visible = false
                    end

                    if MatchesSearch(ElementInfo.SubButton, Search, SubTabMatches) and ElementInfo.SubButton.Visible then
                        Visible = true
                        local ElementScore = FuzzyMatchScore(ElementInfo.SubButton.Text, Search)
                        SubScore = math.max(SubScore, ElementScore)
                        BestScore = math.max(BestScore, ElementScore)
                    else
                        ElementInfo.SubButton.Base.Visible = false
                    end

                    ElementInfo.Holder.Visible = Visible
                    if Visible then
                        VisibleElements[SubTab] += 1
                    end

                    continue
                end

                --// Check if Search matches Element's Name and if Element is Visible
                if ElementInfo.Text and MatchesSearch(ElementInfo, Search, SubTabMatches) and ElementInfo.Visible then
                    ElementInfo.Holder.Visible = true
                    VisibleElements[SubTab] += 1
                    local ElementScore = FuzzyMatchScore(ElementInfo.Text, Search)
                    SubScore = math.max(SubScore, ElementScore)
                    BestScore = math.max(BestScore, ElementScore)
                else
                    ElementInfo.Holder.Visible = false
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                if not Depbox.Visible then
                    continue
                end

                local DepVisible, DepScore = CheckDepbox(Depbox, Search, SubTabMatches)
                VisibleElements[SubTab] += DepVisible
                SubScore = math.max(SubScore, DepScore)
                BestScore = math.max(BestScore, DepScore)
            end

            SubTabScores[SubTab] = SubScore
        end

        local BestSubTab = nil
        local BestSubScore = -1

        for SubTab, Visible in VisibleElements do
            SubTab.ButtonHolder.Visible = Visible > 0
            if Visible > 0 then
                VisibleTabs += 1
                HasVisible = true

                local SubScore = SubTabScores[SubTab] or 0
                if SubScore > BestSubScore then
                    BestSubScore = SubScore
                    BestSubTab = SubTab
                end
            end
        end

        local ActiveSubTab = Tabbox.ActiveTab
        local ActiveSubVisible = ActiveSubTab and (VisibleElements[ActiveSubTab] or 0) > 0
        local ActiveSubScore = ActiveSubTab and (SubTabScores[ActiveSubTab] or -1) or -1

        if ActiveSubVisible and ActiveSubScore >= BestSubScore then
            ActiveSubTab:Resize()
        elseif BestSubTab then
            BestSubTab:Show()
        end

        --// Update Tabbox Visibility if any visible
        Tabbox.BoxHolder.Visible = VisibleTabs > 0
        SyncPopOutVisibility(Tabbox)
    end

    --// Recurse into Sub Tabs (they hold their own Groupboxes/Tabboxes)
    if Tab.SubTabs then
        local VisibleSubTabs = {}

        for _, SubTab in Tab.SubTabs do
            local SubVisible
            if TryFuzzyMatch(SubTab.Name, Search) then
                --// The Sub Tab itself is the hit, so show all of its contents
                ResetTab(SubTab)
                SubVisible = true
            else
                SubVisible = ApplySearchToTab(SubTab, Search)
            end
            VisibleSubTabs[SubTab] = SubVisible
            BestScore = math.max(BestScore, FuzzyMatchScore(SubTab.Name, Search))

            SubTab.Button.Visible = SubVisible
            if SubVisible then
                HasVisible = true
            end
        end

        --// Move off a Sub Tab that has nothing to show
        local Active = Tab.ActiveSubTab
        if Active and VisibleSubTabs[Active] == false then
            for SubTab, SubVisible in VisibleSubTabs do
                if SubVisible then
                    SubTab:Show()
                    break
                end
            end
        end
    end

    return HasVisible, BestScore
end
function ResetTab(Tab)
    if not Tab then
        return
    end

    for _, Groupbox in Tab.Groupboxes do
        for _, ElementInfo in Groupbox.Elements do
            ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

            if ElementInfo.SubButton then
                ElementInfo.Base.Visible = ElementInfo.Visible
                ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
            end
        end

        for _, Depbox in Groupbox.DependencyBoxes do
            if not Depbox.Visible then
                continue
            end

            RestoreDepbox(Depbox)
        end

        Groupbox:Resize()
        Groupbox.BoxHolder.Visible = Groupbox.Visible ~= false
        SyncPopOutVisibility(Groupbox)
    end

    for _, Tabbox in Tab.Tabboxes do
        for _, SubTab in Tabbox.Tabs do
            for _, ElementInfo in SubTab.Elements do
                ElementInfo.Holder.Visible = ElementInfo.Visible ~= false

                if ElementInfo.SubButton then
                    ElementInfo.Base.Visible = ElementInfo.Visible
                    ElementInfo.SubButton.Base.Visible = ElementInfo.SubButton.Visible
                end
            end

            for _, Depbox in SubTab.DependencyBoxes do
                if not Depbox.Visible then
                    continue
                end

                RestoreDepbox(Depbox)
            end

            SubTab.ButtonHolder.Visible = true
        end

        if Tabbox.ActiveTab then
            Tabbox.ActiveTab:Resize()
        end
        Tabbox.BoxHolder.Visible = true
        SyncPopOutVisibility(Tabbox)
    end

    if Tab.SubTabs then
        for _, SubTab in Tab.SubTabs do
            ResetTab(SubTab)
            SubTab.Button.Visible = true
        end
    end
end

function Library:UpdateSearch(SearchText)
    Library.SearchText = SearchText

    local TabsToSearch = {}
    for _, Tab in Library.Tabs do
        if typeof(Tab) == "table" and not Tab.IsKeyTab then
            table.insert(TabsToSearch, Tab)
        end
    end

    for _, Tab in TabsToSearch do
        ResetTab(Tab)
    end

    local Search = NormalizeSearch(SearchText:lower())
    if Trim(Search) == "" then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end
    if not Library.GlobalSearch and Library.ActiveTab and Library.ActiveTab.IsKeyTab then
        Library.Searching = false
        Library.LastSearchTab = nil
        return
    end

    Library.Searching = true

    local BestTab = nil
    local BestScore = -1
    local ActiveScore = -1
    local ActiveHasVisible = false

    for _, Tab in TabsToSearch do
        local HasVisible, Score = ApplySearchToTab(Tab, Search)
        if not HasVisible then
            continue
        end

        if Tab == Library.ActiveTab then
            ActiveHasVisible = true
            ActiveScore = Score
        end
        if Score > BestScore then
            BestScore = Score
            BestTab = Tab
        end
    end

    if not Library.GlobalSearch then
        for _, Tab in TabsToSearch do
            if Tab ~= BestTab then
                ResetTab(Tab)
            end
        end
    end

    local StayOnActive = ActiveHasVisible and ActiveScore >= BestScore
    if StayOnActive and Library.ActiveTab then
        Library.ActiveTab:RefreshSides()
    elseif BestTab then
        local SearchMarker = SearchText
        task.defer(function()
            if Library.SearchText ~= SearchMarker then
                return
            end

            if Library.ActiveTab ~= BestTab then
                BestTab:Show()
            elseif Library.ActiveTab then
                Library.ActiveTab:RefreshSides()
            end
        end)
    end

    Library.LastSearchTab = nil
end

function Library:AddToRegistry(Instance, Properties)
    Library.Registry[Instance] = Properties
end

function Library:RemoveFromRegistry(Instance)
    Library.Registry[Instance] = nil
end

function Library:UpdateColorsUsingRegistry()
    for Instance, Properties in Library.Registry do
        for Property, Index in Properties do
            local SchemeValue = GetSchemeValue(Index)

            if SchemeValue or typeof(Index) == "function" then
                Instance[Property] = SchemeValue or Index()
            end
        end
    end
end

function Library:SetDPIScale(DPIScale: number)
    Library.DPIScale = DPIScale / 100
    Library.MinSize = Library.OriginalMinSize * Library.DPIScale

    for _, UIScale in Library.Scales do
        UIScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[UIScale]) or 0)
    end

    for _, Option in Options do
        if Option.Type == "Dropdown" then
            Option:RecalculateListSize()
            Option:RefreshPool()
        end
    end

    for _, Notification in Library.Notifications do
        Notification:Resize()
    end

    (Library :: any):UpdateNotificationPositions(true)
end

function Library:GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
    local ConnectionType = typeof(Connection)
    if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
        table.insert(Library.Signals, Connection)
    end

    return Connection
end

function IsValidCustomIcon(Icon: string)
    return typeof(Icon) == "string" and (Icon:match("^rbxasset://textures/") or Icon:match("roblox%.com/asset/%?id=") or Icon:match("rbxthumb://type="))
end

local function IsCustomAssetIcon(Icon: string, IncludeAssetId: boolean)
    return typeof(Icon) == "string" and (Icon:match("^content://") or (Icon:match("^rbxasset://%x+/") or Icon:match("^rbxasset://[^/]+/")) or (IncludeAssetId == true and Icon:match("^rbxassetid://")))
end

type Icon = {
    Url: string,
    Id: number,
    IconName: string,
    ImageRectOffset: Vector2,
    ImageRectSize: Vector2,
}

type IconModule = {
    Icons: { string },
    GetAsset: (Name: string) -> Icon?,
}

local FetchIcons = false
local Icons: IconModule | nil = nil

function Library:GetIcon(IconName: string)
    if not FetchIcons or not Icons then
        return
    end

    local Success, Icon = pcall(Icons.GetAsset, IconName)
    if not Success then
        return
    end

    return Icon
end

function Library:GetCustomIcon(IconName: string): any
    if not IconName then
        return nil
    end

    if tonumber(IconName) then
        IconName = string.format("rbxassetid://%s", tostring(IconName))
    end

    if IsCustomAssetIcon(IconName, true) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
        }
    elseif IsValidCustomIcon(IconName) then
        return {
            Url = IconName,
            ImageRectOffset = Vector2.zero,
            ImageRectSize = Vector2.zero,
            Custom = true,
        }
    end

    local LucideIcon = Library:GetIcon(IconName)
    if LucideIcon then
        return LucideIcon
    end

    return nil
end

function Library:ApplyLucideIcon(ImageGui: any, Icon: any, Rotation: number?)
    if not ImageGui or not Icon then
        return
    end

    if not (ImageGui:IsA("ImageLabel") or ImageGui:IsA("ImageButton")) then
        return
    end

    ImageGui.Image = Icon.Url or ImageGui.Image
    ImageGui.ImageRectOffset = Icon.ImageRectOffset or ImageGui.ImageRectOffset 
    ImageGui.ImageRectSize = Icon.ImageRectSize or ImageGui.ImageRectSize
    ImageGui.Rotation = Rotation or ImageGui.Rotation
end

function Library:Validate(Table: { [string]: any }, Template: { [string]: any }): { [string]: any }
    if typeof(Table) ~= "table" then
        return Template
    end

    for k, v in Template do
        if typeof(k) == "number" then
            continue
        end

        if typeof(v) == "table" then
            Table[k] = Library:Validate(Table[k], v)
        elseif Table[k] == nil then
            Table[k] = v
        end
    end

    return Table
end

--// Creator Functions \\--
local function FillInstance(Table: { [string]: any }, Instance: GuiObject)
    local ThemeProperties = Library.Registry[Instance] or {}

    for key, value in Table do
        if key ~= "Text" then
            local SchemeValue = GetSchemeValue(value)

            if SchemeValue or typeof(value) == "function" then
                ThemeProperties[key] = value
                value = SchemeValue or value()
            else
                ThemeProperties[key] = nil
            end
        end

        pcall(function()
            Instance[key] = value
        end)
    end

    if GetTableSize(ThemeProperties) > 0 then
        Library.Registry[Instance] = ThemeProperties
    end
end

local function New(ClassName: string, Properties: { [string]: any }): any
    local InstanceGG = Instance.new(ClassName)

    if Templates[ClassName] then
        FillInstance(Templates[ClassName], InstanceGG)
    end
    FillInstance(Properties, InstanceGG)

    if Properties["Parent"] and not Properties["ZIndex"] then
        pcall(function()
            InstanceGG.ZIndex = Properties.Parent.ZIndex
        end)
    end

    if InstanceGG:IsA("TextButton") or InstanceGG:IsA("ImageButton") then
        local ClickScale = InstanceGG:FindFirstChild("ObsidianClickScale")
        if not ClickScale then
            ClickScale = Instance.new("UIScale")
            ClickScale.Name = "ObsidianClickScale"
            ClickScale.Scale = 1
            ClickScale.Parent = InstanceGG
        end
        InstanceGG.Activated:Connect(function()
            if not (Library.Animations and Library.Animations.ButtonClick) then
                return
            end
            local Down = TweenService:Create(ClickScale, TweenInfo.new(0.055, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 0.965 })
            local Up = TweenService:Create(ClickScale, TweenInfo.new(0.11, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1 })
            Down:Play()
            Down.Completed:Once(function() Up:Play() end)
        end)
    end

    return InstanceGG
end

--// Main Instances \\-
local function SafeParentUI(Instance: Instance, Parent: Instance | () -> Instance)
    local success, _error = pcall(function()
        if not Parent then
            Parent = CoreGui
        end

        local DestinationParent
        if typeof(Parent) == "function" then
            DestinationParent = Parent()
        else
            DestinationParent = Parent
        end

        Instance.Parent = DestinationParent
    end)

    if not (success and Instance.Parent) then
        Instance.Parent = Library.LocalPlayer:WaitForChild("PlayerGui", math.huge)
    end
end

local function ParentUI(UI: Instance, SkipHiddenUI: boolean?)
    if SkipHiddenUI then
        SafeParentUI(UI, CoreGui)
        return
    end

    pcall(protectgui, UI)
    SafeParentUI(UI, gethui)
end

local function SetAlwaysOnTop(Gui: ScreenGui, Enabled: boolean)
    if not Gui then
        return
    end

    pcall(function()
        if sethiddenproperty then
            sethiddenproperty(Gui, "OnTopOfCoreBlur", Enabled)
        elseif setscriptable then
            setscriptable(Gui, "OnTopOfCoreBlur", true)
            Gui.OnTopOfCoreBlur = Enabled
            setscriptable(Gui, "OnTopOfCoreBlur", false)
        end
    end)
end

local ScreenGui = New("ScreenGui", {
    Name = "Obsidian",
    DisplayOrder = 998,
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
})
ParentUI(ScreenGui)
Library.ScreenGui = ScreenGui

ScreenGui.DescendantRemoving:Connect(function(Instance)
    task.defer(function()
        if Instance.Parent and Instance:IsDescendantOf(ScreenGui) then
            return
        end

        Library:RemoveFromRegistry(Instance)
    end)
end)

ScreenGui.DescendantAdded:Connect(function(Descendant)
    if Descendant:IsA("ScrollingFrame") then
        Library:ApplySmoothScroll(Descendant)
    end
end)

local ModalElement = New("TextButton", {
    BackgroundTransparency = 1,
    Modal = false,
    Size = UDim2.fromScale(0, 0),
    AnchorPoint = Vector2.zero,
    Text = "",
    ZIndex = -999,
    Parent = ScreenGui,
})

--// Floats and Overlays
local Floats = New("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 10,
    Active = false,
    Parent = ScreenGui,
})

local Overlay = New("Frame", {
    BackgroundTransparency = 1,
    Size = UDim2.fromScale(1, 1),
    ZIndex = 20,
    Active = false,
    Parent = ScreenGui,
})

Library.Floats = Floats
Library.Overlay = Overlay

local BackgroundTargets = {}
local BackgroundAssetCache = {}
local BackgroundAssetPending = {}

local function safeGetCustomAsset(path)
    if getcustomasset then
        local Success, Result = pcall(getcustomasset, path)
        if Success then return Result end
    elseif getsynasset then
        local Success, Result = pcall(getsynasset, path)
        if Success then return Result end
    elseif syn and syn.get_custom_asset then
        local Success, Result = pcall(syn.get_custom_asset, path)
        if Success then return Result end
    end
    return nil
end

local function safeMakeFolder(path)
    if isfolder and not isfolder(path) then
        pcall(makefolder, path)
    elseif makefolder then
        pcall(makefolder, path)
    end
end

local function getBackgroundAsset(Value)
    if typeof(Value) == "number" then
        Value = "rbxassetid://" .. tostring(Value)
    end

    if typeof(Value) ~= "string" or Value == "" then
        return nil
    end

    if not Value:match("^https?://") then
        return Value:match("^rbxassetid://") and Value or "rbxassetid://" .. Value
    end

    return BackgroundAssetCache[Value]
end

local function requestBackgroundAsset(Value)
    if typeof(Value) ~= "string" or not Value:match("^https?://") then
        return
    end
    if BackgroundAssetCache[Value] or BackgroundAssetPending[Value] then
        return
    end

    BackgroundAssetPending[Value] = true
    task.spawn(function()
        local AssetId
        local Success, Result = pcall(function()
            safeMakeFolder("Obsidian")
            safeMakeFolder("Obsidian/custom_assets")

            local Name = Value:gsub("[^%w%._-]", "_")
            if #Name > 180 then
                Name = Name:sub(-180)
            end
            local FilePath = "Obsidian/custom_assets/bg_" .. Name

            if not isfile or not isfile(FilePath) then
                if not writefile then
                    return nil
                end
                local Ok, Data = pcall(game.HttpGet, game, Value)
                if not Ok or type(Data) ~= "string" or Data == "" then
                    return nil
                end
                local Written = pcall(writefile, FilePath, Data)
                if not Written then
                    return nil
                end
            end

            return safeGetCustomAsset(FilePath)
        end)

        if Success and Result and Result ~= "" then
            AssetId = Result
            BackgroundAssetCache[Value] = AssetId
        end

        BackgroundAssetPending[Value] = nil

        if Library.Scheme.BackgroundImage == Value then
            Library:RefreshBackgroundTargets()
        end
    end)
end

local function applyBackgroundTarget(Target, Asset)
    if not Target or not Target.Parent then
        BackgroundTargets[Target] = nil
        return
    end

    local Existing = Target:FindFirstChild("CustomBackground")
    if Existing then
        Existing:Destroy()
    end

    if not Asset then
        return
    end

    local Background = New("ImageLabel", {
        Name = "CustomBackground",
        Active = false,
        BackgroundTransparency = 1,
        Image = Asset,
        ImageTransparency = 0.5,
        Position = UDim2.fromScale(0, 0),
        ScaleType = Enum.ScaleType.Stretch,
        Size = UDim2.fromScale(1, 1),
        ZIndex = math.max(0, Target.ZIndex - 1),
        Parent = Target,
    })

    local Corner = Target:FindFirstChildOfClass("UICorner")
    if Corner then
        New("UICorner", {
            CornerRadius = Corner.CornerRadius,
            Parent = Background,
        })
    end
end

function Library:RegisterBackgroundTarget(Target)
    if not Target or not Target:IsA("GuiObject") then
        return
    end

    BackgroundTargets[Target] = true
    local Value = Library.Scheme.BackgroundImage
    local Asset = getBackgroundAsset(Value)
    if Asset then
        applyBackgroundTarget(Target, Asset)
    elseif typeof(Value) == "string" and Value:match("^https?://") then
        requestBackgroundAsset(Value)
    end
end

function Library:RefreshBackgroundTargets()
    local Value = Library.Scheme.BackgroundImage
    local Asset = getBackgroundAsset(Value)
    if typeof(Value) == "string" and Value:match("^https?://") and not Asset then
        requestBackgroundAsset(Value)
    end

    for Target in BackgroundTargets do
        applyBackgroundTarget(Target, Asset)
    end
end

--// Cursor
local Cursor, CursorCustomImage
do
    Cursor = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(9, 1),
        Visible = false,
        ZIndex = 11000,
        Parent = ScreenGui,
    })

    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.new(1, 2, 1, 2),
        ZIndex = 1,
        Parent = Cursor,
    })
    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "WhiteColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        ZIndex = 2,
        Parent = Cursor,
    })

    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(3, 11),
        ZIndex = 1,
        Parent = Cursor,
    })
    New("Frame", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = "WhiteColor",
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(1, 9),
        ZIndex = 2,
        Parent = Cursor,
    })

    CursorCustomImage = New("ImageLabel", {
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(20, 20),
        ZIndex = 3,
        Visible = false,
        Parent = Cursor,
    })
end

local function RestoreMouseIcon()
    pcall(function()
        RunService:UnbindFromRenderStep(Library.ShowCursorBinding)
        RunService.RenderStepped:Wait()
    end)

    UserInputService.MouseIconEnabled = Library.OriginalMouseIconEnabled
    if Cursor then Cursor.Visible = false end
end

--// Notification \\--
local NotificationArea
local NotifyOrder = {}
do
    NotificationArea = New("Frame", {
        AnchorPoint = Vector2.new(1, 0),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -6, 0, 6),
        Size = UDim2.new(0, 300, 1, -6),
        ZIndex = 200,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = NotificationArea,
        })
    )
end

--// Icons \\--
local CheckIcon, ArrowIcon, ResizeIcon, KeyIcon, MoveIcon, PopOutIcon, CloseIcon
function Library:SetIconModule(module: IconModule)
    FetchIcons = true
    Icons = module

    CheckIcon = Library:GetIcon("check")
    ArrowIcon = Library:GetIcon("chevron-up")
    ResizeIcon = Library:GetIcon("move-diagonal-2")
    KeyIcon = Library:GetIcon("key")
    MoveIcon = Library:GetIcon("move")
    PopOutIcon = Library:GetIcon("square-arrow-down-left")
    CloseIcon = Library:GetIcon("x")
end

local OnlineFetchIcons, OnlineIcons = pcall(function()
    return (loadstring(
        game:HttpGet("https://raw.githubusercontent.com/notpoiu/lucide-roblox-direct/refs/heads/main/source.lua")
    ) :: () -> IconModule)()
end)
if OnlineFetchIcons and OnlineIcons then
    Library:SetIconModule(OnlineIcons)
end

--// Lib Functions \\--

--// Colors \\--
function Library:ResetCursorIcon()
    CursorCustomImage.Visible = false
    CursorCustomImage.Size = UDim2.fromOffset(20, 20)
end

function Library:ChangeCursorIcon(ImageId: string)
    if not ImageId or ImageId == "" then
        Library:ResetCursorIcon()
        return
    end

    local Icon = Library:GetCustomIcon(ImageId)
    assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

    CursorCustomImage.Visible = true
    Library:ApplyLucideIcon(CursorCustomImage, Icon)
end

function Library:ChangeCursorIconSize(Size: UDim2)
    assert(typeof(Size) == "UDim2", "UDim2 expected.")
    CursorCustomImage.Size = Size
end

function Library:GetBetterColor(Color: Color3, Add: number): Color3
    Add = Add * (Library.IsLightTheme and -4 or 2)
    return Color3.fromRGB(
        math.clamp(Color.R * 255 + Add, 0, 255),
        math.clamp(Color.G * 255 + Add, 0, 255),
        math.clamp(Color.B * 255 + Add, 0, 255)
    )
end

function Library:GetLighterColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, math.max(0, S - 0.1), math.min(1, V + 0.1))
end

function Library:GetDarkerColor(Color: Color3): Color3
    local H, S, V = Color:ToHSV()
    return Color3.fromHSV(H, S, V / 2)
end

function Library:GetKeyString(KeyCode: Enum.KeyCode)
    if KeyCode.EnumType == Enum.KeyCode and KeyCode.Value > 33 and KeyCode.Value < 127 then
        return string.char(KeyCode.Value)
    end

    return KeyCode.Name
end

function Library:GetTextBounds(Text: string, Font: Font, Size: number, Width: number?): (number, number)
    local Params = Instance.new("GetTextBoundsParams")
    Params.Text = Text
    Params.RichText = true
    Params.Font = Font
    Params.Size = Size
    Params.Width = Width or workspace.CurrentCamera.ViewportSize.X - 32

    local Bounds = TextService:GetTextBoundsAsync(Params)
    return Bounds.X, Bounds.Y
end

function Library:MouseIsOverFrame(Frame: GuiObject, Mouse: Vector2): boolean
    local AbsPos, AbsSize = Frame.AbsolutePosition, Frame.AbsoluteSize
    return Mouse.X >= AbsPos.X
        and Mouse.X <= AbsPos.X + AbsSize.X
        and Mouse.Y >= AbsPos.Y
        and Mouse.Y <= AbsPos.Y + AbsSize.Y
end

function Library:IsInsideFrame(ParentFrame: GuiObject, Frame: GuiObject)
    local GuiPos = Frame.AbsolutePosition
    local GuiSize = Frame.AbsoluteSize

    local FramePos = ParentFrame.AbsolutePosition
    local FrameSize = ParentFrame.AbsoluteSize

    return GuiPos.X >= FramePos.X
        and GuiPos.X + GuiSize.X <= FramePos.X + FrameSize.X
        and GuiPos.Y >= FramePos.Y
        and GuiPos.Y + GuiSize.Y <= FramePos.Y + FrameSize.Y
end

function Library:SafeCallback(Func: (...any) -> ...any, ...: any)
    if not (Func and typeof(Func) == "function") then
        return
    end

    --// If the reveal is still running, queue the callback instead of firing it now
    if not Library.WindowReady then
        local Args = table.pack(...)
        table.insert(Library.SplashReadyQueue, function()
            Library:SafeCallback(Func, table.unpack(Args, 1, Args.n))
        end)
        return nil
    end

    local Result = table.pack(xpcall(Func, function(Error)
        task.defer(error, debug.traceback(Error, 2))
        if Library.NotifyOnError and Library.Notify then
            Library:Notify(Error)
        end

        return Error
    end, ...))

    if not Result[1] then
        return nil
    end

    return table.unpack(Result, 2, Result.n)
end

--// Drain callback queue once the window reveal finishes. Called from the
--// splash expansion timer; before that, SafeCallback defers work so the
--// user's features don't activate until the window is ready.
function Library:DrainSplashReadyQueue()
    if Library.WindowReady then
        return
    end
    Library.WindowReady = true
    local Queue = Library.SplashReadyQueue
    Library.SplashReadyQueue = {}
    for _, Callback in ipairs(Queue) do
        local Ok, Err = pcall(Callback)
        if not Ok then
            warn("[doihi Library] Deferred callback failed: " .. tostring(Err))
        end
    end
end

function GetOverlappingDraggable(UI: GuiObject, TargetPos: Vector2?)
    local Pos1 = TargetPos or UI.AbsolutePosition
    local Size1 = UI.AbsoluteSize

    for _, Other in ipairs(Library.DraggableElements) do
        if Other == UI or not Other.Visible or not Other.Parent then
            continue
        end

        local Pos2 = Other.AbsolutePosition
        local Size2 = Other.AbsoluteSize

        if Pos1.X < Pos2.X + Size2.X and
            Pos1.X + Size1.X > Pos2.X and
            Pos1.Y < Pos2.Y + Size2.Y and
            Pos1.Y + Size1.Y > Pos2.Y then
            return Other
        end
    end

    return nil
end

function GetNonOverlappingPosition(UI: GuiObject, StartPos: UDim2?)
    local ScreenSize = (workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)) - Vector2.new(100, 100)
    local Start = StartPos and Vector2.new(StartPos.X.Offset, StartPos.Y.Offset) or Vector2.new(6, 6)
    local Padding = 6

    local CurrentX = Start.X
    local CurrentY = Start.Y

    local Size = UI.AbsoluteSize
    if Size.X == 0 and Size.Y == 0 then
        RunService.RenderStepped:Wait()
        Size = UI.AbsoluteSize
    end

    if Size.X == 0 then Size = Vector2.new(150, 40) end

    local MaxXInColumn = Size.X

    while true do
        local Obstacle = GetOverlappingDraggable(UI, Vector2.new(CurrentX, CurrentY))
        if not Obstacle then
            break
        end

        if Obstacle.AbsoluteSize.X > MaxXInColumn then
            MaxXInColumn = Obstacle.AbsoluteSize.X
        end

        local NextY = Obstacle.AbsolutePosition.Y + Obstacle.AbsoluteSize.Y + Padding
        if NextY + Size.Y > ScreenSize.Y - Padding then
            local NextX = CurrentX + MaxXInColumn + Padding

            if NextX + Size.X > ScreenSize.X - Padding then
                break
            end

            CurrentY = Start.Y
            CurrentX = NextX
            MaxXInColumn = Size.X
        else
            CurrentY = NextY
        end
    end

    return UDim2.fromOffset(CurrentX, CurrentY)
end

function PositionDraggable(UI: GuiObject, StartPos: UDim2?)
    UI.Position = GetNonOverlappingPosition(UI, StartPos)
end

--// Window Snapping \\--
local function GetCoreGuiInset(): (Vector2, Vector2)
    local Success, TopLeft, BottomRight = pcall(function()
        return GuiService:GetGuiInset()
    end)

    if Success and TopLeft and BottomRight then
        return TopLeft, BottomRight
    end

    return Vector2.zero, Vector2.zero
end

local function GetSnapEdges(ElemSize: Vector2, ViewportSize: Vector2, Margin: number, AvoidCoreGui: boolean)
    local SafeMin, SafeMax = Vector2.zero, ViewportSize

    if AvoidCoreGui then
        local TopLeftInset, BottomRightInset = GetCoreGuiInset()
        SafeMin = TopLeftInset
        SafeMax = ViewportSize - BottomRightInset
    end

    local TargetsX = {
        LeftEdge = SafeMin.X + Margin,
        Center = SafeMin.X + (SafeMax.X - SafeMin.X - ElemSize.X) / 2,
        RightEdge = SafeMax.X - ElemSize.X - Margin,
    }
    local TargetsY = {
        TopEdge = SafeMin.Y + Margin,
        Center = SafeMin.Y + (SafeMax.Y - SafeMin.Y - ElemSize.Y) / 2,
        BottomEdge = SafeMax.Y - ElemSize.Y - Margin,
    }

    return TargetsX, TargetsY
end

local function GetClosestSnapTarget(Value: number, Targets: { [string]: number }, Distance: number): (number?, string?)
    local ClosestName, ClosestValue, ClosestDist = nil, nil, Distance

    for Name, Target in Targets do
        local Dist = math.abs(Value - Target)
        if Dist <= ClosestDist then
            ClosestDist = Dist
            ClosestName = Name
            ClosestValue = Target
        end
    end

    return ClosestValue, ClosestName
end

local function GetSnapGuideOffset(Name: string, SnappedValue: number, ElemDimension: number): number
    if Name == "RightEdge" or Name == "BottomEdge" then
        return SnappedValue + ElemDimension
    elseif Name == "Center" then
        return SnappedValue + ElemDimension / 2
    end

    return SnappedValue -- LeftEdge / TopEdge
end

function Library:MakeDraggable(
    UI: GuiObject,
    DragFrame: GuiObject,
    IgnoreToggled: boolean?,
    IsMainWindow: boolean?,
    SnapConfig: { Enabled: boolean, Distance: number?, Margin: number?, AvoidCoreGui: boolean? }?
)
    local StartPos
    local FramePos
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    local SnapGuideX, SnapGuideY

    local function GetSnapGuides()
        if not SnapGuideX then
            SnapGuideX = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0.5, 0),
                Size = UDim2.new(0, 2, 1, 0),
                Visible = false,
                ZIndex = 10000,
                Parent = ScreenGui,
            })
        end

        if not SnapGuideY then
            SnapGuideY = New("Frame", {
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 0.25,
                BorderSizePixel = 0,
                AnchorPoint = Vector2.new(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Visible = false,
                ZIndex = 10000,
                Parent = ScreenGui,
            })
        end

        return SnapGuideX, SnapGuideY
    end

    local function HideSnapGuides()
        if SnapGuideX then
            SnapGuideX.Visible = false
        end
        if SnapGuideY then
            SnapGuideY.Visible = false
        end
    end

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) or IsMainWindow and Library.CantDragForced then
            return
        end

        StartPos = Input.Position
        FramePos = UI.Position
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            HideSnapGuides()

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if
            (not IgnoreToggled and not Library.Toggled)
            or (IsMainWindow and Library.CantDragForced)
            or not (ScreenGui and ScreenGui.Parent)
        then
            Dragging = false
            HideSnapGuides()

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            local NewX = FramePos.X.Offset + Delta.X
            local NewY = FramePos.Y.Offset + Delta.Y

            if SnapConfig and SnapConfig.Enabled then
                local ViewportSize = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1920, 1080)
                local Distance = SnapConfig.Distance or 28
                local Margin = SnapConfig.Margin or 8

                local AbsX = FramePos.X.Scale * ViewportSize.X + NewX
                local AbsY = FramePos.Y.Scale * ViewportSize.Y + NewY

                local ElemSize = UI.AbsoluteSize
                local TargetsX, TargetsY = GetSnapEdges(ElemSize, ViewportSize, Margin, SnapConfig.AvoidCoreGui ~= false)
                local SnappedX, SnappedXName = GetClosestSnapTarget(AbsX, TargetsX, Distance)
                local SnappedY, SnappedYName = GetClosestSnapTarget(AbsY, TargetsY, Distance)

                if SnappedX then
                    NewX = SnappedX - FramePos.X.Scale * ViewportSize.X
                end
                if SnappedY then
                    NewY = SnappedY - FramePos.Y.Scale * ViewportSize.Y
                end

                local GuideX, GuideY = GetSnapGuides()
                GuideX.Visible = SnappedX ~= nil
                if SnappedX then
                    GuideX.Position = UDim2.fromOffset(GetSnapGuideOffset(SnappedXName, SnappedX, ElemSize.X), 0)
                end

                GuideY.Visible = SnappedY ~= nil
                if SnappedY then
                    GuideY.Position = UDim2.fromOffset(0, GetSnapGuideOffset(SnappedYName, SnappedY, ElemSize.Y))
                end
            end

            UI.Position = UDim2.new(FramePos.X.Scale, NewX, FramePos.Y.Scale, NewY)
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        if SnapGuideX then
            SnapGuideX:Destroy()
        end
        if SnapGuideY then
            SnapGuideY:Destroy()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeResizable(UI: GuiObject, DragFrame: GuiObject, Callback: () -> ()?)
    local StartPos
    local FrameSize
    local Dragging = false
    local Changed
    local InputBegan
    local InputChanged

    InputBegan = DragFrame.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end

        StartPos = Input.Position
        FrameSize = UI.Size
        Dragging = true

        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    InputChanged = UserInputService.InputChanged:Connect(function(Input: InputObject)
        if not UI.Visible or not (ScreenGui and ScreenGui.Parent) then
            Dragging = false
            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end

            return
        end

        if Dragging and IsHoverInput(Input) then
            local Delta = Input.Position - StartPos
            UI.Size = UDim2.new(
                FrameSize.X.Scale,
                math.clamp(FrameSize.X.Offset + Delta.X, Library.MinSize.X, math.huge),
                FrameSize.Y.Scale,
                math.clamp(FrameSize.Y.Offset + Delta.Y, Library.MinSize.Y, math.huge)
            )
            if Callback then
                Library:SafeCallback(Callback)
            end
        end
    end)

    Library:GiveSignal(InputChanged)
    Library:GiveSignal(InputBegan)

    UI.Destroying:Once(function()
        if InputChanged and InputChanged.Connected then
            InputChanged:Disconnect()
        end

        if InputBegan and InputBegan.Connected then
            InputBegan:Disconnect()
        end

        if Changed and Changed.Connected then
            Changed:Disconnect()
        end

        local IdxChanged = table.find(Library.Signals, InputChanged)
        if IdxChanged then
            table.remove(Library.Signals, IdxChanged)
        end

        local IdxBegan = table.find(Library.Signals, InputBegan)
        if IdxBegan then
            table.remove(Library.Signals, IdxBegan)
        end
    end)
end

function Library:MakeCover(Holder: GuiObject, Place: string)
    local Pos = Places[Place] or { 0, 0 }
    local Size = Sizes[Place] or { 1, 0.5 }

    local Cover = New("Frame", {
        AnchorPoint = Vector2.new(Pos[1], Pos[2]),
        BackgroundColor3 = Holder.BackgroundColor3,
        Position = UDim2.fromScale(Pos[1], Pos[2]),
        Size = UDim2.fromScale(Size[1], Size[2]),
        Parent = Holder,
    })

    return Cover
end

function Library:MakeLine(Frame: GuiObject, Info)
    local Line = New("Frame", {
        AnchorPoint = Info.AnchorPoint or Vector2.zero,
        BackgroundColor3 = "OutlineColor",
        LayoutOrder = Info.LayoutOrder or 0,
        Position = Info.Position,
        Size = Info.Size,
        ZIndex = Info.ZIndex or Frame.ZIndex,
        Parent = Frame,
    })

    return Line
end

function Library:AddOutline(Frame: GuiObject)
    local OutlineStroke = New("UIStroke", {
        Color = "OutlineColor",
        Thickness = 1,
        ZIndex = 2,
        Parent = Frame,
    })
    local ShadowStroke = New("UIStroke", {
        Color = "DarkColor",
        Thickness = 1.5,
        ZIndex = 1,
        Parent = Frame,
    })
    return OutlineStroke, ShadowStroke
end

function Library:AddBlank(Frame: GuiObject, Size: UDim2)
    return New("Frame", {
        BackgroundTransparency = 1,
        Size = Size or UDim2.fromScale(0, 0),
        Parent = Frame,
    })
end

--// Animations \\--
local TransparencyCache = {}
local ActiveTabTweens = setmetatable({}, { __mode = "k" })
local SUBTAB_BAR_HEIGHT = 32
local SUBTAB_IDLE_TRANSPARENCY = 0.4
local SUBTAB_ICON_SIZE = 16
local SUBTAB_SLIDE_TWEEN = TweenInfo.new(0.25, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
--// Fraction of the chip the underline spans, and its gap above the chip's bottom edge
local SUBTAB_UNDERLINE_WIDTH = 0.66
local SUBTAB_UNDERLINE_GAP = 3
--// Transparency per shadow layer, nearest the chip first
local SUBTAB_SHADOW_TRANSPARENCY = { 0.55, 0.75 }
--// Hover squashes the chip slightly; the button itself keeps its size so the row
--// never reflows, and the underline stays put
local SUBTAB_HOVER_SCALE = 0.94
local SUBTAB_HOVER_TWEEN = TweenInfo.new(0.15, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
--// Left inset of a sub tab row nested in the sidebar, lining it up under the tab label
local SUBTAB_SIDEBAR_INDENT = 30
--// Reserved for the row's icon, kept even when it has none so labels stay aligned
local SUBTAB_SIDEBAR_ICON_COLUMN = 20

--// Expanded dropdown panel open and close
local DROPDOWN_EXPAND_TWEEN = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

--// Slider ball: grows when hovered or dragged, on a smooth in-out curve. It is
--// wider than the bar in both states, so it sits proud of the track.
local SLIDER_BAR_HEIGHT = 16
local SLIDER_BALL_SIZE = 18
local SLIDER_BALL_SIZE_ACTIVE = 24
local SLIDER_BALL_TWEEN = TweenInfo.new(0.16, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut)
--// Room above and below the bar for the ball to overflow into
local SLIDER_BALL_MARGIN = math.ceil((SLIDER_BALL_SIZE_ACTIVE - SLIDER_BAR_HEIGHT) / 2)
--// The track ramps the opposite way to the switch: lighter at the left, darker
--// to the right, so the filled part always reads brighter than what follows it
local SLIDER_TRACK_GRADIENT_FROM = Color3.fromRGB(138, 138, 138)
local SLIDER_TRACK_GRADIENT_TO = Color3.fromRGB(64, 64, 64)

--// Sub tab content always swipes from the bottom, independent of Library.TabSwipeFrom
local SUB_TAB_SWIPE_FROM = "bottom"

function Library:PlayTabAnimation(Tab, Showing: boolean, OnComplete: (() -> ())?)
    if type(Tab) ~= "table" or not Tab.Container then
        if OnComplete then
            OnComplete()
        end

        return
    end

    local TabContainer = Tab.Container :: Frame
    local Existing = ActiveTabTweens[TabContainer]
    if Existing then
        StopTween(Existing, true)
        ActiveTabTweens[TabContainer] = nil
    end

    local BaseZIndex = TabContainer.ZIndex
    if not (Library.Animations and Library.Animations.TabSwitch) then
        TabContainer.Visible = Showing
        TabContainer.Position = UDim2.fromScale(0, 0)
        TabContainer.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end

        return
    end

    if Showing then
        local TweenInfo = Library.TabTransitionInfo or TweenInfo.new(0.22, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        local Offset = Library.TabSwipeOffset or 26
        local SwipeFrom = string.lower(Library.TabSwipeFrom or "bottom")
        local StartPosition
        local StartingPositions = {
            Left = UDim2.fromOffset(-Offset, 0),
            Right = UDim2.fromOffset(Offset, 0),
            Top = UDim2.fromOffset(0, -Offset),
            Bottom = UDim2.fromOffset(0, Offset),
        }

        if SwipeFrom == "auto" and Library.PreviousTab then
            local CurrentOrder = Tab.Button.LayoutOrder
            local PreviousOrder = Library.PreviousTab.Button.LayoutOrder
            if CurrentOrder and PreviousOrder then -- this may be unnecessary but oh well
                StartPosition = CurrentOrder > PreviousOrder and StartingPositions.Top or StartingPositions.Bottom -- bigger order means its under the current button
            else
                StartPosition = StartingPositions.Bottom
            end
        elseif SwipeFrom == "left" then
            StartPosition = StartingPositions.Left
        elseif SwipeFrom == "top" then
            StartPosition = StartingPositions.Top
        elseif SwipeFrom == "right" then
            StartPosition = StartingPositions.Right
        else -- bottom (Default)
            StartPosition = StartingPositions.Bottom
        end

        TabContainer.ZIndex = BaseZIndex + 1
        TabContainer.Position = StartPosition
        TabContainer.Visible = true

        local Tween = TweenService:Create(TabContainer, TweenInfo, {
            Position = UDim2.fromScale(0, 0)
        })

        ActiveTabTweens[TabContainer] = Tween
        Tween:Play()

        local Connection; Connection = Tween.Completed:Connect(function(PlaybackState)
            if Connection then
                Connection:Disconnect()
            end

            if ActiveTabTweens[TabContainer] == Tween then
                ActiveTabTweens[TabContainer] = nil
            end

            if PlaybackState == Enum.PlaybackState.Cancelled then
                return
            end

            TabContainer.ZIndex = BaseZIndex
            if OnComplete then
                OnComplete()
            end
        end)
    else
        TabContainer.Visible = false
        TabContainer.Position = UDim2.fromScale(0, 0)
        TabContainer.ZIndex = BaseZIndex

        if OnComplete then
            OnComplete()
        end
    end
end

--// Pop Out \\--
function Library:MakeBoxPopOut(Box: any, Options: {
    Enabled: boolean?,
    Header: GuiObject?,
    Children: (() -> { GuiObject })?,
    Before: (() -> ())?,
    After: (() -> ())?,
})
    Box.PoppedOut = false
    Box.PopOutEnabled = Options.Enabled ~= false
    Box.PopOutFloat = nil
    Box.PopOutPlaceholder = nil

    if not Box.PopOutEnabled then
        function Box:SetPoppedOut(_Value: boolean, _SetPoppedOut: UDim2) end
        function Box:TogglePoppedOut() end
        function Box:RefreshPopOutPlaceholder() end
        return
    end

    local BoxHolder = Box.BoxHolder
    local Holder = Box.Holder
    local Header = Options.Header

    local Placeholder
    local PlaceholderHeader
    local Float
    local FloatScale

    local HandledChildren: { GuiObject } = {}
    local OriginalParents: { [GuiObject]: Instance? } = {}
    local OriginalLayoutOrders: { [GuiObject]: number } = {}

    local DragState: "Idle" | "Holding" | "Dragging" = "Idle"
    local DragInput: InputObject?
    local PressMouse: Vector2?

    local DragStartPos: UDim2?
    local DragChanged: RBXScriptConnection?
    local DragDidMove = false

    --// UI Handler
    local function RaiseFloat()
        if not Float or not Floats then
            return
        end

        local MaxZ = Float.ZIndex
        for _, Child in Floats:GetChildren() do
            if Child:IsA("GuiObject") and Child ~= Float then
                MaxZ = math.max(MaxZ, Child.ZIndex)
            end
        end

        Float.ZIndex = MaxZ + 1
        if Float.Parent == Floats then
            Float.Parent = Overlay
        end
        Float.Parent = Floats
    end

    local function CreatePlaceholder()
        local Frame = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = 0.12,
            ClipsDescendants = true,
            Size = UDim2.new(1, 0, 0, 0),
            Parent = BoxHolder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Frame,
            })
        )
        Library:AddOutline(Frame)

        PlaceholderHeader = Header:Clone()
        PlaceholderHeader.Parent = Frame
        DimPopOutClone(PlaceholderHeader)

        if PopOutIcon then
            local PlaceholderDockIcon = New("ImageButton", {
                AutoButtonColor = false,
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundTransparency = 1,
                ImageColor3 = "WhiteColor",
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.fromOffset(22, 22),
                ZIndex = PlaceholderHeader.ZIndex + 1,
                Parent = Frame,
            })
            Library:ApplyLucideIcon(PlaceholderDockIcon, PopOutIcon)
            PlaceholderDockIcon.MouseButton1Click:Connect(function()
                Box:SetPoppedOut(false)
            end)
        end

        return Frame
    end

    function Box:RefreshPopOutPlaceholder()
        if not Box.PoppedOut or not Placeholder or not Header then
            return
        end

        if PlaceholderHeader then
            PlaceholderHeader:Destroy()
            PlaceholderHeader = nil
        end

        PlaceholderHeader = Header:Clone()
        PlaceholderHeader.Parent = Placeholder
        DimPopOutClone(PlaceholderHeader)
    end

    function Box:SetPoppedOut(Value: boolean, FloatPosition: UDim2?)
        if not Box.PopOutEnabled or Box.Destroyed then
            return
        end

        Value = Value == true
        if Box.PoppedOut == Value then
            if Value and FloatPosition and Float then
                Float.Position = FloatPosition
            end
            return
        end

        if Value then
            if Options.Before then
                Options.Before()
            end

            local BoxChildren = if Options.Children then Options.Children() else { Holder }
            HandledChildren = {}

            table.clear(OriginalParents)
            table.clear(OriginalLayoutOrders)

            for _, Child in BoxChildren do
                if not Child or not Child.Parent then
                    continue
                end

                table.insert(HandledChildren, Child)
                OriginalParents[Child] = Child.Parent
                OriginalLayoutOrders[Child] = Child.LayoutOrder
            end

            if #HandledChildren == 0 then
                return
            end

            local Width = Holder.AbsoluteSize.X / Library.DPIScale
            if Width < 50 then
                Width = 200
            end

            local AbsolutePosition = Holder.AbsolutePosition
            Placeholder = CreatePlaceholder()
            Box.PopOutPlaceholder = Placeholder

            Float = New("Frame", {
                Active = true,
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Position = FloatPosition or UDim2.fromOffset(
                    AbsolutePosition.X / Library.DPIScale,
                    AbsolutePosition.Y / Library.DPIScale
                ),
                Size = UDim2.fromOffset(Width, 0),
                ZIndex = 1,
                Parent = Floats,
            })
            FloatScale = New("UIScale", {
                Parent = Float,
            })
            table.insert(Library.Scales, FloatScale)
            FloatScale.Scale = Library.DPIScale - (tonumber(Library.ScalesOffset[FloatScale]) or 0)

            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = Float,
            })

            for _, Child in HandledChildren do
                Child.Parent = Float
            end

            if not table.find(Library.DraggableElements, Float) then
                table.insert(Library.DraggableElements, Float)
            end

            Box.PopOutFloat = Float
            Box.PoppedOut = true
            SyncPopOutVisibility(Box)
            RaiseFloat()

            Float:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
                Box:Resize()
            end)

            if Options.After then
                Options.After()
            end

            return
        end

        if Float then
            local DraggableIndex = table.find(Library.DraggableElements, Float)
            if DraggableIndex then
                table.remove(Library.DraggableElements, DraggableIndex)
            end
        end

        if FloatScale then
            local ScaleIndex = table.find(Library.Scales, FloatScale)
            if ScaleIndex then
                table.remove(Library.Scales, ScaleIndex)
            end

            FloatScale = nil
        end

        for _, Child in HandledChildren do
            if not Child or not Child.Parent then
                continue
            end

            Child.Parent = OriginalParents[Child] or BoxHolder
            Child.LayoutOrder = OriginalLayoutOrders[Child] or 0
        end

        if Placeholder then
            Placeholder:Destroy()
            Placeholder = nil
        end
        
        PlaceholderHeader = nil

        if Float then
            Float:Destroy()
            Float = nil
        end

        Box.PopOutFloat = nil
        Box.PopOutPlaceholder = nil
        Box.PoppedOut = false
        table.clear(HandledChildren)
        table.clear(OriginalParents)
        table.clear(OriginalLayoutOrders)

        if Options.After then
            Options.After()
        end
    end

    function Box:TogglePoppedOut()
        Box:SetPoppedOut(not Box.PoppedOut)
    end

    --// Drag Handler
    local function StopDrag()
        if DragState == "Idle" then
            return
        end

        local WasDragging = DragState == "Dragging"
        local DidMove = DragDidMove
        DragState = "Idle"
        DragInput = nil
        PressMouse = nil
        DragStartPos = nil
        DragDidMove = false

        if DragChanged and DragChanged.Connected then
            DragChanged:Disconnect()
            DragChanged = nil
        end

        if not WasDragging or not Box.PoppedOut or not Float then
            return
        end

        local FloatCenter = Float.AbsolutePosition + (Float.AbsoluteSize * 0.5)
        local NearPlaceholder = false
        if Library.Toggled and Placeholder and Placeholder.Parent then
            local PlaceholderCenter = Placeholder.AbsolutePosition + (Placeholder.AbsoluteSize * 0.5)
            NearPlaceholder = (FloatCenter - PlaceholderCenter).Magnitude <= Library.PopOutSnapDistance
        end

        if NearPlaceholder or (DidMove and not IsScreenPointOutsideMain(FloatCenter)) then
            Box:SetPoppedOut(false)
        end
    end

    local function BeginDrag(Input: InputObject)
        if DragState ~= "Idle" or Box.Destroyed or not (ScreenGui and ScreenGui.Parent) then
            return
        end

        local Point = Vector2.new(Input.Position.X, Input.Position.Y)
        local Top = GetTopFloatAt(Point)
        if Box.PoppedOut then
            if not Float or Top ~= Float then
                return
            end
        elseif Top ~= nil and not Header:IsDescendantOf(Top) then
            return
        end

        DragState = "Holding"
        DragInput = Input
        PressMouse = Vector2.new(Input.Position.X, Input.Position.Y)
        DragStartPos = nil
        DragDidMove = false

        if Box.PoppedOut and Float then
            RaiseFloat()
        end

        DragChanged = Input.Changed:Connect(function()
            if Input.UserInputState == Enum.UserInputState.End then
                StopDrag()
            end
        end)

        task.delay(Library.PopOutHoldTime, function()
            if (DragState :: any) ~= "Holding" or DragInput ~= Input then
                return
            end

            DragState = "Dragging"
            if Box.PoppedOut and Float then
                RaiseFloat()
                DragStartPos = Float.Position
            end
        end)
    end

    local function UpdateDrag(Input: InputObject)
        if DragState ~= "Dragging" or not PressMouse then
            return
        end
        if not (ScreenGui and ScreenGui.Parent) then
            StopDrag()
            return
        end

        local MousePosition = Vector2.new(Input.Position.X, Input.Position.Y)
        local Delta = MousePosition - PressMouse

        if not Box.PoppedOut then
            if Delta.Magnitude < Library.PopOutDragThreshold then
                return
            end

            Box:SetPoppedOut(true)
            if not Float then
                return
            end

            RaiseFloat()
            DragStartPos = Float.Position
            DragDidMove = true
        elseif Delta.Magnitude >= Library.PopOutDragThreshold then
            DragDidMove = true
        end

        if Float and DragStartPos then
            Float.Position = UDim2.new(
                DragStartPos.X.Scale,
                DragStartPos.X.Offset + Delta.X,
                DragStartPos.Y.Scale,
                DragStartPos.Y.Offset + Delta.Y
            )
        end
    end

    local function BindDragSource(Gui: GuiObject)
        Library:GiveSignal(Gui.InputBegan:Connect(function(Input: InputObject)
            if IsClickInput(Input) then
                BeginDrag(Input)
            end
        end))
    end

    BindDragSource(Header)
    for _, Descendant in Header:QueryDescendants("GuiObject:not(ImageButton)") do
        BindDragSource(Descendant)
    end

    Library:GiveSignal(Header.DescendantAdded:Connect(function(Descendant)
        if Descendant:IsA("GuiObject") and not Descendant:IsA("ImageButton") then
            BindDragSource(Descendant)
        end
    end))

    Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
        if IsHoverInput(Input) then
            UpdateDrag(Input)
        end
    end))
end

--// Deprecated \\--
function Library:MakeOutline(Frame: GuiObject, Corner: number?, ZIndex: number?)
    warn("Obsidian:MakeOutline is deprecated, please use Obsidian:AddOutline instead.")
    local Holder = New("Frame", {
        BackgroundColor3 = "DarkColor",
        Position = UDim2.fromOffset(-2, -2),
        Size = UDim2.new(1, 4, 1, 4),
        ZIndex = ZIndex,
        Parent = Frame,
    })

    local Outline = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        Position = UDim2.fromOffset(1, 1),
        Size = UDim2.new(1, -2, 1, -2),
        ZIndex = ZIndex,
        Parent = Holder,
    })

    if Corner and Corner > 0 then
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner + 1),
            Parent = Holder,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Corner),
            Parent = Outline,
        })
    end

    return Holder, Outline
end

function Library:AddDraggableLabel(...)
    local Params = select(1, ...)
    local Text
    local Icon
    local IconPosition = "left"

    if typeof(Params) == "table" then
        Text = Params.Text
        Icon = Params.Icon
        IconPosition = Params.IconPosition or "left"
    elseif typeof(Params) == "string" then
        Text = Params
        Icon = select(2, ...)
        IconPosition = select(3, ...) or "left"
    end

    if typeof(IconPosition) ~= "string" then
        IconPosition = "left"
    end

    IconPosition = string.lower(IconPosition)
    assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

    local DraggableLabel = {
        Connections = {},
        Destroyed = false
    }

    local IconImage
    local Label = New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Size = UDim2.fromOffset(0, 0),
        Position = UDim2.fromOffset(6, 6),
        Text = Text,
        TextSize = 15,
        ZIndex = 1,
        Parent = Floats,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Label,
        })
    )

    local Padding = New("UIPadding", {
        PaddingBottom = UDim.new(0, 6),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 6),
        Parent = Label,
    })
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Label,
        })
    )

    Library:AddOutline(Label)
    Library:MakeDraggable(Label, Label, true)

    function DraggableLabel:SetText(Text: string)
        Label.Text = Text
    end

    function DraggableLabel:SetIcon(NewIcon: string)
        Icon = NewIcon

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        if IsNotEmpty then
            local CustomIcon = Library:GetCustomIcon(Icon)
            assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            IconImage = IconImage or New("ImageLabel", {
                BackgroundTransparency = 1,
                ImageColor3 = "FontColor",
                Size = UDim2.fromOffset(16, 16),
                ZIndex = 2,
                Parent = Label,
            })

            Library:ApplyLucideIcon(IconImage, CustomIcon)
        end

        if IconImage then IconImage.Visible = IsNotEmpty end
        DraggableLabel:SetIconPosition(IconPosition)
    end

    function DraggableLabel:SetIconPosition(NewPosition: string)
        IconPosition = string.lower(NewPosition)
        assert(IconPosition == "left" or IconPosition == "right", "Icon Position needs to be either 'left' or 'right'.")

        local IsNotEmpty = Icon and Trim(tostring(Icon)) ~= ""
        Padding.PaddingLeft = UDim.new(0, (IsNotEmpty and IconPosition == "left") and 34 or 12)
        Padding.PaddingRight = UDim.new(0, (IsNotEmpty and IconPosition == "right") and 34 or 12)

        if IconImage then
            if IconPosition == "left" then
                IconImage.AnchorPoint = Vector2.new(0, 0.5)
                IconImage.Position = UDim2.new(0, -22, 0.5, 0)
            else
                IconImage.AnchorPoint = Vector2.new(1, 0.5)
                IconImage.Position = UDim2.new(1, 22, 0.5, 0)
            end
        end
    end

    function DraggableLabel:SetVisible(Visible: boolean)
        Label.Visible = Visible
    end

    DraggableLabel:SetIcon(Icon)
    DraggableLabel.Label = Label

    if not table.find(Library.DraggableElements, Label) then
        table.insert(Library.DraggableElements, Label)
    end

    PositionDraggable(Label, Label.Position)

    function DraggableLabel:Destroy()
        DraggableLabel.Destroyed = true

        if DraggableLabel.Connections then
            for _, connection in DraggableLabel.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Label)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Label then
            Label:Destroy()
        end
    end

    return DraggableLabel
end

function Library:AddWatermark(Segments: { any }?)
    local Watermark = {
        Connections = {},
        Destroyed = false,
        Cells = {},
    }

    local Holder = New("Frame", {
        AnchorPoint = Vector2.zero,
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(0, 0),
        ZIndex = 10,
        Parent = ScreenGui,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )

    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Holder,
    })

    New("UIPadding", {
        PaddingLeft = UDim.new(0, 3),
        PaddingRight = UDim.new(0, 3),
        PaddingTop = UDim.new(0, 3),
        PaddingBottom = UDim.new(0, 3),
        Parent = Holder,
    })

    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Holder,
        })
    )

    Library:AddOutline(Holder)
    Library:MakeDraggable(Holder, Holder, true)

    Watermark.Holder = Holder

    local function BuildCell(Data: any, Order: number)
        local Cell = {}

        if Order > 1 then
            New("Frame", {
                BackgroundColor3 = "OutlineColor",
                BorderSizePixel = 0,
                LayoutOrder = Order * 2 - 1,
                Size = UDim2.fromOffset(1, 14),
                ZIndex = 11,
                Parent = Holder,
            })
        end

        local Frame = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.XY,
            BackgroundTransparency = 1,
            LayoutOrder = Order * 2,
            Size = UDim2.fromOffset(0, 20),
            ZIndex = 11,
            Parent = Holder,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Padding = UDim.new(0, 5),
            Parent = Frame,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            Parent = Frame,
        })

        local UseAccent = Data.Accent == true

        local PlayerUserId, PlayerObject
        if Data.Player ~= nil or Data.PlayerCard == true then
            local Value = Data.Player
            if typeof(Value) == "Instance" and Value:IsA("Player") then
                PlayerObject = Value
            elseif typeof(Value) == "number" then
                PlayerUserId = Value
            elseif typeof(Value) == "string" and Trim(Value) ~= "" then
                PlayerObject = Players:FindFirstChild(Value)
            else
                PlayerObject = LocalPlayer
            end

            if PlayerObject then
                PlayerUserId = PlayerObject.UserId
            end
        end

        if PlayerUserId then
            local Avatar = New("ImageLabel", {
                BackgroundColor3 = "OutlineColor",
                BackgroundTransparency = 0,
                Image = string.format(
                    "rbxthumb://type=AvatarBust&id=%s&w=48&h=48",
                    tostring(PlayerUserId)
                ),
                LayoutOrder = 0,
                Size = UDim2.fromOffset(18, 18),
                ZIndex = 12,
                Parent = Frame,
            })

            table.insert(
                Library.PillCorners,
                New("UICorner", {
                    CornerRadius = Library.CornerRadius > 0 and UDim.new(1, 0) or UDim.new(0, 0),
                    Parent = Avatar,
                })
            )

            New("UIStroke", {
                Color = UseAccent and "AccentColor" or "OutlineColor",
                Thickness = 1,
                Parent = Avatar,
            })

            if Data.Text == nil and PlayerObject then
                local UseUsername = typeof(Data.NameType) == "string"
                    and (string.lower(Data.NameType) == "username" or string.lower(Data.NameType) == "name")
                local Display = PlayerObject.DisplayName ~= "" and PlayerObject.DisplayName or PlayerObject.Name
                Data = table.clone(Data)
                Data.Text = UseUsername and PlayerObject.Name or Display
            end
        end

        local CustomIcon = Data.Icon and Trim(tostring(Data.Icon)) ~= "" and Library:GetCustomIcon(Data.Icon)
        if CustomIcon then
            New("ImageLabel", {
                BackgroundTransparency = 1,
                Image = CustomIcon.Url,
                ImageColor3 = UseAccent and "AccentColor" or "FontColor",
                ImageRectOffset = CustomIcon.ImageRectOffset,
                ImageRectSize = CustomIcon.ImageRectSize,
                LayoutOrder = 1,
                Size = UDim2.fromOffset(15, 15),
                ZIndex = 12,
                Parent = Frame,
            })
        end

        local Getter = typeof(Data.Text) == "function" and Data.Text or nil
        local InitialText = Getter and select(2, pcall(Getter)) or Data.Text

        local TextLabel = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.XY,
            BackgroundTransparency = 1,
            LayoutOrder = 2,
            Size = UDim2.fromOffset(0, 20),
            Text = typeof(InitialText) == "string" and InitialText or "",
            TextColor3 = UseAccent and "AccentColor" or "FontColor",
            TextSize = 15,
            TextYAlignment = Enum.TextYAlignment.Center,
            ZIndex = 12,
            Parent = Frame,
        })

        Cell.Frame = Frame
        Cell.Label = TextLabel
        Cell.Getter = Getter
        return Cell
    end

    function Watermark:Refresh()
        for _, Cell in Watermark.Cells do
            if Cell.Getter and Cell.Label then
                local Ok, Value = pcall(Cell.Getter)
                if Ok and typeof(Value) == "string" then
                    Cell.Label.Text = Value
                end
            end
        end
    end

    function Watermark:SetSegments(NewSegments: { any })
        for _, Cell in Watermark.Cells do
            if Cell.Frame then Cell.Frame:Destroy() end
        end
        table.clear(Watermark.Cells)

        for _, Child in Holder:GetChildren() do
            if Child:IsA("Frame") and Child.Size == UDim2.fromOffset(1, 14) then
                Child:Destroy()
            end
        end

        for Index, Data in NewSegments do
            local Segment = typeof(Data) == "table" and Data or { Text = tostring(Data) }
            Watermark.Cells[Index] = BuildCell(Segment, Index)
        end
    end

    function Watermark:SetText(Index: number, Text: string)
        local Cell = Watermark.Cells[Index]
        if Cell and Cell.Label then
            Cell.Label.Text = Text
        end
    end

    function Watermark:SetVisible(Visible: boolean)
        Holder.Visible = Visible
    end

    function Watermark:Destroy()
        Watermark.Destroyed = true

        for _, connection in Watermark.Connections do
            connection:Disconnect()
        end

        local ElemIdx = table.find(Library.DraggableElements, Holder)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Holder then
            Holder:Destroy()
        end
    end

    if not table.find(Library.DraggableElements, Holder) then
        table.insert(Library.DraggableElements, Holder)
    end

    Watermark:SetSegments(Segments or {})
    PositionDraggable(Holder, Holder.Position)

    Watermark.RefreshRate = 1
    local Accumulator = 0
    table.insert(
        Watermark.Connections,
        RunService.Heartbeat:Connect(function(DeltaTime)
            if Watermark.Destroyed or not Holder.Visible then
                return
            end

            Accumulator += DeltaTime
            if Accumulator >= Watermark.RefreshRate then
                Accumulator = 0
                Watermark:Refresh()
            end
        end)
    )

    return Watermark
end

function Library:AddDraggableButton(...)
    local Params = select(1, ...)

    local Text
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Text = Params.Text
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" then
        Text = Params
        Func = select(2, ...)
        ExcludeScaling = select(3, ...)
        ExcludeDragging = select(4, ...)
    end

    local DraggableButton = {
        Connections = {},
        Destroyed = false
    }

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        TextSize = 16,
        ZIndex = 1,
        Parent = Floats,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local MaxClickDistance = ExcludeDragging and 12 or math.huge
    Button.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end

        local StartPos = Input.Position
        local Changed
        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            if (Input.Position - StartPos).Magnitude <= MaxClickDistance then
                Library:SafeCallback(Func, DraggableButton)
            end

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    function DraggableButton:SetText(Text: string)
        local X, Y = Library:GetTextBounds(Text, Library.Scheme.Font, 16)

        Button.Text = Text
        Button.Size = UDim2.fromOffset(X * 2, Y * 2)
    end

    Library:MakeDraggable(Button, Button, true)
    DraggableButton:SetText(Text)
    DraggableButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    function DraggableButton:Destroy()
        DraggableButton.Destroyed = true

        if DraggableButton.Connections then
            for _, connection in DraggableButton.Connections do
                connection:Disconnect()
            end
        end

        local ElemIdx = table.find(Library.DraggableElements, Button)
        if ElemIdx then
            table.remove(Library.DraggableElements, ElemIdx)
        end

        if Button then
            Button:Destroy()
        end
    end

    return DraggableButton
end

function Library:AddDraggableMenu(Name: string)
    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.XY,
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(0, 0),
        ZIndex = 1,
        Parent = Floats,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    Library:MakeLine(Holder, {
        Position = UDim2.fromOffset(0, 34),
        Size = UDim2.new(1, 0, 0, 1),
    })

    local Label = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 34),
        Text = Name,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Holder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        Parent = Label,
    })

    local Container = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 35),
        Size = UDim2.new(1, 0, 1, -35),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 7),
        Parent = Container,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 7),
        PaddingLeft = UDim.new(0, 7),
        PaddingRight = UDim.new(0, 7),
        PaddingTop = UDim.new(0, 7),
        Parent = Container,
    })

    Library:MakeDraggable(Holder, Label, true)

    if not table.find(Library.DraggableElements, Holder) then
        table.insert(Library.DraggableElements, Holder)
    end

    PositionDraggable(Holder, Holder.Position)

    return Holder, Container
end

function Library:AddDraggableImageButton(...)
    local Params = select(1, ...)

    local Icon
    local IconSize
    local Func
    local ExcludeScaling
    local ExcludeDragging

    if typeof(Params) == "table" then
        Icon = Params.Icon
        IconSize = Params.IconSize or 24
        Func = Params.Callback or Params.Func
        ExcludeScaling = Params.ExcludeScaling
        ExcludeDragging = Params.ExcludeDragging
    elseif typeof(Params) == "string" or typeof(Params) == "number" then
        Icon = Params
        IconSize = select(2, ...)
        Func = select(3, ...)
        ExcludeScaling = select(4, ...)
        ExcludeDragging = select(5, ...)
    end

    local DraggableImageButton = {}

    local Button = New("TextButton", {
        BackgroundColor3 = "BackgroundColor",
        Position = UDim2.fromOffset(6, 6),
        Size = UDim2.fromOffset(IconSize + 12, IconSize + 12),
        Text = "",
        ZIndex = 1,
        Parent = Floats,
    })

    local IconImage = New("ImageLabel", {
        BackgroundTransparency = 1,
        AnchorPoint = Vector2.new(0.5, 0.5),
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(IconSize, IconSize),
        ImageColor3 = "FontColor",
        ZIndex = 2,
        Parent = Button,
    })

    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Button,
        })
    )
    if not ExcludeScaling then
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = Button,
            })
        )
    end
    Library:AddOutline(Button)

    local MaxClickDistance = ExcludeDragging and 12 or math.huge
    Button.InputBegan:Connect(function(Input: InputObject)
        if not IsClickInput(Input) then
            return
        end

        local StartPos = Input.Position
        local Changed
        Changed = Input.Changed:Connect(function()
            if Input.UserInputState ~= Enum.UserInputState.End then
                return
            end

            if (Input.Position - StartPos).Magnitude <= MaxClickDistance then
                Library:SafeCallback(Func, DraggableImageButton)
            end

            if Changed and Changed.Connected then
                Changed:Disconnect()
                Changed = nil
            end
        end)
    end)

    function DraggableImageButton:SetIcon(NewIcon: string)
        Icon = NewIcon or Icon

        local CustomIcon = Library:GetCustomIcon(Icon)
        assert(CustomIcon, "Icon must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        Library:ApplyLucideIcon(IconImage, CustomIcon)
    end

    function DraggableImageButton:SetIconSize(NewSize: number)
        IconSize = NewSize
        IconImage.Size = UDim2.fromOffset(IconSize, IconSize)
        Button.Size = UDim2.fromOffset(IconSize + 12, IconSize + 12)
    end

    Library:MakeDraggable(Button, Button, true)
    DraggableImageButton:SetIcon(Icon)
    DraggableImageButton.Button = Button

    if not table.find(Library.DraggableElements, Button) then
        table.insert(Library.DraggableElements, Button)
    end

    PositionDraggable(Button, Button.Position)

    return DraggableImageButton
end

--// Watermark - Deprecated \\--
do
    local WatermarkLabel = Library:AddDraggableLabel("")
    WatermarkLabel:SetVisible(false)

    function Library:SetWatermark(Text: string)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetText(Text)
    end

    function Library:SetWatermarkVisibility(Visible: boolean)
        warn("Watermark is deprecated, please use Library:AddDraggableLabel instead.")
        WatermarkLabel:SetVisible(Visible)
    end
end

--// Context Menu \\--
local CurrentMenu
function Library:AddContextMenu(
    Holder: GuiObject,
    Size: UDim2 | () -> (),
    Offset: { [number]: number } | () -> {},
    List: number?,
    ActiveCallback: (Active: boolean) -> ()?,
    IgnoreCornerRadius: boolean?,
    SpecificCornersOnly: ("top" | "bottom" | "no_left" | "no_top_left")?, -- stupid way of doing this
    AnimationType: ("Dropdown" | "KeyPicker" | "none")?
)
    local Menu
    local HolderGui = Holder:FindFirstAncestorOfClass("ScreenGui")
    local ParentGui = Overlay
    if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
        ParentGui = HolderGui
    end

    if List then
        Menu = New("ScrollingFrame", {
            AutomaticCanvasSize = Enum.AutomaticSize.None,
            AutomaticSize = List == 1 and Enum.AutomaticSize.Y or Enum.AutomaticSize.None,
            BackgroundColor3 = "BackgroundColor",
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            CanvasSize = UDim2.fromOffset(0, 0),
            ScrollBarImageColor3 = "OutlineColor",
            ScrollBarThickness = List == 2 and 2 or 0,
            Size = typeof(Size) == "function" and Size() or Size,
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    else
        Menu = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            Size = typeof(Size) == "function" and Size() or Size,
            Visible = false,
            ZIndex = 1,
            Parent = ParentGui,
        })
    end
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Menu,
        })
    )

    New("UIStroke", {
        Color = "OutlineColor",
        Parent = Menu,
    })

    local Corner;
    if IgnoreCornerRadius ~= true then
        if SpecificCornersOnly == "top" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "bottom" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        elseif SpecificCornersOnly == "no_top_left" then
            Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.SpecificCorners, Corner)
        else
            Corner = New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Menu,
            }); table.insert(Library.Corners, Corner)
        end
    end

    local Table = {
        Connections = {},
        Destroyed = false,

        Active = false,
        ActiveCallback = ActiveCallback,

        Holder = Holder,
        Menu = Menu,
        Corner = Corner,

        List = nil,
        Signal = nil,

        Size = Size,
        AutoSizeY = List == 1,

        OpenCloseTween = nil,
        Animated = function()
            if not AnimationType or AnimationType == "none" then
                return false
            end

            if not (Library.Animations and Library.Animations[AnimationType] == true) then
                return false
            end

            return true, Library[string.format("%sTransitionInfo", AnimationType)] or TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
        end
    }

    if List == 1 then
        Table.List = New("UIListLayout", {
            Parent = Menu,
        })
    end

    function Table:Open()
        if CurrentMenu == Table then
            return
        elseif CurrentMenu then
            CurrentMenu:Close()
        end

        CurrentMenu = Table
        Table.Active = true
        Menu.ZIndex = 1

        local TargetParent = if ParentGui == Overlay then Overlay else ParentGui
        Menu.Parent = nil
        Menu.Parent = TargetParent

        if typeof(Offset) == "function" then
            Menu.Position = UDim2.fromOffset(
                math.floor(Holder.AbsolutePosition.X + Offset()[1]),
                math.floor(Holder.AbsolutePosition.Y + Offset()[2])
            )
        else
            Menu.Position = UDim2.fromOffset(
                math.floor(Holder.AbsolutePosition.X + Offset[1]),
                math.floor(Holder.AbsolutePosition.Y + Offset[2])
            )
        end

        local TargetSize = typeof(Table.Size) == "function" and Table.Size() or Table.Size

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, true)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            local OpenSize = TargetSize
            if Table.AutoSizeY then
                local FullHeight = Menu.AbsoluteSize.Y

                Menu.AutomaticSize = Enum.AutomaticSize.None
                OpenSize = UDim2.new(TargetSize.X.Scale, TargetSize.X.Offset, 0, FullHeight)
            end

            Menu.Size = UDim2.new(OpenSize.X.Scale, OpenSize.X.Offset, 0, 0)
            Menu.Visible = true

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = OpenSize })
            Table.OpenCloseTween = Tween

            local Connection; Connection = Library:GiveSignal(Tween.Completed:Once(function()
                if Connection then
                    Connection:Disconnect()
                end

                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end))

            Tween:Play()
        else
            Menu.Size = TargetSize
            Menu.Visible = true
        end

        Table.Signal = Holder:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
            if typeof(Offset) == "function" then
                Menu.Position = UDim2.fromOffset(
                    math.floor(Holder.AbsolutePosition.X + Offset()[1]),
                    math.floor(Holder.AbsolutePosition.Y + Offset()[2])
                )
            else
                Menu.Position = UDim2.fromOffset(
                    math.floor(Holder.AbsolutePosition.X + Offset[1]),
                    math.floor(Holder.AbsolutePosition.Y + Offset[2])
                )
            end

            local HolderAllowed = Library:IsInsideFrame(Library.WindowContainer, Holder)
            if not HolderAllowed then
                for _, Surface in Library.DraggableElements do
                    if not (Surface and Library:IsInsideFrame(Surface, Holder)) then
                        continue
                    end

                    HolderAllowed = true
                    break
                end
            end

            if not HolderAllowed and Table.Active then
                Table:Close()
            end
        end)
    end

    function Table:Close()
        if CurrentMenu ~= Table then
            return
        end

        if Table.Signal then
            Table.Signal:Disconnect()
            Table.Signal = nil
        end

        Table.Active = false
        CurrentMenu = nil

        if typeof(ActiveCallback) == "function" then
            Library:SafeCallback(ActiveCallback, false)
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local IsAnimated, TweenInfo = Table.Animated()
        if IsAnimated == true then
            if Table.AutoSizeY then
                Menu.AutomaticSize = Enum.AutomaticSize.None
            end

            local CurrentSize = Menu.Size
            local CollapsedSize = UDim2.new(CurrentSize.X.Scale, CurrentSize.X.Offset, 0, 0)

            local Tween = TweenService:Create(Menu, TweenInfo, { Size = CollapsedSize })
            Table.OpenCloseTween = Tween

            local Connection; Connection = Library:GiveSignal(Tween.Completed:Once(function(PlaybackState)
                if Connection then
                    Connection:Disconnect()
                end

                if Table.OpenCloseTween == Tween then
                    StopTween(Table.OpenCloseTween, true)
                    Table.OpenCloseTween = nil

                    Menu.Visible = false
                    if Table.AutoSizeY then
                        Menu.AutomaticSize = Enum.AutomaticSize.Y
                    end
                end
            end))

            Tween:Play()
        else
            Menu.Visible = false
        end
    end

    function Table:Toggle()
        if Table.Active then
            Table:Close()
        else
            Table:Open()
        end
    end

    function Table:SetSize(Size)
        Table.Size = Size
        Menu.Size = typeof(Size) == "function" and Size() or Size
    end

    function Table:Destroy()
        Table.Destroyed = true

        if Table.Connections then
            for _, Connection in Table.Connections do
                Connection:Disconnect()
            end
        end

        if CurrentMenu == Table then
            Table:Close()
        end

        if Table.OpenCloseTween then
            StopTween(Table.OpenCloseTween, true)
            Table.OpenCloseTween = nil
        end

        local MenuIndex = table.find(Library.ContextMenus, Table)
        if MenuIndex then
            table.remove(Library.ContextMenus, MenuIndex)
        end

        if Menu then
            Menu:Destroy()
        end
    end

    table.insert(Library.ContextMenus, Table)
    Library:RegisterBackgroundTarget(Menu)
    return Table
end

Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
    if Library.Unloaded then
        return
    end

    if IsClickInput(Input, true) then
        local Location = Input.Position

        if
            CurrentMenu
            and not (
                Library:MouseIsOverFrame(CurrentMenu.Menu, Location)
                or Library:MouseIsOverFrame(CurrentMenu.Holder, Location)
            )
        then
            CurrentMenu:Close()
        end
    end
end))

--// Tooltip \\--
local TooltipLabel = New("TextLabel", {
    AutomaticSize = Enum.AutomaticSize.Y,
    BackgroundColor3 = "BackgroundColor",
    TextSize = 14,
    TextWrapped = true,
    Visible = false,
    ZIndex = 30,
    Parent = ScreenGui,
})
New("UIPadding", {
    PaddingBottom = UDim.new(0, 2),
    PaddingLeft = UDim.new(0, 4),
    PaddingRight = UDim.new(0, 4),
    PaddingTop = UDim.new(0, 2),
    Parent = TooltipLabel,
})
table.insert(
    Library.Scales,
    New("UIScale", {
        Parent = TooltipLabel,
    })
)
New("UIStroke", {
    Color = "OutlineColor",
    Parent = TooltipLabel,
})
local TooltipStroke = TooltipLabel:FindFirstChildOfClass("UIStroke")
--// Drives the pop animation. Kept out of Library.Scales on purpose so the DPI
--// scaling pass doesn't overwrite the pop each time it runs.
local TooltipPopScale = New("UIScale", {
    Scale = 1,
    Parent = TooltipLabel,
})
TooltipLabel:GetPropertyChangedSignal("AbsolutePosition"):Connect(function()
    if Library.Unloaded then
        return
    end

    local X, _ = Library:GetTextBounds(
        TooltipLabel.Text,
        TooltipLabel.FontFace,
        TooltipLabel.TextSize,
        (workspace.CurrentCamera.ViewportSize.X - TooltipLabel.AbsolutePosition.X - 8) / Library.DPIScale
    )

    TooltipLabel.Size = UDim2.fromOffset(X + 8, 0)
end)
--// Smooth pop animation \\--
local TOOLTIP_SHOW_TWEEN = TweenInfo.new(0.22, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local TOOLTIP_HIDE_TWEEN = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
local TOOLTIP_START_SCALE = 0.85

local TooltipAnimId = 0
local TooltipTweens = {}

local function StopTooltipTweens()
    for Index = #TooltipTweens, 1, -1 do
        local Tween = table.remove(TooltipTweens, Index)
        Tween:Cancel()
    end
end

local function ShowTooltip()
    TooltipAnimId += 1
    StopTooltipTweens()

    TooltipPopScale.Scale = TOOLTIP_START_SCALE
    TooltipLabel.BackgroundTransparency = 1
    TooltipLabel.TextTransparency = 1
    TooltipStroke.Transparency = 1
    TooltipLabel.Visible = true

    local Scale = TweenService:Create(TooltipPopScale, TOOLTIP_SHOW_TWEEN, { Scale = 1 })
    local Body = TweenService:Create(TooltipLabel, TOOLTIP_SHOW_TWEEN, { BackgroundTransparency = 0, TextTransparency = 0 })
    local Stroke = TweenService:Create(TooltipStroke, TOOLTIP_SHOW_TWEEN, { Transparency = 0 })

    TooltipTweens = { Scale, Body, Stroke }
    Scale:Play()
    Body:Play()
    Stroke:Play()
end

local function HideTooltip()
    TooltipAnimId += 1
    local AnimId = TooltipAnimId
    StopTooltipTweens()

    if not TooltipLabel.Visible then
        return
    end

    local Scale = TweenService:Create(TooltipPopScale, TOOLTIP_HIDE_TWEEN, { Scale = TOOLTIP_START_SCALE })
    local Body = TweenService:Create(TooltipLabel, TOOLTIP_HIDE_TWEEN, { BackgroundTransparency = 1, TextTransparency = 1 })
    local Stroke = TweenService:Create(TooltipStroke, TOOLTIP_HIDE_TWEEN, { Transparency = 1 })

    TooltipTweens = { Scale, Body, Stroke }
    Body.Completed:Connect(function(State)
        if State ~= Enum.PlaybackState.Completed or AnimId ~= TooltipAnimId then
            return
        end
        TooltipLabel.Visible = false
    end)
    Scale:Play()
    Body:Play()
    Stroke:Play()
end

local CurrentHoverInstance
function Library:AddTooltip(InfoStr: string, DisabledInfoStr: string, HoverInstance: GuiObject, Variant: string?)
    local TooltipTable = {
        Disabled = false,
        Hovering = false,
        Signals = {},
        Variant = Variant,
    }

    local function DoHover()
        if
            CurrentHoverInstance == HoverInstance
            or Library.ActiveDialog
            or (CurrentMenu and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
            or (TooltipTable.Disabled and typeof(DisabledInfoStr) ~= "string")
            or (not TooltipTable.Disabled and typeof(InfoStr) ~= "string")
            or (TooltipTable.Variant == "Sidebar" and not Library.SidebarCompacted)
        then
            return
        end
        CurrentHoverInstance = HoverInstance

        local HolderGui = HoverInstance:FindFirstAncestorOfClass("ScreenGui")
        if HolderGui and HolderGui ~= ScreenGui and Library.ActiveLoading and HolderGui == Library.ActiveLoading.ScreenGui then
            TooltipLabel.Parent = HolderGui
        else
            TooltipLabel.Parent = ScreenGui
        end

        TooltipLabel.Text = TooltipTable.Disabled and DisabledInfoStr or InfoStr
        ShowTooltip()

        while
            (Library.Toggled or Library.ActiveLoading)
            and not Library.ActiveDialog
            and Library:MouseIsOverFrame(HoverInstance, Mouse)
            and not (CurrentMenu and Library:MouseIsOverFrame(CurrentMenu.Menu, Mouse))
        do
            TooltipLabel.Position = UDim2.fromOffset(
                Mouse.X + (Library.ShowCustomCursor and 8 or 14),
                Mouse.Y + (Library.ShowCustomCursor and 8 or 12)
            )

            RunService.RenderStepped:Wait()
        end

        HideTooltip()
        CurrentHoverInstance = nil
    end

    local function GiveSignal(Connection: RBXScriptConnection | RBXScriptSignal)
        local ConnectionType = typeof(Connection)
        if Connection and (ConnectionType == "RBXScriptConnection" or ConnectionType == "RBXScriptSignal") then
            table.insert(TooltipTable.Signals, Connection)
        end

        return Connection
    end

    GiveSignal(HoverInstance.MouseEnter:Connect(DoHover))
    GiveSignal(HoverInstance.MouseMoved:Connect(DoHover))
    GiveSignal(HoverInstance.MouseLeave:Connect(function()
        if CurrentHoverInstance ~= HoverInstance then
            return
        end

        HideTooltip()
        CurrentHoverInstance = nil
    end))

    function TooltipTable:Destroy()
        for Index = #TooltipTable.Signals, 1, -1 do
            local Connection = table.remove(TooltipTable.Signals, Index)
            if Connection and Connection.Connected then
                Connection:Disconnect()
            end
        end

        if CurrentHoverInstance == HoverInstance then
            if TooltipLabel then
                TooltipLabel.Visible = false
            end

            CurrentHoverInstance = nil
        end
    end

    table.insert(Tooltips, TooltipLabel)
    return TooltipTable
end

function Library:OnUnload(Callback)
    table.insert(Library.UnloadSignals, Callback)
end

local BaseAddons = {}
do
    local Funcs = {}

    function Funcs:AddKeyPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.KeyPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        if ParentObj.Type == "Button" or ParentObj.Type == "SubButton" then
            assert(Info.Mode == "Press", "KeyPicker on Buttons can only be applied with the 'Press' mode.")

            ToggleLabel = ParentObj.Base
        end

        local KeyPicker = {
            Connections = {},

            Text = Info.Text,
            Value = Info.Default, -- Key
            Modifiers = Info.DefaultModifiers, -- Modifiers
            DisplayValue = Info.Default, -- Picker Text

            Blacklisted = Info.Blacklisted,
            BlacklistedModifiers = Info.BlacklistedModifiers,
            Whitelisted = Info.Whitelisted,
            WhitelistedModifiers = Info.WhitelistedModifiers,

            Toggled = false,
            Mode = Info.Mode,
            SyncToggleState = Info.SyncToggleState,

            Callback = Info.Callback,
            ChangedCallback = Info.ChangedCallback,
            Changed = Info.Changed,
            Clicked = Info.Clicked,

            Type = "KeyPicker",
        }

        if KeyPicker.Mode == "Press" then
            assert(ParentObj.Type == "Label" or ParentObj.Type == "Button" or ParentObj.Type == "SubButton", "KeyPicker with the mode 'Press' can be only applied on Labels and Buttons.")

            KeyPicker.SyncToggleState = false
            Info.Modes = { "Press" }
            Info.Mode = "Press"
        end

        if KeyPicker.SyncToggleState then
            Info.Modes = { "Toggle", "Hold" }

            if not table.find(Info.Modes, Info.Mode) then
                Info.Mode = "Toggle"
            end
        end

        local Picking = false
        local IsForButton = ParentObj.Type == "Button" or ParentObj.Type == "SubButton"

        -- Special Keys
        local SpecialKeys = {
            ["MB1"] = Enum.UserInputType.MouseButton1,
            ["MB2"] = Enum.UserInputType.MouseButton2,
            ["MB3"] = Enum.UserInputType.MouseButton3,
        }

        local SpecialKeysInput = {
            [Enum.UserInputType.MouseButton1] = "MB1",
            [Enum.UserInputType.MouseButton2] = "MB2",
            [Enum.UserInputType.MouseButton3] = "MB3",
        }

        -- Modifiers
        local Modifiers = {
            ["LAlt"] = Enum.KeyCode.LeftAlt,
            ["RAlt"] = Enum.KeyCode.RightAlt,

            ["LCtrl"] = Enum.KeyCode.LeftControl,
            ["RCtrl"] = Enum.KeyCode.RightControl,

            ["LShift"] = Enum.KeyCode.LeftShift,
            ["RShift"] = Enum.KeyCode.RightShift,

            ["Tab"] = Enum.KeyCode.Tab,
            ["CapsLock"] = Enum.KeyCode.CapsLock,
        }

        local ModifiersInput = {
            [Enum.KeyCode.LeftAlt] = "LAlt",
            [Enum.KeyCode.RightAlt] = "RAlt",

            [Enum.KeyCode.LeftControl] = "LCtrl",
            [Enum.KeyCode.RightControl] = "RCtrl",

            [Enum.KeyCode.LeftShift] = "LShift",
            [Enum.KeyCode.RightShift] = "RShift",

            [Enum.KeyCode.Tab] = "Tab",
            [Enum.KeyCode.CapsLock] = "CapsLock",
        }

        local IsModifierInput = function(Input)
            return Input.UserInputType == Enum.UserInputType.Keyboard and ModifiersInput[Input.KeyCode] ~= nil
        end

        local GetActiveModifiers = function()
            local ActiveModifiers = {}

            for Name, Input in Modifiers do
                if table.find(ActiveModifiers, Name) then
                    continue
                end
                if not UserInputService:IsKeyDown(Input) then
                    continue
                end

                table.insert(ActiveModifiers, Name)
            end

            return ActiveModifiers
        end

        local AreModifiersHeld = function(Required)
            if not (typeof(Required) == "table" and GetTableSize(Required) > 0) then
                return true
            end

            local ActiveModifiers = GetActiveModifiers()
            local Holding = true

            for _, Name in Required do
                if table.find(ActiveModifiers, Name) then
                    continue
                end

                Holding = false
                break
            end

            return Holding
        end

        local IsInputDown = function(Input)
            if not Input then
                return false
            end

            if SpecialKeysInput[Input.UserInputType] ~= nil then
                return UserInputService:IsMouseButtonPressed(Input.UserInputType)
                    and not UserInputService:GetFocusedTextBox()
            elseif Input.UserInputType == Enum.UserInputType.Keyboard then
                return UserInputService:IsKeyDown(Input.KeyCode) and not UserInputService:GetFocusedTextBox()
            else
                return false
            end
        end

        local ConvertToInputModifiers = function(CurrentModifiers)
            local InputModifiers = {}

            for _, name in CurrentModifiers do
                table.insert(InputModifiers, Modifiers[name])
            end

            return InputModifiers
        end

        local VerifyModifiers = function(CurrentModifiers)
            if typeof(CurrentModifiers) ~= "table" then
                return {}
            end

            local ValidModifiers = {}

            for _, name in CurrentModifiers do
                if not Modifiers[name] then
                    continue
                end

                table.insert(ValidModifiers, name)
            end

            return ValidModifiers
        end

        KeyPicker.Modifiers = VerifyModifiers(KeyPicker.Modifiers)

        local SlideOverflow = true
        local LastDisplayText = nil
        local MaxPickerWidth = 85
        local SlidingLabel

        local SlideForwardTween
        local SlideBackTween
        local HandleForwardTween = function(State)
            if State ~= Enum.PlaybackState.Completed then
                return
            end

            task.wait(1.5)
            if SlideBackTween then
                SlideBackTween:Play()
            end
        end

        local HandleBackTween = function(State)
            if State ~= Enum.PlaybackState.Completed then
                return
            end

            task.wait(1.5)
            if SlideForwardTween then
                SlideForwardTween:Play()
            end
        end

        local SlideForwardConn, SlideBackConn
        local CancelSlidingTweens = function()
            if SlideForwardConn then
                SlideForwardConn:Disconnect()
                SlideForwardConn = nil
            end

            if SlideBackConn then
                SlideBackConn:Disconnect()
                SlideBackConn = nil
            end

            if SlideForwardTween then
                StopTween(SlideForwardTween, true)
                SlideForwardTween = nil
            end

            if SlideBackTween then
                StopTween(SlideBackTween, true)
                SlideBackTween = nil
            end

            RunService.RenderStepped:Wait()
        end

        local Picker = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(18, 18),
            Text = (IsForButton and SlideOverflow) and "" or KeyPicker.Value,
            TextSize = 14,
            TextTransparency = 0.4,
            Parent = ToggleLabel,
        })

        if IsForButton and SlideOverflow then
            Picker.ClipsDescendants = true

            SlidingLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Position = UDim2.new(0, 0, 0, 0),
                Text = KeyPicker.Value,
                TextSize = 14,
                FontFace = Picker.FontFace,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = Picker,
            })

            Library:AddToRegistry(SlidingLabel, {
                TextColor3 = "FontColor",
            })
        end

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Picker,
        })

        local PickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Picker,
        }); table.insert(Library.SpecificCorners, PickerCorner)

        local PickerHoverTween = nil

        local function ApplyPickerTextTransparency(Transparency: number)
            StopTween(PickerHoverTween)
            PickerHoverTween = nil

            Picker.TextTransparency = Transparency
            if SlidingLabel then
                SlidingLabel.TextTransparency = Transparency
            end
        end

        local function TweenPickerTextTransparency(Transparency: number)
            StopTween(PickerHoverTween)

            PickerHoverTween = TweenService:Create(Picker, Library.TweenInfo, {
                TextTransparency = Transparency,
            })
            PickerHoverTween:Play()

            if SlidingLabel then
                TweenService:Create(SlidingLabel, Library.TweenInfo, {
                    TextTransparency = Transparency,
                }):Play()
            end
        end

        table.insert(KeyPicker.Connections, Picker.MouseEnter:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenPickerTextTransparency(0)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseLeave:Connect(function()
            if ParentObj.Disabled then
                return
            end

            TweenPickerTextTransparency(0.4)
        end))

        if IsForButton then
            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 21),
                Parent = ToggleLabel.Parent,
            })

            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 9),
                Parent = Holder,
            })

            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.Fill,
                Parent = ToggleLabel,
            })

            ToggleLabel.Parent = Holder
            Picker.Parent = Holder

            Picker.Size = UDim2.new(0, 18, 1, 0)
        end

        local KeybindsToggle = { Normal = KeyPicker.Mode ~= "Toggle" }
        do
            local Holder = New("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 16),
                Text = "",
                Visible = not Info.NoUI,
                Parent = Library.KeybindContainer,
            })

            local Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(0, 1),
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = Holder,
            })

            local Checkbox = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(14, 14),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = Holder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Checkbox,
                })
            )
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Checkbox,
            })

            local CheckImage = New("ImageLabel", {
                ImageColor3 = "FontColor",
                ImageTransparency = 1,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = Checkbox,
            })
            if CheckIcon then
                Library:ApplyLucideIcon(CheckImage, CheckIcon)
            end

            function KeybindsToggle:Display(State)
                Label.TextTransparency = State and 0 or 0.5
                CheckImage.ImageTransparency = State and 0 or 1
            end

            function KeybindsToggle:SetText(Text)
                Label.Text = Text
            end

            function KeybindsToggle:SetVisibility(Visibility)
                Holder.Visible = Visibility
            end

            function KeybindsToggle:SetNormal(Normal)
                KeybindsToggle.Normal = Normal

                Holder.Active = not Normal
                Label.Position = Normal and UDim2.fromOffset(0, 0) or UDim2.fromOffset(22, 0)
                Checkbox.Visible = not Normal
            end

            KeyPicker.DoClick = function(...) end --// make luau lsp shut up
            table.insert(KeyPicker.Connections, Holder.MouseButton1Click:Connect(function()
                if KeybindsToggle.Normal then
                    return
                end

                KeyPicker.Toggled = not KeyPicker.Toggled
                KeyPicker:DoClick()
                KeyPicker:Update()
            end))

            KeybindsToggle.Holder = Holder
            KeybindsToggle.Label = Label
            KeybindsToggle.Checkbox = Checkbox
            KeybindsToggle.Loaded = true
            table.insert(Library.KeybindToggles, KeybindsToggle)
        end

        local ModeButtons = {}
        local ModeCorners = {}
        local TotalModeButtons = GetTableSize(Info.Modes)
        local MenuCornersOnly = if TotalModeButtons == 1 then "no_left" else "no_top_left"

        local MenuTable
        MenuTable = Library:AddContextMenu(Picker, UDim2.fromOffset(62, 0), function()
            return { Picker.AbsoluteSize.X + 1.5, 0.5 }
        end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 0)

            PickerCorner.TopLeftRadius = Half
            PickerCorner.BottomLeftRadius = Half
            PickerCorner.TopRightRadius = Active and Zero or Half
            PickerCorner.BottomRightRadius = Active and Zero or Half

            local MenuCorner = MenuTable and MenuTable.Corner
            if MenuCorner then
                if MenuCornersOnly == "no_left" then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.BottomLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                else
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end
            end

            for _, Entry in ModeCorners do
                local Corner = Entry.Corner
                if Entry.Style == "single" then
                    Corner.TopLeftRadius = Zero
                    Corner.BottomLeftRadius = Zero
                    Corner.TopRightRadius = Half
                    Corner.BottomRightRadius = Half
                elseif Entry.Style == "first" then
                    Corner.TopLeftRadius = Zero
                    Corner.TopRightRadius = Half
                    Corner.BottomLeftRadius = Zero
                    Corner.BottomRightRadius = Zero
                elseif Entry.Style == "last" then
                    Corner.TopLeftRadius = Zero
                    Corner.TopRightRadius = Zero
                    Corner.BottomLeftRadius = Half
                    Corner.BottomRightRadius = Half
                end
            end
        end, false, MenuCornersOnly, "KeyPicker")
        KeyPicker.Menu = MenuTable

        for Index, Mode in Info.Modes do
            local ModeButton = {}

            local Button = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, IsForButton and 21 or (TotalModeButtons == 1 and 18 or 19)),
                Text = Mode,
                TextSize = 14,
                TextTransparency = 0.5,
                Parent = MenuTable.Menu,
            })

            if Index == 1 and TotalModeButtons == 1 then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "single" })
            elseif Index == 1 then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomLeftRadius = UDim.new(0, 0),
                    BottomRightRadius = UDim.new(0, 0),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "first" })
            elseif Index == TotalModeButtons then
                local Corner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, 0),
                    TopRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
                    BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
                table.insert(Library.SpecificCorners, Corner)
                table.insert(ModeCorners, { Corner = Corner, Style = "last" })
            end

            function ModeButton:Select()
                for _, Button in ModeButtons do
                    Button:Deselect()
                end

                KeyPicker.Mode = Mode

                Button.BackgroundTransparency = 0
                Button.TextTransparency = 0

                MenuTable:Close()
                if KeyPicker.Update then
                    KeyPicker:Update()
                end
            end

            function ModeButton:Deselect()
                KeyPicker.Mode = nil

                Button.BackgroundTransparency = 1
                Button.TextTransparency = 0.5
            end

            table.insert(KeyPicker.Connections, Button.MouseButton1Click:Connect(function()
                ModeButton:Select()
            end))

            table.insert(KeyPicker.Connections, Button.MouseEnter:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 0.7,
                    TextTransparency = 0.1,
                }):Play()
            end))

            table.insert(KeyPicker.Connections, Button.MouseLeave:Connect(function()
                if KeyPicker.Mode == Mode then
                    return
                end

                TweenService:Create(Button, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                    TextTransparency = 0.5,
                }):Play()
            end))

            if KeyPicker.Mode == Mode then
                ModeButton:Select()
            end

            ModeButtons[Mode] = ModeButton
        end

        local SetPickingState = function(State, SkipUpdate: boolean?)
            Picking = State
            Library.IsPicking = State

            if ParentObj then
                ParentObj.AnyKeyPickerPicking = Picking
            end

            if IsForButton then
                ToggleLabel.Visible = not Picking
                LastDisplayText = nil
                RunService.RenderStepped:Wait()
            end

            if SkipUpdate ~= true then
                (KeyPicker :: any):Update()
            end
        end

        function KeyPicker:Display(PickerText)
            if Library.Unloaded then
                return
            end

            local DisplayText = PickerText or KeyPicker.DisplayValue
            if IsForButton and SlideOverflow then
                local X, _Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    10000
                )

                local OffsetScale = X + 9
                local TextChanged = LastDisplayText ~= DisplayText
                local LabelWidth

                SlidingLabel.Text = DisplayText
                LastDisplayText = DisplayText

                if Picking then
                    Picker.Size = UDim2.new(1, 0, 1, 0)
                    RunService.RenderStepped:Wait()
                    LabelWidth = Picker.AbsoluteSize.X

                    if LabelWidth <= 0 then
                        LabelWidth = MaxPickerWidth
                    end
                else
                    LabelWidth = math.min(OffsetScale, MaxPickerWidth)
                    Picker.Size = UDim2.new(0, LabelWidth, 1, 0)
                end

                if OffsetScale > LabelWidth then
                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Left
                    SlidingLabel.Size = UDim2.new(0, OffsetScale, 1, 0)

                    local OverflowDistance = OffsetScale - LabelWidth - 4.5
                    if OverflowDistance > 0 then
                        if TextChanged or not SlideForwardTween then
                            SlidingLabel.Position = UDim2.fromOffset(4.5, 0)
                            CancelSlidingTweens()

                            local Duration = math.max(OverflowDistance / 25, 0.35)
                            local TweenInfo = TweenInfo.new(
                                Duration,
                                Enum.EasingStyle.Linear,
                                Enum.EasingDirection.InOut
                            )

                            SlideForwardTween = TweenService:Create(SlidingLabel, TweenInfo, {
                                Position = UDim2.fromOffset(-OverflowDistance, 0),
                            })

                            SlideBackTween = TweenService:Create(SlidingLabel, TweenInfo, {
                                Position = UDim2.fromOffset(4.5, 0),
                            })

                            SlideForwardTween:Play()

                            if SlideForwardConn then
                                SlideForwardConn:Disconnect()
                            end

                            if SlideBackConn then
                                SlideBackConn:Disconnect()
                            end

                            SlideForwardConn = SlideForwardTween.Completed:Connect(HandleForwardTween)
                            SlideBackConn = SlideBackTween.Completed:Connect(HandleBackTween)
                        end
                    else
                        CancelSlidingTweens()

                        SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                        SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                        SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                    end
                else
                    CancelSlidingTweens()

                    SlidingLabel.TextXAlignment = Enum.TextXAlignment.Center
                    SlidingLabel.Size = UDim2.new(1, 0, 1, 0)
                    SlidingLabel.Position = UDim2.new(0, 0, 0, 0)
                end
            else
                local X, Y = Library:GetTextBounds(
                    DisplayText,
                    Picker.FontFace,
                    Picker.TextSize,
                    ToggleLabel.AbsoluteSize.X
                )
                Picker.Text = DisplayText
                Picker.Size = IsForButton and UDim2.new(0, X + 9, 1, 0) or UDim2.fromOffset((X + 9), (Y + 4))
            end
        end

        function KeyPicker:Update()
            local Disabled = ParentObj.Disabled == true

            if Disabled and Picking then
                SetPickingState(false, true)
            end

            KeyPicker:Display()

            Picker.Active = not Disabled
            ApplyPickerTextTransparency(Disabled and 0.8 or 0.4)

            if Disabled then
                if MenuTable.Active then
                    MenuTable:Close()
                end
            end

            if Info.NoUI then
                return
            end

            if KeyPicker.Mode == "Toggle" and ParentObj.Type == "Toggle" and ParentObj.Disabled then
                KeybindsToggle:SetVisibility(false)
                return
            end

            local State = KeyPicker:GetState()
            local ShowToggle = Library.ShowToggleFrameInKeybinds and KeyPicker.Mode == "Toggle"

            if KeyPicker.SyncToggleState and ParentObj.Value ~= State then
                ParentObj:SetValue(State)
            end

            if KeybindsToggle.Loaded then
                if ShowToggle then
                    KeybindsToggle:SetNormal(false)
                else
                    KeybindsToggle:SetNormal(true)
                end

                KeybindsToggle:SetText(("[%s] %s (%s)"):format(KeyPicker.DisplayValue, KeyPicker.Text, KeyPicker.Mode))
                KeybindsToggle:SetVisibility(true)
                KeybindsToggle:Display(State)
            end
        end

        function KeyPicker:GetState()
            if KeyPicker.Mode == "Always" then
                return true
            elseif KeyPicker.Mode == "Hold" then
                local Key = KeyPicker.Value
                if Key == "None" then
                    return false
                end

                if not AreModifiersHeld(KeyPicker.Modifiers) then
                    return false
                end

                if Picking then
                    return false
                end

                if SpecialKeys[Key] ~= nil then
                    if Library.Toggled then
                        return false
                    end

                    return UserInputService:IsMouseButtonPressed(SpecialKeys[Key])
                        and not UserInputService:GetFocusedTextBox()
                else
                    return UserInputService:IsKeyDown(Enum.KeyCode[Key] :: any) and not UserInputService:GetFocusedTextBox()
                end
            else
                return KeyPicker.Toggled
            end
        end

        function KeyPicker:OnChanged(Func)
            KeyPicker.Changed = Func
        end

        function KeyPicker:OnClick(Func)
            KeyPicker.Clicked = Func
        end

        function KeyPicker:DoClick()
            if Picking or ParentObj.Disabled then
                return
            end

            if KeyPicker.Mode == "Press" then
                if KeyPicker.Toggled and Info.WaitForCallback == true then
                    return
                end

                KeyPicker.Toggled = true
            end

            Library:SafeCallback(KeyPicker.Callback, KeyPicker.Toggled)
            Library:SafeCallback(KeyPicker.Clicked, KeyPicker.Toggled)

            if IsForButton then
                Library:SafeCallback(ParentObj.Func, KeyPicker.Toggled)
            end

            if Library.ToggleKeybind == KeyPicker and Library.Toggle then
                Library:Toggle()
            end

            if KeyPicker.Mode == "Press" then
                KeyPicker.Toggled = false
            end
        end

        function KeyPicker:RunChanged(IsKeyValid, KeyCode)
            if ParentObj.Disabled then
                return
            end

            if IsKeyValid == nil or KeyCode == nil then
                IsKeyValid, KeyCode = pcall(function()
                    if KeyPicker.Value == "None" then
                        return nil
                    end

                    if SpecialKeys[KeyPicker.Value] == nil then
                        return Enum.KeyCode[KeyPicker.Value]
                    end

                    return SpecialKeys[KeyPicker.Value]
                end)
            end

            local NewModifiers = ConvertToInputModifiers(KeyPicker.Modifiers)
            Library:SafeCallback(KeyPicker.ChangedCallback, KeyCode, NewModifiers)
            Library:SafeCallback(KeyPicker.Changed, KeyCode, NewModifiers)
        end

        function KeyPicker:SetValue(Data)
            local Key, Mode, Modifiers = Data[1], Data[2], Data[3]

            local IsKeyValid, KeyCode = pcall(function()
                if Key == "None" then
                    Key = nil
                    return nil
                end

                if SpecialKeys[Key] == nil then
                    return Enum.KeyCode[Key]
                end

                return SpecialKeys[Key]
            end)

            if Key == nil then
                KeyPicker.Value = "None"
            elseif IsKeyValid then
                KeyPicker.Value = Key
            else
                KeyPicker.Value = "Unknown"
            end

            KeyPicker.Modifiers =
                VerifyModifiers(if typeof(Modifiers) == "table" then Modifiers else KeyPicker.Modifiers)
            KeyPicker.DisplayValue = if GetTableSize(KeyPicker.Modifiers) > 0
                then (table.concat(KeyPicker.Modifiers, " + ") .. " + " .. KeyPicker.Value)
                else KeyPicker.Value

            if ModeButtons[Mode] then
                ModeButtons[Mode]:Select()
            end

            KeyPicker:Update()
            KeyPicker:RunChanged(IsKeyValid, KeyCode)
        end

        function KeyPicker:SetText(Text)
            KeybindsToggle:SetText(Text)
            KeyPicker:Update()
        end

        table.insert(KeyPicker.Connections, Picker.MouseButton1Click:Connect(function()
            if Picking or Library.IsPicking or ParentObj.Disabled then
                return
            end

            SetPickingState(true)

            if IsForButton and SlideOverflow then
                KeyPicker:Display("...")
            else
                Picker.Text = "..."
                Picker.Size = IsForButton and UDim2.new(0, 29, 1, 0) or UDim2.fromOffset(29, 18)
            end

            -- Wait for any input --
            local ActiveModifiers = {}
            local CurrentInput = nil

            local IsValidInput = function(InputObj)
                if InputObj.KeyCode == Enum.KeyCode.Escape then
                    return true
                end

                local IsMod = IsModifierInput(InputObj)
                local KeyName
                if SpecialKeysInput[InputObj.UserInputType] ~= nil then
                    KeyName = SpecialKeysInput[InputObj.UserInputType]
                elseif InputObj.UserInputType == Enum.UserInputType.Keyboard then
                    if IsMod then
                        KeyName = ModifiersInput[InputObj.KeyCode]
                    else
                        KeyName = InputObj.KeyCode.Name
                    end
                end

                if KeyName then
                    if IsMod then
                        if KeyPicker.WhitelistedModifiers and #KeyPicker.WhitelistedModifiers > 0 and not table.find(KeyPicker.WhitelistedModifiers, KeyName) then
                            return false
                        end

                        if KeyPicker.BlacklistedModifiers and table.find(KeyPicker.BlacklistedModifiers, KeyName) then
                            return false
                        end
                    else
                        if KeyPicker.Whitelisted and #KeyPicker.Whitelisted > 0 and not table.find(KeyPicker.Whitelisted, KeyName) then
                            return false
                        end

                        if KeyPicker.Blacklisted and table.find(KeyPicker.Blacklisted, KeyName) then
                            return false
                        end
                    end
                end

                return true
            end

            -- Wait for the first valid InputBegan --
            while true do
                local InputObj = UserInputService.InputBegan:Wait()
                if UserInputService:GetFocusedTextBox() ~= nil then
                    SetPickingState(false)
                    return
                end

                if IsValidInput(InputObj) then
                    CurrentInput = InputObj
                    break
                end
            end

            -- If it's a modifier key, we wait for either its release or another input --
            while IsModifierInput(CurrentInput) do
                if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                    break
                end

                -- Display the current state including the current modifier key --
                local ModName = ModifiersInput[CurrentInput.KeyCode]
                if ModName then
                    local text = if #ActiveModifiers > 0 then table.concat(ActiveModifiers, " + ") .. " + " .. ModName .. " + ..." else ModName .. " + ..."
                    KeyPicker:Display(text)
                end

                local NextInput = nil
                local Released = false

                local BeganConn
                local EndedConn

                BeganConn = UserInputService.InputBegan:Connect(function(InputObj)
                    if UserInputService:GetFocusedTextBox() ~= nil then
                        return
                    end
                    if IsValidInput(InputObj) then
                        NextInput = InputObj
                    end
                end)

                EndedConn = UserInputService.InputEnded:Connect(function(InputObj)
                    if InputObj.KeyCode == CurrentInput.KeyCode then
                        Released = true
                    end
                end)

                repeat
                    task.wait()
                until Released or NextInput or UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded

                if BeganConn then BeganConn:Disconnect() end
                if EndedConn then EndedConn:Disconnect() end

                if UserInputService:GetFocusedTextBox() ~= nil or Library.Unloaded then
                    SetPickingState(false)
                    return
                end

                if Released then
                    break -- Use modifier key as bind
                elseif NextInput then
                    -- Add another modifier or continue to normal key
                    local OldModName = ModifiersInput[CurrentInput.KeyCode]
                    if OldModName and not table.find(ActiveModifiers, OldModName) then
                        ActiveModifiers[#ActiveModifiers + 1] = OldModName
                    end

                    CurrentInput = NextInput
                    if CurrentInput.KeyCode == Enum.KeyCode.Escape then
                        break
                    end
                end
            end

            local Key = "Unknown"
            if SpecialKeysInput[CurrentInput.UserInputType] ~= nil then
                Key = SpecialKeysInput[CurrentInput.UserInputType]
            elseif CurrentInput.UserInputType == Enum.UserInputType.Keyboard then
                Key = CurrentInput.KeyCode == Enum.KeyCode.Escape and "None" or CurrentInput.KeyCode.Name
            end

            ActiveModifiers = if CurrentInput.KeyCode == Enum.KeyCode.Escape or Key == "Unknown" then {} else ActiveModifiers

            KeyPicker.Toggled = if ParentObj.Type == "Toggle" then ParentObj.Value else false
            KeyPicker:SetValue({ Key, KeyPicker.Mode, ActiveModifiers })

            repeat
                task.wait()
            until not IsInputDown(CurrentInput) or UserInputService:GetFocusedTextBox()

            SetPickingState(false)
        end))

        table.insert(KeyPicker.Connections, Picker.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            MenuTable:Toggle()
        end))

        table.insert(KeyPicker.Connections, UserInputService.InputBegan:Connect(function(Input: InputObject)
            if Library.Unloaded then
                return
            end

            local IsMouse = IsMouseClickInput(Input)
            if
                ParentObj.Disabled
                or KeyPicker.Mode == "Always"
                or KeyPicker.Value == "Unknown"
                or KeyPicker.Value == "None"
                or Picking
                or Library.IsPicking
                or UserInputService:GetFocusedTextBox()
                or (IsMouse and Library.Toggled)
            then
                return
            end

            local Key = KeyPicker.Value
            local HoldingModifiers = AreModifiersHeld(KeyPicker.Modifiers)
            local HoldingKey = false

            if
                Key
                and HoldingModifiers == true
                and (
                    SpecialKeysInput[Input.UserInputType] == Key
                    or (Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode.Name == Key)
                )
            then
                HoldingKey = true
            end

            if HoldingKey then
                if KeyPicker.Mode == "Toggle" then
                    KeyPicker.Toggled = not KeyPicker.Toggled
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Press" then
                    KeyPicker:DoClick()
                elseif KeyPicker.Mode == "Hold" then
                    InputChanged = Input.Changed:Connect(function()
                        if KeyPicker:GetState() then
                            return
                        end

                        KeyPicker:Update()
                        if InputChanged and InputChanged.Connected then
                            InputChanged:Disconnect()
                            InputChanged = nil
                        end
                    end)
                end

                KeyPicker:Update()
            end
        end))

        KeyPicker:Update()

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, KeyPicker)

        KeyPicker.Default = KeyPicker.Value
        KeyPicker.DefaultModifiers = table.clone(KeyPicker.Modifiers or {})

        function KeyPicker:Destroy()
            KeyPicker.Destroyed = true

            if SlideForwardConn then
                SlideForwardConn:Disconnect()
                SlideForwardConn = nil
            end

            if SlideBackConn then
                SlideBackConn:Disconnect()
                SlideBackConn = nil
            end

            if KeyPicker.Connections then
                for _, Connection in KeyPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if KeybindsToggle and KeybindsToggle.Loaded then
                if KeybindsToggle.Holder then
                    KeybindsToggle.Holder:Destroy()
                end
                local KTIdx = table.find(Library.KeybindToggles, KeybindsToggle)
                if KTIdx then
                    table.remove(Library.KeybindToggles, KTIdx)
                end
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if IsForButton and SlideOverflow then
                if SlideForwardTween then
                    SlideForwardTween:Destroy()
                end

                if SlideBackTween then
                    SlideBackTween:Destroy()
                end
            end

            if Picker then
                Picker:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, KeyPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil
        end

        Options[Idx] = KeyPicker

        return self
    end

    local HueSequenceTable = {}
    for Hue = 0, 1, 0.1 do
        table.insert(HueSequenceTable, ColorSequenceKeypoint.new(Hue, Color3.fromHSV(Hue, 1, 1)))
    end
    function Funcs:AddColorPicker(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.ColorPicker)

        local ParentObj = self
        local ToggleLabel = ParentObj.TextLabel

        local ColorPicker = {
            Connections = {},
            Destroyed = false,

            Value = Info.Default,

            Transparency = Info.Transparency or 0,
            Title = Info.Title,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Type = "ColorPicker",
        }
        ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = ColorPicker.Value:ToHSV()

        local Holder = New("TextButton", {
            BackgroundColor3 = ColorPicker.Value,
            Size = UDim2.fromOffset(18, 18),
            Text = "",
            Parent = ToggleLabel,
        })

        local HolderStroke = New("UIStroke", {
            Color = "FontColor",
            Thickness = 1,
            Parent = Holder,
        })

        local ColorPickerCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, 2),
            TopRightRadius = UDim.new(0, 2),
            BottomRightRadius = UDim.new(0, 2),
            BottomLeftRadius = UDim.new(0, 2),
            Parent = Holder,
        })

        local HolderTransparency = New("ImageLabel", {
            Image = CustomImageManager.GetAsset("TransparencyTexture"),
            ImageTransparency = (1 - ColorPicker.Transparency),
            ScaleType = Enum.ScaleType.Tile,
            Position = UDim2.new(0, -1, 0, -1),
            Size = UDim2.new(1, 2, 1, 2),
            TileSize = UDim2.fromOffset(9, 9),
            Parent = Holder,
        })

        New("UICorner", {
            CornerRadius = UDim.new(0, 2),
            Parent = HolderTransparency,
        })

        --// Color Menu \\--
        local MapSize = Library.IsMobile and 140 or 200
        local BarWidth = 16
        local MenuWidth = MapSize + BarWidth + 6 + 12
        if Info.Transparency then
            MenuWidth += BarWidth + 6
        end

        local ColorMenu
        local FooterCorner
        ColorMenu = Library:AddContextMenu(
            Holder,
            UDim2.fromOffset(MenuWidth, 0),
            function()
                return { 0.5, Holder.AbsoluteSize.Y + 1.5 }
            end,
            1, function(Active: boolean)
                local Half = UDim.new(0, Library.CornerRadius / 2)
                local Zero = UDim.new(0, 2)

                ColorPickerCorner.TopLeftRadius = Zero
                ColorPickerCorner.TopRightRadius = Zero
                ColorPickerCorner.BottomRightRadius = Zero
                ColorPickerCorner.BottomLeftRadius = Zero

                local MenuCorner = ColorMenu and ColorMenu.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Half
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end

                if FooterCorner then
                    FooterCorner.TopLeftRadius = Zero
                    FooterCorner.TopRightRadius = Zero
                    FooterCorner.BottomLeftRadius = Half
                    FooterCorner.BottomRightRadius = Half
                end
            end, false, "no_top_left")
        ColorMenu.List.Padding = UDim.new(0, 0)
        ColorPicker.ColorMenu = ColorMenu

        --// Content Holder \\--
        local ContentHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = ColorMenu.Menu,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            Parent = ContentHolder,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 6),
            Parent = ContentHolder,
        })

        --// Footer \\--
        local FooterHeight = Library.IsMobile and 30 or 22

        local FooterBackground = New("Frame", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4)
            end,
            Size = UDim2.new(1, 0, 0, FooterHeight),
            Parent = ColorMenu.Menu,
        })
        FooterCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, 0),
            TopRightRadius = UDim.new(0, 0),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = FooterBackground,
        })
        table.insert(Library.SpecificCorners, FooterCorner)
        Library:MakeLine(FooterBackground, {
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.new(1, 0, 0, 1),
        })

        local FooterBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = FooterBackground,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, Info.Resizable and (FooterHeight + 4) or 6),
            Parent = FooterBar,
        })

        local FooterInfoLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            TextSize = 14,
            TextTransparency = 0.5,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Center,
            Parent = FooterBar,
        })

        local function RefreshFooterInfo()
            FooterInfoLabel.Text = string.format(
                "#%s • %d, %d, %d",
                ColorPicker.Value:ToHex(),
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255)
            )
        end
        RefreshFooterInfo()

        if typeof(ColorPicker.Title) == "string" then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 8),
                Text = ColorPicker.Title,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = ContentHolder,
            })
        end

        local ColorHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, MapSize),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 6),
            Parent = ColorHolder,
        })

        --// Sat Map
        local SatVipMap = New("ImageButton", {
            BackgroundColor3 = ColorPicker.Value,
            Image = CustomImageManager.GetAsset("SaturationMap"),
            Size = UDim2.fromOffset(MapSize, MapSize),
            Parent = ColorHolder,
        })

        local SatVibCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            Size = UDim2.fromOffset(6, 6),
            Parent = SatVipMap,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, 2),
            Parent = SatVibCursor,
        })
        New("UIStroke", {
            Color = "DarkColor",
            Parent = SatVibCursor,
        })

        --// Hue
        local HueSelector = New("TextButton", {
            Size = UDim2.fromOffset(BarWidth, MapSize),
            Text = "",
            Parent = ColorHolder,
        })
        New("UIGradient", {
            Color = ColorSequence.new(HueSequenceTable),
            Rotation = 90,
            Parent = HueSelector,
        })

        local HueCursor = New("Frame", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "WhiteColor",
            BorderColor3 = "DarkColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0.5, ColorPicker.Hue),
            Size = UDim2.new(1, 2, 0, 1),
            Parent = HueSelector,
        })

        --// Alpha
        local TransparencySelector, TransparencyColor, TransparencyCursor
        if Info.Transparency then
            TransparencySelector = New("ImageButton", {
                Image = CustomImageManager.GetAsset("TransparencyTexture"),
                ScaleType = Enum.ScaleType.Tile,
                Size = UDim2.fromOffset(BarWidth, MapSize),
                TileSize = UDim2.fromOffset(8, 8),
                Parent = ColorHolder,
            })

            TransparencyColor = New("Frame", {
                BackgroundColor3 = ColorPicker.Value,
                Size = UDim2.fromScale(1, 1),
                Parent = TransparencySelector,
            })
            New("UIGradient", {
                Rotation = 90,
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 0),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = TransparencyColor,
            })

            TransparencyCursor = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "WhiteColor",
                BorderColor3 = "DarkColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0.5, ColorPicker.Transparency),
                Size = UDim2.new(1, 2, 0, 1),
                Parent = TransparencySelector,
            })
        end

        --// Resizing \\--
        local ResizeGrabber
        if Info.Resizable then
            local BaseMapSize = 200
            local BaseBarWidth = BarWidth
            local BasePadding = 6
            local MinMapSize = 140

            ColorPicker.MapWidth = MapSize
            ColorPicker.MapHeight = MapSize

            local function GetBarWidth(MapWidth)
                return math.clamp(math.floor((MapWidth / BaseMapSize) * BaseBarWidth + 0.5), 12, 24)
            end

            local function GetContentWidth(MapWidth)
                local CurrentBarWidth = GetBarWidth(MapWidth)
                local Width = MapWidth + CurrentBarWidth + BasePadding
                if Info.Transparency then
                    Width += (CurrentBarWidth + BasePadding)
                end

                return Width + 12
            end

            local FixedVerticalOverhead = 6 + 6 + 8 + 20 + 8 + 20 + FooterHeight
            if typeof(ColorPicker.Title) == "string" then
                FixedVerticalOverhead += 8 + 8
            end

            local function ClampToViewport(NewWidth, NewHeight)
                local Camera = workspace.CurrentCamera
                if not Camera then
                    return NewWidth, NewHeight
                end

                local ViewportSize = Camera.ViewportSize
                local ScreenMargin = 12

                local MaxWidth = ViewportSize.X - ColorMenu.Menu.AbsolutePosition.X - ScreenMargin
                local MaxHeight = ViewportSize.Y - ColorMenu.Menu.AbsolutePosition.Y - ScreenMargin - FixedVerticalOverhead

                while NewWidth > MinMapSize and GetContentWidth(NewWidth) > MaxWidth do
                    NewWidth -= 4
                end

                if NewHeight > MaxHeight then
                    NewHeight = math.max(MinMapSize, math.floor(MaxHeight))
                end

                return NewWidth, NewHeight
            end

            local function UpdateColorMenuSize(NewWidth, NewHeight)
                NewWidth = math.max(MinMapSize, math.floor(NewWidth + 0.5))
                NewHeight = math.max(MinMapSize, math.floor(NewHeight + 0.5))
                NewWidth, NewHeight = ClampToViewport(NewWidth, NewHeight)

                if NewWidth == ColorPicker.MapWidth and NewHeight == ColorPicker.MapHeight then
                    return
                end

                local CurrentBarWidth = GetBarWidth(NewWidth)
                local CursorSize = math.clamp(math.floor((math.min(NewWidth, NewHeight) / BaseMapSize) * 6 + 0.5), 4, 10)

                ColorHolder.Size = UDim2.new(1, 0, 0, NewHeight)
                SatVipMap.Size = UDim2.fromOffset(NewWidth, NewHeight)
                SatVibCursor.Size = UDim2.fromOffset(CursorSize, CursorSize)
                HueSelector.Size = UDim2.new(0, CurrentBarWidth, 0, NewHeight)

                if TransparencySelector then
                    TransparencySelector.Size = UDim2.new(0, CurrentBarWidth, 0, NewHeight)
                end

                ColorPicker.MapWidth = NewWidth
                ColorPicker.MapHeight = NewHeight
                ColorMenu:SetSize(UDim2.new(0, GetContentWidth(NewWidth), 0, 0))
            end

            ResizeGrabber = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -Library.CornerRadius / 4, 0, 0),
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = FooterBackground,
            })
            local ResizeGrabberIcon = New("ImageLabel", {
                ImageColor3 = "FontColor",
                ImageTransparency = 0.5,
                Position = UDim2.fromOffset(2, 2),
                Size = UDim2.new(1, -4, 1, -4),
                Parent = ResizeGrabber,
            })
            if ResizeIcon then
                Library:ApplyLucideIcon(ResizeGrabberIcon, ResizeIcon)
            end

            table.insert(ColorPicker.Connections, ResizeGrabber.InputBegan:Connect(function(Input: InputObject)
                Library.CantDragForced = true
                local StartMouse = Vector2.new(Mouse.X, Mouse.Y)
                local StartWidth = ColorPicker.MapWidth
                local StartHeight = ColorPicker.MapHeight

                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Delta = Vector2.new(Mouse.X, Mouse.Y) - StartMouse
                    UpdateColorMenuSize(StartWidth + Delta.X, StartHeight + Delta.Y)

                    RunService.RenderStepped:Wait()
                end

                Library.CantDragForced = false
            end))
        end

        local InfoHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = InfoHolder,
        })

        local HueBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "#??????",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local HueBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = HueBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = HueBox,
            })
        )

        local RgbBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = false,
            Size = UDim2.fromScale(1, 1),
            Text = "?, ?, ?",
            TextSize = 14,
            Parent = InfoHolder,
        })

        local RgbBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = RgbBox,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = RgbBox,
            })
        )

        --// Context Menu \\--
        local ContextMenu
        ContextMenu = Library:AddContextMenu(Holder, UDim2.fromOffset(93, 0), function()
                return { Holder.AbsoluteSize.X + 1.5, 0.5 }
            end, 1, function(Active: boolean)
            local Half = UDim.new(0, Library.CornerRadius / 2)
            local Zero = UDim.new(0, 2)

            ColorPickerCorner.TopLeftRadius = Zero
            ColorPickerCorner.BottomLeftRadius = Zero
            ColorPickerCorner.TopRightRadius = Zero
            ColorPickerCorner.BottomRightRadius = Zero

            local MenuCorner = ContextMenu and ContextMenu.Corner
            if MenuCorner then
                MenuCorner.TopLeftRadius = Zero
                MenuCorner.TopRightRadius = Half
                MenuCorner.BottomRightRadius = Half
                MenuCorner.BottomLeftRadius = Half
            end
        end, false, "no_top_left")
        ColorPicker.ContextMenu = ContextMenu
        ContextMenu.List.Padding = UDim.new(0, 6)
        do
            local function CreateButton(Text, Func)
                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 21),
                    Text = Text,
                    TextSize = 14,
                    Parent = ContextMenu.Menu,
                })

                table.insert(ColorPicker.Connections, Button.MouseButton1Click:Connect(function()
                    Library:SafeCallback(Func)
                    ContextMenu:Close()
                end))

                table.insert(ColorPicker.Connections, Button.MouseEnter:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 0.7,
                    }):Play()
                end))

                table.insert(ColorPicker.Connections, Button.MouseLeave:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, {
                        BackgroundTransparency = 1,
                    }):Play()
                end))
            end

            CreateButton("Copy color", function()
                Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }
            end)

            ColorPicker.SetValueRGB = function(...) end --// make luau lsp shut up
            CreateButton("Paste color", function()
                if not Library.CopiedColor then
                    return
                end

                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
            end)

            if setclipboard then
                CreateButton("Copy Hex", function()
                    setclipboard(tostring(ColorPicker.Value:ToHex()))
                end)

                CreateButton("Copy RGB", function()
                    setclipboard(table.concat({
                        math.floor(ColorPicker.Value.R * 255),
                        math.floor(ColorPicker.Value.G * 255),
                        math.floor(ColorPicker.Value.B * 255),
                    }, ", "))
                end)
            end
        end

        --// Copy/Paste Buttons \\--
        local ActionHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            Parent = ContentHolder,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 8),
            Parent = ActionHolder,
        })

        local CopyColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Copy color",
            TextSize = 14,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = CopyColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = CopyColorButton,
            })
        )

        local PasteColorButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Text = "Paste color",
            TextSize = 14,
            Parent = ActionHolder,
        })
        New("UIStroke", {
            Color = "OutlineColor",
            Parent = PasteColorButton,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = PasteColorButton,
            })
        )

        local CopyColorOriginalText = CopyColorButton.Text
        local PasteColorOriginalText = PasteColorButton.Text
        local CopyColorResetId = 0
        local PasteColorResetId = 0

        table.insert(ColorPicker.Connections, CopyColorButton.MouseEnter:Connect(function()
            TweenService:Create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 10),
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseLeave:Connect(function()
            TweenService:Create(CopyColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseEnter:Connect(function()
            TweenService:Create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library:GetBetterColor(Library.Scheme.MainColor, 10),
            }):Play()
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseLeave:Connect(function()
            TweenService:Create(PasteColorButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end))

        table.insert(ColorPicker.Connections, CopyColorButton.MouseButton1Click:Connect(function()
            Library.CopiedColor = { ColorPicker.Value, ColorPicker.Transparency }

            CopyColorResetId += 1
            local ThisResetId = CopyColorResetId
            CopyColorButton.Text = "Copied color"

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= CopyColorResetId then
                    return
                end

                CopyColorButton.Text = CopyColorOriginalText
            end)
        end))

        table.insert(ColorPicker.Connections, PasteColorButton.MouseButton1Click:Connect(function()
            PasteColorResetId += 1
            local ThisResetId = PasteColorResetId

            if not Library.CopiedColor then
                PasteColorButton.Text = "Nothing to paste"
            else
                ColorPicker:SetValueRGB(Library.CopiedColor[1], Library.CopiedColor[2])
                PasteColorButton.Text = "Pasted color"
            end

            task.delay(1, function()
                if ColorPicker.Destroyed or ThisResetId ~= PasteColorResetId then
                    return
                end

                PasteColorButton.Text = PasteColorOriginalText
            end)
        end))

        --// End \\--
        function ColorPicker:SetHSVFromRGB(Color)
            ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
        end

        function ColorPicker:Display()
            if Library.Unloaded then
                return
            end

            ColorPicker.Value = Color3.fromHSV(ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib)

            SatVipMap.BackgroundColor3 = Color3.fromHSV(ColorPicker.Hue, 1, 1)
            if TransparencyColor then
                TransparencyColor.BackgroundColor3 = ColorPicker.Value
            end

            SatVibCursor.Position = UDim2.fromScale(ColorPicker.Sat, 1 - ColorPicker.Vib)
            HueCursor.Position = UDim2.fromScale(0.5, ColorPicker.Hue)
            if TransparencyCursor then
                TransparencyCursor.Position = UDim2.fromScale(0.5, ColorPicker.Transparency)
            end

            HueBox.Text = "#" .. ColorPicker.Value:ToHex()
            RgbBox.Text = table.concat({
                math.floor(ColorPicker.Value.R * 255),
                math.floor(ColorPicker.Value.G * 255),
                math.floor(ColorPicker.Value.B * 255),
            }, ", ")

            RefreshFooterInfo()
        end

        local function ApplyHolderVisual(Disabled: boolean)
            Holder.Active = not Disabled
            HolderStroke.Transparency = Disabled and 0.5 or 0
            Holder.BackgroundTransparency = Disabled and 0.5 or 0

            if Disabled then
                Holder.BackgroundColor3 = ColorPicker.Value:Lerp(Library.Scheme.BackgroundColor, 0.5)
                HolderTransparency.ImageTransparency = math.clamp((1 - ColorPicker.Transparency) + 0.5, 0, 1)
            else
                Holder.BackgroundColor3 = ColorPicker.Value
                HolderStroke.Color = Library.Scheme.FontColor
                HolderTransparency.ImageTransparency = (1 - ColorPicker.Transparency)
            end
        end

        function ColorPicker:RunChanged()
            if ParentObj.Disabled then
                return
            end

            Library:SafeCallback(ColorPicker.Callback, ColorPicker.Value)
            Library:SafeCallback(ColorPicker.Changed, ColorPicker.Value)
        end

        function ColorPicker:Update()
            ColorPicker:Display()

            local Disabled = ParentObj.Disabled == true
            ApplyHolderVisual(Disabled)

            if Disabled then
                if ColorMenu.Active then
                    ColorMenu:Close()
                end

                if ContextMenu.Active then
                    ContextMenu:Close()
                end
            end

            ColorPicker:RunChanged()
        end

        function ColorPicker:OnChanged(Func)
            ColorPicker.Changed = Func
        end

        function ColorPicker:SetValue(HSV, Transparency)
            if typeof(HSV) == "Color3" then
                ColorPicker:SetValueRGB(HSV, Transparency)
                return
            end

            local Color = Color3.fromHSV(HSV[1], HSV[2], HSV[3])
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        function ColorPicker:SetValueRGB(Color, Transparency)
            ColorPicker.Transparency = Info.Transparency and Transparency or 0
            ColorPicker:SetHSVFromRGB(Color)
            ColorPicker:Update()
        end

        table.insert(ColorPicker.Connections, Holder.MouseButton1Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            ColorMenu:Toggle()
        end))

        table.insert(ColorPicker.Connections, Holder.MouseButton2Click:Connect(function()
            if ParentObj.Disabled then
                return
            end

            ContextMenu:Toggle()
        end))

        table.insert(ColorPicker.Connections, SatVipMap.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local MinX = SatVipMap.AbsolutePosition.X
                local MaxX = MinX + SatVipMap.AbsoluteSize.X
                local LocationX = math.clamp(Mouse.X, MinX, MaxX)

                local MinY = SatVipMap.AbsolutePosition.Y
                local MaxY = MinY + SatVipMap.AbsoluteSize.Y
                local LocationY = math.clamp(Mouse.Y, MinY, MaxY)

                local OldSat = ColorPicker.Sat
                local OldVib = ColorPicker.Vib
                ColorPicker.Sat = (LocationX - MinX) / (MaxX - MinX)
                ColorPicker.Vib = 1 - ((LocationY - MinY) / (MaxY - MinY))

                if ColorPicker.Sat ~= OldSat or ColorPicker.Vib ~= OldVib then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end))

        table.insert(ColorPicker.Connections, HueSelector.InputBegan:Connect(function(Input: InputObject)
            while IsDragInput(Input) and not ColorPicker.Destroyed do
                local Min = HueSelector.AbsolutePosition.Y
                local Max = Min + HueSelector.AbsoluteSize.Y
                local Location = math.clamp(Mouse.Y, Min, Max)

                local OldHue = ColorPicker.Hue
                ColorPicker.Hue = (Location - Min) / (Max - Min)

                if ColorPicker.Hue ~= OldHue then
                    ColorPicker:Update()
                end

                RunService.RenderStepped:Wait()
            end
        end))

        if TransparencySelector then
            table.insert(ColorPicker.Connections, TransparencySelector.InputBegan:Connect(function(Input: InputObject)
                while IsDragInput(Input) and not ColorPicker.Destroyed do
                    local Min = TransparencySelector.AbsolutePosition.Y
                    local Max = TransparencySelector.AbsolutePosition.Y + TransparencySelector.AbsoluteSize.Y
                    local Location = math.clamp(Mouse.Y, Min, Max)

                    local OldTransparency = ColorPicker.Transparency
                    ColorPicker.Transparency = (Location - Min) / (Max - Min)

                    if ColorPicker.Transparency ~= OldTransparency then
                        ColorPicker:Update()
                    end

                    RunService.RenderStepped:Wait()
                end
            end))
        end

        table.insert(ColorPicker.Connections, HueBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local Success, Color = pcall(Color3.fromHex, HueBox.Text)
            if Success and typeof(Color) == "Color3" then
                ColorPicker.Hue, ColorPicker.Sat, ColorPicker.Vib = Color:ToHSV()
            end

            ColorPicker:Update()
        end))

        table.insert(ColorPicker.Connections, RgbBox.FocusLost:Connect(function(Enter)
            if not Enter then
                return
            end

            local R, G, B = RgbBox.Text:match("(%d+),%s*(%d+),%s*(%d+)")
            if R and G and B then
                ColorPicker:SetHSVFromRGB(Color3.fromRGB(R, G, B))
            end

            ColorPicker:Update()
        end))

        for _, BoxPair in {
            { HueBox, HueBoxStroke },
            { RgbBox, RgbBoxStroke }
        } do
            local TextBoxInstance, Stroke = BoxPair[1], BoxPair[2]

            table.insert(ColorPicker.Connections, TextBoxInstance.Focused:Connect(function()
                Library.Registry[Stroke].Color = "AccentColor"
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(ColorPicker.Connections, TextBoxInstance.FocusLost:Connect(function()
                Library.Registry[Stroke].Color = "OutlineColor"
                TweenService:Create(Stroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        ColorPicker:Update()

        if not ParentObj.Addons then
            ParentObj.Addons = {}
        end

        table.insert(ParentObj.Addons, ColorPicker)

        ColorPicker.Default = ColorPicker.Value

        function ColorPicker:Destroy()
            ColorPicker.Destroyed = true

            if ColorPicker.Connections then
                for _, Connection in ColorPicker.Connections do
                    Connection:Disconnect()
                end
            end

            if ColorMenu then
                ColorMenu:Destroy()
            end

            if ResizeGrabber then
                ResizeGrabber:Destroy()
            end

            if ContextMenu then
                ContextMenu:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            if ParentObj and ParentObj.Addons then
                local AddonIdx = table.find(ParentObj.Addons, ColorPicker)

                if AddonIdx then
                    table.remove(ParentObj.Addons, AddonIdx)
                end
            end

            Options[Idx] = nil
        end

        Options[Idx] = ColorPicker

        return self
    end

    BaseAddons.__index = Funcs
    BaseAddons.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

local BaseGroupbox = {}
do
    local Funcs = {}

    --// Ported from white558_Library.lua: Funcs:AddTable (Table element) \--
    function Funcs:AddTable(Idx, Info)
        if self.Destroyed then
            return nil
        end

        Info = Info or {}
        Info.Columns = Info.Columns or { "#", "Value" }
        Info.Rows = Info.Rows or {}
        Info.MaxRows = Info.MaxRows or 10
        Info.RowHeight = Info.RowHeight or 20
        Info.HeaderHeight = Info.HeaderHeight or 24
        Info.Visible = Info.Visible ~= false
        Info.Sortable = Info.Sortable ~= false

        local Groupbox = self
        local Container = Groupbox.Container

        local TableObj = {
            Columns = Info.Columns,
            OriginalData = {},
            Rows = {},
            MaxRows = Info.MaxRows,
            RowHeight = Info.RowHeight,
            HeaderHeight = Info.HeaderHeight,
            Visible = Info.Visible,
            SortColumn = nil,
            SortAscending = true,
            Type = "Table",
            Text = Info.Text or "Table",
        }

        local tableHeight = Info.HeaderHeight + (Info.MaxRows * Info.RowHeight) + 6

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, tableHeight),
            Visible = Info.Visible,
            Parent = Container,
        })

        local TableFrame = New("Frame", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.new(1, 0, 1, 0),
            ClipsDescendants = true,
            Parent = Holder,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, math.max(2, Library.CornerRadius / 2)),
                Parent = TableFrame,
            })
        )
        Library:AddOutline(TableFrame)

        local HeaderFrame = New("Frame", {
            BackgroundColor3 = "AccentColor",
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, Info.HeaderHeight),
            ZIndex = 2,
            Parent = TableFrame,
        })

        local ContentFrame = New("ScrollingFrame", {
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Position = UDim2.new(0, 0, 0, Info.HeaderHeight),
            Size = UDim2.new(1, 0, 1, -Info.HeaderHeight),
            CanvasSize = UDim2.new(0, 0, 0, 0),
            AutomaticCanvasSize = Enum.AutomaticSize.Y,
            ScrollBarThickness = 3,
            ScrollBarImageColor3 = "OutlineColor",
            BottomImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            TopImage = "rbxasset://textures/ui/Scroll/scroll-middle.png",
            Parent = TableFrame,
        })

        New("UIListLayout", {
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ContentFrame,
        })

        local columnWidth = 1 / math.max(1, #Info.Columns)
        local HeaderButtons = {}

        for i, colName in ipairs(Info.Columns) do
            local HeaderBtn = New("TextButton", {
                BackgroundTransparency = 1,
                Position = UDim2.new(columnWidth * (i - 1), 0, 0, 0),
                Size = UDim2.new(columnWidth, 0, 1, 0),
                Text = "",
                ZIndex = 2,
                Parent = HeaderFrame,
            })

            New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 6, 0, 0),
                Size = UDim2.new(1, -20, 1, 0),
                Text = tostring(colName),
                TextSize = 13,
                TextXAlignment = Enum.TextXAlignment.Left,
                ZIndex = 2,
                Parent = HeaderBtn,
            })

            local SortIndicator = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -16, 0, 0),
                Size = UDim2.new(0, 14, 1, 0),
                Text = "",
                TextSize = 12,
                ZIndex = 2,
                Parent = HeaderBtn,
            })

            HeaderButtons[i] = {
                Button = HeaderBtn,
                Indicator = SortIndicator,
            }

            if Info.Sortable then
                HeaderBtn.MouseButton1Click:Connect(function()
                    if TableObj.SortColumn == i then
                        TableObj.SortAscending = not TableObj.SortAscending
                    else
                        TableObj.SortColumn = i
                        TableObj.SortAscending = true
                    end

                    for j, hdr in ipairs(HeaderButtons) do
                        if j == i then
                            hdr.Indicator.Text = TableObj.SortAscending and "▲" or "▼"
                        else
                            hdr.Indicator.Text = ""
                        end
                    end

                    TableObj:Sort()
                end)
            end
        end

        TableObj.TableFrame = TableFrame
        TableObj.HeaderFrame = HeaderFrame
        TableObj.ContentFrame = ContentFrame
        TableObj.Holder = Holder
        TableObj.ColumnWidth = columnWidth
        TableObj.HeaderButtons = HeaderButtons

        function TableObj:CreateRow(rowData, layoutOrder)
            local RowFrame = New("Frame", {
                BackgroundColor3 = (layoutOrder % 2 == 0) and "OutlineColor" or "MainColor",
                BackgroundTransparency = (layoutOrder % 2 == 0) and 0.7 or 0.9,
                BorderSizePixel = 0,
                Size = UDim2.new(1, -3, 0, self.RowHeight),
                LayoutOrder = layoutOrder,
                Parent = ContentFrame,
            })

            local cells = {}
            for i, cellData in ipairs(rowData) do
                local CellLabel = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Position = UDim2.new(self.ColumnWidth * (i - 1), 6, 0, 0),
                    Size = UDim2.new(self.ColumnWidth, -12, 1, 0),
                    Text = tostring(cellData),
                    TextSize = 13,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    Parent = RowFrame,
                })
                table.insert(cells, CellLabel)
            end

            return {
                Frame = RowFrame,
                Cells = cells,
                Data = rowData,
            }
        end

        function TableObj:Sort()
            if not self.SortColumn or #self.OriginalData == 0 then
                return
            end

            local sortedData = {}
            for _, row in ipairs(self.OriginalData) do
                table.insert(sortedData, row)
            end

            table.sort(sortedData, function(a, b)
                local valA = a[self.SortColumn]
                local valB = b[self.SortColumn]

                if type(valA) == "number" and type(valB) == "number" then
                    if self.SortAscending then
                        return valA < valB
                    else
                        return valA > valB
                    end
                else
                    valA = tostring(valA):lower()
                    valB = tostring(valB):lower()
                    if self.SortAscending then
                        return valA < valB
                    else
                        return valA > valB
                    end
                end
            end)

            self:RenderRows(sortedData)
        end

        function TableObj:RenderRows(data)
            for _, row in ipairs(self.Rows) do
                if row.Frame then
                    row.Frame:Destroy()
                end
            end
            self.Rows = {}

            for i, rowData in ipairs(data) do
                if i > self.MaxRows then
                    break
                end
                table.insert(self.Rows, self:CreateRow(rowData, i))
            end
        end

        function TableObj:AddRow(rowData)
            if typeof(rowData) ~= "table" then
                error("AddRow expects a table.")
            end

            if #self.OriginalData >= self.MaxRows then
                return nil
            end

            table.insert(self.OriginalData, rowData)

            if self.SortColumn then
                self:Sort()
                return self.Rows[#self.Rows]
            end

            local row = self:CreateRow(rowData, #self.Rows + 1)
            table.insert(self.Rows, row)

            task.defer(function()
                if not self.Destroyed and Groupbox and not Groupbox.Destroyed then
                    pcall(function()
                        Groupbox:Resize()
                    end)
                end
            end)

            return row
        end

        function TableObj:SetRows(rowsData)
            self.OriginalData = {}
            for _, row in ipairs(rowsData) do
                table.insert(self.OriginalData, row)
            end

            if self.SortColumn then
                self:Sort()
            else
                self:RenderRows(rowsData)
            end
        end

        function TableObj:Clear()
            for _, row in ipairs(self.Rows) do
                if row.Frame then
                    row.Frame:Destroy()
                end
            end
            self.Rows = {}
            self.OriginalData = {}

            for _, hdr in ipairs(self.HeaderButtons) do
                hdr.Indicator.Text = ""
            end
            self.SortColumn = nil
            self.SortAscending = true
        end

        function TableObj:SetVisible(Visible)
            self.Visible = Visible == true
            Holder.Visible = self.Visible
            pcall(function()
                Groupbox:Resize()
            end)
        end

        function TableObj:GetRowCount()
            return #self.Rows
        end

        if Info.Rows and #Info.Rows > 0 then
            TableObj:SetRows(Info.Rows)
        end

        table.insert(Groupbox.Elements, TableObj)

        task.defer(function()
            if not TableObj.Destroyed and Groupbox and not Groupbox.Destroyed then
                pcall(function()
                    Groupbox:Resize()
                end)
            end
        end)

        if Idx then
            Options[Idx] = TableObj
        end

        function TableObj:Destroy()
            if self.Destroyed then
                return
            end
            self.Destroyed = true

            for _, row in ipairs(self.Rows) do
                if row.Frame then
                    row.Frame:Destroy()
                end
            end
            table.clear(self.Rows)

            if Holder then
                Holder:Destroy()
            end

            if not Groupbox.Destroyed then
                local Index = table.find(Groupbox.Elements, self)
                if Index then
                    table.remove(Groupbox.Elements, Index)
                end
            end
        end

        return TableObj
    end


    function Funcs:AddDivider(...)
        if self.Destroyed then return nil end

        local Params = select(1, ...)
        local Text
        local MarginTop = 0
        local MarginBottom = 0

        if typeof(Params) == "table" then
            Text = Params.Text
            MarginTop = Params.MarginTop or Params.Margin or 0
            MarginBottom = Params.MarginBottom or Params.Margin or 0
        elseif typeof(Params) == "string" then
            Text = Params
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 6 + MarginTop + MarginBottom),
            Parent = Container,
        })

        local InnerHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 1, 0),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingTop = UDim.new(0, MarginTop),
            PaddingBottom = UDim.new(0, MarginBottom),
            Parent = Holder,
        })

        if Text then
            local TextLabel = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Text = Text,
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = InnerHolder,
            })

            local X, _ = Library:GetTextBounds(Text, TextLabel.FontFace, TextLabel.TextSize, TextLabel.AbsoluteSize.X)
            local SizeX = X // 2 + 10

            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = InnerHolder,
            })
            New("Frame", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(1, 0.5),
                Size = UDim2.new(0.5, -SizeX, 0, 2),
                Parent = InnerHolder,
            })
        else
            New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "MainColor",
                BorderColor3 = "OutlineColor",
                BorderSizePixel = 1,
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.new(1, 0, 0, 2),
                Parent = InnerHolder,
            })
        end

        Groupbox:Resize()

        local Divider = {
            Connections = {},
            Destroyed = false,

            Holder = Holder,
            Text = Text,
            MarginTop = MarginTop,
            MarginBottom = MarginBottom,
            Type = "Divider",

            Parent = Groupbox,
        }

        function Divider:SetVisible(Value)
            Holder.Visible = Value == true
            Groupbox:Resize()
        end

        function Divider:Destroy()
            Divider.Destroyed = true

            if Divider.Connections then
                for _, Connection in Divider.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Divider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
        end

        table.insert(Groupbox.Elements, Divider)
        return Divider
    end

    function Funcs:AddLabel(...)
        if self.Destroyed then return nil end

        local Data = {}
        local Addons = {}

        local First = select(1, ...)
        local Second = select(2, ...)

        if typeof(First) == "table" or typeof(Second) == "table" then
            local Params = typeof(First) == "table" and First or Second

            Data.Text = Params.Text or ""
            Data.DoesWrap = Params.DoesWrap or false
            Data.Size = Params.Size or 14
            Data.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
            Data.Idx = typeof(Second) == "table" and First or nil
            Data.Badge = Params.Badge
            Data.BadgeColor = Params.BadgeColor or Params.BadgeBackgroundColor
            Data.BadgeTextColor = Params.BadgeTextColor
        else
            Data.Text = First or ""
            Data.DoesWrap = Second or false
            Data.Size = 14
            Data.Visible = true
            Data.Idx = select(3, ...) or nil
        end

        local Groupbox = self
        local Container = Groupbox.Container

        local Label = {
            Connections = {},
            Destroyed = false,

            Text = Data.Text,
            DoesWrap = Data.DoesWrap,

            Addons = Addons,

            Visible = Data.Visible,
            Type = "Label",

            Parent = Groupbox,
        }

        local TextLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = Label.Text,
            TextSize = Data.Size,
            TextWrapped = Label.DoesWrap,
            TextXAlignment = Groupbox.IsKeyTab and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left,
            Visible = Label.Visible,
            Parent = Container,
        })

        --// Optional badge pill next to the label (e.g. LIVE, NEW, BETA)
        local BadgeLabel
        if Data.Badge and tostring(Data.Badge) ~= "" then
            local BadgeBg = Data.BadgeColor
            if typeof(BadgeBg) == "string" then
                BadgeBg = GetSchemeValue(BadgeBg) or Library.Scheme.AccentColor
            elseif typeof(BadgeBg) ~= "Color3" then
                BadgeBg = Library.Scheme.AccentColor
            end

            local BadgeTxt = Data.BadgeTextColor
            if typeof(BadgeTxt) == "string" then
                BadgeTxt = GetSchemeValue(BadgeTxt) or Library.Scheme.FontColor
            elseif typeof(BadgeTxt) ~= "Color3" then
                BadgeTxt = Library.Scheme.FontColor
            end

            BadgeLabel = New("TextLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = BadgeBg,
                BackgroundTransparency = 0.15,
                Position = UDim2.new(1, 0, 0.5, 0),
                Size = UDim2.fromOffset(0, 16),
                Text = tostring(Data.Badge),
                TextColor3 = BadgeTxt,
                TextSize = 11,
                ZIndex = 2,
                Parent = TextLabel,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                Parent = BadgeLabel,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = BadgeLabel,
                })
            )

            function Label:SetBadge(Text: string?)
                if not Text or tostring(Text) == "" then
                    BadgeLabel.Visible = false
                    return
                end
                BadgeLabel.Text = tostring(Text)
                BadgeLabel.Visible = true
            end
        end

        function Label:Display()
            if not Label.DoesWrap then
                return
            end

            local Width = TextLabel.AbsoluteSize.X
            if Width <= 0 then return end

            local _, Y = Library:GetTextBounds(Label.Text, TextLabel.FontFace, TextLabel.TextSize, Width)
            TextLabel.Size = UDim2.new(1, 0, 0, Y + 4)
        end

        function Label:SetVisible(Visible: boolean)
            Label.Visible = Visible

            TextLabel.Visible = Label.Visible
            Groupbox:Resize()
        end

        function Label:SetText(Text: string)
            Label.Text = Text
            TextLabel.Text = Text

            Label:Display()
            Groupbox:Resize()
        end

        if Label.DoesWrap then
            Label:Display()

            local Last = TextLabel.AbsoluteSize
            table.insert(Label.Connections, TextLabel:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                if TextLabel.AbsoluteSize == Last then
                    return
                end

                Label:Display()
                Last = TextLabel.AbsoluteSize

                Groupbox:Resize()
            end))
        else
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Right,
                Padding = UDim.new(0, 6),
                Parent = TextLabel,
            })
        end

        Groupbox:Resize()

        Label.TextLabel = TextLabel
        Label.Container = Container
        if not Data.DoesWrap then
            setmetatable(Label, BaseAddons)
        end

        Label.Holder = TextLabel
        table.insert(Groupbox.Elements, Label)

        if Data.Idx then
            Labels[Data.Idx] = Label
        else
            table.insert(Labels, Label)
        end

        function Label:Destroy()
            Label.Destroyed = true

            if Label.Connections then
                for _, Connection in Label.Connections do
                    Connection:Disconnect()
                end
            end

            if Label.Addons then
                for Index = #Label.Addons, 1, -1 do
                    local Addon = table.remove(Label.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            if TextLabel then
                TextLabel:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Label)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()

            if Data.Idx then
                Labels[Data.Idx] = nil
            else
                local LblIdx = table.find(Labels, Label)

                if LblIdx then
                    table.remove(Labels, LblIdx)
                end
            end
        end

        return Label
    end

    function Funcs:AddButton(...)
        if self.Destroyed then return nil end

        local function GetInfo(...)
            local Info = {}

            local First = select(1, ...)
            local Second = select(2, ...)

            if typeof(First) == "table" or typeof(Second) == "table" then
                local Params = typeof(First) == "table" and First or Second

                Info.Text = Params.Text or ""
                Info.Func = Params.Func or Params.Callback or function() end
                Info.DoubleClick = Params.DoubleClick

                Info.Tooltip = Params.Tooltip
                Info.DisabledTooltip = Params.DisabledTooltip

                Info.Risky = Params.Risky or false
                Info.Disabled = Params.Disabled or false
                Info.Visible = if typeof(Params.Visible) == "boolean" then Params.Visible else true
                Info.Idx = typeof(Second) == "table" and First or nil
            else
                Info.Text = First or ""
                Info.Func = Second or function() end
                Info.DoubleClick = false

                Info.Tooltip = nil
                Info.DisabledTooltip = nil

                Info.Risky = false
                Info.Disabled = false
                Info.Visible = true
                Info.Idx = select(3, ...) or nil
            end

            return Info
        end
        local Info = GetInfo(...)

        local Groupbox = self
        local Container = Groupbox.Container

        local Button = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Func = Info.Func,
            DoubleClick = Info.DoubleClick,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Tween = nil,
            Type = "Button",

            Parent = Groupbox,
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Parent = Container,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalFlex = Enum.UIFlexAlignment.Fill,
            Padding = UDim.new(0, 9),
            Parent = Holder,
        })

        local function CreateButton(Button)
            local Base = New("TextButton", {
                Active = not Button.Disabled,
                BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor",
                Size = UDim2.fromScale(1, 1),
                Text = Button.Text,
                TextSize = 14,
                TextTransparency = 0.4,
                Visible = Button.Visible,
                Parent = Holder,
            })

            local Stroke = New("UIStroke", {
                Color = "OutlineColor",
                Transparency = Button.Disabled and 0.5 or 0,
                Parent = Base,
            })

            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Base,
                })
            )

            return Base, Stroke
        end

        local function InitEvents(Button)
            table.insert(Button.Connections, Button.Base.MouseEnter:Connect(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Base, Library.TweenInfo, {
                    TextTransparency = 0,
                })
                Button.Tween:Play()
            end))
            table.insert(Button.Connections, Button.Base.MouseLeave:Connect(function()
                if Button.Disabled then
                    return
                end

                Button.Tween = TweenService:Create(Button.Base, Library.TweenInfo, {
                    TextTransparency = 0.4,
                })
                Button.Tween:Play()
            end))

            table.insert(Button.Connections, Button.Base.MouseButton1Click:Connect(function()
                if Button.Disabled or Button.Locked then
                    return
                end

                if Button.DoubleClick then
                    Button.Locked = true

                    Button.Base.Text = "Are you sure?"
                    Button.Base.TextColor3 = Library.Scheme.AccentColor
                    Library.Registry[Button.Base].TextColor3 = "AccentColor"

                    local Clicked = WaitForEvent(Button.Base.MouseButton1Click, 0.5)

                    Button.Base.Text = Button.Text
                    Button.Base.TextColor3 = Button.Risky and Library.Scheme.RedColor or Library.Scheme.FontColor
                    Library.Registry[Button.Base].TextColor3 = Button.Risky and "RedColor" or "FontColor"

                    if Clicked then
                        Library:SafeCallback(Button.Func)
                    end

                    RunService.RenderStepped:Wait() --// Mouse Button fires without waiting (i hate roblox)
                    Button.Locked = false
                    return
                end

                Library:SafeCallback(Button.Func)
            end))
        end

        Button.Base, Button.Stroke = CreateButton(Button)
        InitEvents(Button)

        function Button:AddButton(...)
            local Info = GetInfo(...)

            local SubButton = {
                Connections = {},
                Destroyed = false,

                Text = Info.Text,
                Func = Info.Func,
                DoubleClick = Info.DoubleClick,

                Tooltip = Info.Tooltip,
                DisabledTooltip = Info.DisabledTooltip,
                TooltipTable = nil,

                Risky = Info.Risky,
                Disabled = Info.Disabled,
                Visible = Info.Visible,

                Tween = nil,
                Type = "SubButton",
            }

            Button.SubButton = SubButton
            SubButton.Base, SubButton.Stroke = CreateButton(SubButton)
            InitEvents(SubButton)

            function SubButton:UpdateColors()
                if Library.Unloaded then
                    return
                end

                StopTween(SubButton.Tween)

                SubButton.Base.BackgroundColor3 = SubButton.Disabled and Library.Scheme.BackgroundColor
                    or Library.Scheme.MainColor
                SubButton.Base.TextTransparency = SubButton.Disabled and 0.8 or 0.4
                SubButton.Stroke.Transparency = SubButton.Disabled and 0.5 or 0

                Library.Registry[SubButton.Base].BackgroundColor3 = SubButton.Disabled and "BackgroundColor"
                    or "MainColor"
            end

            function SubButton:SetDisabled(Disabled: boolean)
                SubButton.Disabled = Disabled

                if SubButton.TooltipTable then
                    SubButton.TooltipTable.Disabled = SubButton.Disabled
                end

                SubButton.Base.Active = not SubButton.Disabled
                SubButton:UpdateColors()
                Library:UpdateAddons(SubButton)
            end

            function SubButton:SetVisible(Visible: boolean)
                SubButton.Visible = Visible

                SubButton.Base.Visible = SubButton.Visible
                Groupbox:Resize()
            end

            function SubButton:SetText(Text: string)
                SubButton.Text = Text
                SubButton.Base.Text = Text
            end

            if typeof(SubButton.Tooltip) == "string" or typeof(SubButton.DisabledTooltip) == "string" then
                SubButton.TooltipTable =
                    Library:AddTooltip(SubButton.Tooltip, SubButton.DisabledTooltip, SubButton.Base)
                SubButton.TooltipTable.Disabled = SubButton.Disabled
            end

            if SubButton.Risky then
                SubButton.Base.TextColor3 = Library.Scheme.RedColor
                Library.Registry[SubButton.Base].TextColor3 = "RedColor"
            end

            SubButton:UpdateColors()

            if Info.Idx then
                Buttons[Info.Idx] = SubButton
            else
                table.insert(Buttons, SubButton)
            end

            SubButton.AddKeyPicker = BaseAddons.__index.AddKeyPicker

            function SubButton:Destroy()
                SubButton.Destroyed = true

                if SubButton.Connections then
                    for _, Connection in SubButton.Connections do
                        Connection:Disconnect()
                    end
                end

                if SubButton.TooltipTable then
                    SubButton.TooltipTable:Destroy()
                end

                if SubButton.Tween then
                    SubButton.Tween:Destroy()
                end

                if SubButton.Base then
                    SubButton.Base:Destroy()
                end

                if Info.Idx then
                    Buttons[Info.Idx] = nil
                else
                    local BIdx = table.find(Buttons, SubButton)

                    if BIdx then
                        table.remove(Buttons, BIdx)
                    end
                end
            end

            return SubButton
        end

        function Button:UpdateColors()
            if Library.Unloaded then
                return
            end

            StopTween(Button.Tween)

            Button.Base.BackgroundColor3 = Button.Disabled and Library.Scheme.BackgroundColor
                or Library.Scheme.MainColor
            Button.Base.TextTransparency = Button.Disabled and 0.8 or 0.4
            Button.Stroke.Transparency = Button.Disabled and 0.5 or 0

            Library.Registry[Button.Base].BackgroundColor3 = Button.Disabled and "BackgroundColor" or "MainColor"
        end

        function Button:SetDisabled(Disabled: boolean)
            Button.Disabled = Disabled

            if Button.TooltipTable then
                Button.TooltipTable.Disabled = Button.Disabled
            end

            Button.Base.Active = not Button.Disabled
            Button:UpdateColors()
            Library:UpdateAddons(Button)
        end

        function Button:SetVisible(Visible: boolean)
            Button.Visible = Visible

            Holder.Visible = Button.Visible
            Groupbox:Resize()
        end

        function Button:SetText(Text: string)
            Button.Text = Text
            Button.Base.Text = Text
        end

        if typeof(Button.Tooltip) == "string" or typeof(Button.DisabledTooltip) == "string" then
            Button.TooltipTable = Library:AddTooltip(Button.Tooltip, Button.DisabledTooltip, Button.Base)
            Button.TooltipTable.Disabled = Button.Disabled
        end

        if Button.Risky then
            Button.Base.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Button.Base].TextColor3 = "RedColor"
        end

        Button:UpdateColors()
        Groupbox:Resize()

        Button.Holder = Holder
        table.insert(Groupbox.Elements, Button)

        if Info.Idx then
            Buttons[Info.Idx] = Button
        else
            table.insert(Buttons, Button)
        end

        Button.AddKeyPicker = BaseAddons.__index.AddKeyPicker

        function Button:Destroy()
            Button.Destroyed = true

            if Button.Connections then
                for _, Connection in Button.Connections do
                    Connection:Disconnect()
                end
            end

            if Button.TooltipTable then
                Button.TooltipTable:Destroy()
            end

            if Button.Tween then
                Button.Tween:Destroy()
            end

            if Button.SubButton then
                Button.SubButton:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Button)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()

            if Info.Idx then
                Buttons[Info.Idx] = nil
            else
                local BIdx = table.find(Buttons, Button)

                if BIdx then
                    table.remove(Buttons, BIdx)
                end
            end
        end

        return Button
    end

    function Funcs:AddCheckbox(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},
            AnyKeyPickerPicking = false,

            Variant = "Checkbox",
            Type = "Toggle",

            Parent = Groupbox,
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(26, 0),
            Size = UDim2.new(1, -26, 1, 0),
            Text = Toggle.Text,
            TextSize = 14,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Checkbox = New("Frame", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Button,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Checkbox,
            })
        )

        local CheckboxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Checkbox,
        })

        local CheckImage = New("ImageLabel", {
            ImageColor3 = "FontColor",
            ImageTransparency = 1,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = Checkbox,
        })
        if CheckIcon then
            Library:ApplyLucideIcon(CheckImage, CheckIcon)
        end

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            CheckboxStroke.Transparency = Toggle.Disabled and 0.5 or 0

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                CheckImage.ImageTransparency = Toggle.Value and 0.8 or 1

                Checkbox.BackgroundColor3 = Library.Scheme.BackgroundColor
                Library.Registry[Checkbox].BackgroundColor3 = "BackgroundColor"

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            TweenService:Create(CheckImage, Library.TweenInfo, {
                ImageTransparency = Toggle.Value and 0 or 1,
            }):Play()

            Checkbox.BackgroundColor3 = Library.Scheme.MainColor
            Library.Registry[Checkbox].BackgroundColor3 = "MainColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            if Toggle.Disabled then
                return
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            if not Toggle.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            Library:UpdateAddons(Toggle)

            Button.Active = not Toggle.Disabled
            Toggle:Display()

            Library:UpdateDependencyBoxes()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            Groupbox:Resize()
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        table.insert(Toggle.Connections, Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        Groupbox:Resize()

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Toggles[Idx] = nil
        end

        return Toggle
    end

    function Funcs:AddToggle(Idx, Info)
        if self.Destroyed then return nil end

        if Library.ForceCheckbox then
            return Funcs.AddCheckbox(self, Idx, Info)
        end

        Info = Library:Validate(Info, Templates.Toggle)

        local Groupbox = self
        local Container = Groupbox.Container

        local Toggle = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Risky = Info.Risky,
            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Addons = {},
            AnyKeyPickerPicking = false,

            Variant = "Switch",
            Type = "Toggle",

            Parent = Groupbox,
        }

        local Button = New("TextButton", {
            Active = not Toggle.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            Text = "",
            Visible = Toggle.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, -40, 1, 0),
            Text = Toggle.Text,
            TextSize = 14,
            TextTransparency = 0.4,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Button,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 6),
            Parent = Label,
        })

        local Switch = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(1, 0),
            Size = UDim2.fromOffset(32, 18),
            Parent = Button,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Switch,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 2),
            PaddingLeft = UDim.new(0, 2),
            PaddingRight = UDim.new(0, 2),
            PaddingTop = UDim.new(0, 2),
            Parent = Switch,
        })
        local SwitchStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Switch,
        })

        local Ball = New("Frame", {
            BackgroundColor3 = "FontColor",
            Size = UDim2.fromScale(1, 1),
            SizeConstraint = Enum.SizeConstraint.RelativeYY,
            Parent = Switch,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Ball,
        })

        function Toggle:UpdateColors()
            Toggle:Display()
        end

        function Toggle:Display()
            if Library.Unloaded then
                return
            end

            local Offset = Toggle.Value and 1 or 0

            Switch.BackgroundTransparency = Toggle.Disabled and 0.75 or 0
            SwitchStroke.Transparency = Toggle.Disabled and 0.75 or 0

            Switch.BackgroundColor3 = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.MainColor
            SwitchStroke.Color = Toggle.Value and Library.Scheme.AccentColor or Library.Scheme.OutlineColor

            Library.Registry[Switch].BackgroundColor3 = Toggle.Value and "AccentColor" or "MainColor"
            Library.Registry[SwitchStroke].Color = Toggle.Value and "AccentColor" or "OutlineColor"

            if Toggle.Disabled then
                Label.TextTransparency = 0.8
                Ball.AnchorPoint = Vector2.new(Offset, 0)
                Ball.Position = UDim2.fromScale(Offset, 0)

                Ball.BackgroundColor3 = Library:GetDarkerColor(Library.Scheme.FontColor)
                Library.Registry[Ball].BackgroundColor3 = function()
                    return Library:GetDarkerColor(Library.Scheme.FontColor)
                end

                return
            end

            TweenService:Create(Label, Library.TweenInfo, {
                TextTransparency = Toggle.Value and 0 or 0.4,
            }):Play()
            TweenService:Create(Ball, Library.TweenInfo, {
                AnchorPoint = Vector2.new(Offset, 0),
                Position = UDim2.fromScale(Offset, 0),
            }):Play()

            Ball.BackgroundColor3 = Library.Scheme.FontColor
            Library.Registry[Ball].BackgroundColor3 = "FontColor"
        end

        function Toggle:OnChanged(Func)
            Toggle.Changed = Func
        end

        function Toggle:RunChanged()
            if Toggle.Disabled then
                return
            end

            Library:SafeCallback(Toggle.Callback, Toggle.Value)
            Library:SafeCallback(Toggle.Changed, Toggle.Value)
        end

        function Toggle:SetValue(Value)
            Toggle.Value = Value
            Toggle:Display()

            for _, Addon in Toggle.Addons do
                if Addon.Type == "KeyPicker" and Addon.SyncToggleState then
                    Addon.Toggled = Toggle.Value
                    Addon:Update()
                end
            end

            if not Toggle.Disabled then
                Library:UpdateDependencyBoxes()
            end

            if not Toggle.AnyKeyPickerPicking then
                Toggle:RunChanged()
            end
        end

        function Toggle:SetDisabled(Disabled: boolean)
            Toggle.Disabled = Disabled

            if Toggle.TooltipTable then
                Toggle.TooltipTable.Disabled = Toggle.Disabled
            end

            Library:UpdateAddons(Toggle)

            Button.Active = not Toggle.Disabled
            Toggle:Display()

            Library:UpdateDependencyBoxes()
        end

        function Toggle:SetVisible(Visible: boolean)
            Toggle.Visible = Visible

            Button.Visible = Toggle.Visible
            Groupbox:Resize()
        end

        function Toggle:SetText(Text: string)
            Toggle.Text = Text
            Label.Text = Text
        end

        table.insert(Toggle.Connections, Button.MouseButton1Click:Connect(function()
            if Toggle.Disabled then
                return
            end

            Toggle:SetValue(not Toggle.Value)
        end))

        if typeof(Toggle.Tooltip) == "string" or typeof(Toggle.DisabledTooltip) == "string" then
            Toggle.TooltipTable = Library:AddTooltip(Toggle.Tooltip, Toggle.DisabledTooltip, Button)
            Toggle.TooltipTable.Disabled = Toggle.Disabled
        end

        if Toggle.Risky then
            Label.TextColor3 = Library.Scheme.RedColor
            Library.Registry[Label].TextColor3 = "RedColor"
        end

        Toggle:Display()
        Groupbox:Resize()

        Toggle.TextLabel = Label
        Toggle.Container = Container
        setmetatable(Toggle, BaseAddons)

        Toggle.Holder = Button
        table.insert(Groupbox.Elements, Toggle)

        Toggle.Default = Toggle.Value

        Toggles[Idx] = Toggle

        function Toggle:Destroy()
            Toggle.Destroyed = true

            if Toggle.Connections then
                for _, Connection in Toggle.Connections do
                    Connection:Disconnect()
                end
            end

            if Toggle.TooltipTable then
                Toggle.TooltipTable:Destroy()
            end

            if Button then
                Button:Destroy()
            end

            if Toggle.Addons then
                for Index = #Toggle.Addons, 1, -1 do
                    local Addon = table.remove(Toggle.Addons, Index)
                    if Addon and Addon.Destroy then
                        Addon:Destroy()
                    end
                end
            end

            local ElemIdx = table.find(Groupbox.Elements, Toggle)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Toggles[Idx] = nil
        end

        return Toggle
    end

    function Funcs:AddInput(Idx, Info)
        if self.Destroyed then return nil end

        if typeof(Info) == "table" and (typeof(Info.VerifyValue) == "function" and Info.Finished ~= true) then
            Info.Finished = true
        end

        Info = Library:Validate(Info, Templates.Input)

        local Groupbox = self
        local Container = Groupbox.Container

        local Input = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Finished = Info.Finished,
            Numeric = Info.Numeric,
            ClearTextOnFocus = Info.ClearTextOnFocus,
            ClearTextOnBlur = Info.ClearTextOnBlur,
            Placeholder = Info.Placeholder,
            AllowEmpty = Info.AllowEmpty,
            EmptyReset = Info.EmptyReset,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,
            VerifyValue = Info.VerifyValue,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Input",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 39),
            Visible = Input.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Input.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        local Box = New("TextBox", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus,
            PlaceholderText = Input.Placeholder,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = Input.Value,
            TextEditable = not Input.Disabled,
            TextScaled = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local BoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = Box,
        })

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = Box,
            })
        )

        function Input:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Input.Disabled and 0.8 or 0
            Box.TextTransparency = Input.Disabled and 0.8 or 0
            BoxStroke.Transparency = Input.Disabled and 0.5 or 0

            Box.BackgroundColor3 = Input.Disabled and Library.Scheme.BackgroundColor or Library.Scheme.MainColor
            Library.Registry[Box].BackgroundColor3 = Input.Disabled and "BackgroundColor" or "MainColor"
        end

        function Input:OnChanged(Func)
            Input.Changed = Func
        end

        function Input:RunChanged()
            if Input.Disabled then
                return
            end

            Library:SafeCallback(Input.Callback, Input.Value)
            Library:SafeCallback(Input.Changed, Input.Value)
        end

        function Input:SetValue(Text)
            if not Input.AllowEmpty and Trim(Text) == "" then
                Text = Input.EmptyReset
            end

            if Info.MaxLength and #Text > Info.MaxLength then
                Text = Text:sub(1, Info.MaxLength)
            end

            if Input.Numeric then
                if #tostring(Text) > 0 and not tonumber(Text) then
                    Text = Input.Value
                end
            end

            if typeof(Info.VerifyValue) == "function" and (Text ~= Input.EmptyReset and Info.VerifyValue(Text) ~= true) then
                Text = Input.EmptyReset
            end

            Input.Value = Text
            Box.Text = Text

            Input:RunChanged()
        end

        function Input:SetDisabled(Disabled: boolean)
            Input.Disabled = Disabled

            if Input.TooltipTable then
                Input.TooltipTable.Disabled = Input.Disabled
            end

            Box.ClearTextOnFocus = not Input.Disabled and Input.ClearTextOnFocus
            Box.TextEditable = not Input.Disabled
            Input:UpdateColors()
        end

        function Input:SetVisible(Visible: boolean)
            Input.Visible = Visible

            Holder.Visible = Input.Visible
            Groupbox:Resize()
        end

        function Input:SetText(Text: string)
            Input.Text = Text
            Label.Text = Text
        end

        if Input.Finished then
            table.insert(Input.Connections, Box.FocusLost:Connect(function(Enter)
                if not Enter then
                    if Input.ClearTextOnBlur then
                        Box.Text = Input.Value
                    end

                    return
                end

                Input:SetValue(Box.Text)
            end))
        else
            table.insert(Input.Connections, Box:GetPropertyChangedSignal("Text"):Connect(function()
                if Box.Text == Input.Value then return end

                Input:SetValue(Box.Text)
            end))
        end

        table.insert(Input.Connections, Box.Focused:Connect(function()
            if Input.Disabled then
                return
            end

            Library.Registry[BoxStroke].Color = "AccentColor"
            TweenService:Create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
            }):Play()
        end))

        table.insert(Input.Connections, Box.FocusLost:Connect(function()
            if Input.Disabled then
                return
            end

            Library.Registry[BoxStroke].Color = "OutlineColor"
            TweenService:Create(BoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))

        if typeof(Input.Tooltip) == "string" or typeof(Input.DisabledTooltip) == "string" then
            Input.TooltipTable = Library:AddTooltip(Input.Tooltip, Input.DisabledTooltip, Box)
            Input.TooltipTable.Disabled = Input.Disabled
        end

        Groupbox:Resize()

        Input.Holder = Holder
        table.insert(Groupbox.Elements, Input)

        Input.Default = Input.Value
        if typeof(Info.VerifyValue) == "function" and (Input.Default ~= Input.EmptyReset and Info.VerifyValue(Input.Default) ~= true) then
            Input:SetValue(Input.EmptyReset)
            Input.Default = Input.EmptyReset
        end

        Input:UpdateColors()
        Options[Idx] = Input

        function Input:Destroy()
            Input.Destroyed = true

            if Input.Connections then
                for _, Connection in Input.Connections do
                    Connection:Disconnect()
                end
            end

            if Input.TooltipTable then
                Input.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Input)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Input
    end

    --// Ported from white558_Library.lua: AddSlider overhaul (ball/shadow, FormatDisplay/Compact/HideMax) \--
    function Funcs:AddSlider(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Slider)

        local Groupbox = self
        local Container = Groupbox.Container

        local Slider = {
            Connections = {},
            Destroyed = false,

            Text = Info.Text,
            Value = Info.Default,

            Min = Info.Min,
            Max = Info.Max,

            Prefix = Info.Prefix,
            Suffix = Info.Suffix,
            Compact = Info.Compact,
            Rounding = Info.Rounding,
            HideMax = Info.HideMax,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            AllowRightClickInput = Info.AllowRightClickInput,

            Type = "Slider",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(
                1,
                0,
                0,
                Info.Compact and 15 or (22 + SLIDER_BAR_HEIGHT + SLIDER_BALL_MARGIN)
            ),
            Visible = Slider.Visible,
            Parent = Container,
        })

        --// Label on the left and value on the right, both above the bar
        local SliderLabel
        local TopRow
        if not Info.Compact then
            TopRow = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 14),
                Parent = Holder,
            })

            SliderLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -70, 1, 0),
                Text = Slider.Text,
                TextSize = 14,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = TopRow,
            })
        end

        local Bar = New("TextButton", {
            Active = not Slider.Disabled,
            AnchorPoint = Vector2.new(0, 1),
            --// Same grey material as the switch track, rather than near black
            BackgroundColor3 = Info.Compact and "MainColor" or "FontColor",
            Position = Info.Compact and UDim2.fromScale(0, 1)
                or UDim2.new(0, 0, 1, -SLIDER_BALL_MARGIN),
            Size = UDim2.new(1, 0, 0, Info.Compact and 15 or SLIDER_BAR_HEIGHT),
            Text = "",
            Parent = Holder,
        })

        New("UIStroke", {
            Color = "OutlineColor",
            Parent = Bar,
        })

        if not Info.Compact then
            New("UIGradient", {
                Color = ColorSequence.new(SLIDER_TRACK_GRADIENT_FROM, SLIDER_TRACK_GRADIENT_TO),
                Parent = Bar,
            })
        end

        --// Compact keeps the value inside the bar; otherwise it sits top right
        local DisplayLabel = New("TextLabel", {
            AnchorPoint = Info.Compact and Vector2.new(0, 0) or Vector2.new(1, 0),
            BackgroundTransparency = 1,
            Position = Info.Compact and UDim2.fromScale(0, 0) or UDim2.fromScale(1, 0),
            Size = Info.Compact and UDim2.fromScale(1, 1) or UDim2.new(0, 70, 1, 0),
            Text = "",
            TextSize = 14,
            TextTransparency = Info.Compact and 0 or 0.4,
            TextXAlignment = Info.Compact and Enum.TextXAlignment.Center or Enum.TextXAlignment.Right,
            ZIndex = Bar.ZIndex + 3,
            Parent = Info.Compact and Bar or TopRow,
        })
        if Info.Compact then
            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = "DarkColor",
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = DisplayLabel,
            })
        end

        local InputTextBox
        local InputTextBoxStroke
        if Info.AllowRightClickInput then
            InputTextBox = New("TextBox", {
                AnchorPoint = DisplayLabel.AnchorPoint,
                BackgroundTransparency = 1,
                Position = DisplayLabel.Position,
                Size = DisplayLabel.Size,
                Text = "",
                TextSize = 14,
                TextXAlignment = DisplayLabel.TextXAlignment,
                ZIndex = Bar.ZIndex + 4,
                Visible = false,
                ClearTextOnFocus = false,
                Parent = DisplayLabel.Parent,
            })
            InputTextBoxStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = "DarkColor",
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = InputTextBox,
            })
        end

        local Fill = New("Frame", {
            BackgroundColor3 = "AccentColor",
            Size = UDim2.fromScale(0.5, 1),
            ZIndex = Bar.ZIndex + 1,
            Parent = Bar,
        })

        --// Ball riding the fill edge. Not shown in compact, which has no room.
        local Ball
        local BallShadow
        local BallActive = false
        if not Info.Compact then
            --// Roblox strokes sit outside the border, so the inner outline is a
            --// ring inset by a pixel rather than a stroke on the bar itself
            local InnerOutline = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(1, -2, 1, -2),
                ZIndex = Bar.ZIndex + 2,
                Parent = Bar,
            })
            table.insert(
                Library.PillCorners,
                New("UICorner", {
                    CornerRadius = Library.CornerRadius > 0 and UDim.new(1, 0) or UDim.new(0, 0),
                    Parent = InnerOutline,
                })
            )
            New("UIStroke", {
                Color = "DarkColor",
                Transparency = 0.7,
                Parent = InnerOutline,
            })

            BallShadow = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "DarkColor",
                BackgroundTransparency = 0.55,
                Position = UDim2.new(0, 0, 0.5, 1),
                Size = UDim2.fromOffset(SLIDER_BALL_SIZE, SLIDER_BALL_SIZE),
                ZIndex = Bar.ZIndex + 3,
                Parent = Bar,
            })
            table.insert(
                Library.PillCorners,
                New("UICorner", {
                    CornerRadius = Library.CornerRadius > 0 and UDim.new(1, 0) or UDim.new(0, 0),
                    Parent = BallShadow,
                })
            )

            Ball = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundColor3 = "FontColor",
                Position = UDim2.fromScale(0, 0.5),
                Size = UDim2.fromOffset(SLIDER_BALL_SIZE, SLIDER_BALL_SIZE),
                ZIndex = Bar.ZIndex + 4,
                Parent = Bar,
            })
            table.insert(
                Library.PillCorners,
                New("UICorner", {
                    CornerRadius = Library.CornerRadius > 0 and UDim.new(1, 0) or UDim.new(0, 0),
                    Parent = Ball,
                })
            )
            New("UIStroke", {
                Color = "DarkColor",
                Transparency = 0.75,
                Parent = Ball,
            })
        end

        --// Pill shaped bar and fill, squaring off with everything else at radius 0
        table.insert(
            Library.PillCorners,
            New("UICorner", {
                CornerRadius = Library.CornerRadius > 0 and UDim.new(1, 0) or UDim.new(0, 0),
                Parent = Bar,
            })
        )

        table.insert(
            Library.PillCorners,
            New("UICorner", {
                CornerRadius = Library.CornerRadius > 0 and UDim.new(1, 0) or UDim.new(0, 0),
                Parent = Fill,
            })
        )

        --// Grows the ball while hovered or dragged, per the design note. The fill
        --// ends at the ball's centre, so it has to travel with it.
        local function SetBallActive(Active: boolean)
            if not Ball or BallActive == Active or Slider.Disabled then
                return
            end

            BallActive = Active

            local Diameter = Active and SLIDER_BALL_SIZE_ACTIVE or SLIDER_BALL_SIZE
            local Size = UDim2.fromOffset(Diameter, Diameter)

            local X = (Slider.Value - Slider.Min) / (Slider.Max - Slider.Min)
            local Edge = UDim.new(X, (0.5 - X) * Diameter)
            local Position = UDim2.new(Edge.Scale, Edge.Offset, 0.5, 0)

            TweenService:Create(Ball, SLIDER_BALL_TWEEN, {
                Size = Size,
                Position = Position,
            }):Play()
            TweenService:Create(BallShadow, SLIDER_BALL_TWEEN, {
                Size = Size,
                Position = Position + UDim2.fromOffset(0, 1),
            }):Play()
            TweenService:Create(Fill, SLIDER_BALL_TWEEN, {
                Size = UDim2.new(Edge.Scale, Edge.Offset, 1, 0),
            }):Play()
        end

        function Slider:UpdateColors()
            if Library.Unloaded then
                return
            end

            if SliderLabel then
                SliderLabel.TextTransparency = Slider.Disabled and 0.8 or 0
            end
            DisplayLabel.TextTransparency = Slider.Disabled and 0.8 or 0

            if Info.AllowRightClickInput then
                InputTextBox.TextTransparency = Slider.Disabled and 0.8 or 0
            end

            Fill.BackgroundColor3 = Slider.Disabled and Library.Scheme.OutlineColor or Library.Scheme.AccentColor
            Library.Registry[Fill].BackgroundColor3 = Slider.Disabled and "OutlineColor" or "AccentColor"
        end

        function Slider:Display()
            if Library.Unloaded then
                return
            end

            local CustomDisplayText = nil
            if Info.FormatDisplayValue then
                CustomDisplayText = Info.FormatDisplayValue(Slider, Slider.Value)
            end

            if CustomDisplayText then
                DisplayLabel.Text = tostring(CustomDisplayText)
            else
                if Info.Compact then
                    DisplayLabel.Text =
                        string.format("%s: %s%s%s", Slider.Text, Slider.Prefix, Slider.Value, Slider.Suffix)
                elseif Info.HideMax then
                    DisplayLabel.Text = string.format("%s%s%s", Slider.Prefix, Slider.Value, Slider.Suffix)
                else
                    DisplayLabel.Text = string.format(
                        "%s%s%s/%s%s%s",
                        Slider.Prefix,
                        Slider.Value,
                        Slider.Suffix,
                        Slider.Prefix,
                        Slider.Max,
                        Slider.Suffix
                    )
                end
            end

            local X = (Slider.Value - Slider.Min) / (Slider.Max - Slider.Min)

            if not Ball then
                Fill.Size = UDim2.fromScale(X, 1)
                return
            end

            --// Nudged inward at the ends so the ball never hangs off the bar
            local Size = BallActive and SLIDER_BALL_SIZE_ACTIVE or SLIDER_BALL_SIZE
            local Edge = UDim.new(X, (0.5 - X) * Size)

            --// The fill runs to the middle of the ball rather than to the raw
            --// value, so the ball always covers its rounded cap. Ending them at
            --// different places leaves a notch between the two at low values.
            Fill.Size = UDim2.new(Edge.Scale, Edge.Offset, 1, 0)

            local Position = UDim2.new(Edge.Scale, Edge.Offset, 0.5, 0)
            Ball.Position = Position
            BallShadow.Position = Position + UDim2.fromOffset(0, 1)
        end

        function Slider:OnChanged(Func)
            Slider.Changed = Func
        end

        function Slider:SetMax(Value)
            assert(Value > Slider.Min, "Max value cannot be less than the current min value.")

            Slider:SetValue(math.clamp(Slider.Value, Slider.Min, Value))
            Slider.Max = Value
            Slider:Display()
        end

        function Slider:SetMin(Value)
            assert(Value < Slider.Max, "Min value cannot be greater than the current max value.")

            Slider:SetValue(math.clamp(Slider.Value, Value, Slider.Max))
            Slider.Min = Value
            Slider:Display()
        end

        function Slider:RunChanged()
            if Slider.Disabled then
                return
            end

            Library:SafeCallback(Slider.Callback, Slider.Value)
            Library:SafeCallback(Slider.Changed, Slider.Value)
        end

        function Slider:SetValue(Str)
            if Slider.Disabled then
                return
            end

            local Num = tonumber(Str)
            if not Num or Num == Slider.Value then
                return
            end

            Num = math.clamp(Num, Slider.Min, Slider.Max)

            Slider.Value = Num
            Slider:Display()

            Slider:RunChanged()
        end

        function Slider:SetDisabled(Disabled: boolean)
            Slider.Disabled = Disabled

            if Slider.TooltipTable then
                Slider.TooltipTable.Disabled = Slider.Disabled
            end

            Bar.Active = not Slider.Disabled
            Slider:UpdateColors()
        end

        function Slider:SetVisible(Visible: boolean)
            Slider.Visible = Visible

            Holder.Visible = Slider.Visible
            Groupbox:Resize()
        end

        function Slider:SetText(Text: string)
            Slider.Text = Text
            if SliderLabel then
                SliderLabel.Text = Text
                return
            end
            Slider:Display()
        end

        function Slider:SetPrefix(Prefix: string)
            Slider.Prefix = Prefix
            Slider:Display()
        end

        function Slider:SetSuffix(Suffix: string)
            Slider.Suffix = Suffix
            Slider:Display()
        end

        if Info.AllowRightClickInput then
            local LastValidText = ""
            table.insert(Slider.Connections, InputTextBox:GetPropertyChangedSignal("Text"):Connect(function()
                local Text = InputTextBox.Text
                local AsNum = tonumber(Text)

                if #tostring(Text) > 0 and not AsNum and Text ~= "-" then
                    InputTextBox.Text = LastValidText
                else
                    if Slider.Rounding == 0 and Text:find("%.") then
                        InputTextBox.Text = LastValidText
                        return
                    end

                    local DecimalPos = Text:find("%.")
                    if DecimalPos and Slider.Rounding > 0 then
                        local Decimals = #Text - DecimalPos
                        if Decimals > Slider.Rounding then
                            InputTextBox.Text = LastValidText
                            return
                        end
                    end

                    LastValidText = Text

                    if AsNum then
                        if AsNum > Slider.Max then
                            InputTextBox.Text = tostring(Slider.Max)
                        elseif AsNum < Slider.Min then
                            InputTextBox.Text = tostring(Slider.Min)
                        end
                    end
                end
            end))

            table.insert(Slider.Connections, InputTextBox.FocusLost:Connect(function()
                InputTextBox.Visible = false
                DisplayLabel.Visible = true

                local Num = tonumber(InputTextBox.Text)
                if not Num then
                    return
                end

                Num = Round(Num, Slider.Rounding)
                Slider:SetValue(Num)
            end))

            table.insert(Slider.Connections, InputTextBox.Focused:Connect(function()
                if Slider.Disabled then
                    return
                end

                Library.Registry[InputTextBoxStroke].Color = "AccentColor"
                TweenService:Create(InputTextBoxStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(Slider.Connections, InputTextBox.FocusLost:Connect(function()
                if Slider.Disabled then
                    return
                end

                Library.Registry[InputTextBoxStroke].Color = "DarkColor"
                TweenService:Create(InputTextBoxStroke, Library.TweenInfo, {
                    Color = Library.Scheme.DarkColor,
                }):Play()
            end))
        end

        local LastTap = 0
        table.insert(Slider.Connections, Bar.InputBegan:Connect(function(Input: InputObject)
            local ValidInput = IsClickInput(Input) or Input.UserInputType == Enum.UserInputType.MouseButton2
            if not ValidInput or Slider.Disabled then
                return
            end

            if Info.AllowRightClickInput then
                local IsRightClick = Input.UserInputType == Enum.UserInputType.MouseButton2
                local IsDoubleTap = false

                if Library.IsMobile and Input.UserInputType == Enum.UserInputType.Touch then
                    if tick() - LastTap < 0.3 then
                        IsDoubleTap = true
                    end

                    LastTap = tick()
                end

                if IsRightClick or IsDoubleTap then
                    InputTextBox.Text = tostring(Slider.Value)
                    InputTextBox.Visible = true
                    DisplayLabel.Visible = false

                    task.spawn(InputTextBox.CaptureFocus, InputTextBox)
                    return
                end
            end

            if not IsClickInput(Input) then
                return
            end

            for _, Side in Library:GetActiveSides() do
                Side.ScrollingEnabled = false
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = false
            end

            SetBallActive(true)

            while IsDragInput(Input) and not Slider.Destroyed do
                local Location = Mouse.X
                local Scale = math.clamp((Location - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X, 0, 1)

                local OldValue = Slider.Value
                Slider.Value = Round(Slider.Min + ((Slider.Max - Slider.Min) * Scale), Slider.Rounding)

                Slider:Display()
                if Slider.Value ~= OldValue then
                    Slider:RunChanged()
                end

                RunService.RenderStepped:Wait()
            end

            for _, Side in Library:GetActiveSides() do
                Side.ScrollingEnabled = true
            end

            if Library.ActiveLoading and Library.ActiveLoading.Sidebar then
                Library.ActiveLoading.Sidebar.Container.ScrollingEnabled = true
            end

            --// Stay grown if the cursor is still over the bar after the drag
            SetBallActive(Library:MouseIsOverFrame(Bar, Mouse))
        end))

        if Ball then
            table.insert(
                Slider.Connections,
                Bar.MouseEnter:Connect(function()
                    SetBallActive(true)
                end)
            )
            table.insert(
                Slider.Connections,
                Bar.MouseLeave:Connect(function()
                    --// A drag that left the bar keeps it grown until the mouse is up
                    if UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                        return
                    end

                    SetBallActive(false)
                end)
            )
        end

        if typeof(Slider.Tooltip) == "string" or typeof(Slider.DisabledTooltip) == "string" then
            Slider.TooltipTable = Library:AddTooltip(Slider.Tooltip, Slider.DisabledTooltip, Bar)
            Slider.TooltipTable.Disabled = Slider.Disabled
        end

        Slider:UpdateColors()
        Slider:Display()
        Groupbox:Resize()

        Slider.Holder = Holder
        table.insert(Groupbox.Elements, Slider)

        Slider.Default = Slider.Value

        Options[Idx] = Slider

        function Slider:Destroy()
            Slider.Destroyed = true

            if Slider.Connections then
                for _, Connection in Slider.Connections do
                    Connection:Disconnect()
                end
            end

            if Slider.TooltipTable then
                Slider.TooltipTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Slider)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Slider
    end


local PLAYER_THUMBNAIL_TYPES = {
    headshot = "AvatarHeadShot",
    head = "AvatarHeadShot",
    bust = "AvatarBust",
    avatar = "AvatarThumbnail",
    body = "AvatarThumbnail",
    full = "AvatarThumbnail",
}

local PLAYER_CARD_LINE_HEIGHT = 15
local PLAYER_CARD_LINE_PADDING = 2
local PLAYER_CARD_DIVIDER_HEIGHT = 7

local function IsDescriptionDivider(Entry: any): boolean
    if typeof(Entry) == "table" then
        return Entry.Divider == true or Entry.Type == "Divider"
    end

    return typeof(Entry) == "string" and string.match(Entry, "^%s*%-%-%-+%s*$") ~= nil
end

local function GetDescriptionText(Entry: any): string
    if typeof(Entry) == "table" then
        return tostring(Entry.Text or "")
    end

    return tostring(Entry)
end

local function StripRichText(Text: string): string
    return (string.gsub(Text or "", "<[^<>]->", ""))
end

local function ResolvePlayerUserId(Player: any, UserId: number?): number
    if typeof(UserId) == "number" and UserId > 0 then
        return UserId
    end

    if typeof(Player) == "Instance" and Player:IsA("Player") then
        return Player.UserId
    end

    if typeof(Player) == "string" then
        local Found = Players:FindFirstChild(Player)
        if Found and Found:IsA("Player") then
            return Found.UserId
        end
    end

    return LocalPlayer.UserId
end

local function ResolvePlayerName(Player: any, UserId: number): string
    if typeof(Player) == "Instance" and Player:IsA("Player") then
        return Player.DisplayName
    end

    local Found = Players:GetPlayerByUserId(UserId)
    if Found then
        return Found.DisplayName
    end

    if typeof(Player) == "string" then
        return Player
    end

    return tostring(UserId)
end

local function GetPlayerThumbnail(UserId: number, ThumbnailType: string?, Compact: boolean): string
    local Type = PLAYER_THUMBNAIL_TYPES[string.lower(ThumbnailType or "")]
        or (Compact and "AvatarBust" or "AvatarHeadShot")
    local Size = Type == "AvatarThumbnail" and 420 or 150

    return string.format("rbxthumb://type=%s&id=%s&w=%d&h=%d", Type, tostring(UserId), Size, Size)
end

local function CreatePlayerCard(Info, Parent: Instance, IsCompact: boolean, Inset: { X: number, Width: number }, OnResize: () -> ())
    local PlayerInfo = {
        Connections = {},
        Destroyed = false,

        Style = IsCompact and "Compact" or "Full",
        Player = Info.Player,
        UserId = Info.UserId,
        Title = Info.Title,
        Description = Info.Description,
        Thumbnail = Info.Thumbnail,
        ThumbnailType = Info.ThumbnailType,
        Height = Info.Height or (IsCompact and 190 or 84),

        Visible = Info.Visible,
        Type = "PlayerInfo",
    }

    local ResolvedUserId = ResolvePlayerUserId(PlayerInfo.Player, PlayerInfo.UserId)
    local ResolvedName = ResolvePlayerName(PlayerInfo.Player, ResolvedUserId)

    local function GetDescriptionLines(): { string }
        local Description = PlayerInfo.Description

        if typeof(Description) == "table" then
            return Description
        elseif typeof(Description) == "string" and Description ~= "" then
            return { Description }
        end

        return {}
    end

    function PlayerInfo:GetTotalHeight(): number
        if IsCompact then
            return PlayerInfo.Height
        end

        local DescriptionHeight = 0
        for Index, Entry in GetDescriptionLines() do
            DescriptionHeight += IsDescriptionDivider(Entry) and PLAYER_CARD_DIVIDER_HEIGHT or PLAYER_CARD_LINE_HEIGHT
            if Index > 1 then
                DescriptionHeight += PLAYER_CARD_LINE_PADDING
            end
        end

        return math.max(PlayerInfo.Height, 42 + DescriptionHeight)
    end

    local Holder = New("Frame", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(Inset.X, 0),
        Size = UDim2.new(1, Inset.Width, 0, PlayerInfo:GetTotalHeight()),
        Visible = PlayerInfo.Visible,
        Parent = Parent,
    })

    local function RefreshHeight()
        Holder.Size = UDim2.new(1, Inset.Width, 0, PlayerInfo:GetTotalHeight())
        OnResize()
    end

    local function GetTitleText(): string
        if PlayerInfo.Title ~= "" then
            return PlayerInfo.Title
        end

        return string.format("Hello, %s", ResolvedName)
    end

    local AvatarImage
    local TitleLabel
    local DescriptionHolder
    local DescriptionElements = {}
    local Body

    local function UpdateThumbnail()
        if not AvatarImage then
            return
        end

        if PlayerInfo.Thumbnail and PlayerInfo.Thumbnail ~= "" then
            local Icon = Library:GetCustomIcon(PlayerInfo.Thumbnail)

            if Icon then
                AvatarImage.Image = Icon.Url
                AvatarImage.ImageRectOffset = Icon.ImageRectOffset
                AvatarImage.ImageRectSize = Icon.ImageRectSize
                return
            end
        end

        AvatarImage.Image = GetPlayerThumbnail(ResolvedUserId, PlayerInfo.ThumbnailType, IsCompact)
        AvatarImage.ImageRectOffset = Vector2.zero
        AvatarImage.ImageRectSize = Vector2.zero
    end

    local function UpdateText()
        local TitleText = GetTitleText()

        if TitleLabel then
            TitleLabel.Text = TitleText
        end

        PlayerInfo.Text = StripRichText(TitleText)

        if not DescriptionHolder then
            return
        end

        local Lines = GetDescriptionLines()

        for Index = #DescriptionElements, 1, -1 do
            table.remove(DescriptionElements, Index):Destroy()
        end

        for Index, Entry in Lines do
            if IsDescriptionDivider(Entry) then
                local DividerHolder = New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = Index,
                    Size = UDim2.new(1, 0, 0, PLAYER_CARD_DIVIDER_HEIGHT),
                    Parent = DescriptionHolder,
                })

                New("Frame", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = "OutlineColor",
                    Position = UDim2.fromScale(0, 0.5),
                    Size = UDim2.new(1, 0, 0, 1),
                    Parent = DividerHolder,
                })

                table.insert(DescriptionElements, DividerHolder)
            else
                local Text = GetDescriptionText(Entry)

                local Label = New("TextLabel", {
                    BackgroundTransparency = 1,
                    LayoutOrder = Index,
                    Size = UDim2.new(1, 0, 0, PLAYER_CARD_LINE_HEIGHT),
                    Text = Text,
                    TextSize = 13,
                    TextTransparency = 0.25,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = DescriptionHolder,
                })

                table.insert(DescriptionElements, Label)
                PlayerInfo.Text = PlayerInfo.Text .. " " .. StripRichText(Text)
            end
        end

        RefreshHeight()
    end

    if IsCompact then
        Body = New("Frame", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.new(1, 0, 0, PlayerInfo.Height),
            Parent = Holder,
        })
        table.insert(Library.Corners, New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = Body,
        }))
        Library:AddOutline(Body)

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 6),
            Parent = Body,
        })

        AvatarImage = New("ImageLabel", {
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Size = UDim2.fromScale(1, 1),
            Parent = Body,
        })
    else
        local Box = New("Frame", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })
        table.insert(Library.Corners, New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Box,
        }))
        Library:AddOutline(Box)

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 10),
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 10),
            PaddingTop = UDim.new(0, 10),
            Parent = Box,
        })

        local AvatarSize = PlayerInfo.Height - 20

        local AvatarHolder = New("Frame", {
            BackgroundColor3 = "BackgroundColor",
            Size = UDim2.fromOffset(AvatarSize, AvatarSize),
            Parent = Box,
        })
        --// Circular avatar with accent-colored ring (Corvus-style)
        table.insert(Library.Corners, New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = AvatarHolder,
        }))
        local AvatarRing = New("UIStroke", {
            Color = "AccentColor",
            Thickness = 2,
            Transparency = 0,
            ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
            Parent = AvatarHolder,
        })
        Library:AddToRegistry(AvatarRing, { Color = "AccentColor" })

        AvatarImage = New("ImageLabel", {
            BackgroundTransparency = 1,
            ScaleType = Enum.ScaleType.Fit,
            Size = UDim2.fromScale(1, 1),
            Parent = AvatarHolder,
        })

        local TextHolder = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(AvatarSize + 12, 0),
            Size = UDim2.new(1, -(AvatarSize + 12), 1, 0),
            Parent = Box,
        })

        TitleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            TextSize = 15,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = TextHolder,
        })

        DescriptionHolder = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 22),
            Size = UDim2.new(1, 0, 1, -22),
            Parent = TextHolder,
        })

        New("UIListLayout", {
            Padding = UDim.new(0, PLAYER_CARD_LINE_PADDING),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = DescriptionHolder,
        })
    end

    UpdateThumbnail()
    UpdateText()

    function PlayerInfo:SetTitle(Title: string)
        PlayerInfo.Title = Title or ""
        UpdateText()
    end

    function PlayerInfo:SetDescription(Description: string | { string })
        PlayerInfo.Description = Description or ""
        UpdateText()
    end

    function PlayerInfo:SetPlayer(Player: Player | string)
        PlayerInfo.Player = Player
        PlayerInfo.UserId = nil

        ResolvedUserId = ResolvePlayerUserId(Player, nil)
        ResolvedName = ResolvePlayerName(Player, ResolvedUserId)

        UpdateThumbnail()
        UpdateText()
    end

    function PlayerInfo:SetUserId(UserId: number)
        PlayerInfo.UserId = UserId
        PlayerInfo.Player = nil

        ResolvedUserId = ResolvePlayerUserId(nil, UserId)
        ResolvedName = ResolvePlayerName(nil, ResolvedUserId)

        UpdateThumbnail()
        UpdateText()
    end

    function PlayerInfo:SetThumbnail(Thumbnail: string?)
        PlayerInfo.Thumbnail = Thumbnail
        UpdateThumbnail()
    end

    function PlayerInfo:SetHeight(Height: number)
        assert(Height > 0, "Height must be greater than 0.")

        PlayerInfo.Height = Height

        if Body then
            Body.Size = UDim2.new(1, 0, 0, Height)
        end

        RefreshHeight()
    end

    function PlayerInfo:SetVisible(Visible: boolean)
        PlayerInfo.Visible = Visible

        Holder.Visible = Visible
        OnResize()
    end

    PlayerInfo.Holder = Holder
    return PlayerInfo
end

local PLAYER_CARD_NO_INSET = { X = 0, Width = 0 }
local PLAYER_CARD_BANNER_INSET = { X = 2, Width = -5 }

    --// Ported from white558_Library.lua: AddDropdown overhaul (Searchable/FormatListValue/SelectAll/Expandable) + AddPriorityDropdown \--
    function Funcs:AddDropdown(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Dropdown)

        local Groupbox = self
        local Container = Groupbox.Container

        if Info.SpecialType == "Player" then
            Info.Values = GetPlayers(Info.ExcludeLocalPlayer)
            Info.AllowNull = true
        elseif Info.SpecialType == "Team" then
            Info.Values = GetTeams()
            Info.AllowNull = true
        end

        local Dropdown = {
            Connections = {},
            Destroyed = false,

            Text = typeof(Info.Text) == "string" and Info.Text or nil,

            Value = Info.Multi and {} or nil,
            Values = Info.Values,
            DisabledValues = Info.DisabledValues,
            ValueImages = Info.ValueImages,

            Multi = Info.Multi,
            DragSelect = Info.Multi and not Library.IsMobile and Info.DragSelect == true,

            --// Kept on the table so search can read values the way the user sees them
            FormatListValue = Info.FormatListValue,
            FormatDisplayValue = Info.FormatDisplayValue,

            SpecialType = Info.SpecialType,
            ExcludeLocalPlayer = Info.ExcludeLocalPlayer,
            EnablePlayerImages = Info.EnablePlayerImages,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "Dropdown",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Dropdown.Text and 39 or 21),
            Visible = Dropdown.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Dropdown.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not not Info.Text,
            ZIndex = 3,
            Parent = Holder,
        })

        local DisplayContainer = New("TextButton", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = "",
            TextTransparency = 1,
            ZIndex = 2,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 4),
            Parent = DisplayContainer,
        })

        local DisplayStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = DisplayContainer,
        })

        local DropdownCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = DisplayContainer,
        }); table.insert(Library.SpecificCorners, DropdownCorner)

        local DisplayImage = New("ImageLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(-4, 3),
            Size = UDim2.fromOffset(16, 16),
            Image = "",
            ImageTransparency = 1,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local DisplayButton = New("TextButton", {
            Active = not Dropdown.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Text = "---",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local ArrowImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(16, 16),
            Parent = DisplayContainer,
        })
        if ArrowIcon then
            Library:ApplyLucideIcon(ArrowImage, ArrowIcon)
        end

        --// Opens every value in a panel over the window
        local ExpandButton
        local ExpandIconImage
        if Info.Expandable ~= false then
            local ExpandIcon = Library:GetIcon("maximize-2")

            ExpandButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -18, 0.5, 0),
                Size = UDim2.fromOffset(16, 16),
                Text = "",
                ZIndex = 3,
                Parent = DisplayContainer,
            })
            ExpandIconImage = New("ImageLabel", {
                Image = ExpandIcon and ExpandIcon.Url or "",
                ImageColor3 = "FontColor",
                ImageRectOffset = ExpandIcon and ExpandIcon.ImageRectOffset or Vector2.zero,
                ImageRectSize = ExpandIcon and ExpandIcon.ImageRectSize or Vector2.zero,
                ImageTransparency = 0.5,
                ScaleType = Enum.ScaleType.Fit,
                Size = UDim2.fromScale(1, 1),
                ZIndex = 3,
                Parent = ExpandButton,
            })

            ExpandButton.MouseEnter:Connect(function()
                if Dropdown.Disabled then
                    return
                end

                TweenService:Create(ExpandIconImage, Library.TweenInfo, { ImageTransparency = 0 }):Play()
            end)
            ExpandButton.MouseLeave:Connect(function()
                if Dropdown.Disabled then
                    return
                end

                TweenService:Create(ExpandIconImage, Library.TweenInfo, { ImageTransparency = 0.5 }):Play()
            end)

            Library:AddTooltip("Expand", nil, ExpandButton)
        end

        local SearchBox
        if Info.Searchable then
            SearchBox = New("TextBox", {
                BackgroundTransparency = 1,
                PlaceholderText = "Search...",
                Position = UDim2.fromOffset(-8, 0),
                Size = UDim2.new(1, ExpandButton and -34 or -12, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                Parent = DisplayButton,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                Parent = SearchBox,
            })

            table.insert(Dropdown.Connections, SearchBox.Focused:Connect(function()
                Library.Registry[DisplayStroke].Color = "AccentColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(Dropdown.Connections, SearchBox.FocusLost:Connect(function()
                Library.Registry[DisplayStroke].Color = "OutlineColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        local GetValueImage = function(Value, RawValue)
            if not Value then
                return nil
            end

            local ValueImage = nil
            if Dropdown.SpecialType == "Player" and Dropdown.EnablePlayerImages == true then
                local PlayerValue = Value
                if typeof(PlayerValue) ~= "Instance" and RawValue ~= nil then
                    PlayerValue = RawValue
                end

                if typeof(PlayerValue) == "Instance" and PlayerValue:IsA("Player") then
                    ValueImage = { Url = string.format("rbxthumb://type=AvatarHeadShot&id=%s&w=48&h=48", tostring(PlayerValue.UserId)) }
                end
            end

            if Dropdown.ValueImages then
                local IconRef = Dropdown.ValueImages[Value]
                if IconRef == nil and RawValue ~= nil then
                    IconRef = Dropdown.ValueImages[RawValue]
                end

                if IconRef then
                    ValueImage = Library:GetCustomIcon(IconRef)
                end
            end

            return ValueImage
        end

        local MenuTable
        MenuTable = Library:AddContextMenu(
            DisplayContainer,
            function()
                return UDim2.fromOffset((DisplayContainer.AbsoluteSize.X / Library.DPIScale), 0)
            end,
            function()
                return { 0.5, DisplayContainer.AbsoluteSize.Y + 1.5 }
            end,
            2,
            function(Active: boolean)
                DisplayButton.TextTransparency = (Active and SearchBox) and 1 or 0

                ArrowImage.ImageTransparency = Active and 0 or 0.5
                ArrowImage.Rotation = Active and 180 or 0

                if SearchBox then
                    SearchBox.Text = ""
                    SearchBox.Visible = Active
                end

                local Half = UDim.new(0, Library.CornerRadius / 2)
                local Zero = UDim.new(0, 0)

                DropdownCorner.TopLeftRadius = Half
                DropdownCorner.TopRightRadius = Half
                DropdownCorner.BottomRightRadius = Active and Zero or Half
                DropdownCorner.BottomLeftRadius = Active and Zero or Half

                local MenuCorner = MenuTable and MenuTable.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Zero
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end
            end,
            false,
            "bottom",
            "Dropdown"
        )
        Dropdown.Menu = MenuTable

        local ItemHeight = 21
        local PoolSize = math.max(1, Info.MaxVisibleDropdownItems + 2)
        local Pool = {}
        local FilteredEntries = {}

        --// Select All / Deselect All + expanded panel state (fork additions layered
        --// on top of upstream's pooled inline list)
        local UseSelectAll = Info.Multi and Info.SelectAllButtons ~= false
        --// Space reserved at the top of the virtualized canvas for the inline
        --// Select All / Deselect All row (scrolls with the values, like upstream)
        local HeaderOffset = UseSelectAll and ItemHeight or 0
        local ExpandedButtons = {}
        local RebuildExpandedList

        local function IsValueSelected(Value)
            if Info.Multi then
                return Dropdown.Value[Value] == true
            end

            return Dropdown.Value == Value
        end

        --// Repaint both views: upstream's pooled inline rows and our expanded panel
        local function RefreshButtons()
            for _, Row in Pool do
                Row:UpdateButton()
            end
            for _, Table in ExpandedButtons do
                Table:UpdateButton()
            end
        end

        --// Shared by the inline list and the expanded panel
        local function ToggleValue(Value)
            local Try = not IsValueSelected(Value)

            --// Refuse to clear the last value unless null is allowed
            if not (Dropdown:GetActiveValues(true) == 1 and not Try and not Info.AllowNull) then
                if Info.Multi then
                    Dropdown.Value[Value] = Try and true or nil
                else
                    Dropdown.Value = Try and Value or nil
                end
            end

            RefreshButtons()
            Dropdown:Display()

            Library:UpdateDependencyBoxes()
            Dropdown:RunChanged()
        end

        --// Every value the user could click right now, search filter included
        local function GetSelectableValues(Search)
            local Table = {}

            for _, Value in Dropdown.Values do
                if table.find(Dropdown.DisabledValues, Value) then
                    continue
                end

                if Search and Search ~= "" then
                    local FormattedValue = tostring(Info.FormatListValue and Info.FormatListValue(Value) or Value)
                    if not TryFuzzyMatch(FormattedValue, Search:lower()) then
                        continue
                    end
                end

                table.insert(Table, Value)
            end

            return Table
        end

        local function ApplyBulkSelection(State, Search)
            if not Info.Multi then
                return
            end

            local Values = GetSelectableValues(Search)
            if #Values == 0 then
                return
            end

            for _, Value in Values do
                Dropdown.Value[Value] = State or nil
            end

            --// Something has to stay picked when null is not allowed
            if not State and not Info.AllowNull and Dropdown:GetActiveValues(true) == 0 then
                Dropdown.Value[Values[1]] = true
            end

            RefreshButtons()
            Dropdown:Display()

            Library:UpdateDependencyBoxes()
            Dropdown:RunChanged()
        end

        function Dropdown:SelectAll(Search)
            ApplyBulkSelection(true, Search)
        end

        function Dropdown:DeselectAll(Search)
            ApplyBulkSelection(false, Search)
        end

        function Dropdown:RecalculateListSize(Count)
            local ItemCount = Count or #FilteredEntries
            local Y = math.clamp(ItemCount * ItemHeight + HeaderOffset, 0, Info.MaxVisibleDropdownItems * ItemHeight + HeaderOffset)

            MenuTable.Menu.CanvasSize = UDim2.fromOffset(0, ItemCount * ItemHeight + HeaderOffset)

            MenuTable:SetSize(function()
                return UDim2.fromOffset((DisplayContainer.AbsoluteSize.X / Library.DPIScale), Y)
            end)
        end

        function Dropdown:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Dropdown.Disabled and 0.8 or 0
            DisplayButton.TextTransparency = Dropdown.Disabled and 0.8 or 0
            DisplayImage.ImageTransparency = Dropdown.Disabled and 0.8 or 0
            ArrowImage.ImageTransparency = Dropdown.Disabled and 0.8 or MenuTable.Active and 0 or 0.5

            if ExpandIconImage then
                ExpandIconImage.ImageTransparency = Dropdown.Disabled and 0.8 or 0.5
            end
        end

        function Dropdown:Display()
            if Library.Unloaded then
                return
            end

            local Str = ""
            local ValueImage = nil
            local IsDictionary = not IsSequentialArray(Dropdown.Values)

            if Info.Multi then
                for Key, RawValue in Dropdown.Values do
                    local Value = IsDictionary and Key or RawValue

                    if Dropdown.Value[Value] then
                        if not ValueImage then
                            ValueImage = GetValueImage(Value, RawValue)
                        end

                        Str = Str
                            .. (Info.FormatDisplayValue and tostring(Info.FormatDisplayValue(RawValue)) or tostring(RawValue))
                            .. ", "
                    end
                end

                Str = Str:sub(1, #Str - 2)
            else
                local DisplayValue = Dropdown.Value
                if IsDictionary and Dropdown.Value ~= nil then
                    DisplayValue = Dropdown.Values[Dropdown.Value]
                end

                ValueImage = GetValueImage(Dropdown.Value, DisplayValue)
                Str = DisplayValue and tostring(DisplayValue) or ""

                if Str ~= "" and Info.FormatDisplayValue then
                    Str = tostring(Info.FormatDisplayValue(Str))
                end
            end

            if #Str > 25 then
                Str = Str:sub(1, 22) .. "..."
            end

            DisplayButton.Text = (Str == "" and "---" or Str)

            if ValueImage then
                Library:ApplyLucideIcon(DisplayImage, ValueImage)
                DisplayImage.ImageTransparency = 0
            else
                DisplayImage.Image = ""
                DisplayImage.ImageTransparency = 1
            end

            DisplayButton.Size = ValueImage and UDim2.new(1, -8, 0, 21) or UDim2.new(1, 0, 0, 21)
            DisplayButton.Position = ValueImage and UDim2.fromOffset(14, 0) or UDim2.fromOffset(0, 0)
        end

        function Dropdown:OnChanged(Func)
            Dropdown.Changed = Func
        end

        function Dropdown:GetActiveValues(ReturnCount)
            local Table = {}

            if Info.Multi then
                for Value, _ in Dropdown.Value do
                    table.insert(Table, Value)
                end
            else
                if Dropdown.Value then
                    table.insert(Table, Dropdown.Value)
                end
            end

            return ReturnCount == true and GetTableSize(Table) or Table
        end

        local DragSelecting = false
        local DragStartIndex = nil
        local DragPrevMin = nil
        local DragPrevMax = nil
        local DragLastIndex = nil
        local DragInitialValues = {}
        local DragInputEndedConn = nil
        local DragInputChangedConn = nil

        local function RecomputeFilteredEntries()
            local Values = Dropdown.Values
            local DisabledValues = Dropdown.DisabledValues
            local IsDictionary = not IsSequentialArray(Values)

            --// Fuzzy-match dropdown values the same way the sidebar search
            --// does, so e.g. "clr" can find "Clear Inventory" in a list \\--
            local SearchQuery = SearchBox and NormalizeSearch(SearchBox.Text:lower()) or ""
            local IsSearching = SearchQuery ~= ""

            local EnabledList, DisabledList = {}, {}
            local Pending = {}

            for Key, RawValue in Values do
                local Value = IsDictionary and Key or RawValue

                local FormattedValue = tostring(Info.FormatListValue and Info.FormatListValue(RawValue) or RawValue)

                local MatchScore = 0
                if IsSearching then
                    local Matched, Score = FuzzyScore(FormattedValue:lower(), SearchQuery)
                    if not Matched then
                        continue
                    end
                    MatchScore = Score
                end

                local IsDisabled = table.find(DisabledValues, Value) ~= nil
                    or (RawValue ~= nil and RawValue ~= Value and table.find(DisabledValues, RawValue) ~= nil)

                local Entry = {
                    Value = Value,
                    RawValue = RawValue,
                    FormattedValue = FormattedValue,
                    IsDisabled = IsDisabled,
                    ValueImage = GetValueImage(Value, RawValue),
                    SortKey = Key,
                    MatchScore = MatchScore,
                    Order = #Pending + 1,
                }

                table.insert(Pending, Entry)
            end

            if IsSearching then
                --// Best matches first; ties fall back to original order \\--
                table.sort(Pending, function(A, B)
                    if A.MatchScore ~= B.MatchScore then
                        return A.MatchScore > B.MatchScore
                    end
                    return A.Order < B.Order
                end)
            elseif not IsDictionary then
                table.sort(Pending, function(A, B)
                    return A.SortKey < B.SortKey
                end)
            end

            for _, Entry in Pending do
                if Entry.IsDisabled then
                    table.insert(DisabledList, Entry)
                else
                    table.insert(EnabledList, Entry)
                end
            end

            table.clear(FilteredEntries)
            for _, Entry in EnabledList do
                table.insert(FilteredEntries, Entry)
            end
            for _, Entry in DisabledList do
                table.insert(FilteredEntries, Entry)
            end
        end

        local function GetFirstVisibleIndex()
            local Total = #FilteredEntries
            if Total <= PoolSize then
                return 1
            end

            local MaxFirst = Total - PoolSize + 1
            local ScrollY = MenuTable.Menu.CanvasPosition.Y / Library.DPIScale
            local Index = math.floor(math.max(0, ScrollY - HeaderOffset) / ItemHeight) + 1
            return math.clamp(Index, 1, MaxFirst)
        end

        function Dropdown:RefreshPool()
            local Total = #FilteredEntries
            local First = GetFirstVisibleIndex()

            for SlotIndex, Row in Pool do
                local DataIndex = First + SlotIndex - 1
                local Entry = FilteredEntries[DataIndex]

                Row.Entry = Entry
                Row.Index = Entry and DataIndex or nil

                if not Entry then
                    Row.Container.Visible = false
                    continue
                end

                Row.Container.Visible = true
                Row.Container.Position = UDim2.fromOffset(0, (DataIndex - 1) * ItemHeight + HeaderOffset)

                local IsLast = DataIndex == Total
                Row.Corner.BottomRightRadius = IsLast and UDim.new(0, Library.CornerRadius / 2) or UDim.new(0, 0)
                Row.Corner.BottomLeftRadius = IsLast and UDim.new(0, Library.CornerRadius / 2) or UDim.new(0, 0)

                Row.Button.Text = Entry.FormattedValue

                if Entry.ValueImage then
                    Row.Image.Visible = true
                    Library:ApplyLucideIcon(Row.Image, Entry.ValueImage)
                    Row.Button.Size = UDim2.new(1, -18, 0, ItemHeight)
                    Row.Button.Position = UDim2.fromOffset(18, 0)
                else
                    Row.Image.Visible = false
                    Row.Button.Size = UDim2.new(1, 0, 0, ItemHeight)
                    Row.Button.Position = UDim2.fromOffset(0, 0)
                end

                Row:UpdateButton()
            end
        end

        function Dropdown:RunChanged()
            if Dropdown.Disabled then
                return
            end

            Library:SafeCallback(Dropdown.Callback, Dropdown.Value)
            Library:SafeCallback(Dropdown.Changed, Dropdown.Value)
        end

        local function StopDragSelect()
            DragSelecting = false
            DragStartIndex = nil
            DragPrevMin = nil
            DragPrevMax = nil
            DragLastIndex = nil
            table.clear(DragInitialValues)

            if DragInputEndedConn then
                DragInputEndedConn:Disconnect()
                DragInputEndedConn = nil
            end

            if DragInputChangedConn then
                DragInputChangedConn:Disconnect()
                DragInputChangedConn = nil
            end
        end

        local DragActiveCount = 0

        local function ApplyDragIndex(Index, InRange)
            local Entry = FilteredEntries[Index]
            if not Entry or Entry.IsDisabled then
                return
            end

            local Try = DragInitialValues[Entry.Value]
            if InRange then
                Try = not Try
            end

            local WantActive = Try and true or false
            local IsActive = Dropdown.Value[Entry.Value] and true or false
            if WantActive == IsActive then
                return
            end

            if not WantActive and DragActiveCount == 1 and not Info.AllowNull then
                return
            end

            Dropdown.Value[Entry.Value] = WantActive and true or nil
            DragActiveCount += WantActive and 1 or -1
        end

        local function ApplyDragRange(From, To, InRange)
            for Index = From, To do
                ApplyDragIndex(Index, InRange)
            end
        end

        local function UpdateDrag(CurrentIndex)
            if CurrentIndex == nil or CurrentIndex == DragLastIndex then
                return
            end

            DragLastIndex = CurrentIndex

            local Min = math.min(DragStartIndex, CurrentIndex)
            local Max = math.max(DragStartIndex, CurrentIndex)
            DragActiveCount = Dropdown:GetActiveValues(true)

            if DragPrevMin == nil then
                ApplyDragRange(Min, Max, true)
            else
                if DragPrevMin < Min then
                    ApplyDragRange(DragPrevMin, Min - 1, false)
                end
                if DragPrevMax > Max then
                    ApplyDragRange(Max + 1, DragPrevMax, false)
                end
                if Min < DragPrevMin then
                    ApplyDragRange(Min, DragPrevMin - 1, true)
                end
                if Max > DragPrevMax then
                    ApplyDragRange(DragPrevMax + 1, Max, true)
                end
            end

            DragPrevMin = Min
            DragPrevMax = Max

            for _, OtherRow in Pool do
                OtherRow:UpdateButton()
            end
        end

        local function CreatePoolRow()
            local Row = {
                Entry = nil,
                Index = nil
            }

            local Container = New("Frame", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                Visible = false,
                Parent = MenuTable.Menu,
            })

            local Corner = New("UICorner", {
                TopLeftRadius = UDim.new(0, 0),
                TopRightRadius = UDim.new(0, 0),
                BottomRightRadius = UDim.new(0, 0),
                BottomLeftRadius = UDim.new(0, 0),
                Parent = Container,
            }); table.insert(Library.SpecificCorners, Corner)

            local Image = New("ImageLabel", {
                BackgroundTransparency = 1,
                Image = "",
                ImageTransparency = 0.5,
                Size = UDim2.fromOffset(16, 16),
                Position = UDim2.fromOffset(4, 3),
                Visible = false,
                Parent = Container,
            })

            local Button = New("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                Text = "",
                TextSize = 14,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Container,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                Parent = Button,
            })

            Row.Container = Container
            Row.Corner = Corner
            Row.Image = Image
            Row.Button = Button

            function Row:UpdateButton()
                local Entry = Row.Entry
                if not Entry then
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                Row.Selected = Selected and true or false

                Container.BackgroundTransparency = Selected and 0 or 1
                Button.TextTransparency = Entry.IsDisabled and 0.8 or Selected and 0 or 0.5

                if Entry.ValueImage then
                    Image.ImageTransparency = Entry.IsDisabled and 0.8 or Selected and 0 or 0.5
                end
            end

            Button.MouseButton1Click:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled or DragSelecting then
                    return
                end

                local Selected
                if Info.Multi then
                    Selected = Dropdown.Value[Entry.Value]
                else
                    Selected = Dropdown.Value == Entry.Value
                end

                local Try = not Selected
                if not (Dropdown:GetActiveValues(true) == 1 and not Try and not Info.AllowNull) then
                    Selected = Try
                    if Info.Multi then
                        Dropdown.Value[Entry.Value] = Selected and true or nil
                    else
                        Dropdown.Value = Selected and Entry.Value or nil
                    end

                    for _, OtherRow in Pool do
                        OtherRow:UpdateButton()
                    end
                end

                Row:UpdateButton()
                Dropdown:Display()

                Library:UpdateDependencyBoxes()
                Dropdown:RunChanged()
            end)

            Button.MouseEnter:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled then
                    return
                end

                if Row.Selected then
                    return
                end

                TweenService:Create(Container, Library.TweenInfo, {
                    BackgroundTransparency = 0.85,
                }):Play()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.25,
                }):Play()

                if Image then
                    TweenService:Create(Image, Library.TweenInfo, {
                        ImageTransparency = 0.25,
                    }):Play()
                end
            end)

            Button.MouseLeave:Connect(function()
                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled then
                    return
                end

                if Row.Selected then
                    return
                end

                TweenService:Create(Container, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.5,
                }):Play()

                if Image then
                    TweenService:Create(Image, Library.TweenInfo, {
                        ImageTransparency = 0.5,
                    }):Play()
                end
            end)

            Button.InputBegan:Connect(function(StartInput)
                if not (Info.Multi and Dropdown.DragSelect and not Library.IsMobile) then
                    return
                end

                local Entry = Row.Entry
                if not Entry or Entry.IsDisabled then
                    return
                end

                if not IsMouseInput(StartInput) then
                    return
                end

                DragSelecting = true
                DragStartIndex = Row.Index
                table.clear(DragInitialValues)

                for _, FilteredEntry in FilteredEntries do
                    DragInitialValues[FilteredEntry.Value] = Dropdown.Value[FilteredEntry.Value]
                end

                UpdateDrag(Row.Index)

                if DragInputEndedConn then DragInputEndedConn:Disconnect() end
                if DragInputChangedConn then DragInputChangedConn:Disconnect() end

                DragInputChangedConn = Library:GiveSignal(UserInputService.InputChanged:Connect(function(ChangeInput)
                    if not IsMovementInput(ChangeInput) and ChangeInput ~= StartInput then
                        return
                    end

                    local Pos = ChangeInput.Position
                    for _, OtherRow in Pool do
                        if OtherRow.Entry and Library:MouseIsOverFrame(OtherRow.Button, Pos) then
                            UpdateDrag(OtherRow.Index)
                            break
                        end
                    end
                end))

                DragInputEndedConn = Library:GiveSignal(UserInputService.InputEnded:Connect(function(EndInput)
                    if EndInput ~= StartInput and not (IsMouseInput(EndInput) and EndInput.UserInputType == StartInput.UserInputType) then
                        return
                    end

                    Dropdown:Display()
                    Library:UpdateDependencyBoxes()
                    Dropdown:RunChanged()

                    StopDragSelect()
                end))

                table.insert(Dropdown.Connections, DragInputEndedConn)
                table.insert(Dropdown.Connections, DragInputChangedConn)
            end)

            return Row
        end

        function Dropdown:BuildDropdownList()
            StopDragSelect()

            RecomputeFilteredEntries()

            MenuTable.Menu.CanvasPosition = Vector2.new(0, 0)

            Dropdown:RefreshPool()
            Dropdown:RecalculateListSize(#FilteredEntries)
        end

        for _ = 1, PoolSize do
            table.insert(Pool, CreatePoolRow())
        end

        --// Inline "Select All" / "Deselect All" row, pinned at the top of the
        --// canvas so it scrolls with the values. Created once and reused.
        if UseSelectAll then
            local SelectAllRow = New("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 0),
                Size = UDim2.new(1, 0, 0, ItemHeight),
                Parent = MenuTable.Menu,
            })
            Library:MakeLine(SelectAllRow, {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.fromScale(0, 1),
                Size = UDim2.new(1, 0, 0, 1),
            })

            local function MakeBulkButton(Text, Offset, State)
                local Button = New("TextButton", {
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale(Offset, 0),
                    Size = UDim2.new(0.5, 0, 1, 0),
                    Text = Text,
                    TextSize = 14,
                    TextTransparency = 0.5,
                    Parent = SelectAllRow,
                })

                Button.MouseEnter:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, { TextTransparency = 0 }):Play()
                end)
                Button.MouseLeave:Connect(function()
                    TweenService:Create(Button, Library.TweenInfo, { TextTransparency = 0.5 }):Play()
                end)
                Button.MouseButton1Click:Connect(function()
                    ApplyBulkSelection(State, SearchBox and SearchBox.Text:lower() or nil)
                end)
            end

            MakeBulkButton("Select All", 0, true)
            MakeBulkButton("Deselect All", 0.5, false)
        end

        table.insert(Dropdown.Connections, MenuTable.Menu:GetPropertyChangedSignal("CanvasPosition"):Connect(function()
            Dropdown:RefreshPool()
        end))

        local function ValueExists(Val)
            if IsSequentialArray(Dropdown.Values) then
                for _, Existing in Dropdown.Values do
                    if Existing == Val then
                        return true
                    end
                end

                return false
            end

            return Dropdown.Values[Val] ~= nil
        end

        function Dropdown:SetValue(Value)
            if Info.Multi then
                if typeof(Value) == "string" then
                    Value = if Value == "" then {} else { [Value] = true }
                end

                local Table = {}

                for Val, Active in Value or {} do
                    if typeof(Active) ~= "boolean" then
                        Table[Active] = true
                    elseif Active and ValueExists(Val) then
                        Table[Val] = true
                    end
                end

                Dropdown.Value = Table
            else
                if ValueExists(Value) then
                    Dropdown.Value = Value
                elseif not Value then
                    Dropdown.Value = nil
                end
            end

            Dropdown:Display()
            for _, Row in Pool do
                Row:UpdateButton()
            end

            if not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
            end

            Dropdown:RunChanged()
        end

        function Dropdown:SetValues(Values)
            Dropdown.Values = Values

            local Changed = false
            if Info.Multi then
                for Val in Dropdown.Value do
                    if not ValueExists(Val) then
                        Dropdown.Value[Val] = nil
                        Changed = true
                    end
                end

            elseif Dropdown.Value ~= nil and not ValueExists(Dropdown.Value) then
                Dropdown.Value = nil
                Changed = true
            end

            Dropdown:BuildDropdownList()
            Dropdown:Display()

            if Changed and not Dropdown.Disabled then
                Library:UpdateDependencyBoxes()
                Dropdown:RunChanged()
            end
        end

        function Dropdown:AddValues(Values)
            if typeof(Values) ~= "table" and typeof(Values) ~= "string" then
                return
            end

            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            if IsDictionary then
                if typeof(Values) == "string" then
                    Dropdown.Values[Values] = Values

                elseif IsSequentialArray(Values) then
                    for _, Val in Values do
                        Dropdown.Values[Val] = Val
                    end

                else
                    for Key, Val in Values do
                        Dropdown.Values[Key] = Val
                    end
                end
            else
                if typeof(Values) == "table" then
                    for _, Val in Values do
                        table.insert(Dropdown.Values, Val)
                    end
                else
                    table.insert(Dropdown.Values, Values)
                end
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabledValues(DisabledValues)
            Dropdown.DisabledValues = DisabledValues
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddDisabledValues(DisabledValues)
            if typeof(DisabledValues) == "table" then
                for _, val in DisabledValues do
                    table.insert(Dropdown.DisabledValues, val)
                end
            elseif typeof(DisabledValues) == "string" then
                table.insert(Dropdown.DisabledValues, DisabledValues)
            else
                return
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end

            Dropdown.ValueImages = ValueImages
            Dropdown:BuildDropdownList()
        end

        function Dropdown:AddValueImages(ValueImages)
            if typeof(ValueImages) ~= "table" then
                return
            end

            for key, val in ValueImages do
                Dropdown.ValueImages[key] = val
            end

            Dropdown:BuildDropdownList()
        end

        function Dropdown:SetDisabled(Disabled: boolean)
            Dropdown.Disabled = Disabled

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable.Disabled = Dropdown.Disabled
            end

            MenuTable:Close()
            if Dropdown.Disabled then
                Dropdown:Collapse()
            end

            DisplayButton.Active = not Dropdown.Disabled
            Dropdown:UpdateColors()

            Library:UpdateDependencyBoxes()
        end

        function Dropdown:SetVisible(Visible: boolean)
            Dropdown.Visible = Visible

            Holder.Visible = Dropdown.Visible
            Groupbox:Resize()
        end

        function Dropdown:SetText(Text: string)
            Dropdown.Text = Text
            Holder.Size = UDim2.new(1, 0, 0, Text and 39 or 21)

            Label.Text = Text and Text or ""
            Label.Visible = not not Text
        end

        function Dropdown:SetDragSelect(Value: boolean)
            if not Info.Multi or Library.IsMobile then
                Value = false
            end

            Dropdown.DragSelect = Value == true
            Dropdown:BuildDropdownList()
        end

        --// Expanded Panel \\--
        local ExpandOverlay
        local ExpandFrame
        local ExpandScale
        local ExpandList
        local ExpandGrid
        local ExpandSearchBox
        local ExpandEmptyLabel

        local function BuildExpandedPanel()
            if ExpandOverlay then
                return
            end

            local Parent = Library.MainFrame
            if not Parent then
                return
            end

            ExpandOverlay = New("TextButton", {
                AutoButtonColor = false,
                BackgroundColor3 = "DarkColor",
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                Visible = false,
                ZIndex = 8000,
                Parent = Parent,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = ExpandOverlay,
                })
            )

            --// A TextButton so clicks on the panel do not fall through and close it
            ExpandFrame = New("TextButton", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                AutoButtonColor = false,
                BackgroundColor3 = "BackgroundColor",
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(0.7, 0, 0.72, 0),
                Text = "",
                ZIndex = 8001,
                Parent = ExpandOverlay,
            })
            Library:RegisterBackgroundTarget(ExpandFrame)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = ExpandFrame,
                })
            )
            Library:AddOutline(ExpandFrame)

            ExpandScale = New("UIScale", {
                Scale = 1,
                Parent = ExpandFrame,
            })

            --// Header \\--
            local Header = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 34),
                Parent = ExpandFrame,
            })
            Library:MakeLine(Header, {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.fromScale(0, 1),
                Size = UDim2.new(1, 0, 0, 1),
            })

            New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(12, 0),
                Size = UDim2.new(1, -56, 1, 0),
                Text = Dropdown.Text or "Select a value",
                TextSize = 15,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Header,
            })

            local CloseIcon = Library:GetIcon("x")
            local CloseButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.fromOffset(22, 22),
                Text = "",
                Parent = Header,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = CloseButton,
                })
            )
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 4),
                PaddingRight = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = CloseButton,
            })
            New("ImageLabel", {
                Image = CloseIcon and CloseIcon.Url or "",
                ImageColor3 = "FontColor",
                ImageRectOffset = CloseIcon and CloseIcon.ImageRectOffset or Vector2.zero,
                ImageRectSize = CloseIcon and CloseIcon.ImageRectSize or Vector2.zero,
                ImageTransparency = 0.4,
                ScaleType = Enum.ScaleType.Fit,
                Size = UDim2.fromScale(1, 1),
                Parent = CloseButton,
            })

            CloseButton.MouseEnter:Connect(function()
                TweenService:Create(CloseButton, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
            end)
            CloseButton.MouseLeave:Connect(function()
                TweenService:Create(CloseButton, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            end)
            CloseButton.MouseButton1Click:Connect(function()
                Dropdown:Collapse()
            end)

            --// Search \\--
            local ListTop = 34
            if Info.Searchable then
                ListTop = 34 + 38

                ExpandSearchBox = New("TextBox", {
                    BackgroundColor3 = "MainColor",
                    PlaceholderText = "Search...",
                    Position = UDim2.fromOffset(10, 42),
                    Size = UDim2.new(1, -20, 0, 26),
                    Text = "",
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = ExpandFrame,
                })
                table.insert(
                    Library.PillCorners,
                    New("UICorner", {
                        CornerRadius = Library.CornerRadius > 0 and UDim.new(1, 0) or UDim.new(0, 0),
                        Parent = ExpandSearchBox,
                    })
                )
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 32),
                    PaddingRight = UDim.new(0, 12),
                    Parent = ExpandSearchBox,
                })
                New("UIStroke", {
                    Color = "OutlineColor",
                    Parent = ExpandSearchBox,
                })

                local SearchIcon = Library:GetIcon("search")
                New("ImageLabel", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Image = SearchIcon and SearchIcon.Url or "",
                    ImageColor3 = "FontColor",
                    ImageRectOffset = SearchIcon and SearchIcon.ImageRectOffset or Vector2.zero,
                    ImageRectSize = SearchIcon and SearchIcon.ImageRectSize or Vector2.zero,
                    ImageTransparency = 0.4,
                    Position = UDim2.new(0, -22, 0.5, 0),
                    ScaleType = Enum.ScaleType.Fit,
                    Size = UDim2.fromOffset(15, 15),
                    Parent = ExpandSearchBox,
                })

                table.insert(
                    Dropdown.Connections,
                    ExpandSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
                        RebuildExpandedList()
                    end)
                )
            end

            --// Values \\--
            ExpandList = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromOffset(0, ListTop),
                ScrollBarImageColor3 = "OutlineColor",
                ScrollBarThickness = 2,
                Size = UDim2.new(1, 0, 1, -ListTop),
                Parent = ExpandFrame,
            })
            ExpandGrid = New("UIGridLayout", {
                CellPadding = UDim2.fromOffset(6, 6),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = ExpandList,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 10),
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 10),
                PaddingTop = UDim.new(0, 10),
                Parent = ExpandList,
            })

            ExpandEmptyLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, ListTop + 14),
                Size = UDim2.new(1, 0, 0, 16),
                Text = "No matching values",
                TextSize = 14,
                TextTransparency = 0.5,
                Visible = false,
                Parent = ExpandFrame,
            })

            --// Clicking anywhere off the panel dismisses it
            ExpandOverlay.MouseButton1Click:Connect(function()
                Dropdown:Collapse()
            end)
        end

        function RebuildExpandedList()
            if not ExpandList then
                return
            end

            for Button in ExpandedButtons do
                if Button and Button.Parent then
                    Button.Parent:Destroy()
                end
            end
            table.clear(ExpandedButtons)

            local Columns = math.max(1, Info.ExpandColumns or 2)
            local Search = ExpandSearchBox and ExpandSearchBox.Text:lower() or ""
            local Count = 0

            if UseSelectAll then
                local function MakeBulkItem(Text, Order, State)
                    local Item = New("Frame", {
                        BackgroundColor3 = "MainColor",
                        BackgroundTransparency = 1,
                        LayoutOrder = Order,
                        Parent = ExpandList,
                    })
                    table.insert(
                        Library.Corners,
                        New("UICorner", {
                            CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                            Parent = Item,
                        })
                    )
                    New("UIStroke", {
                        Color = "OutlineColor",
                        Transparency = 0.5,
                        Parent = Item,
                    })

                    local Button = New("TextButton", {
                        BackgroundTransparency = 1,
                        Size = UDim2.fromScale(1, 1),
                        Text = Text,
                        TextSize = 14,
                        TextTransparency = 0.4,
                        TextTruncate = Enum.TextTruncate.AtEnd,
                        Parent = Item,
                    })

                    Button.MouseEnter:Connect(function()
                        TweenService:Create(Item, Library.TweenInfo, { BackgroundTransparency = 0.5 }):Play()
                    end)
                    Button.MouseLeave:Connect(function()
                        TweenService:Create(Item, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
                    end)
                    Button.MouseButton1Click:Connect(function()
                        ApplyBulkSelection(State, Search)
                    end)

                    --// Tracked so a rebuild cleans it up like any other item
                    ExpandedButtons[Button] = { UpdateButton = function() end }
                end

                MakeBulkItem("Select All", -2, true)
                MakeBulkItem("Deselect All", -1, false)
            end

            for _, Value in Dropdown.Values do
                local FormattedValue = tostring(Info.FormatListValue and Info.FormatListValue(Value) or Value)
                if Search ~= "" and not TryFuzzyMatch(FormattedValue, Search) then
                    continue
                end

                Count += 1

                local IsDisabled = table.find(Dropdown.DisabledValues, Value)
                local ValueImage = GetValueImage(Value)
                local Table = {}

                local Item = New("Frame", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    LayoutOrder = IsDisabled and 1 or 0,
                    Parent = ExpandList,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                        Parent = Item,
                    })
                )
                local ItemStroke = New("UIStroke", {
                    Color = "OutlineColor",
                    Transparency = 0.5,
                    Parent = Item,
                })

                local Image = ValueImage
                    and New("ImageLabel", {
                        AnchorPoint = Vector2.new(0, 0.5),
                        BackgroundTransparency = 1,
                        Image = ValueImage.Url,
                        ImageRectOffset = ValueImage.ImageRectOffset,
                        ImageRectSize = ValueImage.ImageRectSize,
                        ImageTransparency = 0.5,
                        Position = UDim2.new(0, 8, 0.5, 0),
                        Size = UDim2.fromOffset(18, 18),
                        Parent = Item,
                    })

                local Button = New("TextButton", {
                    BackgroundTransparency = 1,
                    Position = ValueImage and UDim2.fromOffset(30, 0) or UDim2.fromOffset(0, 0),
                    Size = ValueImage and UDim2.new(1, -30, 1, 0) or UDim2.fromScale(1, 1),
                    Text = FormattedValue,
                    TextSize = 14,
                    TextTransparency = 0.5,
                    TextTruncate = Enum.TextTruncate.AtEnd,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = Item,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, ValueImage and 0 or 10),
                    PaddingRight = UDim.new(0, 10),
                    Parent = Button,
                })

                function Table:UpdateButton()
                    local Selected = IsValueSelected(Value)

                    Item.BackgroundTransparency = Selected and 0 or 1
                    ItemStroke.Transparency = Selected and 0.2 or 0.7
                    Button.TextTransparency = IsDisabled and 0.8 or Selected and 0 or 0.4

                    if Image then
                        Image.ImageTransparency = IsDisabled and 0.8 or Selected and 0 or 0.4
                    end
                end

                Table.Value = Value

                if not IsDisabled then
                    Button.MouseEnter:Connect(function()
                        if IsValueSelected(Value) then
                            return
                        end

                        TweenService:Create(Item, Library.TweenInfo, { BackgroundTransparency = 0.5 }):Play()
                    end)
                    Button.MouseLeave:Connect(function()
                        if IsValueSelected(Value) then
                            return
                        end

                        TweenService:Create(Item, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
                    end)
                    Button.MouseButton1Click:Connect(function()
                        ToggleValue(Value)

                        --// Picking one value is the whole job of a single select
                        if not Info.Multi then
                            Dropdown:Collapse()
                        end
                    end)
                end

                Table:UpdateButton()
                ExpandedButtons[Button] = Table
            end

            --// Scale based so the columns stay exact at any window size: each cell
            --// gives up its share of the padding between them
            ExpandGrid.CellSize = UDim2.new(1 / Columns, -6 * (Columns - 1) / Columns, 0, 28)

            ExpandEmptyLabel.Visible = Count == 0
        end

        --// Tracked rather than read off Visible, which stays true while fading out
        local Expanded = false
        local ExpandFadeTween
        local ExpandScaleTween

        local function StopExpandTweens()
            if ExpandFadeTween then
                StopTween(ExpandFadeTween, true)
                ExpandFadeTween = nil
            end
            if ExpandScaleTween then
                StopTween(ExpandScaleTween, true)
                ExpandScaleTween = nil
            end
        end

        function Dropdown:Expand()
            if Dropdown.Disabled or Info.Expandable == false or Expanded then
                return
            end

            BuildExpandedPanel()
            if not ExpandOverlay then
                return
            end

            --// Only one panel at a time
            if Library.ActiveExpandedDropdown and Library.ActiveExpandedDropdown ~= Dropdown then
                Library.ActiveExpandedDropdown:Collapse()
            end

            MenuTable:Close()

            if ExpandSearchBox then
                ExpandSearchBox.Text = ""
            end

            Expanded = true
            Library.ActiveExpandedDropdown = Dropdown

            RebuildExpandedList()

            StopExpandTweens()
            ExpandOverlay.BackgroundTransparency = 1
            ExpandScale.Scale = 0.94
            ExpandOverlay.Visible = true

            ExpandFadeTween = TweenService:Create(ExpandOverlay, DROPDOWN_EXPAND_TWEEN, {
                BackgroundTransparency = 0.5,
            })
            ExpandScaleTween = TweenService:Create(ExpandScale, DROPDOWN_EXPAND_TWEEN, {
                Scale = 1,
            })

            ExpandFadeTween:Play()
            ExpandScaleTween:Play()
        end

        function Dropdown:Collapse()
            if not Expanded or not ExpandOverlay then
                return
            end

            Expanded = false
            if Library.ActiveExpandedDropdown == Dropdown then
                Library.ActiveExpandedDropdown = nil
            end

            StopExpandTweens()

            ExpandFadeTween = TweenService:Create(ExpandOverlay, DROPDOWN_EXPAND_TWEEN, {
                BackgroundTransparency = 1,
            })
            ExpandScaleTween = TweenService:Create(ExpandScale, DROPDOWN_EXPAND_TWEEN, {
                Scale = 0.96,
            })

            ExpandFadeTween.Completed:Once(function(State)
                --// Cancelled means Expand took over mid fade
                if State == Enum.PlaybackState.Cancelled or Expanded then
                    return
                end

                ExpandOverlay.Visible = false
            end)

            ExpandFadeTween:Play()
            ExpandScaleTween:Play()
        end

        function Dropdown:IsExpanded()
            return Expanded
        end

        function Dropdown:ToggleExpanded()
            if Dropdown:IsExpanded() then
                Dropdown:Collapse()
            else
                Dropdown:Expand()
            end
        end

        local ToggleDropdown = function()
            if Dropdown.Disabled then
                return
            end

            MenuTable:Toggle()
        end

        table.insert(Dropdown.Connections, DisplayContainer.MouseButton1Click:Connect(ToggleDropdown))
        table.insert(Dropdown.Connections, DisplayButton.MouseButton1Click:Connect(ToggleDropdown))

        if ExpandButton then
            table.insert(
                Dropdown.Connections,
                ExpandButton.MouseButton1Click:Connect(function()
                    Dropdown:ToggleExpanded()
                end)
            )
        end

        if SearchBox then
            table.insert(Dropdown.Connections, SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
                Dropdown:BuildDropdownList()
            end))
        end

        local Defaults = (function()
            local Resolved = {}
            local Default = Info.Default
            if Default == nil then
                return Resolved
            end

            local IsDictionary = not IsSequentialArray(Dropdown.Values)
            local function ResolveOne(Candidate)
                if IsDictionary then
                    return Dropdown.Values[Candidate] ~= nil and Candidate or nil
                end

                for _, Existing in Dropdown.Values do
                    if Existing == Candidate then
                        return Existing
                    end
                end

                return nil
            end

            local DefaultType = typeof(Default)
            if DefaultType == "string" then
                local Value = ResolveOne(Default)
                if Value ~= nil then
                    table.insert(Resolved, Value)
                end

            elseif DefaultType == "table" then
                for _, Candidate in Default do
                    local Value = ResolveOne(Candidate)
                    if Value ~= nil then
                        table.insert(Resolved, Value)
                    end
                end

            elseif Dropdown.Values[Default] ~= nil then
                table.insert(Resolved, IsDictionary and Default or Dropdown.Values[Default])
            end

            return Resolved
        end)()

        for _, SelectValue in Defaults do
            if Info.Multi then
                Dropdown.Value[SelectValue] = true
            else
                Dropdown.Value = SelectValue
                break
            end
        end

        if typeof(Dropdown.Tooltip) == "string" or typeof(Dropdown.DisabledTooltip) == "string" then
            Dropdown.TooltipTable = Library:AddTooltip(Dropdown.Tooltip, Dropdown.DisabledTooltip, DisplayContainer)
            Dropdown.TooltipTable.Disabled = Dropdown.Disabled
        end

        Dropdown:UpdateColors()
        Dropdown:Display()
        Dropdown:BuildDropdownList()
        Groupbox:Resize()

        Dropdown.Holder = Holder
        table.insert(Groupbox.Elements, Dropdown)

        Dropdown.Default = Defaults
        Dropdown.DefaultValues = Dropdown.Values

        Options[Idx] = Dropdown

        function Dropdown:Destroy()
            Dropdown.Destroyed = true

            StopDragSelect()

            if Dropdown.Connections then
                for _, Connection in Dropdown.Connections do
                    Connection:Disconnect()
                end
            end

            if Dropdown.TooltipTable then
                Dropdown.TooltipTable:Destroy()
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Dropdown)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Dropdown
    end

    --// A dropdown you don't select in — you drag values above and below each
    --// other to set their priority. The opened panel is a re-orderable list;
    --// Value is the ordered array (highest priority first). Searchable too.
    function Funcs:AddPriorityDropdown(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.PriorityDropdown)

        local Groupbox = self
        local Container = Groupbox.Container

        local Priority = {
            Connections = {},
            Destroyed = false,

            Text = typeof(Info.Text) == "string" and Info.Text or nil,

            --// Ordered array, highest priority first
            Value = {},
            Values = Info.Values,

            FormatDisplayValue = Info.FormatDisplayValue,

            Tooltip = Info.Tooltip,
            DisabledTooltip = Info.DisabledTooltip,
            TooltipTable = nil,

            Callback = Info.Callback,
            Changed = Info.Changed,

            Disabled = Info.Disabled,
            Visible = Info.Visible,

            Type = "PriorityDropdown",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Priority.Text and 39 or 21),
            Visible = Priority.Visible,
            Parent = Container,
        })

        local Label = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Text = Priority.Text,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Visible = not not Info.Text,
            ZIndex = 3,
            Parent = Holder,
        })

        local DisplayContainer = New("TextButton", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 21),
            Text = "",
            TextTransparency = 1,
            ZIndex = 2,
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 4),
            Parent = DisplayContainer,
        })

        local DisplayStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = DisplayContainer,
        })

        local DropdownCorner = New("UICorner", {
            TopLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            TopRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomRightRadius = UDim.new(0, Library.CornerRadius / 2),
            BottomLeftRadius = UDim.new(0, Library.CornerRadius / 2),
            Parent = DisplayContainer,
        }); table.insert(Library.SpecificCorners, DropdownCorner)

        local DisplayButton = New("TextButton", {
            Active = not Priority.Disabled,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 21),
            Text = "---",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            ZIndex = 2,
            Parent = DisplayContainer,
        })

        local ArrowImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(1, 0.5),
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.fromScale(1, 0.5),
            Size = UDim2.fromOffset(16, 16),
            Parent = DisplayContainer,
        })
        if ArrowIcon then
            Library:ApplyLucideIcon(ArrowImage, ArrowIcon)
        end

        --// Opens the whole list in a panel over the window for easier ranking
        local ExpandButton
        local ExpandIconImage
        if Info.Expandable ~= false then
            local ExpandIcon = Library:GetIcon("maximize-2")

            ExpandButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -18, 0.5, 0),
                Size = UDim2.fromOffset(16, 16),
                Text = "",
                ZIndex = 3,
                Parent = DisplayContainer,
            })
            ExpandIconImage = New("ImageLabel", {
                Image = ExpandIcon and ExpandIcon.Url or "",
                ImageColor3 = "FontColor",
                ImageRectOffset = ExpandIcon and ExpandIcon.ImageRectOffset or Vector2.zero,
                ImageRectSize = ExpandIcon and ExpandIcon.ImageRectSize or Vector2.zero,
                ImageTransparency = 0.5,
                ScaleType = Enum.ScaleType.Fit,
                Size = UDim2.fromScale(1, 1),
                ZIndex = 3,
                Parent = ExpandButton,
            })

            ExpandButton.MouseEnter:Connect(function()
                if Priority.Disabled then return end
                TweenService:Create(ExpandIconImage, Library.TweenInfo, { ImageTransparency = 0 }):Play()
            end)
            ExpandButton.MouseLeave:Connect(function()
                if Priority.Disabled then return end
                TweenService:Create(ExpandIconImage, Library.TweenInfo, { ImageTransparency = 0.5 }):Play()
            end)

            Library:AddTooltip("Expand", nil, ExpandButton)
        end

        local SearchBox
        if Info.Searchable then
            SearchBox = New("TextBox", {
                BackgroundTransparency = 1,
                PlaceholderText = "Search...",
                Position = UDim2.fromOffset(-8, 0),
                Size = UDim2.new(1, ExpandButton and -34 or -12, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = false,
                Parent = DisplayButton,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                Parent = SearchBox,
            })

            table.insert(Priority.Connections, SearchBox.Focused:Connect(function()
                Library.Registry[DisplayStroke].Color = "AccentColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end))

            table.insert(Priority.Connections, SearchBox.FocusLost:Connect(function()
                Library.Registry[DisplayStroke].Color = "OutlineColor"
                TweenService:Create(DisplayStroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end))
        end

        local ItemHeight = 24

        local MenuTable
        MenuTable = Library:AddContextMenu(
            DisplayContainer,
            function()
                return UDim2.fromOffset((DisplayContainer.AbsoluteSize.X / Library.DPIScale), 0)
            end,
            function()
                return { 0.5, DisplayContainer.AbsoluteSize.Y + 1.5 }
            end,
            2,
            function(Active: boolean)
                DisplayButton.TextTransparency = (Active and SearchBox) and 1 or 0

                ArrowImage.ImageTransparency = Active and 0 or 0.5
                ArrowImage.Rotation = Active and 180 or 0

                if SearchBox then
                    SearchBox.Text = ""
                    SearchBox.Visible = Active
                end

                local Half = UDim.new(0, Library.CornerRadius / 2)
                local Zero = UDim.new(0, 0)

                DropdownCorner.BottomRightRadius = Active and Zero or Half
                DropdownCorner.BottomLeftRadius = Active and Zero or Half

                local MenuCorner = MenuTable and MenuTable.Corner
                if MenuCorner then
                    MenuCorner.TopLeftRadius = Zero
                    MenuCorner.TopRightRadius = Zero
                    MenuCorner.BottomRightRadius = Half
                    MenuCorner.BottomLeftRadius = Half
                end
            end,
            false,
            "bottom",
            "Dropdown"
        )
        Priority.Menu = MenuTable

        local GripIcon = Library:GetIcon("grip-vertical") or Library:GetIcon("menu")
        local RowByValue = {}
        local RowList = {}

        local function FormatValue(Value)
            return tostring(Info.FormatDisplayValue and Info.FormatDisplayValue(Value) or Value)
        end

        function Priority:RunChanged()
            Library:SafeCallback(Priority.Callback, Priority.Value)
            Library:SafeCallback(Priority.Changed, Priority.Value)
        end

        function Priority:GetValue()
            local Copy = {}
            for _, Value in Priority.Value do
                table.insert(Copy, Value)
            end
            return Copy
        end

        function Priority:Display()
            if Library.Unloaded then
                return
            end

            local Top = Priority.Value[1]
            local Str = Top ~= nil and FormatValue(Top) or ""

            if Str ~= "" and #Priority.Value > 1 then
                Str = Str .. string.format("  (+%d)", #Priority.Value - 1)
            end

            if #Str > 25 then
                Str = Str:sub(1, 22) .. "..."
            end

            DisplayButton.Text = (Str == "" and "---" or Str)
        end

        function Priority:UpdateColors()
            if Library.Unloaded then
                return
            end

            Label.TextTransparency = Priority.Disabled and 0.8 or 0
            DisplayButton.TextTransparency = Priority.Disabled and 0.8 or 0
            ArrowImage.ImageTransparency = Priority.Disabled and 0.8 or MenuTable.Active and 0 or 0.5

            if ExpandIconImage then
                ExpandIconImage.ImageTransparency = Priority.Disabled and 0.8 or 0.5
            end
        end

        function Priority:RecalculateListSize(Count)
            local ItemCount = Count or #Priority.Value
            local Y = math.clamp(ItemCount * ItemHeight, 0, Info.MaxVisibleDropdownItems * ItemHeight)

            MenuTable.Menu.CanvasSize = UDim2.fromOffset(0, ItemCount * ItemHeight)
            MenuTable:SetSize(function()
                return UDim2.fromOffset((DisplayContainer.AbsoluteSize.X / Library.DPIScale), Y)
            end)
        end

        local Dragging = false
        local DragValue = nil
        local DragConns = {}

        local function StopDrag()
            Dragging = false
            DragValue = nil

            for _, Conn in DragConns do
                Conn:Disconnect()
            end
            table.clear(DragConns)
        end

        --// Lay out every visible row by a running counter so a search filter
        --// packs the matches together; the number badge still shows the real
        --// priority. Pass a value to leave alone (the row being dragged).
        local function Relayout(SkipValue, Animate)
            local Search = (not Dragging) and SearchBox and NormalizeSearch(SearchBox.Text:lower()) or ""
            local Searching = Search ~= ""
            local VisibleCount = 0

            for Index, Value in Priority.Value do
                local Row = RowByValue[Value]
                if not Row then
                    continue
                end

                local Match = true
                if Searching then
                    Match = FuzzyScore(FormatValue(Value):lower(), Search)
                end

                Row.Index = Index
                Row.NumberLabel.Text = tostring(Index)
                Row.Container.Visible = Match
                Row.Button.Active = not Searching and not Priority.Disabled

                if not Match then
                    continue
                end

                VisibleCount += 1

                if Value ~= SkipValue then
                    local Target = UDim2.fromOffset(0, (VisibleCount - 1) * ItemHeight)
                    if Animate then
                        TweenService:Create(Row.Container, Library.TweenInfo, { Position = Target }):Play()
                    else
                        Row.Container.Position = Target
                    end
                end
            end

            Priority:RecalculateListSize(VisibleCount)
        end

        --// Shared drag-to-reorder core. `View` wires it to whichever list is on
        --// screen (the inline menu or the expanded panel): both mutate the same
        --// Priority.Value, so a drag in one is a drag in the other. Works with
        --// mouse or touch, follows the pointer, clamps to the canvas, and
        --// auto-scrolls when the pointer nears an edge.
        local function BeginDrag(View, StartInput, Value)
            if Priority.Disabled or Dragging or View.Searching() then
                return
            end
            if not IsMouseInput(StartInput) then
                return
            end

            local Row = View.RowByValue[Value]
            if not Row then
                return
            end

            Dragging = true
            DragValue = Value

            local Scroll = View.Scroll
            local ItemH = View.ItemH
            local Container = Row.Container
            local DPI = Library.DPIScale

            --// Lift the grabbed row above its siblings (ZIndex is Siblings mode,
            --// so its children need bumping too). Restored on release.
            local ZBump = {}
            local function Bump(Obj)
                ZBump[Obj] = Obj.ZIndex
                Obj.ZIndex = Obj.ZIndex + 60
            end
            Bump(Container)
            for _, D in ipairs(Container:GetDescendants()) do
                if D:IsA("GuiObject") then
                    Bump(D)
                end
            end
            TweenService:Create(Container, Library.TweenInfo, { BackgroundTransparency = 0.6 }):Play()

            --// Where inside the row the pointer grabbed it (real pixels)
            local GrabOffsetPx = StartInput.Position.Y - Container.AbsolutePosition.Y
            local PointerY = StartInput.Position.Y

            local function Update()
                local Top = Scroll.AbsolutePosition.Y
                --// Map the pointer into canvas space, honouring the scroll offset
                local VisY = ((PointerY - Top) + Scroll.CanvasPosition.Y - GrabOffsetPx) / DPI
                VisY = math.clamp(VisY, 0, math.max(0, (#Priority.Value - 1) * ItemH))
                Container.Position = UDim2.fromOffset(0, VisY)

                local Target = math.clamp(math.floor(VisY / ItemH + 0.5) + 1, 1, #Priority.Value)
                local Current = table.find(Priority.Value, DragValue)
                if Current and Current ~= Target then
                    table.remove(Priority.Value, Current)
                    table.insert(Priority.Value, Target, DragValue)
                    View.Relayout(DragValue, true)
                end
            end

            --// Keep the pointer inside the visible window by scrolling the canvas
            local function AutoScroll()
                local WindowH = Scroll.AbsoluteSize.Y
                local CanvasH = Scroll.AbsoluteCanvasSize.Y
                if CanvasH <= WindowH then
                    return
                end

                local Top = Scroll.AbsolutePosition.Y
                local Edge = 26 * DPI
                local Speed = 9 * DPI
                local Delta = 0

                if PointerY < Top + Edge then
                    Delta = -Speed
                elseif PointerY > Top + WindowH - Edge then
                    Delta = Speed
                end

                if Delta ~= 0 then
                    local NewY = math.clamp(Scroll.CanvasPosition.Y + Delta, 0, CanvasH - WindowH)
                    Scroll.CanvasPosition = Vector2.new(0, NewY)
                end
            end

            Update()

            table.insert(DragConns, Library:GiveSignal(UserInputService.InputChanged:Connect(function(ChangeInput)
                if not IsMovementInput(ChangeInput) and ChangeInput ~= StartInput then
                    return
                end
                PointerY = ChangeInput.Position.Y
            end)))

            --// A steady heartbeat drives edge scrolling even while the pointer
            --// is held still at the boundary
            table.insert(DragConns, Library:GiveSignal(RunService.RenderStepped:Connect(function()
                AutoScroll()
                Update()
            end)))

            table.insert(DragConns, Library:GiveSignal(UserInputService.InputEnded:Connect(function(EndInput)
                if EndInput ~= StartInput and not (IsMouseInput(EndInput) and EndInput.UserInputType == StartInput.UserInputType) then
                    return
                end

                for Obj, Z in ZBump do
                    Obj.ZIndex = Z
                end
                TweenService:Create(Container, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()

                StopDrag()
                View.Relayout(nil, true)
                Priority:Display()
                Priority:RunChanged()
            end)))
        end

        local InlineView = {
            RowByValue = RowByValue,
            Scroll = MenuTable.Menu,
            ItemH = ItemHeight,
            Relayout = Relayout,
            Searching = function()
                return SearchBox ~= nil and NormalizeSearch(SearchBox.Text:lower()) ~= ""
            end,
        }

        local function CreateRow(Value)
            local Row = { Value = Value, Index = 0 }

            local Container = New("Frame", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ItemHeight),
                Parent = MenuTable.Menu,
            })

            --// The whole row is the drag surface (grab it anywhere). Sits behind
            --// the labels, which are plain TextLabels and never steal the input.
            local Button = New("TextButton", {
                Active = true,
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                Parent = Container,
            })

            local GripImage = New("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                ImageColor3 = "FontColor",
                ImageTransparency = 0.6,
                Position = UDim2.new(0, 12, 0.5, 0),
                Size = UDim2.fromOffset(14, 14),
                Parent = Container,
            })
            if GripIcon then
                Library:ApplyLucideIcon(GripImage, GripIcon)
            else
                GripImage.Visible = false
            end

            local NumberLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(24, 0),
                Size = UDim2.fromOffset(20, ItemHeight),
                Text = "1",
                TextSize = 13,
                TextTransparency = 0.4,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Container,
            })

            local ValueLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(46, 0),
                Size = UDim2.new(1, -52, 0, ItemHeight),
                Text = FormatValue(Value),
                TextSize = 14,
                TextTransparency = 0.35,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Container,
            })

            Row.Container = Container
            Row.Button = Button
            Row.GripImage = GripImage
            Row.NumberLabel = NumberLabel
            Row.ValueLabel = ValueLabel

            Button.MouseEnter:Connect(function()
                if not Button.Active or (Dragging and DragValue == Row.Value) then return end
                TweenService:Create(GripImage, Library.TweenInfo, { ImageTransparency = 0.1 }):Play()
                TweenService:Create(Container, Library.TweenInfo, { BackgroundTransparency = 0.9 }):Play()
            end)
            Button.MouseLeave:Connect(function()
                if Dragging and DragValue == Row.Value then return end
                TweenService:Create(GripImage, Library.TweenInfo, { ImageTransparency = 0.6 }):Play()
                TweenService:Create(Container, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            end)

            Button.InputBegan:Connect(function(StartInput)
                BeginDrag(InlineView, StartInput, Row.Value)
            end)

            RowByValue[Value] = Row
            table.insert(RowList, Row)
            return Row
        end

        local function ClearRows()
            StopDrag()
            for _, Row in RowList do
                Row.Container:Destroy()
            end
            table.clear(RowList)
            table.clear(RowByValue)
        end

        function Priority:BuildList()
            ClearRows()

            for _, Value in Priority.Value do
                CreateRow(Value)
            end

            MenuTable.Menu.CanvasPosition = Vector2.new(0, 0)
            Relayout(nil, false)

            if Priority._RefreshExpanded then
                Priority._RefreshExpanded()
            end
        end

        --// Expanded Panel — the same ranked list in a big overlay for easier
        --// management (taller rows, easy to drag on mobile). Same Priority.Value
        --// underneath, so the inline menu and the panel are always in sync.
        local ExpandItemHeight = 34
        local ExpandRowByValue = {}
        local ExpandRowList = {}

        local ExpandOverlay
        local ExpandFrame
        local ExpandScale
        local ExpandList
        local ExpandSearchBox
        local ExpandEmptyLabel
        local Expanded = false
        local ExpandFadeTween, ExpandScaleTween

        local function RelayoutExpand(SkipValue, Animate)
            if not ExpandList then
                return
            end

            local Search = (not Dragging) and ExpandSearchBox and NormalizeSearch(ExpandSearchBox.Text:lower()) or ""
            local Searching = Search ~= ""
            local VisibleCount = 0

            for Index, Value in Priority.Value do
                local Row = ExpandRowByValue[Value]
                if not Row then
                    continue
                end

                local Match = true
                if Searching then
                    Match = FuzzyScore(FormatValue(Value):lower(), Search)
                end

                Row.Index = Index
                Row.NumberLabel.Text = tostring(Index)
                Row.Container.Visible = Match
                Row.Button.Active = not Searching and not Priority.Disabled

                if not Match then
                    continue
                end

                VisibleCount += 1

                if Value ~= SkipValue then
                    local Target = UDim2.fromOffset(0, (VisibleCount - 1) * ExpandItemHeight)
                    if Animate then
                        TweenService:Create(Row.Container, Library.TweenInfo, { Position = Target }):Play()
                    else
                        Row.Container.Position = Target
                    end
                end
            end

            ExpandList.CanvasSize = UDim2.fromOffset(0, VisibleCount * ExpandItemHeight)
            if ExpandEmptyLabel then
                ExpandEmptyLabel.Visible = VisibleCount == 0
            end
        end

        local ExpandView = {
            RowByValue = ExpandRowByValue,
            Scroll = nil, --// set once ExpandList exists
            ItemH = ExpandItemHeight,
            Relayout = RelayoutExpand,
            Searching = function()
                return ExpandSearchBox ~= nil and NormalizeSearch(ExpandSearchBox.Text:lower()) ~= ""
            end,
        }

        local function CreateExpandRow(Value)
            local Row = { Value = Value, Index = 0 }

            local Container = New("Frame", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, ExpandItemHeight - 4),
                Parent = ExpandList,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Container,
                })
            )
            local Stroke = New("UIStroke", {
                Color = "OutlineColor",
                Transparency = 0.6,
                Parent = Container,
            })

            local Button = New("TextButton", {
                Active = true,
                AutoButtonColor = false,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                Parent = Container,
            })

            local GripImage = New("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                ImageColor3 = "FontColor",
                ImageTransparency = 0.55,
                Position = UDim2.new(0, 16, 0.5, 0),
                Size = UDim2.fromOffset(16, 16),
                Parent = Container,
            })
            if GripIcon then
                Library:ApplyLucideIcon(GripImage, GripIcon)
            else
                GripImage.Visible = false
            end

            local NumberLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(32, 0),
                Size = UDim2.new(0, 26, 1, 0),
                Text = "1",
                TextSize = 14,
                TextTransparency = 0.4,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Container,
            })

            local ValueLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(62, 0),
                Size = UDim2.new(1, -70, 1, 0),
                Text = FormatValue(Value),
                TextSize = 15,
                TextTransparency = 0.25,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Container,
            })

            Row.Container = Container
            Row.Button = Button
            Row.GripImage = GripImage
            Row.NumberLabel = NumberLabel
            Row.ValueLabel = ValueLabel
            Row.Stroke = Stroke

            Button.MouseEnter:Connect(function()
                if not Button.Active or (Dragging and DragValue == Row.Value) then return end
                TweenService:Create(Container, Library.TweenInfo, { BackgroundTransparency = 0.85 }):Play()
                TweenService:Create(GripImage, Library.TweenInfo, { ImageTransparency = 0.1 }):Play()
            end)
            Button.MouseLeave:Connect(function()
                if Dragging and DragValue == Row.Value then return end
                TweenService:Create(Container, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
                TweenService:Create(GripImage, Library.TweenInfo, { ImageTransparency = 0.55 }):Play()
            end)

            Button.InputBegan:Connect(function(StartInput)
                BeginDrag(ExpandView, StartInput, Row.Value)
            end)

            ExpandRowByValue[Value] = Row
            table.insert(ExpandRowList, Row)
            return Row
        end

        local function RebuildExpandedRows()
            if not ExpandList then
                return
            end

            for _, Row in ExpandRowList do
                Row.Container:Destroy()
            end
            table.clear(ExpandRowList)
            table.clear(ExpandRowByValue)

            for _, Value in Priority.Value do
                CreateExpandRow(Value)
            end

            RelayoutExpand(nil, false)
        end
        Priority._RefreshExpanded = RebuildExpandedRows

        local function BuildExpandedPanel()
            if ExpandOverlay then
                return
            end

            local Parent = Library.MainFrame
            if not Parent then
                return
            end

            ExpandOverlay = New("TextButton", {
                AutoButtonColor = false,
                BackgroundColor3 = "DarkColor",
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                Visible = false,
                ZIndex = 8000,
                Parent = Parent,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = ExpandOverlay,
                })
            )

            ExpandFrame = New("TextButton", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                AutoButtonColor = false,
                BackgroundColor3 = "BackgroundColor",
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.new(0.6, 0, 0.68, 0),
                Text = "",
                ZIndex = 8001,
                Parent = ExpandOverlay,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = ExpandFrame,
                })
            )
            Library:AddOutline(ExpandFrame)

            ExpandScale = New("UIScale", { Scale = 1, Parent = ExpandFrame })

            --// Header
            local Header = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 34),
                Parent = ExpandFrame,
            })
            Library:MakeLine(Header, {
                AnchorPoint = Vector2.new(0, 1),
                Position = UDim2.fromScale(0, 1),
                Size = UDim2.new(1, 0, 0, 1),
            })
            New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(12, 0),
                Size = UDim2.new(1, -56, 1, 0),
                Text = (Priority.Text or "Priority") .. "  —  drag to rank",
                TextSize = 15,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Header,
            })

            local CloseIcon = Library:GetIcon("x")
            local CloseButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -8, 0.5, 0),
                Size = UDim2.fromOffset(24, 24),
                Text = "",
                Parent = Header,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = CloseButton,
                })
            )
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 4),
                PaddingRight = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = CloseButton,
            })
            New("ImageLabel", {
                Image = CloseIcon and CloseIcon.Url or "",
                ImageColor3 = "FontColor",
                ImageRectOffset = CloseIcon and CloseIcon.ImageRectOffset or Vector2.zero,
                ImageRectSize = CloseIcon and CloseIcon.ImageRectSize or Vector2.zero,
                ImageTransparency = 0.4,
                ScaleType = Enum.ScaleType.Fit,
                Size = UDim2.fromScale(1, 1),
                Parent = CloseButton,
            })
            CloseButton.MouseEnter:Connect(function()
                TweenService:Create(CloseButton, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
            end)
            CloseButton.MouseLeave:Connect(function()
                TweenService:Create(CloseButton, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            end)
            CloseButton.MouseButton1Click:Connect(function()
                Priority:Collapse()
            end)

            --// Search
            local ListTop = 34
            if Info.Searchable then
                ListTop = 34 + 38

                ExpandSearchBox = New("TextBox", {
                    BackgroundColor3 = "MainColor",
                    PlaceholderText = "Search...",
                    Position = UDim2.fromOffset(10, 42),
                    Size = UDim2.new(1, -20, 0, 26),
                    Text = "",
                    TextSize = 14,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = ExpandFrame,
                })
                table.insert(
                    Library.PillCorners,
                    New("UICorner", {
                        CornerRadius = Library.CornerRadius > 0 and UDim.new(1, 0) or UDim.new(0, 0),
                        Parent = ExpandSearchBox,
                    })
                )
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 32),
                    PaddingRight = UDim.new(0, 12),
                    Parent = ExpandSearchBox,
                })
                New("UIStroke", { Color = "OutlineColor", Parent = ExpandSearchBox })

                local SearchIcon = Library:GetIcon("search")
                New("ImageLabel", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    Image = SearchIcon and SearchIcon.Url or "",
                    ImageColor3 = "FontColor",
                    ImageRectOffset = SearchIcon and SearchIcon.ImageRectOffset or Vector2.zero,
                    ImageRectSize = SearchIcon and SearchIcon.ImageRectSize or Vector2.zero,
                    ImageTransparency = 0.4,
                    Position = UDim2.new(0, -22, 0.5, 0),
                    ScaleType = Enum.ScaleType.Fit,
                    Size = UDim2.fromOffset(15, 15),
                    Parent = ExpandSearchBox,
                })

                table.insert(
                    Priority.Connections,
                    ExpandSearchBox:GetPropertyChangedSignal("Text"):Connect(function()
                        RelayoutExpand(nil, false)
                    end)
                )
            end

            ExpandList = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.None,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromOffset(10, ListTop),
                ScrollBarImageColor3 = "OutlineColor",
                ScrollBarThickness = 3,
                Size = UDim2.new(1, -20, 1, -ListTop - 10),
                Parent = ExpandFrame,
            })
            ExpandView.Scroll = ExpandList

            ExpandEmptyLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, ListTop + 14),
                Size = UDim2.new(1, 0, 0, 16),
                Text = "No matching values",
                TextSize = 14,
                TextTransparency = 0.5,
                Visible = false,
                Parent = ExpandFrame,
            })

            ExpandOverlay.MouseButton1Click:Connect(function()
                Priority:Collapse()
            end)
        end

        local function StopExpandTweens()
            if ExpandFadeTween then
                StopTween(ExpandFadeTween, true)
                ExpandFadeTween = nil
            end
            if ExpandScaleTween then
                StopTween(ExpandScaleTween, true)
                ExpandScaleTween = nil
            end
        end

        function Priority:Expand()
            if Priority.Disabled or Info.Expandable == false or Expanded then
                return
            end

            BuildExpandedPanel()
            if not ExpandOverlay then
                return
            end

            if Library.ActiveExpandedDropdown and Library.ActiveExpandedDropdown ~= Priority then
                Library.ActiveExpandedDropdown:Collapse()
            end

            MenuTable:Close()

            if ExpandSearchBox then
                ExpandSearchBox.Text = ""
            end

            Expanded = true
            Library.ActiveExpandedDropdown = Priority

            RebuildExpandedRows()

            StopExpandTweens()
            ExpandOverlay.BackgroundTransparency = 1
            ExpandScale.Scale = 0.94
            ExpandOverlay.Visible = true

            ExpandFadeTween = TweenService:Create(ExpandOverlay, DROPDOWN_EXPAND_TWEEN, { BackgroundTransparency = 0.5 })
            ExpandScaleTween = TweenService:Create(ExpandScale, DROPDOWN_EXPAND_TWEEN, { Scale = 1 })
            ExpandFadeTween:Play()
            ExpandScaleTween:Play()
        end

        function Priority:Collapse()
            if not Expanded or not ExpandOverlay then
                return
            end

            Expanded = false
            if Library.ActiveExpandedDropdown == Priority then
                Library.ActiveExpandedDropdown = nil
            end

            StopExpandTweens()

            ExpandFadeTween = TweenService:Create(ExpandOverlay, DROPDOWN_EXPAND_TWEEN, { BackgroundTransparency = 1 })
            ExpandScaleTween = TweenService:Create(ExpandScale, DROPDOWN_EXPAND_TWEEN, { Scale = 0.96 })

            ExpandFadeTween.Completed:Once(function(State)
                if State == Enum.PlaybackState.Cancelled or Expanded then
                    return
                end
                ExpandOverlay.Visible = false
            end)

            ExpandFadeTween:Play()
            ExpandScaleTween:Play()
        end

        function Priority:IsExpanded()
            return Expanded
        end

        function Priority:ToggleExpanded()
            if Expanded then
                Priority:Collapse()
            else
                Priority:Expand()
            end
        end

        --// Resolve the starting order: honour Default when it lists known
        --// values, then append any Values it left out so nothing is lost.
        local function ResolveOrder()
            local Order = {}
            local Seen = {}

            local function Push(Value)
                if Value == nil or Seen[Value] then
                    return
                end
                if table.find(Priority.Values, Value) then
                    Seen[Value] = true
                    table.insert(Order, Value)
                end
            end

            if typeof(Info.Default) == "table" then
                for _, Value in Info.Default do
                    Push(Value)
                end
            end
            for _, Value in Priority.Values do
                Push(Value)
            end

            return Order
        end

        function Priority:SetValue(Order)
            local Ordered = {}
            local Seen = {}

            if typeof(Order) == "table" then
                for _, Value in Order do
                    if not Seen[Value] and table.find(Priority.Values, Value) then
                        Seen[Value] = true
                        table.insert(Ordered, Value)
                    end
                end
            end

            --// Anything omitted keeps its place at the bottom
            for _, Value in Priority.Values do
                if not Seen[Value] then
                    table.insert(Ordered, Value)
                end
            end

            Priority.Value = Ordered
            Priority:BuildList()
            Priority:Display()

            if not Priority.Disabled then
                Priority:RunChanged()
            end
        end

        function Priority:SetValues(Values)
            Priority.Values = Values
            Priority:SetValue(Priority.Value)
        end

        function Priority:OnChanged(Func)
            Priority.Changed = Func
        end

        function Priority:SetDisabled(Disabled: boolean)
            Priority.Disabled = Disabled

            if Priority.TooltipTable then
                Priority.TooltipTable.Disabled = Priority.Disabled
            end

            MenuTable:Close()
            if Priority.Disabled then
                Priority:Collapse()
            end
            DisplayButton.Active = not Priority.Disabled
            Priority:UpdateColors()
            Relayout(nil, false)
            RelayoutExpand(nil, false)
        end

        function Priority:SetVisible(Visible: boolean)
            Priority.Visible = Visible
            Holder.Visible = Priority.Visible
            Groupbox:Resize()
        end

        function Priority:SetText(Text: string)
            Priority.Text = Text
            Holder.Size = UDim2.new(1, 0, 0, Text and 39 or 21)
            Label.Text = Text and Text or ""
            Label.Visible = not not Text
        end

        local ToggleDropdown = function()
            if Priority.Disabled then
                return
            end
            MenuTable:Toggle()
        end

        table.insert(Priority.Connections, DisplayContainer.MouseButton1Click:Connect(ToggleDropdown))
        table.insert(Priority.Connections, DisplayButton.MouseButton1Click:Connect(ToggleDropdown))

        if ExpandButton then
            table.insert(Priority.Connections, ExpandButton.MouseButton1Click:Connect(function()
                Priority:ToggleExpanded()
            end))
        end

        if SearchBox then
            table.insert(Priority.Connections, SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
                Relayout(nil, false)
            end))
        end

        Priority.Value = ResolveOrder()

        if typeof(Priority.Tooltip) == "string" or typeof(Priority.DisabledTooltip) == "string" then
            Priority.TooltipTable = Library:AddTooltip(Priority.Tooltip, Priority.DisabledTooltip, DisplayContainer)
            Priority.TooltipTable.Disabled = Priority.Disabled
        end

        Priority:UpdateColors()
        Priority:Display()
        Priority:BuildList()
        Groupbox:Resize()

        Priority.Holder = Holder
        table.insert(Groupbox.Elements, Priority)

        Priority.Default = Priority:GetValue()
        Priority.DefaultValues = Priority.Values

        Options[Idx] = Priority

        function Priority:Destroy()
            Priority.Destroyed = true

            StopDrag()

            if Library.ActiveExpandedDropdown == Priority then
                Library.ActiveExpandedDropdown = nil
            end
            if ExpandOverlay then
                ExpandOverlay:Destroy()
            end

            if Priority.Connections then
                for _, Connection in Priority.Connections do
                    Connection:Disconnect()
                end
            end

            if Priority.TooltipTable then
                Priority.TooltipTable:Destroy()
            end

            if MenuTable then
                MenuTable:Destroy()
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Priority)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Priority
    end

    function Funcs:AddViewport(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Viewport)

        local Groupbox = self
        local Container = Groupbox.Container

        local Dragging, Pinching = false, false
        local LastMousePos, LastPinchDist = nil, 0

        local ViewportObject = Info.Object
        if Info.Clone and typeof(Info.Object) == "Instance" then
            if Info.Object.Archivable then
                ViewportObject = ViewportObject:Clone()
            else
                Info.Object.Archivable = true
                ViewportObject = ViewportObject:Clone()
                Info.Object.Archivable = false
            end
        end

        local Viewport = {
            Connections = {},
            Destroyed = false,

            Object = ViewportObject :: PVInstance,
            Camera = if not Info.Camera then Instance.new("Camera") else Info.Camera,
            Interactive = Info.Interactive,
            AutoFocus = Info.AutoFocus,
            Visible = Info.Visible,
            Type = "Viewport",
        }

        assert(
            typeof(Viewport.Object) == "Instance" and (Viewport.Object:IsA("BasePart") or Viewport.Object:IsA("Model")),
            "Instance must be a BasePart or Model."
        )

        assert(
            typeof(Viewport.Camera) == "Instance" and Viewport.Camera:IsA("Camera"),
            "Camera must be a valid Camera instance."
        )

        local function GetModelSize(model)
            if model:IsA("BasePart") then
                return model.Size
            end

            return select(2, model:GetBoundingBox())
        end

        local function FocusCamera()
            local ModelSize = GetModelSize(Viewport.Object)
            local MaxExtent = math.max(ModelSize.X, ModelSize.Y, ModelSize.Z)
            local CameraDistance = MaxExtent * 2
            local ModelPosition = (Viewport.Object :: PVInstance):GetPivot().Position

            Viewport.Camera.CFrame = CFrame.new(ModelPosition + Vector3.new(0, MaxExtent / 2, CameraDistance), ModelPosition)
        end

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Viewport.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local ViewportFrame = New("ViewportFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = Box,
            CurrentCamera = Viewport.Camera,
            Active = Viewport.Interactive,
        })

        table.insert(Viewport.Connections, ViewportFrame.MouseEnter:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = false
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.MouseLeave:Connect(function()
            if not Viewport.Interactive then
                return
            end

            for _, Side in Groupbox.Tab.Sides do
                Side.ScrollingEnabled = true
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.InputBegan:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 or (input.UserInputType == Enum.UserInputType.Touch and not Pinching) then
                Dragging = true
                LastMousePos = input.Position
            end
        end))

        table.insert(Viewport.Connections, UserInputService.InputEnded:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseButton2 or input.UserInputType == Enum.UserInputType.Touch then
                Dragging = false
            end
        end))

        table.insert(Viewport.Connections, UserInputService.InputChanged:Connect(function(input)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Dragging or Pinching then
                return
            end

            if
                input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch
            then
                local MouseDelta = input.Position - LastMousePos
                LastMousePos = input.Position

                local Position = (Viewport.Object :: PVInstance):GetPivot().Position
                local Camera = Viewport.Camera

                local RotationY = CFrame.fromAxisAngle(Vector3.new(0, 1, 0), -MouseDelta.X * 0.01)
                Camera.CFrame = CFrame.new(Position) * RotationY * CFrame.new(-Position) * Camera.CFrame

                local RotationX = CFrame.fromAxisAngle(Camera.CFrame.RightVector, -MouseDelta.Y * 0.01)
                local PitchedCFrame = CFrame.new(Position) * RotationX * CFrame.new(-Position) * Camera.CFrame

                if PitchedCFrame.UpVector.Y > 0.1 then
                    Camera.CFrame = PitchedCFrame
                end
            end
        end))

        table.insert(Viewport.Connections, ViewportFrame.InputChanged:Connect(function(input)
            if not Viewport.Interactive then
                return
            end

            if input.UserInputType == Enum.UserInputType.MouseWheel then
                local ZoomAmount = input.Position.Z * 2
                Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * ZoomAmount
            end
        end))

        table.insert(Viewport.Connections, UserInputService.TouchPinch:Connect(function(touchPositions, _, _, state)
            if Library.Unloaded then
                return
            end

            if not Viewport.Interactive or not Library:MouseIsOverFrame(ViewportFrame, touchPositions[1]) then
                return
            end

            if state == Enum.UserInputState.Begin then
                Pinching = true
                Dragging = false
                LastPinchDist = (touchPositions[1] - touchPositions[2]).Magnitude
            elseif state == Enum.UserInputState.Change then
                local currentDist = (touchPositions[1] - touchPositions[2]).Magnitude
                local delta = (currentDist - LastPinchDist) * 0.1
                LastPinchDist = currentDist
                Viewport.Camera.CFrame += Viewport.Camera.CFrame.LookVector * delta
            elseif state == Enum.UserInputState.End or state == Enum.UserInputState.Cancel then
                Pinching = false
            end
        end))

        ;(Viewport.Object :: PVInstance).Parent = ViewportFrame
        if Viewport.AutoFocus then
            FocusCamera()
        end

        function Viewport:SetObject(Object: Instance, Clone: boolean?)
            assert(Object, "Object cannot be nil.")

            if Clone then
                Object = Object:Clone()
            end

            if Viewport.Object then
                Viewport.Object:Destroy()
            end

            Viewport.Object = Object
            ;(Viewport.Object :: PVInstance).Parent = ViewportFrame

            Groupbox:Resize()
        end

        function Viewport:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Viewport:Focus()
            if not Viewport.Object then
                return
            end

            FocusCamera()
        end

        function Viewport:SetCamera(Camera: Instance)
            assert(
                Camera and typeof(Camera) == "Instance" and Camera:IsA("Camera"),
                "Camera must be a valid Camera instance."
            )

            Viewport.Camera = Camera
            ViewportFrame.CurrentCamera = Camera
        end

        function Viewport:SetInteractive(Interactive: boolean)
            Viewport.Interactive = Interactive
            ViewportFrame.Active = Interactive
        end

        function Viewport:SetVisible(Visible: boolean)
            Viewport.Visible = Visible

            Holder.Visible = Viewport.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Viewport.Holder = Holder
        table.insert(Groupbox.Elements, Viewport)

        Options[Idx] = Viewport

        function Viewport:Destroy()
            Viewport.Destroyed = true

            if Viewport.Connections then
                for _, Connection in Viewport.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Viewport)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Viewport
    end

    function Funcs:AddImage(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Image)

        local Groupbox = self
        local Container = Groupbox.Container

        local Image = {
            Connections = {},
            Destroyed = false,

            Image = Info.Image,
            Color = Info.Color,
            RectOffset = Info.RectOffset,
            RectSize = Info.RectSize,
            Height = Info.Height,
            ScaleType = Info.ScaleType,
            Transparency = Info.Transparency,
            BackgroundTransparency = Info.BackgroundTransparency,

            Visible = Info.Visible,
            Type = "Image",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Image.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            BackgroundTransparency = Image.BackgroundTransparency,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local ImageProperties = {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            ImageTransparency = Image.Transparency,
            ImageColor3 = Image.Color,
            ScaleType = Image.ScaleType,
            Parent = Box,
        }

        local Icon = Library:GetCustomIcon(Image.Image)
        assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        ImageProperties.Image = Icon.Url
        ImageProperties.ImageRectOffset = Icon.ImageRectOffset
        ImageProperties.ImageRectSize = Icon.ImageRectSize

        local ImageLabel = New("ImageLabel", ImageProperties)

        function Image:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Image.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Image:SetImage(NewImage: string)
            assert(typeof(NewImage) == "string", "Image must be a string.")

            local Icon = Library:GetCustomIcon(NewImage)
            assert(Icon, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            Image.RectOffset = Icon.ImageRectOffset
            Image.RectSize = Icon.ImageRectSize

            Library:ApplyLucideIcon(ImageLabel, Icon)
            Image.Image = Icon.Url
        end

        function Image:SetColor(Color: Color3)
            assert(typeof(Color) == "Color3", "Color must be a Color3 value.")

            ImageLabel.ImageColor3 = Color
            Image.Color = Color
        end

        function Image:SetRectOffset(RectOffset: Vector2)
            assert(typeof(RectOffset) == "Vector2", "RectOffset must be a Vector2 value.")

            ImageLabel.ImageRectOffset = RectOffset
            Image.RectOffset = RectOffset
        end

        function Image:SetRectSize(RectSize: Vector2)
            assert(typeof(RectSize) == "Vector2", "RectSize must be a Vector2 value.")

            ImageLabel.ImageRectSize = RectSize
            Image.RectSize = RectSize
        end

        function Image:SetScaleType(ScaleType: Enum.ScaleType)
            assert(
                typeof(ScaleType) == "EnumItem" and ScaleType:IsA("ScaleType"),
                "ScaleType must be a valid Enum.ScaleType."
            )

            ImageLabel.ScaleType = ScaleType
            Image.ScaleType = ScaleType
        end

        function Image:SetTransparency(Transparency: number)
            assert(typeof(Transparency) == "number", "Transparency must be a number between 0 and 1.")
            assert(Transparency >= 0 and Transparency <= 1, "Transparency must be between 0 and 1.")

            ImageLabel.ImageTransparency = Transparency
            Image.Transparency = Transparency
        end

        function Image:SetVisible(Visible: boolean)
            Image.Visible = Visible

            Holder.Visible = Image.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Image.Holder = Holder
        table.insert(Groupbox.Elements, Image)

        Options[Idx] = Image

        function Image:Destroy()
            Image.Destroyed = true

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Image)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Image
    end

    function Funcs:AddPlayerInfo(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.PlayerInfo)

        local Groupbox = self
        local PlayerInfo = CreatePlayerCard(Info, Groupbox.Container, true, PLAYER_CARD_NO_INSET, function()
            Groupbox:Resize()
        end)

        Groupbox:Resize()

        table.insert(Groupbox.Elements, PlayerInfo)
        Options[Idx] = PlayerInfo

        function PlayerInfo:Destroy()
            PlayerInfo.Destroyed = true

            for _, Connection in PlayerInfo.Connections do
                Connection:Disconnect()
            end

            if PlayerInfo.Holder then
                PlayerInfo.Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, PlayerInfo)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return PlayerInfo
    end

    function Funcs:AddVideo(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.Video)

        local Groupbox = self
        local Container = Groupbox.Container

        local Video = {
            Connections = {},
            Destroyed = false,

            Video = Info.Video,
            Looped = Info.Looped,
            Playing = Info.Playing,
            Volume = Info.Volume,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "Video",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Video.Visible,
            Parent = Container,
        })

        local Box = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "MainColor",
            BorderColor3 = "OutlineColor",
            BorderSizePixel = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 3),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 4),
            Parent = Box,
        })

        local VideoFrameInstance = New("VideoFrame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Video = Video.Video,
            Looped = Video.Looped,
            Volume = Video.Volume,
            Parent = Box,
        })

        VideoFrameInstance.Playing = Video.Playing

        function Video:SetHeight(Height: number)
            assert(Height > 0, "Height must be greater than 0.")

            Video.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Video:SetVideo(NewVideo: string)
            assert(typeof(NewVideo) == "string", "Video must be a string.")

            VideoFrameInstance.Video = NewVideo
            Video.Video = NewVideo
        end

        function Video:SetLooped(Looped: boolean)
            assert(typeof(Looped) == "boolean", "Looped must be a boolean.")

            VideoFrameInstance.Looped = Looped
            Video.Looped = Looped
        end

        function Video:SetVolume(Volume: number)
            assert(typeof(Volume) == "number", "Volume must be a number between 0 and 10.")

            VideoFrameInstance.Volume = Volume
            Video.Volume = Volume
        end

        function Video:SetPlaying(Playing: boolean)
            assert(typeof(Playing) == "boolean", "Playing must be a boolean.")

            VideoFrameInstance.Playing = Playing
            Video.Playing = Playing
        end

        function Video:Play()
            VideoFrameInstance.Playing = true
            Video.Playing = true
        end

        function Video:Pause()
            VideoFrameInstance.Playing = false
            Video.Playing = false
        end

        function Video:SetVisible(Visible: boolean)
            Video.Visible = Visible

            Holder.Visible = Video.Visible
            Groupbox:Resize()
        end

        Groupbox:Resize()

        Video.Holder = Holder
        Video.VideoFrame = VideoFrameInstance
        table.insert(Groupbox.Elements, Video)

        Options[Idx] = Video

        function Video:Destroy()
            Video.Destroyed = true

            if Video.Connections then
                for _, Connection in Video.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Video)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Video
    end

    function Funcs:AddUIPassthrough(Idx, Info)
        if self.Destroyed then return nil end

        Info = Library:Validate(Info, Templates.UIPassthrough)

        local Groupbox = self
        local Container = Groupbox.Container

        assert(Info.Instance, "Instance must be provided.")
        assert(
            typeof(Info.Instance) == "Instance" and Info.Instance:IsA("GuiBase2d"),
            "Instance must inherit from GuiBase2d."
        )
        assert(typeof(Info.Height) == "number" and Info.Height > 0, "Height must be a number greater than 0.")

        local Passthrough = {
            Connections = {},
            Destroyed = false,

            Instance = Info.Instance,
            Height = Info.Height,
            Visible = Info.Visible,

            Type = "UIPassthrough",
        }

        local Holder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, Info.Height),
            Visible = Passthrough.Visible,
            Parent = Container,
        })

        Passthrough.Instance.Parent = Holder

        Groupbox:Resize()

        function Passthrough:SetHeight(Height: number)
            assert(typeof(Height) == "number" and Height > 0, "Height must be a number greater than 0.")

            Passthrough.Height = Height
            Holder.Size = UDim2.new(1, 0, 0, Height)
            Groupbox:Resize()
        end

        function Passthrough:SetInstance(Instance: Instance)
            assert(Instance, "Instance must be provided.")
            assert(
                typeof(Instance) == "Instance" and Instance:IsA("GuiBase2d"),
                "Instance must inherit from GuiBase2d."
            )

            if Passthrough.Instance then
                Passthrough.Instance.Parent = nil
            end

            Passthrough.Instance = Instance
            Passthrough.Instance.Parent = Holder
        end

        function Passthrough:SetVisible(Visible: boolean)
            Passthrough.Visible = Visible

            Holder.Visible = Passthrough.Visible
            Groupbox:Resize()
        end

        Passthrough.Holder = Holder
        table.insert(Groupbox.Elements, Passthrough)

        Options[Idx] = Passthrough

        function Passthrough:Destroy()
            Passthrough.Destroyed = true

            if Passthrough.Connections then
                for _, Connection in Passthrough.Connections do
                    Connection:Disconnect()
                end
            end

            if Holder then
                Holder:Destroy()
            end

            local ElemIdx = table.find(Groupbox.Elements, Passthrough)
            if ElemIdx then
                table.remove(Groupbox.Elements, ElemIdx)
            end

            Groupbox:Resize()
            Options[Idx] = nil
        end

        return Passthrough
    end

    function Funcs:AddDependencyBox()
        if self.Destroyed then return nil end

        local Groupbox = self
        local Container = Groupbox.Container

        local DepboxContainer
        local DepboxList

        do
            DepboxContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })

            DepboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepboxContainer,
            })
        end

        local Depbox = {
            Connections = {},
            Destroyed = false,

            Visible = false,
            Dependencies = {},

            Holder = DepboxContainer,
            Container = DepboxContainer,

            Elements = {},
            DependencyBoxes = {}
        }

        function Depbox:Resize()
            DepboxContainer.Size = UDim2.new(1, 0, 0, DepboxList.AbsoluteContentSize.Y / Library.DPIScale)
            Groupbox:Resize()
        end

        function Depbox:Update(CancelSearch)
            for _, Dependency in Depbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Disabled then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                end

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepboxContainer.Visible = false
                    Depbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepboxContainer.Visible = false
                            Depbox.Visible = false
                            return
                        end
                    end
                end
            end

            Depbox.Visible = true
            DepboxContainer.Visible = true
            if not Library.Searching then
                task.defer(function()
                    Depbox:Resize()
                end)
            elseif not CancelSearch then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        table.insert(Depbox.Connections, DepboxList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
            if not Depbox.Visible then
                return
            end

            Depbox:Resize()
        end))

        function Depbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            Depbox.Dependencies = Dependencies
            Depbox:Update()
        end

        table.insert(Depbox.Connections, DepboxContainer:GetPropertyChangedSignal("Visible"):Connect(function()
            Depbox:Resize()
        end))

        setmetatable(Depbox, BaseGroupbox)

        table.insert(Groupbox.DependencyBoxes, Depbox)
        table.insert(Library.DependencyBoxes, Depbox)

        function Depbox:Destroy()
            Depbox.Destroyed = true

            if Depbox.Connections then
                for _, Connection in Depbox.Connections do
                    Connection:Disconnect()
                end
            end

            for _, Element in Depbox.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end

            for _, SubDepbox in Depbox.DependencyBoxes do
                if SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            if DepboxContainer then
                DepboxContainer:Destroy()
            end

            local ElemIdx = table.find(Groupbox.DependencyBoxes, Depbox)
            if ElemIdx then
                table.remove(Groupbox.DependencyBoxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, Depbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return Depbox
    end

    function Funcs:AddDependencyGroupbox()
        if self.Destroyed then return nil end

        local Groupbox = self
        local Tab = Groupbox.Tab
        local BoxHolder = Groupbox.BoxHolder

        local DepGroupboxContainer
        local DepGroupboxList

        do
            DepGroupboxContainer = New("Frame", {
                BackgroundColor3 = "BackgroundColor",
                Size = UDim2.fromScale(1, 0),
                Visible = false,
                Parent = BoxHolder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = DepGroupboxContainer,
                })
            )
            Library:AddOutline(DepGroupboxContainer)

            DepGroupboxList = New("UIListLayout", {
                Padding = UDim.new(0, 8),
                Parent = DepGroupboxContainer,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 7),
                PaddingLeft = UDim.new(0, 7),
                PaddingRight = UDim.new(0, 7),
                PaddingTop = UDim.new(0, 7),
                Parent = DepGroupboxContainer,
            })
        end

        local DepGroupbox = {
            Connections = {},
            Destroyed = false,

            Visible = false,
            Dependencies = {},

            BoxHolder = BoxHolder,
            Holder = DepGroupboxContainer,
            Container = DepGroupboxContainer,

            Tab = Tab,
            Elements = {},
            DependencyBoxes = {},
        }

        function DepGroupbox:Resize()
            DepGroupboxContainer.Size = UDim2.new(1, 0, 0, (DepGroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 18)
        end

        function DepGroupbox:Update(CancelSearch)
            for _, Dependency in DepGroupbox.Dependencies do
                local Element = Dependency[1]
                local Value = Dependency[2]

                if Element.Disabled then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                end

                if Element.Type == "Toggle" and Element.Value ~= Value then
                    DepGroupboxContainer.Visible = false
                    DepGroupbox.Visible = false
                    return
                elseif Element.Type == "Dropdown" then
                    if typeof(Element.Value) == "table" then
                        if not Element.Value[Value] then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    else
                        if Element.Value ~= Value then
                            DepGroupboxContainer.Visible = false
                            DepGroupbox.Visible = false
                            return
                        end
                    end
                end
            end

            DepGroupbox.Visible = true
            if not Library.Searching then
                DepGroupboxContainer.Visible = true
                DepGroupbox:Resize()
            elseif not CancelSearch then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function DepGroupbox:SetupDependencies(Dependencies)
            for _, Dependency in Dependencies do
                assert(typeof(Dependency) == "table", "Dependency should be a table.")
                assert(Dependency[1] ~= nil, "Dependency is missing element.")
                assert(Dependency[2] ~= nil, "Dependency is missing expected value.")
            end

            DepGroupbox.Dependencies = Dependencies
            DepGroupbox:Update()
        end

        setmetatable(DepGroupbox, BaseGroupbox)

        table.insert(Tab.DependencyGroupboxes, DepGroupbox)
        table.insert(Library.DependencyBoxes, DepGroupbox :: any)

        function DepGroupbox:Destroy()
            DepGroupbox.Destroyed = true

            if DepGroupbox.Connections then
                for _, Connection in DepGroupbox.Connections do
                    Connection:Disconnect()
                end
            end

            for _, Element in DepGroupbox.Elements do
                if Element.Destroy then
                    Element:Destroy()
                end
            end

            for _, SubDepbox in DepGroupbox.DependencyBoxes do
                if SubDepbox.Destroy then
                    SubDepbox:Destroy()
                end
            end

            if DepGroupboxContainer then
                DepGroupboxContainer:Destroy()
            end

            local ElemIdx = table.find(Tab.DependencyGroupboxes, DepGroupbox)
            if ElemIdx then
                table.remove(Tab.DependencyGroupboxes, ElemIdx)
            end

            local LibIdx = table.find(Library.DependencyBoxes, DepGroupbox)
            if LibIdx then
                table.remove(Library.DependencyBoxes, LibIdx)
            end
        end

        return DepGroupbox
    end

    BaseGroupbox.__index = Funcs
    BaseGroupbox.__namecall = function(_, Key, ...)
        return Funcs[Key](...)
    end
end

function Library:SetFont(FontFace)
    if typeof(FontFace) == "EnumItem" then
        FontFace = Font.fromEnum(FontFace :: any)
    end

    Library.Scheme.Font = FontFace
    Library:UpdateColorsUsingRegistry()
end

function Library:SetBackgroundImage(Image: string | number)
    assert(typeof(Image) == "string" or typeof(Image) == "number", "Expected string/number got " .. typeof(Image))

    Library.Scheme.BackgroundImage = Image
    if Library.Window then
        Library.Window:SetBackgroundImage(Image)
    end

    Library:UpdateColorsUsingRegistry()
end

function Library:UpdateNotificationPositions(Snap: boolean?)
    local IsLeft = Library.NotifySide:lower() == "left"
    local XScale = IsLeft and 0 or 1
    local RunningY = 0

    for _, FakeBackground in NotifyOrder do
        local Data = Library.Notifications[FakeBackground]
        if not (Data and FakeBackground.Parent) then continue end

        local Target = UDim2.new(XScale, 0, 0, RunningY)
        if Snap or not Data.PositionInitialized then
            FakeBackground.Position = Target
            Data.PositionInitialized = true

        elseif FakeBackground.Position ~= Target then
            TweenService:Create(FakeBackground, Library.NotifyTweenInfo, {
                Position = Target,
            }):Play()
        end

        RunningY = RunningY + FakeBackground.AbsoluteSize.Y / Library.DPIScale + 8
    end
end

function Library:SetNotifySide(Side: string)
    Library.NotifySide = Side

    local IsLeft = Side:lower() == "left"
    if IsLeft then
        NotificationArea.AnchorPoint = Vector2.new(0, 0)
        NotificationArea.Position = UDim2.fromOffset(6, 6)
    else
        NotificationArea.AnchorPoint = Vector2.new(1, 0)
        NotificationArea.Position = UDim2.new(1, -6, 0, 6)
    end

    for FakeBackground in Library.Notifications do
        if not (FakeBackground and FakeBackground.Parent) then continue end
        FakeBackground.AnchorPoint = if IsLeft then Vector2.new(0, 0) else Vector2.new(1, 0)
    end

    if Library.UpdateNotificationPositions then
        Library:UpdateNotificationPositions(true)
    end
end

function Library:Notify(...)
    local Data = {}
    local Info = select(1, ...)

    if typeof(Info) == "table" then
        Data.Title = tostring(Info.Title)
        Data.TitleColor = Info.TitleColor

        Data.Description = tostring(Info.Description)
        Data.DescriptionColor = Info.DescriptionColor

        Data.Time = Info.Time or 5
        Data.SoundId = Info.SoundId
        Data.Steps = Info.Steps
        Data.Persist = Info.Persist

        Data.Callback = typeof(Info.Callback) == "function" and Info.Callback or nil
        Data.Closable = Info.Closable == true

        Data.Icon = Info.Icon
        Data.BigIcon = Info.BigIcon
        Data.IconColor = Info.IconColor
        Data.Type = Info.Type

        Data.Volume = tonumber(Info.Volume) or 3
    else
        Data.Description = tostring(Info)
        Data.Time = select(2, ...) or 5
        Data.SoundId = select(3, ...)
        Data.Volume = select(4, ...) or 3
    end
    Data.Destroyed = false

    local DeletedInstance = false
    local DeleteConnection = nil
    if typeof(Data.Time) == "Instance" then
        DeleteConnection = Data.Time.Destroying:Connect(function()
            DeletedInstance = true

            DeleteConnection:Disconnect()
            DeleteConnection = nil
        end)
    end

    local FakeBackground = New("Frame", {
        AnchorPoint = Library.NotifySide:lower() == "left" and Vector2.new(0, 0) or Vector2.new(1, 0),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(0, 0),
        Visible = false,
        Parent = NotificationArea,
    })

    local Holder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = "MainColor",
        Position = Library.NotifySide:lower() == "left" and UDim2.new(-1, -8, 0, 0) or UDim2.new(1, 8, 0, 0),
        Size = UDim2.new(1, 0, 0, 0),
        ZIndex = 5,
        Parent = FakeBackground,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    local ContentHolder = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 0),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = ContentHolder,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingTop = UDim.new(0, 8),
        Parent = ContentHolder,
    })

    local CloseButton
    if Data.Closable then
        CloseButton = New("ImageButton", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundTransparency = 1,
            Image = CloseIcon and CloseIcon.Url or "",
            ImageColor3 = "FontColor",
            ImageRectOffset = CloseIcon and CloseIcon.ImageRectOffset or Vector2.zero,
            ImageRectSize = CloseIcon and CloseIcon.ImageRectSize or Vector2.zero,
            ImageTransparency = 0.5,
            Position = UDim2.new(1, -8, 0, 8),
            Size = UDim2.fromOffset(14, 14),
            ZIndex = 6,
            Parent = Holder,
        })

        CloseButton.MouseEnter:Connect(function()
            TweenService:Create(CloseButton, Library.TweenInfo, {
                ImageTransparency = 0,
            }):Play()
        end)
        CloseButton.MouseLeave:Connect(function()
            TweenService:Create(CloseButton, Library.TweenInfo, {
                ImageTransparency = 0.5,
            }):Play()
        end)
        CloseButton.MouseButton1Click:Connect(function()
            Data:Destroy("user")
        end)
    end

    local ContentContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        Parent = ContentHolder,
    })

    if Data.BigIcon then
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = ContentContainer,
        })
    end

    local BigIconLabel
    if Data.BigIcon then
        local ParsedIcon = Library:GetCustomIcon(Data.BigIcon)
        if ParsedIcon then
            BigIconLabel = New("ImageLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(24, 24),
                ImageColor3 = Data.IconColor or "AccentColor",
                Parent = ContentContainer,
            })
            Library:ApplyLucideIcon(BigIconLabel, ParsedIcon)
        end
    end

    local TextContainer = New("Frame", {
        BackgroundTransparency = 1,
        AutomaticSize = Enum.AutomaticSize.XY,
        Size = UDim2.fromOffset(0, 0),
        Parent = ContentContainer,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 4),
        Parent = TextContainer,
    })

    local TitleContainer
    if Data.Title then
        TitleContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 0),
            Parent = TextContainer,
        })
    end

    local IconLabel
    if Data.Icon and TitleContainer then
        local ParsedIcon = Library:GetCustomIcon(Data.Icon)
        if ParsedIcon then
            IconLabel = New("ImageLabel", {
                BackgroundTransparency = 1,
                AnchorPoint = Vector2.new(0, 0.5),
                Position = UDim2.new(0, 0, 0.5, 1),
                Size = UDim2.fromOffset(15, 15),
                ImageColor3 = Data.IconColor or "FontColor",
                Parent = TitleContainer,
            })
            Library:ApplyLucideIcon(IconLabel, ParsedIcon)
        end
    end

    local Title
    local Desc
    local TitleX = 0
    local DescX = 0

    local TimerFill

    if Data.Title then
        Title = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            AnchorPoint = Vector2.new(0, 0.5),
            Position = UDim2.new(0, (IconLabel and 21 or 0), 0.5, 0),
            Size = UDim2.fromScale(0, 0),
            Text = Data.Title,
            TextColor3 = Data.TitleColor or "FontColor",
            TextSize = 15,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextYAlignment = Enum.TextYAlignment.Center,
            TextWrapped = true,
            Parent = TitleContainer,
        })
    end

    if Data.Description then
        Desc = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.None,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(0, 0),
            Text = Data.Description,
            TextColor3 = Data.DescriptionColor or "FontColor",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextWrapped = true,
            Parent = TextContainer,
        })
    end

    function Data:Resize()
        local ExtraWidth = BigIconLabel and 32 or 0
        local IconWidth = IconLabel and 21 or 0
        local CloseWidth = Data.Closable and 20 or 0
        local MaxTextWidth = math.max(
            40,
            (NotificationArea.AbsoluteSize.X / Library.DPIScale) - 24 - ExtraWidth - CloseWidth
        )

        if Title then
            local X, Y = Library:GetTextBounds(Title.Text, Title.FontFace, Title.TextSize, MaxTextWidth - IconWidth)
            Title.Size = UDim2.fromOffset(X, Y)
            TitleX = X + IconWidth
            TitleContainer.Size = UDim2.fromOffset(TitleX, math.max(Y, IconLabel and 16 or 0))
        end

        if Desc then
            local X, Y = Library:GetTextBounds(Desc.Text, Desc.FontFace, Desc.TextSize, MaxTextWidth)
            Desc.Size = UDim2.fromOffset(X, Y)
            DescX = X
        end

        FakeBackground.Size = UDim2.fromOffset(math.max(TitleX, DescX) + 24 + ExtraWidth + CloseWidth, 0)

        if Library.Notifications[FakeBackground] then
            task.defer(function()
                if Data.Destroyed or not FakeBackground.Parent then
                    return
                end

                Library:UpdateNotificationPositions(true)
            end)
        end
    end

    function Data:ChangeTitle(Text)
        if Title then
            Data.Title = tostring(Text)
            Title.Text = Data.Title
            Data:Resize()
        end
    end

    function Data:ChangeDescription(Text)
        if Desc then
            Data.Description = tostring(Text)
            Desc.Text = Data.Description
            Data:Resize()
        end
    end

    function Data:ChangeStep(NewStep)
        if TimerFill and Data.Steps then
            NewStep = math.clamp(NewStep or 0, 0, Data.Steps)
            TimerFill.Size = UDim2.fromScale(NewStep / Data.Steps, 1)
        end
    end

    function Data:Destroy(Reason)
        if Data.Destroyed then
            return
        end

        Reason = Reason or "script"
        Data.Destroyed = true

        if Data.Callback then
            pcall(Data.Callback, Reason)
        end

        if typeof(Data.Time) == "Instance" then
            pcall(Data.Time.Destroy, Data.Time)
        end

        if DeleteConnection then
            DeleteConnection:Disconnect()
        end

        if FakeBackground then
            local Idx = table.find(NotifyOrder, FakeBackground)
            if Idx then
                table.remove(NotifyOrder, Idx)
            end
        end

        Library:UpdateNotificationPositions()

        TweenService
            :Create(Holder, Library.NotifyTweenInfo, {
                Position = Library.NotifySide:lower() == "left" and UDim2.new(-1, -8, 0, -2) or UDim2.new(1, 8, 0, -2),
            })
            :Play()

        task.delay(Library.NotifyTweenInfo.Time, function()
            Library.Notifications[FakeBackground] = nil
            FakeBackground:Destroy()
        end)
    end

    local TimerHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 7),
        Visible = (Data.Persist ~= true and typeof(Data.Time) ~= "Instance") or typeof(Data.Steps) == "number",
        Parent = ContentHolder,
    })
    local TimerBar = New("Frame", {
        BackgroundColor3 = "BackgroundColor",
        BorderColor3 = "OutlineColor",
        BorderSizePixel = 1,
        Position = UDim2.fromOffset(0, 3),
        Size = UDim2.new(1, 0, 0, 2),
        Parent = TimerHolder,
    })
    TimerFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        Size = UDim2.fromScale(1, 1),
        Parent = TimerBar,
    })

    if typeof(Data.Time) == "Instance" then
        TimerFill.Size = UDim2.fromScale(0, 1)
    end
    if Data.SoundId then
        local SoundId = Data.SoundId
        if typeof(SoundId) == "number" then
            SoundId = string.format("rbxassetid://%d", SoundId)
        end

        New("Sound", {
            SoundId = SoundId,
            Volume = tonumber(Data.Volume) or 3,
            PlayOnRemove = true,
            Parent = SoundService,
        }):Destroy()
    end

    Data.Holder = Holder

    table.insert(NotifyOrder, FakeBackground)
    Library.Notifications[FakeBackground] = Data

    Data:Resize()

    FakeBackground.Visible = true
    TweenService:Create(Holder, Library.NotifyTweenInfo, {
        Position = UDim2.fromOffset(0, 0),
    }):Play()

    task.defer(function()
        if not Data.Destroyed then
            Library:UpdateNotificationPositions(true)
        end
    end)

    task.delay(Library.NotifyTweenInfo.Time, function()
        if Data.Persist then
            return
        elseif typeof(Data.Time) == "Instance" then
            repeat
                task.wait()
            until DeletedInstance or Data.Destroyed
        else
            TweenService
                :Create(TimerFill, TweenInfo.new(Data.Time, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut), {
                    Size = UDim2.fromScale(0, 1),
                })
                :Play()
            task.wait(Data.Time)
        end

        Data:Destroy("timer")
    end)

    Library:AddNotificationToHistory({
        Title = Data.Title,
        Description = Data.Description,
        TitleColor = Data.TitleColor,
        DescriptionColor = Data.DescriptionColor,
        Icon = Data.Icon,
        IconColor = Data.IconColor,
        Type = Data.Type,
    })

    return Data
end

function Library:CreatePopup(Info, Time)
    if typeof(Info) ~= "table" then
        Info = {
            Description = tostring(Info or ""),
            Time = Time,
        }
    else
        Info = table.clone(Info)
        if Time ~= nil then
            Info.Time = Time
        end
    end

    Info = Library:Validate(Info, Templates.Popup)

    Library.PopupCounter += 1
    local PopupId = tostring(Info.Id or ("Popup_" .. Library.PopupCounter))
    local ViewportWidth = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize.X or 800
    local MaxWidth = math.max(260, math.min(tonumber(Info.MaxWidth) or 460, ViewportWidth - 32))
    local Width = math.clamp(tonumber(Info.Width) or 360, 260, MaxWidth)

    local Accent = Info.AccentColor or "AccentColor"
    local AccentColor = typeof(Accent) == "Color3" and Accent
        or GetSchemeValue(Accent)
        or Library.Scheme.AccentColor

    local Popup = {
        Id = PopupId,
        Destroyed = false,
    }

    local PopupGui = New("ScreenGui", {
        Name = "ObsidianPopup",
        DisplayOrder = 1001,
        ResetOnSpawn = false,
        ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    })
    ParentUI(PopupGui)

    local PopupParent = PopupGui
    local Overlay
    if Info.ShowOverlay or Info.Modal then
        Overlay = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "DarkColor",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Parent = PopupGui,
        })
        PopupParent = Overlay
        TweenService:Create(Overlay, Library.TweenInfo, {
            BackgroundTransparency = math.clamp(tonumber(Info.OverlayTransparency) or 0.74, 0, 1),
        }):Play()
    end

    local Card = New("Frame", {
        Active = true,
        AnchorPoint = Info.AnchorPoint or Vector2.new(0.5, 0.5),
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundColor3 = function()
            return Library:GetBetterColor(Library.Scheme.BackgroundColor, 1)
        end,
        ClipsDescendants = true,
        Position = Info.Position or UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(Width, 0),
        ZIndex = 10,
        Parent = PopupParent,
    })
    table.insert(
        Library.Corners,
        New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius + 2), Parent = Card })
    )
    Library:AddOutline(Card)

    local CardScale = New("UIScale", {
        Scale = 0.96,
        Parent = Card,
    })
    TweenService:Create(CardScale, TweenInfo.new(0.18, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
        Scale = 1,
    }):Play()

    New("Frame", {
        BackgroundColor3 = AccentColor,
        BackgroundTransparency = 0.05,
        BorderSizePixel = 0,
        Size = UDim2.new(0, 3, 1, 0),
        ZIndex = 11,
        Parent = Card,
    })

    local Content = New("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 0),
        ZIndex = 12,
        Parent = Card,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 9),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = Content,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 14),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 12),
        Parent = Content,
    })

    local Header = New("Frame", {
        BackgroundTransparency = 1,
        LayoutOrder = 1,
        Size = UDim2.new(1, 0, 0, 24),
        ZIndex = 12,
        Parent = Content,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Parent = Header,
    })

    local ParsedIcon = Info.Icon and Library:GetCustomIcon(Info.Icon)
    local IconLabel
    if ParsedIcon then
        IconLabel = New("ImageLabel", {
            BackgroundTransparency = 1,
            Image = ParsedIcon.Url,
            ImageColor3 = Info.IconColor or AccentColor,
            ImageRectOffset = ParsedIcon.ImageRectOffset,
            ImageRectSize = ParsedIcon.ImageRectSize,
            LayoutOrder = 1,
            Size = UDim2.fromOffset(20, 20),
            ZIndex = 13,
            Parent = Header,
        })
    end

    local CloseButtonWidth = (Info.CloseButton ~= false and Info.Dismissible ~= false) and 28 or 0
    local TitleLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        Size = UDim2.new(1, -(IconLabel and 36 or 8) - CloseButtonWidth, 1, 0),
        Text = Info.Title or "Popup",
        TextColor3 = Info.TitleColor or "FontColor",
        TextSize = 17,
        TextTruncate = Enum.TextTruncate.AtEnd,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 13,
        Parent = Header,
    })

    local CloseButton
    if Info.CloseButton ~= false and Info.Dismissible ~= false then
        CloseButton = New("TextButton", {
            BackgroundColor3 = "MainColor",
            LayoutOrder = 3,
            Size = UDim2.fromOffset(24, 24),
            Text = "×",
            TextSize = 16,
            TextTransparency = 0.2,
            ZIndex = 13,
            Parent = Header,
        })
        table.insert(
            Library.Corners,
            New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = CloseButton })
        )
        Library:AddOutline(CloseButton)
    end

    local DescriptionLabel = New("TextLabel", {
        AutomaticSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        LayoutOrder = 2,
        Size = UDim2.new(1, 0, 0, 0),
        Text = Info.Description or "",
        TextColor3 = Info.DescriptionColor or "FontColor",
        TextSize = 14,
        TextTransparency = Info.DescriptionColor and 0 or 0.2,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        Visible = Info.Description ~= nil and tostring(Info.Description) ~= "",
        ZIndex = 13,
        Parent = Content,
    })

    local Actions = Info.Actions or Info.Buttons
    if typeof(Actions) == "table" and #Actions > 0 then
        local ActionsHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = 3,
            Size = UDim2.fromScale(1, 0),
            ZIndex = 13,
            Parent = Content,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Padding = UDim.new(0, 7),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ActionsHolder,
        })

        for Order, Action in ipairs(Actions) do
            if typeof(Action) ~= "table" then
                continue
            end

            local Variant = tostring(Action.Variant or (Action.Risky and "Destructive" or "Secondary"))
            local ButtonColor = "MainColor"
            local ButtonTextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                ButtonColor = AccentColor
                ButtonTextColor = Color3.new(1, 1, 1)
            elseif Variant == "Destructive" then
                ButtonColor = "DestructiveColor"
                ButtonTextColor = Color3.new(1, 1, 1)
            elseif Variant == "Ghost" then
                ButtonColor = "BackgroundColor"
            end

            local Button = New("TextButton", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundColor3 = ButtonColor,
                LayoutOrder = Action.Order or Order,
                Size = UDim2.fromOffset(0, 28),
                Text = tostring(Action.Title or Action.Text or "Action"),
                TextColor3 = ButtonTextColor,
                TextSize = 14,
                ZIndex = 14,
                Parent = ActionsHolder,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 10),
                PaddingRight = UDim.new(0, 10),
                Parent = Button,
            })
            table.insert(
                Library.Corners,
                New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = Button })
            )
            Library:AddOutline(Button)

            local BaseColor = typeof(ButtonColor) == "Color3" and ButtonColor
                or GetSchemeValue(ButtonColor)
                or Library.Scheme.MainColor
            local HoverColor = Library:GetBetterColor(BaseColor, Variant == "Ghost" and 5 or 8)

            Library:GiveSignal(Button.MouseEnter:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, { BackgroundColor3 = HoverColor }):Play()
            end))
            Library:GiveSignal(Button.MouseLeave:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, { BackgroundColor3 = BaseColor }):Play()
            end))
            Library:GiveSignal(Button.MouseButton1Click:Connect(function()
                Library:SafeCallback(Action.Callback or Action.Func, Popup)
                if Action.CloseOnClick ~= false and not Popup.Destroyed then
                    Popup:Close()
                end
            end))
        end
    end

    local TimerFill
    local AutoDismissTime = tonumber(Info.Time) or 0
    if Info.Persist ~= true and Info.AutoDismiss ~= false and AutoDismissTime > 0 then
        local TimerTrack = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0.25,
            BorderSizePixel = 0,
            LayoutOrder = 4,
            Size = UDim2.new(1, 0, 0, 2),
            ZIndex = 13,
            Parent = Content,
        })
        TimerFill = New("Frame", {
            BackgroundColor3 = AccentColor,
            BorderSizePixel = 0,
            Size = UDim2.fromScale(1, 1),
            ZIndex = 14,
            Parent = TimerTrack,
        })
    end

    function Popup:SetTitle(Title)
        TitleLabel.Text = tostring(Title or "")
    end

    function Popup:SetDescription(Description)
        local Text = tostring(Description or "")
        DescriptionLabel.Text = Text
        DescriptionLabel.Visible = Text ~= ""
    end

    function Popup:Close()
        if Popup.Destroyed then
            return
        end
        Popup.Destroyed = true
        Library.Popups[PopupId] = nil

        TweenService:Create(CardScale, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            Scale = 0.97,
        }):Play()
        TweenService:Create(Card, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
            BackgroundTransparency = 1,
        }):Play()
        if Overlay then
            TweenService:Create(Overlay, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                BackgroundTransparency = 1,
            }):Play()
        end

        task.delay(0.18, function()
            if PopupGui.Parent then
                PopupGui:Destroy()
            end
        end)
    end

    Popup.Destroy = Popup.Close
    Popup.Dismiss = Popup.Close

    if CloseButton then
        Library:GiveSignal(CloseButton.MouseButton1Click:Connect(function()
            Popup:Close()
        end))
    end

    if Overlay then
        Library:GiveSignal(Overlay.MouseButton1Click:Connect(function()
            if Info.OutsideClickDismiss ~= false and Info.Dismissible ~= false then
                Popup:Close()
            end
        end))
    end

    if TimerFill then
        TweenService:Create(TimerFill, TweenInfo.new(AutoDismissTime, Enum.EasingStyle.Linear), {
            Size = UDim2.fromScale(0, 1),
        }):Play()
        task.delay(AutoDismissTime, function()
            if not Popup.Destroyed then
                Popup:Close()
            end
        end)
    end

    Library.Popups[PopupId] = Popup
    return Popup
end

function Library:ShowPopup(Info, Time)
    return Library:CreatePopup(Info, Time)
end

Library.Popup = Library.ShowPopup
Library.AddPopup = Library.CreatePopup

function Library:AddNotificationToHistory(Entry)
    if typeof(Entry) ~= "table" then
        return
    end

    Entry.Timestamp = Entry.Timestamp or os.time()
    Entry.TimeString = Entry.TimeString or os.date("%H:%M:%S", Entry.Timestamp)

    table.insert(Library.NotificationHistory, 1, Entry)

    local Limit = math.clamp(tonumber(Library.NotificationHistoryLimit) or 30, 1, 30)
    while #Library.NotificationHistory > Limit do
        table.remove(Library.NotificationHistory)
    end

    if Library.NotificationHistoryOpen then
        Library:RefreshNotificationHistory()
    else
        Library.NotificationUnreadCount = (Library.NotificationUnreadCount or 0) + 1
        Library:UpdateNotificationBadge()
    end
end

function Library:UpdateNotificationBadge()
    local Count = Library.NotificationUnreadCount or 0
    local Text = Count > 99 and "99+" or tostring(Count)

    for _, Badge in Library.NotificationBadges do
        if Badge.Holder and Badge.Holder.Parent then
            Badge.Holder.Visible = Count > 0
            Badge.Label.Text = Text
        end
    end
end

function Library:GetNotificationHistory()
    return Library.NotificationHistory
end

function Library:ClearNotificationHistory()
    table.clear(Library.NotificationHistory)
    if Library.NotificationHistoryFrame and Library.NotificationHistoryFrame.Visible then
        Library:RefreshNotificationHistory()
    end
end

local NOTIFY_HISTORY_SIZE = Vector2.new(320, 360)
local NOTIFY_HISTORY_SLIDE = UDim2.fromOffset(0, -22)
local NotifyHistoryOpenTween = TweenInfo.new(0.24, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
local NotifyHistoryCloseTween = TweenInfo.new(0.17, Enum.EasingStyle.Quad, Enum.EasingDirection.In)

local function GetDropPanelPos(Button, Size)
    local Camera = workspace.CurrentCamera
    local Viewport = (Camera and Camera.ViewportSize) or Vector2.new(1280, 720)
    local MaxX = math.max(6, Viewport.X - Size.X - 6)
    local MaxY = math.max(6, Viewport.Y - Size.Y - 6)

    if Button and Button.Parent then
        local ButtonPos, ButtonSize = Button.AbsolutePosition, Button.AbsoluteSize
        local X = (ButtonPos.X + ButtonSize.X) - Size.X
        local Y = ButtonPos.Y + ButtonSize.Y + 10
        return UDim2.fromOffset(math.clamp(X, 6, MaxX), math.clamp(Y, 6, MaxY))
    end

    return UDim2.fromOffset(MaxX, 56)
end

local function IsGuiEffectivelyVisible(Gui)
    local Current = Gui
    while Current and Current:IsA("GuiObject") do
        if not Current.Visible then
            return false
        end
        Current = Current.Parent
    end
    return true
end

local function PickVisibleButton(Main, Mini)
    if Mini and IsGuiEffectivelyVisible(Mini) then
        return Mini
    end
    return Main
end

local function GetNotifyHistoryDefaultPos()
    return GetDropPanelPos(PickVisibleButton(Library.NotificationBell, Library.NotificationBellMini), NOTIFY_HISTORY_SIZE)
end

function Library:_BuildNotificationHistory()
    if Library.NotificationHistoryFrame then
        return
    end

    local Holder = New("CanvasGroup", {
        AnchorPoint = Vector2.new(0, 0),
        BackgroundColor3 = "BackgroundColor",
        Position = GetNotifyHistoryDefaultPos(),
        Size = UDim2.fromOffset(NOTIFY_HISTORY_SIZE.X, NOTIFY_HISTORY_SIZE.Y),
        GroupTransparency = 1,
        Visible = false,
        ZIndex = 10,
        Parent = ScreenGui,
    })
    table.insert(
        Library.Corners,
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Holder,
        })
    )
    table.insert(
        Library.Scales,
        New("UIScale", {
            Parent = Holder,
        })
    )
    Library:AddOutline(Holder)

    if Library.RegisterBackgroundTarget then
        Library:RegisterBackgroundTarget(Holder)
    end

    local HistorySearchBox = New("TextBox", {
        BackgroundColor3 = "MainColor",
        BackgroundTransparency = 0.15,
        ClearTextOnFocus = false,
        PlaceholderText = "Search notification history...",
        Position = UDim2.fromOffset(8, 7),
        Size = UDim2.new(1, -16, 0, 26),
        Text = Library.NotificationHistorySearchText or "",
        TextSize = 12,
        TextXAlignment = Enum.TextXAlignment.Left,
        ZIndex = 11,
        Parent = Holder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        Parent = HistorySearchBox,
    })
    table.insert(Library.Corners, New("UICorner", {
        CornerRadius = UDim.new(0, math.max(2, Library.CornerRadius / 2)),
        Parent = HistorySearchBox,
    }))
    Library:AddOutline(HistorySearchBox)
    Library.NotificationHistorySearchBox = HistorySearchBox
    Library:GiveSignal(HistorySearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        Library.NotificationHistorySearchText = HistorySearchBox.Text
        if Library.NotificationHistoryOpen then
            Library:RefreshNotificationHistory()
        end
    end))

    local TitleLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(12, 38),
        Size = UDim2.new(1, -24, 0, 25),
        Text = "Notification History",
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = Holder,
    })

    Library:MakeLine(Holder, {
        Position = UDim2.fromOffset(0, 68),
        Size = UDim2.new(1, 0, 0, 1),
    })

    local CloseIcon = Library:GetIcon("x")
    local CloseButton = New("TextButton", {
        AnchorPoint = Vector2.new(1, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.new(1, -8, 0, 49),
        Size = UDim2.fromOffset(20, 20),
        Text = CloseIcon and "" or "X",
        TextColor3 = "FontColor",
        TextSize = 14,
        TextTransparency = 0.35,
        ZIndex = 11,
        Parent = Holder,
    })
    local CloseImage
    if CloseIcon then
        CloseImage = New("ImageLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Image = CloseIcon.Url,
            ImageColor3 = "FontColor",
            ImageRectOffset = CloseIcon.ImageRectOffset,
            ImageRectSize = CloseIcon.ImageRectSize,
            ImageTransparency = 0.35,
            Position = UDim2.fromScale(0.5, 0.5),
            ScaleType = Enum.ScaleType.Fit,
            Size = UDim2.fromOffset(14, 14),
            ZIndex = 12,
            Parent = CloseButton,
        })
    end
    CloseButton.MouseEnter:Connect(function()
        TweenService:Create(CloseButton, Library.TweenInfo, { TextTransparency = 0 }):Play()
        if CloseImage then
            TweenService:Create(CloseImage, Library.TweenInfo, { ImageTransparency = 0 }):Play()
        end
    end)
    CloseButton.MouseLeave:Connect(function()
        TweenService:Create(CloseButton, Library.TweenInfo, { TextTransparency = 0.35 }):Play()
        if CloseImage then
            TweenService:Create(CloseImage, Library.TweenInfo, { ImageTransparency = 0.35 }):Play()
        end
    end)
    CloseButton.MouseButton1Click:Connect(function()
        Library:SetNotificationHistoryVisible(false)
    end)

    local Scroller = New("ScrollingFrame", {
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.fromScale(0, 0),
        Position = UDim2.fromOffset(0, 74),
        ScrollBarThickness = 4,
        ScrollBarImageColor3 = "AccentColor",
        Size = UDim2.new(1, 0, 1, -74),
        Parent = Holder,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 6),
        Parent = Scroller,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 8),
        PaddingLeft = UDim.new(0, 8),
        PaddingRight = UDim.new(0, 8),
        PaddingTop = UDim.new(0, 8),
        Parent = Scroller,
    })

    Library:MakeDraggable(Holder, TitleLabel, true)
    if not table.find(Library.DraggableElements, Holder) then
        table.insert(Library.DraggableElements, Holder)
    end

    Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
        if Library.Unloaded or not Library.NotificationHistoryOpen then
            return
        end
        if not IsClickInput(Input, true) then
            return
        end

        local Location = Input.Position
        if Library:MouseIsOverFrame(Holder, Location) then
            return
        end
        if Library.NotificationBell and Library:MouseIsOverFrame(Library.NotificationBell, Location) then
            return
        end
        if Library.NotificationBellMini and Library:MouseIsOverFrame(Library.NotificationBellMini, Location) then
            return
        end

        Library:SetNotificationHistoryVisible(false)
    end))

    Library.NotificationHistoryFrame = Holder
    Library.NotificationHistoryContainer = Scroller
    Library.NotificationHistoryRestPos = Holder.Position
end

function Library:RefreshNotificationHistory()
    Library:_BuildNotificationHistory()

    local Scroller = Library.NotificationHistoryContainer
    local Search = string.lower(string.gsub(Library.NotificationHistorySearchText or "", "^%s*(.-)%s*$", "%1"))
    for _, Child in Scroller:GetChildren() do
        if not (Child:IsA("UIListLayout") or Child:IsA("UIPadding")) then
            Child:Destroy()
        end
    end

    if #Library.NotificationHistory == 0 then
        New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 24),
            Text = "No notifications yet.",
            TextColor3 = "FontColor",
            TextTransparency = 0.4,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Scroller,
        })
        return
    end

    local ClipboardIcon = Library:GetIcon("copy")
    local ClipboardCheckIcon = Library:GetIcon("clipboard-check") or Library:GetIcon("check")
    local SuccessColor = Library.NotificationTypeColors.Success or Color3.fromRGB(96, 216, 118)
    local Clipboard = (setclipboard or (typeof(toclipboard) == "function" and toclipboard) or (typeof(writeclipboard) == "function" and writeclipboard))

    local MatchingCount = 0
    if Search ~= "" then
        for _, Entry in Library.NotificationHistory do
            local Haystack = string.lower(table.concat({
                tostring(Entry.Title or ""),
                tostring(Entry.Description or ""),
                tostring(Entry.Type or ""),
                tostring(Entry.TimeString or ""),
            }, " "))
            if TryFuzzyMatch(Haystack, Search) then
                MatchingCount += 1
                if MatchingCount >= 30 then
                    break
                end
            end
        end
        if MatchingCount == 0 then
            New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 24),
                Text = "No matching notifications.",
                TextColor3 = "FontColor",
                TextTransparency = 0.4,
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Scroller,
            })
            return
        end
    end

    local Displayed = 0
    for _, Entry in Library.NotificationHistory do
        if Search ~= "" then
            local Haystack = string.lower(table.concat({
                tostring(Entry.Title or ""),
                tostring(Entry.Description or ""),
                tostring(Entry.Type or ""),
                tostring(Entry.TimeString or ""),
            }, " "))
            if not TryFuzzyMatch(Haystack, Search) then
                continue
            end
        end

        Displayed += 1
        if Displayed > 30 then
            break
        end

        local Card = New("TextButton", {
            AutomaticSize = Enum.AutomaticSize.Y,
            AutoButtonColor = false,
            BackgroundColor3 = "MainColor",
            Size = UDim2.new(1, 0, 0, 0),
            Text = "",
            Parent = Scroller,
        })
        New("UICorner", {
            CornerRadius = UDim.new(0, Library.CornerRadius),
            Parent = Card,
        })
        Library:AddOutline(Card)

        local Content = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            Parent = Card,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 2),
            Parent = Content,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 6),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 24),
            PaddingTop = UDim.new(0, 6),
            Parent = Content,
        })

        local CopyImage
        if ClipboardIcon then
            CopyImage = New("ImageLabel", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Image = ClipboardIcon.Url,
                ImageColor3 = "FontColor",
                ImageRectOffset = ClipboardIcon.ImageRectOffset,
                ImageRectSize = ClipboardIcon.ImageRectSize,
                ImageTransparency = 0.55,
                Position = UDim2.new(1, -7, 0, 7),
                Size = UDim2.fromOffset(13, 13),
                ZIndex = 6,
                Parent = Card,
            })
        end

        local CopiedLabel = New("TextLabel", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -24, 0, 5),
            Size = UDim2.fromOffset(50, 14),
            Text = "Copied!",
            TextColor3 = SuccessColor,
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Right,
            TextTransparency = 1,
            ZIndex = 6,
            Parent = Card,
        })

        Library:AddTooltip("Click to copy", nil, Card)
        Card.MouseEnter:Connect(function()
            if CopyImage then
                TweenService:Create(CopyImage, Library.TweenInfo, { ImageTransparency = 0.1 }):Play()
            end
        end)
        Card.MouseLeave:Connect(function()
            if CopyImage then
                TweenService:Create(CopyImage, Library.TweenInfo, { ImageTransparency = 0.55 }):Play()
            end
        end)
        Card.MouseButton1Click:Connect(function()
            local Parts = {}
            if Entry.TimeString then
                table.insert(Parts, string.format("[%s]", tostring(Entry.TimeString)))
            end
            if Entry.Title and Entry.Title ~= "nil" then
                table.insert(Parts, tostring(Entry.Title))
            end
            if Entry.Description and Entry.Description ~= "nil" then
                table.insert(Parts, tostring(Entry.Description))
            end
            local Text = table.concat(Parts, "\n")

            local Ok = Clipboard ~= nil
            if Ok then
                Ok = pcall(Clipboard, Text)
            end

            if CopyImage then
                if Ok and ClipboardCheckIcon then
                    CopyImage.Image = ClipboardCheckIcon.Url
                    CopyImage.ImageRectOffset = ClipboardCheckIcon.ImageRectOffset
                    CopyImage.ImageRectSize = ClipboardCheckIcon.ImageRectSize
                end
                CopyImage.ImageColor3 = Ok and SuccessColor or (Library.NotificationTypeColors.Error or Color3.fromRGB(255, 76, 76))
                CopyImage.ImageTransparency = 0

                CopyImage.Size = UDim2.fromOffset(9, 9)
                TweenService:Create(CopyImage, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                    Size = UDim2.fromOffset(13, 13),
                }):Play()
            end

            CopiedLabel.Text = Ok and "Copied!" or "No clipboard"
            CopiedLabel.TextColor3 = Ok and SuccessColor or (Library.NotificationTypeColors.Error or Color3.fromRGB(255, 76, 76))
            CopiedLabel.TextTransparency = 0
            CopiedLabel.Position = UDim2.new(1, -24, 0, 9)
            TweenService:Create(CopiedLabel, TweenInfo.new(0.22, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {
                Position = UDim2.new(1, -24, 0, 5),
            }):Play()
            TweenService:Create(CopiedLabel, TweenInfo.new(0.9, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {
                TextTransparency = 1,
            }):Play()

            task.delay(0.9, function()
                if CopyImage and CopyImage.Parent then
                    if ClipboardIcon then
                        CopyImage.Image = ClipboardIcon.Url
                        CopyImage.ImageRectOffset = ClipboardIcon.ImageRectOffset
                        CopyImage.ImageRectSize = ClipboardIcon.ImageRectSize
                    end
                    CopyImage.ImageColor3 = Library.Scheme.FontColor
                    TweenService:Create(CopyImage, Library.TweenInfo, { ImageTransparency = 0.55 }):Play()
                end
            end)
        end)

        local Header = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            Parent = Content,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = Header,
        })
        New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Size = UDim2.new(0, 0, 1, 0),
            Text = string.format("[%s]", tostring(Entry.TimeString or "")),
            TextColor3 = "AccentColor",
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Header,
        })
        if Entry.Type then
            New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.new(0, 0, 1, 0),
                Text = string.upper(tostring(Entry.Type)),
                TextColor3 = Library.NotificationTypeColors[Entry.Type] or "FontColor",
                TextSize = 12,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Header,
            })
        end

        if Entry.Title and Entry.Title ~= "nil" then
            New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                Text = tostring(Entry.Title),
                TextColor3 = Entry.TitleColor or "FontColor",
                TextSize = 15,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Content,
            })
        end

        if Entry.Description and Entry.Description ~= "nil" then
            New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.new(1, 0, 0, 0),
                Text = tostring(Entry.Description),
                TextColor3 = Entry.DescriptionColor or "FontColor",
                TextSize = 14,
                TextWrapped = true,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Content,
            })
        end
    end
end

function Library:SetNotificationHistoryVisible(Visible: boolean)
    Library:_BuildNotificationHistory()

    local Frame = Library.NotificationHistoryFrame
    Visible = Visible and true or false

    if Library.NotificationHistoryOpen == Visible then
        return
    end
    Library.NotificationHistoryOpen = Visible

    Library._NotifHistoryAnim = (Library._NotifHistoryAnim or 0) + 1
    local AnimId = Library._NotifHistoryAnim

    if Visible then
        Library:RefreshNotificationHistory()
        Library.NotificationUnreadCount = 0
        Library:UpdateNotificationBadge()

        local RestPos = GetNotifyHistoryDefaultPos()
        Library.NotificationHistoryRestPos = RestPos
        Frame.Position = RestPos + NOTIFY_HISTORY_SLIDE
        Frame.GroupTransparency = 1
        Frame.Visible = true

        TweenService:Create(Frame, NotifyHistoryOpenTween, {
            Position = RestPos,
            GroupTransparency = 0,
        }):Play()
    else
        local RestPos = Frame.Position

        TweenService:Create(Frame, NotifyHistoryCloseTween, {
            Position = RestPos + NOTIFY_HISTORY_SLIDE,
            GroupTransparency = 1,
        }):Play()

        task.delay(NotifyHistoryCloseTween.Time, function()
            if Library._NotifHistoryAnim == AnimId and not Library.NotificationHistoryOpen and Frame and Frame.Parent then
                Frame.Visible = false
            end
        end)
    end
end

function Library:ToggleNotificationHistory()
    Library:_BuildNotificationHistory()
    Library:SetNotificationHistoryVisible(not Library.NotificationHistoryOpen)
end

function Library:CreateWindow(WindowInfo)
    WindowInfo = Library:Validate(WindowInfo, Templates.Window)
    local ViewportSize: Vector2 = workspace.CurrentCamera.ViewportSize
    if RunService:IsStudio() and ViewportSize.X <= 5 and ViewportSize.Y <= 5 then
        repeat
            ViewportSize = workspace.CurrentCamera.ViewportSize
            task.wait()
        until ViewportSize.X > 5 and ViewportSize.Y > 5
    end

    local MaxX = ViewportSize.X - 64
    local MaxY = ViewportSize.Y - 64

    Library.OriginalMinSize =
        Vector2.new(math.min(Library.OriginalMinSize.X, MaxX), math.min(Library.OriginalMinSize.Y, MaxY))
    Library.MinSize = Vector2.new(math.min(WindowInfo.MinContainerWidth, MaxX), Library.OriginalMinSize.Y)

    WindowInfo.Size = UDim2.fromOffset(
        math.clamp(WindowInfo.Size.X.Offset, Library.MinSize.X, MaxX),
        math.clamp(WindowInfo.Size.Y.Offset, Library.MinSize.Y, MaxY)
    )
    if typeof(WindowInfo.Font) == "EnumItem" then
        WindowInfo.Font = Font.fromEnum(WindowInfo.Font :: any)
    end
    WindowInfo.CornerRadius = math.min(WindowInfo.CornerRadius, 20)

    local TabButtonsStyle = WindowInfo.TabButtonsStyle

    --// "Top" puts the tab pills in a row under the title bar (content goes full
    --// width); anything else keeps the original left sidebar column.
    local IsTopTabs = typeof(WindowInfo.TabPlacement) == "string"
        and WindowInfo.TabPlacement:lower() == "top"

    --// Old Naming \\--
    if WindowInfo.Compact ~= nil then
        WindowInfo.SidebarCompacted = WindowInfo.Compact
    end
    if WindowInfo.SidebarMinWidth ~= nil then
        WindowInfo.MinSidebarWidth = WindowInfo.SidebarMinWidth
    end
    WindowInfo.MinSidebarWidth = math.max(64 + TabButtonsStyle.Padding * 2, WindowInfo.MinSidebarWidth)
    --// The compact width is used exactly as configured (fixed), not raised by padding
    WindowInfo.SidebarCollapseThreshold = math.clamp(WindowInfo.SidebarCollapseThreshold, 0.1, 0.9)
    WindowInfo.CompactWidthActivation = math.max(40 + TabButtonsStyle.Padding * 2, WindowInfo.CompactWidthActivation)
    WindowInfo.SnapDistance = math.max(0, WindowInfo.SnapDistance)
    WindowInfo.SnapMargin = math.max(0, WindowInfo.SnapMargin)

    Library.CornerRadius = WindowInfo.CornerRadius
    Library:SetNotifySide(WindowInfo.NotifySide)
    Library.Scheme.Font = WindowInfo.Font
    Library.ToggleKeybind = WindowInfo.ToggleKeybind
    Library.GlobalSearch = WindowInfo.GlobalSearch

    Library.Animations = WindowInfo.Animations
    Library.TabTransitionInfo = TweenInfo.new(
        math.max(0, WindowInfo.TabTransitionTime or 0.22),
        Enum.EasingStyle.Quad,
        Enum.EasingDirection.Out
    )
    Library.TabSwipeOffset = math.max(1, WindowInfo.TabSwipeOffset or 26)
    Library.TabSwipeFrom = WindowInfo.TabSwipeFrom or "right"

    local IsDefaultSearchbarSize = WindowInfo.SearchbarSize == UDim2.fromScale(1, 1)
    local MainFrame
    local DividerLine
    local TitleHolder
    local WindowTitle
    local WindowIcon
    local RightWrapper
    local SearchBox
    local CurrentTabInfo
    local CurrentTabLabel
    local CurrentTabDescription
    local ResizeButton
    local Tabs
    local Container
    local BackgroundImage
    local HasBackgroundImage = false
    local BottomBackground
    local GlowImage
    local GlowGradientInstance
    local GlowConfig = {
        Enabled = false,
        Transparency = 0.22,
        Radius = 5,
        UseAccent = true,
        Color = typeof(WindowInfo.GlowColor) == "Color3"
            and WindowInfo.GlowColor
            or Color3.fromRGB(255, 45, 45),
        Gradient = WindowInfo.GlowGradient ~= false,
        ColorSequence = typeof(WindowInfo.GlowColorSequence) == "ColorSequence"
            and WindowInfo.GlowColorSequence
            or ColorSequence.new({
                ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 45, 45)),
                ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
            }),
        Rotation = tonumber(WindowInfo.GlowGradientRotation) or 45,
    }
    local ShadowImage
    local ShadowConfig = {
        Enabled = WindowInfo.Shadow ~= false,
        Transparency = typeof(WindowInfo.ShadowTransparency) == "number" and WindowInfo.ShadowTransparency or 0.55,
        Size = typeof(WindowInfo.ShadowSize) == "number" and WindowInfo.ShadowSize or 22,
        Offset = typeof(WindowInfo.ShadowOffset) == "Vector2" and WindowInfo.ShadowOffset or Vector2.new(0, 6),
        Color = WindowInfo.ShadowColor or "DarkColor",
    }
    local GradientFrame
    local GradientEnabled = false
    local TransparentGUI = false
    local Minimized = false
    local ApplyWindowVisibility

    local MiniFrame
    local MiniSubtitle
    local MiniBody
    local MiniFooterHolder
    local MiniFooter
    local MiniLabels = {}
    local MiniSubtitleExplicit = (WindowInfo.MinimizedSubtitle or "") ~= ""
    local BackgroundVideoFrame
    local FullscreenBackdrop
    local FooterLabel
    local TagsHolder
    local FooterSegments = {}
    local TopBar
    local WindowSnapConfig = {
        Enabled = WindowInfo.Snapping,
        Distance = WindowInfo.SnapDistance,
        Margin = WindowInfo.SnapMargin,
        AvoidCoreGui = WindowInfo.SnapAvoidCoreGui,
    }

    --// Fixed tab column width. On very small windows it may shrink, but it
    --// never takes more room than the content area's minimum allows
    local InitialLeftWidth = math.clamp(
        WindowInfo.SidebarWidth,
        WindowInfo.SidebarCompactWidth,
        math.max(WindowInfo.SidebarCompactWidth, WindowInfo.Size.X.Offset - WindowInfo.MinContainerWidth - 1)
    )
    local IsCompact = WindowInfo.SidebarCompacted and not IsTopTabs
    local LastExpandedWidth = InitialLeftWidth

    --// The startup splash (the icon-only square shown first). The window's
    --// glow follows it; its shadow and contents never do
    local SplashFrame
    local SplashIcon
    local SplashTitle
    local SplashStrokes

    --// Startup splash: a dedicated, self-contained overlay. The main window
    --// itself is never resized, hidden or otherwise mutated mid-flight. It
    --// appears in the middle of the screen as an icon-only square for two
    --// seconds, stretches only to the right over one second while the window
    --// name fades in, then one second later grows into the exact window rect
    --// and swaps directly into the real window. A failure here can never
    --// affect the main UI. The splash inherits the window's glow/shadow. \\--
    local SplashState = WindowInfo.Splash and 0 or 3 -- 0 = not started, 1 = splash playing, 3 = done
    local SplashHoldTime = 2 -- hold the icon-only square
    local SplashTitleFadeTime = 1 -- stretch into the icon+title pill
    local SplashTitleHoldTime = 1 -- hold the pill before the window reveal
    local SplashExpandTime = 0.8 -- expand the splash into the window rect
    local SplashTitleTweenInfo = TweenInfo.new(SplashTitleFadeTime, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local SplashExpandInfo = TweenInfo.new(SplashExpandTime, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    --// Splash debug logging (only useful while diagnosing behavior in executors)
    local function SplashLog(...)
        local parts = {...}
        for i = 1, #parts do
            parts[i] = tostring(parts[i])
        end
        print("[splash] " .. table.concat(parts, " "))
    end
    --// Gate frame covering the real window during the reveal. Blocks every
    --// pointer click on the window's UI (toggles, tabs, buttons, ...) until
    --// the expansion animation finishes.
    local SplashGate
    --// Pixels the typed-in name starts offset to the right, before sliding left
    local SplashTextSlideOffset = 12
    --// Vertically lift the splash a little above the optical
    --// centre so it doesn't sit squarely dead centre
    local SplashVerticalNudge = 48

    --// The name shown on the splash overlay only. Defaults to the window's
    --// own title, but WindowInfo.SplashTitle lets scripts override it
    local SplashTitleText = WindowInfo.SplashTitle and tostring(WindowInfo.SplashTitle)
        or tostring(WindowInfo.Title or "")

    local function SplashTargetCenter(): Vector2
        local Cam = workspace.CurrentCamera
        local Vp = Cam and Cam.ViewportSize or Vector2.new(1920, 1080)
        if WindowInfo.Center then
            return Vector2.new(Vp.X * 0.5, Vp.Y * 0.5 - SplashVerticalNudge)
        end
        local Pos = WindowInfo.Position
        return Vector2.new(
            Pos.X.Scale * Vp.X + Pos.X.Offset + WindowInfo.Size.X.Offset * 0.5,
            Pos.Y.Scale * Vp.Y + Pos.Y.Offset + WindowInfo.Size.Y.Offset * 0.5 - SplashVerticalNudge
        )
    end

    local function SplashWindowPosition(): Vector2
        local Cam = workspace.CurrentCamera
        local Vp = Cam and Cam.ViewportSize or Vector2.new(1920, 1080)
        if WindowInfo.Center then
            return Vector2.new(
                math.floor((Vp.X - WindowInfo.Size.X.Offset) * 0.5),
                math.floor((Vp.Y - WindowInfo.Size.Y.Offset) * 0.5)
            )
        end
        local Pos = WindowInfo.Position
        return Vector2.new(
            math.floor(Pos.X.Scale * Vp.X + Pos.X.Offset),
            math.floor(Pos.Y.Scale * Vp.Y + Pos.Y.Offset)
        )
    end

    local function BuildStartupSplash()
        if SplashFrame then
            return
        end

        local IconPx = math.floor(math.max(WindowInfo.IconSize.X.Offset, WindowInfo.IconSize.Y.Offset) * 1.45)
        local Side = math.max(64, IconPx + 26)
        --// The square starts in the middle; every phase then grows rightwards
        local Center = SplashTargetCenter()

        --// The square appears in the middle of the screen, then grows
        --// rightwards and downwards into the window's rect
        SplashFrame = New("Frame", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
            end,
            ClipsDescendants = true,
            Name = "StartupSplash",
            Position = UDim2.fromOffset(math.floor(Center.X - Side * 0.5), math.floor(Center.Y - Side * 0.5)),
            Size = UDim2.fromOffset(Side, Side),
            Parent = ScreenGui,
        })
        SplashLog("build complete: side =", Side, "Icon =", tostring(WindowInfo.Icon), "pos =", math.floor(Center.X - Side * 0.5), math.floor(Center.Y - Side * 0.5))
        New("UICorner", {
            CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
            Parent = SplashFrame,
        })
        local OutlineStroke, ShadowStroke = Library:AddOutline(SplashFrame)
        SplashStrokes = { OutlineStroke, ShadowStroke }

        --// Fixed, manually laid out: the icon stays anchored in place while
        --// the frame grows rightwards so the title can slide in
        if WindowInfo.Icon then
            SplashIcon = New("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(Side * 0.5, Side * 0.5),
                Size = UDim2.fromOffset(IconPx, IconPx),
                Parent = SplashFrame,
            })
            local GetIconOk, IconData = pcall(Library.GetCustomIcon, Library, WindowInfo.Icon)
            if GetIconOk then
                Library:ApplyLucideIcon(SplashIcon, IconData)
            end
        else
            SplashIcon = New("TextLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(Side * 0.5, Side * 0.5),
                Size = UDim2.fromOffset(IconPx, IconPx),
                Text = #SplashTitleText > 0 and SplashTitleText:sub(1, 1) or "?",
                TextScaled = true,
                Parent = SplashFrame,
            })
        end

        --// Title hidden until the name-reveal phase; positioned absolutely
        SplashTitle = New("TextLabel", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(Side * 0.5, Side * 0.5),
            Size = UDim2.new(0, 100, 0, 48),
            Text = SplashTitleText,
            TextSize = 20,
            TextTransparency = 1,
            Visible = false,
            Parent = SplashFrame,
        })

        Library:MakeDraggable(SplashFrame, SplashFrame, true, true)
    end

    --// Phase 2: stretch the square while the window name is typed in character
    --// by character. The pill grows symmetrically around the screen centre so
    --// the splash stays centred the whole time; the icon+title group stays
    --// horizontally centred inside it. \\--
    local function PlayStartupSplashTitlePhase()
        SplashLog("2a: entering Phase 2, SplashFrame is:", tostring(SplashFrame and SplashFrame.Parent ~= nil))
        if not (SplashFrame and SplashFrame.Parent) then
            SplashLog("2b: SplashFrame missing, aborting")
            return
        end
        SplashLog("2c: Icon is:", tostring(SplashIcon ~= nil), "Title label is:", tostring(SplashTitle ~= nil))
        SplashLog("2d: SplashTitleText is:", SplashTitleText)
        SplashLog("2d2: typeof(SplashTitleText) =", tostring(typeof(SplashTitleText)))
        local FontType = tostring(Library.Scheme.Font and typeof(Library.Scheme.Font) or "nil")
        SplashLog("2d3: Scheme.Font typeof =", FontType)

        --// Natural width of the title (fallback to an estimate if needed)
        local TitleWidth
        local BoundsOk, Bounds = pcall(Library.GetTextBounds, Library, SplashTitleText, Library.Scheme.Font, 20, 10000)
        if BoundsOk and type(Bounds) == "number" then
            SplashLog("2e: GetTextBounds returned", tostring(Bounds))
            TitleWidth = math.floor(Bounds)
        else
            SplashLog("2f: GetTextBounds failed (BoundsOk=", tostring(BoundsOk), " type(Bounds)=", tostring(type(Bounds)), ") falling back")
            local RawTitleOk, RawTitle = pcall(tostring, SplashTitleText)
            if not RawTitleOk or typeof(RawTitle) ~= "string" then
                RawTitle = ""
            end
            SplashLog("2g: tostring result =", RawTitle, "# =", #RawTitle)
            TitleWidth = math.floor(#RawTitle * 11)
        end
        TitleWidth = math.max(8, TitleWidth)

        local Width = SplashFrame.Size.X.Offset
        local Height = SplashFrame.Size.Y.Offset
        local LeftX = SplashFrame.Position.X.Offset
        local TopY = SplashFrame.Position.Y.Offset
        local CenterX = LeftX + Width * 0.5
        local IconWidth = SplashIcon and SplashIcon.Size.X.Offset or 30
        local PillWidth = math.clamp(math.floor(IconWidth + 8 + TitleWidth + 32), Width, WindowInfo.Size.X.Offset)

        --// Grow both edges around the centre so the splash stays centred
        local StartX = math.floor(CenterX - PillWidth * 0.5)
        local ContentW = IconWidth + 8 + TitleWidth
        local GroupStart = math.floor((PillWidth - ContentW) * 0.5)
        local IconCenterX = GroupStart + IconWidth * 0.5
        local TitleCenterX = GroupStart + IconWidth + 8 + TitleWidth * 0.5
        local CenterY = SplashFrame.Size.Y.Offset * 0.5

        if SplashTitle then
            SplashTitle.Visible = true
            --// Typewriter reveal: one character at a time, like being typed.
            --// Rich text is suspended mid-type so markup never flickers; it
            --// is restored once the full name has been typed.
            SplashTitle.RichText = false
            SplashTitle.TextTransparency = 0
            SplashTitle.Text = ""
            SplashTitle.Size = UDim2.new(0, TitleWidth, 0, 48)
            --// Start slightly to the right, then slide left into place as it types
            SplashTitle.Position = UDim2.fromOffset(TitleCenterX + SplashTextSlideOffset, CenterY)
            TweenService:Create(SplashTitle, SplashTitleTweenInfo, {
                Position = UDim2.fromOffset(TitleCenterX, CenterY),
            }):Play()

            task.spawn(function()
                SplashLog("2h: entering typewriter thread. typeof(SplashTitleText)=", tostring(typeof(SplashTitleText)))
                local FullTextOk, FullText = pcall(tostring, SplashTitleText)
                if not FullTextOk or typeof(FullText) ~= "string" then
                    FullText = ""
                end
                local Delay = math.max(0.02, math.min(0.055, (SplashTitleFadeTime * 0.85) / math.max(#FullText, 1)))
                for Index = 1, #FullText do
                    if not (SplashTitle and SplashTitle.Parent) then
                        return
                    end
                    local Wrote = pcall(function()
                        SplashTitle.Text = FullText:sub(1, Index)
                    end)
                    if not Wrote then
                        return
                    end
                    task.wait(Delay)
                end
                pcall(function()
                    SplashTitle.RichText = true
                    SplashTitle.Text = FullText
                end)
            end)
        end
        if SplashIcon then
            TweenService:Create(SplashIcon, SplashTitleTweenInfo, {
                Position = UDim2.fromOffset(IconCenterX, CenterY),
            }):Play()
        end
        --// Stretch both edges around the centre so the splash stays centred
        TweenService:Create(SplashFrame, SplashTitleTweenInfo, {
            Position = UDim2.fromOffset(StartX, TopY),
            Size = UDim2.fromOffset(PillWidth, Height),
        }):Play()
    end

    --// Phase 3: expand the real window from the pill rect to its final size.
    --// MainFrame only - contents are the real ones, identical to the main
    --// window at every moment of the expansion (revealed by clipping). The
    --// splash shell dissolves into the same spot it came from. \\--
    local function ExpandStartupSplashIntoWindow()
        if not (SplashFrame and SplashFrame.Parent) then
            return
        end
        if not (MainFrame and MainFrame.Parent) then
            ShowStartupSplashFallback()
            return
        end
        if not Library.Toggled or Minimized then
            --// User closed the window during the splash; vanish it silently
            DismissStartupSplash()
            return
        end

        local FullWidth = WindowInfo.Size.X.Offset
        local FullHeight = WindowInfo.Size.Y.Offset
        local WindowPos = SplashWindowPosition()
        local FadeInfo = TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

        local ExpandOk, ExpandErr = pcall(function()
            --// Keep the real window clipped while it grows so off-rect
            --// content stays hidden until the expansion reaches it
            MainFrame.ClipsDescendants = true

            --// Pick up the splash's current rect, then grow into the final one
            local StartPos = SplashFrame.Position
            local Cam = workspace.CurrentCamera
            local Vp = Cam and Cam.ViewportSize or Vector2.new(1920, 1080)
            local StartX = math.floor(StartPos.X.Scale * Vp.X + StartPos.X.Offset)
            local StartY = math.floor(StartPos.Y.Scale * Vp.Y + StartPos.Y.Offset)

            --// Start the real window at the splash's rect, untouched otherwise
            MainFrame.Size = UDim2.fromOffset(SplashFrame.Size.X.Offset, SplashFrame.Size.Y.Offset)
            MainFrame.Position = UDim2.fromOffset(StartX, StartY)
            MainFrame.Visible = true

            --// Block pointer input into the expanding window; released
            --// when the reveal finishes
            SplashGate = New("TextButton", {
                Active = true,
                BackgroundTransparency = 1,
                Name = "SplashGate",
                ZIndex = 100000,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                Parent = MainFrame,
            })

            --// The real window supplies its own icon and title; the splash's
            --// are hidden instantly so they never draw on top of the real
            --// ones (no afterimage). The clip hides the handoff entirely.
            if SplashIcon then
                SplashIcon.Visible = false
            end
            if SplashTitle then
                SplashTitle.Visible = false
            end
            --// Dissolve the splash shell over the same rect
            if SplashFrame and SplashFrame.Parent then
                TweenService:Create(SplashFrame, FadeInfo, { BackgroundTransparency = 1 }):Play()
            end
            if SplashStrokes then
                for _, Stroke in ipairs(SplashStrokes) do
                    if Stroke and Stroke.Parent then
                        TweenService:Create(Stroke, FadeInfo, { Transparency = 1 }):Play()
                    end
                end
            end

            --// Expand the real window into its final rect
            TweenService:Create(MainFrame, SplashExpandInfo, {
                Size = UDim2.fromOffset(FullWidth, FullHeight),
                Position = UDim2.fromOffset(WindowPos.X, WindowPos.Y),
            }):Play()

            --// Destroy the splash shell as soon as the window covers it
            task.delay(FadeInfo.Time + 0.05, function()
                local Frame = SplashFrame
                SplashFrame, SplashIcon, SplashTitle, SplashStrokes = nil, nil, nil, nil
                SplashState = 3
                if Frame and Frame.Parent then
                    Frame:Destroy()
                end
            end)

            --// Restore the clipping once growth completes. Nothing else is
            --// touched: the window's own layout (including the compact
            --// sidebar) is left exactly as the window created it.
            task.delay(SplashExpandInfo.Time, function()
                if not (MainFrame and MainFrame.Parent) then
                    return
                end
                MainFrame.ClipsDescendants = false
                --// Re-enable input on the window now that the reveal is over
                if SplashGate and SplashGate.Parent then
                    SplashGate:Destroy()
                end
                SplashGate = nil
                --// Fire every callback that was deferred during the reveal
                Library:DrainSplashReadyQueue()
            end)
        end)

        if not ExpandOk then
            warn("[doihi Library] Startup splash could not expand: " .. tostring(ExpandErr) .. " -- restoring the window instantly")
            ShowStartupSplashFallback()
        end
    end

    --// Instantly remove the splash without touching the real window
    local function DismissStartupSplash()
        if SplashState == 3 then
            return
        end
        SplashState = 3
        local Frame = SplashFrame
        SplashFrame, SplashIcon, SplashTitle, SplashStrokes = nil, nil, nil, nil
        if Frame and Frame.Parent then
            Frame:Destroy()
        end
        --// Ensure deferred callbacks run even if the splash was dismissed early
        Library:DrainSplashReadyQueue()
    end

    --// Fallback: give up on the animation and show the real window
    local function ShowStartupSplashFallback()
        DismissStartupSplash()
        if MainFrame and MainFrame.Parent then
            --// Restore the window to its full, final geometry
            local FullWidth = WindowInfo.Size.X.Offset
            local FullHeight = WindowInfo.Size.Y.Offset
            local WindowPos = SplashWindowPosition()
            MainFrame.Position = UDim2.fromOffset(WindowPos.X, WindowPos.Y)
            MainFrame.Size = UDim2.fromOffset(FullWidth, FullHeight)
            MainFrame.ClipsDescendants = false
            if Library.Toggled and not Minimized then
                MainFrame.Visible = true
            end
        end
    end

    local function StartStartupSplash()
        SplashLog("StartStartupSplash state=", tostring(SplashState))
        if not WindowInfo.Splash or SplashState ~= 1 then
            return
        end
        local Built, BuildErr = pcall(BuildStartupSplash)
        if not Built then
            warn("[doihi Library] Startup splash failed to build: " .. tostring(BuildErr) .. " -- showing the window normally")
            ShowStartupSplashFallback()
            return
        end
        SplashLog("registered task.delay for", SplashHoldTime, "seconds")
        task.delay(SplashHoldTime, function()
            SplashLog("-> pill phase firing")
            if SplashState ~= 1 then
                SplashLog("aborted: SplashState =", tostring(SplashState))
                return
            end
            local TitleOk, TitleErr = pcall(PlayStartupSplashTitlePhase)
            if not TitleOk then
                warn("[doihi Library] Startup splash name reveal failed: " .. tostring(TitleErr) .. " -- showing the window normally")
                ShowStartupSplashFallback()
                return
            end
            SplashLog("-> pill phase played ok")
            task.delay(SplashTitleFadeTime + SplashTitleHoldTime, function()
                SplashLog("-> expand phase firing")
                if SplashState ~= 1 then
                    SplashLog("aborted: SplashState =", tostring(SplashState))
                    return
                end
                local ExpandOk, ExpandErr = pcall(ExpandStartupSplashIntoWindow)
                if not ExpandOk then
                    warn("[doihi Library] Startup splash could not expand: " .. tostring(ExpandErr) .. " -- showing the window normally")
                    ShowStartupSplashFallback()
                    return
                end
                SplashLog("-> expand phase played ok")
            end)
        end)
    end


    --// Show the startup icon immediately; the rest of the window is built
    --// behind it, so the user gets instant feedback instead of a blank screen
    if WindowInfo.Splash and WindowInfo.AutoShow and not Library.ActiveLoading and not (WindowInfo.AutoMinimize and WindowInfo.Minimizable) then
        print("[splash] early build at createwindow locals time")
        pcall(BuildStartupSplash)
    else
        print("[splash] early build skipped (AutoShow=" .. tostring(WindowInfo.AutoShow) .. " ActiveLoading=" .. tostring(Library.ActiveLoading) .. " AutoMinimize=" .. tostring(WindowInfo.AutoMinimize) .. ")")
    end

    --// Shared tab selection box + indicator centering (measured from the actual icon) \\--
    local TabSelectBox
    local TabSelectBoxStroke
    local TabSelectBoxGlow
    local TabSelectBoxTab
    local TabSelectBoxTween

    local function GetSelectBoxScale()
        local Scale = Library.DPIScale
        if typeof(Scale) ~= "number" or Scale == 0 then
            Scale = 1
        end
        return Scale
    end

    --// X of the tab icon: left aligned when expanded, centered in the button
    --// when compact (the button is the column width minus its side padding)
    local function GetTabIconX(IconSize)
        if not IsCompact then
            return 11
        end

        local ContentWidth = WindowInfo.SidebarCompactWidth - TabButtonsStyle.Padding * 2
        return math.max(0, (ContentWidth - IconSize) * 0.5)
    end

    local function GetTabSelectBoxRect(Icon)
        local Margin = 4
        local IconSize = IsCompact and 22 or 18
        local IconX = GetTabIconX(IconSize)

        --// Fixed layout matches the icon's own Position exactly
        return UDim2.new(0, IconX - Margin, 0.5, 0),
               UDim2.fromOffset(IconSize + Margin * 2, IconSize + Margin * 2)
    end

    --// Side padding of the frame that holds the icon (matches ButtonPadding)
    local function GetTabHolderPadLeft()
        return IsCompact and 0 or 12
    end

    local function GetTabIndicatorLeft(Icon)
        local IconSize = IsCompact and 22 or 18
        local IconX = GetTabIconX(IconSize)
        --// The icon sits inside the padded ButtonHolder while the indicator is
        --// parented to the button itself, so the holder's padding has to be
        --// added back. The indicator is anchored at its left edge, so shift it
        --// back by half its length: the bar sits centered under the icon.
        return GetTabHolderPadLeft() + IconX + IconSize * 0.5 - TabButtonsStyle.IndicatorHeight * 0.5
    end

    local function HideTabSelectBox()
        if TabSelectBoxTween then
            StopTween(TabSelectBoxTween)
            TabSelectBoxTween = nil
        end

        TabSelectBoxTab = nil

        if TabSelectBox then
            TweenService:Create(TabSelectBox, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()
        end
        if TabSelectBoxStroke then
            TweenService:Create(TabSelectBoxStroke, Library.TweenInfo, {
                Transparency = 1,
            }):Play()
        end
        if TabSelectBoxGlow then
            TabSelectBoxGlow.Visible = false
        end
    end

    local function MoveTabSelectBox(Tab, Instant)
        --// Tabs with the active aura already show the full-tab gradient + glow,
        --// so the small icon select box must stay hidden for them. Top pills also
        --// never show it (their active state is the pill background / aura).
        if IsTopTabs or (Tab and Tab.ActiveAura) then
            HideTabSelectBox()
            return
        end

        local Holder = Tab and Tab.IconHolder
        local Icon = Tab and Tab.IconRef
        if not Holder or not Holder.Parent or not Icon or not Icon.Parent then
            HideTabSelectBox()
            return
        end

        local Pos, Size = GetTabSelectBoxRect(Icon)
        if not Pos then
            return
        end

        if not TabSelectBox then
            TabSelectBox = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                BackgroundTransparency = 1,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, 6),
                Parent = TabSelectBox,
            })
            New("UIGradient", {
                Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(0, 0, 0)),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(25, 25, 25)),
                }),
                Rotation = 90,
                Parent = TabSelectBox,
            })
            TabSelectBoxStroke = New("UIStroke", {
                Color = "AccentColor",
                Transparency = 1,
                Parent = TabSelectBox,
            })
            Library:AddToRegistry(TabSelectBoxStroke, { Color = "AccentColor" })
        end

        if TabSelectBoxTween then
            StopTween(TabSelectBoxTween)
            TabSelectBoxTween = nil
        end

        local StartPos = nil
        if TabSelectBox.Parent and TabSelectBox.Parent ~= Holder then
            local Scale = Library.DPIScale
            if typeof(Scale) ~= "number" or Scale == 0 then
                Scale = 1
            end

            local Origin = Holder.AbsolutePosition
            StartPos = UDim2.fromOffset(
                (TabSelectBox.AbsolutePosition.X - Origin.X) / Scale,
                (TabSelectBox.AbsolutePosition.Y - Origin.Y) / Scale
            )
        end

        TabSelectBox.ZIndex = Icon.ZIndex - 1
        TabSelectBox.Parent = Holder
        TabSelectBoxTab = Tab

        if not TabSelectBoxGlow or not TabSelectBoxGlow.Parent then
            TabSelectBoxGlow = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundTransparency = 1,
                Visible = false,
                ZIndex = TabSelectBox.ZIndex - 1,
                Parent = Holder,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, 6),
                Parent = TabSelectBoxGlow,
            })
            --// Tight outward fade: 4 thin strokes, ~4px total spread
            local GlowSteps = 4
            for i = 1, GlowSteps do
                local T = i / GlowSteps  -- 0..1
                local GlowStroke = New("UIStroke", {
                    Color = "AccentColor",
                    Thickness = i,  -- 1,2,3,4
                    Transparency = 0.3 + T * 0.6,  -- 0.3..0.9
                    ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                    Parent = TabSelectBoxGlow,
                })
                Library:AddToRegistry(GlowStroke, { Color = "AccentColor" })
            end
        end
        TabSelectBoxGlow.ZIndex = TabSelectBox.ZIndex - 1
        TabSelectBoxGlow.Parent = Holder
        TabSelectBoxGlow.Visible = true

        TweenService:Create(TabSelectBox, Library.TweenInfo, {
            BackgroundTransparency = 0,
        }):Play()
        TweenService:Create(TabSelectBoxStroke, Library.TweenInfo, {
            Transparency = 0,
        }):Play()

        if Instant or not StartPos then
            TabSelectBox.Position = Pos
            TabSelectBox.Size = Size
            if TabSelectBoxGlow then
                TabSelectBoxGlow.Position = Pos
                TabSelectBoxGlow.Size = Size
            end
        else
            --// Snap X immediately to its final offset; the tween only animates the
            --// Y component so the box never drifts horizontally
            TabSelectBox.Position = UDim2.new(Pos.X.Scale, Pos.X.Offset, StartPos.Y.Scale, StartPos.Y.Offset)
            TabSelectBox.Size = Size
            if TabSelectBoxGlow then
                TabSelectBoxGlow.Position = TabSelectBox.Position
                TabSelectBoxGlow.Size = Size
            end
            TabSelectBoxTween = TweenService:Create(
                TabSelectBox,
                TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                {
                    Position = Pos,
                    Size = Size,
                }
            )
            if TabSelectBoxGlow then
                TweenService:Create(
                    TabSelectBoxGlow,
                    TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
                    {
                        Position = Pos,
                        Size = Size,
                    }
                ):Play()
            end
            TabSelectBoxTween:Play()
        end
    end

    local function SnapTabSelectBox()
        local Tab = TabSelectBoxTab
        local Holder = Tab and Tab.IconHolder
        if not TabSelectBox or not Holder or not Holder.Parent then
            return
        end

        local Pos, Size = GetTabSelectBoxRect(Tab and Tab.IconRef)
        if not Pos then
            return
        end

        if TabSelectBoxTween then
            StopTween(TabSelectBoxTween)
            TabSelectBoxTween = nil
        end

        TabSelectBox.Position = Pos
        TabSelectBox.Size = Size
        if TabSelectBoxGlow then
            TabSelectBoxGlow.Position = Pos
            TabSelectBoxGlow.Size = Size
        end
    end

    do
        Library.KeybindFrame, Library.KeybindContainer = Library:AddDraggableMenu("Keybinds")
        Library.KeybindFrame.AnchorPoint = Vector2.new(0, 0.5)
        Library.KeybindFrame.Position = UDim2.new(0, 6, 0.5, 0)
        Library.KeybindFrame.Visible = false

        MainFrame = New("TextButton", {
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
            end,
            Name = "Main",
            ZIndex = 1,
            Text = "",
            Position = WindowInfo.Position,
            Size = WindowInfo.Size,
            Visible = false,
            Parent = ScreenGui,
        })
        --// Elements defined outside CreateWindow need this to overlay the window
        Library.MainFrame = MainFrame
        Library:RegisterBackgroundTarget(MainFrame)
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = MainFrame,
            })
        )
        table.insert(
            Library.Scales,
            New("UIScale", {
                Parent = MainFrame,
            })
        )
        Library:AddOutline(MainFrame)
        local TopDividerLine = Library:MakeLine(MainFrame, {
            Position = UDim2.fromOffset(0, 48),
            Size = UDim2.new(1, 0, 0, 1),
        })

        DividerLine = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            Position = UDim2.fromOffset(InitialLeftWidth, 0),
            Size = UDim2.new(0, 1, 1, -21),
            Parent = MainFrame,
            Visible = not IsTopTabs,
            ZIndex = 2
        })

        local BackgroundIcon = Library:GetCustomIcon(WindowInfo.BackgroundImage)
        HasBackgroundImage = BackgroundIcon ~= nil
        BackgroundImage = New("ImageLabel", {
            Active = false,
            Position = UDim2.fromScale(0, 0),
            Size = UDim2.fromScale(1, 1),
            ScaleType = Enum.ScaleType.Stretch,
            ZIndex = Overlay.ZIndex + 1,
            BackgroundTransparency = 1,
            ImageTransparency = 0.75,
            Visible = false,
            Parent = ScreenGui,
        })
        if BackgroundIcon then
            Library:ApplyLucideIcon(BackgroundImage, BackgroundIcon)
        end

        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = BackgroundImage,
            })
        )

        Library:GiveSignal(RunService.RenderStepped:Connect(function()
            if not (BackgroundImage and MainFrame) then
                return
            end

            local ShouldShow = HasBackgroundImage and MainFrame.Visible
                and Library.Scheme.BackgroundImageEnabled ~= false
            BackgroundImage.Visible = ShouldShow

            if not ShouldShow then
                return
            end

            BackgroundImage.Position = UDim2.fromOffset(
                MainFrame.AbsolutePosition.X,
                MainFrame.AbsolutePosition.Y
            )
            BackgroundImage.Size = UDim2.fromOffset(
                MainFrame.AbsoluteSize.X,
                MainFrame.AbsoluteSize.Y
            )
        end))

        --// Ported from white558: BackgroundVideo + FullscreenBackdrop creation \--
        local function ResolveVideoId(Video)
            if typeof(Video) == "number" then
                return "rbxassetid://" .. tostring(Video)
            end
            if typeof(Video) == "string" then
                if Video:match("^rbxassetid://") or Video:match("^rbxasset://") then
                    return Video
                end
                if tonumber(Video) then
                    return "rbxassetid://" .. Video
                end
                return Video -- http / custom asset path
            end
            return nil
        end

        if WindowInfo.BackgroundVideo then
            local VideoId = ResolveVideoId(WindowInfo.BackgroundVideo)
            if VideoId then
                BackgroundVideoFrame = New("VideoFrame", {
                    BackgroundTransparency = 1,
                    Looped = WindowInfo.BackgroundVideoLooped ~= false,
                    Playing = WindowInfo.BackgroundVideoPlaying ~= false,
                    Volume = tonumber(WindowInfo.BackgroundVideoVolume) or 0,
                    Video = VideoId,
                    ImageTransparency = math.clamp(tonumber(WindowInfo.BackgroundVideoTransparency) or 0.15, 0, 1),
                    ZIndex = 0,
                    Size = UDim2.fromScale(1, 1),
                    Parent = MainFrame,
                })
                BackgroundVideoFrame.ZIndex = 0
            end
        end

        --// Fullscreen backdrop
        if WindowInfo.FullscreenBackground then
            FullscreenBackdrop = New("Frame", {
                BackgroundColor3 = WindowInfo.FullscreenBackgroundColor or Color3.new(0, 0, 0),
                BackgroundTransparency = math.clamp(
                    tonumber(WindowInfo.FullscreenBackgroundTransparency) or 0.35,
                    0,
                    1
                ),
                Size = UDim2.fromScale(1, 1),
                ZIndex = -5,
                Visible = false,
                Parent = ScreenGui,
            })

            if WindowInfo.FullscreenBackgroundImage and WindowInfo.FullscreenBackgroundImage ~= "" then
                local FsIcon = Library:GetCustomIcon(WindowInfo.FullscreenBackgroundImage)
                local FsImage = New("ImageLabel", {
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 1),
                    ImageTransparency = math.clamp(
                        tonumber(WindowInfo.FullscreenBackgroundImageTransparency) or 0.2,
                        0,
                        1
                    ),
                    ScaleType = Enum.ScaleType.Crop,
                    Parent = FullscreenBackdrop,
                })
                if FsIcon then
                    Library:ApplyLucideIcon(FsImage, FsIcon)
                else
                    FsImage.Image = tostring(WindowInfo.FullscreenBackgroundImage)
                end
            end

            Library:GiveSignal(RunService.RenderStepped:Connect(function()
                if FullscreenBackdrop then
                    FullscreenBackdrop.Visible = Library.Toggled == true
                end
            end))
        end

        if WindowInfo.Center then
            MainFrame.Position = UDim2.new(0.5, -MainFrame.Size.X.Offset / 2, 0.5, -MainFrame.Size.Y.Offset / 2)
        end

        --// Top Bar \\-
        TopBar = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 48),
            Parent = MainFrame,
        })
        Library:MakeDraggable(MainFrame, TopBar, false, true, WindowSnapConfig)

        --// Title \\--
        TitleHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, InitialLeftWidth, 1, 0),
            Parent = TopBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = IsTopTabs and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = TitleHolder,
        })

        if WindowInfo.Icon then
            local Icon = Library:GetCustomIcon(WindowInfo.Icon)
            WindowIcon = New("ImageLabel", {
                Size = WindowInfo.IconSize,
                Parent = TitleHolder,
            })
            if Icon then
                Library:ApplyLucideIcon(WindowIcon, Icon)
            end
        else
            WindowIcon = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = WindowInfo.IconSize,
                Text = WindowInfo.Title:sub(1, 1),
                TextScaled = true,
                Visible = false,
                Parent = TitleHolder,
            })
        end

        local X = Library:GetTextBounds(
            WindowInfo.Title,
            Library.Scheme.Font,
            20,
            TitleHolder.AbsoluteSize.X - (WindowInfo.Icon and WindowInfo.IconSize.X.Offset + 6 or 0) - 12
        )
        WindowTitle = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(0, X, 1, 0),
            Text = WindowInfo.Title,
            TextSize = 20,
            Parent = TitleHolder,
        })

        --// Tags holder next to title (AddTag)
        TagsHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 20),
            Parent = TitleHolder,
        })
        TagsHolder.Visible = not IsCompact
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 4),
            Parent = TagsHolder,
        })

        --// Top Right Bar \\--
        --// Extra room reserved at the right of the top bar for the notification bell
        --// and (when enabled) the minimize button, which sit beside the move icon
        --// rather than in the search row
        local RightBarInset = (WindowInfo.Minimizable and 28 or 0) + 30
        RightWrapper = New("Frame", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundTransparency = 1,
            Position = UDim2.new(1, -49 - RightBarInset, 0.5, 0),
            Size = UDim2.new(1, -InitialLeftWidth - 57 - RightBarInset - 1, 1, -16),
            Parent = TopBar,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 8),
            Parent = RightWrapper,
        })

        CurrentTabInfo = New("Frame", {
            Size = UDim2.fromScale(WindowInfo.DisableSearch and 1 or 0.5, 1),
            Visible = false,
            BackgroundTransparency = 1,
            Parent = RightWrapper,
        })

        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Grow,
            Parent = CurrentTabInfo,
        })

        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            HorizontalAlignment = Enum.HorizontalAlignment.Left,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = CurrentTabInfo,
        })

        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8 + RightBarInset),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = CurrentTabInfo,
        })

        CurrentTabLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = CurrentTabInfo,
        })

        CurrentTabDescription = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            TextWrapped = true,
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTransparency = 0.5,
            Parent = CurrentTabInfo,
        })

        SearchBox = New("TextBox", {
            BackgroundColor3 = "MainColor",
            PlaceholderText = "Search",
            Size = WindowInfo.SearchbarSize,
            TextScaled = true,
            Visible = not (WindowInfo.DisableSearch or false),
            Parent = RightWrapper,
        })
        New("UIFlexItem", {
            FlexMode = Enum.UIFlexMode.Shrink,
            Parent = SearchBox,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = SearchBox,
            })
        )
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 8),
            PaddingRight = UDim.new(0, 8),
            PaddingTop = UDim.new(0, 8),
            Parent = SearchBox,
        })
        local SearchBoxStroke = New("UIStroke", {
            Color = "OutlineColor",
            Parent = SearchBox,
        })

        Library:GiveSignal(SearchBox.Focused:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "AccentColor"
            TweenService:Create(SearchBoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.AccentColor,
            }):Play()
        end))

        Library:GiveSignal(SearchBox.FocusLost:Connect(function()
            Library.Registry[SearchBoxStroke].Color = "OutlineColor"
            TweenService:Create(SearchBoxStroke, Library.TweenInfo, {
                Color = Library.Scheme.OutlineColor,
            }):Play()
        end))

        local SearchIcon = Library:GetIcon("search")
        if SearchIcon then
            local SearchIconImage = New("ImageLabel", {
                ImageColor3 = "FontColor",
                ImageTransparency = 0.5,
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = SearchBox,
            })
            Library:ApplyLucideIcon(SearchIconImage, SearchIcon)
        end

        --// Ported from white558: minimize button + minimized card \--
        --// Minimize: collapses the window to a small card \\--
        if WindowInfo.Minimizable then
            local MinimizeIcon = Library:GetIcon("minus")

            --// Sits beside the move icon in the top right, not in the search row
            local MinimizeButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -44, 0.5, 0),
                Size = UDim2.fromOffset(24, 24),
                Text = MinimizeIcon and "" or "—",
                TextSize = 14,
                TextTransparency = 0.35,
                ZIndex = 3,
                Parent = TopBar,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = MinimizeButton,
                })
            )

            local MinimizeImage
            if MinimizeIcon then
                MinimizeImage = New("ImageLabel", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Image = MinimizeIcon.Url,
                    ImageColor3 = "FontColor",
                    ImageRectOffset = MinimizeIcon.ImageRectOffset,
                    ImageRectSize = MinimizeIcon.ImageRectSize,
                    ImageTransparency = 0.35,
                    Position = UDim2.fromScale(0.5, 0.5),
                    ScaleType = Enum.ScaleType.Fit,
                    Size = UDim2.fromOffset(16, 16),
                    Parent = MinimizeButton,
                })
            end

            Library:AddTooltip("Minimize", nil, MinimizeButton)
            MinimizeButton.MouseEnter:Connect(function()
                TweenService:Create(MinimizeButton, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
                if MinimizeImage then
                    TweenService:Create(MinimizeImage, Library.TweenInfo, { ImageTransparency = 0 }):Play()
                end
            end)
            MinimizeButton.MouseLeave:Connect(function()
                TweenService:Create(MinimizeButton, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
                if MinimizeImage then
                    TweenService:Create(MinimizeImage, Library.TweenInfo, { ImageTransparency = 0.35 }):Play()
                end
            end)
            MinimizeButton.MouseButton1Click:Connect(function()
                Library.Window:SetMinimized(true)
            end)

            --// The minimized card: a header with the icon, title and subtitle, an
            --// optional body of labels, and the window footer along the bottom.
            MiniFrame = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundColor3 = function()
                    return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
                end,
                Name = "Minimized",
                Position = WindowInfo.Position,
                Size = UDim2.fromOffset(WindowInfo.MinimizedWidth, 0),
                Visible = false,
                Parent = ScreenGui,
            })
            Library:RegisterBackgroundTarget(MiniFrame)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = MiniFrame,
                })
            )
            table.insert(
                Library.Scales,
                New("UIScale", {
                    Parent = MiniFrame,
                })
            )
            Library:AddOutline(MiniFrame)

            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = MiniFrame,
            })

            --// Header \\--
            local MiniHeader = New("Frame", {
                BackgroundTransparency = 1,
                LayoutOrder = 0,
                Size = UDim2.new(1, 0, 0, 46),
                Parent = MiniFrame,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 12),
                PaddingRight = UDim.new(0, 10),
                Parent = MiniHeader,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                Padding = UDim.new(0, 10),
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = MiniHeader,
            })

            local MiniIconData = WindowInfo.Icon and Library:GetCustomIcon(WindowInfo.Icon) or nil
            if MiniIconData then
                --// Rounded badge so the icon reads as an app mark
                local IconHolder = New("Frame", {
                    BackgroundColor3 = "MainColor",
                    LayoutOrder = 0,
                    Size = UDim2.fromOffset(26, 26),
                    Parent = MiniHeader,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, math.max(2, WindowInfo.CornerRadius)),
                        Parent = IconHolder,
                    })
                )

                New("ImageLabel", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Image = MiniIconData.Url,
                    ImageRectOffset = MiniIconData.ImageRectOffset,
                    ImageRectSize = MiniIconData.ImageRectSize,
                    Position = UDim2.fromScale(0.5, 0.5),
                    ScaleType = Enum.ScaleType.Fit,
                    Size = UDim2.fromOffset(16, 16),
                    Parent = IconHolder,
                })
            end

            --// Title stacked over the subtitle
            local MiniTitleHolder = New("Frame", {
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 1, 0),
                Parent = MiniHeader,
            })
            New("UIFlexItem", {
                FlexMode = Enum.UIFlexMode.Shrink,
                Parent = MiniTitleHolder,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                SortOrder = Enum.SortOrder.LayoutOrder,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = MiniTitleHolder,
            })

            New("TextLabel", {
                BackgroundTransparency = 1,
                LayoutOrder = 0,
                Size = UDim2.new(1, 0, 0, 17),
                Text = `<b>{WindowInfo.Title}</b>`,
                TextSize = 15,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = MiniTitleHolder,
            })

            MiniSubtitle = New("TextLabel", {
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 0, 14),
                Text = WindowInfo.MinimizedSubtitle or "",
                TextSize = 12,
                TextTransparency = 0.55,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = (WindowInfo.MinimizedSubtitle or "") ~= "",
                Parent = MiniTitleHolder,
            })

            --// Mirror the Enabled Features + Notification bell into the minimized card
            local function MiniActionButton(Icon, Order, TooltipText, OnClick, FallbackText)
                local Btn = New("TextButton", {
                    BackgroundTransparency = 1,
                    LayoutOrder = Order,
                    Size = UDim2.fromOffset(22, 22),
                    Text = Icon and "" or (FallbackText or "?"),
                    TextColor3 = "FontColor",
                    TextSize = 15,
                    TextTransparency = 0.35,
                    Parent = MiniHeader,
                })
                local Img
                if Icon then
                    Img = New("ImageLabel", {
                        AnchorPoint = Vector2.new(0.5, 0.5),
                        BackgroundTransparency = 1,
                        Image = Icon.Url,
                        ImageColor3 = "FontColor",
                        ImageRectOffset = Icon.ImageRectOffset,
                        ImageRectSize = Icon.ImageRectSize,
                        ImageTransparency = 0.35,
                        Position = UDim2.fromScale(0.5, 0.5),
                        ScaleType = Enum.ScaleType.Fit,
                        Size = UDim2.fromOffset(16, 16),
                        Parent = Btn,
                    })
                end
                Btn.MouseEnter:Connect(function()
                    TweenService:Create(Btn, Library.TweenInfo, { TextTransparency = 0 }):Play()
                    if Img then
                        TweenService:Create(Img, Library.TweenInfo, { ImageTransparency = 0 }):Play()
                    end
                end)
                Btn.MouseLeave:Connect(function()
                    TweenService:Create(Btn, Library.TweenInfo, { TextTransparency = 0.35 }):Play()
                    if Img then
                        TweenService:Create(Img, Library.TweenInfo, { ImageTransparency = 0.35 }):Play()
                    end
                end)
                if TooltipText then
                    Library:AddTooltip(TooltipText, nil, Btn)
                end
                Btn.MouseButton1Click:Connect(OnClick)
                return Btn
            end

            local MiniBell = MiniActionButton(
                Library:GetIcon("bell"),
                3,
                "Notification History",
                function() Library:ToggleNotificationHistory() end,
                "!"
            )
            Library.NotificationBellMini = MiniBell

            do
                --// Unread badge for the minimized bell
                local BadgeHolder = New("Frame", {
                    AnchorPoint = Vector2.new(1, 0),
                    BackgroundColor3 = "AccentColor",
                    Position = UDim2.new(1, 2, 0, 0),
                    Size = UDim2.fromOffset(14, 14),
                    Visible = false,
                    ZIndex = 5,
                    Parent = MiniBell,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = BadgeHolder,
                })
                local BadgeLabel = New("TextLabel", {
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 1),
                    Text = "0",
                    TextColor3 = "BackgroundColor",
                    TextSize = 11,
                    ZIndex = 6,
                    Parent = BadgeHolder,
                })
                New("UIPadding", {
                    PaddingLeft = UDim.new(0, 2),
                    PaddingRight = UDim.new(0, 2),
                    Parent = BadgeLabel,
                })
                table.insert(Library.NotificationBadges, { Holder = BadgeHolder, Label = BadgeLabel })
                Library:UpdateNotificationBadge()
            end

            local RestoreIcon = Library:GetIcon("chevron-up")
            local RestoreButton = New("TextButton", {
                BackgroundTransparency = 1,
                LayoutOrder = 4,
                Size = UDim2.fromOffset(22, 22),
                Text = RestoreIcon and "" or "^",
                TextSize = 14,
                TextTransparency = 0.35,
                Parent = MiniHeader,
            })

            if RestoreIcon then
                New("ImageLabel", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    Image = RestoreIcon.Url,
                    ImageColor3 = "FontColor",
                    ImageRectOffset = RestoreIcon.ImageRectOffset,
                    ImageRectSize = RestoreIcon.ImageRectSize,
                    ImageTransparency = 0.35,
                    Position = UDim2.fromScale(0.5, 0.5),
                    ScaleType = Enum.ScaleType.Fit,
                    Size = UDim2.fromOffset(16, 16),
                    Parent = RestoreButton,
                })
            end

            Library:AddTooltip("Restore", nil, RestoreButton)
            RestoreButton.MouseButton1Click:Connect(function()
                Library.Window:SetMinimized(false)
            end)

            --// Body: labels the script adds, hidden until there is one \\--
            MiniBody = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Size = UDim2.new(1, 0, 0, 0),
                Visible = false,
                Parent = MiniFrame,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 10),
                PaddingLeft = UDim.new(0, 12),
                PaddingRight = UDim.new(0, 12),
                Parent = MiniBody,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Vertical,
                Padding = UDim.new(0, 4),
                SortOrder = Enum.SortOrder.LayoutOrder,
                Parent = MiniBody,
            })

            --// Footer \\--
            MiniFooterHolder = New("Frame", {
                BackgroundTransparency = 1,
                LayoutOrder = 2,
                Size = UDim2.new(1, 0, 0, 26),
                Parent = MiniFrame,
            })
            Library:MakeLine(MiniFooterHolder, {
                Position = UDim2.fromOffset(0, 0),
                Size = UDim2.new(1, 0, 0, 1),
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 12),
                PaddingRight = UDim.new(0, 12),
                Parent = MiniFooterHolder,
            })

            MiniFooter = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = "",
                TextSize = 12,
                TextTransparency = 0.6,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = MiniFooterHolder,
            })

            --// Drag by the header, so clicks on the buttons still register
            Library:MakeDraggable(MiniFrame, MiniHeader, true)
        end
        --// Ported from white558: top-bar notification bell with unread badge \--
        if not WindowInfo.DisableNotificationBell then
            --// Notification bell: sits left of the minimize/move cluster and
            --// opens the built-in Notification History, with an unread badge
            local BellIcon = Library:GetIcon("bell")
            local BellRightOffset = WindowInfo.Minimizable and 72 or 42

            local BellButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0.5),
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -BellRightOffset, 0.5, 0),
                Size = UDim2.fromOffset(24, 24),
                Text = BellIcon and "" or "!",
                TextSize = 14,
                TextTransparency = 0.35,
                ZIndex = 3,
                Parent = TopBar,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = BellButton,
                })
            )

            local BellImage
            if BellIcon then
                BellImage = New("ImageLabel", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundTransparency = 1,
                    Image = BellIcon.Url,
                    ImageColor3 = "FontColor",
                    ImageRectOffset = BellIcon.ImageRectOffset,
                    ImageRectSize = BellIcon.ImageRectSize,
                    ImageTransparency = 0.35,
                    Position = UDim2.fromScale(0.5, 0.5),
                    ScaleType = Enum.ScaleType.Fit,
                    Size = UDim2.fromOffset(16, 16),
                    ZIndex = 4,
                    Parent = BellButton,
                })
            end

            --// Unread count badge, hidden until there is something unread
            local BadgeHolder = New("Frame", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "AccentColor",
                Position = UDim2.new(1, 2, 0, -2),
                Size = UDim2.fromOffset(14, 14),
                Visible = false,
                ZIndex = 5,
                Parent = BellButton,
            })
            New("UICorner", {
                CornerRadius = UDim.new(1, 0),
                Parent = BadgeHolder,
            })
            local BadgeLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = "0",
                TextColor3 = "BackgroundColor",
                TextSize = 11,
                ZIndex = 6,
                Parent = BadgeHolder,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                Parent = BadgeHolder,
            })

            Library.NotificationBadge = { Holder = BadgeHolder, Label = BadgeLabel }
            table.insert(Library.NotificationBadges, Library.NotificationBadge)
            Library.NotificationBell = BellButton
            Library:UpdateNotificationBadge()

            Library:AddTooltip("Notification History", nil, BellButton)
            BellButton.MouseEnter:Connect(function()
                TweenService:Create(BellButton, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
                if BellImage then
                    TweenService:Create(BellImage, Library.TweenInfo, { ImageTransparency = 0 }):Play()
                end
                --// Corvus-style: slightly enlarge + wiggle (sway left/right)
                local Target = BellImage or BellButton
                local Scale = Target:FindFirstChildOfClass("UIScale")
                if not Scale then
                    Scale = New("UIScale", { Scale = 1, Parent = Target })
                end
                TweenService:Create(Scale, TweenInfo.new(0.2, Enum.EasingStyle.Back, Enum.EasingDirection.Out), { Scale = 1.2 }):Play()

                --// Wiggle: -16, 13, -9, 5, 0 (Corvus pattern)
                task.spawn(function()
                    for _, Angle in { -16, 13, -9, 5, 0 } do
                        if not (Target and Target.Parent) then
                            return
                        end
                        TweenService:Create(Target, TweenInfo.new(0.07, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut), {
                            Rotation = Angle,
                        }):Play()
                        task.wait(0.07)
                    end
                end)
            end)
            BellButton.MouseLeave:Connect(function()
                TweenService:Create(BellButton, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
                if BellImage then
                    TweenService:Create(BellImage, Library.TweenInfo, { ImageTransparency = 0.35 }):Play()
                end
                local Target = BellImage or BellButton
                local Scale = Target:FindFirstChildOfClass("UIScale")
                if Scale then
                    TweenService:Create(Scale, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), { Scale = 1 }):Play()
                end
                Target.Rotation = 0
            end)
            BellButton.MouseButton1Click:Connect(function()
                Library:ToggleNotificationHistory()
            end)
        end
        if MoveIcon then
            local MoveIconImage = New("ImageLabel", {
                AnchorPoint = Vector2.new(1, 0.5),
                ImageColor3 = "OutlineColor",
                Position = UDim2.new(1, -10, 0.5, 0),
                Size = UDim2.fromOffset(28, 28),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Parent = TopBar,
            })
            Library:ApplyLucideIcon(MoveIconImage, MoveIcon)
        end

        --// Bottom Bar \\--
        BottomBackground = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 4)
            end,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20 + WindowInfo.CornerRadius),
            Parent = MainFrame
        })
        local BottomDividerLine = Library:MakeLine(MainFrame, {
            AnchorPoint = Vector2.new(0, 1),
            Position = UDim2.new(0, 0, 1, -20),
            Size = UDim2.new(1, 0, 0, 1),
        })

        local BottomBar = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0, 1),
            Size = UDim2.new(1, 0, 0, 20),
            Parent = MainFrame,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = BottomBackground,
            })
        )

        --// Ported from white558: segmented footer (FooterHolder + builders) \--
        --// Footer \\-
        --// The footer is a row of segments; each one is plain or copyable
        local FooterHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = BottomBar,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Center,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 6),
            Parent = FooterHolder,
        })

        local function AddFooterSegment(Info)
            local Text = tostring(Info.Text or "")
            --// Copyable is opt in per segment, and impossible without a clipboard
            local Copyable = Info.Copyable == true and SetClipboard ~= nil

            local Label = New("TextLabel", {
                AutomaticSize = Enum.AutomaticSize.X,
                BackgroundTransparency = 1,
                Size = UDim2.new(0, 0, 1, 0),
                Text = Text,
                TextColor3 = Copyable and "BlueColor" or "FontColor",
                TextSize = 14,
                TextTransparency = Copyable and 0 or 0.5,
                Parent = FooterHolder,
            })
            table.insert(FooterSegments, Label)

            if not Copyable then
                return Label
            end

            local CopyValue = tostring(Info.CopyText or Text)
            local CopyIcon = Library:GetIcon("copy")
            local CopiedIcon = Library:GetIcon("check")

            local CopyButton = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(18, 18),
                Text = "",
                Parent = FooterHolder,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = CopyButton,
                })
            )
            --// Keeps the glyph off the button's edges no matter the icon set
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 3),
                PaddingLeft = UDim.new(0, 3),
                PaddingRight = UDim.new(0, 3),
                PaddingTop = UDim.new(0, 3),
                Parent = CopyButton,
            })

            local CopyImage = New("ImageLabel", {
                Image = CopyIcon and CopyIcon.Url or "",
                ImageColor3 = "BlueColor",
                ImageRectOffset = CopyIcon and CopyIcon.ImageRectOffset or Vector2.zero,
                ImageRectSize = CopyIcon and CopyIcon.ImageRectSize or Vector2.zero,
                ScaleType = Enum.ScaleType.Fit,
                Size = UDim2.fromScale(1, 1),
                Parent = CopyButton,
            })

            Library:AddTooltip("Copy to clipboard", nil, CopyButton)

            local ResetThread
            local function Copy()
                local Success = pcall(SetClipboard, CopyValue)
                if not Success then
                    return
                end

                if CopiedIcon then
                    CopyImage.Image = CopiedIcon.Url
                    CopyImage.ImageRectOffset = CopiedIcon.ImageRectOffset
                    CopyImage.ImageRectSize = CopiedIcon.ImageRectSize
                end

                if ResetThread then
                    task.cancel(ResetThread)
                end

                ResetThread = task.delay(1.5, function()
                    ResetThread = nil

                    if CopyIcon then
                        CopyImage.Image = CopyIcon.Url
                        CopyImage.ImageRectOffset = CopyIcon.ImageRectOffset
                        CopyImage.ImageRectSize = CopyIcon.ImageRectSize
                    end
                end)
            end

            CopyButton.MouseButton1Click:Connect(Copy)
            CopyButton.MouseEnter:Connect(function()
                TweenService:Create(CopyButton, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
            end)
            CopyButton.MouseLeave:Connect(function()
                TweenService:Create(CopyButton, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            end)

            --// The text itself is a copy target too. This listens on the label instead
            --// of parenting a button to it, since a child sized relative to an
            --// AutomaticSize parent makes that parent grow without bound.
            Label.InputBegan:Connect(function(Input)
                if IsClickInput(Input) then
                    Copy()
                end
            end)

            table.insert(FooterSegments, CopyButton)
            return Label
        end

        --// Accepts a string, or a list of { Text, Copyable, CopyText } segments
        function BuildFooter(Footer)
            for _, Object in FooterSegments do
                Object:Destroy()
            end
            table.clear(FooterSegments)

            if typeof(Footer) == "string" then
                --// One string: CopyableFooter decides whether all of it is copyable
                AddFooterSegment({
                    Text = Footer,
                    Copyable = WindowInfo.CopyableFooter ~= false,
                })

                return
            end

            for _, Segment in Footer do
                --// Bare strings in a list are plain text; opt in with Copyable = true
                if typeof(Segment) == "string" then
                    Segment = { Text = Segment, Copyable = false }
                end

                AddFooterSegment(Segment)
            end
        end

        --// The minimized card shows the same footer, flattened to plain text since it
        --// has no room for per segment copy buttons
        function BuildMiniFooter(Footer)
            if not MiniFooter then
                return
            end

            if typeof(Footer) == "string" then
                MiniFooter.Text = Footer
            else
                local Parts = {}

                for _, Segment in Footer do
                    if typeof(Segment) == "string" then
                        table.insert(Parts, Segment)
                    elseif typeof(Segment) == "table" and Segment.Text ~= nil then
                        table.insert(Parts, tostring(Segment.Text))
                    end
                end

                MiniFooter.Text = table.concat(Parts, " ")
            end

            MiniFooterHolder.Visible = MiniFooter.Text ~= ""
        end

        BuildFooter(WindowInfo.Footer)
        BuildMiniFooter(WindowInfo.Footer)
        --// Remembered so standalone screens (e.g. the unsupported-executor gate)
        --// can default their footer to the window's
        Library.Footer = WindowInfo.Footer

        --// Resize Button \\--
        if WindowInfo.Resizable then
            ResizeButton = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundTransparency = 1,
                Position = UDim2.new(1, -WindowInfo.CornerRadius / 4, 0, 0),
                Size = UDim2.fromScale(1, 1),
                SizeConstraint = Enum.SizeConstraint.RelativeYY,
                Text = "",
                Parent = BottomBar,
            })

            Library:MakeResizable(MainFrame, ResizeButton, function()
                for _, Tab in Library.Tabs do
                    Tab:Resize(true)
                end
            end)
        end

        local WindowResizeIcon = New("ImageLabel", {
            ImageColor3 = "FontColor",
            ImageTransparency = 0.5,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            Parent = ResizeButton,
        })
        if ResizeIcon then
            Library:ApplyLucideIcon(WindowResizeIcon, ResizeIcon)
        end

        --// Tabs \\--
        --// Top placement turns this into a horizontal pill row under the title
        --// bar (49px top bar + 52px row); sidebar mode keeps the left column.
        Tabs = New("ScrollingFrame", {
            AutomaticCanvasSize = IsTopTabs and Enum.AutomaticSize.X or Enum.AutomaticSize.Y,
            BackgroundColor3 = "BackgroundColor",
            BackgroundTransparency = IsTopTabs and 1 or 0,
            CanvasSize = UDim2.fromScale(0, 0),
            Position = UDim2.fromOffset(0, 49),
            ScrollBarThickness = 0,
            ScrollingDirection = IsTopTabs and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y,
            Size = IsTopTabs and UDim2.new(1, 0, 0, 52) or UDim2.new(0, InitialLeftWidth, 1, -70),
            Parent = MainFrame,
        })
        New("UIListLayout", {
            FillDirection = IsTopTabs and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
            VerticalAlignment = IsTopTabs and Enum.VerticalAlignment.Center or Enum.VerticalAlignment.Top,
            Padding = UDim.new(0, TabButtonsStyle.Gap),
            Parent = Tabs,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, TabButtonsStyle.Padding),
            PaddingLeft = UDim.new(0, TabButtonsStyle.Padding),
            PaddingRight = UDim.new(0, TabButtonsStyle.Padding),
            PaddingTop = UDim.new(0, TabButtonsStyle.Padding),
            Parent = Tabs,
        })

        --// Container \\--
        Container = New("Frame", {
            AnchorPoint = Vector2.new(1, 0),
            BackgroundColor3 = function()
                return Library:GetBetterColor(Library.Scheme.BackgroundColor, 1)
            end,
            ClipsDescendants = true,
            Name = "Container",
            Position = UDim2.new(1, 0, 0, IsTopTabs and 101 or 49),
            Size = IsTopTabs and UDim2.new(1, 0, 1, -122) or UDim2.new(1, -InitialLeftWidth - 1, 1, -70),
            Parent = MainFrame,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 0),
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            PaddingTop = UDim.new(0, 0),
            Parent = Container,
        })

        Library.WindowContainer = Container
    end

    --// Window Table \\--
    local Window = {}
    local Fading = false

    --// API: enable/disable the startup splash. Omitted/nil means off; true enables it.
    function Window:SetSplash(Enabled: boolean?)
        local IsEnabled = Enabled == true
        WindowInfo.Splash = IsEnabled

        if not IsEnabled then
            if SplashState == 1 then
                pcall(DismissStartupSplash)
                MainFrame.Visible = Library.Toggled
            elseif SplashState ~= 3 then
                SplashState = 3
            end

            if not Library.WindowReady then
                Library:DrainSplashReadyQueue()
            end
        elseif SplashState == 3 and not Library.WindowReady then
            SplashState = 0
        end

        return Window
    end

    local UserProfileRefs = {
        Holder = nil,
        Avatar = nil,
        UsernameLabel = nil,
        StatusBadge = nil,
        StatusLabel = nil,
        LogoutCallback = nil,
        Container = nil,
        AvatarHolder = nil,
        Info = nil,
        LogoutButton = nil,
        SetCompact = nil,
        OriginalName = "",
        NameVisible = true,
    }

    --// Avatar panel: a compact-style badge at the sidebar bottom showing the
    --// user's own avatar icon (centered in compact mode, like the title icon).
    local AvatarPanelRefs = {
        Holder = nil,
        Avatar = nil,
        UsernameLabel = nil,
        Container = nil,
        AvatarHolder = nil,
        Info = nil,
        SetCompact = nil,
        OriginalName = "",
        NameVisible = true,
    }

    --// Strip any "@username" / "(@id)" suffix that scripts commonly append
    local function CleanDisplayName(Name)
        Name = tostring(Name)
        local At = Name:find("@", 1, true)
        if At then
            Name = Name:sub(1, At - 1)
        end
        return (Name:gsub("%s+$", ""))
    end

    local function EnsureUserAvatarPanel()
        if AvatarPanelRefs.Holder then
            return
        end

        local Holder = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "BackgroundColor",
            Position = UDim2.new(0, 0, 1, -21),
            Size = UDim2.new(0, InitialLeftWidth, 0, 56),
            ClipsDescendants = true,
            Visible = false,
            ZIndex = 5,
            Parent = MainFrame,
        })
        Library:MakeLine(Holder, {
            Position = UDim2.fromOffset(8, 0),
            Size = UDim2.new(1, -16, 0, 1),
        })

        local Container = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 10),
            PaddingTop = UDim.new(0, 8),
            Parent = Container,
        })

        local AvatarHolder = New("Frame", {
            AnchorPoint = Vector2.zero,
            BackgroundColor3 = "MainColor",
            Position = UDim2.fromOffset(10, 2),
            Size = UDim2.fromOffset(40, 40),
            Parent = Container,
        })
        table.insert(Library.PillCorners, New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = AvatarHolder,
        }))
        New("UIStroke", {
            Color = "OutlineColor",
            Thickness = 1,
            Parent = AvatarHolder,
        })

        local Avatar = New("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = AvatarHolder,
        })
        table.insert(Library.PillCorners, New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Avatar,
        }))

        local Info = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(58, 0),
            Size = UDim2.new(1, -58, 1, 0),
            Parent = Container,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 2),
            Parent = Info,
        })

        local UsernameLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 16),
            Text = "User",
            TextSize = 14,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = Info,
        })

        local StatusRow = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            Parent = Info,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Horizontal,
            Padding = UDim.new(0, 5),
            SortOrder = Enum.SortOrder.LayoutOrder,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Parent = StatusRow,
        })
        local StatusDot = New("Frame", {
            BackgroundColor3 = Color3.fromRGB(50, 220, 80),
            LayoutOrder = 0,
            Size = UDim2.fromOffset(7, 7),
            Parent = StatusRow,
        })
        New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = StatusDot,
        })
        New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            LayoutOrder = 1,
            Size = UDim2.fromOffset(0, 13),
            Text = "Active",
            TextColor3 = Color3.fromRGB(50, 220, 80),
            TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = StatusRow,
        })

        AvatarPanelRefs.Holder = Holder
        AvatarPanelRefs.Container = Container
        AvatarPanelRefs.AvatarHolder = AvatarHolder
        AvatarPanelRefs.Avatar = Avatar
        AvatarPanelRefs.Info = Info
        AvatarPanelRefs.UsernameLabel = UsernameLabel

        AvatarPanelRefs.SetCompact = function(Compact)
            local Width = Compact and WindowInfo.SidebarCompactWidth or TitleHolder.Size.X.Offset
            Holder.Size = UDim2.new(0, Width, 0, 56)

            if Compact then
                --// Same layout as the compact title icon: centered avatar only
                AvatarHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
                AvatarHolder.AnchorPoint = Vector2.new(0.5, 0.5)
                Info.Visible = false
            else
                AvatarHolder.AnchorPoint = Vector2.zero
                AvatarHolder.Position = UDim2.fromOffset(10, 2)
                Info.Visible = true
            end
        end
    end

    local function EnsureUserProfile()
        if UserProfileRefs.Holder then
            return
        end

        local Holder = New("Frame", {
            AnchorPoint = Vector2.new(0, 1),
            BackgroundColor3 = "BackgroundColor",
            Position = UDim2.new(0, 0, 1, -21),
            Size = UDim2.new(0, InitialLeftWidth, 0, 56),
            ClipsDescendants = true,
            Visible = false,
            ZIndex = 5,
            Parent = MainFrame,
        })
        Library:MakeLine(Holder, {
            Position = UDim2.fromOffset(8, 0),
            Size = UDim2.new(1, -16, 0, 1),
        })

        local Container = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = Holder,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 8),
            PaddingLeft = UDim.new(0, 10),
            PaddingRight = UDim.new(0, 10),
            PaddingTop = UDim.new(0, 8),
            Parent = Container,
        })

        local AvatarHolder = New("Frame", {
            BackgroundColor3 = "MainColor",
            Size = UDim2.fromOffset(40, 40),
            Parent = Container,
        })
        table.insert(Library.PillCorners, New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = AvatarHolder,
        }))
        New("UIStroke", {
            Color = "OutlineColor",
            Thickness = 1,
            Parent = AvatarHolder,
        })

        local Avatar = New("ImageLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Parent = AvatarHolder,
        })
        table.insert(Library.PillCorners, New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = Avatar,
        }))

        local Info = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(48, 0),
            Size = UDim2.new(1, -88, 1, 0),
            Parent = Container,
        })
        New("UIListLayout", {
            FillDirection = Enum.FillDirection.Vertical,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            Padding = UDim.new(0, 2),
            Parent = Info,
        })

        local UsernameLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 16),
            Text = "User",
            TextSize = 14,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextTruncate = Enum.TextTruncate.AtEnd,
            Parent = Info,
        })

        local StatusBadge = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = "AccentColor",
            Size = UDim2.fromOffset(0, 16),
            Parent = Info,
        })
        table.insert(Library.PillCorners, New("UICorner", {
            CornerRadius = UDim.new(1, 0),
            Parent = StatusBadge,
        }))
        New("UIPadding", {
            PaddingLeft = UDim.new(0, 6),
            PaddingRight = UDim.new(0, 6),
            Parent = StatusBadge,
        })

        local StatusLabel = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundTransparency = 1,
            Size = UDim2.fromOffset(0, 16),
            Text = "FREE",
            TextSize = 10,
            Parent = StatusBadge,
        })

        local LogoutButton = New("TextButton", {
            AnchorPoint = Vector2.new(1, 0.5),
            BackgroundColor3 = "MainColor",
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(32, 32),
            Text = "",
            Parent = Container,
        })
        table.insert(Library.Corners, New("UICorner", {
            CornerRadius = UDim.new(0, 6),
            Parent = LogoutButton,
        }))

        local LogoutIcon = Library:GetIcon("log-out")
        local LogoutImage
        if LogoutIcon then
            LogoutImage = New("ImageLabel", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromOffset(16, 16),
                Parent = LogoutButton,
            })
            Library:ApplyLucideIcon(LogoutImage, LogoutIcon)
        else
            LogoutButton.Text = "⎋"
            LogoutButton.TextSize = 14
        end

        LogoutButton.MouseEnter:Connect(function()
            TweenService:Create(LogoutButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.AccentColor,
            }):Play()
        end)
        LogoutButton.MouseLeave:Connect(function()
            TweenService:Create(LogoutButton, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.MainColor,
            }):Play()
        end)
        LogoutButton.MouseButton1Click:Connect(function()
            if UserProfileRefs.LogoutCallback then
                Library:SafeCallback(UserProfileRefs.LogoutCallback)
            end
        end)

        UserProfileRefs.Holder = Holder
        UserProfileRefs.Avatar = Avatar
        UserProfileRefs.UsernameLabel = UsernameLabel
        UserProfileRefs.StatusBadge = StatusBadge
        UserProfileRefs.StatusLabel = StatusLabel
        UserProfileRefs.Container = Container
        UserProfileRefs.AvatarHolder = AvatarHolder
        UserProfileRefs.Info = Info
        UserProfileRefs.LogoutButton = LogoutButton

        UserProfileRefs.SetCompact = function(Compact)
            local Width = Compact and WindowInfo.SidebarCompactWidth or TitleHolder.Size.X.Offset
            Holder.Size = UDim2.new(0, Width, 0, 56)

            if Compact then
                AvatarHolder.Position = UDim2.new(0.5, 0, 0.5, 0)
                AvatarHolder.AnchorPoint = Vector2.new(0.5, 0.5)
                Info.Visible = false
                LogoutButton.Visible = false
            else
                AvatarHolder.Position = UDim2.fromOffset(10, 2)
                AvatarHolder.AnchorPoint = Vector2.zero
                Info.Visible = true
                LogoutButton.Visible = true
            end
        end
    end

    --// Shrinks the tab list to leave room for the bottom panels. Defined here
    --// because SetUserProfile/SetUserAvatar below call it: a local declared
    --// after them would not be visible inside their bodies at runtime.
    local function RefreshTabsForPanels()
        if IsTopTabs then
            return
        end

        local Width = TitleHolder.Size.X.Offset
        local Reserved = 0
        if UserProfileRefs.Holder and UserProfileRefs.Holder.Visible then
            Reserved = Reserved + 56
        end
        if AvatarPanelRefs.Holder and AvatarPanelRefs.Holder.Visible then
            Reserved = Reserved + 56
        end
        Tabs.Size = UDim2.new(0, Width, 1, -70 - Reserved)
    end

    function Window:SetUserProfile(Info)
        if IsTopTabs then
            return Window
        end

        Info = Info or {}
        EnsureUserProfile()

        UserProfileRefs.Holder.Visible = true
        if UserProfileRefs.SetCompact then
            UserProfileRefs.SetCompact(IsCompact)
        end

        if Info.UserId then
            UserProfileRefs.Avatar.Image = string.format(
                "https://www.roblox.com/headshot-thumbnail/image?userId=%s&width=150&height=150&format=png",
                tostring(Info.UserId)
            )
        elseif Info.Avatar then
            UserProfileRefs.Avatar.Image = tostring(Info.Avatar)
        end

        if Info.Name then
            UserProfileRefs.OriginalName = tostring(Info.Name)
            UserProfileRefs.UsernameLabel.Text = UserProfileRefs.NameVisible and UserProfileRefs.OriginalName or "••••••"
        end

        if Info.Status then
            local StatusText = string.upper(tostring(Info.Status))
            UserProfileRefs.StatusLabel.Text = StatusText

            local StatusColor = Info.StatusColor
            if typeof(StatusColor) ~= "Color3" then
                local Lower = string.lower(StatusText)
                if Lower == "premium" or Lower == "vip" then
                    StatusColor = Color3.fromRGB(255, 185, 0)
                elseif Lower == "admin" or Lower == "owner" then
                    StatusColor = Color3.fromRGB(255, 85, 85)
                elseif Lower == "free" then
                    StatusColor = Color3.fromRGB(100, 100, 100)
                else
                    StatusColor = Library.Scheme.AccentColor
                end
            end
            UserProfileRefs.StatusBadge.BackgroundColor3 = StatusColor
        end

        if typeof(Info.OnLogout) == "function" then
            UserProfileRefs.LogoutCallback = Info.OnLogout
        end

        local Width = TitleHolder.Size.X.Offset
        RefreshTabsForPanels()

        return Window
    end

    Window.AddUserProfile = Window.SetUserProfile

    function Window:HideUserProfile()
        if UserProfileRefs.Holder then
            UserProfileRefs.Holder.Visible = false
        end
        RefreshTabsForPanels()
        return Window
    end

    --// Bottom avatar panel: avatar + name (expanded) / centered avatar (compact).
    --// Separate from SetUserProfile so scripts can opt in.
    function Window:SetUserAvatar(Info)
        if IsTopTabs then
            return Window
        end

        Info = Info or {}
        EnsureUserAvatarPanel()

        AvatarPanelRefs.Holder.Visible = true
        if AvatarPanelRefs.SetCompact then
            AvatarPanelRefs.SetCompact(IsCompact)
        end
        RefreshTabsForPanels()

        if Info.UserId then
            AvatarPanelRefs.Avatar.Image = string.format(
                "https://www.roblox.com/headshot-thumbnail/image?userId=%s&width=150&height=150&format=png",
                tostring(Info.UserId)
            )
        elseif Info.Avatar then
            AvatarPanelRefs.Avatar.Image = tostring(Info.Avatar)
        end

        if Info.Name then
            AvatarPanelRefs.OriginalName = CleanDisplayName(Info.Name)
            AvatarPanelRefs.UsernameLabel.Text = AvatarPanelRefs.NameVisible and AvatarPanelRefs.OriginalName or "???"
        elseif Info.UserId then
            local Resolved = ResolvePlayerName(nil, tonumber(Info.UserId))
            AvatarPanelRefs.OriginalName = CleanDisplayName(Resolved)
            AvatarPanelRefs.UsernameLabel.Text = AvatarPanelRefs.NameVisible and AvatarPanelRefs.OriginalName or "???"
        end

        return Window
    end

    Window.AddUserAvatar = Window.SetUserAvatar

    function Window:HideUserAvatar()
        if AvatarPanelRefs.Holder then
            AvatarPanelRefs.Holder.Visible = false
        end
        RefreshTabsForPanels()
        return Window
    end

    local function SetUICorner(UICorner, Corner, HalfValue)
        local Current = UICorner[Corner]
        if Current.Offset == 0 and Current.Scale == 0 then
            return
        end

        UICorner[Corner] = HalfValue
    end

    function Window:ChangeTitle(title)
        assert(typeof(title) == "string", "Expected string for title got: " .. typeof(title))

        WindowTitle.Text = title
        WindowInfo.Title = title
    end

    function Window:SetBackgroundImage(Image: string)
        local ValidIcon = false

        if typeof(Image) == "string" then
            local BackgroundIcon = Library:GetCustomIcon(Image)

            if BackgroundIcon then
                ValidIcon = true

                Library:ApplyLucideIcon(BackgroundImage, BackgroundIcon)
            elseif Image:match("http://") or Image:match("https://") then
                local RawFileName = Image:match("(.+)%..+$")
                local _, Domain = Image:match("^(https?://)([^/]+)");

                if RawFileName and Domain then
                    local Extention = string.sub(Image, #RawFileName + 1, #Image)
                    local FileNamePos = RawFileName:gsub("\\", "/"):find("/[^/]*$")
                    local FileName = FileNamePos and Image:sub(FileNamePos + 1) or nil

                    if FileName then
                        ValidIcon = true

                        local AssetName = Domain .. FileName
                        if #AssetName > 255 then
                            local NewLength = 255 - #Domain - #Extention
                            if NewLength < 0 then
                                AssetName = Domain .. Extention
                            else
                                AssetName = Domain .. string.sub(FileName:sub(1, #FileName - #Extention), 1, NewLength) .. Extention
                            end
                        end

                        if CustomImageManagerAssets[FileName] == nil then
                            CustomImageManager.AddAsset(FileName, 0, Image)
                        else
                            CustomImageManager.DownloadAsset(FileName, true)
                        end

                        BackgroundImage.Image = CustomImageManager.GetAsset(FileName)
                        BackgroundImage.ImageRectOffset = Vector2.zero
                        BackgroundImage.ImageRectSize = Vector2.zero
                    end
                end
            end
        end

        if not ValidIcon then
            BackgroundImage.Image = ""
            BackgroundImage.ImageRectOffset = Vector2.zero
            BackgroundImage.ImageRectSize = Vector2.zero
        end

        HasBackgroundImage = ValidIcon
        WindowInfo.BackgroundImage = Image
    end

    function Window:SetFooter(Footer: string | { any })
        assert(
            typeof(Footer) == "string" or typeof(Footer) == "table",
            "Expected string or table for footer got: " .. typeof(Footer)
        )

        BuildFooter(Footer)
        BuildMiniFooter(Footer)
        WindowInfo.Footer = Footer
        Library.Footer = Footer
    end

    function Window:SetAlwaysOnTop(Enabled: boolean)
        WindowInfo.AlwaysOnTop = Enabled == true
        SetAlwaysOnTop(Library.ScreenGui, WindowInfo.AlwaysOnTop)
    end

    function Window:SetSnapping(Enabled: boolean, Distance: number?, Margin: number?, AvoidCoreGui: boolean?)
        WindowInfo.Snapping = Enabled == true
        WindowSnapConfig.Enabled = WindowInfo.Snapping

        if Distance then
            WindowInfo.SnapDistance = math.max(0, Distance)
            WindowSnapConfig.Distance = WindowInfo.SnapDistance
        end

        if Margin then
            WindowInfo.SnapMargin = math.max(0, Margin)
            WindowSnapConfig.Margin = WindowInfo.SnapMargin
        end

        if AvoidCoreGui ~= nil then
            WindowInfo.SnapAvoidCoreGui = AvoidCoreGui == true
            WindowSnapConfig.AvoidCoreGui = WindowInfo.SnapAvoidCoreGui
        end
    end

    --// Ported from white558_Library.lua: BackgroundVideo/FullscreenBackground methods \--
    function Window:SetBackgroundVideo(Video: string | number?)
        WindowInfo.BackgroundVideo = Video

        local function ResolveVideoId(Value)
            if typeof(Value) == "number" then
                return "rbxassetid://" .. tostring(Value)
            end
            if typeof(Value) == "string" then
                if Value:match("^rbxassetid://") or Value:match("^rbxasset://") then
                    return Value
                end
                if tonumber(Value) then
                    return "rbxassetid://" .. Value
                end
                return Value
            end
            return nil
        end

        if not Video then
            if BackgroundVideoFrame then
                BackgroundVideoFrame:Destroy()
                BackgroundVideoFrame = nil
            end
            return Window
        end

        local VideoId = ResolveVideoId(Video)
        if not VideoId then
            return Window
        end

        if not BackgroundVideoFrame then
            BackgroundVideoFrame = New("VideoFrame", {
                BackgroundTransparency = 1,
                Looped = WindowInfo.BackgroundVideoLooped ~= false,
                Playing = WindowInfo.BackgroundVideoPlaying ~= false,
                Volume = tonumber(WindowInfo.BackgroundVideoVolume) or 0,
                ImageTransparency = math.clamp(tonumber(WindowInfo.BackgroundVideoTransparency) or 0.15, 0, 1),
                ZIndex = 0,
                Size = UDim2.fromScale(1, 1),
                Parent = MainFrame,
            })
        end

        BackgroundVideoFrame.Video = VideoId
        BackgroundVideoFrame.Playing = WindowInfo.BackgroundVideoPlaying ~= false
        return Window
    end

    function Window:SetBackgroundVideoPlaying(Playing: boolean)
        WindowInfo.BackgroundVideoPlaying = Playing == true
        if BackgroundVideoFrame then
            BackgroundVideoFrame.Playing = WindowInfo.BackgroundVideoPlaying
        end
        return Window
    end

    function Window:SetBackgroundVideoVolume(Volume: number)
        WindowInfo.BackgroundVideoVolume = math.clamp(tonumber(Volume) or 0, 0, 10)
        if BackgroundVideoFrame then
            BackgroundVideoFrame.Volume = WindowInfo.BackgroundVideoVolume
        end
        return Window
    end

    function Window:SetBackgroundVideoTransparency(Transparency: number)
        WindowInfo.BackgroundVideoTransparency = math.clamp(tonumber(Transparency) or 0.15, 0, 1)
        if BackgroundVideoFrame then
            BackgroundVideoFrame.ImageTransparency = WindowInfo.BackgroundVideoTransparency
        end
        return Window
    end

    function Window:SetFullscreenBackground(Enabled: boolean, Options: { [string]: any }?)
        Options = typeof(Options) == "table" and Options or {}
        WindowInfo.FullscreenBackground = Enabled == true

        if not Enabled then
            if FullscreenBackdrop then
                FullscreenBackdrop.Visible = false
            end
            return Window
        end

        if not FullscreenBackdrop then
            FullscreenBackdrop = New("Frame", {
                BackgroundColor3 = Options.Color or WindowInfo.FullscreenBackgroundColor or Color3.new(0, 0, 0),
                BackgroundTransparency = math.clamp(
                    tonumber(Options.Transparency or WindowInfo.FullscreenBackgroundTransparency) or 0.35,
                    0,
                    1
                ),
                Size = UDim2.fromScale(1, 1),
                ZIndex = -5,
                Parent = ScreenGui,
            })
        else
            if Options.Color then
                FullscreenBackdrop.BackgroundColor3 = Options.Color
            end
            if Options.Transparency then
                FullscreenBackdrop.BackgroundTransparency = math.clamp(tonumber(Options.Transparency), 0, 1)
            end
        end

        FullscreenBackdrop.Visible = Library.Toggled == true
        return Window
    end

    --// Ported from white558_Library.lua: window tags (AddTag) \--
    function Window:AddTag(Info)
        if typeof(Info) == "string" then
            Info = { Text = Info }
        end
        Info = typeof(Info) == "table" and Info or {}

        local Text = tostring(Info.Text or Info.Name or "TAG")
        local Bg = Info.BackgroundColor or Info.Color or "AccentColor"
        local Fg = Info.TextColor or "FontColor"
        local TextSize = tonumber(Info.TextSize) or 11
        local Padding = tonumber(Info.Padding) or 8
        local Order = tonumber(Info.Order) or 0

        local function ResolveColor(Value, Fallback)
            if typeof(Value) == "Color3" then
                return Value
            end
            if typeof(Value) == "string" then
                return GetSchemeValue(Value) or Library.Scheme[Value] or Fallback
            end
            return Fallback
        end

        local BgColor = ResolveColor(Bg, Library.Scheme.AccentColor)
        local FgColor = ResolveColor(Fg, Library.Scheme.FontColor)

        local Tag = New("TextButton", {
            AutomaticSize = Enum.AutomaticSize.X,
            BackgroundColor3 = BgColor,
            BackgroundTransparency = Info.BackgroundTransparency or 0.1,
            LayoutOrder = Order,
            Size = UDim2.fromOffset(0, 18),
            Text = Text,
            TextColor3 = FgColor,
            TextSize = TextSize,
            AutoButtonColor = false,
            Parent = TagsHolder,
        })
        New("UIPadding", {
            PaddingLeft = UDim.new(0, Padding),
            PaddingRight = UDim.new(0, Padding),
            Parent = Tag,
        })
        table.insert(
            Library.PillCorners,
            New("UICorner", {
                CornerRadius = UDim.new(1, 0),
                Parent = Tag,
            })
        )

        if typeof(Bg) == "string" then
            Library:AddToRegistry(Tag, { BackgroundColor3 = Bg })
        end
        if typeof(Fg) == "string" then
            Library:AddToRegistry(Tag, { TextColor3 = Fg })
        end

        local tagTbl = {}

        function tagTbl:SetText(NewText)
            Tag.Text = tostring(NewText or "")
        end

        function tagTbl:SetVisible(Visible)
            Tag.Visible = Visible == true
        end

        function tagTbl:SetBackgroundColor(Color)
            local Resolved = ResolveColor(Color, Library.Scheme.AccentColor)
            Tag.BackgroundColor3 = Resolved
            if typeof(Color) == "string" then
                Library:AddToRegistry(Tag, { BackgroundColor3 = Color })
            else
                Library:RemoveFromRegistry(Tag)
            end
        end

        function tagTbl:SetTextColor(Color)
            local Resolved = ResolveColor(Color, Library.Scheme.FontColor)
            Tag.TextColor3 = Resolved
            if typeof(Color) == "string" then
                Library:AddToRegistry(Tag, { TextColor3 = Color })
            else
                Library:RemoveFromRegistry(Tag)
            end
        end

        function tagTbl:SetOrder(NewOrder)
            Tag.LayoutOrder = tonumber(NewOrder) or 0
        end

        function tagTbl:Remove()
            if Tag and Tag.Parent then
                Tag:Destroy()
            end
        end

        return tagTbl
    end

    function Window:AddPopup(Info, Time)
        return Library:CreatePopup(Info, Time)
    end

    Window.ShowPopup = Window.AddPopup
    Window.Popup = Window.AddPopup

    --// Ported from white558_Library.lua: Glow/Shadow/Gradient/GUITransparency/SizePosition \\--
    local function SetGlowColor(Color: Color3?)
        if not GlowImage then
            return
        end

        if GlowConfig.Gradient then
            --// The gradient supplies the tint, so the glow image itself stays white.
            Library.Registry[GlowImage] = nil
            GlowImage.ImageColor3 = Color3.fromRGB(255, 255, 255)
            return
        end

        if typeof(Color) == "Color3" then
            --// Detach from the theme so a custom color sticks across theme changes
            GlowConfig.UseAccent = false
            GlowConfig.Color = Color
            Library.Registry[GlowImage] = nil
            GlowImage.ImageColor3 = Color
        else
            --// Follow the accent color and keep updating with the theme
            GlowConfig.UseAccent = true
            Library.Registry[GlowImage] = { ImageColor3 = "AccentColor" }
            GlowImage.ImageColor3 = Library.Scheme.AccentColor
        end
    end

    --// Keep the glow soft. This is a feathered 9-slice shadow asset, so its
    --// SliceScale governs edge softness, not corner radius — shrinking it just
    --// collapses the halo into a hard squared box. A soft glow naturally reads
    --// fine behind any corner radius, so we hold it at the native slice scale.
    local function UpdateGlowShape()
        if not GlowImage then
            return
        end

        GlowImage.SliceScale = 1
    end

    local function EnsureGlow()
        if GlowImage then
            return
        end

        GlowImage = New("ImageLabel", {
            Active = false,
            BackgroundTransparency = 1,
            --// 9-slice soft shadow asset; tinted to act as a glow
            Image = "rbxassetid://6014261993",
            ImageColor3 = "AccentColor",
            ImageTransparency = GlowConfig.Transparency,
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(49, 49, 450, 450),
            Visible = false,
            ZIndex = math.max(0, MainFrame.ZIndex - 1),
            Parent = ScreenGui,
        })
        UpdateGlowShape()
        if GlowConfig.Gradient then
            SetGlowColor(nil)
        elseif GlowConfig.UseAccent then
            SetGlowColor(GlowConfig.Color)
        end

        if GlowConfig.Gradient then
            GlowGradientInstance = New("UIGradient", {
                Color = GlowConfig.ColorSequence,
                Rotation = GlowConfig.Rotation,
                Parent = GlowImage,
            })
            Library.Registry[GlowImage] = nil
            GlowImage.ImageColor3 = Color3.fromRGB(255, 255, 255)
        end

        Library:GiveSignal(RunService.RenderStepped:Connect(function()
            if not (GlowImage and MainFrame) then
                return
            end

            --// Glow follows whichever frame is on screen — the main window, or the
            --// minimized pill when collapsed — so the accent glow stays with the UI.
            local Target = if (MiniFrame and MiniFrame.Visible) then MiniFrame elseif SplashFrame and SplashFrame.Parent then SplashFrame else MainFrame

            local ShouldShow = GlowConfig.Enabled and Target.Visible and IsGuiEffectivelyVisible(Target)
            GlowImage.Visible = ShouldShow
            if not ShouldShow then
                return
            end

            local Radius = GlowConfig.Radius
            GlowImage.Position = UDim2.fromOffset(
                Target.AbsolutePosition.X - Radius,
                Target.AbsolutePosition.Y - Radius
            )
            GlowImage.Size = UDim2.fromOffset(
                Target.AbsoluteSize.X + Radius * 2,
                Target.AbsoluteSize.Y + Radius * 2
            )
        end))
    end

    --// Enabled: turn the glow on/off. Options: { Color: Color3?, Transparency: number?, Radius: number?,
    --// Gradient: boolean?, ColorSequence: ColorSequence?, Rotation: number? }
    --// With Gradient on (the default) the glow is tinted by the gradient sequence;
    --// otherwise Color defaults to (and follows) the accent color when omitted.
    function Window:SetGlow(Enabled: boolean, Options: { [string]: any }?)
        Options = typeof(Options) == "table" and Options or {}

        if typeof(Options.Transparency) == "number" then
            GlowConfig.Transparency = math.clamp(Options.Transparency, 0, 1)
        end
        if typeof(Options.Radius) == "number" then
            GlowConfig.Radius = math.max(0, Options.Radius)
        end
        if typeof(Options.Gradient) == "boolean" then
            GlowConfig.Gradient = Options.Gradient
        end
        if typeof(Options.ColorSequence) == "ColorSequence" then
            GlowConfig.ColorSequence = Options.ColorSequence
            GlowConfig.Gradient = true
        end
        if typeof(Options.Rotation) == "number" then
            GlowConfig.Rotation = Options.Rotation
        end

        GlowConfig.Enabled = Enabled == true
        WindowInfo.Glow = GlowConfig.Enabled

        if GlowConfig.Enabled then
            EnsureGlow()
            GlowImage.ImageTransparency = GlowConfig.Transparency
            UpdateGlowShape()

            if GlowGradientInstance then
                GlowGradientInstance.Enabled = GlowConfig.Gradient == true
                GlowGradientInstance.Color = GlowConfig.ColorSequence
                GlowGradientInstance.Rotation = GlowConfig.Rotation
                if GlowConfig.Gradient then
                    Library.Registry[GlowImage] = nil
                    GlowImage.ImageColor3 = Color3.fromRGB(255, 255, 255)
                end
            elseif not GlowConfig.Gradient and Options.Color == nil then
                SetGlowColor(GlowConfig.Color)
            end

            if Options.Color ~= nil then
                SetGlowColor(typeof(Options.Color) == "Color3" and Options.Color or nil)
            end
        elseif GlowImage then
            GlowImage.Visible = false
            GlowImage.ImageTransparency = GlowConfig.Transparency
        end

        return Window
    end

    --// Soft drop shadow (separate from accent glow)
    local function EnsureShadow()
        if ShadowImage then
            return
        end

        local ShadowColorValue = GetSchemeValue(ShadowConfig.Color) or Library.Scheme.DarkColor

        ShadowImage = New("ImageLabel", {
            Active = false,
            BackgroundTransparency = 1,
            Image = "rbxassetid://6014261993",
            ImageColor3 = ShadowColorValue,
            ImageTransparency = ShadowConfig.Transparency,
            ScaleType = Enum.ScaleType.Slice,
            SliceCenter = Rect.new(49, 49, 450, 450),
            Visible = false,
            ZIndex = -1,
            Parent = ScreenGui,
        })

        if typeof(ShadowConfig.Color) == "string" then
            Library:AddToRegistry(ShadowImage, { ImageColor3 = ShadowConfig.Color })
        end

        Library:GiveSignal(RunService.RenderStepped:Connect(function()
            if not (ShadowImage and MainFrame) then
                return
            end

            local Target = if (MiniFrame and MiniFrame.Visible) then MiniFrame else MainFrame
            local ShouldShow = ShadowConfig.Enabled and Target.Visible and Library.Toggled
            ShadowImage.Visible = ShouldShow
            if not ShouldShow then
                return
            end

            local Size = ShadowConfig.Size
            local Offset = ShadowConfig.Offset
            ShadowImage.Position = UDim2.fromOffset(
                Target.AbsolutePosition.X - Size + Offset.X,
                Target.AbsolutePosition.Y - Size + Offset.Y
            )
            ShadowImage.Size = UDim2.fromOffset(
                Target.AbsoluteSize.X + Size * 2,
                Target.AbsoluteSize.Y + Size * 2
            )
        end))
    end

    function Window:SetShadow(Enabled: boolean, Options: { [string]: any }?)
        Options = typeof(Options) == "table" and Options or {}

        if typeof(Options.Transparency) == "number" then
            ShadowConfig.Transparency = math.clamp(Options.Transparency, 0, 1)
        end
        if typeof(Options.Size) == "number" then
            ShadowConfig.Size = math.max(0, Options.Size)
        end
        if typeof(Options.Offset) == "Vector2" then
            ShadowConfig.Offset = Options.Offset
        end
        if Options.Color ~= nil then
            ShadowConfig.Color = Options.Color
            if ShadowImage then
                local Resolved = typeof(Options.Color) == "Color3" and Options.Color
                    or GetSchemeValue(Options.Color)
                    or Library.Scheme.DarkColor
                ShadowImage.ImageColor3 = Resolved
                if typeof(Options.Color) == "string" then
                    Library:AddToRegistry(ShadowImage, { ImageColor3 = Options.Color })
                else
                    Library:RemoveFromRegistry(ShadowImage)
                end
            end
        end

        ShadowConfig.Enabled = Enabled == true
        WindowInfo.Shadow = ShadowConfig.Enabled

        if ShadowConfig.Enabled then
            EnsureShadow()
            if ShadowImage then
                ShadowImage.ImageTransparency = ShadowConfig.Transparency
            end
        elseif ShadowImage then
            ShadowImage.Visible = false
        end

        return Window
    end

    --// Optional translucent GUI mode. This affects the window chrome/background
    --// surfaces while leaving controls readable.
    function Window:SetGUITransparency(Enabled: boolean, Transparency: number?)
        TransparentGUI = Enabled == true
        WindowInfo.TransparentGUI = TransparentGUI

        local Alpha = typeof(Transparency) == "number" and math.clamp(Transparency, 0, 0.95) or 0.28
        if MainFrame then
            MainFrame.BackgroundTransparency = TransparentGUI and Alpha or 0
        end
        if Tabs then
            Tabs.BackgroundTransparency = TransparentGUI and math.min(1, Alpha + 0.08) or 0
        end
        if Container then
            Container.BackgroundTransparency = TransparentGUI and math.min(1, Alpha + 0.04) or 0
        end
        if BottomBackground then
            BottomBackground.BackgroundTransparency = TransparentGUI and math.min(1, Alpha + 0.04) or 0
        end
        return Window
    end

    Library.SetGUITransparency = function(_, Enabled, Transparency)
        return Window:SetGUITransparency(Enabled, Transparency)
    end

    local function RefreshWindowGradient()
        if not GradientFrame then
            return
        end
        local Gradient = GradientFrame:FindFirstChildOfClass("UIGradient")
        if not Gradient then
            return
        end
        if not WindowInfo.GradientColorSequence then
            Gradient.Color = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Library.Scheme.AccentColor),
                ColorSequenceKeypoint.new(1, Library.Scheme.BackgroundColor),
            })
        end
    end

    function Window:SetGradient(Enabled: boolean, GradientInfo: { [string]: any }?)
        GradientInfo = typeof(GradientInfo) == "table" and GradientInfo or {}
        WindowInfo.Gradient = Enabled == true
        GradientEnabled = WindowInfo.Gradient

        if not Enabled then
            if GradientFrame then
                GradientFrame.Visible = false
            end
            if not TransparentGUI then
                if Tabs then Tabs.BackgroundTransparency = 0 end
                if Container then Container.BackgroundTransparency = 0 end
                if BottomBackground then BottomBackground.BackgroundTransparency = 0 end
            end
            return Window
        end

        if not GradientFrame then
            GradientFrame = New("Frame", {
                BackgroundColor3 = Color3.new(1, 1, 1),
                BackgroundTransparency = 0,
                BorderSizePixel = 0,
                ClipsDescendants = true,
                Size = UDim2.fromScale(1, 1),
                ZIndex = 0,
                Parent = MainFrame,
            })
            --// Put behind content: ZIndex 0 keeps it under the ZIndex 1 content
            --// siblings, so it only tints the window background showing through.
            local Gradient = New("UIGradient", {
                Parent = GradientFrame,
            })
            GradientFrame:SetAttribute("GradientRef", true)
            Library:AddToRegistry(Gradient, { Color = function()
                return WindowInfo.GradientColorSequence or ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Library.Scheme.AccentColor),
                    ColorSequenceKeypoint.new(1, Library.Scheme.BackgroundColor),
                })
            end })
            local MainCorner = MainFrame:FindFirstChildOfClass("UICorner")
            if MainCorner then
                New("UICorner", { CornerRadius = MainCorner.CornerRadius, Parent = GradientFrame })
            end
        end

        local Gradient = GradientFrame:FindFirstChildOfClass("UIGradient")
        if not Gradient then
            Gradient = New("UIGradient", { Parent = GradientFrame })
        end

        local ColorSeq = GradientInfo.ColorSequence or WindowInfo.GradientColorSequence
        if not ColorSeq then
            ColorSeq = ColorSequence.new({
                ColorSequenceKeypoint.new(0, Library.Scheme.AccentColor),
                ColorSequenceKeypoint.new(1, Library.Scheme.BackgroundColor),
            })
        end
        Gradient.Color = ColorSeq

        local Transparency = GradientInfo.Transparency or WindowInfo.GradientTransparency
        if Transparency then
            Gradient.Transparency = Transparency
        end

        Gradient.Rotation = GradientInfo.Rotation or WindowInfo.GradientRotation or 35
        if Tabs then Tabs.BackgroundTransparency = 1 end
        if Container then Container.BackgroundTransparency = 1 end
        if BottomBackground then BottomBackground.BackgroundTransparency = 1 end
        RefreshWindowGradient()
        GradientFrame.Visible = true

        return Window
    end

    --// Current window size and position (offset UDim2s)
    function Window:GetSizePosition(): (UDim2, UDim2)
        return MainFrame.Size, MainFrame.Position
    end

    --// Apply a size and/or position, clamped to the viewport and min size, then
    --// relayout the tabs the same way a manual resize does.
    function Window:SetSizePosition(Size: UDim2?, Position: UDim2?)
        local Camera = workspace.CurrentCamera
        local ViewportSize = (Camera and Camera.ViewportSize) or Vector2.new(1920, 1080)

        if typeof(Size) == "UDim2" then
            local MaxX = math.max(Library.MinSize.X, ViewportSize.X - 64)
            local MaxY = math.max(Library.MinSize.Y, ViewportSize.Y - 64)

            MainFrame.Size = UDim2.new(
                Size.X.Scale,
                math.clamp(Size.X.Offset, Library.MinSize.X, MaxX),
                Size.Y.Scale,
                math.clamp(Size.Y.Offset, Library.MinSize.Y, MaxY)
            )

            for _, Tab in Library.Tabs do
                Tab:Resize(true)
            end
        end

        if typeof(Position) == "UDim2" then
            MainFrame.Position = Position
        end

        return Window
    end

    --// A string, or a list of segments: { Text, Copyable, CopyText }
    function Window:SetCornerRadius(Radius: number)
        assert(typeof(Radius) == "number", "Expected number for Radius got: " .. typeof(Radius))
        Radius = math.min(Radius, 20)

        local RadiusHalf = UDim.new(0, Radius / 2)
        local RadiusUDim = UDim.new(0, Radius)
        local HalfCurrent = Library.CornerRadius / 2

        for _, UICorner in Library.Corners do
            if math.abs(UICorner.CornerRadius.Offset - HalfCurrent) < 0.001 then
                UICorner.CornerRadius = RadiusHalf
            else
                UICorner.CornerRadius = RadiusUDim
            end
        end

        for _, UICorner in Library.SpecificCorners do
            SetUICorner(UICorner, "TopRightRadius", RadiusHalf)
            SetUICorner(UICorner, "TopLeftRadius", RadiusHalf)
            SetUICorner(UICorner, "BottomRightRadius", RadiusHalf)
            SetUICorner(UICorner, "BottomLeftRadius", RadiusHalf)
        end

        local PillUDim = Radius > 0 and UDim.new(1, 0) or UDim.new(0, 0)
        for _, UICorner in Library.PillCorners do
            UICorner.CornerRadius = PillUDim
        end

        Library.CornerRadius = Radius
        WindowInfo.CornerRadius = Radius

        ResizeButton.Position = UDim2.new(1, -Radius / 4, 0, 0)
        BottomBackground.Size = UDim2.new(1, 0, 0, 20 + Radius)

        for _, Menu in Library.ContextMenus do
            if Menu.Destroyed then
                continue
            end

            if typeof(Menu.ActiveCallback) ~= "function" then
                continue
            end

            if not Menu.Active then
                local HolderActive = false
                for _, Other in Library.ContextMenus do
                    if Other == Menu then 
                        continue
                    end
   
                    if Other.Active and Other.Holder == Menu.Holder then
                        HolderActive = true
                        break
                    end
                end

                if HolderActive then
                    continue
                end

                Menu.ActiveCallback(false)
                continue
            end

            Menu.ActiveCallback(true)
        end

        for _, Option in Options do
            if Option.Type == "Dropdown" and Option.RefreshPool then
                Option:RefreshPool()
            end
        end

        for _, Tab in Library.Tabs do
            if Tab.IsKeyTab then
                continue
            end

            for _, Tabbox in Tab.Tabboxes do
                Tabbox:UpdateCorners()
            end
        end
    end

    function Window:SetAnimations(Animations: { [string]: boolean }?, TabTransitionTime: number?, TabSwipeOffset: number?, TabSwipeFrom: ("left" | "right" | "top" | "bottom" | string)?)
        if typeof(Animations) == "table" then
            WindowInfo.Animations = Animations
            Library.Animations = Animations
        end

        if typeof(TabTransitionTime) == "number" then
            local TweenInfo = TweenInfo.new(
                math.max(0, TabTransitionTime or 0.22),
                Enum.EasingStyle.Quad,
                Enum.EasingDirection.Out
            )

            WindowInfo.TabTransitionInfo = TweenInfo
            Library.TabTransitionInfo = TweenInfo
        end

        if typeof(TabSwipeOffset) == "number" then
            TabSwipeOffset = math.max(1, TabSwipeOffset)

            WindowInfo.TabSwipeOffset = TabSwipeOffset
            Library.TabSwipeOffset = TabSwipeOffset
        end

        if typeof(TabSwipeFrom) == "string" then
            TabSwipeFrom = string.lower(TabSwipeFrom)

            WindowInfo.TabSwipeFrom = TabSwipeFrom
            Library.TabSwipeFrom = TabSwipeFrom
        end
    end

    local function ApplyCompact()
        if IsTopTabs then
            IsCompact = false
            return
        end

        IsCompact = Window:GetSidebarWidth() <= WindowInfo.SidebarCompactWidth
        if WindowInfo.DisableCompactingSnap then
            IsCompact = Window:GetSidebarWidth() <= WindowInfo.CompactWidthActivation
        end

        WindowTitle.Visible = not IsCompact
        if not WindowInfo.Icon then
            WindowIcon.Visible = IsCompact
        end

        for _, Button in Library.TabButtons do
            if Button.Indicator then
                Button.Indicator.Position = UDim2.new(0, GetTabIndicatorLeft(Button.Icon), 1, -6)
            end

            if not Button.Icon then
                continue
            end

            local IconSize = IsCompact and 22 or 18
            local IconX = GetTabIconX(IconSize)

            Button.Label.Visible = not IsCompact
            Button.Icon.AnchorPoint = Vector2.new(0, 0.5)
            Button.Icon.Position = UDim2.new(0, IconX, 0.5, 0)
            Button.Icon.Size = UDim2.fromOffset(IconSize, IconSize)

            Button.Label.Position = UDim2.fromOffset(IconX + IconSize + 6, 0)
            Button.Label.Size = UDim2.new(1, -(IconX + IconSize + 6), 1, 0)
            Button.Padding.PaddingBottom = UDim.new(0, IsCompact and 6 or 11)
            Button.Padding.PaddingLeft = UDim.new(0, IsCompact and 0 or 12)
            Button.Padding.PaddingRight = UDim.new(0, IsCompact and 0 or 12)
            Button.Padding.PaddingTop = UDim.new(0, IsCompact and 6 or 11)
        end

        --// Keep bottom panels (user profile, avatar panel) in sync with compact mode
        if UserProfileRefs.SetCompact then
            UserProfileRefs.SetCompact(IsCompact)
        end
        if AvatarPanelRefs.SetCompact then
            AvatarPanelRefs.SetCompact(IsCompact)
        end

        SnapTabSelectBox()
    end

    function Window:IsSidebarCompacted()
        return IsCompact
    end

    --// Ported from white558_Library.lua: minimize state + minimized labels \--
    function ApplyWindowVisibility()
        MainFrame.Visible = Library.Toggled and not Minimized

        if MiniFrame then
            MiniFrame.Visible = Library.Toggled and Minimized
        end
    end

    function Window:IsMinimized()
        return Minimized
    end

    function Window:SetMinimized(Value: boolean?)
        if not MiniFrame then
            return
        end

        if Value == nil then
            Value = not Minimized
        end
        Value = Value and true or false

        if Value == Minimized then
            return
        end
        Minimized = Value

        if Minimized then
            --// Open the pill where the window was, so it does not jump across the screen
            MiniFrame.Position = MainFrame.Position
            MiniFrame.AnchorPoint = MainFrame.AnchorPoint
        else
            MainFrame.Position = MiniFrame.Position
            MainFrame.AnchorPoint = MiniFrame.AnchorPoint
        end

        ApplyWindowVisibility()
    end

    function Window:ToggleMinimized()
        Window:SetMinimized(not Minimized)
    end

    --// Passing nil or an empty string hands the line back to the automatic tab name
    function Window:SetMinimizedSubtitle(Text: string?)
        if not MiniSubtitle then
            return
        end

        Text = Text or ""
        MiniSubtitleExplicit = Text ~= ""

        if MiniSubtitleExplicit then
            MiniSubtitle.Text = Text
            MiniSubtitle.Visible = true
        elseif Library.ActiveTab then
            MiniSubtitle.Text = Library.ActiveTab.Name or ""
            MiniSubtitle.Visible = MiniSubtitle.Text ~= ""
        else
            MiniSubtitle.Visible = false
        end
    end

    --// A line of text on the minimized card, for status a script wants visible while
    --// the window is collapsed. Returns a handle so it can be updated or removed.
    function Window:AddMinimizedLabel(Text: string?)
        if not MiniBody then
            return
        end

        local Label = New("TextLabel", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            LayoutOrder = #MiniLabels,
            Size = UDim2.new(1, 0, 0, 0),
            Text = Text or "",
            TextSize = 13,
            TextTransparency = 0.25,
            TextWrapped = true,
            TextXAlignment = Enum.TextXAlignment.Left,
            Parent = MiniBody,
        })

        local Handle = {
            Label = Label,
            Type = "MinimizedLabel",
        }

        function Handle:SetText(Value: string?)
            Label.Text = Value or ""
        end

        function Handle:SetVisible(Value: boolean)
            Label.Visible = Value and true or false
        end

        function Handle:Destroy()
            local Index = table.find(MiniLabels, Handle)
            if Index then
                table.remove(MiniLabels, Index)
            end

            Label:Destroy()
            MiniBody.Visible = #MiniLabels > 0
        end

        table.insert(MiniLabels, Handle)
        MiniBody.Visible = true

        return Handle
    end

    function Window:ClearMinimizedLabels()
        for Index = #MiniLabels, 1, -1 do
            MiniLabels[Index]:Destroy()
        end
    end

    function Window:SetCompact(State)
        Window:SetSidebarWidth(State and WindowInfo.SidebarCompactWidth or LastExpandedWidth)
    end

    function Window:GetSidebarWidth()
        return Tabs.Size.X.Offset
    end

    function Window:SetSidebarWidth(Width)
        if IsTopTabs then
            return
        end

        Width = math.clamp(Width, WindowInfo.SidebarCompactWidth, MainFrame.Size.X.Offset - WindowInfo.MinContainerWidth - 1)

        DividerLine.Position = UDim2.fromOffset(Width, 0)

        TitleHolder.Size = UDim2.new(0, Width, 1, 0)
        RightWrapper.Size = UDim2.new(1, -Width - 57 - 1, 1, -16)
        local Reserved = 0
        if UserProfileRefs.Holder and UserProfileRefs.Holder.Visible then Reserved = Reserved + 56 end
        if AvatarPanelRefs.Holder and AvatarPanelRefs.Holder.Visible then Reserved = Reserved + 56 end
        Tabs.Size = UDim2.new(0, Width, 1, -70 - Reserved)
        Container.Size = UDim2.new(1, -Width - 1, 1, -70)

        if WindowInfo.EnableCompacting then
            ApplyCompact()
        end
        if not IsCompact then
            LastExpandedWidth = Width
        end
    end

    function Window:ShowTabInfo(Name, Description)
        CurrentTabLabel.Text = Name
        CurrentTabDescription.Text = Description

        if not IsTopTabs then
            if IsDefaultSearchbarSize then
                SearchBox.Size = UDim2.fromScale(0.5, 1)
            end
            CurrentTabInfo.Visible = true
        end

        --// Keep the minimized card in step unless a subtitle was set explicitly
        if MiniSubtitle and not MiniSubtitleExplicit then
            Name = Name or ""
            MiniSubtitle.Text = Name
            MiniSubtitle.Visible = Name ~= ""
        end
    end

    function Window:HideTabInfo()
        CurrentTabInfo.Visible = false
        if IsDefaultSearchbarSize then
            SearchBox.Size = UDim2.fromScale(1, 1)
        end
    end

    function Window:AddTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil
        local Layout = nil

        local function IsSingleLayout(Value): boolean
            if Value == 1 or Value == true then
                return true
            end
            if typeof(Value) == "string" then
                local Lowered = Value:lower()
                return Lowered == "single" or Lowered == "center" or Lowered == "centre" or Lowered == "one"
            end
            return false
        end

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
            Layout = Info.Layout
            if Info.SingleColumn ~= nil then
                Layout = Info.SingleColumn and "Single" or "Dual"
            end
        else
            Name = select(1, ...)
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        local SingleColumn = IsSingleLayout(Layout)

        local TabButton: TextButton
        local TabIndicator
        local TabLabel
        local TabIcon
        local ButtonHolder
        local ButtonPadding
        local TabAura
        local TabAuraRing
        local TabAuraGlowStrokes = {}

        local TabContainer
        local TabLeft
        local TabRight

        --// Sub tabs (ported from white558): content-area bar + per-sub-tab sides
        local SubTabBar
        local SubTabButtons
        local SubTabBarLayout
        local SubTabUnderline
        local SubTabUnderlineTween
        local SubTabUnderlineSettling = false
        local SubTabAlignment = "Center"
        local MoveSubTabUnderline
        --// Sidebar nested list is not built in this fork (no TabHolder);
        --// entries stay nil and all uses are nil-guarded
        local SidebarList = nil
        local SidebarListLayout = nil
        local SidebarListTween = nil
        local SidebarEntries = {}
        local Expanded = false
        local TabChevron = nil

        Icon = Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                AutomaticSize = IsTopTabs and Enum.AutomaticSize.X or Enum.AutomaticSize.None,
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = IsTopTabs and UDim2.fromOffset(0, 36) or UDim2.new(1, 0, 0, 40),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, IsTopTabs and 18 or TabButtonsStyle.CornerRadius),
                Parent = TabButton,
            })

            if TabButtonsStyle.ActiveAura ~= false then
                local AuraColors = typeof(TabButtonsStyle.ActiveAuraColorSequence) == "ColorSequence"
                    and TabButtonsStyle.ActiveAuraColorSequence
                    or ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 45, 45)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 0, 0)),
                    })
                local AuraTransparency = typeof(TabButtonsStyle.ActiveAuraTransparency) == "NumberSequence"
                    and TabButtonsStyle.ActiveAuraTransparency
                    or NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 0.2),
                        NumberSequenceKeypoint.new(1, 0.5),
                    })
                local AuraRotation = tonumber(TabButtonsStyle.ActiveAuraRotation) or 45
                local AuraGlowSize = math.clamp(tonumber(TabButtonsStyle.ActiveAuraGlowSize) or 1, 0, 12)
                local AuraKeypoints = AuraColors.Keypoints
                local AuraFirstColor = AuraKeypoints[1] and AuraKeypoints[1].Value
                    or Color3.fromRGB(255, 45, 45)
                local AuraLastColor = AuraKeypoints[#AuraKeypoints] and AuraKeypoints[#AuraKeypoints].Value
                    or Color3.fromRGB(0, 0, 0)

                --// Outer glow: stacked contextual strokes spilling past the tab edge.
                --// Parenting it to TabButton keeps it clear of the Tabs UIListLayout.
                local AuraGlow = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.new(1, AuraGlowSize * 2, 1, AuraGlowSize * 2),
                    Parent = TabButton,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(0, (IsTopTabs and 18 or TabButtonsStyle.CornerRadius) + AuraGlowSize),
                    Parent = AuraGlow,
                })
                local AuraGlowSteps = 3
                for Step = 1, AuraGlowSteps do
                    local StepT = Step / AuraGlowSteps
                    local GlowStroke = New("UIStroke", {
                        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                        Color = AuraFirstColor,
                        Thickness = Step,
                        Transparency = 1,
                        Parent = AuraGlow,
                    })
                    table.insert(TabAuraGlowStrokes, {
                        Stroke = GlowStroke,
                        ActiveTransparency = 0.2 + StepT * 0.55,
                    })
                end

                --// Gradient outline ring just outside the tab edge, with no fill
                --// inside: the ring is 4px larger than the tab and the dark cover
                --// below hides its center, leaving only the gradient border.
                local AuraRadius = IsTopTabs and 18 or TabButtonsStyle.CornerRadius
                TabAuraRing = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    BackgroundColor3 = Color3.fromRGB(255, 255, 255),
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.new(1, 4, 1, 4),
                    Parent = TabButton,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(0, AuraRadius + 2),
                    Parent = TabAuraRing,
                })
                New("UIGradient", {
                    Color = AuraColors,
                    Rotation = AuraRotation,
                    Transparency = AuraTransparency,
                    Parent = TabAuraRing,
                })

                --// Dark inner cover (same color as the tab background itself).
                TabAura = New("Frame", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 1),
                    Parent = TabButton,
                })
                New("UICorner", {
                    CornerRadius = UDim.new(0, AuraRadius),
                    Parent = TabAura,
                })
                --// Slight red tint inside the active tab (still no gradient fill),
                --// following MainColor when the theme changes.
                TabAura.BackgroundColor3 = Library.Scheme.MainColor:Lerp(Color3.fromRGB(255, 45, 45), 0.06)
                Library:AddToRegistry(TabAura, {
                    BackgroundColor3 = function()
                        return Library.Scheme.MainColor:Lerp(Color3.fromRGB(255, 45, 45), 0.06)
                    end,
                })
            end

            if TabButtonsStyle.Indicator then
                local IsVertical = TabButtonsStyle.IndicatorOrientation == "vertical"
                TabIndicator = New("Frame", {
                    AnchorPoint = IsVertical and Vector2.new(0, 0.5) or Vector2.new(0, 1),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Position = IsVertical
                        and UDim2.new(0, 4, 0.5, 0)
                        or UDim2.new(0, IsCompact and 10 or 11, 1, -6),
                    Size = IsVertical
                        and UDim2.fromOffset(TabButtonsStyle.IndicatorWidth, TabButtonsStyle.IndicatorHeight)
                        or UDim2.fromOffset(TabButtonsStyle.IndicatorHeight, TabButtonsStyle.IndicatorWidth),
                    ZIndex = 2,
                    Parent = TabButton,
                })

                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = TabIndicator,
                })
            end

            ButtonHolder = New("Frame", {
                AutomaticSize = IsTopTabs and Enum.AutomaticSize.X or Enum.AutomaticSize.None,
                BackgroundTransparency = 1,
                Size = IsTopTabs and UDim2.new(0, 0, 1, 0) or UDim2.fromScale(1, 1),
                Parent = TabButton,
            })
            if IsTopTabs then
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Parent = ButtonHolder,
                })
            end
            ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsTopTabs and 0 or (IsCompact and 6 or 11)),
                --// Compact has no side padding: the icon is already centered by
                --// GetTabIconX, and extra padding would push it right
                PaddingLeft = UDim.new(0, IsTopTabs and 14 or (IsCompact and 0 or 12)),
                PaddingRight = UDim.new(0, IsTopTabs and 14 or (IsCompact and 0 or 12)),
                PaddingTop = UDim.new(0, IsTopTabs and 0 or (IsCompact and 6 or 11)),
                Parent = ButtonHolder,
            })
            local IconSize = IsCompact and 22 or 18
            local IconX = GetTabIconX(IconSize)
            TabLabel = New("TextLabel", {
                AutomaticSize = IsTopTabs and Enum.AutomaticSize.XY or Enum.AutomaticSize.None,
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Position = IsTopTabs and UDim2.fromOffset(0, 0) or UDim2.fromOffset(IconX + IconSize + 6, 0),
                Size = IsTopTabs and UDim2.fromOffset(0, 0) or UDim2.new(1, -(IconX + IconSize + 6), 1, 0),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = ButtonHolder,
            })

            if Icon then
                TabIcon = New("ImageLabel", {
                    AnchorPoint = IsTopTabs and Vector2.zero or Vector2.new(0, 0.5),
                    BackgroundTransparency = 1,
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    LayoutOrder = 0,
                    Position = IsTopTabs and UDim2.fromOffset(0, 0) or UDim2.new(0, IconX, 0.5, 0),
                    ScaleType = Enum.ScaleType.Fit,
                    Size = UDim2.fromOffset(IconSize, IconSize),
                    ZIndex = 2,
                    Parent = ButtonHolder,
                })
                Library:ApplyLucideIcon(TabIcon, Icon)

                if TabIndicator and not IsTopTabs and TabButtonsStyle.IndicatorOrientation ~= "vertical" then
                    TabIndicator.Position = UDim2.new(0, GetTabIndicatorLeft(TabIcon), 1, -6)
                end
            end

            table.insert(Library.TabButtons, {
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
                Indicator = TabIndicator,
            })

            --// Tab Container \\--
            TabContainer = New("Frame", {
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })

            TabLeft = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, -3, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 2),
                Parent = TabLeft,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = TabLeft,
            })
            do
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabLeft,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabLeft,
                })
            end

            TabRight = New("ScrollingFrame", {
                AnchorPoint = Vector2.new(1, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromScale(1, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, -3, 1, 0),
                Parent = TabContainer,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 2),
                Parent = TabRight,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 2),
                PaddingLeft = UDim.new(0, 2),
                PaddingRight = UDim.new(0, 2),
                PaddingTop = UDim.new(0, 2),
                Parent = TabRight,
            })
            do
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = TabRight,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = TabRight,
                })
            end
        end

        --// Tab Table \\--
        local Tab = {
            Name = Name,
            Description = Description,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Connections = {},
            Destroyed = false,

            Window = Window,
            Button = TabButton,
            IconHolder = ButtonHolder,
            IconRef = TabIcon,
            Container = TabContainer,
            ActiveAura = TabAura,
            Sides = {
                TabLeft,
                TabRight,
            },
            WarningBox = {
                IsNormal = false,
                LockSize = false,
                Visible = false,
                Title = "WARNING",
                Text = "",
            },

            Groupboxes = {},
            Tabboxes = {},
            DependencyGroupboxes = {},

            Type = "Tab",
            SubTabs = {},
            ActiveSubTab = nil,
        }

        --// Warning Box \\--
        local WarningBoxHolder = New("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y,
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 7),
            Size = UDim2.fromScale(1, 0),
            Visible = false,
            Parent = TabContainer,
        })

        local WarningBox
        local WarningBoxOutline
        local WarningBoxShadowOutline
        local WarningBoxScrollingFrame
        local WarningTitle
        local WarningStroke
        local WarningText
        do
            WarningBox = New("Frame", {
                BackgroundColor3 = Color3.fromRGB(127, 0, 0),
                Position = UDim2.fromOffset(2, 0),
                Size = UDim2.new(1, -5, 0, 0),
                Parent = WarningBoxHolder,
            })
            Library:AddToRegistry(WarningBox, {
                BackgroundColor3 = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.BackgroundColor or Color3.fromRGB(127, 0, 0)
                end
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = WarningBox,
                })
            )
            WarningBoxOutline, WarningBoxShadowOutline = Library:AddOutline(WarningBox)
            Library:AddToRegistry(WarningBoxOutline, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(255, 50, 50)
                end
            })
            Library:AddToRegistry(WarningBoxShadowOutline, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.DarkColor or Color3.fromRGB(85, 0, 0)
                end
            })

            WarningBoxScrollingFrame = New("ScrollingFrame", {
                BackgroundTransparency = 1,
                BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1),
                CanvasSize = UDim2.new(0, 0, 0, 0),
                ScrollBarThickness = 3,
                ScrollingDirection = Enum.ScrollingDirection.Y,
                Parent = WarningBox,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingLeft = UDim.new(0, 6),
                PaddingRight = UDim.new(0, 6),
                PaddingTop = UDim.new(0, 4),
                Parent = WarningBoxScrollingFrame,
            })

            WarningTitle = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -4, 0, 14),
                Text = "",
                TextColor3 = Color3.fromRGB(255, 50, 50),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = WarningBoxScrollingFrame,
            })
            Library:AddToRegistry(WarningTitle, {
                TextColor3 = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.FontColor or Color3.fromRGB(255, 50, 50)
                end
            })

            WarningStroke = New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = Color3.fromRGB(169, 0, 0),
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningTitle,
            })
            Library:AddToRegistry(WarningStroke, {
                Color = function()
                    return Tab.WarningBox.IsNormal == true and Library.Scheme.OutlineColor or Color3.fromRGB(169, 0, 0)
                end
            })

            WarningText = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(0, 16),
                Size = UDim2.new(1, -4, 0, 0),
                Text = "",
                TextSize = 14,
                TextWrapped = true,
                Parent = WarningBoxScrollingFrame,
                TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top,
            })

            New("UIStroke", {
                ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
                Color = "DarkColor",
                LineJoinMode = Enum.LineJoinMode.Miter,
                Parent = WarningText,
            })
        end

        local PlayerBannerHolder = New("Frame", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(0, 7),
            Size = UDim2.fromScale(1, 0),
            Visible = false,
            ZIndex = 3,
            Parent = TabContainer,
        })
        local PlayerBanners = {}

        local function LayoutPlayerBanners(): number
            local Height = 0

            for _, Card in PlayerBanners do
                if not Card.Visible then
                    continue
                end

                Card.Holder.Position = UDim2.fromOffset(Card.Holder.Position.X.Offset, Height)
                Height += Card:GetTotalHeight() + 6
            end

            PlayerBannerHolder.Visible = Height > 0
            PlayerBannerHolder.Size = UDim2.new(1, 0, 0, math.max(0, Height - 6))

            return PlayerBannerHolder.Visible and PlayerBannerHolder.Size.Y.Offset or 0
        end

        local function ApplyPlayerBannerOffset(Offset: number): number
            local Height = LayoutPlayerBanners()
            if Height <= 0 then
                return Offset
            end

            PlayerBannerHolder.Position = UDim2.fromOffset(0, Offset + 7)
            return Offset + 7 + Height + 1
        end

        --// Tab Handlers \\--
        function Tab:UpdateWarningBox(Info)
            if typeof(Info.IsNormal) == "boolean" then
                Tab.WarningBox.IsNormal = Info.IsNormal
            end
            if typeof(Info.LockSize) == "boolean" then
                Tab.WarningBox.LockSize = Info.LockSize
            end
            if typeof(Info.Visible) == "boolean" then
                Tab.WarningBox.Visible = Info.Visible
            end
            if typeof(Info.Title) == "string" then
                Tab.WarningBox.Title = Info.Title
            end
            if typeof(Info.Text) == "string" then
                Tab.WarningBox.Text = Info.Text
            end

            WarningBoxHolder.Visible = Tab.WarningBox.Visible
            WarningTitle.Text = Tab.WarningBox.Title
            WarningText.Text = Tab.WarningBox.Text
            Tab:Resize(true)

            WarningBox.BackgroundColor3 = Library.Registry[WarningBox].BackgroundColor3()
            WarningBoxShadowOutline.Color = Library.Registry[WarningBoxShadowOutline].Color()
            WarningBoxOutline.Color = Library.Registry[WarningBoxOutline].Color()
            WarningTitle.TextColor3 = Library.Registry[WarningTitle].TextColor3()
            WarningStroke.Color = Library.Registry[WarningStroke].Color()
        end

        function Tab:RefreshSides()
            local Offset = WarningBoxHolder.Visible and WarningBox.Size.Y.Offset + 8 or 0
            Offset = ApplyPlayerBannerOffset(Offset)
            for _, Side in Tab.Sides do
                Side.Position = UDim2.new(Side.Position.X.Scale, 0, 0, Offset)
                Side.Size = UDim2.new(0.5, -3, 1, -Offset)
            end

            for _, SubTab in Tab.SubTabs do
                SubTab:RefreshSides()
            end
        end

        function Tab:Resize(ResizeWarningBox: boolean?)
            if ResizeWarningBox then
                local MaximumSize = math.floor(TabContainer.AbsoluteSize.Y / 3.25)
                local _, YText = Library:GetTextBounds(
                    WarningText.Text,
                    Library.Scheme.Font,
                    WarningText.TextSize,
                    WarningText.AbsoluteSize.X
                )

                local YBox = 24 + YText
                if Tab.WarningBox.LockSize == true and YBox >= MaximumSize then
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, YBox)
                    YBox = MaximumSize
                else
                    WarningBoxScrollingFrame.CanvasSize = UDim2.fromOffset(0, 0)
                end

                WarningText.Size = UDim2.new(1, -4, 0, YText)
                WarningBox.Size = UDim2.new(1, -5, 0, YBox + 4)
            end

            Tab:RefreshSides()
        end

        function Tab:AddPlayerInfo(Idx, Info)
            if Tab.Destroyed then return nil end

            Info = Library:Validate(Info, Templates.PlayerInfo)

            local PlayerInfo = CreatePlayerCard(Info, PlayerBannerHolder, false, PLAYER_CARD_BANNER_INSET, function()
                Tab:RefreshSides()
            end)

            table.insert(PlayerBanners, PlayerInfo)
            Tab:RefreshSides()

            if Idx then
                Options[Idx] = PlayerInfo
            end

            function PlayerInfo:Destroy()
                PlayerInfo.Destroyed = true

                for _, Connection in PlayerInfo.Connections do
                    Connection:Disconnect()
                end

                if PlayerInfo.Holder then
                    PlayerInfo.Holder:Destroy()
                end

                local BannerIdx = table.find(PlayerBanners, PlayerInfo)
                if BannerIdx then
                    table.remove(PlayerBanners, BannerIdx)
                end

                Tab:RefreshSides()

                if Idx then
                    Options[Idx] = nil
                end
            end

            return PlayerInfo
        end

        local function AddTabbox(self, Info)
            Info = Library:Validate(Info, Templates.Tabbox)
            local ParentObj = self

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error(string.format("Invalid side: %s", Info.Side))
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = if ParentObj.Type == "Groupbox" then ParentObj.Container else (Info.Side == 1 and TabLeft or TabRight),
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = BoxHolder,
            })

            local TabboxHolder
            local TabboxButtons
            local TabboxUnderline

            do
                TabboxHolder = New("Frame", {
                    BackgroundColor3 = "BackgroundColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = TabboxHolder,
                    })
                )
                Library:AddOutline(TabboxHolder)

                TabboxButtons = New("Frame", {
                    BackgroundTransparency = 1,
                    Size = UDim2.new(1, 0, 0, 34),
                    Parent = TabboxHolder,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalFlex = Enum.UIFlexAlignment.Fill,
                    Parent = TabboxButtons,
                })
            end
                --// Ported from white558: header divider + sliding accent underline \--
                --// Full-width separator under the tab row (header divider)
                Library:MakeLine(TabboxHolder, {
                    Position = UDim2.fromOffset(0, 34),
                    Size = UDim2.new(1, 0, 0, 1),
                })

                --// Accent underline that slides to the active tab
                TabboxUnderline = New("Frame", {
                    AnchorPoint = Vector2.new(0, 1),
                    BackgroundColor3 = "AccentColor",
                    BorderSizePixel = 0,
                    Position = UDim2.fromOffset(0, 35),
                    Size = UDim2.fromOffset(0, 2),
                    Visible = false,
                    ZIndex = 3,
                    Parent = TabboxHolder,
                })

            local TotalTabs = 0
            local FirstTab
            local LastTab

            local Tabbox: any = {
                Type = "Tabbox",

                Connections = {},
                Destroyed = false,

                Visible = true,
                ActiveTab = nil,

                BoxHolder = BoxHolder,
                Holder = TabboxHolder,
                Tabs = {},

                ParentBox = if ParentObj.Type == "Groupbox" then ParentObj else nil,
            }

            function Tabbox:UpdateCorners()

                for _, Tab in Tabbox.Tabs do
                    Tab:UpdateCorners()
                end
            end

            --// Ported from white558: slide accent underline under active tab \--
            --// Slide the accent underline under the given tab button. Uses the
            --// button's laid-out rect (flex-filled), so it stays correct for any
            --// number of tabs and any DPI scale.
            local function MoveUnderline(Button: GuiObject, Animate: boolean)
                if not (TabboxUnderline and Button) then
                    return
                end

                if TabboxButtons.AbsoluteSize.X <= 0 then
                    task.defer(MoveUnderline, Button, false)
                    return
                end

                local Scale = Library.DPIScale > 0 and Library.DPIScale or 1
                local RelX = (Button.AbsolutePosition.X - TabboxButtons.AbsolutePosition.X) / Scale
                local Width = Button.AbsoluteSize.X / Scale
                local Pad = 12

                local GoalPos = UDim2.fromOffset(math.floor(RelX + Pad), 35)
                local GoalSize = UDim2.fromOffset(math.max(0, math.floor(Width - Pad * 2)), 2)

                TabboxUnderline.Visible = true
                if Animate and Library.Animations and Library.Animations.SubTabUnderline ~= false then
                    TweenService:Create(TabboxUnderline, SUBTAB_SLIDE_TWEEN, {
                        Position = GoalPos,
                        Size = GoalSize,
                    }):Play()
                else
                    TabboxUnderline.Position = GoalPos
                    TabboxUnderline.Size = GoalSize
                end
            end

            --// Realign the underline when the row is resized (DPI, width, pop-out)
            table.insert(
                Tabbox.Connections,
                TabboxButtons:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                    if Tabbox.ActiveTab then
                        MoveUnderline(Tabbox.ActiveTab.ButtonHolder, false)
                    end
                end)
            )

            function Tabbox:Resize()
                if Tabbox.ActiveTab then
                    Tabbox.ActiveTab:Resize()
                end
            end

            function Tabbox:AddTab(Name, IconName)
                TotalTabs = TotalTabs + 1
                local TabIndex = TotalTabs

                LastTab = TabIndex
                if not FirstTab then
                    FirstTab = TabIndex
                end

                local IsNameEmpty = Name == nil or Trim(tostring(Name)) == ""
                local TabStoringIndex = IsNameEmpty and tostring(TabIndex) or Name

                local Button = New("TextButton", {
                    BackgroundColor3 = "MainColor",
                    BackgroundTransparency = 0,
                    Size = UDim2.fromOffset(0, 34),
                    Text = "",
                    Parent = TabboxButtons,
                })

                local ButtonCorner = New("UICorner", {
                    TopLeftRadius = UDim.new(0, WindowInfo.CornerRadius),
                    TopRightRadius = UDim.new(0, WindowInfo.CornerRadius),
                    BottomRightRadius = UDim.new(0, 0),
                    BottomLeftRadius = UDim.new(0, 0),
                    Parent = Button,
                }); table.insert(Library.SpecificCorners, ButtonCorner)

                local ButtonContent = New("Frame", {
                    AnchorPoint = Vector2.new(0.5, 0.5),
                    AutomaticSize = Enum.AutomaticSize.X,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromScale(0.5, 0.5),
                    Size = UDim2.fromOffset(0, 16),
                    Parent = Button,
                })
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Padding = UDim.new(0, 8),
                    Parent = ButtonContent,
                })

                local ButtonIcon
                local BoxIcon = Library:GetCustomIcon(IconName)
                if BoxIcon then
                    ButtonIcon = New("ImageLabel", {
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentColor",
                        ImageTransparency = 0.5,
                        Size = IsNameEmpty and UDim2.fromOffset(16, 16) or UDim2.fromOffset(18, 18),
                        Parent = ButtonContent,
                    })
                    Library:ApplyLucideIcon(ButtonIcon, BoxIcon)
                end

                local ButtonLabel
                if not IsNameEmpty then
                    ButtonLabel = New("TextLabel", {
                        AutomaticSize = Enum.AutomaticSize.X,
                        BackgroundTransparency = 1,
                        Size = UDim2.fromOffset(0, 16),
                        Text = Name,
                        TextSize = 15,
                        TextTransparency = 0.5,
                        Parent = ButtonContent,
                    })
                end

                local Line = Library:MakeLine(Button, {
                    AnchorPoint = Vector2.new(0, 1),
                    Position = UDim2.new(0, 0, 1, 1),
                    Size = UDim2.new(1, 0, 0, 1),
                })

                local Container = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromScale(0, 0),
                    Position = UDim2.fromOffset(0, 35),
                    ScrollBarThickness = 0,
                    Size = UDim2.new(1, 0, 1, -35),
                    Visible = false,
                    Parent = TabboxHolder,
                })
                local List = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = Container,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = Container,
                })

                local Tab = {
                    Name = Name,

                    Connections = {},
                    Destroyed = false,

                    ButtonHolder = Button,
                    Container = Container,
                    ButtonCorner = ButtonCorner,

                    Tab = Tab,
                    Tabbox = Tabbox,

                    Elements = {},
                    DependencyBoxes = {},
                }

                function Tab:Show()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Hide()
                    end

                    Button.BackgroundTransparency = 1

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0
                    end
                    if ButtonIcon then
                        ButtonIcon.ImageTransparency = 0
                    end

                    Line.Visible = false

                    Container.Visible = true

                    Tabbox.ActiveTab = Tab
                    Tab:Resize()

                    --// Slide the underline to this tab
                    MoveUnderline(Button, true)

                    Tabbox:RefreshPopOutPlaceholder()
                end

                function Tab:Hide()
                    Button.BackgroundTransparency = 0

                    if ButtonLabel then
                        ButtonLabel.TextTransparency = 0.5
                    end
                    if ButtonIcon then
                        ButtonIcon.ImageTransparency = 0.5
                    end
                    Line.Visible = true
                    Container.Visible = false

                    Tabbox.ActiveTab = nil
                end

                function Tab:Resize()
                    if Tabbox.ActiveTab ~= Tab then
                        return
                    end

                    local ContentSize = (List.AbsoluteContentSize.Y / Library.DPIScale) + 14
                    if Tabbox.PoppedOut then
                        ContentSize = math.min(ContentSize, GetPopOutBodyMaxHeight(Tabbox, 35))
                    end

                    TabboxHolder.Size = UDim2.new(1, 0, 0, ContentSize + 35)
                    if ParentObj.Type == "Groupbox" then
                        ParentObj:Resize()
                    end

                    --// Keep the underline aligned after reflows (e.g. search hides tabs)
                    MoveUnderline(Button, false)
                end

                function Tab:UpdateCorners()
                    local Radius = WindowInfo.CornerRadius

                    ButtonCorner.TopLeftRadius = UDim.new(0, TabIndex == FirstTab and Radius or 0)
                    ButtonCorner.TopRightRadius = UDim.new(0, TabIndex == LastTab and Radius or 0)
                end

                function Tab:Destroy()
                    Tab.Destroyed = true

                    if Tab.Connections then
                        for _, Connection in Tab.Connections do
                            Connection:Disconnect()
                        end
                    end

                    for _, Element in Tab.Elements do
                        if Element.Destroy then
                            Element:Destroy()
                        end
                    end

                    for _, SubDepbox in Tab.DependencyBoxes do
                        if SubDepbox.Destroy then
                            SubDepbox:Destroy()
                        end
                    end

                    if Container then
                        Container:Destroy()
                    end

                    if Button then
                        Button:Destroy()
                    end
                end

                --// Execution \\--
                if not Tabbox.ActiveTab then
                    Tab:Show()
                end

                Button.MouseButton1Click:Connect(Tab.Show)

                setmetatable(Tab, BaseGroupbox)

                Tabbox.Tabs[TabStoringIndex] = Tab
                Tabbox:UpdateCorners()

                return Tab, TabStoringIndex
            end

            Library:MakeBoxPopOut(Tabbox, {
                Enabled = Info.PopOut ~= false,

                Header = TabboxButtons,
                Children = function()
                    return { TabboxHolder }
                end,

                After = function()
                    if Tabbox.ActiveTab then
                        Tabbox.ActiveTab:Resize()
                    end
                    if ParentObj.Type == "Groupbox" then
                        ParentObj:Resize()
                    end
                end,
            })

            function Tabbox:Destroy()
                if Tabbox.PoppedOut then
                    Tabbox:SetPoppedOut(false)
                end

                Tabbox.Destroyed = true

                if Tabbox.Connections then
                    for _, Connection in Tabbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for _, Tab in Tabbox.Tabs do
                    if Tab.Destroy then
                        Tab:Destroy()
                    end
                end

                if TabboxHolder then
                    TabboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            if Info.Name then
                Tab.Tabboxes[Info.Name] = Tabbox
            else
                table.insert(Tab.Tabboxes, Tabbox)
            end

            return Tabbox
        end

        Tab.AddTabbox = AddTabbox

        --// Deprecated - Use Tab:AddTabbox instead.
        function Tab:AddLeftTabbox(Name)
            return Tab:AddTabbox({ Side = 1, Name = Name })
        end

        --// Deprecated - Use Tab:AddTabbox instead.
        function Tab:AddRightTabbox(Name)
            return Tab:AddTabbox({ Side = 2, Name = Name })
        end

        function Tab:AddGroupbox(Info)
            Info = Library:Validate(Info, Templates.Groupbox)

            if typeof(Info.Side) == "string" then
                local lowerSide = string.lower(Info.Side)
                if not SideIndex[lowerSide] then
                    error(string.format("Invalid side: %s", Info.Side))
                end

                Info.Side = SideIndex[lowerSide]
            end

            local BoxHolder = New("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 0),
                Parent = (Info.Side == 1) and TabLeft or TabRight,
            })
            New("UIListLayout", {
                Padding = UDim.new(0, 6),
                Parent = BoxHolder,
            })
            New("UIPadding", {
                PaddingBottom = UDim.new(0, 4),
                PaddingTop = UDim.new(0, 4),
                Parent = BoxHolder,
            })

            local GroupboxHolder

            local GroupboxTop
            local GroupboxLabel
            local GroupboxDescription

            local GroupboxContainer
            local GroupboxList

            local GroupboxCollapseArrow
            local GroupboxLine

            do
                GroupboxHolder = New("Frame", {
                    BackgroundColor3 = "BackgroundColor",
                    Size = UDim2.fromScale(1, 0),
                    Parent = BoxHolder,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = GroupboxHolder,
                    })
                )
                New("UIListLayout", {
                    Parent = GroupboxHolder,
                })
                Library:AddOutline(GroupboxHolder)

                GroupboxTop = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 6),
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    PaddingTop = UDim.new(0, 6),
                    Parent = GroupboxTop,
                })

                local BoxIcon = Library:GetCustomIcon(Info.IconName)
                if BoxIcon then
                    local GroupboxHeaderIcon = New("ImageLabel", {
                        AnchorPoint = Vector2.new(0, 0.5),
                        ImageColor3 = BoxIcon.Custom and "WhiteColor" or "AccentColor",
                        Position = UDim2.fromScale(0, 0.5),
                        Size = UDim2.fromOffset(22, 22),
                        Parent = GroupboxTop,
                    })
                    Library:ApplyLucideIcon(GroupboxHeaderIcon, BoxIcon)
                end

                local RightInset = if Info.DisableCollapsing ~= true then 22 else 0
                local TextsFrame = New("Frame", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(BoxIcon and 24 or 0, 0),
                    Size = UDim2.new(1, -RightInset - (BoxIcon and 24 or 0), 0, 0),
                    Parent = GroupboxTop,
                })
                New("UIListLayout", {
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 3),
                    PaddingLeft = UDim.new(0, 6),
                    PaddingRight = UDim.new(0, 6),
                    PaddingTop = UDim.new(0, 3),
                    Parent = TextsFrame,
                })

                GroupboxLabel = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Name,
                    TextSize = 15,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Parent = TextsFrame,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 1),
                    Parent = GroupboxLabel,
                })

                GroupboxDescription = New("TextLabel", {
                    AutomaticSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    Size = UDim2.fromScale(1, 0),
                    Text = Info.Description or "",
                    TextSize = 14,
                    TextTransparency = 0.5,
                    TextWrapped = true,
                    TextXAlignment = Enum.TextXAlignment.Left,
                    Visible = (Info.Description ~= nil),
                    Parent = TextsFrame,
                })

                GroupboxCollapseArrow = New("ImageButton", {
                    Visible = Info.DisableCollapsing ~= true,
                    AnchorPoint = Vector2.new(1, 0.5),
                    BackgroundTransparency = 1,
                    ImageColor3 = "WhiteColor",
                    Position = UDim2.fromScale(1, 0.5),
                    Size = UDim2.fromOffset(22, 22),
                    Parent = GroupboxTop,
                })
                if ArrowIcon then
                    Library:ApplyLucideIcon(GroupboxCollapseArrow, ArrowIcon, 180)
                end

                GroupboxLine = Library:MakeLine(GroupboxHolder, {
                    LayoutOrder = 1,
                    Size = UDim2.new(1, 0, 0, 1),
                })

                GroupboxContainer = New("ScrollingFrame", {
                    AutomaticCanvasSize = Enum.AutomaticSize.Y,
                    BackgroundTransparency = 1,
                    BorderSizePixel = 0,
                    CanvasSize = UDim2.fromScale(0, 0),
                    LayoutOrder = 2,
                    ScrollBarThickness = 0,
                    Size = UDim2.fromScale(1, 0),
                    Parent = GroupboxHolder,
                })

                GroupboxList = New("UIListLayout", {
                    Padding = UDim.new(0, 8),
                    Parent = GroupboxContainer,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 7),
                    PaddingLeft = UDim.new(0, 7),
                    PaddingRight = UDim.new(0, 7),
                    PaddingTop = UDim.new(0, 7),
                    Parent = GroupboxContainer,
                })
            end

            local Groupbox: any = {
                Type = "Groupbox",

                Name = Info.Name,
                Description = Info.Description,

                Connections = {},
                Destroyed = false,

                Visible = true,
                Collapsed = false,

                BoxHolder = BoxHolder,
                Holder = GroupboxHolder,
                Container = GroupboxContainer,

                Tab = Tab,
                DependencyBoxes = {},
                Elements = {}
            }

            local ResizeTween
            local CollapseArrowTween

            function Groupbox:Resize()
                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                local TopSize = (GroupboxTop.AbsoluteSize.Y / Library.DPIScale)
                local ContainerSize = (GroupboxList.AbsoluteContentSize.Y / Library.DPIScale) + 14
                if Groupbox.PoppedOut then
                    ContainerSize = math.min(ContainerSize, GetPopOutBodyMaxHeight(Groupbox, TopSize + 1))
                end

                local TargetSize = UDim2.new(1, 0, 0, if Groupbox.Collapsed then TopSize else (TopSize + 1 + ContainerSize))
                GroupboxContainer.Size = UDim2.new(1, 0, 0, ContainerSize)
                GroupboxLine.Visible = not Groupbox.Collapsed

                if Library.Animations and Library.Animations.Groupbox then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxHolder, TweenInfo, { Size = TargetSize })
                    ResizeTween = Tween

                    local Connection; Connection = Library:GiveSignal(Tween.Completed:Once(function()
                        if Connection then
                            Connection:Disconnect()
                        end

                        if ResizeTween == Tween then
                            StopTween(ResizeTween, true)
                            ResizeTween = nil
                        end
                    end))

                    Tween:Play()
                else
                    GroupboxHolder.Size = TargetSize
                end
            end

            function Groupbox:SetDescription(Description: string | nil)
                GroupboxDescription.Text = Description or ""
                GroupboxDescription.Visible = (Description ~= nil)

                Groupbox:Resize()
            end

            function Groupbox:SetCollapsed(Collapsed: boolean)
                if Info.DisableCollapsing == true then return end
                Groupbox.Collapsed = Collapsed

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                local TargetRotation = if Collapsed then 0 else 180

                GroupboxContainer.Visible = not Collapsed
                if Library.Animations and Library.Animations.Groupbox then
                    local TweenInfo = Library.GroupboxTweenInfo or TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.Out)
                    local Tween = TweenService:Create(GroupboxCollapseArrow, TweenInfo, { Rotation = TargetRotation })
                    CollapseArrowTween = Tween

                    local Connection; Connection = Library:GiveSignal(Tween.Completed:Connect(function()
                        if Connection then
                            Connection:Disconnect()
                        end

                        if CollapseArrowTween == Tween then
                            StopTween(CollapseArrowTween, true)
                            CollapseArrowTween = nil
                        end
                    end))

                    Tween:Play()
                else
                    GroupboxCollapseArrow.Rotation = TargetRotation
                end

                Groupbox:Resize()
            end

            function Groupbox:ToggleCollapsed()
                if Info.DisableCollapsing == true then return end
                Groupbox:SetCollapsed(not Groupbox.Collapsed)
            end

            Library:MakeBoxPopOut(Groupbox, {
                Enabled = Info.PopOut ~= false,

                Header = GroupboxTop,
                Children = function()
                    local Children = {}
                    for _, Child in BoxHolder:GetChildren() do
                        if Child:IsA("GuiObject") and Child ~= Groupbox.PopOutPlaceholder then
                            table.insert(Children, Child)
                        end
                    end
                    return Children
                end,

                Before = function()
                    GroupboxCollapseArrow.Visible = false
                end,
                After = function()
                    GroupboxCollapseArrow.Visible = Info.DisableCollapsing ~= true
                    Groupbox:Resize()
                end
            })

            function Groupbox:Destroy()
                if Groupbox.PoppedOut then
                    Groupbox:SetPoppedOut(false)
                end

                Groupbox.Destroyed = true

                if ResizeTween then
                    StopTween(ResizeTween, true)
                    ResizeTween = nil
                end

                if CollapseArrowTween then
                    StopTween(CollapseArrowTween, true)
                    CollapseArrowTween = nil
                end

                if Groupbox.Connections then
                    for _, Connection in Groupbox.Connections do
                        Connection:Disconnect()
                    end
                end

                for _, Element in Groupbox.Elements do
                    if Element.Destroy then
                        Element:Destroy()
                    end
                end
                table.clear(Groupbox.Elements)

                for _, SubDepbox in Groupbox.DependencyBoxes do
                    if SubDepbox.Destroy then
                        SubDepbox:Destroy()
                    end
                end
                table.clear(Groupbox.DependencyBoxes)

                if GroupboxHolder then
                    GroupboxHolder:Destroy()
                end

                if BoxHolder then
                    BoxHolder:Destroy()
                end
            end

            function Groupbox:SetVisible(Visible: boolean)
                Groupbox.Visible = Visible
                BoxHolder.Visible = Visible
                SyncPopOutVisibility(Groupbox)

                if Visible == true and Library.Searching then
                    Library:UpdateSearch(Library.SearchText)
                end
            end

            function Groupbox:Show()
                Groupbox:SetVisible(true)
            end

            function Groupbox:Hide()
                Groupbox:SetVisible(false)
            end

            if Info.DisableCollapsing ~= true then
                GroupboxCollapseArrow.MouseButton1Click:Connect(function()
                    Groupbox:ToggleCollapsed()
                end)
            end

            Groupbox.AddTabbox = AddTabbox
            setmetatable(Groupbox, BaseGroupbox)

            Groupbox:Resize()
            Tab.Groupboxes[Info.Name] = Groupbox

            if Info.Visible == false then
                Groupbox:Hide()
            end

            if Info.DisableCollapsing ~= true and Info.Collapsed == true then
                Groupbox:SetCollapsed(true)
            end

            return Groupbox
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddLeftGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 1, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        --// Deprecated - Use Tab:AddGroupbox instead.
        function Tab:AddRightGroupbox(Name, IconName, Visible, Collapsed, DisableCollapsing)
            return Tab:AddGroupbox({ Side = 2, Name = Name, IconName = IconName, Visible = Visible, Collapsed = Collapsed, DisableCollapsing = DisableCollapsing })
        end

        --// Ported from white558: sidebar helpers (stubbed list) + SubTab bar/system \--
        local function SidebarListHeight(): number
            return SidebarListLayout and SidebarListLayout.AbsoluteContentSize.Y or 0
        end

        local function ResizeSidebarList(Animate: boolean?)
            if not SidebarList then
                return
            end

            --// Stays open in a compact sidebar too; entries render as centered
            --// icon-only rows there instead of labelled ones
            local Open = Expanded
            local Target = Open and SidebarListHeight() or 0
            local Animated = Animate and Library.Animations and Library.Animations.SidebarSubTabs ~= false

            --// A toggle mid animation would otherwise leave two tweens fighting
            if SidebarListTween then
                StopTween(SidebarListTween, true)
                SidebarListTween = nil
            end

            --// Stays visible for the whole collapse: hiding it up front would play the
            --// tween on a frame nobody can see, which reads as the list snapping shut
            if Target > 0 then
                SidebarList.Visible = true
            end

            if Animated then
                SidebarListTween = TweenService:Create(SidebarList, Library.GroupboxTweenInfo, {
                    Size = UDim2.new(1, 0, 0, Target),
                })

                if Target == 0 then
                    local Connection
                    Connection = SidebarListTween.Completed:Connect(function(State: Enum.PlaybackState)
                        Connection:Disconnect()

                        --// Cancelled means something re-opened it on the way down
                        if State == Enum.PlaybackState.Completed and SidebarList.Size.Y.Offset == 0 then
                            SidebarList.Visible = false
                        end
                    end)
                end

                SidebarListTween:Play()
            else
                SidebarList.Size = UDim2.new(1, 0, 0, Target)
                SidebarList.Visible = Target > 0
            end

            if TabChevron then
                local Rotation = Open and 180 or 0

                if Animated then
                    TweenService:Create(TabChevron, Library.RotatingChevronTweenInfo, {
                        Rotation = Rotation,
                    }):Play()
                else
                    TabChevron.Rotation = Rotation
                end
            end
        end

        --// Built on the first AddSubTab, so tabs without sub tabs stay untouched
        --// Built on the first AddSubTab in upstream; stubbed here (no TabHolder),
        --// so the nested sidebar list stays unbuilt and entries stay nil.
        local function EnsureSidebarList()
            return
        end

        --// One row in the sidebar list, mirroring a sub tab
        local function CreateSidebarEntry(SubTab, SubName: string, SubIcon)
            EnsureSidebarList()

            if not SidebarList then
                return nil
            end

            local Entry = New("TextButton", {
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                LayoutOrder = #SidebarEntries,
                Size = UDim2.new(1, 0, 0, 30),
                Text = "",
                Parent = SidebarList,
            })

            --// Accent bar marking the open sub tab
            local Marker = New("Frame", {
                AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = "AccentColor",
                BackgroundTransparency = 1,
                Position = UDim2.new(0, 14, 0.5, 0),
                Size = UDim2.fromOffset(2, 16),
                Parent = Entry,
            })
            table.insert(
                Library.PillCorners,
                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = Marker,
                })
            )

            --// The icon column is reserved whether or not this row has one, so every
            --// label starts at the same x. Indenting only the iconless rows made them
            --// read as a level shallower than their siblings.
            local TextOffset = SUBTAB_SIDEBAR_INDENT + SUBTAB_SIDEBAR_ICON_COLUMN

            local EntryIcon
            if SubIcon then
                EntryIcon = New("ImageLabel", {
                    AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundTransparency = 1,
                    Image = SubIcon.Url,
                    ImageColor3 = SubIcon.Custom and "WhiteColor" or "FontColor",
                    ImageRectOffset = SubIcon.ImageRectOffset,
                    ImageRectSize = SubIcon.ImageRectSize,
                    ImageTransparency = SUBTAB_IDLE_TRANSPARENCY,
                    Position = UDim2.new(0, SUBTAB_SIDEBAR_INDENT, 0.5, 0),
                    ScaleType = Enum.ScaleType.Fit,
                    Size = UDim2.fromOffset(14, 14),
                    Parent = Entry,
                })
            end

            local EntryLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Position = UDim2.fromOffset(TextOffset, 0),
                Size = UDim2.new(1, -TextOffset - 10, 1, 0),
                Text = SubName,
                TextSize = 14,
                TextTransparency = SUBTAB_IDLE_TRANSPARENCY,
                TextTruncate = Enum.TextTruncate.AtEnd,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Entry,
            })

            local Handle = {
                Button = Entry,
                Label = EntryLabel,
                Active = false,
            }

            function Handle:SetActive(Value: boolean)
                Handle.Active = Value and true or false

                --// Registry keeps the colour right across theme changes
                Library:AddToRegistry(EntryLabel, { TextColor3 = Handle.Active and "AccentColor" or "FontColor" })
                EntryLabel.TextColor3 = Handle.Active and Library.Scheme.AccentColor or Library.Scheme.FontColor

                TweenService:Create(Entry, Library.TweenInfo, {
                    BackgroundTransparency = Handle.Active and 0.5 or 1,
                }):Play()
                TweenService:Create(Marker, Library.TweenInfo, {
                    BackgroundTransparency = Handle.Active and 0 or 1,
                }):Play()
                TweenService:Create(EntryLabel, Library.TweenInfo, {
                    TextTransparency = Handle.Active and 0 or SUBTAB_IDLE_TRANSPARENCY,
                }):Play()

                if EntryIcon then
                    TweenService:Create(EntryIcon, Library.TweenInfo, {
                        ImageTransparency = Handle.Active and 0 or SUBTAB_IDLE_TRANSPARENCY,
                    }):Play()
                end
            end

            --// Compact sidebar: center the icon and drop the label + indent marker
            --// so the sub tab still shows as a small icon under its parent
            function Handle:SetCompact(Compact: boolean)
                Handle.Compact = Compact and true or false

                if EntryIcon then
                    EntryIcon.AnchorPoint = Handle.Compact and Vector2.new(0.5, 0.5) or Vector2.new(0, 0.5)
                    EntryIcon.Position = Handle.Compact and UDim2.fromScale(0.5, 0.5)
                        or UDim2.new(0, SUBTAB_SIDEBAR_INDENT, 0.5, 0)
                    EntryIcon.Size = Handle.Compact and UDim2.fromOffset(15, 15) or UDim2.fromOffset(14, 14)
                    EntryLabel.Visible = not Handle.Compact
                else
                    --// Iconless row: keep the label but center it so it is not blank
                    EntryLabel.TextXAlignment = Handle.Compact and Enum.TextXAlignment.Center or Enum.TextXAlignment.Left
                    EntryLabel.Position = Handle.Compact and UDim2.fromOffset(0, 0) or UDim2.fromOffset(TextOffset, 0)
                    EntryLabel.Size = Handle.Compact and UDim2.new(1, 0, 1, 0) or UDim2.new(1, -TextOffset - 10, 1, 0)
                end

                Marker.Visible = not Handle.Compact
            end

            function Handle:SetVisible(Value: boolean)
                Entry.Visible = Value and true or false
                ResizeSidebarList(false)
            end

            function Handle:Destroy()
                local Index = table.find(SidebarEntries, Handle)
                if Index then
                    table.remove(SidebarEntries, Index)
                end

                Entry:Destroy()
                ResizeSidebarList(false)
            end

            Entry.MouseEnter:Connect(function()
                if Handle.Active then
                    return
                end

                TweenService:Create(EntryLabel, Library.TweenInfo, { TextTransparency = 0.2 }):Play()
            end)
            Entry.MouseLeave:Connect(function()
                if Handle.Active then
                    return
                end

                TweenService:Create(EntryLabel, Library.TweenInfo, {
                    TextTransparency = SUBTAB_IDLE_TRANSPARENCY,
                }):Play()
            end)

            Entry.MouseButton1Click:Connect(function()
                --// Selecting a sub tab implies opening the tab that owns it
                if Library.ActiveTab ~= Tab then
                    Tab:Show()
                end

                SubTab:Show()
            end)

            --// Sub tab hint; "Sidebar" variant shows only while compact, where
            --// only the icon is visible
            Library:AddTooltip(SubName, nil, Entry, "Sidebar")

            --// Match whatever mode the sidebar is currently in
            Handle:SetCompact(IsCompact)

            table.insert(SidebarEntries, Handle)
            ResizeSidebarList(false)

            return Handle
        end

        function Tab:IsExpanded(): boolean
            return Expanded
        end

        function Tab:SetExpanded(Value: boolean?)
            if Value == nil then
                Value = not Expanded
            end
            Expanded = Value and true or false

            ResizeSidebarList(true)
        end

        function Tab:ToggleExpanded()
            Tab:SetExpanded(not Expanded)
        end
        local function CreateSubTabBar()
            if SubTabBar then
                return
            end

            SubTabBar = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(1, -4, 0, SUBTAB_BAR_HEIGHT),
                Position = UDim2.fromOffset(2, 0),
                ZIndex = 2,
                Parent = TabContainer,
            })
            --// The buttons get their own frame: a UIListLayout lays out every child,
            --// so the underline cannot live alongside them without being laid out too
            SubTabButtons = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Parent = SubTabBar,
            })
            SubTabBarLayout = New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment[SubTabAlignment],
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = SubTabButtons,
            })

            --// A single bar shared by every sub tab, so it can slide between them.
            --// Accent in the middle fading out at both ends, rather than a hard rule.
            SubTabUnderline = New("Frame", {
                AnchorPoint = Vector2.new(0, 1),
                BackgroundColor3 = "AccentColor",
                BorderSizePixel = 0,
                Position = UDim2.new(0, 0, 1, 0),
                Size = UDim2.fromOffset(0, 1),
                Visible = false,
                Parent = SubTabBar,
            })
            New("UIGradient", {
                --// Font colour at the ends, accent in the middle
                Color = function()
                    return ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Library.Scheme.FontColor),
                        ColorSequenceKeypoint.new(0.5, Library.Scheme.AccentColor),
                        ColorSequenceKeypoint.new(1, Library.Scheme.FontColor),
                    })
                end,
                --// Extra keypoints either side of the middle round the falloff off,
                --// so the ends taper away instead of ramping linearly
                Transparency = NumberSequence.new({
                    NumberSequenceKeypoint.new(0, 1),
                    NumberSequenceKeypoint.new(0.2, 0.85),
                    NumberSequenceKeypoint.new(0.5, 0.1),
                    NumberSequenceKeypoint.new(0.8, 0.85),
                    NumberSequenceKeypoint.new(1, 1),
                }),
                Parent = SubTabUnderline,
            })

            --// The buttons move when the window is resized, so follow them
            table.insert(
                Tab.Connections,
                SubTabBar:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                    if Tab.ActiveSubTab then
                        SubTabUnderline.Visible = false
                        MoveSubTabUnderline(Tab.ActiveSubTab.Button)
                    end
                end)
            )

            --// The parent tab acts purely as a host once sub tabs exist
            TabLeft.Visible = false
            TabRight.Visible = false

            Tab:RefreshSides()
        end

        --// Slides the shared bar under Button; snaps when nothing was active yet
        function MoveSubTabUnderline(Button: GuiObject)
            if not SubTabUnderline then
                return
            end

            --// A button added this frame has not been laid out yet
            if Button.AbsoluteSize.X == 0 then
                task.defer(function()
                    if Tab.ActiveSubTab and Tab.ActiveSubTab.Button == Button then
                        MoveSubTabUnderline(Button)
                    end
                end)

                return
            end

            local Scale = Library.DPIScale
            local OffsetX = (Button.AbsolutePosition.X - SubTabBar.AbsolutePosition.X) / Scale
            local Width = Button.AbsoluteSize.X / Scale
            --// Sits inside the chip, a little above its bottom edge
            local Bottom = (Button.AbsolutePosition.Y + Button.AbsoluteSize.Y - SubTabBar.AbsolutePosition.Y) / Scale

            --// Inset to a fraction of the chip, centered under the text
            local LineWidth = math.floor(Width * SUBTAB_UNDERLINE_WIDTH)

            local Target = {
                Position = UDim2.fromOffset(
                    math.floor(OffsetX + (Width - LineWidth) / 2),
                    Bottom - SUBTAB_UNDERLINE_GAP
                ),
                Size = UDim2.fromOffset(LineWidth, 1),
            }

            if SubTabUnderlineTween then
                StopTween(SubTabUnderlineTween, true)
                SubTabUnderlineTween = nil
            end

            --// Nothing to slide from on the first show. On the very first load the
            --// buttons may not be laid out yet, so the geometry read above can be
            --// stale (the chip briefly reads as the whole bar's width), which drops
            --// the line wide and centered across every tab. Wait until the button's
            --// geometry holds steady for a frame before revealing, so it snaps into
            --// the right place instead of flashing in the middle.
            if not SubTabUnderline.Visible then
                if SubTabUnderlineSettling then
                    return
                end

                SubTabUnderlineSettling = true

                task.spawn(function()
                    local LastPos, LastSize
                    for _ = 1, 6 do
                        if not SubTabUnderline or not Tab.ActiveSubTab or Tab.ActiveSubTab.Button ~= Button then
                            SubTabUnderlineSettling = false
                            return
                        end

                        local Pos = Button.AbsolutePosition
                        local Sz = Button.AbsoluteSize
                        if Sz.X > 0 and LastPos and Pos == LastPos and Sz == LastSize then
                            break
                        end

                        LastPos, LastSize = Pos, Sz
                        RunService.RenderStepped:Wait()
                    end

                    SubTabUnderlineSettling = false

                    if not SubTabUnderline or SubTabUnderline.Visible or not Tab.ActiveSubTab or Tab.ActiveSubTab.Button ~= Button then
                        return
                    end

                    --// Recompute from the now-settled geometry and snap into place
                    local FinalOffsetX = (Button.AbsolutePosition.X - SubTabBar.AbsolutePosition.X) / Library.DPIScale
                    local FinalWidth = Button.AbsoluteSize.X / Library.DPIScale
                    local FinalBottom = (Button.AbsolutePosition.Y + Button.AbsoluteSize.Y - SubTabBar.AbsolutePosition.Y) / Library.DPIScale
                    local FinalLineWidth = math.floor(FinalWidth * SUBTAB_UNDERLINE_WIDTH)

                    SubTabUnderline.Position = UDim2.fromOffset(
                        math.floor(FinalOffsetX + (FinalWidth - FinalLineWidth) / 2),
                        FinalBottom - SUBTAB_UNDERLINE_GAP
                    )
                    SubTabUnderline.Size = UDim2.fromOffset(FinalLineWidth, 1)
                    SubTabUnderline.Visible = true
                end)

                return
            end

            if Library.Animations and Library.Animations.SubTabUnderline == false then
                SubTabUnderline.Position = Target.Position
                SubTabUnderline.Size = Target.Size

                return
            end

            SubTabUnderlineTween = TweenService:Create(SubTabUnderline, SUBTAB_SLIDE_TWEEN, Target)
            SubTabUnderlineTween:Play()
        end

        --// "Left" | "Center" | "Right"
        function Tab:SetSubTabAlignment(Alignment: string)
            assert(Enum.HorizontalAlignment[Alignment], "Alignment must be Left, Center or Right.")

            SubTabAlignment = Alignment
            if SubTabBarLayout then
                SubTabBarLayout.HorizontalAlignment = Enum.HorizontalAlignment[Alignment]
            end
        end

        function Tab:GetContentOffset()
            local Offset = WarningBoxHolder.Visible and WarningBox.Size.Y.Offset + 8 or 0
            Offset = ApplyPlayerBannerOffset(Offset)

            if SubTabBar and SubTabBar.Visible then
                SubTabBar.Position = UDim2.new(0, 2, 0, Offset)
                Offset += SUBTAB_BAR_HEIGHT + 6
            end

            return Offset
        end

        --// Full-width player card, spanning both columns at the top of the tab.
        --// The compact card is a groupbox element (Groupbox:AddPlayerInfo).
        function Tab:AddSubTab(...)
            local SubName = nil
            local SubIcon = nil

            if select("#", ...) == 1 and typeof(...) == "table" then
                local Info = select(1, ...)
                SubName = Info.Name or "SubTab"
                SubIcon = Info.Icon
            else
                SubName = select(1, ...) or "SubTab"
                SubIcon = select(2, ...)
            end

            CreateSubTabBar()

            SubIcon = Library:GetCustomIcon(SubIcon)

            --// Button \\--
            --// Measured rather than AutomaticSize: the button holds children sized
            --// relative to it (the underline), and auto sizing off those runs away.
            local IconWidth = SubIcon and SUBTAB_ICON_SIZE + 6 or 0
            local TextWidth = math.ceil(Library:GetTextBounds(SubName, Library.Scheme.Font, 15))

            --// The button itself is just the hit target and the layout item. The
            --// visible chip and its shadow are siblings inside it, because Roblox
            --// renders children above their parent, so a shadow cannot be a child
            --// of the thing it falls behind.
            local Button = New("TextButton", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(TextWidth + IconWidth + 24, SUBTAB_BAR_HEIGHT - 8),
                Text = "",
                Parent = SubTabButtons,
            })

            --// Everything visible lives in here so hover can scale it as one piece,
            --// while the button keeps its size and the row never reflows
            local ButtonVisual = New("Frame", {
                AnchorPoint = Vector2.new(0.5, 0.5),
                BackgroundTransparency = 1,
                Position = UDim2.fromScale(0.5, 0.5),
                Size = UDim2.fromScale(1, 1),
                Parent = Button,
            })
            --// Deliberately not in Library.Scales: that is the DPI scale, which would
            --// overwrite this every time SetDPIScale runs
            local ButtonScale = New("UIScale", {
                Scale = 1,
                Parent = ButtonVisual,
            })

            --// Two offset layers read as a soft shadow without needing an image
            local ButtonShadows = {}
            for Index = 1, 2 do
                local Shadow = New("Frame", {
                    BackgroundColor3 = "DarkColor",
                    BackgroundTransparency = 1,
                    Position = UDim2.fromOffset(0, Index),
                    Size = UDim2.fromScale(1, 1),
                    ZIndex = 1,
                    Parent = ButtonVisual,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                        Parent = Shadow,
                    })
                )

                table.insert(ButtonShadows, Shadow)
            end

            local Chip = New("Frame", {
                --// Lighter than MainColor so the active chip separates from the tab
                BackgroundColor3 = function()
                    return Library:GetBetterColor(Library.Scheme.MainColor, 10)
                end,
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                ZIndex = 2,
                Parent = ButtonVisual,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                    Parent = Chip,
                })
            )
            local ButtonStroke = New("UIStroke", {
                Color = "OutlineColor",
                Transparency = 1,
                Parent = Chip,
            })

            --// Icon and label flow inside their own frame, so nothing else in the
            --// chip is swept into the row by the list layout
            local ButtonContent = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Parent = Chip,
            })
            New("UIListLayout", {
                FillDirection = Enum.FillDirection.Horizontal,
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Padding = UDim.new(0, 6),
                Parent = ButtonContent,
            })

            local ButtonIcon
            if SubIcon then
                ButtonIcon = New("ImageLabel", {
                    Image = SubIcon.Url,
                    ImageColor3 = SubIcon.Custom and "WhiteColor" or "AccentColor",
                    ImageRectOffset = SubIcon.ImageRectOffset,
                    ImageRectSize = SubIcon.ImageRectSize,
                    ImageTransparency = SUBTAB_IDLE_TRANSPARENCY,
                    ScaleType = Enum.ScaleType.Fit,
                    Size = UDim2.fromOffset(SUBTAB_ICON_SIZE, SUBTAB_ICON_SIZE),
                    Parent = ButtonContent,
                })
            end

            local ButtonLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(TextWidth, 16),
                Text = SubName,
                TextSize = 15,
                TextTransparency = SUBTAB_IDLE_TRANSPARENCY,
                TextXAlignment = Enum.TextXAlignment.Center,
                Parent = ButtonContent,
            })

            --// Content \\--
            local SubCanvas = New("CanvasGroup", {
                BackgroundTransparency = 1,
                GroupTransparency = 0,
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = TabContainer,
            })

            local SubLeft = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = SingleColumn and UDim2.new(1, 0, 1, 0) or UDim2.new(0.5, -3, 1, 0),
                Parent = SubCanvas,
            })
            local SubRight = New("ScrollingFrame", {
                AnchorPoint = Vector2.new(1, 0),
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                Position = UDim2.fromScale(1, 0),
                ScrollBarImageTransparency = 1,
                ScrollBarThickness = 0,
                Size = UDim2.new(0.5, -3, 1, 0),
                Visible = not SingleColumn,
                Parent = SubCanvas,
            })

            for _, Side in { SubLeft, SubRight } do
                New("UIListLayout", {
                    Padding = UDim.new(0, 2),
                    Parent = Side,
                })
                New("UIPadding", {
                    PaddingBottom = UDim.new(0, 2),
                    PaddingLeft = UDim.new(0, 2),
                    PaddingRight = UDim.new(0, 2),
                    PaddingTop = UDim.new(0, 2),
                    Parent = Side,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = -1,
                    Parent = Side,
                })
                New("Frame", {
                    BackgroundTransparency = 1,
                    LayoutOrder = 1,
                    Parent = Side,
                })
            end

            --// SubTab Table \\--
            local SubTab = {
                Type = "SubTab",
                Name = SubName,

                Connections = {},
                Destroyed = false,

                Window = Window,
                Tab = Tab,
                Canvas = SubCanvas,
                Button = Button,
                SingleColumn = SingleColumn,
                Sides = SingleColumn and {
                    SubLeft,
                    SubLeft,
                } or {
                    SubLeft,
                    SubRight,
                },

                Groupboxes = {},
                Tabboxes = {},
                DependencyGroupboxes = {},
            }

            SubTab.AddGroupbox = Tab.AddGroupbox
            SubTab.AddLeftGroupbox = Tab.AddLeftGroupbox
            SubTab.AddRightGroupbox = Tab.AddRightGroupbox
            SubTab.AddTabbox = AddTabbox
            SubTab.AddLeftTabbox = Tab.AddLeftTabbox
            SubTab.AddRightTabbox = Tab.AddRightTabbox

            function SubTab:RefreshSides()
                local Offset = Tab:GetContentOffset()

                for _, Side in SubTab.Sides do
                    Side.Position = UDim2.new(Side.Position.X.Scale, 0, 0, Offset)
                    Side.Size = SubTab.SingleColumn and UDim2.new(1, 0, 1, -Offset) or UDim2.new(0.5, -3, 1, -Offset)
                end
            end

            function SubTab:Resize()
                SubTab:RefreshSides()
            end

            function SubTab:Hover(Hovering)
                --// The squash applies to the active sub tab too: hovering the chip you
                --// are already on should still respond
                TweenService:Create(ButtonScale, SUBTAB_HOVER_TWEEN, {
                    Scale = Hovering and SUBTAB_HOVER_SCALE or 1,
                }):Play()

                if Tab.ActiveSubTab == SubTab then
                    return
                end

                TweenService:Create(Chip, Library.TweenInfo, {
                    BackgroundTransparency = Hovering and 0.45 or 1,
                }):Play()
                TweenService:Create(ButtonStroke, Library.TweenInfo, {
                    Transparency = Hovering and 0.7 or 1,
                }):Play()
                for Index, Shadow in ButtonShadows do
                    TweenService:Create(Shadow, Library.TweenInfo, {
                        BackgroundTransparency = Hovering and SUBTAB_SHADOW_TRANSPARENCY[Index] + 0.2 or 1,
                    }):Play()
                end
                TweenService:Create(ButtonLabel, Library.TweenInfo, {
                    TextTransparency = Hovering and 0.1 or SUBTAB_IDLE_TRANSPARENCY,
                }):Play()
                if ButtonIcon then
                    TweenService:Create(ButtonIcon, Library.TweenInfo, {
                        ImageTransparency = Hovering and 0.1 or SUBTAB_IDLE_TRANSPARENCY,
                    }):Play()
                end
            end

            function SubTab:Show()
                if Tab.ActiveSubTab == SubTab then
                    return
                end

                if Tab.ActiveSubTab then
                    Tab.ActiveSubTab:Hide()
                end

                Library:AddToRegistry(ButtonLabel, { TextColor3 = "AccentColor" })
                ButtonLabel.TextColor3 = Library.Scheme.AccentColor

                TweenService:Create(Chip, Library.TweenInfo, {
                    BackgroundTransparency = 0,
                }):Play()
                TweenService:Create(ButtonStroke, Library.TweenInfo, {
                    Transparency = 0.25,
                }):Play()
                for Index, Shadow in ButtonShadows do
                    TweenService:Create(Shadow, Library.TweenInfo, {
                        BackgroundTransparency = SUBTAB_SHADOW_TRANSPARENCY[Index],
                    }):Play()
                end
                TweenService:Create(ButtonLabel, Library.TweenInfo, {
                    TextTransparency = 0,
                }):Play()
                if ButtonIcon then
                    TweenService:Create(ButtonIcon, Library.TweenInfo, {
                        ImageTransparency = 0,
                    }):Play()
                end
                if SubTab.SidebarEntry then
                    SubTab.SidebarEntry:SetActive(true)
                end

                --// Set before moving the bar: a deferred move re-checks it
                Tab.ActiveSubTab = SubTab
                MoveSubTabUnderline(Button)

                SubTab:RefreshSides()
                Library:PlayTabAnimation(SubCanvas, true, nil, SUB_TAB_SWIPE_FROM)

                if Library.Searching then
                    Library:UpdateSearch(Library.SearchText)
                end
            end

            function SubTab:Hide()
                Library:AddToRegistry(ButtonLabel, { TextColor3 = "FontColor" })
                ButtonLabel.TextColor3 = Library.Scheme.FontColor

                TweenService:Create(Chip, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
                TweenService:Create(ButtonStroke, Library.TweenInfo, {
                    Transparency = 1,
                }):Play()
                for _, Shadow in ButtonShadows do
                    TweenService:Create(Shadow, Library.TweenInfo, {
                        BackgroundTransparency = 1,
                    }):Play()
                end
                TweenService:Create(ButtonLabel, Library.TweenInfo, {
                    TextTransparency = SUBTAB_IDLE_TRANSPARENCY,
                }):Play()
                if ButtonIcon then
                    TweenService:Create(ButtonIcon, Library.TweenInfo, {
                        ImageTransparency = SUBTAB_IDLE_TRANSPARENCY,
                    }):Play()
                end

                if SubTab.SidebarEntry then
                    SubTab.SidebarEntry:SetActive(false)
                end

                Library:PlayTabAnimation(SubCanvas, false, nil, SUB_TAB_SWIPE_FROM)

                if Tab.ActiveSubTab == SubTab then
                    Tab.ActiveSubTab = nil
                end
            end

            function SubTab:SetVisible(Visible: boolean)
                Button.Visible = Visible

                if SubTab.SidebarEntry then
                    SubTab.SidebarEntry:SetVisible(Visible)
                end

                --// Hiding a hovered button never fires MouseLeave
                if not Visible then
                    ButtonScale.Scale = 1
                end

                if not Visible and Tab.ActiveSubTab == SubTab then
                    SubTab:Hide()

                    for _, Other in Tab.SubTabs do
                        if Other ~= SubTab and Other.Button.Visible then
                            Other:Show()
                            break
                        end
                    end

                    --// Hiding is only left unresolved when none are visible. The bar
                    --// has nothing to sit under, and the next Show snaps it back.
                    if not Tab.ActiveSubTab and SubTabUnderline then
                        SubTabUnderline.Visible = false
                    end
                end
            end

            function SubTab:Destroy()
                SubTab.Destroyed = true

                if SubTab.SidebarEntry then
                    SubTab.SidebarEntry:Destroy()
                    SubTab.SidebarEntry = nil
                end

                for _, Connection in SubTab.Connections do
                    Connection:Disconnect()
                end

                for _, Groupbox in SubTab.Groupboxes do
                    if Groupbox.Destroy then
                        Groupbox:Destroy()
                    end
                end
                table.clear(SubTab.Groupboxes)

                for _, Tabbox in SubTab.Tabboxes do
                    if Tabbox.Destroy then
                        Tabbox:Destroy()
                    end
                end
                table.clear(SubTab.Tabboxes)

                for _, DepGroupbox in SubTab.DependencyGroupboxes do
                    if DepGroupbox.Destroy then
                        DepGroupbox:Destroy()
                    end
                end

                Library:RemoveFromRegistry(ButtonLabel)
                SubCanvas:Destroy()
                Button:Destroy()

                if Tab.ActiveSubTab == SubTab then
                    Tab.ActiveSubTab = nil

                    --// The button it was sitting under is gone
                    if SubTabUnderline then
                        SubTabUnderline.Visible = false
                    end
                end
                Tab.SubTabs[SubName] = nil
            end

            --// Execution \\--
            Button.MouseEnter:Connect(function()
                SubTab:Hover(true)
            end)
            Button.MouseLeave:Connect(function()
                SubTab:Hover(false)
            end)
            Button.MouseButton1Click:Connect(function()
                SubTab:Show()
            end)

            Tab.SubTabs[SubName] = SubTab

            --// Mirror row in the sidebar, when the window asked for nested sub tabs
            SubTab.SidebarEntry = CreateSidebarEntry(SubTab, SubName, SubIcon)

            if not Tab.ActiveSubTab then
                SubTab:Show()
            else
                SubTab:RefreshSides()
            end

            return SubTab
        end
        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = Hovering and 0.25 or 0.5,
                }):Play()
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()
            if TabAura then
                TweenService:Create(TabAura, Library.TweenInfo, {
                    BackgroundTransparency = 0,
                }):Play()
                if TabAuraRing then
                    TweenService:Create(TabAuraRing, Library.TweenInfo, {
                        BackgroundTransparency = 0,
                    }):Play()
                end
                for _, AuraStroke in TabAuraGlowStrokes do
                    if AuraStroke.Stroke.Parent then
                        TweenService:Create(AuraStroke.Stroke, Library.TweenInfo, {
                            Transparency = AuraStroke.ActiveTransparency,
                        }):Play()
                    end
                end
            end
            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 0,
                }):Play()
            end
            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0,
                }):Play()
                if Tab._IconSpinTween then
                    StopTween(Tab._IconSpinTween)
                end
                if Tab._IconSpinConn then
                    Tab._IconSpinConn:Disconnect()
                    Tab._IconSpinConn = nil
                end
                --// 選択中のタブのアイコンを右回りに連続回転
                Tab._IconSpinConn = RunService.RenderStepped:Connect(function(dt)
                    if TabIcon and TabIcon.Parent then
                        TabIcon.Rotation = (TabIcon.Rotation + dt * 180) % 360
                    end
                end)
            end
            MoveTabSelectBox(Tab, false)

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Library:PlayTabAnimation(Tab, true)
            Tab:RefreshSides()

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()
            if TabAura then
                TweenService:Create(TabAura, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
                if TabAuraRing then
                    TweenService:Create(TabAuraRing, Library.TweenInfo, {
                        BackgroundTransparency = 1,
                    }):Play()
                end
                for _, AuraStroke in TabAuraGlowStrokes do
                    if AuraStroke.Stroke.Parent then
                        TweenService:Create(AuraStroke.Stroke, Library.TweenInfo, {
                            Transparency = 1,
                        }):Play()
                    end
                end
            end

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()

            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0.5,
                }):Play()
                if Tab._IconSpinTween then
                    StopTween(Tab._IconSpinTween)
                end
                if Tab._IconSpinConn then
                    Tab._IconSpinConn:Disconnect()
                    Tab._IconSpinConn = nil
                end
                TabIcon.Rotation = 0
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end

            if not Visible and TabSelectBoxTab == Tab then
                HideTabSelectBox()
            end
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        function Tab:Destroy()
            Tab.Destroyed = true

            if Tab.Connections then
                for _, Connection in Tab.Connections do
                    Connection:Disconnect()
                end
            end

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            for _, Groupbox in Tab.Groupboxes do
                if Groupbox.Destroy then
                    Groupbox:Destroy()
                end
            end
            table.clear(Tab.Groupboxes)

            for _, Tabbox in Tab.Tabboxes do
                if Tabbox.Destroy then
                    Tabbox:Destroy()
                end
            end
            table.clear(Tab.Tabboxes)

            for _, DepGroupbox in Tab.DependencyGroupboxes do
                if DepGroupbox.Destroy then
                    DepGroupbox:Destroy()
                end
            end

            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                if Tab._IconSpinConn then
                    Tab._IconSpinConn:Disconnect()
                    Tab._IconSpinConn = nil
                end

                TabButton:Destroy()
            end

            if TabSelectBoxTab == Tab then
                TabSelectBoxTab = nil
                if TabSelectBoxTween then
                    StopTween(TabSelectBoxTween)
                    TabSelectBoxTween = nil
                end
                if TabSelectBox then
                    TabSelectBox.Parent = nil
                end
            end

            Library.Tabs[Name] = nil
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(Tab.Show)

        Library.Tabs[Name] = Tab

        return Tab
    end

    function Window:AddKeyTab(...)
        local Name = nil
        local Icon = nil
        local Description = nil
        local Tooltip = nil
        local Order = nil

        if select("#", ...) == 1 and typeof(...) == "table" then
            local Info = select(1, ...)
            Name = Info.Name or "Tab"
            Icon = Info.Icon
            Description = Info.Description
            Tooltip = Info.Tooltip
            Order = Info.Order
        else
            Name = select(1, ...) or "Tab"
            Icon = select(2, ...)
            Description = select(3, ...)
            Order = select(4, ...)
        end

        if not tonumber(Order) then
            Order = #Tabs:GetChildren()
        end

        Icon = Icon or "key"

        local TabButton: TextButton
        local TabIndicator
        local TabLabel
        local TabIcon
        local ButtonHolder
        local ButtonPadding

        local TabContainer

        Icon = if Icon == "key" then KeyIcon else Library:GetCustomIcon(Icon)
        do
            TabButton = New("TextButton", {
                AutomaticSize = IsTopTabs and Enum.AutomaticSize.X or Enum.AutomaticSize.None,
                BackgroundColor3 = "MainColor",
                BackgroundTransparency = 1,
                Size = IsTopTabs and UDim2.fromOffset(0, 36) or UDim2.new(1, 0, 0, 40),
                Text = "",
                LayoutOrder = Order,
                Parent = Tabs,
            })
            New("UICorner", {
                CornerRadius = UDim.new(0, IsTopTabs and 18 or TabButtonsStyle.CornerRadius),
                Parent = TabButton,
            })

            if TabButtonsStyle.Indicator then
                local IsVertical = TabButtonsStyle.IndicatorOrientation == "vertical"
                TabIndicator = New("Frame", {
                    AnchorPoint = IsVertical and Vector2.new(0, 0.5) or Vector2.new(0, 1),
                    BackgroundColor3 = "AccentColor",
                    BackgroundTransparency = 1,
                    Position = IsVertical
                        and UDim2.new(0, 4, 0.5, 0)
                        or UDim2.new(0, IsCompact and 10 or 11, 1, -6),
                    Size = IsVertical
                        and UDim2.fromOffset(TabButtonsStyle.IndicatorWidth, TabButtonsStyle.IndicatorHeight)
                        or UDim2.fromOffset(TabButtonsStyle.IndicatorHeight, TabButtonsStyle.IndicatorWidth),
                    ZIndex = 2,
                    Parent = TabButton,
                })

                New("UICorner", {
                    CornerRadius = UDim.new(1, 0),
                    Parent = TabIndicator,
                })
            end

            ButtonHolder = New("Frame", {
                AutomaticSize = IsTopTabs and Enum.AutomaticSize.X or Enum.AutomaticSize.None,
                BackgroundTransparency = 1,
                Size = IsTopTabs and UDim2.new(0, 0, 1, 0) or UDim2.fromScale(1, 1),
                Parent = TabButton,
            })
            if IsTopTabs then
                New("UIListLayout", {
                    FillDirection = Enum.FillDirection.Horizontal,
                    HorizontalAlignment = Enum.HorizontalAlignment.Center,
                    Padding = UDim.new(0, 6),
                    SortOrder = Enum.SortOrder.LayoutOrder,
                    VerticalAlignment = Enum.VerticalAlignment.Center,
                    Parent = ButtonHolder,
                })
            end
            ButtonPadding = New("UIPadding", {
                PaddingBottom = UDim.new(0, IsTopTabs and 0 or (IsCompact and 6 or 11)),
                --// Compact has no side padding: the icon is already centered by
                --// GetTabIconX, and extra padding would push it right
                PaddingLeft = UDim.new(0, IsTopTabs and 14 or (IsCompact and 0 or 12)),
                PaddingRight = UDim.new(0, IsTopTabs and 14 or (IsCompact and 0 or 12)),
                PaddingTop = UDim.new(0, IsTopTabs and 0 or (IsCompact and 6 or 11)),
                Parent = ButtonHolder,
            })

            local IconSize = IsCompact and 22 or 18
            local IconX = GetTabIconX(IconSize)
            TabLabel = New("TextLabel", {
                AutomaticSize = IsTopTabs and Enum.AutomaticSize.XY or Enum.AutomaticSize.None,
                BackgroundTransparency = 1,
                LayoutOrder = 1,
                Position = IsTopTabs and UDim2.fromOffset(0, 0) or UDim2.fromOffset(IconX + IconSize + 6, 0),
                Size = IsTopTabs and UDim2.fromOffset(0, 0) or UDim2.new(1, -(IconX + IconSize + 6), 1, 0),
                Text = Name,
                TextSize = 16,
                TextTransparency = 0.5,
                TextXAlignment = Enum.TextXAlignment.Left,
                Visible = not IsCompact,
                Parent = ButtonHolder,
            })

            if Icon then
                TabIcon = New("ImageLabel", {
                    AnchorPoint = IsTopTabs and Vector2.zero or Vector2.new(0, 0.5),
                    BackgroundTransparency = 1,
                    ImageColor3 = Icon.Custom and "WhiteColor" or "AccentColor",
                    ImageTransparency = 0.5,
                    LayoutOrder = 0,
                    Position = IsTopTabs and UDim2.fromOffset(0, 0) or UDim2.new(0, IconX, 0.5, 0),
                    ScaleType = Enum.ScaleType.Fit,
                    Size = UDim2.fromOffset(IconSize, IconSize),
                    ZIndex = 2,
                    Parent = ButtonHolder,
                })
                Library:ApplyLucideIcon(TabIcon, Icon)

                if TabIndicator and not IsTopTabs and TabButtonsStyle.IndicatorOrientation ~= "vertical" then
                    TabIndicator.Position = UDim2.new(0, GetTabIndicatorLeft(TabIcon), 1, -6)
                end
            end

            table.insert(Library.TabButtons, {
                Label = TabLabel,
                Padding = ButtonPadding,
                Icon = TabIcon,
                Indicator = TabIndicator,
            })

            --// Tab Container \\--
            TabContainer = New("ScrollingFrame", {
                AutomaticCanvasSize = Enum.AutomaticSize.Y,
                BackgroundTransparency = 1,
                CanvasSize = UDim2.fromScale(0, 0),
                ScrollBarThickness = 0,
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                Visible = false,
                Parent = Container,
            })
            New("UIListLayout", {
                HorizontalAlignment = Enum.HorizontalAlignment.Center,
                Padding = UDim.new(0, 8),
                VerticalAlignment = Enum.VerticalAlignment.Center,
                Parent = TabContainer,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 1),
                PaddingRight = UDim.new(0, 1),
                Parent = TabContainer,
            })
        end

        --// Tab Table \\--
        local Tab = {
            Description = Description,
            IsKeyTab = true,

            Tooltip = Tooltip,
            TooltipTable = nil,

            Elements = {},

            Window = Window,
            Button = TabButton,
            IconHolder = ButtonHolder,
            IconRef = TabIcon,
            Container = TabContainer
        }

        function Tab:AddKeyBox(Callback)
            assert(typeof(Callback) == "function", "Callback must be a function")

            local Holder = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.new(0.75, 0, 0, 21),
                Parent = TabContainer,
            })

            local Box = New("TextBox", {
                BackgroundColor3 = "MainColor",
                PlaceholderText = "Key",
                Size = UDim2.new(1, -71, 1, 0),
                TextSize = 14,
                TextXAlignment = Enum.TextXAlignment.Left,
                Parent = Holder,
            })
            New("UIPadding", {
                PaddingLeft = UDim.new(0, 8),
                PaddingRight = UDim.new(0, 8),
                Parent = Box,
            })
            local BoxStroke = New("UIStroke", {
                Color = "OutlineColor",
                Parent = Box,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Box,
                })
            )

            Box.Focused:Connect(function()
                Library.Registry[BoxStroke].Color = "AccentColor"
                TweenService:Create(BoxStroke, Library.TweenInfo, {
                    Color = Library.Scheme.AccentColor,
                }):Play()
            end)

            Box.FocusLost:Connect(function()
                Library.Registry[BoxStroke].Color = "OutlineColor"
                TweenService:Create(BoxStroke, Library.TweenInfo, {
                    Color = Library.Scheme.OutlineColor,
                }):Play()
            end)

            local Button = New("TextButton", {
                AnchorPoint = Vector2.new(1, 0),
                BackgroundColor3 = "MainColor",
                Position = UDim2.fromScale(1, 0),
                Size = UDim2.new(0, 63, 1, 0),
                Text = "Execute",
                TextSize = 14,
                TextTransparency = 0.4,
                Parent = Holder,
            })
            New("UIStroke", {
                Color = "OutlineColor",
                Parent = Button,
            })
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                    Parent = Button,
                })
            )

            Button.MouseEnter:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0,
                }):Play()
            end)

            Button.MouseLeave:Connect(function()
                TweenService:Create(Button, Library.TweenInfo, {
                    TextTransparency = 0.4,
                }):Play()
            end)

            Button.InputBegan:Connect(function(Input)
                if not IsClickInput(Input) then
                    return
                end

                if not Library:MouseIsOverFrame(Button, Input.Position) then
                    return
                end

                Callback(Box.Text)
            end)
        end

        function Tab:Destroy()
            if TabContainer then
                TabContainer:Destroy()
            end

            if TabButton then
                for Index, Entry in Library.TabButtons do
                    if typeof(Entry) == "table" and Entry.Button == TabButton then
                        table.remove(Library.TabButtons, Index)
                        break
                    end
                end

                if Tab._IconSpinConn then
                    Tab._IconSpinConn:Disconnect()
                    Tab._IconSpinConn = nil
                end

                TabButton:Destroy()
            end

            if TabSelectBoxTab == Tab then
                TabSelectBoxTab = nil
                if TabSelectBoxTween then
                    StopTween(TabSelectBoxTween)
                    TabSelectBoxTween = nil
                end
                if TabSelectBox then
                    TabSelectBox.Parent = nil
                end
            end

            Library.Tabs[Name] = nil
        end

        function Tab:SetOrder(NewOrder: number)
            Order = NewOrder
            TabButton.LayoutOrder = Order
        end

        function Tab:RefreshSides() end
        function Tab:Resize() end
        function Tab:UpdateCorners() end

        function Tab:Hover(Hovering)
            if Library.ActiveTab == Tab then
                return
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = Hovering and 0.25 or 0.5,
            }):Play()
            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = Hovering and 0.25 or 0.5,
                }):Play()
            end
        end

        function Tab:Show()
            if Library.ActiveTab == Tab then
                return
            end

            if Library.ActiveTab then
                Library.ActiveTab:Hide()
            end

            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 0,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 0,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0,
            }):Play()

            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0,
                }):Play()
                if Tab._IconSpinTween then
                    StopTween(Tab._IconSpinTween)
                end
                if Tab._IconSpinConn then
                    Tab._IconSpinConn:Disconnect()
                    Tab._IconSpinConn = nil
                end
                --// 選択中のタブのアイコンを右回りに連続回転
                Tab._IconSpinConn = RunService.RenderStepped:Connect(function(dt)
                    if TabIcon and TabIcon.Parent then
                        TabIcon.Rotation = (TabIcon.Rotation + dt * 180) % 360
                    end
                end)
            end
            MoveTabSelectBox(Tab, false)

            Library:PlayTabAnimation(Tab, true)

            if Description then
                Window:ShowTabInfo(Name, Description)
            end

            Tab:RefreshSides()

            Library.ActiveTab = Tab

            if Library.Searching then
                Library:UpdateSearch(Library.SearchText)
            end
        end

        function Tab:Hide()
            TweenService:Create(TabButton, Library.TweenInfo, {
                BackgroundTransparency = 1,
            }):Play()

            if TabIndicator then
                TweenService:Create(TabIndicator, Library.TweenInfo, {
                    BackgroundTransparency = 1,
                }):Play()
            end

            TweenService:Create(TabLabel, Library.TweenInfo, {
                TextTransparency = 0.5,
            }):Play()

            if TabIcon then
                TweenService:Create(TabIcon, Library.TweenInfo, {
                    ImageTransparency = 0.5,
                }):Play()
                if Tab._IconSpinTween then
                    StopTween(Tab._IconSpinTween)
                end
                if Tab._IconSpinConn then
                    Tab._IconSpinConn:Disconnect()
                    Tab._IconSpinConn = nil
                end
                TabIcon.Rotation = 0
            end

            Library:PlayTabAnimation(Tab, false)
            Window:HideTabInfo()

            Library.PreviousTab = Tab
            Library.ActiveTab = nil
        end

        function Tab:SetVisible(Visible: boolean)
            TabButton.Visible = Visible

            if not Visible and Library.ActiveTab == Tab then
                Tab:Hide()
            end

            if not Visible and TabSelectBoxTab == Tab then
                HideTabSelectBox()
            end
        end

        function Tab:SetTooltip(Text: string?)
            Tab.Tooltip = Text

            if Tab.TooltipTable then
                Tab.TooltipTable:Destroy()
                Tab.TooltipTable = nil
            end

            if typeof(Text) == "string" then
                Tab.TooltipTable = Library:AddTooltip(Text, nil, TabButton)
            end
        end

        --// Execution \\--
        if typeof(Tooltip) == "string" then
            Tab.TooltipTable = Library:AddTooltip(Tooltip, nil, TabButton)
        end

        if not Library.ActiveTab then
            Tab:Show()
        end

        TabButton.MouseEnter:Connect(function()
            Tab:Hover(true)
        end)
        TabButton.MouseLeave:Connect(function()
            Tab:Hover(false)
        end)
        TabButton.MouseButton1Click:Connect(Tab.Show)

        Tab.Container = TabContainer
        setmetatable(Tab, BaseGroupbox)

        Library.Tabs[Name] = Tab

        return Tab
    end

    function Window:AddDialog(Idx, Info)
        Info = Library:Validate(Info, Templates.Dialog)

        local DialogFrame
        local DialogOverlay
        local DialogContainer
        local ButtonsHolder
        local FooterButtonsList = {}

        DialogOverlay = New("TextButton", {
            AutoButtonColor = false,
            BackgroundColor3 = "DarkColor",
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 1),
            Text = "",
            Active = false,
            ZIndex = 9000,
            Visible = true,
            Parent = MainFrame,
        })
        TweenService:Create(DialogOverlay, Library.TweenInfo, {
            BackgroundTransparency = 0.5,
        }):Play()

        DialogFrame = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0.5),
            BackgroundColor3 = "BackgroundColor",
            Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(300, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = "",
            AutoButtonColor = false,
            ZIndex = 1,
            Parent = DialogOverlay,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, WindowInfo.CornerRadius),
                Parent = DialogFrame,
            })
        )
        Library:AddOutline(DialogFrame)

        local InnerContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            ZIndex = 2,
            Parent = DialogFrame,
        })
        local DialogScale = New("UIScale", {
            Scale = 0.95,
            Parent = DialogFrame,
        })
        TweenService:Create(DialogScale, Library.TweenInfo, {
            Scale = 1
        }):Play()
        local _InnerPadding = New("UIPadding", {
            PaddingBottom = UDim.new(0, 15),
            PaddingLeft = UDim.new(0, 15),
            PaddingRight = UDim.new(0, 15),
            PaddingTop = UDim.new(0, 15),
            Parent = InnerContainer,
        })
        local _InnerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 10),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = InnerContainer,
        })

        local HeaderContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = HeaderContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = HeaderContainer,
        })

        local TitleRow = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 20),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 1,
            ZIndex = 2,
            Parent = HeaderContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 6),
            FillDirection = Enum.FillDirection.Horizontal,
            VerticalAlignment = Enum.VerticalAlignment.Center,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = TitleRow,
        })

        if Info.Icon then
            local ParsedIcon = Library:GetCustomIcon(Info.Icon)
            if ParsedIcon then
                local IconImg = New("ImageLabel", {
                    BackgroundTransparency = 1,
                    Size = UDim2.fromOffset(16, 16),
                    ImageColor3 = Info.TitleColor or "FontColor",
                    LayoutOrder = 1,
                    ZIndex = 2,
                    Parent = TitleRow,
                })
                Library:ApplyLucideIcon(IconImg, ParsedIcon)
            end
        end

        local TitleLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 18),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Title,
            TextSize = 18,
            TextColor3 = Info.TitleColor or "FontColor",
            TextXAlignment = Enum.TextXAlignment.Left,
            LayoutOrder = 2,
            ZIndex = 2,
            Parent = TitleRow,
        })

        local DescriptionLabel = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 14),
            AutomaticSize = Enum.AutomaticSize.Y,
            Text = Info.Description,
            TextSize = 14,
            TextTransparency = Info.DescriptionColor and 0 or 0.2,
            TextXAlignment = Enum.TextXAlignment.Left,
            TextColor3 = Info.DescriptionColor or "FontColor",
            TextWrapped = true,
            LayoutOrder = 2,
            ZIndex = 2,
            Parent = HeaderContainer,
        })

        DialogContainer = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.fromScale(1, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 4,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        local _DialogContainerLayout = New("UIListLayout", {
            Padding = UDim.new(0, 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = DialogContainer,
        })
        New("UIPadding", {
            PaddingBottom = UDim.new(0, 5),
            Parent = DialogContainer,
        })

        local _Sep2 = New("Frame", {
            BackgroundColor3 = "OutlineColor",
            BackgroundTransparency = 0,
            BorderSizePixel = 0,
            Size = UDim2.new(1, 0, 0, 1),
            LayoutOrder = 5,
            ZIndex = 2,
            Parent = InnerContainer,
        })

        ButtonsHolder = New("Frame", {
            BackgroundTransparency = 1,
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            LayoutOrder = 6,
            ZIndex = 2,
            Parent = InnerContainer,
        })
        New("UIListLayout", {
            Padding = UDim.new(0, 8),
            FillDirection = Enum.FillDirection.Horizontal,
            HorizontalAlignment = Enum.HorizontalAlignment.Right,
            Wraps = true,
            SortOrder = Enum.SortOrder.LayoutOrder,
            Parent = ButtonsHolder,
        })
        New("UIPadding", {
            PaddingTop = UDim.new(0, 5),
            Parent = ButtonsHolder,
        })

        local Dialog = {
            Destroyed = false,
            Elements = {},
            Container = DialogContainer,
            OutsideClickDismiss = Info.OutsideClickDismiss,
        }

        function Dialog:Resize()
            local MaxWidth = MainFrame.AbsoluteSize.X * 0.75
            local MinWidth = 400

            local TotalButtonWidth = 0
            local ButtonCount = 0
            local HasButtons = false

            for _, BtnWrap in FooterButtonsList do
                HasButtons = true
                ButtonCount = ButtonCount + 1
                TotalButtonWidth = TotalButtonWidth + BtnWrap.Container.Size.X.Offset
            end

            local TargetWidth = MinWidth
            if HasButtons then
                local RequiredWidth = TotalButtonWidth + ((ButtonCount - 1) * 8) + 30
                TargetWidth = math.max(MinWidth, math.min(RequiredWidth, MaxWidth))
            end

            DialogFrame.Size = UDim2.fromOffset(TargetWidth, 0)

            local _DescX, DescY = Library:GetTextBounds(DescriptionLabel.Text, Library.Scheme.Font, 14, TargetWidth - 30)
            DescriptionLabel.Size = UDim2.new(1, 0, 0, DescY)

            local HasElements = false
            for _, v in DialogContainer:GetChildren() do
                if not v:IsA("UIListLayout") and not v:IsA("UIPadding") then
                    HasElements = true
                    break
                end
            end
            DialogContainer.Visible = HasElements

            ButtonsHolder.Visible = HasButtons
            _Sep2.Visible = HasButtons
        end

        function Dialog:SetTitle(Title)
            TitleLabel.Text = Title
            Dialog:Resize()
        end

        function Dialog:SetDescription(Description)
            DescriptionLabel.Text = Description
            Dialog:Resize()
        end

        function Dialog:Dismiss()
            if Dialog.Destroyed then
                return
            end

            Dialog.Destroyed = true

            if Library.ActiveDialog == Dialog then
                Library.ActiveDialog = nil
            end

            for Index = #Dialog.Elements, 1, -1 do
                local Element = Dialog.Elements[Index]
                if Element and Element.Destroy then
                    Element:Destroy()
                end
            end
            table.clear(Dialog.Elements)

            local CloseTween = TweenService:Create(DialogScale, Library.TweenInfo, { Scale = 0.95 })
            TweenService:Create(DialogOverlay, Library.TweenInfo, { BackgroundTransparency = 1 }):Play()
            CloseTween:Play()

            task.delay(Library.TweenInfo.Time, function()
                DialogOverlay:Destroy()
            end)
            Library.Dialogues[Idx] = nil
        end

        DialogOverlay.MouseButton1Click:Connect(function()
            if Info.OutsideClickDismiss then
                Dialog:Dismiss()
            end
        end)

        function Dialog:RemoveFooterButton(ButtonIdx)
            if FooterButtonsList[ButtonIdx] then
                FooterButtonsList[ButtonIdx].Container:Destroy()
                FooterButtonsList[ButtonIdx] = nil
            end
        end

        function Dialog:SetButtonDisabled(ButtonIdx, Disabled)
            if FooterButtonsList[ButtonIdx] and type(FooterButtonsList[ButtonIdx].SetDisabled) == "function" then
                FooterButtonsList[ButtonIdx]:SetDisabled(Disabled)
            end
        end

        function Dialog:SetButtonOrder(ButtonIdx, Order)
            if FooterButtonsList[ButtonIdx] and FooterButtonsList[ButtonIdx].Container then
                FooterButtonsList[ButtonIdx].Container.LayoutOrder = Order
            end
        end

        function Dialog:AddFooterButton(ButtonIdx, ButtonInfo)
            Dialog:RemoveFooterButton(ButtonIdx)

            local WaitTime = ButtonInfo.WaitTime or 0

            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                LayoutOrder = ButtonInfo.Order or 0,
                ZIndex = 2,
                Parent = ButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                BackgroundTransparency = WaitTime > 0 and 0.5 or 0,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                ZIndex = 2,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            local _BtnPadding = New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or ButtonIdx,
                TextColor3 = TextColor,
                TextTransparency = WaitTime > 0 and 0.5 or 0,
                TextSize = 14,
                ZIndex = 2,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ProgressBar
            if WaitTime > 0 then
                ProgressBar = New("Frame", {
                    BackgroundColor3 = "AccentColor",
                    BorderSizePixel = 0,
                    Position = UDim2.new(0, 0, 1, -2),
                    Size = UDim2.new(0, 0, 0, 2),
                    ZIndex = 2,
                    Parent = TextBtn,
                })
                table.insert(
                    Library.Corners,
                    New("UICorner", {
                        CornerRadius = UDim.new(0, Library.CornerRadius),
                        Parent = ProgressBar
                    })
                )
            end

            local IsActive = WaitTime <= 0

            local ButtonWrap = {
                Container = ButtonContainer,
                SetDisabled = function(self, Disabled)
                    IsActive = not Disabled
                    if Disabled then
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0.5 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0.5 }):Play()
                    else
                        TweenService:Create(TextBtn, Library.TweenInfo, { BackgroundTransparency = 0 }):Play()
                        TweenService:Create(BtnLabel, Library.TweenInfo, { TextTransparency = 0 }):Play()
                    end
                end
            }

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                if not IsActive then return end
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if not IsActive then return end
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Dialog)
                end
                if Info.AutoDismiss then
                    Dialog:Dismiss()
                end
            end)

            if WaitTime > 0 then
                TweenService:Create(ProgressBar, TweenInfo.new(WaitTime, Enum.EasingStyle.Linear), {
                    Size = UDim2.new(1, 0, 0, 2)
                }):Play()

                task.delay(WaitTime, function()
                    ButtonWrap:SetDisabled(false)
                    if ProgressBar then
                        TweenService:Create(ProgressBar, Library.TweenInfo, {
                            BackgroundTransparency = 1
                        }):Play()
                    end
                end)
            end

            FooterButtonsList[ButtonIdx] = ButtonWrap
        end

        for BIdx, BInfo in Info.FooterButtons do
            if type(BIdx) == "number" and BInfo.Id then BIdx = BInfo.Id end
            Dialog:AddFooterButton(BIdx, BInfo)
        end

        setmetatable(Dialog, BaseGroupbox)
        Library.Dialogues[Idx] = Dialog

        Dialog:Resize()

        Library.ActiveDialog = Dialog
        return Dialog
    end

    local GuiProperties = { "BackgroundTransparency" }
    local ImageProperties = { "BackgroundTransparency", "ImageTransparency" }
    local TextProperties = { "BackgroundTransparency", "TextTransparency" }
    local StrokeProperties = { "Transparency" }

    local function FadeInstance(Desc, Properties)
        local Cache = TransparencyCache[Desc]
        if not Cache then
            Cache = {}
            TransparencyCache[Desc] = Cache
        end

        for _, Prop in Properties do
            if not Library.Toggled then
                Cache[Prop] = Desc[Prop]
            end

            if Cache[Prop] ~= nil and Cache[Prop] ~= 1 then
                TweenService:Create(Desc, Library.WindowAnimationInfo, {
                    [Prop] = Library.Toggled and Cache[Prop] or 1,
                }):Play()
            end
        end
    end

    function Window:Toggle(Value: boolean?)
        if Fading then
            return
        end

        --// Window is still expanding; ignore hotkey toggles until reveal finishes
        if SplashState == 1 then
            return
        end

        if Library.ActiveLoading then
            if Value == true then
                return
            end

            if not Library.Toggled then
                return
            end
        end

        if typeof(Value) == "boolean" then
            Library.Toggled = Value
        else
            Library.Toggled = not Library.Toggled
        end

        --// First reveal: play the dedicated splash overlay and keep the real
        --// window hidden; the splash dissolves into it when it finishes. If
        --// the user closes the window mid-splash, dismiss it without showing.
        local SplashDeferred = false
        if Library.Toggled and SplashState == 0 then
            if Minimized or (WindowInfo.AutoMinimize and WindowInfo.Minimizable) then
                SplashState = 3
            else
                SplashState = 1
                SplashDeferred = true
                print("[splash] toggle defer: SplashState = 1, calling StartStartupSplash")
                StartStartupSplash()
            end
        elseif not Library.Toggled and SplashState == 1 then
            print("[splash] toggle closed during splash: dismissing")
            pcall(DismissStartupSplash)
        end

        if not SplashDeferred then
        if Library.Animations and Library.Animations.ToggleWindow == true then
            local FadeTime = Library.WindowAnimationInfo.Time
            Fading = true

            if Library.Toggled then
                MainFrame.Visible = true
            end

            if Library.Toggled then
                FadeInstance(MainFrame, { "BackgroundTransparency" })
                task.wait(FadeTime / 2)
            else
                task.delay(FadeTime / 2, FadeInstance, MainFrame, { "BackgroundTransparency" })
            end

            for _, Instance in MainFrame:GetDescendants() do
                if Instance == TopBar then
                    continue
                end

                if Instance:IsA("GuiObject") then
                    local ClassName = Instance.ClassName
                    if ClassName == "ImageLabel" or ClassName == "ImageButton" then
                        FadeInstance(Instance, ImageProperties)
                    elseif ClassName == "TextLabel" or ClassName == "TextBox" or ClassName == "TextButton" then
                        FadeInstance(Instance, TextProperties)
                    else
                        FadeInstance(Instance, GuiProperties)
                    end
                elseif Instance.ClassName == "UIStroke" then
                    FadeInstance(Instance, StrokeProperties)
                end
            end

            task.delay(FadeTime, function()
                MainFrame.Visible = Library.Toggled
                Fading = false
        if MiniFrame then
            MiniFrame.Visible = Library.Toggled and Minimized
        end
            end)
        else
            MainFrame.Visible = Library.Toggled
        end
        end --// SplashDeferred

        --// With no splash there is no expand timer to release deferred callbacks.
        if Library.Toggled and not SplashDeferred and not Library.WindowReady then
            Library:DrainSplashReadyQueue()
        end

        if WindowInfo.UnlockMouseWhileOpen then
            ModalElement.Modal = Library.Toggled
        end

        if Library.Toggled and not Library.IsMobile then
            local ShowCursorBinding = Library.ShowCursorBinding
            Library.OriginalMouseIconEnabled = UserInputService.MouseIconEnabled

            pcall(function() RunService:UnbindFromRenderStep(ShowCursorBinding) end)
            RunService:BindToRenderStep(ShowCursorBinding, Enum.RenderPriority.Last.Value, function()
                UserInputService.MouseIconEnabled = not Library.ShowCustomCursor

                Cursor.Position = UDim2.fromOffset(Mouse.X, Mouse.Y)
                Cursor.Visible = Library.ShowCustomCursor

                if Library.Unloaded == true or not (Library.Toggled and ScreenGui and ScreenGui.Parent) then
                    RestoreMouseIcon()
                end
            end)
        elseif not Library.Toggled then
            RestoreMouseIcon()
            TooltipLabel.Visible = false

            for _, Option in Library.Options do
                if Option.Type == "ColorPicker" then
                    Option.ColorMenu:Close()
                    Option.ContextMenu:Close()
                elseif Option.Type == "Dropdown" or Option.Type == "KeyPicker" then
                    Option.Menu:Close()
                end
            end
        end
    end

    function Library:Toggle(Value: boolean?)
        return Window:Toggle(Value)
    end

    function Library:SetSplash(Enabled: boolean?)
        return Window:SetSplash(Enabled)
    end

    if WindowInfo.EnableSidebarResize and not IsTopTabs then
        local Threshold = (WindowInfo.MinSidebarWidth + WindowInfo.SidebarCompactWidth) * WindowInfo.SidebarCollapseThreshold
        local StartPos, StartWidth
        local Dragging = false
        local Changed

        local SidebarGrabber = New("TextButton", {
            AnchorPoint = Vector2.new(0.5, 0),
            BackgroundTransparency = 1,
            Position = UDim2.fromScale(0.5, 0),
            Size = UDim2.new(0, 8, 1, 0),
            Text = "",
            Parent = DividerLine,
        })
        SidebarGrabber.MouseEnter:Connect(function()
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library:GetLighterColor(Library.Scheme.OutlineColor),
            }):Play()
        end)
        SidebarGrabber.MouseLeave:Connect(function()
            if Dragging then
                return
            end
            TweenService:Create(DividerLine, Library.TweenInfo, {
                BackgroundColor3 = Library.Scheme.OutlineColor,
            }):Play()
        end)

        SidebarGrabber.InputBegan:Connect(function(Input: InputObject)
            if not IsClickInput(Input) then
                return
            end

            Library.CantDragForced = true

            StartPos = Input.Position
            StartWidth = Window:GetSidebarWidth()
            Dragging = true

            Changed = Input.Changed:Connect(function()
                if Input.UserInputState ~= Enum.UserInputState.End then
                    return
                end

                Library.CantDragForced = false
                TweenService:Create(DividerLine, Library.TweenInfo, {
                    BackgroundColor3 = Library.Scheme.OutlineColor,
                }):Play()

                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end
            end)
        end)

        Library:GiveSignal(UserInputService.InputChanged:Connect(function(Input: InputObject)
            if not Library.Toggled or not (ScreenGui and ScreenGui.Parent) then
                Dragging = false
                if Changed and Changed.Connected then
                    Changed:Disconnect()
                    Changed = nil
                end

                return
            end

            if Dragging and IsHoverInput(Input) then
                local Delta = Input.Position - StartPos
                local Width = StartWidth + Delta.X

                if WindowInfo.DisableCompactingSnap then
                    Window:SetSidebarWidth(Width)
                    return
                end

                if Width > Threshold then
                    Window:SetSidebarWidth(math.max(Width, WindowInfo.MinSidebarWidth))
                else
                    Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
                end
            end
        end))
    end

    Window:SetAlwaysOnTop(WindowInfo.AlwaysOnTop)
    if WindowInfo.EnableCompacting and WindowInfo.SidebarCompacted then
        Window:SetSidebarWidth(WindowInfo.SidebarCompactWidth)
    end
    if WindowInfo.AutoShow and not Library.ActiveLoading then
        task.spawn(Library.Toggle)
    end

    if Library.IsMobile then
        local ToggleButton = Library:AddDraggableButton("Toggle", function()
            Library:Toggle()
        end, true, true)

        local LockButton = Library:AddDraggableButton("Lock", function(self)
            Library.CantDragForced = not Library.CantDragForced
            self:SetText(Library.CantDragForced and "Unlock" or "Lock")
        end, true, true)

        if WindowInfo.MobileButtonsSide == "Right" then
            ToggleButton.Button.AnchorPoint = Vector2.new(1, 0)
            ToggleButton.Button.Position = UDim2.new(1, -6, 0, 6)

            LockButton.Button.AnchorPoint = Vector2.new(1, 0)
            LockButton.Button.Position = UDim2.new(1, -(ToggleButton.Button.Size.X.Offset + 12), 0, 6)
        else
            ToggleButton.Button.AnchorPoint = Vector2.new(0, 0)
            ToggleButton.Button.Position = UDim2.fromOffset(6, 6)

            LockButton.Button.AnchorPoint = Vector2.new(0, 0)
            LockButton.Button.Position = UDim2.fromOffset(ToggleButton.Button.Size.X.Offset + 12, 6)
        end

        if WindowInfo.ShowMobileButtons == false then
            ToggleButton.Button.Visible = false
            LockButton.Button.Visible = false
        end
    end

    --// Execution \\--
    Library:GiveSignal(SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        Library:UpdateSearch(SearchBox.Text)
    end))

    Library:GiveSignal(UserInputService.InputBegan:Connect(function(Input: InputObject)
        if Library.Unloaded then
            return
        end

        if Input.KeyCode == Enum.KeyCode.Escape then
            -- Releasing focus from a text input takes priority and never toggles the window --
            local FocusedBox = UserInputService:GetFocusedTextBox()
            if FocusedBox then
                FocusedBox:ReleaseFocus()
                return
            end

            -- Dismiss the topmost dialog before closing any open menu --
            if Library.ActiveDialog and Library.ActiveDialog.OutsideClickDismiss ~= false then
                Library.ActiveDialog:Dismiss()
                return
            end

            if CurrentMenu then
                CurrentMenu:Close()
                return
            end

            return
        end

        if UserInputService:GetFocusedTextBox() then
            return
        end

        if Input.KeyCode == Library.ToggleKeybind then
            Library:Toggle()
        end

        if Library.NotificationHistoryKeybind and Input.KeyCode == Library.NotificationHistoryKeybind then
            Library:ToggleNotificationHistory()
        end
    end))

    Library:GiveSignal(UserInputService.WindowFocused:Connect(function()
        Library.IsRobloxFocused = true
    end))
    Library:GiveSignal(UserInputService.WindowFocusReleased:Connect(function()
        Library.IsRobloxFocused = false
    end))

    Window.MainFrame = MainFrame
    Library.Window = Window
    Library.BackgroundTargets = BackgroundTargets


    --// Window halo glow: on by default (solid red). Disable with Glow = false.
    if WindowInfo.Glow then
        Window:SetGlow(true, {
            Gradient = WindowInfo.GlowGradient,
            ColorSequence = WindowInfo.GlowColorSequence,
            Rotation = WindowInfo.GlowGradientRotation,
        })
    end

    --// Soft shadow is on by default (low-risk polish). Disable with Shadow = false.
    if WindowInfo.Shadow ~= false then
        Window:SetShadow(true, {
            Transparency = WindowInfo.ShadowTransparency,
            Size = WindowInfo.ShadowSize,
            Offset = WindowInfo.ShadowOffset,
            Color = WindowInfo.ShadowColor,
        })
    end

    if WindowInfo.Gradient then
        Window:SetGradient(true, {
            ColorSequence = WindowInfo.GradientColorSequence,
            Transparency = WindowInfo.GradientTransparency,
            Rotation = WindowInfo.GradientRotation,
        })
    end

    if WindowInfo.TransparentGUI then
        Window:SetGUITransparency(true)
    end


    --// AutoMinimize: start collapsed when requested and minimizable.
    if WindowInfo.AutoMinimize and WindowInfo.Minimizable then
        Window:SetMinimized(true)
    end
    return Window
end

function Library:CreateLoading(LoadingInfo)
    if Library.ActiveLoading then
        warn("Loading GUI already exists, you cannot create multiple Loading GUIs.")
        return Library.ActiveLoading
    end

    LoadingInfo = Library:Validate(LoadingInfo, Templates.Loading)

    local Loading = {
        CurrentStep = LoadingInfo.CurrentStep,
        TotalSteps = LoadingInfo.TotalSteps,

        ShowSidebar = LoadingInfo.ShowSidebar,
        AutoResizeHeight = LoadingInfo.AutoResizeHeight,
        AlwaysOnTop = LoadingInfo.AlwaysOnTop,

        IsError = false,
        Destroyed = false,

        WindowWidth = LoadingInfo.WindowWidth,
        WindowHeight = LoadingInfo.WindowHeight,
        BaseWindowHeight = LoadingInfo.WindowHeight,
        WindowErrorHeight = LoadingInfo.WindowHeight,

        ContentWidth = LoadingInfo.ContentWidth,
        SidebarWidth = LoadingInfo.SidebarWidth,
    }

    --// ScreenGui \\--
    local ScreenGui = New("ScreenGui", {
        Name = "ObsidianLoading",
        DisplayOrder = 999,
        ResetOnSpawn = false
    })
    ParentUI(ScreenGui)
    Loading.ScreenGui = ScreenGui
    SetAlwaysOnTop(ScreenGui, LoadingInfo.AlwaysOnTop)

    ScreenGui.DescendantRemoving:Connect(function(Instance)
        task.defer(function()
            if Instance.Parent and Instance:IsDescendantOf(ScreenGui) then
                return
            end

            Library:RemoveFromRegistry(Instance)
        end)
    end)

    --// Main Frame \\--
    local MainFrame = New("TextButton", {
        Name = "Main",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundColor3 = function()
            return Library:GetBetterColor(Library.Scheme.BackgroundColor, -1)
        end,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromOffset(Loading.ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth, Loading.WindowHeight),
        ClipsDescendants = true,
        Text = "",
        AutoButtonColor = false,
        Parent = ScreenGui,
    })
    Library:AddOutline(MainFrame)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = MainFrame }))

    local MainScale = New("UIScale", {
        Scale = Library.IsMobile and 0.8 or 1,
        Parent = MainFrame
    })
    table.insert(Library.Scales, MainScale)
    Library.ScalesOffset[MainScale] = Library.IsMobile and 0.2 or 0

    --// Layout Containers \\--
    local Container = New("Frame", {
        Name = "Content",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, Loading.ContentWidth, 1, 0),
        Parent = MainFrame,
    })

    local SideBar = New("Frame", {
        Name = "SideBar",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(Loading.ContentWidth, 0),
        Size = UDim2.new(0, Loading.ShowSidebar and Loading.SidebarWidth or 0, 1, 0),
        ClipsDescendants = true,
        Visible = Loading.ShowSidebar,
        Parent = MainFrame,
    })
    local SidebarCorner = New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius), Parent = SideBar })
    table.insert(Library.Corners, SidebarCorner)

    Library:AddOutline(SideBar)

    local SidebarDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BorderSizePixel = 0,
        Position = UDim2.fromOffset(0, 0),
        Size = UDim2.new(0, 1, 1, 0),
        Visible = Loading.ShowSidebar,
        Parent = SideBar,
    })

    --// Top Bar \\--
    local TopBar = New("Frame", {
        Name = "TopBar",
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 0, 48),
        ZIndex = 2,
        Parent = Container,
    })
    Library:MakeDraggable(MainFrame, TopBar, true, true)

    local TitleHolder = New("Frame", {
        BackgroundTransparency = 1,
        Size = UDim2.new(1, 0, 1, 0),
        Parent = TopBar,
    })
    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Left,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 6),
        Parent = TitleHolder,
    })
    New("UIPadding", {
        PaddingLeft = UDim.new(0, 12),
        Parent = TitleHolder,
    })

    if LoadingInfo.Icon then
        local Icon = Library:GetCustomIcon(LoadingInfo.Icon)
        local _WindowIcon = New("ImageLabel", {
            Size = LoadingInfo.IconSize,
            Parent = TitleHolder,
        })
        if Icon then
            Library:ApplyLucideIcon(_WindowIcon, Icon)
        end
    else
        local _WindowIcon = New("TextLabel", {
            BackgroundTransparency = 1,
            Size = LoadingInfo.IconSize,
            Text = LoadingInfo.Title:sub(1, 1),
            TextScaled = true,
            Visible = false,
            Parent = TitleHolder,
        })
    end

    local TitleX = Library:GetTextBounds(
        LoadingInfo.Title,
        Library.Scheme.Font,
        20,
        TitleHolder.AbsoluteSize.X - (LoadingInfo.Icon and (LoadingInfo.IconSize.X.Offset + 6) or 0) - 12
    )
    local _WindowTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.new(0, TitleX, 1, 0),
        Text = LoadingInfo.Title,
        TextSize = 20,
        Parent = TitleHolder,
    })

    Library:MakeLine(Container, {
        Position = UDim2.fromOffset(0, 48),
        Size = UDim2.new(1, 0, 0, 1),
    })

    --// Loading Content Elements \\--
    local InnerContent = New("Frame", {
        Name = "InnerContent",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        Parent = Container,
    })

    New("UIListLayout", {
        FillDirection = Enum.FillDirection.Vertical,
        HorizontalAlignment = Enum.HorizontalAlignment.Center,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        Padding = UDim.new(0, 12),
        Parent = InnerContent,
    })

    local IconHolder = New("Frame", {
        Name = "IconHolder",
        BackgroundTransparency = 1,
        Size = UDim2.fromOffset(64, 64),
        Parent = InnerContent,
    })

    local LoaderIcon = Library:GetCustomIcon(LoadingInfo.LoadingIcon)
    local LoadingIcon = New("ImageLabel", {
        Name = "LoaderIcon",
        AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1,
        Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(1, 1),
        ImageColor3 = LoadingInfo.LoadingIconColor or ((LoadingInfo.LoadingIcon == Templates.Loading.LoadingIcon) and "AccentColor" or "WhiteColor"),
        Parent = IconHolder,
    })
    if LoaderIcon then
        Library:ApplyLucideIcon(LoadingIcon, LoaderIcon)
    end

    local RotationTween
    if LoadingInfo.LoadingIconTweenTime > 0 then
        RotationTween = TweenService:Create(
            LoadingIcon,
            TweenInfo.new(LoadingInfo.LoadingIconTweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
            { Rotation = 360 }
        )
        RotationTween:Play()
    end

    local MessageLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = 18,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    local DescriptionLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        AutomaticSize = Loading.AutoResizeHeight and Enum.AutomaticSize.Y or Enum.AutomaticSize.XY,
        Size = Loading.AutoResizeHeight and UDim2.new(1, -60, 0, 0) or UDim2.fromOffset(0, 0),
        Text = "",
        TextSize = 14,
        TextTransparency = 0.5,
        TextWrapped = Loading.AutoResizeHeight,
        Parent = InnerContent,
    })

    --// Progress Bar \\--
    local SliderBar = New("Frame", {
        BackgroundColor3 = "MainColor",
        Size = UDim2.new(0.7, 0, 0, 15),
        Parent = InnerContent,
    })
    Library:AddOutline(SliderBar)
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius / 2), Parent = SliderBar }))

    local SliderFill = New("Frame", {
        BackgroundColor3 = "AccentColor",
        BorderSizePixel = 0,
        Size = UDim2.fromScale(0, 1),
        Parent = SliderBar,
    })
    table.insert(Library.Corners, New("UICorner", { CornerRadius = UDim.new(0, Library.CornerRadius / 2), Parent = SliderFill }))

    local ProgressLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Size = UDim2.fromScale(1, 1),
        Text = "",
        TextSize = 14,
        ZIndex = 2,
        Parent = SliderBar,
    })
    New("UIStroke", {
        ApplyStrokeMode = Enum.ApplyStrokeMode.Contextual,
        Color = "DarkColor",
        LineJoinMode = Enum.LineJoinMode.Miter,
        Parent = ProgressLabel,
    })

    --// Sidebar Object \\--
    local SidebarScrolling = New("ScrollingFrame", {
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        CanvasSize = UDim2.new(0, 0, 0, 0),
        Size = UDim2.fromScale(1, 1),
        ScrollBarThickness = 2,
        ScrollBarImageColor3 = "OutlineColor",
        Parent = SideBar,
    })
    local SidebarList = New("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = SidebarScrolling,
    })
    New("UIPadding", {
        PaddingBottom = UDim.new(0, 12),
        PaddingLeft = UDim.new(0, 12),
        PaddingRight = UDim.new(0, 12),
        PaddingTop = UDim.new(0, 12),
        Parent = SidebarScrolling,
    })

    local SidebarObject = {
        Elements = {},
        DependencyBoxes = {},
        Tabboxes = {},

        BoxHolder = SidebarScrolling,
        Container = SidebarScrolling,

        Resize = function(self)
            SidebarScrolling.CanvasSize = UDim2.fromOffset(0, SidebarList.AbsoluteContentSize.Y + 24)
        end,
        Tab = {
            Elements = {},
            DependencyBoxes = {},
            DependencyGroupboxes = {},
            Tabboxes = {},
        },
    }

    SidebarList:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
        SidebarObject:Resize()
    end)

    setmetatable(SidebarObject, BaseGroupbox)
    Loading.Sidebar = SidebarObject

    --// Error Frame \\--
    local ErrorFrame = New("Frame", {
        Name = "Error",
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(0, 49),
        Size = UDim2.new(1, 0, 1, -49),
        ClipsDescendants = true,
        Visible = false,
        Parent = Container,
    })

    local _ErrorTitle = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 15),
        Size = UDim2.new(1, -30, 0, 18),
        Text = "Error",
        TextColor3 = "RedColor",
        TextSize = 18,
        TextXAlignment = Enum.TextXAlignment.Left,
        Parent = ErrorFrame,
    })

    local ErrorLabel = New("TextLabel", {
        BackgroundTransparency = 1,
        Position = UDim2.fromOffset(15, 39),
        Size = UDim2.new(1, -30, 1, -90),
        Text = "Error Message",
        TextSize = 14,
        TextTransparency = 0.2,
        TextWrapped = true,
        TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Top,
        Parent = ErrorFrame,
    })

    local ErrorButtonsDivider = New("Frame", {
        BackgroundColor3 = "OutlineColor",
        BackgroundTransparency = 0,
        BorderSizePixel = 0,
        AnchorPoint = Vector2.new(0.5, 0),
        Position = UDim2.new(0.5, 0, 1, -48),
        Size = UDim2.new(1, -30, 0, 1),
        Visible = false,
        Parent = ErrorFrame,
    })

    local ErrorButtonsHolder = New("Frame", {
        AnchorPoint = Vector2.new(0.5, 1),
        BackgroundTransparency = 1,
        Position = UDim2.new(0.5, 0, 1, 0),
        Size = UDim2.new(1, 0, 0, 42),
        Visible = false,
        Parent = ErrorFrame,
    })
    New("UIListLayout", {
        Padding = UDim.new(0, 8),
        FillDirection = Enum.FillDirection.Horizontal,
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center,
        SortOrder = Enum.SortOrder.LayoutOrder,
        Parent = ErrorButtonsHolder,
    })
    New("UIPadding", {
        PaddingTop = UDim.new(0, 5),
        PaddingBottom = UDim.new(0, 15),
        PaddingRight = UDim.new(0, 15),
        Parent = ErrorButtonsHolder,
    })

    function Loading:UpdateLayout()
        if Loading.IsError then
            Loading:RecalculateErrorHeight()
        end

        local ShowSidebar = Loading.ShowSidebar
        local FinalWidth = ShowSidebar and (Loading.ContentWidth + Loading.SidebarWidth) or Loading.WindowWidth
        local FinalHeight = Loading.IsError and Loading.WindowErrorHeight or Loading.WindowHeight

        if ShowSidebar then
            SideBar.Visible = true
            SidebarDivider.Visible = true
        end

        TweenService:Create(MainFrame, Library.TweenInfo, { Size = UDim2.fromOffset(FinalWidth, FinalHeight) }):Play()
        TweenService:Create(SideBar, Library.TweenInfo, { Position = UDim2.fromOffset(Loading.ContentWidth, 0), Size = UDim2.new(0, ShowSidebar and Loading.SidebarWidth or 0, 1, 0) }):Play()
        TweenService:Create(Container, Library.TweenInfo, { Size = UDim2.new(0, ShowSidebar and Loading.ContentWidth or Loading.WindowWidth, 1, 0) }):Play()

        if not ShowSidebar then
            task.delay(Library.TweenInfo.Time, function()
                if not Loading.ShowSidebar then
                    SideBar.Visible = false
                    SidebarDivider.Visible = false
                end
            end)
        end
    end

    --// Content Page \\--
    function Loading:RecalculateLoadingHeight()
        if not Loading.AutoResizeHeight then
            return
        end

        local RequiredHeight =
              49 -- TopBar
            + 48 -- Padding
            + InnerContent.UIListLayout.AbsoluteContentSize.Y

        Loading.WindowHeight = math.max(Loading.BaseWindowHeight, RequiredHeight)
    end

    function Loading:SetMessage(Text)
        MessageLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetDescription(Text)
        DescriptionLabel.Text = Text

        if Loading.AutoResizeHeight then
            Loading:RecalculateLoadingHeight()
            Loading:UpdateLayout()
        end
    end

    function Loading:SetLoadingIcon(Icon)
        local IconData = Library:GetCustomIcon(Icon)
        assert(IconData, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

        Library:ApplyLucideIcon(LoadingIcon, IconData)
    end

    function Loading:SetLoadingIconTweenTime(TweenTime)
        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        if TweenTime > 0 then
            RotationTween = TweenService:Create(
                LoadingIcon,
                TweenInfo.new(TweenTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, -1),
                { Rotation = 360 }
            )
            RotationTween:Play()
        else
            LoadingIcon.Rotation = 0
        end
    end

    function Loading:SetLoadingIconColor(Color)
        LoadingIcon.ImageColor3 = Color
    end

    function Loading:SetCurrentStep(Step)
        Loading.CurrentStep = math.clamp(Step, 0, Loading.TotalSteps)

        local Progress = Loading.CurrentStep / Loading.TotalSteps
        TweenService:Create(SliderFill, Library.TweenInfo, { Size = UDim2.fromScale(Progress, 1) }):Play()

        ProgressLabel.Text = string.format("%d/%d", Loading.CurrentStep, Loading.TotalSteps)
    end

    function Loading:SetTotalSteps(Steps)
        Loading.TotalSteps = Steps
        Loading:SetCurrentStep(Loading.CurrentStep)
    end

    --// Size \\--
    function Loading:SetWindowHeight(Height)
        Loading.WindowHeight = Height
        Loading:UpdateLayout()
    end

    function Loading:SetWindowWidth(Width)
        Loading.WindowWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetContentWidth(Width)
        Loading.ContentWidth = Width
        Loading:UpdateLayout()
    end

    function Loading:SetSidebarWidth(Width)
        Loading.SidebarWidth = Width
        Loading:UpdateLayout()
    end

    --// Sidebar \\--
    function Loading:ShowSidebarPage(Bool)
        Loading.ShowSidebar = Bool
        Loading:UpdateLayout()
    end

    --// Error Page \\--
    function Loading:ShowErrorPage(Enabled)
        Loading.IsError = Enabled
        InnerContent.Visible = not Enabled
        ErrorFrame.Visible = Enabled

        if Loading.ShowSidebar then
            Loading:ShowSidebarPage(not Enabled)
        else
            Loading:UpdateLayout()
        end
    end

    function Loading:RecalculateErrorHeight()
        local TargetWidth = (Loading.ShowSidebar and Loading.ContentWidth or Loading.WindowWidth) - 30
        local _, ErrorY = Library:GetTextBounds(ErrorLabel.Text, Library.Scheme.Font, 14, TargetWidth)

        ErrorLabel.Size = UDim2.new(1, -30, 0, ErrorY)

        local HasButtons = ErrorButtonsHolder.Visible
        local RequiredHeight =
              49                        -- TopBar
            + 15                        -- Padding Top
            + 18                        -- Title Height
            + 6                         -- Padding between Title and Label
            + ErrorY                    -- Label Height
            + 15                        -- Padding between Label and Buttons
            + (HasButtons and 48 or 0)  -- Buttons Area

        Loading.WindowErrorHeight = RequiredHeight -- math.max(Loading.WindowHeight, RequiredHeight)
    end

    function Loading:SetErrorMessage(Text)
        ErrorLabel.Text = Text
        Loading:UpdateLayout()
    end

    function Loading:SetErrorButtons(Buttons)
        assert(typeof(Buttons) == "table", "Buttons must be a table")

        for _, button in ErrorButtonsHolder:GetChildren() do
            if button:IsA("Frame") then
                button:Destroy()
            end
        end

        local HasButtons = GetTableSize(Buttons) > 0
        ErrorButtonsHolder.Visible = HasButtons
        ErrorButtonsDivider.Visible = HasButtons

        for Idx, ButtonInfo in Buttons do
            local ButtonContainer = New("Frame", {
                BackgroundTransparency = 1,
                Size = UDim2.fromOffset(0, 26),
                Parent = ErrorButtonsHolder,
            })

            local BtnColor = "MainColor"
            local BtnOutline = "OutlineColor"
            local Variant = ButtonInfo.Variant or "Primary"

            if Variant == "Primary" then
                BtnColor = "FontColor"
                BtnOutline = "FontColor"
            elseif Variant == "Secondary" then
                BtnColor = "MainColor"
                BtnOutline = "OutlineColor"
            elseif Variant == "Destructive" then
                BtnColor = "DestructiveColor"
                BtnOutline = "DestructiveColor"
            elseif Variant == "Ghost" then
                BtnColor = "BackgroundColor"
                BtnOutline = "BackgroundColor"
            end

            local TextBtn = New("TextButton", {
                BackgroundColor3 = BtnColor,
                BorderColor3 = BtnOutline,
                Size = UDim2.fromOffset(0, 26),
                Text = "",
                AutoButtonColor = false,
                Parent = ButtonContainer,
            })
            Library:AddOutline(TextBtn)
            table.insert(
                Library.Corners,
                New("UICorner", {
                    CornerRadius = UDim.new(0, Library.CornerRadius),
                    Parent = TextBtn
                })
            )

            New("UIPadding", {
                PaddingLeft = UDim.new(0, 15),
                PaddingRight = UDim.new(0, 15),
                Parent = TextBtn,
            })

            local TextColor = Library.Scheme.FontColor
            if Variant == "Primary" then
                TextColor = Library.Scheme.BackgroundColor
            elseif Variant == "Destructive" then
                TextColor = Color3.new(1, 1, 1)
            end

            local BtnLabel = New("TextLabel", {
                BackgroundTransparency = 1,
                Size = UDim2.fromScale(1, 1),
                Text = ButtonInfo.Title or Idx,
                TextColor3 = TextColor,
                TextSize = 14,
                Parent = TextBtn,
            })

            local LabelX, _ = Library:GetTextBounds(BtnLabel.Text, Library.Scheme.Font, 14, 250)
            ButtonContainer.Size = UDim2.fromOffset(LabelX + 30, 26)
            TextBtn.Size = UDim2.fromOffset(LabelX + 30, 26)

            local ActiveColor = typeof(BtnColor) == "Color3" and BtnColor or Library.Scheme[BtnColor]
            local HoverColor = Variant == "Ghost" and Library.Scheme.MainColor or Library:GetBetterColor(ActiveColor, 10)

            TextBtn.MouseEnter:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = HoverColor
                }):Play()
            end)
            TextBtn.MouseLeave:Connect(function()
                TweenService:Create(TextBtn, Library.TweenInfo, {
                    BackgroundColor3 = ActiveColor
                }):Play()
            end)

            TextBtn.MouseButton1Click:Connect(function()
                if ButtonInfo.Callback then
                    ButtonInfo.Callback(Loading)
                end
            end)
        end

        Loading:UpdateLayout()
    end

    --// Destroy/Continue \\--
    function Loading:Destroy()
        if RotationTween then
            StopTween(RotationTween, true)
            RotationTween = nil
        end

        ScreenGui:Destroy()
        Loading.Destroyed = true
        Library.ActiveLoading = nil

        if Library.Toggle and Library.Toggled == false and Library.Unloaded ~= true then
            Library:Toggle(true)
        end
    end

    Loading.Continue = Loading.Destroy;

    if Library.Toggle and Library.Toggled and Library.Unloaded ~= true then
        Library:Toggle(false)
    end

    Loading:SetCurrentStep(Loading.CurrentStep)

    Library.ActiveLoading = Loading
    return Loading
end

--// Ported from white558_Library.lua: executor gate screen \--
function Library:CreateUnsupportedScreen(Info)
    Info = Info or {}

    --// Resolve the running executor's name
    local Executor = Info.Executor
    if not Executor and identifyexecutor then
        local Ok, Name = pcall(identifyexecutor)
        if Ok and typeof(Name) == "string" and Name ~= "" then
            Executor = Name
        end
    end
    Executor = Executor or "Unknown"

    --// Decide if this executor is unsupported. A Supported whitelist wins; else an
    --// Unsupported blocklist; with neither list the screen always shows (the caller
    --// already decided to gate). Matching is a case-insensitive substring test.
    local function Matches(List): boolean
        local Lower = string.lower(Executor)
        for _, Entry in List do
            if string.find(Lower, string.lower(tostring(Entry)), 1, true) then
                return true
            end
        end
        return false
    end

    local IsUnsupported
    if typeof(Info.Supported) == "table" then
        IsUnsupported = not Matches(Info.Supported)
    elseif typeof(Info.Unsupported) == "table" then
        IsUnsupported = Matches(Info.Unsupported)
    else
        IsUnsupported = true
    end

    if not IsUnsupported then
        return nil
    end

    local Title = Info.Title or "Unsupported"

    --// Built-in localisation for the gate's own copy. Each entry translates the
    --// heading, the sub-line, the two default information points, and the
    --// language dropdown's own label. A caller-supplied Info.Information is shown
    --// verbatim (only the heading/sub-line re-translate on a language switch).
    local Languages = {
        {
            Name = "English",
            Heading = "%s is not supported",
            Subtitle = "This script does not support your current executor.",
            Language = "Language",
            Info = {
                "Your executor lacks the proper environment for support.",
                "Use another executor such as Potassium, Volt, Real, Opiumware, Delta, etc.",
            },
        },
        {
            Name = "Filipino",
            Heading = "Ang %s ay hindi suportado",
            Subtitle = "Hindi sinusuportahan ng script na ito ang iyong kasalukuyang executor.",
            Language = "Wika",
            Info = {
                "Ang iyong executor ay walang wastong kapaligiran para sa suporta.",
                "Gumamit ng ibang executor tulad ng Potassium, Volt, Real, Opiumware, Delta, atbp.",
            },
        },
        {
            Name = "Tiếng Việt",
            Heading = "%s không được hỗ trợ",
            Subtitle = "Tập lệnh này không hỗ trợ trình thực thi hiện tại của bạn.",
            Language = "Ngôn ngữ",
            Info = {
                "Trình thực thi của bạn thiếu môi trường phù hợp để được hỗ trợ.",
                "Hãy dùng trình thực thi khác như Potassium, Volt, Real, Opiumware, Delta, v.v.",
            },
        },
        {
            Name = "Bahasa Indonesia",
            Heading = "%s tidak didukung",
            Subtitle = "Skrip ini tidak mendukung executor Anda saat ini.",
            Language = "Bahasa",
            Info = {
                "Executor Anda tidak memiliki lingkungan yang tepat untuk didukung.",
                "Gunakan executor lain seperti Potassium, Volt, Real, Opiumware, Delta, dll.",
            },
        },
        {
            Name = "Русский",
            Heading = "%s не поддерживается",
            Subtitle = "Этот скрипт не поддерживает ваш текущий исполнитель.",
            Language = "Язык",
            Info = {
                "В вашем исполнителе отсутствует нужная среда для поддержки.",
                "Используйте другой исполнитель, например Potassium, Volt, Real, Opiumware, Delta и т. д.",
            },
        },
        {
            Name = "ไทย",
            Heading = "ไม่รองรับ %s",
            Subtitle = "สคริปต์นี้ไม่รองรับ executor ปัจจุบันของคุณ",
            Language = "ภาษา",
            Info = {
                "executor ของคุณไม่มีสภาพแวดล้อมที่เหมาะสมสำหรับการรองรับ",
                "ใช้ executor อื่น เช่น Potassium, Volt, Real, Opiumware, Delta ฯลฯ",
            },
        },
        {
            Name = "Deutsch",
            Heading = "%s wird nicht unterstützt",
            Subtitle = "Dieses Skript unterstützt deinen aktuellen Executor nicht.",
            Language = "Sprache",
            Info = {
                "Deinem Executor fehlt die passende Umgebung für Unterstützung.",
                "Verwende einen anderen Executor wie Potassium, Volt, Real, Opiumware, Delta usw.",
            },
        },
    }

    local LangByName = {}
    local LangNames = {}
    for _, Lang in Languages do
        LangByName[Lang.Name] = Lang
        table.insert(LangNames, Lang.Name)
    end

    --// A caller-supplied Information overrides the localised default points; the
    --// language switch then only re-translates the heading and sub-line.
    local CustomInformation = Info.Information

    --// Build a real, locked-down Obsidian window (fixed size, non-resizable,
    --// single-purpose) the same way the key-system window spawns, rather than a
    --// hand-built ScreenGui. Footer defaults to the normal UI's footer.
    local Window = Library:CreateWindow({
        Title = Title,
        Icon = Info.Icon,
        Footer = Info.Footer ~= nil and Info.Footer or Library.Footer,
        --// Chrome inherits from the real script so the gate matches its look;
        --// colours come from the active Library.Scheme (set the theme first).
        Font = Info.Font,
        CornerRadius = Info.CornerRadius,
        Size = UDim2.fromOffset(660, 320),
        Center = true,
        AutoShow = true,
        Resizable = false,
        EnableSidebarResize = false,
        Minimizable = false,
        DisableSearch = true,
        DisableNotificationBell = true,
        ShowCustomCursor = false,
        AlwaysOnTop = Info.AlwaysOnTop == true,
    })

    local Tab = Window:AddTab({ Name = "Unsupported", Icon = "shield-alert" })

    --// Heading: executor name + "not supported", plus the language picker
    local Heading = Tab:AddLeftGroupbox("Executor", "shield-alert")
    local HeadingLabel = Heading:AddLabel({ Text = "", DoesWrap = true })
    local SubtitleLabel = Heading:AddLabel({ Text = "", DoesWrap = true })
    local LanguageDropdown = Heading:AddDropdown("UnsupportedLanguage", {
        Text = "Language",
        Values = LangNames,
        Default = 1,
    })

    --// Information: the numbered points (localised default, or verbatim custom)
    local InfoBox = Tab:AddRightGroupbox("Information", "info")
    local DefaultInfoLabels = {}
    if CustomInformation then
        for Index, Entry in CustomInformation do
            local EntryTitle, EntryText
            if typeof(Entry) == "table" then
                EntryTitle, EntryText = Entry.Title, Entry.Text or ""
            else
                EntryText = tostring(Entry)
            end

            if EntryTitle and EntryTitle ~= "" then
                InfoBox:AddLabel({ Text = string.format("%d. %s", Index, EntryTitle), DoesWrap = true })
                InfoBox:AddLabel({ Text = EntryText, DoesWrap = true })
            else
                InfoBox:AddLabel({ Text = string.format("%d. %s", Index, EntryText), DoesWrap = true })
            end
        end
    else
        --// Two localised points, retranslated when the language changes
        for Index = 1, 2 do
            DefaultInfoLabels[Index] = InfoBox:AddLabel({ Text = "", DoesWrap = true })
        end
    end

    --// Apply a language to every localised string in the window
    local function ApplyLanguage(Name)
        local Lang = LangByName[Name] or Languages[1]
        HeadingLabel:SetText(string.format(Lang.Heading, Executor))
        SubtitleLabel:SetText(Lang.Subtitle)
        LanguageDropdown:SetText(Lang.Language)
        if not CustomInformation then
            for Index, Label in DefaultInfoLabels do
                Label:SetText(string.format("%d. %s", Index, Lang.Info[Index] or ""))
            end
        end
    end

    LanguageDropdown:OnChanged(function(Value)
        ApplyLanguage(Value)
    end)
    ApplyLanguage("English")

    local Screen = { Destroyed = false, Executor = Executor, Window = Window }

    function Screen:Destroy()
        if Screen.Destroyed then
            return
        end
        Screen.Destroyed = true
        if Library.Unload then
            Library:Unload()
        end
    end

    return Screen
end

local function OnPlayerChange()
    if Library.Unloaded then
        return
    end

    local PlayerList, ExcludedPlayerList = GetPlayers(), GetPlayers(true)
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Player" then
            Dropdown:SetValues(Dropdown.ExcludeLocalPlayer and ExcludedPlayerList or PlayerList)
        end
    end
end

local function OnTeamChange()
    if Library.Unloaded then
        return
    end

    local TeamList = GetTeams()
    for _, Dropdown in Options do
        if Dropdown.Type == "Dropdown" and Dropdown.SpecialType == "Team" then
            Dropdown:SetValues(TeamList)
        end
    end
end

Library:GiveSignal(Players.PlayerAdded:Connect(OnPlayerChange))
Library:GiveSignal(Players.PlayerRemoving:Connect(OnPlayerChange))

Library:GiveSignal(Teams.ChildAdded:Connect(OnTeamChange))
Library:GiveSignal(Teams.ChildRemoved:Connect(OnTeamChange))

function Library:Unload()
    Library.Unloaded = true
    --// Drop any deferred callbacks so they don't run after the unload
    Library.SplashReadyQueue = {}

    --// Disconnect connections
    for Index = #Library.Signals, 1, -1 do
        local Connection = table.remove(Library.Signals, Index)

        if Connection and Connection.Connected then
            Connection:Disconnect()
        end
    end

    --// Run Unload Callbacks
    for _ = 1, #Library.UnloadSignals do
        local Callback = table.remove(Library.UnloadSignals, 1)

        if Callback then
            Library:SafeCallback(Callback)
        end
    end

    --// Destroy elements
    for Index = #Library.Tabs, 1, -1 do
        local Tab = table.remove(Library.Tabs, Index)

        if Tab and Tab.Destroy then
            Library:SafeCallback(Tab.Destroy, Tab)
        end
    end

    for Index = #Tooltips, 1, -1 do
        local Tooltip = table.remove(Tooltips, Index)

        if Tooltip and Tooltip.Destroy then
            Library:SafeCallback(Tooltip.Destroy, Tooltip)
        end
    end

    if Library.ActiveLoading then
        Library.ActiveLoading:Destroy()
    end

    if ScreenGui then
        ScreenGui:Destroy()
    end

    --// Clear tables
    table.clear(Library.Registry)

    table.clear(Options)
    table.clear(Toggles)
    table.clear(Buttons)
    table.clear(Labels)
    table.clear(Tooltips)

    table.clear(Library.Tabs)
    table.clear(Library.TabButtons)

    table.clear(Library.Scales)
    table.clear(Library.ScalesOffset)

    table.clear(Library.Corners)
    table.clear(Library.SpecificCorners)
    table.clear(Library.PillCorners)
    table.clear(Library.ContextMenus)

    table.clear(Library.Notifications)
    table.clear(Library.NotificationHistory)
    table.clear(Library.Popups)
    table.clear(Library.Dialogues)
    table.clear(Library.DraggableElements)
    table.clear(Library.KeybindToggles)
    table.clear(Library.DependencyBoxes)

    table.clear(TransparencyCache)
    table.clear(ActiveTabTweens)

    Library.Toggle = function(...) end
    Library.ScreenGui = nil
    Library.Floats = nil
    Library.Overlay = nil
    Library.WindowContainer = nil
    Library.KeybindFrame = nil
    Library.KeybindContainer = nil

    getgenv().Library = nil
end


--// ============================================================ \\--
--// doihi custom extensions (merged: preserved from doihi_Library.lua)
--// Remote base: https://raw.githubusercontent.com/deividcomsono/Obsidian/refs/heads/main/Library.lua
--// This block is ADDITIVE only. It never overwrites remote functions.
--// It restores doihi-only APIs on top of the full remote feature set.
--// ============================================================ \\--

do
    --// 1. Library fields missing in remote base \\--
    if Library.BackgroundTargets == nil then
        Library.BackgroundTargets = {}
    end
    Library.Scheme.BackgroundImageEnabled = Library.Scheme.BackgroundImageEnabled or false
    if Library.Scheme.BackgroundImage == nil then
        Library.Scheme.BackgroundImage = ""
    end

    --// 2. Templates.Window extras (doihi defaults; remote template lacks these) \\--
    if typeof(Templates) == "table" and typeof(Templates.Window) == "table" then
        if Templates.Window.BackgroundImage == nil then Templates.Window.BackgroundImage = "" end
        if Templates.Window.CornerElements == nil then Templates.Window.CornerElements = true end
        if Templates.Window.CornerRadius == nil then Templates.Window.CornerRadius = 4 end
    end
end

--// 4. Library:GetCustomImage (doihi-only; remote has GetCustomIcon but not GetCustomImage) \\--
if Library.GetCustomImage == nil then
    function Library:GetCustomImage(Image: string): any
        if not Image then
            return ""
        end

        if tonumber(Image) then
            Image = string.format("rbxassetid://%s", tostring(Image))
        end

        local CustomImage = typeof(Image) == "string" and (Image:match("rbxasset") or Image:match("roblox%.com/asset/%?id="))
        if CustomImage then
            return {
                Url = Image,
                Custom = true,
            }
        end

        --// Support direct image URLs (png/jpg links)
        if typeof(Image) == "string" and Image:match("^https?://") then
            return {
                Url = Image,
                Custom = true,
            }
        end

        return ""
    end
end

--// 5. Library:AddDraggableIconButton (doihi-only; remote has AddDraggableImageButton instead - keep both) \\--
if Library.AddDraggableIconButton == nil then
    function Library:AddDraggableIconButton(Icon: string, Func, ExcludeScaling: boolean?)
        local Table = {}

        local Button = New("TextButton", {
            BackgroundColor3 = "BackgroundColor",
            Position = UDim2.fromOffset(6, 6),
            Size = UDim2.fromOffset(32, 32),
            Text = "",
            TextSize = 16,
            ZIndex = 10,
            Parent = ScreenGui,
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius),
                Parent = Button,
            })
        )
        if not ExcludeScaling then
            table.insert(
                Library.Scales,
                New("UIScale", {
                    Parent = Button,
                })
            )
        end
        Library:AddOutline(Button)

        local ButtonImage = New("ImageLabel", {
            BackgroundTransparency = 1,
            Position = UDim2.fromOffset(2, 2),
            Size = UDim2.new(1, -4, 1, -4),
            ZIndex = 11,
            Parent = Button
        })
        table.insert(
            Library.Corners,
            New("UICorner", {
                CornerRadius = UDim.new(0, Library.CornerRadius / 2),
                Parent = ButtonImage,
            })
        )

        Button.MouseButton1Click:Connect(function()
            Library:SafeCallback(Func, Table)
        end)
        Library:MakeDraggable(Button, Button, true)

        Table.Button = Button

        function Table:SetIcon(Image: string)
            local Resolved = Library:GetCustomIcon(Image)
            assert(Resolved, "Image must be a valid Roblox asset or a valid URL or a valid lucide icon.")

            ButtonImage.Image = Resolved.Url
            ButtonImage.ImageRectOffset = Resolved.ImageRectOffset
            ButtonImage.ImageRectSize = Resolved.ImageRectSize
        end
        Table:SetIcon(Icon)

        return Table
    end
end

--// 7. doihi visual overlay APIs (lazy-creating; work on remote base without its overlays) \\--
do
    local function EnsureMainFrame()
        if Library.Window and Library.Window.MainFrame then
            return Library.Window.MainFrame
        end
        return nil
    end

    local function EnsureBackgroundImage()
        if Library.Window and Library.Window.BackgroundImage and typeof(Library.Window.BackgroundImage) == "Instance" then
            return Library.Window.BackgroundImage
        end
        local main = EnsureMainFrame()
        if not main then return nil end
        local ok, img = pcall(function()
            local bg = New("ImageLabel", {
                Image = Library.Scheme.BackgroundImage or "",
                Position = UDim2.fromScale(0, 0),
                Size = UDim2.fromScale(1, 1),
                ScaleType = Enum.ScaleType.Stretch,
                ZIndex = 0,
                BackgroundTransparency = 1,
                ImageTransparency = 0,
                Visible = Library.Scheme.BackgroundImageEnabled or false,
                Parent = main,
            })
            if Library.Window then
                Library.Window.BackgroundImage = bg
            end
            return bg
        end)
        if ok then return img end
        return nil
    end

    if Library.SetBackgroundImageEnabled == nil then
        function Library:SetBackgroundImageEnabled(State: boolean)
            assert(typeof(State) == "boolean", "Expected boolean for State, got: " .. typeof(State))
            self.Scheme.BackgroundImageEnabled = State
            local bgImage = EnsureBackgroundImage()
            if not bgImage then return end
            bgImage.Visible = State
            -- パネル/枠の透明度はいじらない。
            -- (旧: ONでパネルを0.9透過させており、選んだ BackgroundColor が滲んで見えていた)
            -- 透明度の制御は呼び出し側のUIが自前で行う。
            self:UpdateColorsUsingRegistry()
        end
    end

    if Library.SetBackgroundImage == nil then
        function Library:SetBackgroundImage(Image: string | number)
            assert(typeof(Image) == "string" or typeof(Image) == "number", "Expected string/number for Image, got: " .. typeof(Image))

            local resolved = Library:GetCustomImage(Image)
            local url = (typeof(resolved) == "table" and resolved.Url) or tostring(Image)

            self.Scheme.BackgroundImage = url
            local bgImage = EnsureBackgroundImage()
            if not bgImage then return end
            bgImage.Image = url
            bgImage.ImageRectOffset = Vector2.zero
            bgImage.ImageRectSize = Vector2.zero
            -- 透明度はいじらない (呼び出し側のUIが自前で制御する)
            self:UpdateColorsUsingRegistry()
        end
    end
end

--// 8. CreateWindow wrapper: inject doihi Window methods + honour BackgroundImage options \\--
do
    local OriginalCreateWindow = Library.CreateWindow
    if OriginalCreateWindow then
        function Library:CreateWindow(WindowInfo)
            WindowInfo = WindowInfo or {}
            --// Back-compat aliases (doihi option names -> remote/current behaviour) \\--
            if WindowInfo.Compact ~= nil and WindowInfo.SidebarCompacted == nil then
                WindowInfo.SidebarCompacted = WindowInfo.Compact
            end
            local Window = OriginalCreateWindow(self, WindowInfo)
            if Window then
                if Window.SetBackgroundImageEnabled == nil then
                    function Window:SetBackgroundImageEnabled(State: boolean)
                        return Library:SetBackgroundImageEnabled(State)
                    end
                end
                if Window.SetBackgroundImage == nil then
                    function Window:SetBackgroundImage(Image: string)
                        return Library:SetBackgroundImage(Image)
                    end
                end
                --// AddSpecialTab compat: delegate to AddTab (remote tab system) \\--
                if Window.AddSpecialTab == nil and Window.AddTab ~= nil then
                    function Window:AddSpecialTab(...)
                        local Name, Icon, Description = nil, nil, nil
                        if select("#", ...) == 1 and typeof(...) == "table" then
                            local Info = select(1, ...)
                            Name = Info.Name or "Tab"
                            Icon = Info.Icon
                            Description = Info.Description or "No Description"
                        else
                            Name = select(1, ...) or "Tab"
                            Icon = select(2, ...)
                            Description = select(3, ...) or "No Description"
                        end
                        return Window:AddTab(Name, Icon, Description)
                    end
                end
                --// Apply initial doihi visual options if caller passed them \\--
                pcall(function()
                    if WindowInfo.BackgroundImage and WindowInfo.BackgroundImage ~= "" then
                        Library:SetBackgroundImage(WindowInfo.BackgroundImage)
                        Library:SetBackgroundImageEnabled(true)
                    end
                end)
            end
            return Window
        end
    end
end

--// 9. Groupbox:Toggle compat note -- remote uses :SetCollapsed/:ToggleCollapsed.
--// (No overwrite: if a future Groupbox instance lacks Toggle, callers can use ToggleCollapsed instead.)
--// 10. Dropdown:AddButton/:Filter compat note -- remote uses pooled list + drag-select (:RefreshPool, :SetDragSelect).
--// (No overwrite to avoid breaking remote internals.)


--// Convenience: delegate sidebar width to the active window (if any)
if Library.SetSidebarWidth == nil then
    function Library:SetSidebarWidth(Width)
        if Library.Window and Library.Window.SetSidebarWidth then
            return Library.Window:SetSidebarWidth(Width)
        end
    end
end

getgenv().Library = Library
return Library
