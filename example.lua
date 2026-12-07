local WolfyUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/akbar0251/WolfyUI/refs/heads/main/wolfy.lua?t=" .. tostring(os.time())
))()

local ExecutorName = "Unknown"
pcall(function()
    if identifyexecutor then
        local name = identifyexecutor()
        if name and name ~= "" then
            ExecutorName = tostring(name)
        end
    end
end)

local Window = WolfyUI:CreateWindow({
    Title                       = "WOLFY",
    Icon                        = "rbxassetid://130824958223452",
    Author                      = "Universal Glass UI",
    Transparent                 = true,
    Background                  = "rbxassetid://127295801178451",
    BackgroundImageTransparency = 0.65,
    SideBarWidth                = 165,
    HideSearchBar               = false,
    Resizable                   = true,
})

Window:Tag({
    Title  = "Premium | v1.0",
    Color  = Color3.fromRGB(45, 45, 52),
    Radius = 999,
})

Window:Tag({
    Title  = "Executor: " .. ExecutorName,
    Color  = Color3.fromRGB(45, 45, 52),
    Radius = 999,
})

-- Sidebar Grouping & Tabs
local MainGroup = Window:Section({ Title = "Main" })
local MainTab   = MainGroup:Tab({ Title = "Dashboard", Icon = "home" })
local DemoTab   = MainGroup:Tab({ Title = "Elements", Icon = "star" })

Window:Divider()

local SysGroup  = Window:Section({ Title = "System" })
local ConfigTab = SysGroup:Tab({ Title = "Config & UI", Icon = "settings" })

-- Tab 1: Dashboard
local InfoSec = MainTab:Section({ Title = "Overview", Opened = true })

InfoSec:Paragraph({
    Title = "WOLFY Glass UI",
    Desc  = "Library Luau mandiri dengan tampilan kaca gelap 1:1 WindUI, ringan dan stabil di executor mobile.",
})

local prog = InfoSec:ProgressBar({
    Title = "System Status",
    Value = { Min = 0, Max = 100, Default = 100 },
})

InfoSec:Toggle({
    Title    = "Auto Farm",
    Desc     = "Default mati saat startup agar aman dan anti-crash",
    Value    = false,
    Flag     = "DemoAutoFarm",
    Callback = function(v)
        WolfyUI:Notify({
            Title    = "Auto Farm",
            Content  = v and "Diaktifkan" or "Dimatikan",
            Duration = 2,
        })
    end,
})

local lockedBtn = InfoSec:Button({
    Title    = "VIP Feature",
    Desc     = "Contoh tombol yang dikunci secara dinamis",
    Callback = function()
        WolfyUI:Notify({ Title = "VIP", Content = "Fitur terbuka!", Duration = 2 })
    end,
})
lockedBtn:Lock("Locked")

InfoSec:Toggle({
    Title    = "Unlock VIP Feature",
    Value    = false,
    Callback = function(v)
        if v then lockedBtn:Unlock() else lockedBtn:Lock("Locked") end
    end,
})

-- Tab 2: Elements Showcase
local ElemSec = DemoTab:Section({ Title = "Input & Controls", Opened = true })

ElemSec:Input({
    Title       = "WalkSpeed",
    Desc        = "Input angka langsung",
    Placeholder = "16",
    Value       = "16",
    Numeric     = true,
    Flag        = "DemoWalkSpeed",
    Callback    = function(v)
        print("WalkSpeed:", v)
    end,
})

ElemSec:Slider({
    Title    = "JumpPower",
    Step     = 1,
    Value    = { Min = 50, Max = 200, Default = 50 },
    Flag     = "DemoJumpPower",
    Callback = function(v)
        print("JumpPower:", v)
    end,
})

ElemSec:Dropdown({
    Title    = "Pilih Mode",
    Desc     = "Auto-search aktif jika opsi > 6",
    Values   = { "Normal", "Fast", "Stealth", "Extreme", "AFK", "Custom", "Ultra" },
    Value    = "Normal",
    Flag     = "DemoMode",
    Callback = function(v)
        print("Mode:", v)
    end,
})

ElemSec:Dropdown({
    Title    = "Multi Target",
    Values   = { "NPC", "Player", "Vehicle", "Chest" },
    Value    = { "NPC" },
    Multi    = true,
    Flag     = "DemoTargets",
    Callback = function(list)
        print("Targets:", table.concat(list, ", "))
    end,
})

ElemSec:Colorpicker({
    Title    = "ESP Highlight Color",
    Desc     = "Pilih preset atau ketik Hex / RGB",
    Default  = Color3.fromRGB(239, 68, 68),
    Flag     = "DemoEspColor",
    Callback = function(col)
        print("Color:", col)
    end,
})

ElemSec:Keybind({
    Title    = "Action Keybind",
    Value    = "G",
    Flag     = "DemoKeybind",
    Callback = function(key)
        WolfyUI:Notify({ Title = "Keybind", Content = "Tombol " .. key .. " ditekan", Duration = 2 })
    end,
})

local MediaSec = DemoTab:Section({ Title = "Media & Layout", Opened = false })

MediaSec:Code({
    Title  = "Loadstring",
    Code   = 'local WolfyUI = loadstring(game:HttpGet("https://raw.githubusercontent.com/akbar0251/WolfyUI/refs/heads/main/wolfy.lua"))()',
    Height = 46,
})

MediaSec:Image({
    Image       = "rbxassetid://127295801178451",
    AspectRatio = "16:9",
    Radius      = 9,
})

local Grp = MediaSec:Group()
Grp:Button({
    Title    = "Progress 50%",
    Callback = function() prog:Set(50) end,
})
Grp:Button({
    Title    = "Progress 100%",
    Callback = function() prog:Set(100) end,
})

-- Tab 3: Config & Window Controls
local CfgSec = ConfigTab:Section({ Title = "Window & Config", Opened = true })

CfgSec:Input({
    Title       = "UI Scale",
    Desc        = "Skala tampilan window (0.65 - 1.35)",
    Placeholder = "1.0",
    Value       = "1.0",
    Numeric     = true,
    Callback    = function(v)
        Window:SetScale(tonumber(v) or 1)
    end,
})

CfgSec:Toggle({
    Title    = "Lock Window Drag",
    Desc     = "Kunci posisi window agar tidak tergeser",
    Value    = false,
    Callback = function(v)
        Window:SetDraggable(not v)
    end,
})

local CfgRow = CfgSec:Group()
CfgRow:Button({
    Title    = "Save Config",
    Callback = function()
        local ok = WolfyUI:SaveConfig("WolfyHub", "default")
        WolfyUI:Notify({
            Title    = "Config",
            Content  = ok and "Berhasil disimpan" or "Executor tidak support writefile",
            Duration = 2,
        })
    end,
})
CfgRow:Button({
    Title    = "Load Config",
    Callback = function()
        local ok = WolfyUI:LoadConfig("WolfyHub", "default")
        WolfyUI:Notify({
            Title    = "Config",
            Content  = ok and "Berhasil dimuat" or "File config belum ada",
            Duration = 2,
        })
    end,
})

CfgSec:Button({
    Title    = "Destroy UI",
    Desc     = "Tutup dan hapus seluruh menu dengan konfirmasi",
    Callback = function()
        Window:Dialog({
            Title   = "Destroy UI",
            Content = "Yakin ingin menghapus tampilan WOLFY dari layar?",
            Buttons = {
                { Title = "Batal" },
                { Title = "Hapus", Variant = "Primary", Callback = function() Window:Destroy() end },
            },
        })
    end,
})

WolfyUI:SetTheme("dark")
MainTab:Select()
