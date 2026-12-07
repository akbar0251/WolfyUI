# WolfyUI

UI Roblox (Luau) bergaya **WOLFY glass / WindUI** — sidebar ramping + search bar, pill badge di topbar, window glass transparan, floating toggle — tapi **native Roblox murni, tanpa WindUI**.

Kenapa dibuat: WindUI di-load lewat `HttpGet` dan berat (ribuan instance + banyak tween), sering bikin crash terutama di HP / executor lemah. WolfyUI cuma satu file (`WOLFY`), tanpa loop per-frame.

## Cara pakai

File `wolfy.lua` adalah **library**: di-loadstring dia mengembalikan tabel API `WolfyUI`. UI muncul setelah `CreateWindow` dipanggil — tapi kalau file ini di-execute **mentah** (tanpa `CreateWindow` setelahnya), window tes otomatis muncul sendiri frame berikutnya. Pakai `?t=os.time()` di URL supaya tidak ketarik cache GitHub:

```lua
local WolfyUI = loadstring(game:HttpGet(
    "https://raw.githubusercontent.com/akbar0251/WolfyUI/refs/heads/main/wolfy.lua?t=" .. tostring(os.time())
))()

local Window = WolfyUI:CreateWindow({
    Title                       = "WOLFY",   -- ganti nama hub kamu di sini
    Icon                        = "rbxassetid://130824958223452",
    Author                      = "Game Name",
    Transparent                 = true,
    Background                  = "rbxassetid://127295801178451",
    BackgroundImageTransparency = 0.65,
    SideBarWidth                = 165,
    HideSearchBar               = false,
    -- Opsional (default persis template):
    -- MinSize = Vector2.new(460, 290), MaxSize = Vector2.new(860, 560),
    -- Resizable = true, ScrollBarEnabled = true, Theme = "Dark",
})
```

Contoh lengkap yang bisa langsung dijalankan ada di [`example.lua`](example.lua).

## API

```lua
-- Pill di topbar (manual, sesuai WindUI)
Window:Tag({ Title = "Premium | v0.1", Color = Color3.fromRGB(45, 45, 52), Radius = 999 })
Window:Tag({ Title = "Executor: " .. ExecutorName, Color = Color3.fromRGB(45, 45, 52), Radius = 999 })

-- Tab & section
local MainTab = Window:Tab({ Title = "Main", Icon = "home" })
local Sec = MainTab:Section({ Title = "Auto Farm", Opened = true })

-- Elemen (Desc = teks kecil di bawah judul, Value = nilai awal)
Sec:Toggle({
    Title = "Auto RideGO", Desc = "Otomatis ambil order penumpang", Value = false,
    Callback = function(v) end,
})
Sec:Dropdown({
    Title = "Pilih Pekerjaan", Desc = "Pilih rute duty",
    Values = { "RideGO", "Courier", "Barista", "Office" }, Value = "RideGO",
    Callback = function(val) end,
})
Sec:Input({
    Title = "Fly Height", Desc = "Ketinggian terbang (studs)",
    Placeholder = "15", Value = "15", Numeric = true,
    Callback = function(val) end,
})
Sec:Slider({
    Title = "Slider", Desc = "Geser / ketik nilai", Width = 160, Step = 1,
    Value = { Min = 0, Max = 200, Default = 100 },
    Callback = function(v) end,
})
Sec:Colorpicker({ Title = "Warna", Default = Color3.fromHex("#30ff6a"), Callback = function(c) end })
Sec:Keybind({ Title = "Toggle UI", Value = "G", Callback = function(k) end })
Sec:ProgressBar({ Title = "Loading", Value = { Min = 0, Max = 100, Default = 40 } })
Sec:Code({ Title = "Contoh", Code = "print('halo')", Height = 48 })
Sec:Image({ Image = "rbxassetid://127295801178451", AspectRatio = "16:9", Radius = 9 })
Sec:Space({ Columns = 2 })
Sec:Divider()
Sec:Button({ Title = "Klik", Callback = function() end })
Sec:Paragraph({ Title = "Info", Text = "Teks penjelasan" })

-- Hierarchy WindUI asli: grup di sidebar -> tab di bawahnya. Elemen juga bisa langsung di Tab.
local ElementsSection = Window:Section({ Title = "Elements" })
local DemoTab = ElementsSection:Tab({ Title = "Semua Elemen", Icon = "star" })
DemoTab:Toggle({ Title = "Toggle langsung di Tab", Callback = function(v) end })
local Grp = DemoTab:Group({})
Grp:Button({ Title = "Button di Group", Callback = function() end })

-- Notifikasi pojok kanan atas
WolfyUI:Notify({ Title = "Auto RideGO", Content = "Aktif", Duration = 2 })

-- Kontrol window dari code
Window:Toggle()  -- buka/tutup
Window:Open()
Window:Close()

-- Persis urutan akhir template:
Window:EditOpenButton({ Enabled = false }) -- floating toggle custom yang dipakai
WolfyUI:SetTheme("dark")
MainTab:Select()

-- Method window lain (dari API WindUI): SetTitle, SetAuthor, SetSize,
-- SetBackgroundImage, SetBackgroundImageTransparency, SetBackgroundTransparency,
-- SetUIScale/GetUIScale, SetToTheCenter, SetToggleKey, IsResizable,
-- ToggleFullscreen, OnOpen/OnClose/OnDestroy, SelectTab, Divider (di sidebar), Destroy.
```

Icon tab bisa glyph (`home`, `settings`, `star`, `play`, `bolt`, `user`, `fish`) atau gambar `rbxassetid://...`.

## Fitur UI

- Window glass transparan (background image `0.65`), bisa di-drag dari topbar, diresize dari pojok kanan bawah (`MinSize 460x290` / `MaxSize 860x560`, bisa dimatikan via `Resizable = false`), tombol minimize
- Pill topbar manual lewat `Window:Tag` (radius 999, warna bebas)
- Sidebar 165px dengan search bar yang memfilter elemen (`HideSearchBar` untuk menyembunyikan)
- Section collapsible (borderless, gaya WindUI)
- Elemen: Toggle, Slider, Dropdown (string & tabel), Button, Input teks/numerik, Colorpicker, Keybind, Paragraph, ProgressBar, Code (klik buat copy), Image, Space, Divider, Group — elemen-elemen itu bisa dibuat di Section, Group, atau langsung di Tab; semua mendukung `Desc`
- Floating toggle 44×44: drag untuk pindah, tap untuk buka/tutup window
- Re-execute script tidak menumpuk GUI lama (GUI sebelumnya di-destroy dulu)
- Satu loadstring membuat satu window; loadstring ulang untuk reset

## Catatan

API dibuat mirip WindUI supaya script yang tadinya pakai WindUI gampang dipindah: cukup ganti URL loadstring-nya. Animasi/resize handle WindUI tidak direplikasi — UI sengaja dibuat seringan mungkin untuk HP dan executor lemah.

## Lisensi

MIT — bebas dipakai, dimodifikasi, dan dibagikan.
