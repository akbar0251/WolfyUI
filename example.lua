--[[
    Contoh pakai WolfyUI — jalankan file ini di executor.
    Pola loadstring pakai ?t=os.time() supaya tidak ketarik cache GitHub.
]]

print("[WolfyUI] mulai loadstring library...")
local okLib, WolfyUI = pcall(function()
    return loadstring(game:HttpGet(
        "https://raw.githubusercontent.com/akbar0251/WolfyUI/refs/heads/main/wolfy.lua?t=" .. tostring(os.time())
    ))()
end)
if not okLib or not WolfyUI then
    warn("[WolfyUI] GAGAL loadstring library:", tostring(WolfyUI))
    return
end
print("[WolfyUI] library OK:", WolfyUI)

local ExecutorName = (identifyexecutor and identifyexecutor()) or "Unknown"

local Window = WolfyUI:CreateWindow({
    Title                       = "WOLFY",
    Icon                        = "rbxassetid://130824958223452",
    Author                      = "Drag Drive Simulator",
    Transparent                 = true,
    Background                  = "rbxassetid://127295801178451",
    BackgroundImageTransparency = 0.65,
    SideBarWidth                = 165,
    HideSearchBar               = false,
})

print("[WolfyUI] window berhasil dibuat:", Window)
Window:Tag({ Title = "Premium | v0.1", Color = Color3.fromRGB(45, 45, 52), Radius = 999 })
Window:Tag({ Title = "Executor: " .. tostring(ExecutorName), Color = Color3.fromRGB(45, 45, 52), Radius = 999 })

-- Open button bawaan dimatikan; floating toggle custom 44x44 (di kiri layar) yang dipakai.
Window:EditOpenButton({ Enabled = false })

local MainTab = Window:Tab({ Title = "Main", Icon = "home" })
local PlayerTab = Window:Tab({ Title = "Player", Icon = "user" })

local FarmSec = MainTab:Section({ Title = "Auto Farm", Opened = true })

FarmSec:Toggle({
    Title = "Auto RideGO",
    Desc  = "Otomatis ambil dan selesaikan order penumpang",
    Value = false,
    Callback = function(v)
        WolfyUI:Notify({ Title = "Auto RideGO", Content = v and "Aktif" or "Nonaktif", Duration = 2 })
    end,
})

FarmSec:Dropdown({
    Title  = "Pilih Pekerjaan",
    Desc   = "Pilih rute duty yang dijalankan",
    Values = { "RideGO", "Courier", "Barista", "Office" },
    Value  = "RideGO",
    Callback = function(val)
        print("Job:", val)
    end,
})

FarmSec:Input({
    Title       = "Fly Height",
    Desc        = "Ketinggian terbang kendaraan (studs)",
    Placeholder = "15",
    Value       = "15",
    Numeric     = true,
    Callback = function(val)
        print("Height:", val)
    end,
})

-- Hierarchy WindUI asli: Window:Section (grup di sidebar) -> Section:Tab, elemen langsung di Tab.
local ElementsSection = Window:Section({ Title = "Elements" })
local DemoTab = ElementsSection:Tab({ Title = "Semua Elemen", Icon = "star" })

DemoTab:Slider({
    Title = "Slider", Desc = "Value tabel {Min, Max, Default}", Width = 160, Step = 1,
    Value = { Min = 0, Max = 200, Default = 100 },
    Callback = function(v) print("Slider:", v) end,
})
DemoTab:Space()
DemoTab:Colorpicker({
    Title = "Warna", Default = Color3.fromHex("#30ff6a"),
    Callback = function(c) print("Color:", c) end,
})
DemoTab:Space()
DemoTab:Keybind({
    Title = "Toggle UI", Desc = "Tekan key ini buat buka/tutup", Value = "G",
    Callback = function(k) Window:SetToggleKey(Enum.KeyCode[k]) end,
})
DemoTab:ProgressBar({ Title = "Loading", Value = { Min = 0, Max = 100, Default = 40 } })
DemoTab:Divider()
DemoTab:Code({ Title = "Contoh", Code = "print('halo dari WolfyUI')", Height = 48 })
DemoTab:Space()
DemoTab:Image({ Image = "rbxassetid://127295801178451", AspectRatio = "16:9", Radius = 9 })

WolfyUI:SetTheme("dark")
MainTab:Select()
print("[WolfyUI] contoh selesai - window harusnya sudah kelihatan di layar")
