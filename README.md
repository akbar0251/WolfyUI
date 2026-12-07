# WolfyUI

UI Library Roblox (Luau) dengan tampilan **Obsidian Glass / WindUI** yang ringan, bersih, dan anti-crash untuk executor mobile (Delta) maupun PC. Dibangun murni menggunakan `Instance` native Roblox tanpa ketergantungan eksternal dan tanpa loop per-frame.

## Cara Pakai

Gunakan parameter `?t=os.time()` agar executor selalu mengambil versi terbaru dari GitHub tanpa tertahan cache:

```lua
local WolfyUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/akbar0251/WolfyUI/refs/heads/main/wolfy.lua?t=" .. tostring(os.time())
))()

local ExecutorName = (identifyexecutor and identifyexecutor()) or "Unknown"

local Window = WolfyUI:CreateWindow({
    Title                       = "WOLFY",
    Icon                        = "rbxassetid://130824958223452",
    Author                      = "Game Name",
    Transparent                 = true,
    Background                  = "rbxassetid://127295801178451",
    BackgroundImageTransparency = 0.65,
    SideBarWidth                = 165,
    HideSearchBar               = false,
    Resizable                   = true,
})

Window:Tag({ Title = "Premium | v1.0", Color = Color3.fromRGB(45, 45, 52), Radius = 999 })
Window:Tag({ Title = "Executor: " .. tostring(ExecutorName), Color = Color3.fromRGB(45, 45, 52), Radius = 999 })
```

File `wolfy.lua` juga bisa di-execute mentah (tanpa `CreateWindow` setelahnya) — window tes akan muncul otomatis. Kalau script kamu manggil `CreateWindow` sendiri, config kamulah yang dipakai.

Contoh lengkap seluruh elemen tersedia di [`example.lua`](example.lua).

## API & Komponen

### Tab, Sidebar Group & Section
```lua
local MainGroup = Window:Section({ Title = "Main" })
local MainTab   = MainGroup:Tab({ Title = "Dashboard", Icon = "home" })
Window:Divider()

local Sec = MainTab:Section({ Title = "Auto Farm", Opened = true })
```

### Elemen UI
```lua
-- Toggle
Sec:Toggle({
    Title = "Auto RideGO",
    Desc = "Otomatis ambil order penumpang",
    Value = false,
    Flag = "AutoRideGO",
    Callback = function(state) end,
})

-- Input (Teks & Numerik)
Sec:Input({
    Title = "Fly Height",
    Desc = "Ketinggian terbang (studs)",
    Placeholder = "15",
    Value = "15",
    Numeric = true,
    Flag = "FlyHeight",
    Callback = function(val) end,
})

-- Dropdown (Single, Multi-Select, & Auto-Search jika > 6 item)
Sec:Dropdown({
    Title = "Pilih Pekerjaan",
    Values = { "RideGO", "Courier", "Barista", "Office", "Police" },
    Value = "RideGO",
    Flag = "SelectedJob",
    Callback = function(val) end,
})

Sec:Dropdown({
    Title = "Filter Target",
    Values = { "NPC", "Player", "Vehicle", "Chest" },
    Value = { "NPC" },
    Multi = true,
    Callback = function(selectedList) end,
})

-- Slider
Sec:Slider({
    Title = "WalkSpeed",
    Step = 1,
    Value = { Min = 16, Max = 200, Default = 16 },
    Callback = function(val) end,
})

-- Colorpicker (Preset Swatch + Ketik Hex / RGB langsung)
Sec:Colorpicker({
    Title = "ESP Color",
    Default = Color3.fromRGB(239, 68, 68),
    Callback = function(color) end,
})

-- Keybind
Sec:Keybind({
    Title = "Action Key",
    Value = "G",
    Callback = function(key) end,
})

-- Button, Paragraph, ProgressBar, Code, Image, Label, Group
Sec:Button({ Title = "Execute Action", Callback = function() end })
Sec:Paragraph({ Title = "Info", Desc = "Keterangan fitur" })
Sec:ProgressBar({ Title = "Progress", Value = { Min = 0, Max = 100, Default = 50 } })
Sec:Code({ Title = "Snippet", Code = "print('WOLFY')", Height = 46 })
Sec:Image({ Image = "rbxassetid://127295801178451", AspectRatio = "16:9", Radius = 9 })
Sec:Label({ Title = "Status: Ready" })
Sec:Space({ Columns = 2 })
Sec:Divider()

local Grp = Sec:Group()
Grp:Button({ Title = "Tombol Kiri", Callback = function() end })
Grp:Button({ Title = "Tombol Kanan", Callback = function() end })
```

### Kontrol Elemen, Dialog & Config Manual
```lua
-- Lock / Unlock elemen secara dinamis
local btn = Sec:Button({ Title = "VIP Teleport", Callback = function() end })
btn:Lock("Level 50+")
btn:Unlock()

-- Modal Confirmation Dialog
Window:Dialog({
    Title = "Konfirmasi",
    Content = "Lanjutkan tindakan ini?",
    Buttons = {
        { Title = "Batal" },
        { Title = "Ya", Variant = "Primary", Callback = function() end },
    },
})

-- Notifikasi Toast
WolfyUI:Notify({ Title = "WOLFY", Content = "Berhasil dijalankan", Duration = 3 })

-- Save / Load Config Manual (Tanpa Auto-Save)
WolfyUI:SaveConfig("WolfyHub", "slot1")
WolfyUI:LoadConfig("WolfyHub", "slot1")

-- Kontrol Window
Window:Toggle()
Window:Open()
Window:Close()
Window:SetScale(0.9)
Window:SetDraggable(true)
Window:SetToTheCenter()
Window:Destroy()
```

## Ikon Bawaan (`BuildIcon`)

Mendukung `rbxassetid://...` maupun 40+ ikon vektor presisi tanpa ketergantungan font eksternal:
`home`, `car`, `user`, `settings`, `zap`, `play`, `shield`, `map`, `eye`, `box`, `info`, `fish`, `anchor`, `sword`, `crosshair`, `skull`, `coins`, `crown`, `flame`, `rocket`, `wrench`, `trash`, `refresh`, `bell`, `lock`, `unlock`, `key`, `terminal`, `palette`, `gamepad`, `star`, `globe`.

## Lisensi

MIT License — bebas digunakan dan dimodifikasi.
