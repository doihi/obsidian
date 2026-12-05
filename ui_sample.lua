-- ============================================================
-- UI サンプル
-- doihi/obsidian の Library.lua を読み込んでからサンプルUIを構築します。
-- すでにライブラリが読み込まれている場合はそれを使います。
-- 使い方: このスクリプトを実行するだけです。
-- 必要なもの: game:HttpGet と loadstring (または load)
-- ============================================================

local Library = (getgenv and getgenv().Library) or (shared and shared.Library)

if not Library then
    assert(game.HttpGet, "game:HttpGet が使えません。エグゼキュータで実行してください")

    local URL = "https://raw.githubusercontent.com/doihi/obsidian/main/Library.lua"
    local Source = game:HttpGet(URL)
    local Loader = loadstring or load

    assert(Loader, "loadstring / load が使えません")

    Loader(Source)()

    Library = (getgenv and getgenv().Library) or (shared and shared.Library)
end

assert(Library ~= nil, "ライブラリの読み込みに失敗しました")

local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer

--// ---------- ウィンドウ ----------
local Window = Library:CreateWindow({
    Title = "Sample Hub",
    Footer = "sample build",
    Icon = "layers",
    Size = UDim2.fromOffset(720, 600),
    Center = true,
    CornerRadius = 8,
    ToggleKeybind = Enum.KeyCode.RightControl,
    Minimizable = true,
    Resizable = true,

    --// 選択中タブのアイコン下に横バーを表示する
    TabButtonsStyle = {
        Indicator = true,
        IndicatorOrientation = "horizontal",
        IndicatorWidth = 2,
        IndicatorHeight = 20,
    },
})

--// タイトル横のタグ
Window:AddTag({ Text = "v1.0", Color = "AccentColor" })

--// 左下のユーザーパネル
--// 旧バージョンの Library.lua では内部エラーになるため保護しています
local ProfileOk, ProfileErr = pcall(Window.SetUserProfile, Window, {
    UserId = LocalPlayer.UserId,
    Name = LocalPlayer.Name,
    Status = "ACTIVE",
})
if not ProfileOk then
    warn("ユーザーパネルを作成できませんでした: " .. tostring(ProfileErr))
end

--// ---------- タブ ----------
local Home = Window:AddTab({
    Name = "Home",
    Icon = "house",
    Description = "概要と通知",
})
local Visuals = Window:AddTab({
    Name = "Visuals",
    Icon = "eye",
    Description = "サブタブとタブボックスの例",
})
local Misc = Window:AddTab({
    Name = "Misc",
    Icon = "settings",
    Description = "依存関係と入力の例",
})

-- ============================================================
-- Home タブ
-- ============================================================
local General = Home:AddLeftGroupbox("General", "info")

General:AddLabel("このサンプルはUIライブラリの主な要素を一通り使います。", true)
General:AddLabel({ Text = "バッジ付きラベル", Badge = "NEW" })
General:AddDivider("操作")

General:AddButton("通知を表示", function()
    Library:Notify({
        Title = "通知",
        Description = "通知のサンプルです",
        Time = 4,
        Icon = "bell",
    })
end)

General:AddButton({
    Text = "ポップアップを表示",
    Func = function()
        Library:ShowPopup({
            Title = "Popup",
            Description = "ポップアップのサンプルです",
            Icon = "message-square",
            Time = 5,
        })
    end,
})

local Settings = Home:AddRightGroupbox("Settings", "sliders")

Settings:AddToggle("Enabled", {
    Text = "機能を有効化",
    Default = true,
    Callback = function(Value)
        print("Toggle:", Value)
    end,
})

Settings:AddSlider("Speed", {
    Text = "速度",
    Min = 0,
    Max = 100,
    Default = 25,
    Suffix = "%",
    Callback = function(Value)
        print("Slider:", Value)
    end,
})

Settings:AddDropdown("Mode", {
    Text = "モード",
    Values = { "A", "B", "C" },
    Default = "A",
    Multi = false,
})

Settings:AddDropdown("Tags", {
    Text = "複数選択",
    Values = { "Alpha", "Beta", "Gamma" },
    Default = { "Alpha" },
    Multi = true,
})

Settings:AddInput("Name", {
    Text = "名前",
    Default = "",
    Placeholder = "入力してください",
    Finished = true,
})

local Keys = Home:AddRightGroupbox("Keybinds", "keyboard")

Keys:AddKeyPicker("AimKey", {
    Text = "エイムキー",
    Default = "Q",
    Mode = "Hold",
    Modes = { "Hold", "Toggle" },
})

Keys:AddColorPicker("Accent", {
    Default = Color3.fromRGB(140, 120, 255),
    Callback = function(Color)
        print("Color:", Color)
    end,
})

-- ============================================================
-- Visuals タブ (サブタブ)
-- ============================================================
local SubA = Visuals:AddSubTab("Sub A", "star")
local SubB = Visuals:AddSubTab("Sub B", "moon")

--// サブタブバーの並び (Left / Center / Right)
Visuals:SetSubTabAlignment("Center")

local SubAGroup = SubA:AddLeftGroupbox("Sub A", "star")
SubAGroup:AddLabel("サブタブAの中身です。")
SubAGroup:AddToggle("SubAToggle", { Text = "サブタブ内トグル", Default = false })

local SubBGroup = SubB:AddRightGroupbox("Sub B", "moon")
SubBGroup:AddLabel("サブタブBの中身です。")
SubBGroup:AddSlider("SubBSlider", { Text = "サブタブ内スライダー", Min = 0, Max = 10, Default = 5 })

-- ============================================================
-- Misc タブ
-- ============================================================
local Tabbox = Misc:AddLeftTabbox("Tabbox")

local TabOne = Tabbox:AddTab("Tab 1", "star")
TabOne:AddToggle("TabboxToggle", { Text = "タブ内トグル", Default = false })
TabOne:AddSlider("TabboxSlider", { Text = "タブ内スライダー", Min = 0, Max = 10, Default = 5 })

local TabTwo = Tabbox:AddTab("Tab 2", "moon")
TabTwo:AddLabel("2つ目のタブです。")

--// 依存関係: トグルがONのときだけ表示されるボックス
local DepGroup = Misc:AddRightGroupbox("Dependencies", "git-branch")

local EnableDeps = DepGroup:AddToggle("UseDeps", {
    Text = "依存機能を使う",
    Default = true,
})

local Depbox = DepGroup:AddDependencyBox()
Depbox:AddSlider("DepSlider", {
    Text = "依存スライダー",
    Min = 0,
    Max = 100,
    Default = 50,
})
Depbox:SetupDependencies({
    { EnableDeps, true },
})

--// ---------- 終了時の処理 ----------
Library:OnUnload(function()
    print("UI unloaded")
end)
