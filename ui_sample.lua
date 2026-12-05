-- ============================================================
-- UI サンプル
-- doihi/obsidian の Library.lua を読み込んでからサンプルUIを構築します。
-- 使い方: このスクリプトを実行するだけです。
-- 必要なもの: game:HttpGet と loadstring (または load)
-- ============================================================

local Library

do
    local URL = "https://raw.githubusercontent.com/doihi/obsidian/main/Library.lua"
    local Source = game:HttpGet(URL)
    local Loader = loadstring or load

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
Window:SetUserProfile({
    UserId = LocalPlayer.UserId,
    Name = LocalPlayer.Name,
    Status = "ACTIVE",
})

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
