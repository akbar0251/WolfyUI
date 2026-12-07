--[[
    WolfyUI — replica tampilan WindUI glass template, tapi native Roblox.
    Tanpa loadstring / HttpGet WindUI (itu penyebab berat & crash di HP/executor lemah).
    Enteng karena: tanpa RenderStepped/Heartbeat loop, tanpa tween berlebihan,
    cuma 2 ScreenGui (window + floating toggle), Canvas pakai AutomaticCanvasSize.
    File ini library: loadstring file ini MENGEMBALIKAN api, tidak menampilkan apa pun.
    UI muncul setelah WolfyUI:CreateWindow(cfg) dipanggil. Contoh lengkap di example.lua.
]]

local CoreGui   = game:GetService("CoreGui")
local TweenSvc  = game:GetService("TweenService")
local UserInput = game:GetService("UserInputService")

local IsMobile = UserInput.TouchEnabled and not UserInput.KeyboardEnabled and not UserInput.MouseEnabled

-- IDENTITY: ubah nama di sini saja, sisanya ikut CONFIG.
local CONFIG = {
    Title                  = "WOLFY",
    Author                 = "Game Name",
    Folder                 = "WolfyHub", -- tidak dipakai native UI, disimpan utk kompatibilitas rename
    Icon                   = "rbxassetid://130824958223452",
    Background             = "rbxassetid://127295801178451",
    BackgroundTransparency = 0.65,
    Transparent            = true,
    HideSearchBar          = false,
    Version                = "v0.1",
    PremiumLabel           = "Premium",
    ToggleName             = "WolfyIconToggle",
    GuiName                = "WolfyUI",
    SideBarWidth           = 165,
    MinSize                = Vector2.new(460, 290),
    MaxSize                = Vector2.new(860, 560),
    Theme                  = "Dark",
    Resizable              = true,
    ScrollBarEnabled       = true,
}

local C = {
    shade  = Color3.fromRGB(15, 15, 18),
    panel  = Color3.fromRGB(26, 26, 32),
    box    = Color3.fromRGB(29, 29, 36),
    active = Color3.fromRGB(52, 52, 62),
    pill   = Color3.fromRGB(45, 45, 52),
    track  = Color3.fromRGB(60, 60, 70),
    on     = Color3.fromRGB(235, 235, 240),
    text   = Color3.fromRGB(235, 235, 240),
    sub    = Color3.fromRGB(155, 155, 165),
    stroke = Color3.fromRGB(120, 120, 135),
}
local FB, FM, FR = Enum.Font.GothamBold, Enum.Font.GothamMedium, Enum.Font.Gotham

-- Icon tab: pakai "rbxassetid://..." utk gambar asli, atau nama di bawah ini.
local ICONS = { home = "⌂", settings = "⚙", star = "★", play = "▶", bolt = "⚡", user = "●", fish = "◉" }

-- ===== helpers mini (ini yang bikin code pendek, bukan copy-paste Instance.new) =====
local function new(cls, props, parent)
    local o = Instance.new(cls)
    if props then for k, v in pairs(props) do o[k] = v end end
    o.Parent = parent
    return o
end
local function corner(o, r)
    local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, r); c.Parent = o; return c
end
local function stroke(o, col, trans, thick)
    local s = Instance.new("UIStroke")
    s.Color = col or C.stroke; s.Transparency = trans or 0.5; s.Thickness = thick or 1; s.Parent = o; return s
end
local function padding(o, l, t, r, b)
    local p = Instance.new("UIPadding")
    p.PaddingLeft = UDim.new(0, l or 0); p.PaddingTop = UDim.new(0, t or 0)
    p.PaddingRight = UDim.new(0, r or 0); p.PaddingBottom = UDim.new(0, b or 0); p.Parent = o; return p
end
local function layout(o, dir, pad, halign)
    local l = Instance.new("UIListLayout")
    l.FillDirection = dir or Enum.FillDirection.Vertical
    l.Padding = UDim.new(0, pad or 0)
    l.SortOrder = Enum.SortOrder.LayoutOrder
    if halign then l.HorizontalAlignment = halign end
    l.Parent = o; return l
end
local function txt(parent, text, ts, font, color)
    return new("TextLabel", {
        BackgroundTransparency = 1, Text = text, TextSize = ts, Font = font,
        TextColor3 = color, TextXAlignment = Enum.TextXAlignment.Left,
        TextYAlignment = Enum.TextYAlignment.Center, BorderSizePixel = 0, Parent = parent,
    })
end
local function drag(handle, target, onClick)
    local dragging, moved, dragStart, startPos = false, false, nil, nil
    handle.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            dragging, moved, dragStart, startPos = true, false, input.Position, target.Position
        end
    end)
    UserInput.InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
            local d = input.Position - dragStart
            if d.Magnitude > 8 then moved = true end
            if moved then
                target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            end
        end
    end)
    UserInput.InputEnded:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
            dragging = false
            if not moved and onClick then onClick() end
        end
    end)
end

local searchable = {} -- utk search bar: {obj=element, title="..."}
local tabs = {}
local function selectTab(entry)
    for _, t in ipairs(tabs) do
        local act = t == entry
        t.btn.BackgroundTransparency = act and 0 or 1
        t.page.Visible = act
        t.title.TextColor3 = act and C.text or C.sub
        if t.iconLbl then t.iconLbl.TextColor3 = act and C.text or C.sub end
    end
end

-- ===== API =====
-- Cara pakai:
--   local WolfyUI = loadstring(game:HttpGet(URL))()
--   local Window  = WolfyUI:CreateWindow({ Title = "WOLFY", Author = "...", Icon = "rbxassetid://..." })
--   local Tab    = Window:Tab({ Title = "Main", Icon = "home" })
--   local Sec    = Tab:Section({ Title = "Features", Opened = true })
--   Sec:Toggle({ Title = "...", Callback = function(v) end })
-- 1 window per load; loadstring ulang file ini untuk membuat window baru (GUI lama dibersihkan).
local WolfyUI = {}
local _created = nil

-- Notifikasi pojok kanan atas. Muncul sendiri, hilang setelah Duration detik.
local _notifyBox = nil
function WolfyUI:Notify(cfgN)
    cfgN = cfgN or {}
    if not (_notifyBox and _notifyBox.Parent) then -- _notifyBox bisa saja sudah ke-destroy pas CreateWindow cleanup
        local parent
        do
            local ok, res = pcall(function() return gethui and gethui() end)
            parent = (ok and res) or CoreGui
        end
        local old = parent:FindFirstChild("WolfyUINotify")
        if old then old:Destroy() end
        local gui = new("ScreenGui", { Name = "WolfyUINotify", ResetOnSpawn = false, DisplayOrder = 1000 }, parent)
        _notifyBox = new("Frame", {
            AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -12, 0, 12),
            AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.fromOffset(260, 0),
            BackgroundTransparency = 1, BorderSizePixel = 0, Parent = gui,
        })
        layout(_notifyBox, Enum.FillDirection.Vertical, 8, Enum.HorizontalAlignment.Right)
    end
    local card = new("Frame", {
        AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
        BackgroundColor3 = C.panel, BackgroundTransparency = 0.05, BorderSizePixel = 0, Parent = _notifyBox,
    })
    card.LayoutOrder = #_notifyBox:GetChildren()
    corner(card, 10); stroke(card, C.stroke, 0.45, 1); padding(card, 10, 8, 10, 8)
    layout(card, Enum.FillDirection.Vertical, 3)
    local t = txt(card, cfgN.Title or "", 14, FB, C.text)
    t.AutomaticSize = Enum.AutomaticSize.Y; t.Size = UDim2.new(1, 0, 0, 0); t.TextWrapped = true; t.LayoutOrder = 1
    if cfgN.Content then
        local d = txt(card, tostring(cfgN.Content), 12, FR, C.sub)
        d.AutomaticSize = Enum.AutomaticSize.Y; d.Size = UDim2.new(1, 0, 0, 0); d.TextWrapped = true; d.LayoutOrder = 2
    end
    task.delay(tonumber(cfgN.Duration) or 3, function()
        if card.Parent then card:Destroy() end
    end)
    return card
end

-- Satu-satunya tema: dark glass. Dipanggil di akhir script seperti template: WolfyUI:SetTheme("dark")
function WolfyUI:SetTheme(theme)
    CONFIG.Theme = theme
    return true
end

function WolfyUI:CreateWindow(cfg)
    cfg = cfg or {}
    for k, v in pairs(cfg) do CONFIG[k] = v end
    if _created then return _created end
    searchable, tabs = {}, {}

    -- Parent: gethui() kalau ada, fallback CoreGui. Re-run script tidak numpuk GUI lama.
    local Parent
    do
        local ok, res = pcall(function() return gethui and gethui() end)
        Parent = (ok and res) or CoreGui
        for _, n in { CONFIG.GuiName, CONFIG.ToggleName, "WolfyUINotify" } do
            local old = Parent:FindFirstChild(n)
            if old then old:Destroy() end
        end
    end

    -- ===== Window (glass persis template: bg image 0.65 + shade gelap tipis) =====
    local Gui = new("ScreenGui", { Name = CONFIG.GuiName, ResetOnSpawn = false, DisplayOrder = 998 }, Parent)

    local Win = new("Frame", {
        Size = CONFIG.Size or (IsMobile and UDim2.fromOffset(530, 340) or UDim2.fromOffset(620, 440)),
        Position = UDim2.fromScale(0.5, 0.5), AnchorPoint = Vector2.new(0.5, 0.5),
        BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, Parent = Gui,
    })
    corner(Win, 12); stroke(Win, C.stroke, 0.45, 1)
    local WinScale = new("UIScale", { Scale = 1 }, Win)
    local ShadeFrame = new("Frame", { Name = "Shade", Size = UDim2.fromScale(1, 1), BackgroundColor3 = C.shade, BackgroundTransparency = (CONFIG.Transparent == false) and 0 or 0.32, BorderSizePixel = 0, Parent = Win })
    local BgImg = new("ImageLabel", {
        Name = "Bg", Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
        Image = CONFIG.Background, ImageTransparency = CONFIG.BackgroundTransparency,
        ScaleType = Enum.ScaleType.Crop, Parent = Win,
    })

    -- Topbar
    local TopBar = new("Frame", { Name = "TopBar", Size = UDim2.new(1, 0, 0, 48), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = Win })
    new("ImageLabel", {
        Position = UDim2.fromOffset(12, 10), Size = UDim2.fromOffset(28, 28), BackgroundTransparency = 1,
        Image = CONFIG.Icon, ScaleType = Enum.ScaleType.Fit, Parent = TopBar,
    })
    local TitleLbl = txt(TopBar, CONFIG.Title, 18, FB, C.text)
    TitleLbl.Position = UDim2.fromOffset(48, 4); TitleLbl.Size = UDim2.new(1, -230, 0, 22); TitleLbl.TextTruncate = Enum.TextTruncate.AtEnd
    local AuthorLbl = txt(TopBar, CONFIG.Author, 11, FM, C.sub)
    AuthorLbl.Position = UDim2.fromOffset(48, 26); AuthorLbl.Size = UDim2.new(1, -230, 0, 16); AuthorLbl.TextTruncate = Enum.TextTruncate.AtEnd
    new("Frame", { Position = UDim2.new(0, 0, 0, 48), Size = UDim2.new(1, 0, 0, 1), BackgroundColor3 = C.stroke, BackgroundTransparency = 0.65, BorderSizePixel = 0, Parent = Win })

    -- Pill badges (Radius 999, solid 45,45,52 — tanpa Gradient [0]= yang bikin tag gagal)
    local Pills = new("Frame", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -44, 0, 13),
        AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22),
        BackgroundTransparency = 1, BorderSizePixel = 0, Parent = TopBar,
    })
    layout(Pills, Enum.FillDirection.Horizontal, 6, Enum.HorizontalAlignment.Right)
    local pillOrder = 0
    local function pill(text, col, rad)
        pillOrder += 1
        local f = new("Frame", {
            AutomaticSize = Enum.AutomaticSize.X, Size = UDim2.fromOffset(0, 22), LayoutOrder = pillOrder,
            BackgroundColor3 = col or C.pill, BackgroundTransparency = 0.1, BorderSizePixel = 0, Parent = Pills,
        })
        corner(f, rad or 999); stroke(f, C.stroke, 0.55, 1); padding(f, 10, 0, 10, 0)
        layout(f, Enum.FillDirection.Horizontal, 0, Enum.HorizontalAlignment.Center)
        local l = txt(f, text, 11, FM, C.text)
        l.AutomaticSize = Enum.AutomaticSize.XY; l.Size = UDim2.fromScale(1, 1); l.TextXAlignment = Enum.TextXAlignment.Center
        return {
            SetTitle = function(_, t) l.Text = t or "" end,
            SetColor = function(_, c) f.BackgroundColor3 = c end,
        }
    end
    -- Pill topbar dibuat manual lewat Window:Tag({...}) — tidak ada pill otomatis.

    local openCbs, closeCbs, destroyCbs = {}, {}, {}
    local toggleKey = nil
    local prevSize, fullscreen = nil, false
    local function setWin(v)
        Win.Visible = v
        local cbs = v and openCbs or closeCbs
        for _, f in ipairs(cbs) do pcall(f) end
    end
    UserInput.InputBegan:Connect(function(input, gp)
        if toggleKey and not gp and input.KeyCode == toggleKey then setWin(not Win.Visible) end
    end)

    local MinBtn = new("TextButton", {
        AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, -8, 0, 10), Size = UDim2.fromOffset(28, 28),
        BackgroundColor3 = C.pill, BackgroundTransparency = 0.1, BorderSizePixel = 0, AutoButtonColor = false,
        Text = "–", Font = FB, TextSize = 16, TextColor3 = C.text, Parent = TopBar,
    })
    corner(MinBtn, 8)
    MinBtn.Activated:Connect(function() setWin(false) end)

    -- Body: sidebar | content
    local Body = new("Frame", { Position = UDim2.fromOffset(0, 49), Size = UDim2.new(1, 0, 1, -49), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = Win })
    local SideBar = new("Frame", {
        Size = UDim2.new(0, CONFIG.SideBarWidth, 1, 0), BackgroundColor3 = C.panel,
        BackgroundTransparency = 0.25, BorderSizePixel = 0, Parent = Body,
    })
    padding(SideBar, 8, 8, 8, 8); layout(SideBar, Enum.FillDirection.Vertical, 8)

    local popups = {} -- frame popup (dropdown options/palette) yang ditutup otomatis saat search
    local SearchBox = new("TextBox", {
        Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Color3.fromRGB(34, 34, 42), BackgroundTransparency = 0.1,
        BorderSizePixel = 0, Font = FM, TextSize = 13, TextColor3 = C.text, PlaceholderColor3 = C.sub,
        Text = "", PlaceholderText = "Search...", ClearTextOnFocus = false, Parent = SideBar,
    })
    corner(SearchBox, 8); stroke(SearchBox, C.stroke, 0.55, 1); SearchBox.LayoutOrder = 1
    SearchBox:GetPropertyChangedSignal("Text"):Connect(function()
        local q = SearchBox.Text:lower()
        if q ~= "" then
            for _, p in ipairs(popups) do if p.Parent then p.Visible = false end end
        end
        for _, e in ipairs(searchable) do
            if e.obj.Parent then -- elemen yang sudah di-Destroy aman dilewati
                e.obj.Visible = q == "" or e.title:find(q, 1, true) ~= nil
            end
        end
    end)

    local TabScroll = new("ScrollingFrame", {
        Size = UDim2.new(1, 0, 1, -42), BackgroundTransparency = 1, BorderSizePixel = 0,
        ScrollBarThickness = (CONFIG.ScrollBarEnabled == false) and 0 or 3, ScrollBarImageTransparency = 0.5, ScrollBarImageColor3 = C.sub,
        CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = SideBar,
    })
    layout(TabScroll, Enum.FillDirection.Vertical, 4); TabScroll.LayoutOrder = 2
    if CONFIG.HideSearchBar then SearchBox.Visible = false; TabScroll.Size = UDim2.new(1, 0, 1, 0) end

    local Content = new("Frame", {
        Position = UDim2.fromOffset(CONFIG.SideBarWidth + 1, 0), Size = UDim2.new(1, -(CONFIG.SideBarWidth + 1), 1, 0),
        BackgroundTransparency = 1, BorderSizePixel = 0, Parent = Body,
    })

    -- ===== Section + elemen =====
    local function createSection(inner, cfg)
        cfg = cfg or {}
        local order = 0
        local box = new("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
            BackgroundColor3 = C.box, BackgroundTransparency = (cfg.Box == false) and 1 or 0.15, BorderSizePixel = 0, Parent = inner,
        })
        box.LayoutOrder = #inner:GetChildren() -- layout di inner mengurutkan dari LayoutOrder
        corner(box, 10)
        if cfg.BoxBorder == true then stroke(box, C.stroke, 0.6, 1) end -- default template: BoxBorder=false = tanpa border
        layout(box, Enum.FillDirection.Vertical, 0)

        local opened = cfg.HideHeader == true or cfg.Opened == true
        local header = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 38), BackgroundTransparency = 1, BorderSizePixel = 0,
            AutoButtonColor = false, Text = "", Parent = box,
        })
        header.LayoutOrder = 1
        local hTitle = txt(header, cfg.Title or "Section", 14, FB, C.text)
        hTitle.Position = UDim2.fromOffset(12, 0); hTitle.Size = UDim2.new(1, -48, 1, 0); hTitle.TextTruncate = Enum.TextTruncate.AtEnd
        local chev = txt(header, opened and "–" or "+", 16, FB, C.sub)
        chev.AnchorPoint = Vector2.new(1, 0.5); chev.Position = UDim2.new(1, -12, 0.5, 0)
        chev.Size = UDim2.fromOffset(20, 38); chev.TextXAlignment = Enum.TextXAlignment.Center
        if cfg.HideHeader == true then header.Visible = false end

        local body = new("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1, BorderSizePixel = 0, Visible = opened, Parent = box,
        })
        body.LayoutOrder = 2; padding(body, 10, 2, 10, 10); layout(body, Enum.FillDirection.Vertical, 8)
        header.Activated:Connect(function()
            opened = not opened; body.Visible = opened; chev.Text = opened and "–" or "+"
        end)

        local function row(title, desc, rightW)
            order += 1
            local r = new("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1, BorderSizePixel = 0, Parent = body,
            })
            r.LayoutOrder = order
            layout(r, Enum.FillDirection.Horizontal, 8).VerticalAlignment = Enum.VerticalAlignment.Center
            local left = new("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, -(rightW or 0), 0, 0),
                BackgroundTransparency = 1, BorderSizePixel = 0, Parent = r,
            })
            left.LayoutOrder = 1; layout(left, Enum.FillDirection.Vertical, 1)
            local t = txt(left, title or "", 14, FM, C.text)
            t.AutomaticSize = Enum.AutomaticSize.Y; t.Size = UDim2.new(1, 0, 0, 0); t.TextWrapped = true; t.LayoutOrder = 1
            local dLbl
            if desc then
                dLbl = txt(left, desc, 11, FR, C.sub)
                dLbl.AutomaticSize = Enum.AutomaticSize.Y; dLbl.Size = UDim2.new(1, 0, 0, 0); dLbl.TextWrapped = true; dLbl.LayoutOrder = 2
            end
            if title then table.insert(searchable, { obj = r, title = title:lower() }) end
            return r, t, dLbl
        end
        local function fire(cb, ...)
            if cb then pcall(cb, ...) end
        end

        local sec = {}
        function sec.Toggle(_, cfgE)
            cfgE = cfgE or {}
            local r, tLbl, dLbl = row(cfgE.Title, cfgE.Desc, 54)
            local isCb = cfgE.Type == "Checkbox"
            local track, knob
            if isCb then
                track = new("TextButton", {
                    Size = UDim2.fromOffset(22, 22), BackgroundColor3 = C.track, BorderSizePixel = 0, LayoutOrder = 2,
                    AutoButtonColor = false, Font = FB, TextSize = 14, TextColor3 = C.shade, Text = "✓", TextTransparency = 1, Parent = r,
                })
                corner(track, 6); stroke(track, C.stroke, 0.5, 1)
            else
                track = new("TextButton", {
                    Size = UDim2.fromOffset(46, 24), BackgroundColor3 = C.track, BorderSizePixel = 0, LayoutOrder = 2,
                    AutoButtonColor = false, Text = "", Parent = r,
                })
                corner(track, 999); stroke(track, C.stroke, 0.5, 1)
                knob = new("Frame", {
                    Size = UDim2.fromOffset(20, 20), Position = UDim2.new(0, 2, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
                    BackgroundColor3 = C.text, BorderSizePixel = 0, Parent = track,
                })
                corner(knob, 999)
            end
            local state = (cfgE.Value == true) or (cfgE.Value == nil and cfgE.Default == true)
            local function set(v, cb)
                state = v == true
                track.BackgroundColor3 = state and C.on or C.track
                if isCb then
                    track.TextTransparency = state and 0 or 1
                else
                    knob.Position = state and UDim2.new(1, -22, 0.5, 0) or UDim2.new(0, 2, 0.5, 0)
                end
                if cb then fire(cfgE.Callback, state) end
            end
            set(state, false)
            track.Activated:Connect(function() set(not state, true) end)
            return {
                Set = function(_, v) set(v, false) end,
                Get = function() return state end,
                SetTitle = function(_, s) if tLbl then tLbl.Text = s or "" end end,
                SetDesc = function(_, s) if dLbl then dLbl.Text = s or "" end end,
                Destroy = function() r:Destroy() end,
            }
        end

        function sec.Button(_, cfgE)
            cfgE = cfgE or {}
            if cfgE.Desc or cfgE.Icon or cfgE.Color then
                -- Varian WindUI: Button dengan Desc/Icon/Color — judul + keterangan kecil di dalam tombol.
                order += 1
                local h = cfgE.Desc and 48 or 36
                local f = new("Frame", {
                    Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = cfgE.Color or C.active,
                    BackgroundTransparency = 0.1, BorderSizePixel = 0, Parent = body,
                })
                f.LayoutOrder = order; corner(f, 8); stroke(f, C.stroke, 0.55, 1)
                local tx = 12
                if type(cfgE.Icon) == "string" and cfgE.Icon:sub(1, 13) == "rbxassetid://" then
                    new("ImageLabel", {
                        Position = UDim2.fromOffset(10, (h - 18) / 2), Size = UDim2.fromOffset(18, 18),
                        BackgroundTransparency = 1, Image = cfgE.Icon, ScaleType = Enum.ScaleType.Fit, Parent = f,
                    })
                    tx = 34
                elseif type(cfgE.Icon) == "string" and cfgE.Icon ~= "" then
                    local gl = txt(f, ICONS[cfgE.Icon] or (cfgE.Icon:len() <= 2 and cfgE.Icon) or "•", 14, FB, C.text)
                    gl.Position = UDim2.fromOffset(10, 0); gl.Size = UDim2.fromOffset(20, h); gl.TextXAlignment = Enum.TextXAlignment.Center
                    tx = 34
                end
                local t = txt(f, cfgE.Title or "Button", 14, FM, C.text)
                t.Position = UDim2.fromOffset(tx, cfgE.Desc and 5 or 0); t.Size = UDim2.new(1, -(tx + 10), 0, 18); t.TextTruncate = Enum.TextTruncate.AtEnd
                if cfgE.Desc then
                    local d = txt(f, cfgE.Desc, 11, FR, C.sub)
                    d.Position = UDim2.fromOffset(tx, 24); d.Size = UDim2.new(1, -(tx + 10), 0, 16); d.TextTruncate = Enum.TextTruncate.AtEnd
                end
                local b = new("TextButton", {
                    Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
                    AutoButtonColor = false, Text = "", Parent = f,
                })
                b.Activated:Connect(function() fire(cfgE.Callback) end)
                if cfgE.Title then table.insert(searchable, { obj = f, title = cfgE.Title:lower() }) end
                return b
            end
            local b = new("TextButton", {
                AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 36),
                BackgroundColor3 = C.active, BackgroundTransparency = 0.1, BorderSizePixel = 0,
                AutoButtonColor = false, Font = FM, TextSize = 14, TextColor3 = C.text,
                Text = cfgE.Title or "Button", Parent = body,
            })
            order += 1; b.LayoutOrder = order; corner(b, 8); stroke(b, C.stroke, 0.55, 1)
            if cfgE.Title then table.insert(searchable, { obj = b, title = cfgE.Title:lower() }) end
            b.Activated:Connect(function() fire(cfgE.Callback) end)
            return b
        end

        function sec.Input(_, cfgE)
            cfgE = cfgE or {}
            local r, tLbl, dLbl = row(cfgE.Title, cfgE.Desc, 148)
            local boxIn = new("TextBox", {
                Size = UDim2.fromOffset(140, (cfgE.Type == "Textarea") and 56 or 32), LayoutOrder = 2, BackgroundColor3 = Color3.fromRGB(34, 34, 42),
                BackgroundTransparency = 0.1, BorderSizePixel = 0, Font = FM, TextSize = 13,
                TextColor3 = C.text, PlaceholderColor3 = C.sub, Text = tostring(cfgE.Value or cfgE.Default or ""),
                PlaceholderText = cfgE.Placeholder or "Type...", ClearTextOnFocus = cfgE.ClearTextOnFocus or false,
                MultiLine = cfgE.Type == "Textarea", TextYAlignment = (cfgE.Type == "Textarea") and Enum.TextYAlignment.Top or Enum.TextYAlignment.Center, Parent = r,
            })
            corner(boxIn, 8); stroke(boxIn, C.stroke, 0.55, 1)
            boxIn.FocusLost:Connect(function(enter)
                -- Fire juga pas tap keluar textbox (di mobile tombol Enter jarang kepencet).
                if cfgE.Numeric then
                    local n = tonumber(boxIn.Text)
                    if n then fire(cfgE.Callback, n) end
                else
                    fire(cfgE.Callback, boxIn.Text)
                end
            end)
            return {
                Set = function(_, v) boxIn.Text = tostring(v) end,
                Get = function() return boxIn.Text end,
                SetPlaceholder = function(_, v) boxIn.PlaceholderText = v or "" end,
                SetTitle = function(_, s) if tLbl then tLbl.Text = s or "" end end,
                SetDesc = function(_, s) if dLbl then dLbl.Text = s or "" end end,
                Destroy = function() r:Destroy() end,
            }
        end

        function sec.Dropdown(_, cfgE)
            cfgE = cfgE or {}
            local mw = cfgE.MenuWidth or 142
            local r, tLbl, dLbl = row(cfgE.Title, cfgE.Desc, mw + 8)
            -- Values boleh string, atau tabel {Title=, Desc=, Callback=} (advanced dropdown WindUI).
            local options = {}
            for _, v in ipairs(cfgE.Values or {}) do
                if type(v) == "table" then
                    table.insert(options, { text = tostring(v.Title or ""), raw = v, cb = v.Callback, desc = v.Desc and tostring(v.Desc) or nil })
                else
                    table.insert(options, { text = tostring(v), raw = v })
                end
            end
            local selIdx = 1
            if cfgE.Value ~= nil then
                for i, o in ipairs(options) do
                    if o.text == tostring(cfgE.Value) or o.raw == cfgE.Value then selIdx = i; break end
                end
            end
            local btn = new("TextButton", {
                Size = UDim2.fromOffset(mw, 32), LayoutOrder = 2,
                BackgroundColor3 = Color3.fromRGB(34, 34, 42), BackgroundTransparency = 0.1,
                BorderSizePixel = 0, AutoButtonColor = false, Font = FM, TextSize = 13,
                TextColor3 = C.text, Text = options[selIdx] and options[selIdx].text or "", Parent = r,
            })
            corner(btn, 8); stroke(btn, C.stroke, 0.55, 1)
            order += 1
            local opts = new("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, Parent = body,
            })
            opts.LayoutOrder = order; layout(opts, Enum.FillDirection.Vertical, 4)
            table.insert(popups, opts)
            local optBtns = {}
            local function select(i, cb)
                local o = options[i]
                if not o then return end
                selIdx = i; btn.Text = o.text
                for j, ob in ipairs(optBtns) do
                    ob.BackgroundColor3 = (j == i) and C.active or C.panel
                end
                if cb then
                    if o.cb then fire(o.cb) end
                    fire(cfgE.Callback, o.raw)
                end
            end
            for i, o in ipairs(options) do
                local ob = new("TextButton", {
                    Size = UDim2.new(1, 0, 0, 30), BackgroundColor3 = C.panel, BackgroundTransparency = 0.15,
                    BorderSizePixel = 0, AutoButtonColor = false, Font = FM, TextSize = 13,
                    TextColor3 = C.text, Text = o.desc and (o.text .. " · " .. o.desc) or o.text, Parent = opts,
                })
                ob.LayoutOrder = #optBtns + 1; corner(ob, 8)
                ob.Activated:Connect(function() select(i, true); opts.Visible = false end)
                table.insert(optBtns, ob)
            end
            btn.Activated:Connect(function() opts.Visible = not opts.Visible end)
            select(selIdx, false)
            return {
                Set = function(_, v)
                    for i, o in ipairs(options) do
                        if o.text == tostring(v) or o.raw == v then select(i, false); return end
                    end
                end,
                Get = function() local o = options[selIdx]; return o and o.raw or nil end,
                SetTitle = function(_, s) if tLbl then tLbl.Text = s or "" end end,
                SetDesc = function(_, s) if dLbl then dLbl.Text = s or "" end end,
                Destroy = function() r:Destroy(); opts:Destroy() end,
            }
        end

        function sec.Slider(_, cfgE)
            cfgE = cfgE or {}
            local vc = cfgE.Value
            local minv, maxv, def
            if type(vc) == "table" then
                minv, maxv, def = vc.Min or 0, vc.Max or 100, vc.Default or vc.Min or 0
            else
                minv, maxv = cfgE.Min or 0, cfgE.Max or 100
                def = (type(vc) == "number" and vc) or cfgE.Default or minv
            end
            if maxv <= minv then maxv = minv + 1 end
            local step = cfgE.Step or 1
            local width = cfgE.Width or 130
            local r, tLbl, dLbl = row(cfgE.Title, cfgE.Desc, width + 60)
            local track = new("Frame", {
                Size = UDim2.fromOffset(width, 8), LayoutOrder = 2,
                BackgroundColor3 = C.track, BorderSizePixel = 0, Parent = r,
            })
            corner(track, 999); stroke(track, C.stroke, 0.5, 1)
            local fill = new("Frame", {
                Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.on, BorderSizePixel = 0, Parent = track,
            })
            corner(fill, 999)
            local knob = new("Frame", {
                Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = C.text, BorderSizePixel = 0, Parent = track,
            })
            corner(knob, 999)
            local overlay = new("TextButton", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
                AutoButtonColor = false, Text = "", Parent = track,
            })
            local valBox = new("TextBox", {
                Size = UDim2.fromOffset(44, 28), LayoutOrder = 3, BackgroundColor3 = Color3.fromRGB(34, 34, 42),
                BackgroundTransparency = 0.1, BorderSizePixel = 0, Font = FM, TextSize = 13,
                TextColor3 = C.text, PlaceholderColor3 = C.sub, Text = "", ClearTextOnFocus = false, Parent = r,
            })
            corner(valBox, 8); stroke(valBox, C.stroke, 0.55, 1)
            local value = def
            local function fmt(v)
                if step >= 1 then return tostring(math.floor(v)) end
                return tostring(v)
            end
            local function apply(v, cb)
                v = math.clamp(v, minv, maxv)
                if step and step > 0 then v = math.clamp(math.round(v / step) * step, minv, maxv) end
                value = v
                local p = (value - minv) / (maxv - minv)
                fill.Size = UDim2.fromScale(p, 1)
                knob.Position = UDim2.new(p, 0, 0.5, 0)
                if valBox.Text ~= fmt(value) then valBox.Text = fmt(value) end
                if cb then fire(cfgE.Callback, value) end
            end
            local sDrag, sPos, sPct = false, nil, 0
            overlay.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sDrag, sPos, sPct = true, input.Position, (value - minv) / (maxv - minv)
                    local w = track.AbsoluteSize.X
                    if w > 0 then apply(minv + math.clamp((input.Position.X - track.AbsolutePosition.X) / w, 0, 1) * (maxv - minv), true) end
                    sPct = (value - minv) / (maxv - minv)
                end
            end)
            UserInput.InputChanged:Connect(function(input)
                if sDrag and track.Parent and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                    local w = track.AbsoluteSize.X
                    if w > 0 then apply(minv + math.clamp(sPct + (input.Position.X - sPos.X) / w, 0, 1) * (maxv - minv), true) end
                end
            end)
            UserInput.InputEnded:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    sDrag = false
                end
            end)
            valBox.FocusLost:Connect(function(enter)
                if not enter then return end
                local n = tonumber(valBox.Text)
                if n then apply(n, true) else valBox.Text = fmt(value) end
            end)
            apply(def, false)
            return {
                Set = function(_, v) if tonumber(v) then apply(tonumber(v), false) end end,
                Get = function() return value end,
                SetMin = function(_, v) minv = v; if maxv <= minv then maxv = minv + 1 end; apply(value, false) end,
                SetMax = function(_, v) maxv = v; if maxv <= minv then minv = maxv - 1 end; apply(value, false) end,
                SetTitle = function(_, s) if tLbl then tLbl.Text = s or "" end end,
                SetDesc = function(_, s) if dLbl then dLbl.Text = s or "" end end,
                Destroy = function() r:Destroy() end,
            }
        end

        function sec.Colorpicker(_, cfgE)
            cfgE = cfgE or {}
            local r, tLbl, dLbl = row(cfgE.Title, cfgE.Desc, 54)
            local cur = cfgE.Default or cfgE.Value or Color3.new(1, 1, 1)
            if typeof(cur) ~= "Color3" then cur = Color3.new(1, 1, 1) end
            local sw = new("TextButton", {
                Size = UDim2.fromOffset(46, 24), LayoutOrder = 2, BackgroundColor3 = cur,
                BorderSizePixel = 0, AutoButtonColor = false, Text = "", Parent = r,
            })
            corner(sw, 8); stroke(sw, C.stroke, 0.5, 1)
            order += 1
            local pal = new("Frame", {
                Size = UDim2.new(1, 0, 0, 80), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false, Parent = body,
            })
            pal.LayoutOrder = order
            table.insert(popups, pal)
            local grid = Instance.new("UIGridLayout")
            grid.CellSize = UDim2.fromOffset(34, 34); grid.CellPadding = UDim2.fromOffset(6, 6)
            grid.FillDirection = Enum.FillDirection.Horizontal; grid.SortOrder = Enum.SortOrder.LayoutOrder; grid.Parent = pal
            local presets = {
                Color3.new(1, 1, 1), Color3.new(0, 0, 0), Color3.fromRGB(239, 68, 68), Color3.fromRGB(249, 115, 22),
                Color3.fromRGB(250, 204, 21), Color3.fromRGB(34, 197, 94), Color3.fromRGB(45, 212, 191), Color3.fromRGB(59, 130, 246),
                Color3.fromRGB(139, 92, 246), Color3.fromRGB(236, 72, 153), Color3.fromRGB(180, 83, 9), Color3.fromRGB(107, 114, 128),
            }
            local function apply(c, cb)
                cur = c; sw.BackgroundColor3 = c
                if cb then fire(cfgE.Callback, cur) end
            end
            for i, c in ipairs(presets) do
                local b = new("TextButton", {
                    Size = UDim2.fromOffset(34, 34), BackgroundColor3 = c, BorderSizePixel = 0,
                    AutoButtonColor = false, Text = "", Parent = pal,
                })
                b.LayoutOrder = i; corner(b, 8); stroke(b, C.stroke, 0.6, 1)
                b.Activated:Connect(function() apply(c, true); pal.Visible = false end)
            end
            sw.Activated:Connect(function() pal.Visible = not pal.Visible end)
            apply(cur, false)
            return {
                Set = function(_, c) if c then apply(c, false) end end,
                Get = function() return cur end,
                SetTitle = function(_, s) if tLbl then tLbl.Text = s or "" end end,
                SetDesc = function(_, s) if dLbl then dLbl.Text = s or "" end end,
                Destroy = function() r:Destroy(); pal:Destroy() end,
            }
        end

        function sec.Keybind(_, cfgE)
            cfgE = cfgE or {}
            local r, tLbl, dLbl = row(cfgE.Title, cfgE.Desc, 80)
            local cur = tostring(cfgE.Value or cfgE.Default or "F")
            local btn = new("TextButton", {
                Size = UDim2.fromOffset(72, 28), LayoutOrder = 2, BackgroundColor3 = Color3.fromRGB(34, 34, 42),
                BackgroundTransparency = 0.1, BorderSizePixel = 0, AutoButtonColor = false,
                Font = FM, TextSize = 13, TextColor3 = C.text, Text = cur, Parent = r,
            })
            corner(btn, 8); stroke(btn, C.stroke, 0.55, 1)
            local listening = false
            btn.Activated:Connect(function()
                if cfgE.CanChange ~= false then listening = true; btn.Text = "..." end
            end)
            UserInput.InputBegan:Connect(function(input, gp)
                if not btn.Parent then return end
                if listening then
                    local name
                    if input.UserInputType == Enum.UserInputType.Keyboard then
                        name = input.KeyCode.Name
                    elseif input.UserInputType == Enum.UserInputType.MouseButton1 then
                        name = "MouseLeft"
                    elseif input.UserInputType == Enum.UserInputType.MouseButton2 then
                        name = "MouseRight"
                    end
                    listening = false
                    if name and name ~= "Unknown" then
                        cur = name; btn.Text = cur; fire(cfgE.Callback, cur)
                    else
                        btn.Text = cur
                    end
                elseif not gp and input.KeyCode.Name == cur and input.UserInputType == Enum.UserInputType.Keyboard then
                    fire(cfgE.Callback, cur) -- tidak fire saat lagi ngetik di textbox
                end
            end)
            return {
                Set = function(_, v) cur = tostring(v); btn.Text = cur end,
                Get = function() return cur end,
                SetTitle = function(_, s) if tLbl then tLbl.Text = s or "" end end,
                SetDesc = function(_, s) if dLbl then dLbl.Text = s or "" end end,
                Destroy = function() r:Destroy() end,
            }
        end

        function sec.ProgressBar(_, cfgE)
            cfgE = cfgE or {}
            local vc = cfgE.Value
            local minv, maxv, def
            if type(vc) == "table" then
                minv, maxv, def = vc.Min or cfgE.Min or 0, vc.Max or cfgE.Max or 100, vc.Default or 0
            else
                minv, maxv = cfgE.Min or 0, cfgE.Max or 100
                def = (type(vc) == "number" and vc) or cfgE.Default or minv
            end
            if maxv <= minv then maxv = minv + 1 end
            order += 1
            local f = new("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1, BorderSizePixel = 0, Parent = body,
            })
            f.LayoutOrder = order; layout(f, Enum.FillDirection.Vertical, 4)
            local head = new("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1, BorderSizePixel = 0, Parent = f,
            })
            head.LayoutOrder = 1; layout(head, Enum.FillDirection.Horizontal, 8)
            local t = txt(head, cfgE.Title or "Progress", 14, FM, C.text)
            t.Size = UDim2.new(1, -54, 0, 18); t.LayoutOrder = 1; t.TextTruncate = Enum.TextTruncate.AtEnd
            local pctLbl = txt(head, "0%", 13, FM, C.sub)
            pctLbl.Size = UDim2.fromOffset(46, 18); pctLbl.LayoutOrder = 2; pctLbl.TextXAlignment = Enum.TextXAlignment.Right
            local trackOrder = 2
            local dLbl
            if cfgE.Desc then
                dLbl = txt(f, cfgE.Desc, 11, FR, C.sub)
                dLbl.AutomaticSize = Enum.AutomaticSize.Y; dLbl.Size = UDim2.new(1, 0, 0, 0); dLbl.TextWrapped = true; dLbl.LayoutOrder = 2
                trackOrder = 3
            end
            local track = new("Frame", {
                Size = UDim2.new(1, 0, 0, 10), BackgroundColor3 = C.track, BorderSizePixel = 0, Parent = f,
            })
            track.LayoutOrder = trackOrder; corner(track, 999)
            local fill = new("Frame", {
                Size = UDim2.fromScale(0, 1), BackgroundColor3 = C.on, BorderSizePixel = 0, Parent = track,
            })
            corner(fill, 999)
            local value = def
            local function apply(v)
                value = math.clamp(v, minv, maxv)
                local p = (value - minv) / (maxv - minv)
                fill.Size = UDim2.fromScale(p, 1)
                pctLbl.Text = math.floor(p * 100 + 0.5) .. "%"
            end
            apply(def)
            return {
                Set = function(_, v) if tonumber(v) then apply(tonumber(v)) end end,
                Get = function() return value end,
                GetPercentage = function() return (value - minv) / (maxv - minv) * 100 end,
                SetRange = function(_, a, b) minv, maxv = a, b; if maxv <= minv then maxv = minv + 1 end; apply(value) end,
                SetMin = function(_, v) minv = v; if maxv <= minv then maxv = minv + 1 end; apply(value) end,
                SetMax = function(_, v) maxv = v; if maxv <= minv then minv = maxv - 1 end; apply(value) end,
                SetTitle = function(_, s) t.Text = s or "" end,
                SetDesc = function(_, s) if dLbl then dLbl.Text = s or "" end end,
                Destroy = function() f:Destroy() end,
            }
        end

        function sec.Code(_, cfgE)
            cfgE = cfgE or {}
            order += 1
            local f = new("Frame", {
                Size = UDim2.new(1, 0, 0, cfgE.Height or 64), BackgroundColor3 = C.panel,
                BackgroundTransparency = 0.1, BorderSizePixel = 0, ClipsDescendants = true, Parent = body,
            })
            f.LayoutOrder = order; corner(f, 8); stroke(f, C.stroke, 0.55, 1); padding(f, 8, 8, 8, 8)
            layout(f, Enum.FillDirection.Horizontal, 0)
            local l = new("TextButton", {
                Size = UDim2.fromScale(1, 1), LayoutOrder = 1, BackgroundTransparency = 1, BorderSizePixel = 0,
                AutoButtonColor = false, Font = Enum.Font.Code, TextSize = cfgE.CodeSize or 14, TextColor3 = C.text,
                Text = cfgE.Code or "", TextXAlignment = Enum.TextXAlignment.Left,
                TextYAlignment = Enum.TextYAlignment.Top, TextWrapped = true, Parent = f,
            })
            l.Activated:Connect(function()
                if cfgE.CanCopied == false then return end
                pcall(function() if setclipboard then setclipboard(cfgE.Code or "") end end)
                if cfgE.OnCopy then fire(cfgE.OnCopy) else WolfyUI:Notify({ Title = "Code", Content = "Copied!", Duration = 2 }) end
            end)
            return {
                Instance = f,
                SetCode = function(_, c) cfgE.Code = c; l.Text = c or "" end,
                Set = function(_, c) cfgE.Code = c; l.Text = c or "" end,
                Destroy = function() f:Destroy() end,
            }
        end

        function sec.Image(_, cfgE)
            cfgE = cfgE or {}
            order += 1
            local f = new("Frame", {
                Size = cfgE.AspectRatio and UDim2.new(1, 0, 0, 0) or UDim2.new(1, 0, 0, 120),
                BackgroundTransparency = 1, BorderSizePixel = 0, ClipsDescendants = true, Parent = body,
            })
            f.LayoutOrder = order; corner(f, cfgE.Radius or 8)
            if cfgE.AspectRatio then
                local asp = Instance.new("UIAspectRatioConstraint")
                if type(cfgE.AspectRatio) == "string" then
                    local a, b = cfgE.AspectRatio:match("(%d+)%s*:%s*(%d+)")
                    if a and b then asp.AspectRatio = tonumber(a) / tonumber(b) end
                elseif tonumber(cfgE.AspectRatio) then
                    asp.AspectRatio = tonumber(cfgE.AspectRatio)
                end
                asp.Parent = f
            end
            local img = new("ImageLabel", {
                Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0,
                Image = cfgE.Image or "", ScaleType = Enum.ScaleType.Crop, Parent = f,
            })
            return {
                Instance = f,
                Set = function(_, v) img.Image = v or "" end,
                SetImage = function(_, v) img.Image = v or "" end,
                Destroy = function() f:Destroy() end,
            }
        end

        function sec.Space(_, cfgE)
            order += 1
            local f = new("Frame", {
                Size = UDim2.new(1, 0, 0, 7 * ((cfgE and cfgE.Columns) or 1)),
                BackgroundTransparency = 1, BorderSizePixel = 0, Parent = body,
            })
            f.LayoutOrder = order
            return f
        end

        function sec.Divider(_)
            order += 1
            local f = new("Frame", {
                Size = UDim2.new(1, 0, 0, 9), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = body,
            })
            f.LayoutOrder = order
            new("Frame", {
                Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = C.stroke, BackgroundTransparency = 0.45, BorderSizePixel = 0, Parent = f,
            })
            return f
        end

        function sec.Section(_, cfgE)
            cfgE = cfgE or {}
            if cfgE.TextSize then
                -- Dipakai WindUI sebagai heading/teks di dalam section (AboutSection:Section({TextSize=..})).
                order += 1
                local t = txt(body, cfgE.Title or "", cfgE.TextSize, FB, C.text)
                t.AutomaticSize = Enum.AutomaticSize.Y; t.Size = UDim2.new(1, 0, 0, 0); t.TextWrapped = true; t.LayoutOrder = order
                if cfgE.FontWeight then t.FontFace = Font.new(FB, cfgE.FontWeight) end
                if cfgE.TextTransparency then t.TextTransparency = cfgE.TextTransparency end
                if cfgE.Title then table.insert(searchable, { obj = t, title = cfgE.Title:lower() }) end
                return {
                    Instance = t,
                    SetTitle = function(_, s) t.Text = s or "" end,
                    Destroy = function() t:Destroy() end,
                }
            end
            return createSection(body, cfgE)
        end

        function sec.Group(_)
            return createSection(body, { HideHeader = true, Box = false, Opened = true })
        end

        function sec.Paragraph(_, cfgE)
            cfgE = cfgE or {}
            order += 1
            local f = new("Frame", {
                AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
                BackgroundTransparency = 1, BorderSizePixel = 0, Parent = body,
            })
            f.LayoutOrder = order; layout(f, Enum.FillDirection.Vertical, 2)
            local t = txt(f, cfgE.Title or "", 14, FB, C.text)
            t.AutomaticSize = Enum.AutomaticSize.Y; t.Size = UDim2.new(1, 0, 0, 0); t.TextWrapped = true; t.LayoutOrder = 1
            local d = txt(f, cfgE.Text or cfgE.Desc or "", 12, FR, C.sub)
            d.AutomaticSize = Enum.AutomaticSize.Y; d.Size = UDim2.new(1, 0, 0, 0); d.TextWrapped = true; d.LayoutOrder = 2
            if cfgE.Title then table.insert(searchable, { obj = f, title = cfgE.Title:lower() }) end
            return {
                Instance = f,
                Set = function(_, cfgP)
                    if cfgP.Title then t.Text = cfgP.Title end
                    local v = cfgP.Text or cfgP.Desc
                    if v then d.Text = v end
                end,
                SetDesc = function(_, s) d.Text = s or "" end,
                SetTitle = function(_, s) t.Text = s or "" end,
                Destroy = function() f:Destroy() end,
            }
        end

        return sec
    end

    -- ===== Tab =====
    local sideOrder = 0
    local UI = {}
    function UI.Tab(cfg)
        cfg = cfg or {}
        local btn = new("TextButton", {
            Size = UDim2.new(1, 0, 0, 36), BackgroundColor3 = C.active, BackgroundTransparency = 1,
            BorderSizePixel = 0, AutoButtonColor = false, Text = "", Parent = TabScroll,
        })
        sideOrder += 1; btn.LayoutOrder = sideOrder; corner(btn, 8)
        local indentX = cfg._indent and 12 or 0
        if cfg.Border == true then stroke(btn, C.stroke, 0.55, 1) end -- default template: Border=false
        local iconLbl, titleX = nil, 12
        if type(cfg.Icon) == "string" and cfg.Icon:sub(1, 13) == "rbxassetid://" then
            new("ImageLabel", {
                Position = UDim2.fromOffset(10 + indentX, 9), Size = UDim2.fromOffset(18, 18), BackgroundTransparency = 1,
                Image = cfg.Icon, ScaleType = Enum.ScaleType.Fit, Parent = btn,
            })
            titleX = 34
        else
            local glyph = ICONS[cfg.Icon] or (type(cfg.Icon) == "string" and #cfg.Icon <= 2 and cfg.Icon) or "•"
            iconLbl = txt(btn, glyph, 15, FB, C.sub)
            iconLbl.Position = UDim2.fromOffset(10 + indentX, 0); iconLbl.Size = UDim2.fromOffset(20, 36)
            iconLbl.TextXAlignment = Enum.TextXAlignment.Center
            titleX = 36
        end
        titleX += indentX
        local title = txt(btn, cfg.Title or "Tab", 14, FM, C.sub)
        title.Position = UDim2.fromOffset(titleX, 0); title.Size = UDim2.new(1, -(titleX + 8), 1, 0); title.TextTruncate = Enum.TextTruncate.AtEnd

        local page = new("ScrollingFrame", {
            Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, Visible = false,
            ScrollBarThickness = (CONFIG.ScrollBarEnabled == false) and 0 or 3, ScrollBarImageTransparency = 0.5, ScrollBarImageColor3 = C.sub,
            CanvasSize = UDim2.fromOffset(0, 0), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = Content,
        })
        local inner = new("Frame", {
            AutomaticSize = Enum.AutomaticSize.Y, Size = UDim2.new(1, 0, 0, 0),
            BackgroundTransparency = 1, BorderSizePixel = 0, Parent = page,
        })
        padding(inner, 12, 12, 12, 12); layout(inner, Enum.FillDirection.Vertical, 12)

        local entry = { btn = btn, page = page, title = title, iconLbl = iconLbl }
        table.insert(tabs, entry)
        btn.Activated:Connect(function() selectTab(entry) end)
        if #tabs == 1 then selectTab(entry) end

        -- Elemen bisa dibuat langsung di Tab (Tab:Toggle, Tab:Space, ...) persis WindUI.
        -- Container direct dibuat malas (lazy) supaya urutannya ngikutin urutan pemanggilan.
        local directSec = nil
        local function ensureDirect()
            if not directSec then
                directSec = createSection(inner, { HideHeader = true, Box = false, Opened = true })
            end
            return directSec
        end
        local tabObj = {
            Section = function(_, c) return createSection(inner, c) end,
            Group = function(_) return createSection(inner, { HideHeader = true, Box = false, Opened = true }) end,
            Select = function() selectTab(entry) end,
        }
        for _, name in ipairs({ "Toggle", "Button", "Input", "Dropdown", "Paragraph", "Slider", "Colorpicker", "Keybind", "ProgressBar", "Code", "Image", "Space", "Divider" }) do
            tabObj[name] = function(_, c) return ensureDirect()[name](_, c) end
        end
        return tabObj
    end

    drag(TopBar, Win)

    -- Resize dari pojok kanan bawah (Resizable/MinSize/MaxSize persis template)
    local ResizeBtn = new("TextButton", {
        AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, 0, 1, 0), Size = UDim2.fromOffset(20, 20),
        BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, Text = "", Visible = CONFIG.Resizable ~= false, Parent = Win,
    })
    do
        local rDrag, rStart, rSize = false, nil, nil
        ResizeBtn.InputBegan:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                rDrag, rStart, rSize = true, input.Position, Win.AbsoluteSize
            end
        end)
        UserInput.InputChanged:Connect(function(input)
            if rDrag and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
                local d = input.Position - rStart
                local mn, mx = CONFIG.MinSize or Vector2.new(460, 290), CONFIG.MaxSize or Vector2.new(860, 560)
                Win.Size = UDim2.fromOffset(
                    math.clamp(rSize.X + d.X, mn.X, mx.X),
                    math.clamp(rSize.Y + d.Y, mn.Y, mx.Y))
            end
        end)
        UserInput.InputEnded:Connect(function(input)
            if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                rDrag = false
            end
        end)
    end

    -- ===== Floating toggle 44x44 (drag = pindah, tap = buka/tutup) =====
    local ToggleGui = new("ScreenGui", {
        Name = CONFIG.ToggleName, ResetOnSpawn = false, IgnoreGuiInset = false, DisplayOrder = 999, Parent = Parent,
    })
    local ToggleBtn = new("TextButton", {
        Name = "ToggleBtn", Position = UDim2.new(0, 18, 0.45, 0),
        Size = UDim2.fromOffset(44, 44), BackgroundColor3 = Color3.fromRGB(16, 16, 20),
        BackgroundTransparency = 0.15, BorderSizePixel = 0, AutoButtonColor = false, Text = "", Parent = ToggleGui,
    })
    corner(ToggleBtn, 12); stroke(ToggleBtn, C.stroke, 0.35, 1.2)
    new("ImageLabel", {
        Name = "Icon", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
        Size = UDim2.fromScale(0.76, 0.76), BackgroundTransparency = 1, Image = CONFIG.Icon,
        ScaleType = Enum.ScaleType.Fit, Parent = ToggleBtn,
    })
    drag(ToggleBtn, ToggleBtn, function()
        -- Animasi shrink toggle persis template: 44->38 (0.08s) lalu balik 44 (0.12s), window langsung toggle.
        TweenSvc:Create(ToggleBtn, TweenInfo.new(0.08), { Size = UDim2.fromOffset(38, 38) }):Play()
        task.delay(0.08, function()
            TweenSvc:Create(ToggleBtn, TweenInfo.new(0.12), { Size = UDim2.fromOffset(44, 44) }):Play()
        end)
        setWin(not Win.Visible)
    end)

    local WindowObj = {
        Tab = UI.Tab,
        -- Hierarchy WindUI asli: Window:Section (grup di sidebar) -> Section:Tab (tab di bawah grup).
        Section = function(_, cfgS)
            sideOrder += 1
            local hdr = new("Frame", {
                Size = UDim2.new(1, 0, 0, 22), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = TabScroll,
            })
            hdr.LayoutOrder = sideOrder
            local hl = txt(hdr, (cfgS and cfgS.Title) or "", 12, FB, C.sub)
            hl.Size = UDim2.fromScale(1, 1); hl.TextTruncate = Enum.TextTruncate.AtEnd
            return {
                Tab = function(_, cfgT)
                    cfgT = cfgT or {}
                    cfgT._indent = true
                    return UI.Tab(cfgT)
                end,
            }
        end,
        Divider = function()
            sideOrder += 1
            local d = new("Frame", {
                Size = UDim2.new(1, 0, 0, 9), BackgroundTransparency = 1, BorderSizePixel = 0, Parent = TabScroll,
            })
            d.LayoutOrder = sideOrder
            new("Frame", {
                Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 0.5, 0), AnchorPoint = Vector2.new(0, 0.5),
                BackgroundColor3 = C.stroke, BackgroundTransparency = 0.6, BorderSizePixel = 0, Parent = d,
            })
        end,
        Tag = function(_, cfgT) cfgT = cfgT or {}; return pill(cfgT.Title or "", cfgT.Color, cfgT.Radius) end,
        EditOpenButton = function(_, cfgB)
            -- Open button bawaan dimatikan; floating toggle custom (44x44) di bawah yang dipakai, persis template.
        end,
        Toggle = function() setWin(not Win.Visible) end,
        Open = function() setWin(true) end,
        Close = function() setWin(false) end,
        OnOpen = function(_, f) if f then table.insert(openCbs, f) end end,
        OnClose = function(_, f) if f then table.insert(closeCbs, f) end end,
        OnDestroy = function(_, f) if f then table.insert(destroyCbs, f) end end,
        Destroy = function()
            setWin(false)
            for _, f in ipairs(destroyCbs) do pcall(f) end
            ToggleGui:Destroy()
            Gui:Destroy()
            _created = nil -- boleh CreateWindow lagi setelah Destroy
        end,
        SetTitle = function(_, t) TitleLbl.Text = t or "" end,
        SetAuthor = function(_, t) AuthorLbl.Text = t or "" end,
        SetSize = function(_, s) if s then Win.Size = s end end,
        SetBackgroundImage = function(_, id) BgImg.Image = id or "" end,
        SetBackgroundImageTransparency = function(_, v) BgImg.ImageTransparency = v or 0 end,
        SetBackgroundTransparency = function(_, v) ShadeFrame.BackgroundTransparency = v or 0 end,
        SetUIScale = function(_, v) WinScale.Scale = v or 1 end,
        GetUIScale = function(_, v) if v then WinScale.Scale = v end return WinScale.Scale end,
        SetToTheCenter = function() Win.Position = UDim2.fromScale(0.5, 0.5) end,
        IsResizable = function(_, v)
            if v ~= nil then CONFIG.Resizable = v; if ResizeBtn then ResizeBtn.Visible = v end end
            return CONFIG.Resizable ~= false
        end,
        ToggleFullscreen = function()
            if fullscreen then
                if prevSize then Win.Size = prevSize end
                fullscreen = false
            else
                prevSize = Win.Size
                Win.Size = UDim2.fromOffset(Gui.AbsoluteSize.X, Gui.AbsoluteSize.Y)
                fullscreen = true
            end
        end,
        SetToggleKey = function(_, k) toggleKey = k end,
        SelectTab = function(_, t) if t and t.Select then t.Select() end end,
    }
    _created = WindowObj
    return WindowObj
end

-- Mode LANGSUNG: kalau file ini di-execute mentah (loadstring(raw)() tanpa CreateWindow
-- setelahnya, misalnya dari shortcut executor), window tes dibuat otomatis frame berikutnya.
-- Kalau script kamu manggil CreateWindow sendiri, config kamulah yang dipakai (cek _created).
task.defer(function()
    if _created then return end
    local Window = WolfyUI:CreateWindow({})
    local T = Window:Tab({ Title = "Main", Icon = "home" })
    local S = T:Section({ Title = "Tes", Opened = true })
    S:Toggle({ Title = "Toggle tes", Callback = function(v) print("[WolfyUI] toggle:", v) end })
    S:Button({ Title = "Tutup UI", Callback = function() Window:Close() end })
    print("[WolfyUI] mode langsung aktif: window tes muncul, floating icon buat buka/tutup")
end)

return WolfyUI
