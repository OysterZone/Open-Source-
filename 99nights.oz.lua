local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

-- =========================================================================
-- oz UI layer (oz.cc / Rivals UI). The oz UI library is embedded below, so
-- this file is fully standalone. Every tab, section, toggle, slider,
-- dropdown and button is created through it. Kept inside one function so it
-- adds no top-level locals.
-- =========================================================================
local Window, Tabs = (function()
    local lib = (function()
local UIS = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")

local lib = {
    Scheme = {
        BackgroundColor = Color3.fromRGB(15, 8, 20),
        MainColor = Color3.fromRGB(28, 15, 34),
        AccentColor = Color3.fromRGB(255, 122, 24),
        OutlineColor = Color3.fromRGB(94, 45, 120),
        Outline = Color3.fromRGB(94, 45, 120),
        FontColor = Color3.fromRGB(255, 232, 208),
        Font = Font.fromEnum(Enum.Font.GothamMedium),
    },
    Registry = setmetatable({}, { __mode = "k" }),
    Options = {}, Toggles = {},
    Toggled = false, ActiveTab = nil, ShowCustomCursor = false,
    CornerRadius = 6, DPIScale = 1, NotifyOnError = false, ForceCheckbox = true,
    FXEnabled = false, Unloaded = false, _unloadCbs = {}, _conns = {}, _upd = {},
    _texts = setmetatable({}, { __mode = "k" }),
}

local function col(key)
    local s = lib.Scheme
    if key == "Dim" then return s.FontColor:Lerp(s.BackgroundColor, 0.45)
    elseif key == "Raised" then return s.MainColor:Lerp(s.FontColor, 0.06)
    elseif key == "Hover" then return s.MainColor:Lerp(s.FontColor, 0.16)
    elseif key == "Deep" then return s.BackgroundColor:Lerp(Color3.new(0, 0, 0), 0.3)
    elseif key == "Danger" then return Color3.fromRGB(224, 76, 88)
    elseif key == "Glow" then return s.OutlineColor:Lerp(Color3.new(1, 1, 1), 0.28)
    elseif key == "Blood" then return Color3.fromRGB(170, 18, 36)
    end
    return s[key]
end

local function mk(class, props)
    local o = Instance.new(class)
    if class == "Frame" or class == "TextButton" or class == "TextLabel" or class == "TextBox"
        or class == "ScrollingFrame" or class == "ImageLabel" or class == "CanvasGroup" then
        o.BorderSizePixel = 0
    end
    local parent
    for k, v in pairs(props or {}) do
        if k == "Parent" then parent = v else o[k] = v end
    end
    if parent then o.Parent = parent end
    return o
end

local GLASS_T = { BackgroundColor = 0.12, MainColor = 0.3, Raised = 0.3, Hover = 0.3 }
local glassed = setmetatable({}, { __mode = "k" })
local function bind(inst, map)
    lib.Registry[inst] = map
    for p, k in pairs(map) do
        local c = col(k)
        if c ~= nil then pcall(function() inst[p] = c end) end
    end
    if lib.Glass and map.BackgroundColor3 and GLASS_T[map.BackgroundColor3] then
        pcall(function()
            if inst.BackgroundTransparency == 0 then
                inst.BackgroundTransparency = GLASS_T[map.BackgroundColor3]
                glassed[inst] = true
            end
        end)
    end
    return inst
end

function lib:SetGlass(on)
    on = on == true
    lib.Glass = on
    for inst, map in pairs(lib.Registry) do
        if typeof(inst) == "Instance" and inst:IsA("GuiObject") and map.BackgroundColor3 and GLASS_T[map.BackgroundColor3] then
            pcall(function()
                if on then
                    if inst.BackgroundTransparency == 0 then
                        inst.BackgroundTransparency = GLASS_T[map.BackgroundColor3]
                        glassed[inst] = true
                    end
                elseif glassed[inst] then
                    inst.BackgroundTransparency = 0
                    glassed[inst] = nil
                end
            end)
        end
    end
    local m = lib._main
    if m then
        local sheen = m:FindFirstChild("GlassSheen")
        if on and not sheen then
            sheen = Instance.new("UIGradient")
            sheen.Name = "GlassSheen"
            sheen.Rotation = 135
            sheen.Color = ColorSequence.new(Color3.new(1, 1, 1), Color3.fromRGB(150, 160, 190))
            sheen.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.04) })
            sheen.Parent = m
        elseif not on and sheen then
            sheen:Destroy()
        end
    end
    for _, f in ipairs(lib._upd) do pcall(f) end
end

local function corner(inst, r)
    -- Global Chat look: sharp square corners everywhere
    return mk("UICorner", { CornerRadius = UDim.new(0, 0), Parent = inst })
end
local function stroke(inst, key, th)
    local s = mk("UIStroke", { Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = inst })
    bind(s, { Color = key or "OutlineColor" })
    return s
end
local function pad(inst, l, t, r, b)
    return mk("UIPadding", {
        PaddingLeft = UDim.new(0, l or 0), PaddingTop = UDim.new(0, t or 0),
        PaddingRight = UDim.new(0, r or 0), PaddingBottom = UDim.new(0, b or 0), Parent = inst,
    })
end
local function vlist(inst, gap)
    return mk("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, gap or 0), Parent = inst })
end

local function setFont(o) pcall(function() o.FontFace = lib.Scheme.Font end) end
local function txt(parent, text, size, key, props)
    props = props or {}
    local bold = props.bold
    props.bold = nil
    local o = mk("TextLabel", {
        BackgroundTransparency = 1, Text = tostring(text or ""), TextSize = size or 13,
        TextXAlignment = Enum.TextXAlignment.Left, TextYAlignment = Enum.TextYAlignment.Center,
        TextTruncate = Enum.TextTruncate.AtEnd, Parent = parent,
    })
    for k, v in pairs(props) do o[k] = v end
    bind(o, { TextColor3 = key or "FontColor" })
    if bold then pcall(function() o.FontFace = Font.fromEnum(Enum.Font.GothamBold) end)
    else lib._texts[o] = true setFont(o) end
    return o
end

local function connect(sig, fn)
    local c = sig:Connect(fn)
    lib._conns[#lib._conns + 1] = c
    return c
end

local function tween(inst, props, t)
    pcall(function()
        TweenService:Create(inst, TweenInfo.new(t or 0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
    end)
end

local function isPress(i) return i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch end
local function isMove(i) return i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch end

local function viewport()
    local cam = Workspace.CurrentCamera
    return cam and cam.ViewportSize or Vector2.new(1280, 720)
end

local function safe(fn, ...)
    if type(fn) ~= "function" then return end
    local ok, err = pcall(fn, ...)
    if not ok and not lib._warned then
        lib._warned = true
        warn("[OzUI] callback error: " .. tostring(err))
    end
end

local gui = mk("ScreenGui", {
    Name = "OzUI", ResetOnSpawn = false, IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 1000,
})
pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
do
    local parent
    if not parent then pcall(function() parent = (gethui and gethui()) or game:GetService("CoreGui") end) end
    if not parent then parent = game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui") end
    pcall(function() for _, c in ipairs(parent:GetChildren()) do if c.Name == "OzUI" and c ~= gui then c:Destroy() end end end)
    gui.Parent = parent
end
lib.ScreenGui = gui

local modal = mk("TextButton", { Name = "Modal", Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(0, 0), Modal = false, Parent = gui })

local notifHolder = mk("Frame", {
    Name = "Notifications", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0),
    Position = UDim2.new(1, -14, 0, 14), Size = UDim2.new(0, 270, 1, -28), ZIndex = 200, Parent = gui,
})
do
    local l = vlist(notifHolder, 8)
    l.HorizontalAlignment = Enum.HorizontalAlignment.Right
end

local tipFrame = bind(mk("Frame", {
    Name = "Tooltip", Visible = false, AutomaticSize = Enum.AutomaticSize.XY, ZIndex = 300, Parent = gui,
}), { BackgroundColor3 = "Deep" })
corner(tipFrame, 5) stroke(tipFrame, "AccentColor") pad(tipFrame, 8, 5, 8, 5)
local tipLabel = txt(tipFrame, "", 12, "FontColor", { AutomaticSize = Enum.AutomaticSize.XY, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, ZIndex = 301 })
tipLabel.Size = UDim2.fromOffset(0, 0)

local cursor = bind(mk("Frame", { Name = "Cursor", Visible = false, Size = UDim2.fromOffset(8, 8), AnchorPoint = Vector2.new(0.5, 0.5), ZIndex = 400, Parent = gui }), { BackgroundColor3 = "AccentColor" })
corner(cursor, 4)
pcall(function() cursor.Active = false end)

local function tooltip(obj, text)
    if type(text) ~= "string" or text == "" then return end
    connect(obj.MouseEnter, function() lib._tipObj, lib._tipText, lib._tipSince = obj, text, os.clock() end)
    connect(obj.MouseLeave, function()
        if lib._tipObj == obj then lib._tipObj = nil tipFrame.Visible = false end
    end)
end

connect(RunService.RenderStepped, function()
    local m = UIS:GetMouseLocation()
    if lib._tipObj and lib.Toggled and os.clock() - (lib._tipSince or 0) > 0.45 then
        tipLabel.Text = lib._tipText
        local vp = viewport()
        local sz = tipFrame.AbsoluteSize
        local x = math.min(m.X + 14, vp.X - sz.X - 6)
        local y = math.min(m.Y + 18, vp.Y - sz.Y - 6)
        tipFrame.Position = UDim2.fromOffset(x, y)
        tipFrame.Visible = true
    elseif tipFrame.Visible then
        tipFrame.Visible = false
    end
    if lib.ShowCustomCursor and lib.Toggled then
        cursor.Position = UDim2.fromOffset(m.X, m.Y)
        cursor.Visible = true
        if not lib._cursorHidden then lib._cursorHidden = true pcall(function() UIS.MouseIconEnabled = false end) end
    elseif lib._cursorHidden then
        lib._cursorHidden = false
        cursor.Visible = false
        pcall(function() UIS.MouseIconEnabled = true end)
    end
end)

function lib:Notify(data)
    if type(data) == "string" then data = { Description = data } end
    data = data or {}
    local title = tostring(data.Title or "")
    local desc = tostring(data.Description or data.Text or "")
    local dur = tonumber(data.Time) or 4
    local card = bind(mk("CanvasGroup", {
        Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, GroupTransparency = 1, ZIndex = 200, Parent = notifHolder,
    }), { BackgroundColor3 = "MainColor" })
    corner(card, 7) stroke(card, "OutlineColor")
    local inner = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = card })
    pad(inner, 12, 9, 12, 12) vlist(inner, 3)
    local accent = bind(mk("Frame", { Size = UDim2.new(0, 3, 1, 0), Parent = card }), { BackgroundColor3 = "AccentColor" })
    if title ~= "" then
        txt(inner, title, 13, "AccentColor", { Size = UDim2.new(1, 0, 0, 16), bold = true, LayoutOrder = 1 })
    end
    if desc ~= "" then
        txt(inner, desc, 12, "FontColor", { Size = UDim2.new(1, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.Y, TextWrapped = true, TextTruncate = Enum.TextTruncate.None, LayoutOrder = 2 })
    end
    local bar = bind(mk("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 2), Parent = card }), { BackgroundColor3 = "AccentColor" })
    tween(card, { GroupTransparency = 0 }, 0.18)
    tween(bar, { Size = UDim2.new(0, 0, 0, 2) }, dur)
    task.delay(dur, function()
        if not card.Parent then return end
        tween(card, { GroupTransparency = 1 }, 0.25)
        task.wait(0.28)
        pcall(function() card:Destroy() end)
    end)
end

local function closePopup()
    local p = lib._popup
    if p then lib._popup = nil pcall(p.close) end
end

local function openPopup(anchor, nomW, nomH, onClose)
    closePopup()
    local s = lib.DPIScale
    local blocker = mk("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 90, Parent = gui })
    local pop = bind(mk("Frame", { Size = UDim2.fromOffset(nomW * s, nomH * s), ZIndex = 100, Parent = gui }), { BackgroundColor3 = "Deep" })
    corner(pop, 6) stroke(pop, "AccentColor")
    local vp = viewport()
    local ap, asz = anchor.AbsolutePosition, anchor.AbsoluteSize
    local x = math.clamp(ap.X, 4, math.max(4, vp.X - nomW * s - 4))
    local y = ap.Y + asz.Y + 3
    if y + nomH * s > vp.Y - 4 then y = math.max(4, ap.Y - nomH * s - 3) end
    pop.Position = UDim2.fromOffset(x, y)
    local inner = mk("Frame", { BackgroundTransparency = 1, Size = UDim2.fromOffset(nomW, nomH), ZIndex = 100, Parent = pop })
    mk("UIScale", { Scale = s, Parent = inner })
    local function close()
        pcall(function() blocker:Destroy() end)
        pcall(function() pop:Destroy() end)
        if onClose then pcall(onClose) end
    end
    blocker.Activated:Connect(function() closePopup() end)
    lib._popup = { close = close }
    return inner, pop
end

local El = {}
El.__index = El
function El:SetVisible(b) self.Holder.Visible = (b ~= false) end
function El:SetDisabled(b) self.Disabled = (b == true) if self._paint then self._paint() end end
function El:SetText(t)
    self.Text = tostring(t or "")
    if self._label then self._label.Text = self.Text end
end
function El:OnChanged(fn)
    self._cbs[#self._cbs + 1] = fn
    return { Disconnect = function() local i = table.find(self._cbs, fn) if i then table.remove(self._cbs, i) end end }
end
function El:_fire(...)
    safe(self._cb, ...)
    for _, f in ipairs(self._cbs) do safe(f, ...) end
end
function El:Destroy()
    if self._id then
        if lib.Options[self._id] == self then lib.Options[self._id] = nil end
        if lib.Toggles[self._id] == self then lib.Toggles[self._id] = nil end
    end
    pcall(function() self.Holder:Destroy() end)
end

local function newEl(kind, id, cb, holder)
    local el = setmetatable({ Type = kind, Holder = holder, _cbs = {}, _cb = cb, _id = id }, El)
    if id then
        lib.Options[id] = el
        if kind == "Toggle" then lib.Toggles[id] = el end
    end
    return el
end

local function paintHook(fn)
    lib._upd[#lib._upd + 1] = fn
    fn()
    return fn
end

local SHORT = {
    RightControl = "RCtrl", LeftControl = "LCtrl", RightShift = "RShift", LeftShift = "LShift",
    RightAlt = "RAlt", LeftAlt = "LAlt", Return = "Enter", Backspace = "Bksp", Delete = "Del",
    Insert = "Ins", PageUp = "PgUp", PageDown = "PgDn", CapsLock = "Caps", Escape = "Esc",
}

local function ensureHost(el)
    if el._host then return el._host end
    local host = mk("Frame", {
        Name = "Pickers", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5),
        Position = UDim2.new(1, 0, 0, el._hostY or 12), Size = UDim2.fromOffset(0, 20),
        AutomaticSize = Enum.AutomaticSize.X, ZIndex = 5, Parent = el.Holder,
    })
    local l = mk("UIListLayout", {
        FillDirection = Enum.FillDirection.Horizontal, HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 4), Parent = host,
    })
    el._host = host
    el._pw = 0
    return host
end
local function reserve(el, w)
    el._pw = (el._pw or 0) + w + 4
    if el._shrink then el._shrink(el._pw) end
end

local function hsvOf(c) local h, s, v = c:ToHSV() return h, s, v end

local function attachPickers(el)
    function el:AddColorPicker(id, o)
        o = o or {}
        local host = ensureHost(el)
        local p = newEl("ColorPicker", id, o.Callback, el.Holder)
        p.Value = typeof(o.Default) == "Color3" and o.Default or Color3.new(1, 1, 1)
        p.Transparency = tonumber(o.Transparency) or 0
        p.HasAlpha = o.Transparency ~= nil
        p.Title = o.Title
        p.Hue, p.Sat, p.Vib = hsvOf(p.Value)
        local sw = mk("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(24, 14), LayoutOrder = (el._pn or 0) + 1, ZIndex = 6, Parent = host })
        el._pn = (el._pn or 0) + 1
        corner(sw, 4) stroke(sw, "OutlineColor")
        p._sw = sw
        local function paint() sw.BackgroundColor3 = p.Value sw.BackgroundTransparency = p.Transparency end
        paint()
        reserve(el, 24)
        function p:SetValueRGB(c, a)
            if typeof(c) ~= "Color3" then return end
            p.Value = c
            if a ~= nil then p.Transparency = tonumber(a) or 0 end
            p.Hue, p.Sat, p.Vib = hsvOf(c)
            paint()
            p:_fire(p.Value)
        end
        function p:SetValue(v)
            if typeof(v) == "Color3" then return p:SetValueRGB(v) end
            if type(v) == "table" then
                local c = Color3.fromHSV(tonumber(v[1]) or 0, tonumber(v[2]) or 0, tonumber(v[3]) or 1)
                return p:SetValueRGB(c, v[4])
            end
        end
        function p:Display() paint() end
        sw.Activated:Connect(function()
            if el.Disabled then return end
            local W = 196
            local H = p.HasAlpha and 196 or 176
            local inner = openPopup(sw, W, H)
            local sv = mk("Frame", { Position = UDim2.fromOffset(8, 8), Size = UDim2.fromOffset(158, 112), ZIndex = 101, Parent = inner })
            corner(sv, 4)
            local white = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 102, Parent = sv })
            corner(white, 4)
            mk("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }), Parent = white })
            local black = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = Color3.new(0, 0, 0), ZIndex = 103, Parent = sv })
            corner(black, 4)
            mk("UIGradient", { Rotation = 90, Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 1), NumberSequenceKeypoint.new(1, 0) }), Parent = black })
            local knob = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(10, 10), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 105, Parent = sv })
            corner(knob, 5)
            mk("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1.5, Parent = knob })
            local hue = mk("Frame", { Position = UDim2.fromOffset(174, 8), Size = UDim2.fromOffset(14, 112), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 101, Parent = inner })
            corner(hue, 4)
            local seq = {}
            for i = 0, 6 do seq[#seq + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV(math.min(i / 6, 0.999), 1, 1)) end
            mk("UIGradient", { Rotation = 90, Color = ColorSequence.new(seq), Parent = hue })
            local hmark = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 4, 0, 4), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 105, Parent = hue })
            corner(hmark, 2)
            mk("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, Parent = hmark })
            local alpha, amark, abase
            local y2 = 128
            if p.HasAlpha then
                alpha = bind(mk("Frame", { Position = UDim2.fromOffset(8, 128), Size = UDim2.fromOffset(180, 12), ZIndex = 101, Parent = inner }), { BackgroundColor3 = "Raised" })
                corner(alpha, 4)
                abase = mk("Frame", { Size = UDim2.fromScale(1, 1), BackgroundColor3 = p.Value, ZIndex = 102, Parent = alpha })
                corner(abase, 4)
                mk("UIGradient", { Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 1) }), Parent = abase })
                amark = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(0, 4, 1, 4), Position = UDim2.fromScale(0, 0.5), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 105, Parent = alpha })
                corner(amark, 2)
                mk("UIStroke", { Color = Color3.new(0, 0, 0), Thickness = 1, Parent = amark })
                y2 = 148
            end
            local hex = bind(mk("TextBox", {
                Position = UDim2.fromOffset(8, y2 + 4), Size = UDim2.fromOffset(110, 24), Text = "", ClearTextOnFocus = false,
                TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 101, Parent = inner,
            }), { BackgroundColor3 = "Raised", TextColor3 = "FontColor" })
            corner(hex, 4) stroke(hex, "OutlineColor") pad(hex, 8, 0, 8, 0) setFont(hex)
            local prev = mk("Frame", { Position = UDim2.fromOffset(126, y2 + 4), Size = UDim2.fromOffset(62, 24), ZIndex = 101, Parent = inner })
            corner(prev, 4) stroke(prev, "OutlineColor")
            local function hexOf(c)
                return string.format("#%02X%02X%02X", math.floor(c.R * 255 + 0.5), math.floor(c.G * 255 + 0.5), math.floor(c.B * 255 + 0.5))
            end
            local function visuals()
                sv.BackgroundColor3 = Color3.fromHSV(p.Hue, 1, 1)
                knob.Position = UDim2.fromScale(p.Sat, 1 - p.Vib)
                hmark.Position = UDim2.new(0.5, 0, p.Hue, 0)
                if abase then abase.BackgroundColor3 = p.Value amark.Position = UDim2.new(p.Transparency, 0, 0.5, 0) end
                prev.BackgroundColor3 = p.Value
                prev.BackgroundTransparency = p.Transparency
                if not hex:IsFocused() then hex.Text = hexOf(p.Value) end
            end
            local function commit()
                p.Value = Color3.fromHSV(p.Hue, p.Sat, p.Vib)
                paint()
                visuals()
                p:_fire(p.Value)
            end
            visuals()
            local function dragOn(frame, fn)
                frame.InputBegan:Connect(function(i)
                    if not isPress(i) then return end
                    fn(i.Position)
                    local mc, ec
                    mc = UIS.InputChanged:Connect(function(m) if isMove(m) then fn(m.Position) end end)
                    ec = UIS.InputEnded:Connect(function(e) if isPress(e) then mc:Disconnect() ec:Disconnect() end end)
                end)
            end
            dragOn(sv, function(pos)
                p.Sat = math.clamp((pos.X - sv.AbsolutePosition.X) / math.max(sv.AbsoluteSize.X, 1), 0, 1)
                p.Vib = 1 - math.clamp((pos.Y - sv.AbsolutePosition.Y) / math.max(sv.AbsoluteSize.Y, 1), 0, 1)
                commit()
            end)
            dragOn(hue, function(pos)
                p.Hue = math.clamp((pos.Y - hue.AbsolutePosition.Y) / math.max(hue.AbsoluteSize.Y, 1), 0, 0.999)
                commit()
            end)
            if alpha then
                dragOn(alpha, function(pos)
                    p.Transparency = math.clamp((pos.X - alpha.AbsolutePosition.X) / math.max(alpha.AbsoluteSize.X, 1), 0, 1)
                    paint()
                    visuals()
                    p:_fire(p.Value)
                end)
            end
            hex.FocusLost:Connect(function()
                local h = hex.Text:gsub("#", "")
                if #h == 6 and h:match("^%x+$") then
                    local r, g, b = tonumber(h:sub(1, 2), 16), tonumber(h:sub(3, 4), 16), tonumber(h:sub(5, 6), 16)
                    local c = Color3.fromRGB(r, g, b)
                    p.Value = c
                    p.Hue, p.Sat, p.Vib = hsvOf(c)
                    paint()
                    p:_fire(p.Value)
                end
                visuals()
            end)
        end)
        return p
    end

    function el:AddKeyPicker(id, o)
        o = o or {}
        local host = ensureHost(el)
        local modes = {}
        for _, m in ipairs(o.Modes or { "Always", "Toggle", "Hold" }) do modes[#modes + 1] = m end
        if #modes == 0 then modes = { "Toggle" } end
        local p = newEl("KeyPicker", id, o.Callback, el.Holder)
        p.Value = (type(o.Default) == "string" and o.Default ~= "") and o.Default or "None"
        p.Mode = table.find(modes, o.Mode) and o.Mode or modes[1]
        p.Toggled = false
        p.NoUI = o.NoUI == true
        p.Text = o.Text
        local btn = bind(mk("TextButton", {
            AutoButtonColor = false, Size = UDim2.fromOffset(62, 20), TextSize = 11, ZIndex = 6,
            LayoutOrder = (el._pn or 0) + 1, Parent = host,
        }), { BackgroundColor3 = "Raised", TextColor3 = "FontColor" })
        el._pn = (el._pn or 0) + 1
        corner(btn, 4) stroke(btn, "OutlineColor") setFont(btn)
        btn.TextTruncate = Enum.TextTruncate.AtEnd
        local function show() btn.Text = SHORT[p.Value] or p.Value end
        show()
        reserve(el, 62)
        local function changed()
            show()
            safe(o.ChangedCallback, p.Value, p.Mode)
            for _, f in ipairs(p._cbs) do safe(f, p.Value) end
        end
        function p:SetValue(v)
            if type(v) == "table" then
                local k, m = v[1], v[2]
                if typeof(k) == "EnumItem" then k = k.Name end
                if type(k) == "string" and k ~= "" then p.Value = k else p.Value = "None" end
                if type(m) == "string" and table.find(modes, m) then p.Mode = m end
            elseif type(v) == "string" then
                p.Value = v
            end
            changed()
        end
        function p:GetState()
            if p.Mode == "Always" then return true end
            if p.Value == "None" then return false end
            local ok, kc = pcall(function() return Enum.KeyCode[p.Value] end)
            if p.Mode == "Hold" and ok and kc then return UIS:IsKeyDown(kc) end
            return p.Toggled
        end
        local listening
        local function finish(name)
            if name then p.Value = name changed() else show() end
            listening = nil
            task.delay(0.15, function() lib._listening = false end)
        end
        btn.MouseButton1Click:Connect(function()
            if listening or el.Disabled then return end
            lib._listening = true
            btn.Text = "..."
            local conn
            listening = true
            conn = UIS.InputBegan:Connect(function(i)
                local name
                if i.UserInputType == Enum.UserInputType.Keyboard then
                    name = (i.KeyCode == Enum.KeyCode.Escape) and "None" or i.KeyCode.Name
                elseif i.UserInputType == Enum.UserInputType.MouseButton1 then name = "MB1"
                elseif i.UserInputType == Enum.UserInputType.MouseButton2 then name = "MB2"
                elseif i.UserInputType == Enum.UserInputType.MouseButton3 then name = "MB3"
                end
                if name then conn:Disconnect() finish(name) end
            end)
        end)
        btn.MouseButton2Click:Connect(function()
            if #modes < 2 or el.Disabled then return end
            local inner = openPopup(btn, 86, #modes * 24 + 8)
            for idx, m in ipairs(modes) do
                local b = mk("TextButton", {
                    Position = UDim2.fromOffset(4, 4 + (idx - 1) * 24), Size = UDim2.fromOffset(78, 22), AutoButtonColor = false,
                    Text = m, TextSize = 12, BackgroundTransparency = (m == p.Mode) and 0 or 1, ZIndex = 101, Parent = inner,
                })
                bind(b, { TextColor3 = (m == p.Mode) and "AccentColor" or "FontColor", BackgroundColor3 = "Raised" })
                corner(b, 4) setFont(b)
                b.Activated:Connect(function() p.Mode = m closePopup() changed() end)
            end
        end)
        return p
    end
end

local GB = {}
GB.__index = GB

function GB:_holder(h, auto)
    self._n = (self._n or 0) + 1
    local f = mk("Frame", { Name = "Row", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, h), LayoutOrder = self._n, Parent = self.Content })
    if auto then f.AutomaticSize = Enum.AutomaticSize.Y end
    return f
end

function GB:AddToggle(id, o)
    o = o or {}
    local holder = self:_holder(lib.Mobile and 34 or 24)
    local el = newEl("Toggle", id, o.Callback, holder)
    el.Value = o.Default == true
    el.Text = tostring(o.Text or "")
    local box = mk("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 0, 0.5, 0), Size = UDim2.fromOffset(32, 17), Parent = holder })
    corner(box, 9)
    local st = mk("UIStroke", { Thickness = 1, Parent = box })
    local fill = mk("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 2, 0.5, 0), Size = UDim2.fromOffset(13, 13), Parent = box })
    corner(fill, 7)
    local label = txt(holder, el.Text, 13, "FontColor", { Position = UDim2.fromOffset(42, 0), Size = UDim2.new(1, -42, 1, 0) })
    el._label = label
    el._shrink = function(pw) label.Size = UDim2.new(1, -(42 + pw), 1, 0) end
    local btn = mk("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = holder })
    el._paint = paintHook(function()
        tween(box, { BackgroundColor3 = el.Value and col("AccentColor") or col("Raised") }, 0.14)
        st.Color = el.Value and col("AccentColor") or col("OutlineColor")
        tween(fill, { BackgroundColor3 = el.Value and Color3.new(1, 1, 1) or col("Dim"), Position = UDim2.new(0, el.Value and 17 or 2, 0.5, 0) }, 0.14)
        label.TextTransparency = el.Disabled and 0.55 or 0
    end)
    function el:SetValue(v)
        v = v == true
        if v == el.Value then return end
        el.Value = v
        el._paint()
        el:_fire(v)
    end
    btn.Activated:Connect(function()
        if el.Disabled then return end
        el:SetValue(not el.Value)
        if lib.ToggleToasts and el.Text ~= "" then
            pcall(function() lib:Notify({ Title = el.Text, Description = el.Value and "Enabled" or "Disabled", Time = 1.4 }) end)
        end
    end)
    tooltip(btn, o.Tooltip)
    attachPickers(el)
    return el
end

function GB:AddSlider(id, o)
    o = o or {}
    local holder = self:_holder(40)
    local el = newEl("Slider", id, o.Callback, holder)
    local minv, maxv = tonumber(o.Min) or 0, tonumber(o.Max) or 100
    if maxv <= minv then maxv = minv + 1 end
    local r = tonumber(o.Rounding) or 0
    local suffix = tostring(o.Suffix or "")
    local function round(v) local m = 10 ^ r return math.floor(v * m + 0.5) / m end
    el.Value = math.clamp(round(tonumber(o.Default) or minv), minv, maxv)
    el.Text = tostring(o.Text or "")
    el.Min, el.Max = minv, maxv
    local label = txt(holder, el.Text, 13, "FontColor", { Size = UDim2.new(1, -70, 0, 16) })
    el._label = label
    local valLbl = txt(holder, "", 12, "Dim", { Position = UDim2.new(1, -70, 0, 0), Size = UDim2.fromOffset(70, 16), TextXAlignment = Enum.TextXAlignment.Right })
    local bar = mk("Frame", { Position = UDim2.fromOffset(0, 25), Size = UDim2.new(1, 0, 0, 8), Parent = holder })
    corner(bar, 4)
    local fillF = mk("Frame", { Size = UDim2.fromScale(0, 1), Parent = bar })
    corner(fillF, 4)
    local fillG = mk("UIGradient", { Parent = fillF })
    local knob = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(13, 13), ZIndex = 3, Parent = bar })
    corner(knob, 7)
    local hit = mk("TextButton", { Text = "", BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 22), ZIndex = 4, Parent = holder })
    el._paint = paintHook(function()
        local pct = (el.Value - minv) / (maxv - minv)
        bar.BackgroundColor3 = col("Raised")
        fillF.BackgroundColor3 = Color3.new(1, 1, 1)
        fillG.Color = ColorSequence.new(col("AccentColor"), col("Glow"))
        knob.BackgroundColor3 = col("FontColor")
        fillF.Size = UDim2.fromScale(pct, 1)
        knob.Position = UDim2.fromScale(pct, 0.5)
        valLbl.Text = string.format("%." .. r .. "f", el.Value) .. suffix
        label.TextTransparency = el.Disabled and 0.55 or 0
    end)
    function el:SetValue(v)
        v = math.clamp(round(tonumber(v) or minv), minv, maxv)
        if v == el.Value then return end
        el.Value = v
        el._paint()
        el:_fire(v)
    end
    hit.InputBegan:Connect(function(i)
        if not isPress(i) or el.Disabled then return end
        local function from(x)
            local rel = math.clamp((x - bar.AbsolutePosition.X) / math.max(bar.AbsoluteSize.X, 1), 0, 1)
            el:SetValue(minv + (maxv - minv) * rel)
        end
        from(i.Position.X)
        local mc, ec
        mc = UIS.InputChanged:Connect(function(m) if isMove(m) then from(m.Position.X) end end)
        ec = UIS.InputEnded:Connect(function(e) if isPress(e) then mc:Disconnect() ec:Disconnect() end end)
    end)
    tooltip(hit, o.Tooltip)
    return el
end

function GB:AddDropdown(id, o)
    o = o or {}
    local holder = self:_holder(48)
    local el = newEl("Dropdown", id, o.Callback, holder)
    el.Multi = o.Multi == true
    el.Values = {}
    for _, v in ipairs(o.Values or {}) do el.Values[#el.Values + 1] = v end
    el.Text = tostring(o.Text or "")
    el.AllowNull = o.AllowNull ~= false
    local fmt = type(o.FormatDisplayValue) == "function" and o.FormatDisplayValue or tostring
    local function disp(v) local ok, t = pcall(fmt, v) return ok and tostring(t) or tostring(v) end
    if el.Multi then
        el.Value = {}
        if type(o.Default) == "table" then
            for k, v in pairs(o.Default) do
                if type(k) == "number" then
                    local name = type(v) == "number" and el.Values[v] or v
                    if name ~= nil then el.Value[name] = true end
                elseif v then el.Value[k] = true end
            end
        end
    else
        local d = o.Default
        if type(d) == "number" then d = el.Values[d] end
        el.Value = d
    end
    local label = txt(holder, el.Text, 13, "FontColor", { Size = UDim2.new(1, 0, 0, 16) })
    el._label = label
    local box = mk("TextButton", { Text = "", AutoButtonColor = false, Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 25), Parent = holder })
    corner(box, 5)
    local bst = mk("UIStroke", { Thickness = 1, Parent = box })
    local shown = txt(box, "", 12, "FontColor", { Position = UDim2.fromOffset(9, 0), Size = UDim2.new(1, -28, 1, 0) })
    local arrow = txt(box, "v", 11, "Dim", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -9, 0.5, 0), Size = UDim2.fromOffset(12, 14), TextXAlignment = Enum.TextXAlignment.Center })
    local function text()
        if el.Multi then
            local t = {}
            for _, v in ipairs(el.Values) do if el.Value[v] then t[#t + 1] = disp(v) end end
            return #t > 0 and table.concat(t, ", ") or "None"
        end
        return el.Value ~= nil and disp(el.Value) or "None"
    end
    el._paint = paintHook(function()
        box.BackgroundColor3 = col("Raised")
        bst.Color = lib._popup and lib._popupOwner == el and col("AccentColor") or col("OutlineColor")
        shown.Text = text()
        label.TextTransparency = el.Disabled and 0.55 or 0
        shown.TextTransparency = el.Disabled and 0.55 or 0
    end)
    local function emit()
        if el.Multi then
            local c = {}
            for k, v in pairs(el.Value) do if v then c[k] = true end end
            el:_fire(c)
        else
            el:_fire(el.Value)
        end
    end
    function el:SetValue(v)
        if el.Multi then
            local nv = {}
            if type(v) == "table" then
                for k, val in pairs(v) do
                    if type(k) == "number" then nv[val] = true elseif val then nv[k] = true end
                end
            end
            el.Value = nv
        else
            if type(v) == "number" and el.Values[v] ~= nil and table.find(el.Values, v) == nil then v = el.Values[v] end
            el.Value = v
        end
        el._paint()
        emit()
    end
    function el:SetValues(list)
        el.Values = {}
        for _, v in ipairs(list or {}) do el.Values[#el.Values + 1] = v end
        if el.Multi then
            for k in pairs(el.Value) do if not table.find(el.Values, k) then el.Value[k] = nil end end
        elseif el.Value ~= nil and not table.find(el.Values, el.Value) then
            el.Value = nil
        end
        el._paint()
    end
    box.Activated:Connect(function()
        if el.Disabled then return end
        if lib._popup and lib._popupOwner == el then closePopup() return end
        local ROW = 22
        local vis = math.min(#el.Values, 9)
        local search = o.Searchable == true
        local top = search and 30 or 4
        local nomW = math.max(120, box.AbsoluteSize.X / lib.DPIScale)
        local nomH = top + math.max(vis, 1) * ROW + 4
        local inner = openPopup(box, nomW, nomH, function() lib._popupOwner = nil el._paint() end)
        lib._popupOwner = el
        el._paint()
        local sb
        if search then
            sb = bind(mk("TextBox", {
                Position = UDim2.fromOffset(4, 4), Size = UDim2.new(1, -8, 0, 22), Text = "", PlaceholderText = "Search...",
                ClearTextOnFocus = false, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 101, Parent = inner,
            }), { BackgroundColor3 = "Raised", TextColor3 = "FontColor" })
            corner(sb, 4) pad(sb, 7, 0, 7, 0) setFont(sb)
        end
        local list = mk("ScrollingFrame", {
            BackgroundTransparency = 1, Position = UDim2.fromOffset(2, top), Size = UDim2.new(1, -4, 1, -top - 3),
            ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, ZIndex = 101, Parent = inner,
        })
        bind(list, { ScrollBarImageColor3 = "AccentColor" })
        vlist(list, 0)
        local function fill(filter)
            for _, c in ipairs(list:GetChildren()) do if c:IsA("TextButton") then c:Destroy() end end
            local f = filter and filter:lower() or ""
            local n = 0
            for idx, v in ipairs(el.Values) do
                local name = disp(v)
                if f == "" or name:lower():find(f, 1, true) then
                    n = n + 1
                    local sel = el.Multi and el.Value[v] or (not el.Multi and el.Value == v)
                    local row = mk("TextButton", {
                        AutoButtonColor = false, Size = UDim2.new(1, -4, 0, ROW), LayoutOrder = idx, Text = "", ZIndex = 102,
                        BackgroundTransparency = sel and 0 or 1, Parent = list,
                    })
                    bind(row, { BackgroundColor3 = "Raised" })
                    corner(row, 4)
                    txt(row, name, 12, sel and "AccentColor" or "FontColor", { Position = UDim2.fromOffset(8, 0), Size = UDim2.new(1, -26, 1, 0), ZIndex = 103 })
                    if el.Multi then
                        txt(row, sel and "x" or "", 12, "AccentColor", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -8, 0.5, 0), Size = UDim2.fromOffset(12, 14), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 103 })
                    end
                    row.MouseEnter:Connect(function() if not sel then row.BackgroundTransparency = 0.5 end end)
                    row.MouseLeave:Connect(function() if not sel then row.BackgroundTransparency = 1 end end)
                    row.Activated:Connect(function()
                        if el.Multi then
                            el.Value[v] = (not el.Value[v]) and true or nil
                            el._paint()
                            emit()
                            fill(sb and sb.Text or nil)
                        else
                            if el.Value == v and el.AllowNull then el.Value = nil else el.Value = v end
                            el._paint()
                            emit()
                            closePopup()
                        end
                    end)
                end
            end
            if n == 0 then
                mk("TextButton", { Size = UDim2.new(1, -4, 0, ROW), Text = "No results", BackgroundTransparency = 1, TextSize = 12, ZIndex = 102, Parent = list }).TextColor3 = col("Dim")
            end
        end
        fill(nil)
        if sb then sb:GetPropertyChangedSignal("Text"):Connect(function() fill(sb.Text) end) end
    end)
    tooltip(box, o.Tooltip)
    return el
end

function GB:AddInput(id, o)
    o = o or {}
    local holder = self:_holder(48)
    local el = newEl("Input", id, o.Callback, holder)
    el.Value = tostring(o.Default or "")
    el.Text = tostring(o.Text or "")
    local label = txt(holder, el.Text, 13, "FontColor", { Size = UDim2.new(1, 0, 0, 16) })
    el._label = label
    local tb = bind(mk("TextBox", {
        Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, 25), Text = el.Value, PlaceholderText = tostring(o.Placeholder or ""),
        ClearTextOnFocus = o.ClearTextOnFocus == true, TextSize = 12, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = holder,
    }), { BackgroundColor3 = "Raised", TextColor3 = "FontColor" })
    corner(tb, 5) pad(tb, 9, 0, 9, 0) setFont(tb)
    local st = stroke(tb, "OutlineColor")
    local silent = false
    el._paint = paintHook(function() label.TextTransparency = el.Disabled and 0.55 or 0 tb.TextEditable = not el.Disabled end)
    function el:SetValue(v)
        v = tostring(v == nil and "" or v)
        silent = true
        tb.Text = v
        silent = false
        if v == el.Value then return end
        el.Value = v
        el:_fire(v)
    end
    tb.Focused:Connect(function() st.Color = col("AccentColor") end)
    tb.FocusLost:Connect(function()
        st.Color = col("OutlineColor")
        if o.Finished then
            if tb.Text ~= el.Value then el.Value = tb.Text el:_fire(el.Value) end
        end
    end)
    if not o.Finished then
        tb:GetPropertyChangedSignal("Text"):Connect(function()
            if silent then return end
            if tb.Text ~= el.Value then el.Value = tb.Text el:_fire(el.Value) end
        end)
    end
    tooltip(tb, o.Tooltip)
    return el
end

function GB:AddButton(o, fn)
    if type(o) == "string" then o = { Text = o, Func = fn } end
    o = o or {}
    local holder = self:_holder(28)
    local el = newEl("Button", nil, nil, holder)
    el.Text = tostring(o.Text or "Button")
    local btn = mk("TextButton", { AutoButtonColor = false, Size = UDim2.fromScale(1, 1), Text = el.Text, TextSize = 12, Parent = holder })
    corner(btn, 5)
    local st = mk("UIStroke", { Thickness = 1, Parent = btn })
    setFont(btn)
    btn.TextTruncate = Enum.TextTruncate.AtEnd
    local armed = false
    local hover = false
    el._label = btn
    el._paint = paintHook(function()
        btn.BackgroundColor3 = hover and col("Hover") or col("Raised")
        st.Color = armed and col("Danger") or (o.Risky and col("Danger") or col("OutlineColor"))
        btn.TextColor3 = (o.Risky or armed) and col("Danger") or col("FontColor")
        btn.TextTransparency = el.Disabled and 0.55 or 0
    end)
    btn.MouseEnter:Connect(function() hover = true el._paint() end)
    btn.MouseLeave:Connect(function() hover = false el._paint() end)
    btn.Activated:Connect(function()
        if el.Disabled then return end
        if o.DoubleClick and not armed then
            armed = true
            btn.Text = "Click again to confirm"
            el._paint()
            task.delay(1.6, function() if armed then armed = false btn.Text = el.Text el._paint() end end)
            return
        end
        if armed then armed = false btn.Text = el.Text el._paint() end
        safe(o.Func or o.Callback)
        el:_fire()
    end)
    function el:SetText(t) el.Text = tostring(t or "") btn.Text = el.Text end
    tooltip(btn, o.Tooltip)
    return el
end

function GB:AddLabel(o)
    if type(o) == "string" then o = { Text = o } end
    o = o or {}
    local holder = self:_holder(18, true)
    local el = newEl("Label", nil, nil, holder)
    el.Text = tostring(o.Text or "")
    local label = txt(holder, el.Text, 12, "FontColor", {
        Size = UDim2.new(1, 0, 0, 18), AutomaticSize = Enum.AutomaticSize.Y,
        TextWrapped = o.DoesWrap == true, TextTruncate = (o.DoesWrap == true) and Enum.TextTruncate.None or Enum.TextTruncate.AtEnd,
    })
    el._label = label
    el._hostY = 9
    el._shrink = function(pw) label.Size = UDim2.new(1, -pw, 0, 18) end
    function el:SetText(t) el.Text = tostring(t or "") label.Text = el.Text end
    attachPickers(el)
    return el
end

function GB:AddDivider()
    local holder = self:_holder(9)
    local line = mk("Frame", { AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.new(1, 0, 0, 1), Parent = holder })
    bind(line, { BackgroundColor3 = "OutlineColor" })
    return newEl("Divider", nil, nil, holder)
end

function lib:CreateWindow(o)
    o = o or {}
    lib.Mobile = UIS.TouchEnabled and not UIS.MouseEnabled
    if lib.ToggleToasts == nil then lib.ToggleToasts = true end
    local win = { Tabs = {}, Library = lib }
    local size = o.Size or UDim2.fromOffset(900, 580)
    local vp = viewport()
    size = UDim2.fromOffset(math.min(size.X.Offset, vp.X - 20), math.min(size.Y.Offset, vp.Y - 90))
    win._nom = Vector2.new(size.X.Offset, size.Y.Offset)
    local startX = math.max(0, math.floor((vp.X - size.X.Offset) / 2))
    local startY = math.max(44, math.floor((vp.Y - size.Y.Offset) / 2))
    local main = bind(mk("Frame", {
        Name = "Main", Size = size, Position = UDim2.fromOffset(startX, startY), Visible = false, Parent = gui,
    }), { BackgroundColor3 = "BackgroundColor" })
    corner(main, 9)
    local borderS = mk("UIStroke", { Thickness = 1, Color = Color3.new(1, 1, 1), ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = main })
    local borderG = mk("UIGradient", { Parent = borderS })
    lib._main = main
    local body = mk("Frame", { Name = "Body", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = main })
    local uiscale = mk("UIScale", { Scale = 1, Parent = body })
    if o.ToggleKeybind ~= nil then lib.ToggleKeybind = o.ToggleKeybind end
    lib.ShowCustomCursor = o.ShowCustomCursor == true

    local header = bind(mk("Frame", { Name = "Header", BackgroundTransparency = 0, Size = UDim2.new(1, 0, 0, 42), Parent = body }), { BackgroundColor3 = "MainColor" })
    local tx = 14
    if type(o.Icon) == "string" and o.Icon ~= "" then
        mk("ImageLabel", {
            BackgroundTransparency = 1, Image = o.Icon, ScaleType = Enum.ScaleType.Fit,
            Position = UDim2.fromOffset(12, 8), Size = o.IconSize or UDim2.fromOffset(26, 26), Parent = header,
        })
        tx = 44
    else
        local dot = bind(mk("Frame", { Position = UDim2.fromOffset(14, 17), Size = UDim2.fromOffset(8, 8), Parent = header }), { BackgroundColor3 = "AccentColor" })
        corner(dot, 4)
        tx = 30
    end
    local titleLbl = txt(header, tostring(o.Title or "OzUI"), 14, "FontColor", { Position = UDim2.fromOffset(tx, 0), Size = UDim2.new(0, 220, 1, 0), bold = true })
    -- solid 2px accent bar across the TOP (same as the Global Chat window)
    local hline = mk("Frame", { AnchorPoint = Vector2.new(0, 0), Position = UDim2.new(0, 0, 0, 0), Size = UDim2.new(1, 0, 0, 2), BackgroundColor3 = Color3.new(1, 1, 1), ZIndex = 6, Parent = header })
    bind(mk("Frame", { AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 1), Parent = header }), { BackgroundColor3 = "OutlineColor" })
    local hlineG = mk("UIGradient", { Parent = hline })
    local function lineSeq() return ColorSequence.new(col("OutlineColor")) end
    local function accentSeq() return ColorSequence.new(col("AccentColor")) end
    lib._upd[#lib._upd + 1] = function() borderG.Color = lineSeq() hlineG.Color = accentSeq() end
    borderG.Color = lineSeq() hlineG.Color = accentSeq()
    local function ozIcon(b, name, fb)
        local img = b:FindFirstChild("LucideIcon")
        if not img then
            img = Instance.new("ImageLabel")
            img.Name = "LucideIcon"
            img.BackgroundTransparency = 1
            img.AnchorPoint = Vector2.new(0.5, 0.5)
            img.Position = UDim2.fromScale(0.5, 0.5)
            img.Size = UDim2.fromOffset(16, 16)
            img.ImageColor3 = b.TextColor3
            img.ZIndex = b.ZIndex + 1
            img.Parent = b
            b:GetPropertyChangedSignal("TextColor3"):Connect(function() img.ImageColor3 = b.TextColor3 end)
        end
        if fb ~= nil then b.Text = fb end
        local A = getgenv().OzRebuild and getgenv().OzRebuild.Arch
        if A and A.IconName then A.IconName(img, name, function(ok) if ok then b.Text = "" end end) end
        return img
    end
    local closeB = mk("TextButton", { Text = "x", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -10, 0.5, 0), Size = UDim2.fromOffset(26, 26), TextSize = 15, ZIndex = 3, Parent = header })
    bind(closeB, { TextColor3 = "Dim" })
    setFont(closeB)
    closeB.MouseEnter:Connect(function() closeB.TextColor3 = col("Danger") end)
    closeB.MouseLeave:Connect(function() closeB.TextColor3 = col("Dim") end)
    closeB.Activated:Connect(function() lib:Toggle(false) end)
    ozIcon(closeB, "x")

    lib.Locked = getgenv and getgenv().OzUILocked == true or false
    local lockB = mk("TextButton", { Text = lib.Locked and "\u{1F512}" or "\u{1F513}", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -40, 0.5, 0), Size = UDim2.fromOffset(26, 26), TextSize = 16, ZIndex = 5, Parent = header })
    bind(lockB, { TextColor3 = "FontColor" })
    local lockTip = txt(header, lib.Locked and "Locked" or "", 11, "Dim", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -100, 0.5, 0), Size = UDim2.fromOffset(60, 20), TextXAlignment = Enum.TextXAlignment.Right })
    local function setLocked(v)
        lib.Locked = v == true
        ozIcon(lockB, lib.Locked and "lock" or "lock-open")
        lockTip.Text = lib.Locked and "Locked" or ""
        pcall(function() getgenv().OzUILocked = lib.Locked end)
    end
    lockB.Activated:Connect(function() setLocked(not lib.Locked) end)
    function win:SetLocked(v) setLocked(v) end
    ozIcon(lockB, lib.Locked and "lock" or "lock-open")

    local minB = mk("TextButton", { Text = "-", AutoButtonColor = false, BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -70, 0.5, 0), Size = UDim2.fromOffset(26, 26), TextSize = 20, ZIndex = 3, Parent = header })
    bind(minB, { TextColor3 = "Dim" })
    setFont(minB)
    minB.MouseEnter:Connect(function() minB.TextColor3 = col("AccentColor") end)
    minB.MouseLeave:Connect(function() minB.TextColor3 = col("Dim") end)
    local function setMinimized(v)
        win.Minimized = (v == true)
        local sc = lib.DPIScale or 1
        if win.Minimized then
            body.Size = UDim2.fromOffset(win._nom.X, win._nom.Y)
            main.ClipsDescendants = true
            main.Size = UDim2.fromOffset(win._nom.X * sc, 42 * sc)
        else
            main.ClipsDescendants = false
            body.Size = UDim2.fromScale(1 / sc, 1 / sc)
            main.Size = UDim2.fromOffset(win._nom.X * sc, win._nom.Y * sc)
        end
        ozIcon(minB, win.Minimized and "maximize-2" or "minus", win.Minimized and "+" or "-")
        pcall(closePopup)
    end
    minB.Activated:Connect(function() setMinimized(not win.Minimized) end)
    function win:SetMinimized(v) setMinimized(v) end
    ozIcon(minB, "minus")
    lib._reapplyMin = function() if win.Minimized then setMinimized(true) end end
    if win._savedMinimized then task.defer(setMinimized, true) end

    do
        -- same look as the Global Chat button: square, dark, 2px accent outline, Lucide icon
        local tb = bind(mk("TextButton", {
            Name = "ToggleButton", Text = "", TextSize = 26, AutoButtonColor = false,
            AnchorPoint = Vector2.new(0, 0.5), Position = UDim2.new(0, 12, 0.5, 0), Size = UDim2.fromOffset(44, 44),
            ZIndex = 200, Parent = gui,
        }), { BackgroundColor3 = "BackgroundColor", TextColor3 = "AccentColor" })
        stroke(tb, "AccentColor", 2)
        local tbIcon = bind(mk("ImageLabel", {
            Name = "MenuIcon", BackgroundTransparency = 1, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5),
            Size = UDim2.fromOffset(22, 22), ScaleType = Enum.ScaleType.Fit, ZIndex = 201, Parent = tb,
        }), { ImageColor3 = "AccentColor" })
        do
            local A = getgenv().OzRebuild and getgenv().OzRebuild.Arch
            -- change "layout-grid" to any other Lucide icon name to swap the icon
            -- Lucide icon (retries until the Lucide library has finished loading)
            task.spawn(function()
                for _ = 1, 40 do
                    if tbIcon.Image ~= "" or not tbIcon.Parent then break end
                    local A2 = getgenv().OzRebuild and getgenv().OzRebuild.Arch
                    if A2 and A2.ready and A2.Lucide then
                        pcall(A2.IconName, tbIcon, "layout-grid")
                    end
                    task.wait(0.5)
                end
            end)
        end
        lib._toggleBtn = tb
        tb.InputBegan:Connect(function(i)
            if not isPress(i) then return end
            local start = Vector2.new(i.Position.X, i.Position.Y)
            local p0 = tb.Position
            local moved = false
            local mc, ec
            mc = UIS.InputChanged:Connect(function(m)
                if not isMove(m) then return end
                local d = Vector2.new(m.Position.X, m.Position.Y) - start
                if lib.Locked then return end
                if d.Magnitude > 6 then moved = true end
                if moved then
                    local v = viewport()
                    local x = math.clamp(p0.X.Offset + d.X, 0, v.X - 44)
                    tb.Position = UDim2.new(p0.X.Scale, x, p0.Y.Scale, p0.Y.Offset + d.Y)
                end
            end)
            ec = UIS.InputEnded:Connect(function(e)
                if isPress(e) then
                    mc:Disconnect() ec:Disconnect()
                    if not moved then lib:Toggle() end
                end
            end)
        end)
    end

    header.InputBegan:Connect(function(i)
        if not isPress(i) then return end
        if lib.Locked then return end
        local start = Vector2.new(i.Position.X, i.Position.Y)
        local p0 = main.Position
        local mc, ec
        mc = UIS.InputChanged:Connect(function(m)
            if isMove(m) then
                local d = Vector2.new(m.Position.X, m.Position.Y) - start
                main.Position = UDim2.new(p0.X.Scale, p0.X.Offset + d.X, p0.Y.Scale, p0.Y.Offset + d.Y)
            end
        end)
        ec = UIS.InputEnded:Connect(function(e) if isPress(e) then mc:Disconnect() ec:Disconnect() if lib._saveLayout then lib._saveLayout() end end end)
    end)

    do
        local LFILE = "ozcc_window.json"
        local HS = game:GetService("HttpService")
        lib._saveLayout = function()
            pcall(function()
                if not writefile then return end
                local ap, sc = main.AbsolutePosition, math.max(lib.DPIScale or 1, 0.01)
                writefile(LFILE, HS:JSONEncode({ x = main.Position.X.Offset, y = main.Position.Y.Offset, w = win._nom.X, h = win._nom.Y, min = win.Minimized == true }))
            end)
        end
        pcall(function()
            if not (isfile and isfile(LFILE)) then return end
            local d = HS:JSONDecode(readfile(LFILE))
            win._savedMinimized = d.min == true
            local v = viewport()
            local w = math.clamp(tonumber(d.w) or size.X.Offset, 560, v.X)
            local h = math.clamp(tonumber(d.h) or size.Y.Offset, 360, v.Y)
            local x = math.clamp(tonumber(d.x) or startX, 0, math.max(0, v.X - 80))
            local y = math.clamp(tonumber(d.y) or startY, 0, math.max(0, v.Y - 60))
            win._nom = Vector2.new(w, h)
            main.Size = UDim2.fromOffset(w, h)
            main.Position = UDim2.fromOffset(x, y)
        end)
    end

    do
        local sw = lib.Mobile and 90 or 140
        local sb = bind(mk("TextBox", {
            Name = "HeaderSearch", PlaceholderText = "Search...", Text = "", ClearTextOnFocus = false, TextSize = 12,
            TextXAlignment = Enum.TextXAlignment.Left, AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, -170, 0.5, 0), Size = UDim2.fromOffset(sw, 24), ZIndex = 5, Parent = header,
        }), { BackgroundColor3 = "Raised", TextColor3 = "FontColor" })
        corner(sb, 6) pad(sb, 8, 0, 8, 0) setFont(sb) stroke(sb, "OutlineColor", 1)
        sb.PlaceholderColor3 = col("Dim")
        local drop = bind(mk("Frame", { Name = "HeaderSearchResults", Visible = false, ZIndex = 180, Size = UDim2.fromOffset(270, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = gui }), { BackgroundColor3 = "Deep" })
        corner(drop, 6) stroke(drop, "AccentColor", 1) vlist(drop, 2) pad(drop, 4, 4, 4, 4)
        local function refresh()
            for _, c in ipairs(drop:GetChildren()) do if c:IsA("GuiObject") then c:Destroy() end end
            local q = string.lower(sb.Text or "")
            local res = {}
            if q ~= "" and lib.SearchProvider then
                local ok, r = pcall(lib.SearchProvider, q)
                if ok and type(r) == "table" then res = r end
            end
            for i, r in ipairs(res) do
                if i > 8 then break end
                local row = bind(mk("TextButton", {
                    Text = tostring(r.text), AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 28), LayoutOrder = i, TextSize = 12,
                    TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, ZIndex = 181, Parent = drop,
                }), { BackgroundColor3 = "Raised", TextColor3 = "FontColor" })
                corner(row, 5) pad(row, 8, 0, r.flip and 34 or 8, 0) setFont(row)
                row.Activated:Connect(function()
                    drop.Visible = false
                    sb.Text = ""
                    pcall(r.go)
                end)
                if r.flip then
                    local fb = bind(mk("TextButton", { Text = "\u{23FB}", AutoButtonColor = false, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(26, 22), TextSize = 14, ZIndex = 183, Parent = row }), { BackgroundColor3 = "AccentColor", TextColor3 = "BackgroundColor" })
                    corner(fb, 5)
                    fb.Activated:Connect(function() pcall(r.flip) end)
                end
            end
            drop.Position = UDim2.fromOffset(sb.AbsolutePosition.X + sb.AbsoluteSize.X - 270, sb.AbsolutePosition.Y + sb.AbsoluteSize.Y + 4)
            drop.Visible = #res > 0
        end
        sb:GetPropertyChangedSignal("Text"):Connect(refresh)
        sb.Focused:Connect(refresh)
        sb.FocusLost:Connect(function() task.delay(0.3, function() drop.Visible = false end) end)
    end

    local sidebar = bind(mk("ScrollingFrame", {
        Name = "Sidebar", Position = UDim2.fromOffset(10, 52), Size = UDim2.new(0, 160, 1, -88),
        ScrollBarThickness = 0, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y, Parent = body,
    }), { BackgroundColor3 = "MainColor" })
    corner(sidebar, 7) stroke(sidebar, "OutlineColor") pad(sidebar, 6, 6, 6, 6) vlist(sidebar, 3)

    local content = mk("Frame", { Name = "Content", BackgroundTransparency = 1, Position = UDim2.fromOffset(180, 52), Size = UDim2.new(1, -190, 1, -88), Parent = body })

    local footer = txt(body, tostring(o.Footer or ""), 11, "Dim", {
        AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, -6), Size = UDim2.new(1, -60, 0, 18),
    })
    function win:SetFooter(t) footer.Text = tostring(t or "") end

    local fx = mk("Frame", { Name = "Effects", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 60, ClipsDescendants = true, Parent = body })
    pcall(function() fx.Active = false end)
    fx.Visible = lib.FXEnabled == true
    local GLYPHS = { "\u{2744}", "\u{1F384}", "\u{1F381}", "\u{26C4}", "\u{1F514}", "\u{2B50}" }
    local parts = {}
    lib.SnowAmount = lib.SnowAmount or "Medium"
    local AMOUNT_N = { Low = 10, Medium = 18, High = 26 }
    local function resetP(p, initial)
        p.x = math.random()
        p.y = initial and math.random() or (-0.06 - math.random() * 0.25)
        p.sp = p.flake and (0.05 + math.random() * 0.08) or (0.025 + math.random() * 0.03)
        p.ph = math.random() * 6.28
        p.amp = p.flake and 0.025 or 0.03
    end
    for i = 1, 26 do
        local flake = i > 7
        local visibleAtStart = i <= (AMOUNT_N[lib.SnowAmount] or 18)
        local obj
        if flake then
            local sz = math.random(2, 5)
            obj = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), BackgroundColor3 = Color3.fromRGB(245, 250, 255), Size = UDim2.fromOffset(sz, sz), ZIndex = 61, Visible = visibleAtStart, Parent = fx })
            corner(obj, 3)
        else
            obj = mk("TextLabel", {
                BackgroundTransparency = 1, Text = GLYPHS[(i - 1) % #GLYPHS + 1], TextSize = math.random(14, 22), TextTransparency = 0.5,
                AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.fromOffset(28, 28), ZIndex = 61, Visible = visibleAtStart, Parent = fx,
            })
        end
        local p = { o = obj, flake = flake, idx = i }
        resetP(p, true)
        parts[#parts + 1] = p
    end
    function lib:SetSnowAmount(name)
        if not AMOUNT_N[name] then return end
        lib.SnowAmount = name
        local n = AMOUNT_N[name]
        for _, p in ipairs(parts) do p.o.Visible = p.idx <= n end
    end
    local drips = {}
    for i = 1, 11 do
        local f = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = Color3.fromRGB(205, 232, 255), BackgroundTransparency = 0.25, Position = UDim2.new(i / 12, 0, 0, 41), Size = UDim2.fromOffset(3, 3), ZIndex = 62, Parent = fx })
        corner(f, 2)
        drips[#drips + 1] = { f = f, ph = math.random() * 6.28, max = 4 + math.random() * 8 }
    end
    local LIGHTCOLS = { Color3.fromRGB(255, 70, 70), Color3.fromRGB(80, 220, 110), Color3.fromRGB(255, 214, 80), Color3.fromRGB(90, 160, 255) }
    local lights = {}
    for i = 1, 24 do
        local f = mk("Frame", { AnchorPoint = Vector2.new(0.5, 0), BackgroundColor3 = LIGHTCOLS[(i - 1) % #LIGHTCOLS + 1], Position = UDim2.new((i - 0.5) / 24, 0, 0, 2 + (i % 2) * 2), Size = UDim2.fromOffset(5, 5), ZIndex = 63, Parent = fx })
        corner(f, 3)
        lights[#lights + 1] = { f = f, ph = i * 1.37 }
    end
    local spLine = bind(mk("Frame", { Position = UDim2.new(0.36, 0, 0, 0), Size = UDim2.fromOffset(1, 20), ZIndex = 62, Parent = fx }), { BackgroundColor3 = "Dim" })
    local spider = mk("TextLabel", { BackgroundTransparency = 1, Text = "\u{2B50}", TextSize = 17, AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.36, 0, 0, 20), Size = UDim2.fromOffset(22, 22), ZIndex = 62, Parent = fx })
    local acc = 0
    connect(RunService.RenderStepped, function(dt)
        if lib.Unloaded or not lib.Toggled or not lib.FXEnabled or win.Minimized then return end
        acc = acc + dt
        if acc < 1 / 30 then return end
        local step = acc
        acc = 0
        local t = os.clock()
        for _, p in ipairs(parts) do
            p.y = p.y + p.sp * step
            if p.y > 1.08 then resetP(p, false) end
            local x = p.x + math.sin(t * (p.flake and 1.3 or 0.8) + p.ph) * p.amp
            p.o.Position = UDim2.fromScale(x, p.y)
            if p.flake then p.o.BackgroundTransparency = math.clamp(0.15 + 0.25 * math.sin(t * 2 + p.ph), 0, 1)
            else p.o.Rotation = math.sin(t * 1.1 + p.ph) * 18 end
        end
        for _, d in ipairs(drips) do
            local k = math.sin(t * 0.8 + d.ph) * 0.5 + 0.5
            d.f.Size = UDim2.fromOffset(3, 3 + k * k * d.max)
        end
        for _, l in ipairs(lights) do
            l.f.BackgroundTransparency = 0.05 + 0.6 * (0.5 + 0.5 * math.sin(t * 3 + l.ph))
        end
        local len = 22 + math.sin(t * 1.2) * 9
        spLine.Size = UDim2.fromOffset(1, len)
        spider.Position = UDim2.new(0.36, 0, 0, len)
    end)
    function lib:SetEffects(on)
        lib.FXEnabled = (on ~= false)
        fx.Visible = lib.FXEnabled
        if not lib.FXEnabled then titleLbl.TextTransparency = 0 end
    end

    if o.Resizable ~= false then
        local grip = mk("TextButton", { Text = "//", BackgroundTransparency = 1, AnchorPoint = Vector2.new(1, 1), Position = UDim2.new(1, -4, 1, -3), Size = UDim2.fromOffset(18, 16), TextSize = 11, ZIndex = 5, Parent = body })
        bind(grip, { TextColor3 = "Dim" })
        win._grip = grip
        grip.InputBegan:Connect(function(i)
            if not isPress(i) then return end
            local start = Vector2.new(i.Position.X, i.Position.Y)
            local s0 = main.AbsoluteSize
            local mc, ec
            mc = UIS.InputChanged:Connect(function(m)
                if isMove(m) then
                    local d = Vector2.new(m.Position.X, m.Position.Y) - start
                    local sc = lib.DPIScale
                    local v = viewport()
                    local nx = math.clamp(s0.X + d.X, 560 * sc, v.X)
                    local ny = math.clamp(s0.Y + d.Y, 360 * sc, v.Y)
                    main.Size = UDim2.fromOffset(nx, ny)
                    win._nom = Vector2.new(nx / sc, ny / sc)
                end
            end)
            ec = UIS.InputEnded:Connect(function(e) if isPress(e) then mc:Disconnect() ec:Disconnect() if lib._saveLayout then lib._saveLayout() end end end)
        end)
    end

    function win:AddTab(name, icon, desc)
        if type(name) == "table" then desc = name.Description icon = name.Icon name = name.Name end
        name = tostring(name or "Tab")
        local tab = { Name = name, Description = desc, Window = win, _active = false }
        local btn = mk("TextButton", {
            Name = "TabButton", Text = name, AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 30), TextSize = 13,
            TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd,
            LayoutOrder = #win.Tabs + 1, Parent = sidebar,
        })
        corner(btn, 5) pad(btn, 14, 0, 24, 0) setFont(btn)
        local mark = mk("Frame", { Position = UDim2.new(0, -9, 0.5, -8), Size = UDim2.fromOffset(3, 16), Visible = false, Parent = btn })
        corner(mark, 2)
        local pumpkin = mk("TextLabel", { BackgroundTransparency = 1, Text = "\u{1F384}", TextSize = 14, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -4, 0.5, 0), Size = UDim2.fromOffset(18, 18), Visible = false, Parent = btn })
        tab.Button = btn
        local hover = false
        local function paintTab()
            btn.BackgroundColor3 = col("Raised")
            btn.BackgroundTransparency = (tab._active and 0) or (hover and 0.6) or 1
            btn.TextColor3 = tab._active and col("AccentColor") or (hover and col("FontColor") or col("Dim"))
            mark.BackgroundColor3 = col("AccentColor")
            mark.Visible = tab._active
            pumpkin.Visible = false
        end
        lib._upd[#lib._upd + 1] = paintTab
        paintTab()
        btn.MouseEnter:Connect(function() hover = true paintTab() end)
        btn.MouseLeave:Connect(function() hover = false paintTab() end)

        local page = mk("Frame", { Name = "Page", BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Visible = false, Parent = content })
        local headH = 0
        if type(desc) == "string" and desc ~= "" then
            txt(page, desc, 12, "Dim", { Size = UDim2.new(1, 0, 0, 20), Position = UDim2.fromOffset(2, 0) })
            headH = 24
        end
        local function column(left)
            local c = mk("ScrollingFrame", {
                BackgroundTransparency = 1, ScrollBarThickness = 3, CanvasSize = UDim2.new(), AutomaticCanvasSize = Enum.AutomaticSize.Y,
                Position = UDim2.new(left and 0 or 0.5, left and 0 or 4, 0, headH), Size = UDim2.new(0.5, -4, 1, -headH), Parent = page,
            })
            bind(c, { ScrollBarImageColor3 = "AccentColor" })
            pad(c, 0, 2, 6, 8) vlist(c, 8)
            return c
        end
        tab._left, tab._right = column(true), column(false)
        tab.Page = page

        function tab:_setActive(on)
            local was = page.Visible
            tab._active = on
            page.Visible = on
            if on and not was then
                page.Position = UDim2.fromOffset(0, 10)
                tween(page, { Position = UDim2.fromOffset(0, 0) }, 0.18)
            end
            paintTab()
        end
        function tab:Show()
            closePopup()
            for _, t in ipairs(win.Tabs) do t:_setActive(t == tab) end
            lib.ActiveTab = tab
            if lib._onTabShow then safe(lib._onTabShow, tab) end
        end
        btn.Activated:Connect(function() tab:Show() end)
        local function addBox(isRight, title)
            local parent = isRight and tab._right or tab._left
            local box = bind(mk("Frame", { Name = "Groupbox", Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, Parent = parent }), { BackgroundColor3 = "MainColor" })
            corner(box, 7) stroke(box, "OutlineColor") vlist(box, 0)
            local tl = txt(box, tostring(title or ""), 13, "FontColor", { Size = UDim2.new(1, 0, 0, 28), LayoutOrder = 0, bold = true })
            pad(tl, 12, 0, 30, 0)
            bind(mk("Frame", { Position = UDim2.new(0, 0, 1, 0), Size = UDim2.new(1, 0, 0, 1), Parent = tl }), { BackgroundColor3 = "OutlineColor" })
            local cont = mk("Frame", { Name = "Content", BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = 1, Parent = box })
            pad(cont, 10, 8, 10, 10) vlist(cont, 7)
            do
                lib._collapsed = lib._collapsed or {}
                local key = tostring(tab.Name) .. "/" .. tostring(title)
                local chev = txt(tl, lib._collapsed[key] and "\u{25B8}" or "\u{25BE}", 14, "Dim", { AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, 26, 0.5, 0), Size = UDim2.fromOffset(16, 20), TextXAlignment = Enum.TextXAlignment.Center, ZIndex = 4 })
                local hit = mk("TextButton", { Text = "", BackgroundTransparency = 1, Position = UDim2.new(0, -12, 0, 0), Size = UDim2.new(1, 42, 1, 0), ZIndex = 5, Parent = tl })
                cont.Visible = not lib._collapsed[key]
                hit.Activated:Connect(function()
                    lib._collapsed[key] = not lib._collapsed[key]
                    cont.Visible = not lib._collapsed[key]
                    chev.Text = lib._collapsed[key] and "\u{25B8}" or "\u{25BE}"
                end)
            end
            local gb = setmetatable({ Container = box, Content = cont, Title = title, _n = 0 }, GB)
            return gb
        end
        function tab:AddLeftGroupbox(title) return addBox(false, title) end
        function tab:AddRightGroupbox(title) return addBox(true, title) end

        win.Tabs[#win.Tabs + 1] = tab
        if #win.Tabs == 1 then tab:Show() end
        return tab
    end

    function lib:SetDPIScale(pct)
        pct = tonumber(pct) or 100
        local s = pct > 3 and pct / 100 or pct
        s = math.clamp(s, 0.5, 1.5)
        lib.DPIScale = s
        uiscale.Scale = s
        body.Size = UDim2.fromScale(1 / s, 1 / s)
        main.Size = UDim2.fromOffset(win._nom.X * s, win._nom.Y * s)
        if lib._reapplyMin then lib._reapplyMin() end
    end

    lib.Window = win
    if o.AutoShow then lib:Toggle(true) end
    return win
end

function lib:Toggle(v)
    if v == nil then v = not self.Toggled end
    self.Toggled = (v == true)
    if self._main then self._main.Visible = self.Toggled end
    pcall(function() modal.Modal = self.Toggled end)
    if not self.Toggled then closePopup() tipFrame.Visible = false end
    for _, f in ipairs(self._toggleCbs or {}) do safe(f, self.Toggled) end
end
function lib:OnToggle(fn) self._toggleCbs = self._toggleCbs or {} self._toggleCbs[#self._toggleCbs + 1] = fn end

do
    local hud = bind(mk("Frame", {
        Name = "KeybindList", Position = UDim2.new(1, -214, 0, 96), Size = UDim2.fromOffset(196, 0),
        AutomaticSize = Enum.AutomaticSize.Y, Visible = false, ZIndex = 150, Parent = gui,
    }), { BackgroundColor3 = "BackgroundColor" })
    corner(hud, 7) stroke(hud, "AccentColor", 1.5) vlist(hud, 2) pad(hud, 0, 0, 0, 6)
    local head = txt(hud, "Keybinds", 12, "AccentColor", { Size = UDim2.new(1, 0, 0, 26), LayoutOrder = 0, bold = true, ZIndex = 151 })
    pad(head, 10, 0, 10, 0)
    head.Active = true
    head.InputBegan:Connect(function(i)
        if not isPress(i) or lib.Locked then return end
        local start = Vector2.new(i.Position.X, i.Position.Y)
        local p0 = hud.Position
        local mc, ec
        mc = UIS.InputChanged:Connect(function(m)
            if isMove(m) then
                local d = Vector2.new(m.Position.X, m.Position.Y) - start
                hud.Position = UDim2.new(p0.X.Scale, p0.X.Offset + d.X, p0.Y.Scale, p0.Y.Offset + d.Y)
            end
        end)
        ec = UIS.InputEnded:Connect(function(e) if isPress(e) then mc:Disconnect() ec:Disconnect() end end)
    end)
    lib._kb = {}
    local rows = {}
    function lib:KbAdd(e)
        e.enabled = true
        if e.show == nil then e.show = true end
        lib._kb[#lib._kb + 1] = e
        return e
    end
    function lib:KbRefresh()
        if lib.Unloaded then return end
        local n = 0
        for idx, e in ipairs(lib._kb) do
            local key = tostring(e.key and e.key() or "None")
            local visible = e.enabled and e.show and (e.manual or key ~= "None")
            local row = rows[e]
            if visible then
                n = n + 1
                if not row then
                    row = bind(mk("TextButton", {
                        AutoButtonColor = false, Size = UDim2.new(1, -8, 0, 24), TextSize = 12, ZIndex = 151,
                        TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd, Parent = hud,
                    }), { BackgroundColor3 = "Raised", TextColor3 = "FontColor" })
                    corner(row, 5) pad(row, 10, 0, 6, 0) setFont(row)
                    row.Activated:Connect(function() safe(e.trigger) end)
                    rows[e] = row
                end
                row.LayoutOrder = idx
                row.Text = e.text .. "   [" .. key .. "]"
                row.Visible = true
            elseif row then
                row.Visible = false
            end
        end
        hud.Visible = n > 0
    end
    task.spawn(function()
        while not lib.Unloaded do
            pcall(lib.KbRefresh, lib)
            task.wait(0.4)
        end
    end)
end


function lib:OnUnload(fn) self._unloadCbs[#self._unloadCbs + 1] = fn end

function lib:UpdateColorsUsingRegistry()
    for inst, map in pairs(self.Registry) do
        if typeof(inst) == "Instance" then
            for prop, key in pairs(map) do
                local c = col(key)
                if c ~= nil then pcall(function() inst[prop] = c end) end
            end
        end
    end
    for _, f in ipairs(self._upd) do pcall(f) end
end

function lib:SetFont(f)
    if typeof(f) == "Font" then self.Scheme.Font = f end
    for o in pairs(self._texts) do setFont(o) end
end

function lib:Unload()
    if self.Unloaded then return end
    self.Unloaded = true
    for _, cb in ipairs(self._unloadCbs) do pcall(cb) end
    for _, c in ipairs(self._conns) do pcall(function() c:Disconnect() end) end
    closePopup()
    pcall(function() UIS.MouseIconEnabled = true end)
    pcall(function() modal.Modal = false end)
    self.Toggled = false
    pcall(function() gui:Destroy() end)
end

connect(UIS.InputBegan, function(i, processed)
    if lib.Unloaded or lib._listening or processed then return end
    local tk = lib.ToggleKeybind
    local want
    if typeof(tk) == "EnumItem" then want = tk.Name
    elseif type(tk) == "table" then
        local v = tk.Value
        want = typeof(v) == "EnumItem" and v.Name or (type(v) == "string" and v or nil)
    elseif type(tk) == "string" then want = tk end
    if not want or want == "None" then return end
    local name
    if i.UserInputType == Enum.UserInputType.Keyboard then name = i.KeyCode.Name
    elseif i.UserInputType == Enum.UserInputType.MouseButton1 then name = "MB1"
    elseif i.UserInputType == Enum.UserInputType.MouseButton2 then name = "MB2"
    elseif i.UserInputType == Enum.UserInputType.MouseButton3 then name = "MB3" end
    if name and name == want then lib:Toggle() end
end)

return lib
end)()

    pcall(function() lib.NotifyOnError = false end)
    pcall(function() lib.ForceCheckbox = true end)
    pcall(function()
        local sc = lib.Scheme
        sc.BackgroundColor = Color3.fromRGB(12, 28, 19)
        sc.MainColor = Color3.fromRGB(19, 38, 27)
        sc.AccentColor = Color3.fromRGB(255, 59, 82)
        sc.OutlineColor = Color3.fromRGB(33, 64, 46)
        sc.Outline = sc.OutlineColor
        sc.FontColor = Color3.fromRGB(255, 247, 240)
        sc.Font = Font.fromEnum(Enum.Font.GothamMedium)
    end)

    local win = lib:CreateWindow({
        Title = "oz.cc | 99 NIGHTS",
        Footer = "oz.cc",
        ToggleKeybind = Enum.KeyCode.RightControl,
        Center = true,
        AutoShow = false,
        Resizable = true,
        ShowCustomCursor = false,
        Size = UDim2.fromOffset(900, 580),
        NotifySide = "Right",
    })
    pcall(function() lib:UpdateColorsUsingRegistry() end)

    local Window = { _lib = lib, _win = win }
    function Window:Notify(d)
        pcall(function()
            lib:Notify({ Title = d.Title, Description = d.Content or d.Description, Time = d.Duration or 4 })
        end)
    end

    local toggles, buttons = {}, {}
    local idCounter = 0
    local function nextId(prefix)
        idCounter = idCounter + 1
        return "oz99_" .. prefix .. idCounter
    end

    -- multi dropdowns hand back { [name] = true }; the script expects a list
    local function toList(v)
        local out = {}
        if type(v) ~= "table" then return out end
        if #v > 0 then
            for _, x in ipairs(v) do out[#out + 1] = x end
        else
            for k, on in pairs(v) do
                if on == true then out[#out + 1] = k end
            end
        end
        table.sort(out, function(a, b) return tostring(a) < tostring(b) end)
        return out
    end

    local function newTab(title, icon)
        local tab
        local ok = pcall(function() tab = win:AddTab(title, icon) end)
        if not ok or type(tab) ~= "table" then
            tab = win:AddTab(title)
        end
        local T = { _box = nil, _next = "left" }

        local function newBox(name)
            local side = T._next
            T._next = (side == "left") and "right" or "left"
            local box
            if side == "left" then box = tab:AddLeftGroupbox(name) else box = tab:AddRightGroupbox(name) end
            T._box = box
            return box
        end
        local function box()
            return T._box or newBox(title)
        end

        -- "Tree Farm (Hold Out Axe)" -> groupbox "Tree Farm" with the note as a label
        function T:Section(opts)
            local text = tostring(opts and opts.Title or "Section")
            local name, note = text:match("^(.-)%s*%((.-)%)%s*$")
            local b = newBox(name or text)
            if note and note ~= "" then
                b:AddLabel({ Text = note, DoesWrap = true })
            end
        end

        -- groupboxes already separate sections, so dividers are not needed
        function T:Divider() end

        function T:Toggle(opts)
            local mirrors = {}
            local userCb = opts.Callback
            local start = opts.Value
            if start == nil then start = opts.Default == true end
            local el = box():AddToggle(nextId("tg"), {
                Text = tostring(opts.Title),
                Default = start == true,
                Tooltip = opts.Desc,
                Callback = function(v)
                    for _, m in ipairs(mirrors) do pcall(m.SetValue, m, v) end
                    if userCb then userCb(v) end
                end,
            })
            el._mirrors = mirrors
            toggles[(tostring(opts.Title):gsub("%s+$", ""))] = el
            return el
        end

        function T:Button(opts)
            buttons[tostring(opts.Title)] = opts.Callback
            return box():AddButton({
                Text = tostring(opts.Title),
                Func = opts.Callback,
                Tooltip = opts.Desc,
            })
        end

        function T:Dropdown(opts)
            local multi = opts.Multi == true
            local userCb = opts.Callback
            return box():AddDropdown(nextId("dd"), {
                Text = tostring(opts.Title),
                Values = opts.Values or {},
                Multi = multi,
                Default = (not multi) and opts.Value or nil,
                Tooltip = opts.Desc,
                Callback = function(v)
                    if not userCb then return end
                    if multi then userCb(toList(v)) else userCb(v) end
                end,
            })
        end

        function T:Slider(opts)
            local v = opts.Value or {}
            return box():AddSlider(nextId("sl"), {
                Text = tostring(opts.Title),
                Min = v.Min or 0,
                Max = v.Max or 100,
                Default = v.Default or v.Min or 0,
                Rounding = 0,
                Tooltip = opts.Desc,
                Callback = opts.Callback,
            })
        end

        return T
    end

    local Tabs = {
        Main = newTab("Main", "user"),
        Teleport = newTab("Teleport", "move"),
        Bring = newTab("Bring Items", "box"),
        Hitbox = newTab("Hitbox", "crosshair"),
        AutoDays = newTab("Auto Farm", "bot"),
        KillAll = newTab("Kill All Mobs", "crosshair"),
        Misc = newTab("Misc", "box"),
        Esp = newTab("Esp", "eye"),
    }

    -- called once at the end of the script, after every control exists
    Window._finishOz = function()
        local quick = newTab("Quick", "timer")
        quick:Section({ Title = "Quick Toggles" })
        for _, name in ipairs({ "Kill Aura", "Auto Fuel CampFire", "Auto Collect Items", "Activate Auto Days", "Speed Hack", "Noclip", "Fullbright" }) do
            local main = toggles[name]
            if main then
                local m = quick:Toggle({
                    Title = name,
                    Default = main.Value == true,
                    Callback = function(v)
                        if main.Value ~= v then main:SetValue(v) end
                    end,
                })
                table.insert(main._mirrors, m)
            end
        end
        quick:Section({ Title = "Quick Actions" })
        for _, name in ipairs({ "Teleport to Camp", "Bring Selected Item(s)" }) do
            if buttons[name] then
                quick:Button({ Title = name, Callback = buttons[name] })
            end
        end

        local settings = newTab("Settings", "settings")
        settings:Section({ Title = "Menu" })
        settings:Button({ Title = "Unload oz.cc", Callback = function() lib:Unload() end })

        lib:Toggle(true)
        Window:Notify({ Title = "oz.cc loaded", Content = "RightControl hides or shows the window.", Duration = 4 })
    end

    return Window, Tabs
end)()


local spawnItemsActive = false
local spawnItemsThread
local traderPos = Vector3.new(-37.08, 6.98, -16.33)


Tabs.Main:Section({ Title = "Tree Farm (Hold Out Axe)" })

Tabs.Main:Button({
    Title = "AutoFarm Trees/Logs",
    Callback = function()
        loadstring(game:HttpGet("https://raw.githubusercontent.com/ewiuy438/treefarm.github.io/refs/heads/main/ere.lua"))()
    end,
})

getgenv().AutoPlantSaplings = false

Tabs.Main:Toggle({
    Title = "Auto Plant Saplings",
    Default = false,
    Callback = function(state)
        getgenv().AutoPlantSaplings = state
    end
})

coroutine.wrap(function()
    local itemsFolder = Workspace:WaitForChild("Items")
    local remoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
    local requestPlant = remoteEvents:WaitForChild("RequestPlantItem")
    while true do
        if getgenv().AutoPlantSaplings then
            for _, item in ipairs(itemsFolder:GetChildren()) do
                if item.Name == "Sapling" then
                    local part = item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart")
                    if part then
                        if not item.PrimaryPart then
                            pcall(function() item.PrimaryPart = part end)
                        end
                        remoteEvents.RequestStartDraggingItem:FireServer(item)
                        task.wait(0.1)
                        requestPlant:InvokeServer(item, part.Position)
                    end
                end
            end
        end
        task.wait(1)
    end
end)()



Tabs.Main:Divider()
Tabs.Main:Section({ Title = "Auto Fuel CampFire" })



local CAMPFIRE_FUEL_ITEMS = {"Log", "Coal", "Fuel Canister", "Oil Barrel", "Biofuel"}
getgenv().AutoFuelCampfireList = {}
getgenv().AutoFuelCampfireOn = false

Tabs.Main:Dropdown({
    Title = "Choose Which Items To Use To Fuel CampFire",
    Values = CAMPFIRE_FUEL_ITEMS,
    Value = {},
    Multi = true,
    AllowNone = true,
    Callback = function(selected)
        getgenv().AutoFuelCampfireList = {}
        for _, item in ipairs(selected) do
            getgenv().AutoFuelCampfireList[item] = true
        end
    end
})

Tabs.Main:Toggle({
    Title = "Auto Fuel CampFire",
    Default = false,
    Callback = function(state)
        getgenv().AutoFuelCampfireOn = state
    end
})

local itemsFolder = Workspace:WaitForChild("Items")
local remoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local campfireDropPos = Vector3.new(0, 19, 0)

local function moveItemToPos(item, position)
    local part = item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart") or item:FindFirstChild("Handle")
    if not part then return end
    if not item.PrimaryPart then pcall(function() item.PrimaryPart = part end) end
    pcall(function()
        remoteEvents.RequestStartDraggingItem:FireServer(item)
        task.wait(0.05)
        item:SetPrimaryPartCFrame(CFrame.new(position))
        task.wait(0.05)
        remoteEvents.StopDraggingItem:FireServer(item)
    end)
end

coroutine.wrap(function()
    while true do
        if getgenv().AutoFuelCampfireOn then
            for itemName, enabled in pairs(getgenv().AutoFuelCampfireList) do
                if enabled then
                    for _, item in ipairs(itemsFolder:GetChildren()) do
                        if item.Name == itemName then
                            moveItemToPos(item, campfireDropPos)
                        end
                    end
                end
            end
        end
        task.wait(2)
    end
end)()


Tabs.Main:Divider()
Tabs.Main:Section({ Title = "Auto Compress Machine" })



local itemsToCompress = {
    "Bolt",
    "Sheet Metal",
    "UFO Junk",
    "UFO Component",
    "Broken Fan",
    "Log",
    "Broken Radio",
    "Broken Microwave",
    "Tyre",
    "Metal Chair",
    "Old Car Engine",
    "Washing Machine",
    "Cultist Experiment",
    "Cultist Prototype",
    "UFO Scrap"
}

getgenv().AutoWoodCompressList = {}
getgenv().AutoWoodCompressOn = false

local woodCutterPos = Vector3.new(21.15, 19, -6.12)

Tabs.Main:Dropdown({
    Title = "Choose Items To Auto Compress",
    Values = itemsToCompress,
    Value = {},
    Multi = true,
    AllowNone = true,
    Callback = function(selected)
        getgenv().AutoWoodCompressList = {}
        for _, item in ipairs(selected) do
            getgenv().AutoWoodCompressList[item] = true
        end
    end
})

Tabs.Main:Toggle({
    Title = "Auto Compress Items ",
    Default = false,
    Callback = function(state)
        getgenv().AutoWoodCompressOn = state
    end
})

local itemsFolder = Workspace:WaitForChild("Items")
local remoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")

local function moveItemToWoodCutter(item)
    local part = item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart") or item:FindFirstChild("Handle")
    if not part then return end
    if not item.PrimaryPart then pcall(function() item.PrimaryPart = part end) end
    pcall(function()
        remoteEvents.RequestStartDraggingItem:FireServer(item)
        task.wait(0.05)
        item:SetPrimaryPartCFrame(CFrame.new(woodCutterPos))
        task.wait(0.05)
        remoteEvents.StopDraggingItem:FireServer(item)
    end)
end

coroutine.wrap(function()
    while true do
        if getgenv().AutoWoodCompressOn then
            for itemName, enabled in pairs(getgenv().AutoWoodCompressList) do
                if enabled then
                    for _, item in ipairs(itemsFolder:GetChildren()) do
                        if item.Name == itemName then
                            moveItemToWoodCutter(item)
                        end
                    end
                end
            end
        end
        task.wait(2)
    end
end)()




Tabs.Main:Divider()
Tabs.Main:Section({ Title = "Auto Consume" })

local ITEM_GROUPS = {
    Food = {"Carrot", "Apple", "Berry", "Corn", "Pumpkin", "Chili", "Stew", "Hearty Stew", "Meat? Sandwich"}
}

getgenv().autoConsumeList = {}
for _, item in ipairs(ITEM_GROUPS.Food) do
    getgenv().autoConsumeList[item] = false
end

local collectToggles_AutoConsume = {}
for _, item in ipairs(ITEM_GROUPS.Food) do
    collectToggles_AutoConsume[item] = false
end

local Services = setmetatable({}, {
    __index = function(self, key)
        local suc, service = pcall(game.GetService, game, key)
        if suc and service then
            return service
        end
        return nil
    end
})

local lplr = Services.Players.LocalPlayer

local function consume(item)
    local args = {item}
    Services.ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("RequestConsumeItem"):InvokeServer(unpack(args))
end

local AUTO_CONSUME_ENABLED = false

local function setAutoConsume(state)
    AUTO_CONSUME_ENABLED = state
end

local function setCollectToggles_AutoConsume(selectedFoods)
    for food, _ in pairs(collectToggles_AutoConsume) do
        collectToggles_AutoConsume[food] = false
    end
    for _, food in ipairs(selectedFoods) do
        collectToggles_AutoConsume[food] = true
    end
end

local MAX_ITEM_DISTANCE = 200
local function findNearestFoodItem()
    local character = lplr.Character
    if not (character and character:FindFirstChild("HumanoidRootPart")) then
        return nil
    end
    local rootPart = character.HumanoidRootPart
    local closestItem, closestDistance = nil, math.huge
    for _, item in pairs(Services.Workspace:WaitForChild("Items"):GetChildren()) do
        if getgenv().autoConsumeList[item.Name] then
            local primaryPart = item:GetPrimaryPartCFrame().p
            local distance = (rootPart.Position - primaryPart).Magnitude
            if distance < closestDistance and distance <= MAX_ITEM_DISTANCE then
                closestItem = item
                closestDistance = distance
            end
        end
    end
    return closestItem
end

local function consumeInventoryFood()
    local inventory = lplr:FindFirstChild("Inventory")
    if not inventory then return end
    for foodName, _ in pairs(getgenv().autoConsumeList) do
        local item = inventory:FindFirstChild(foodName)
        if item and (item:GetAttribute("RestoreHunger") or item:GetAttribute("RestoreHealth")) and getgenv().autoConsumeList[foodName] then
            consume(item)
        end
    end
end

task.spawn(function()
    while true do
        if AUTO_CONSUME_ENABLED then
            consumeInventoryFood()
            local item = findNearestFoodItem()
            if item and (item:GetAttribute("RestoreHunger") or item:GetAttribute("RestoreHealth")) then
                consume(item)
            end
        end
        task.wait(0.3)
    end
end)

Tabs.Main:Dropdown({
    Title = "Auto Consume: Food",
    Values = ITEM_GROUPS.Food,
    Value = {},
    Multi = true,
    AllowNone = true,
    Callback = function(selected)
        getgenv().autoConsumeList = {}
        for _, food in ipairs(selected) do
            getgenv().autoConsumeList[food] = true
        end
        setCollectToggles_AutoConsume(selected)
    end
})

Tabs.Main:Toggle({
    Title = "Auto Consume",
    Default = false,
    Callback = function(state)
        setAutoConsume(state)
    end
})

-- ----- AUTO COLLECT PART -----
local AUTO_COLLECT_ITEM_GROUPS = {
    Food = {"Carrot", "Apple", "Berry", "Cake", "Pumpkin", "Corn", "Ribs", "Meat? Sandwich"},
    Fuel = {"Fuel Canister", "Coal", "Sapling", "Log", "Oil Barrel", "Biofuel"},
    Scrappable = {"Alpha Wolf Corpse", "Wolf Corpse", "Alpha Wolf Corpse", "Wolf Corpse", "UFO Junk", "Sheet Metal", "Bolt", "Broken Fan", "UFO Component", "Broken Radio", "Tyre", "Broken Microwave", "Old Car Engine", "Metal Chair", "Cultist Prototype", "Cultist Experiment", "Washing Machine", "UFO Scrap"},
    Other = {"Bandage", "Revolver Ammo", "Lost Child", "Item Chest", "Rifle Ammo", "Rifle"}
}

local allAutoCollectItems = {}
local groupLookup = {}
for group, items in pairs(AUTO_COLLECT_ITEM_GROUPS) do
    for _, item in ipairs(items) do
        table.insert(allAutoCollectItems, item)
        groupLookup[item] = group

    end
end

local collectToggles_AutoCollect = {}
for _, item in ipairs(allAutoCollectItems) do
    collectToggles_AutoCollect[item] = false
end

local function getSack()
    local inv = lplr:FindFirstChild("Inventory")
    if not inv then return nil end
    return inv:FindFirstChild("Old Sack") or inv:FindFirstChild("Good Sack") or inv:FindFirstChild("Giant Sack")
end

local function storeItem(item)
    local sack = getSack()
    if not sack then return end
    local args = {sack, item}
    Services.ReplicatedStorage:WaitForChild("RemoteEvents"):WaitForChild("RequestBagStoreItem"):InvokeServer(unpack(args))
end

local function findNearestItem()
    local character = lplr.Character
    if not (character and character:FindFirstChild("HumanoidRootPart")) then
        return nil
    end
    local rootPart = character.HumanoidRootPart
    local closestItem, closestDistance = nil, math.huge
    for itemName, enabled in pairs(collectToggles_AutoCollect) do
        if enabled then
            for _, item in pairs(Services.Workspace:WaitForChild("Items"):GetChildren()) do
                if item.Name == itemName then
                    local primaryPart = item:GetPrimaryPartCFrame().p
                    local distance = (rootPart.Position - primaryPart).Magnitude
                    if distance < closestDistance and distance <= MAX_ITEM_DISTANCE then
                        closestItem = item
                        closestDistance = distance
                    end
                end
            end
        end
    end
    return closestItem
end

local AUTO_COLLECT_ENABLED = false
local autoCollectThread = nil

function startAutoCollect()
    if AUTO_COLLECT_ENABLED then return end
    AUTO_COLLECT_ENABLED = true
    autoCollectThread = task.spawn(function()
        while AUTO_COLLECT_ENABLED do
            local item = findNearestItem()
            if item then
                storeItem(item)
            end
            task.wait(0.3)
        end
    end)
end

function stopAutoCollect()
    AUTO_COLLECT_ENABLED = false
end


Tabs.Main:Divider()
Tabs.Main:Section({ Title = "Auto Collect" })


Tabs.Main:Dropdown({
    Title = "Auto Collect Items",
    Values = allAutoCollectItems,
    Value = {},
    Multi = true,
    AllowNone = true,
    Callback = function(selected)
        for _, item in ipairs(allAutoCollectItems) do
            collectToggles_AutoCollect[item] = table.find(selected, item) ~= nil
        end
    end
})

Tabs.Main:Toggle({
    Title = "Auto Collect Items",
    Default = false,
    Callback = function(state)
        if state then
            startAutoCollect()
        else
            stopAutoCollect()
        end
    end
})

-----------------------------------------------------------------
-- TELEPORT TAB
-----------------------------------------------------------------
Tabs.Teleport:Button({
    Title="Teleport to Camp",
    Callback=function()
        local char = LocalPlayer.Character
        if char and char:FindFirstChild("HumanoidRootPart") then
            char.HumanoidRootPart.CFrame = CFrame.new(
                13.287363052368164, 3.999999761581421, 0.36212217807769775,
                0.6022269129753113, -2.275036159460342e-08, 0.7983249425888062,
                6.430457055728311e-09, 1, 2.364672191390582e-08,
                -0.7983249425888062, -9.1070981866892e-09, 0.6022269129753113
            )
        end
    end
})
Tabs.Teleport:Button({
    Title="Teleport to Trader",
    Callback=function()
        local pos = Vector3.new(-37.08, 3.98, -16.33)
        local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local hrp = character:WaitForChild("HumanoidRootPart")
        hrp.CFrame = CFrame.new(pos)
    end
})

Tabs.Teleport:Button({
    Title = "TP to Random Tree",
    Callback = function()
        local Players = game:GetService("Players")
        local player = Players.LocalPlayer
        local character = player.Character or player.CharacterAdded:Wait()
        local hrp = character:FindFirstChild("HumanoidRootPart", 3)
        if not hrp then return end
        local map = workspace:FindFirstChild("Map")
        if not map then return end
        local foliage = map:FindFirstChild("Foliage") or map:FindFirstChild("Landmarks")
        if not foliage then return end
        local trees = {}
        for _, obj in ipairs(foliage:GetChildren()) do
            if obj.Name == "Small Tree" and obj:IsA("Model") then
                local trunk = obj:FindFirstChild("Trunk") or obj.PrimaryPart
                if trunk then
                    table.insert(trees, trunk)
                end
            end
        end
        if #trees > 0 then
            local trunk = trees[math.random(1, #trees)]
            local treeCFrame = trunk.CFrame
            local rightVector = treeCFrame.RightVector
            local targetPosition = treeCFrame.Position + rightVector * 3
            hrp.CFrame = CFrame.new(targetPosition)
        end
    end
})

Tabs.Teleport:Button({
    Title = "Tp to Anvil",
    Callback = function()
        local Players = game:GetService("Players")
        local player = Players.LocalPlayer
        local character = player.Character or player.CharacterAdded:Wait()
        -- target
        local target = workspace:WaitForChild("Map")
            :WaitForChild("Landmarks")
            :WaitForChild("ToolWorkshop")
            :WaitForChild("Building")
            :GetChildren()[13]

        if target and target:FindFirstChild("Union") and character:FindFirstChild("HumanoidRootPart") then
            character.HumanoidRootPart.CFrame = target.Union.CFrame
        end
    end
})

Tabs.Teleport:Button({
    Title = "Tp to Stronghold",
    Callback = function()
        local Players = game:GetService("Players")
        local player = Players.LocalPlayer
        local character = player.Character or player.CharacterAdded:Wait()
        -- target
        local target = workspace:WaitForChild("Map")
            :WaitForChild("Landmarks")
            :WaitForChild("Stronghold")
            :WaitForChild("Building")
            :WaitForChild("Sign")
            :WaitForChild("ScaledModel")

        if character:FindFirstChild("HumanoidRootPart") and target then
            character.HumanoidRootPart.CFrame = target:GetPivot()
        end
    end
})

-----------------------------------------------------------------
-- BRING TAB
-----------------------------------------------------------------
Tabs.Bring:Button({Title="Open Chests", Callback=function()
    local Players = game:GetService("Players")
    local player = Players.LocalPlayer

    local running = true

    task.spawn(function()
        while running do
            local chests = workspace:FindFirstChild("Items")
            if chests then
                for _, chest in ipairs(chests:GetChildren()) do
                    if chest:IsA("Model") and chest.Name:match("^Item Chest%d*$") then
                        local prompt = chest:FindFirstChildWhichIsA("ProximityPrompt", true)
                        if prompt then
                            fireproximityprompt(prompt, 3)
                        end
                    end
                end
            end
            task.wait(2)
        end
    end)
end})

local function bringItemsByName(name)
    for _, item in ipairs(workspace.Items:GetChildren()) do
        if item.Name:lower():find(name:lower()) then
            local part = item:FindFirstChildWhichIsA("BasePart") or (item:IsA("BasePart") and item)

            if part then
                part.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
            end
        end
    end
end




local BRING_OPTIONS = {
    "Bring Everything", "Auto Cook Meat", "Bring Logs", "Bring Lost Child", "Bring Revolver",
    "Bring Riffle", "Bring Rifle ammo", "Bring Revolver ammo", "Katana", "Chainsaw", "Morningstar",
    "Tactical Shotgun", "Kunai", "Riot Shield", "Spear", "Good Axe", "Strong Axe", "Leather Armor",
    "Iron Armor", "Thorn Armor", "Coin Stack", "Bandage", "Medkit", "Good Sack", "Giant Sack",
    "Car Engine", "Broken Fan", "Broken Radio", "Sheet Metal", "Tyre", "Coal", "Fuel Canister",
    "Biofuel", "Oil Barrel", "Wolf Pelt", "Alpha Wolf Pelt", "Bear Pelt", "Cultist Gem",
    "Cultist Prototype", "Cultist Experiment", "Old Flashlight", "Strong Flashlight", "Rabbit Foot",
    "Ice Axe", "Ribs", "Ice Sword", "Laser Sword", "Frozen Shuriken", "Snowball", "Ray Gun",
    "Laser Cannon", "Alien Armor", "UFO Junk", "UFO Component", "UFO Scrap", "Forest Gem", "Arctic Fox Pelt"
}

local BRING_CALLBACKS = {}

BRING_CALLBACKS["Bring Everything"] = function()
    for _, item in ipairs(workspace.Items:GetChildren()) do
        local part = item:FindFirstChildWhichIsA("BasePart") or (item:IsA("BasePart") and item)
        if part then
            part.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(0, 3, 0)
        end
    end
end

BRING_CALLBACKS["Auto Cook Meat"] = function()
    local campfirePos = Vector3.new(1.87, 4.33, -3.67)
    for _, item in pairs(workspace.Items:GetChildren()) do
        if item:IsA("Model") or item:IsA("BasePart") then
            local name = item.Name:lower()
            if name:find("meat") then
                local part = item:FindFirstChildWhichIsA("BasePart") or item
                if part then
                    part.CFrame = CFrame.new(campfirePos + Vector3.new(math.random(-2,2), 0.5, math.random(-2,2)))
                end
            end
        end
    end
end

BRING_CALLBACKS["Bring Logs"] = function()
    local root = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    for _, item in pairs(workspace.Items:GetChildren()) do
        if item.Name:lower():find("log") and item:IsA("Model") then
            local main = item:FindFirstChildWhichIsA("BasePart")
            if main then
                main.CFrame = root.CFrame * CFrame.new(math.random(-5,5), 0, math.random(-5,5))
            end
        end
    end
end

local function bringByName(name)
    for _, item in ipairs(workspace.Items:GetChildren()) do
        if item:IsA("Model") and item.Name:lower():find(name) then
            local part = item:FindFirstChildWhichIsA("BasePart")
            if part then
                part.CFrame = LocalPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(0, 2, 0)
            end
        end
    end
end

BRING_CALLBACKS["Bring Lost Child"] = function()
    for _, model in ipairs(workspace:GetDescendants()) do
        if model:IsA("Model") and model.Name:lower():find("lost") and model:FindFirstChild("HumanoidRootPart") then
            model:PivotTo(LocalPlayer.Character.HumanoidRootPart.CFrame + Vector3.new(0, 2, 0))
        end
    end
end

local BY_NAME_LIST = {
    ["Bring Revolver"] = "revolver",
    ["Bring Riffle"] = "rifle",
    ["Bring Rifle ammo"] = "rifle ammo",
    ["Bring Revolver ammo"] = "revolver ammo",
    ["Katana"] = "katana",
    ["Chainsaw"] = "chainsaw",
    ["Morningstar"] = "morningstar",
    ["Tactical Shotgun"] = "tactical shotgun",
    ["Kunai"] = "kunai",
    ["Riot Shield"] = "riot shield",
    ["Spear"] = "spear",
    ["Good Axe"] = "good axe",
    ["Strong Axe"] = "strong axe",
    ["Leather Armor"] = "leather armor",
    ["Iron Armor"] = "iron armor",
    ["Thorn Armor"] = "thorn armor",
    ["Coin Stack"] = "coin stack",
    ["Bandage"] = "bandage",
    ["Medkit"] = "medkit",
    ["Good Sack"] = "good sack",
    ["Giant Sack"] = "giant sack",
    ["Car Engine"] = "car engine",
    ["Broken Fan"] = "broken fan",
    ["Broken Radio"] = "broken radio",
    ["Sheet Metal"] = "sheet metal",
    ["Tyre"] = "tyre",
    ["Coal"] = "coal",
    ["Fuel Canister"] = "fuel canister",
    ["Biofuel"] = "biofuel",
    ["Oil Barrel"] = "oil barrel",
    ["Wolf Pelt"] = "wolf pelt",
    ["Alpha Wolf Pelt"] = "alpha wolf pelt",
    ["Bear Pelt"] = "bear pelt",
    ["Cultist Gem"] = "cultist gem",
    ["Cultist Prototype"] = "cultist prototype",
    ["Cultist Experiment"] = "cultist experiment",
    ["Old Flashlight"] = "old flashlight",
    ["Strong Flashlight"] = "strong flashlight",
    ["Rabbit Foot"] = "rabbit foot",
    ["Ice Axe"] = "ice axe",
    ["Ribs"] = "ribs",
    ["Ice Sword"] = "ice sword",
    ["Laser Sword"] = "laser sword",
    ["Frozen Shuriken"] = "frozen shuriken",
    ["Snowball"] = "snowball",
    ["Ray Gun"] = "ray gun",
    ["Laser Cannon"] = "laser cannon",
    ["Alien Armor"] = "alien armor",
    ["UFO Junk"] = "ufo junk",
    ["UFO Component"] = "ufo component",
    ["UFO Scrap"] = "ufo scrap",
    ["Forest Gem"] = "forest gem",
    ["Arctic Fox Pelt"] = "arctic fox pelt"
}

for option, name in pairs(BY_NAME_LIST) do
    BRING_CALLBACKS[option] = function()
        bringByName(name)
    end
end

local selectedBring = BRING_OPTIONS[1]

Tabs.Bring:Dropdown({
    Title = "Select Item to Bring",
    Values = BRING_OPTIONS,
    Value = BRING_OPTIONS[1],
    Multi = false,
    AllowNone = false,
    Callback = function(choice)
        selectedBring = choice
    end
})

Tabs.Bring:Button({
    Title = "Bring Selected Item(s)",
    Callback = function()
        local cb = BRING_CALLBACKS[selectedBring]
        if cb then
            cb()
        end
    end
})



-----------------------------------------------------------------

-- HITBOX TAB
-----------------------------------------------------------------
local hitboxSettings = {
    Wolf = false,
    Bunny = false,
    Cultist = false,
    Bear = false,
    PolarBear = false,
    ArcticFox = false,
    Mammoth = false,
    Alien = false,
    AlienElite = false,
    Show = false,
    Size = 10
}

local function updateHitboxForModel(model)
    local root = model:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local name = model.Name:lower()
    local shouldResize =
        (hitboxSettings.Wolf and (name:find("wolf") or name:find("alpha"))) or
        (hitboxSettings.Bunny and name:find("bunny")) or
        (hitboxSettings.Cultist and (name:find("cultist") or name:find("cross"))) or
        (hitboxSettings.Bear and name:find("bear")) or
        (hitboxSettings.PolarBear and name:find("polar")) or
        (hitboxSettings.ArcticFox and name:find("arctic") or name:find("fox")) or
        (hitboxSettings.Mammoth and name:find("mammoth")) or
        (hitboxSettings.Alien and name:find("alien")) or
        (hitboxSettings.AlienElite and name:find("elite"))

    if shouldResize then
        root.Size = Vector3.new(hitboxSettings.Size, hitboxSettings.Size, hitboxSettings.Size)
        root.Transparency = hitboxSettings.Show and 0.5 or 1
        root.Color = Color3.fromRGB(255, 255, 255)
        root.Material = Enum.Material.Neon
        root.CanCollide = false
    end
end

task.spawn(function()
    while true do
        for _, model in ipairs(workspace:GetDescendants()) do
            if model:IsA("Model") and model:FindFirstChild("HumanoidRootPart") then
                updateHitboxForModel(model)
            end
        end
        task.wait(2)
    end
end)

Tabs.Hitbox:Toggle({Title = "Expand Wolf Hitbox", Default = false, Callback = function(val) hitboxSettings.Wolf = val end})
Tabs.Hitbox:Toggle({Title = "Expand Bunny Hitbox", Default = false, Callback = function(val) hitboxSettings.Bunny = val end})
Tabs.Hitbox:Toggle({Title = "Expand Cultist Hitbox", Default = false, Callback = function(val) hitboxSettings.Cultist = val end})
Tabs.Hitbox:Toggle({Title = "Expand Bear Hitbox", Default = false, Callback = function(val) hitboxSettings.Bear = val end})
Tabs.Hitbox:Toggle({Title = "Expand Polar Bear Hitbox", Default = false, Callback = function(val) hitboxSettings.PolarBear = val end})
Tabs.Hitbox:Toggle({Title = "Expand Arctic Fox Hitbox", Default = false, Callback = function(val) hitboxSettings.ArcticFox = val end})
Tabs.Hitbox:Toggle({Title = "Expand Mammoth Hitbox", Default = false, Callback = function(val) hitboxSettings.Mammoth = val end})
Tabs.Hitbox:Toggle({Title = "Expand Alien Hitbox", Default = false, Callback = function(val) hitboxSettings.Alien = val end})
Tabs.Hitbox:Toggle({Title = "Expand Alien Elite Hitbox", Default = false, Callback = function(val) hitboxSettings.AlienElite = val end})
Tabs.Hitbox:Slider({Title = "Hitbox Size", Value = {Min = 2, Max = 50, Default = 10}, Step = 1, Callback = function(val) hitboxSettings.Size = val end})
Tabs.Hitbox:Toggle({Title = "Show Hitbox (Transparency)", Default = false, Callback = function(val) hitboxSettings.Show = val end})

-----------------------------------------------------------------
-- AUTO DAYS TAB
-----------------------------------------------------------------
local autoDaysActive = false
local autoDaysThread

Tabs.AutoDays:Toggle({
    Title = "Activate Auto Days",
    Default = false,
    Callback = function(state)
        autoDaysActive = state
        if state then
            autoDaysThread = task.spawn(function()
                local Players = game:GetService("Players")
                local Workspace = game:GetService("Workspace")
                local VirtualInputManager = game:GetService("VirtualInputManager")
                local camera = Workspace.CurrentCamera
                local player = Players.LocalPlayer
                local center = Vector3.new(0.25, 7.82, -0.65)
                local platformPosition = Vector3.new(-1.88, -40.59, 3.62)
                local maxRadius = 1500
                local radiusStep = 50
                local angleStep = 10
                local delay = 0.05
                local carrotIterations = 15
                local function ensurePlatform()
                    if not Workspace:FindFirstChild("SafePlatform") then
                        local platform = Instance.new("Part")
                        platform.Size = Vector3.new(10, 1, 10)
                        platform.Position = platformPosition - Vector3.new(0, 0.5, 0)
                        platform.Anchored = true
                        platform.Name = "SafePlatform"
                        platform.Parent = Workspace
                    end
                end
                local function lookAt(target)
                    camera.CFrame = CFrame.new(camera.CFrame.Position, target.Position)
                end
                local function circleMovement(duration)

                    local char = player.Character or player.CharacterAdded:Wait()
                    local root = char:WaitForChild("HumanoidRootPart")
                    local startTime = tick()
                    while tick() - startTime < duration and autoDaysActive do
                        for radius = 0, maxRadius, radiusStep do
                            for angleDeg = 0, 360, angleStep do
                                if not autoDaysActive then return end
                                local angleRad = math.rad(angleDeg)
                                local x = center.X + radius * math.cos(angleRad)
                                local z = center.Z + radius * math.sin(angleRad)
                                root.CFrame = CFrame.new(x, center.Y, z)
                                task.wait(delay)
                                if tick() - startTime >= duration then return end
                            end
                        end
                    end
                end
                local function collectCarrots(times)
                    local char = player.Character or player.CharacterAdded:Wait()
                    local root = char:WaitForChild("HumanoidRootPart")
                    for i = 1, times do
                        if not autoDaysActive then return end
                        local items = {}
                        local carrot = Workspace:FindFirstChild("Items") and Workspace.Items:FindFirstChild("Carrot")
                        local patch = Workspace:FindFirstChild("Map") and Workspace.Map:FindFirstChild("Foliage") and Workspace.Map.Foliage:FindFirstChild("Carrot Patch")
                        local berry = Workspace:FindFirstChild("Items") and Workspace.Items:FindFirstChild("Berry")
                        if carrot then table.insert(items, carrot) end
                        if patch then table.insert(items, patch) end
                        if berry then table.insert(items, berry) end
                        for _, target in ipairs(items) do
                            if not autoDaysActive then return end
                            local part = target:IsA("Model") and target.PrimaryPart or target
                            if part then
                                local direction = (part.Position - root.Position).Unit
                                local offsetPos = part.Position - direction * 2
                                root.CFrame = CFrame.new(offsetPos + Vector3.new(0, 2, 0))
                                lookAt(part)
                                VirtualInputManager:SendKeyEvent(true, Enum.KeyCode.E, false, game)
                                task.wait(0.1)
                                VirtualInputManager:SendKeyEvent(false, Enum.KeyCode.E, false, game)
                                break
                            end
                        end
                        task.wait(0.2)
                    end
                end
                ensurePlatform()
                circleMovement(80)
                if not autoDaysActive then return end
                local char = player.Character or player.CharacterAdded:Wait()
                local root = char:WaitForChild("HumanoidRootPart")
                root.CFrame = CFrame.new(platformPosition)
                task.wait(60)
                while autoDaysActive do
                    collectCarrots(carrotIterations)
                    if not autoDaysActive then break end
                    root.CFrame = CFrame.new(platformPosition)
                    task.wait(60)
                end
            end)
        else
            autoDaysActive = false
            local char = Players.LocalPlayer.Character or Players.LocalPlayer.CharacterAdded:Wait()
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if hrp then
                hrp.CFrame = CFrame.new(traderPos)
            end
        end
    end
})


Tabs.AutoDays:Divider()
Tabs.AutoDays:Section({ Title = "Auto Cook Food" })




local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")

local player = Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local rootPart = character:WaitForChild("HumanoidRootPart")
local itemsFolder = Workspace:WaitForChild("Items")
local remoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")

local campfireDropPos = Vector3.new(0, 19, 0)
local autoCookItems = { "Morsel", "Steak", "Ribs" }

getgenv().AutoDaysAutoCookEnabled = false

Tabs.AutoDays:Toggle({
    Title = "Auto Cook Food",
    Default = false,
    Callback = function(state)
        getgenv().AutoDaysAutoCookEnabled = state
    end
})

task.spawn(function()
    while true do
        if getgenv().AutoDaysAutoCookEnabled then
            for _, itemName in ipairs(autoCookItems) do
                for _, item in ipairs(itemsFolder:GetChildren()) do
                    if item.Name == itemName then
                        local part = item.PrimaryPart or item:FindFirstChildWhichIsA("BasePart") or item:FindFirstChild("Handle")
                        if not part then break end
                        if not item.PrimaryPart then
                            pcall(function() item.PrimaryPart = part end)
                        end
                        pcall(function()
                            remoteEvents.RequestStartDraggingItem:FireServer(item)
                            task.wait(0.05)
                            item:SetPrimaryPartCFrame(CFrame.new(campfireDropPos))
                            task.wait(0.05)
                            remoteEvents.StopDraggingItem:FireServer(item)
                        end)
                    end
                end
            end
        end
        task.wait(2.5)
    end
end)




local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer

getgenv().KillAuraActive = false
getgenv().KillAuraRadius = 100

local toolsDamageIDs = {
    ["Old Axe"] = "1_8982038982",
    ["Good Axe"] = "112_8982038982",
    ["Strong Axe"] = "116_8982038982",
    ["Chainsaw"] = "647_8992824875",
    ["Spear"] = "196_8999010016"
}

local RemoteEvents = ReplicatedStorage:WaitForChild("RemoteEvents")
local ToolDamageObject = RemoteEvents:WaitForChild("ToolDamageObject")
local EquipItemHandle = RemoteEvents:WaitForChild("EquipItemHandle")
local UnequipItemHandle = RemoteEvents:WaitForChild("UnequipItemHandle")

local function getAnyToolWithDamageID()
    local inventory = LocalPlayer:FindFirstChild("Inventory")
    if not inventory then return nil, nil end
    for toolName, damageID in pairs(toolsDamageIDs) do
        local tool = inventory:FindFirstChild(toolName)
        if tool then
            return tool, damageID
        end
    end
    return nil, nil
end

local function equipTool(tool)
    if tool then
        EquipItemHandle:FireServer("FireAllClients", tool)
    end
end

Tabs.KillAll:Toggle({
    Title = "Kill Aura",
    Default = false,
    Callback = function(state)
        getgenv().KillAuraActive = state
    end
})



Tabs.KillAll:Slider({
    Title = "Kill Aura Radius",
    Step = 1,
    Value = {Min = 10, Max = 150, Default = 100},
    Callback = function(val)
        getgenv().KillAuraRadius = tonumber(val)
    end
})

task.spawn(function()
    while true do
        if getgenv().KillAuraActive then
            local character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
            local hrp = character and character:FindFirstChild("HumanoidRootPart")
            if hrp then
                local tool, damageID = getAnyToolWithDamageID()
                if tool and damageID then
                    equipTool(tool)
                    for _, mob in ipairs(Workspace:WaitForChild("Characters"):GetChildren()) do
                        if mob:IsA("Model") then
                            local part = mob:FindFirstChildWhichIsA("BasePart")
                            if part and (part.Position - hrp.Position).Magnitude <= tonumber(getgenv().KillAuraRadius) then
                                pcall(function()
                                    ToolDamageObject:InvokeServer(
                                        mob,
                                        tool,
                                        damageID,
                                        CFrame.new(part.Position)
                                    )
                                end)
                            end
                        end
                    end
                end
            end
        end
        task.wait(0.1)
    end
end)






-----------------------------------------------------------------
-- MISC TAB
-----------------------------------------------------------------
getgenv().speedEnabled = false
getgenv().speedValue = 28
Tabs.Misc:Toggle({
    Title = "Speed Hack",
    Default = false,
    Callback = function(v)
        getgenv().speedEnabled = v
        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local hum = char:FindFirstChild("Humanoid")
        if hum then hum.WalkSpeed = v and getgenv().speedValue or 16 end
    end
})
Tabs.Misc:Slider({
    Title = "Speed Value",
    Value = {Min = 16, Max = 600, Default = 28},
    Step = 1,
    Callback = function(val)
        getgenv().speedValue = val
        if getgenv().speedEnabled then
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
            if hum then hum.WalkSpeed = val end
        end
    end
})

getgenv().jpEnabled = false
getgenv().jpValue = 60

Tabs.Misc:Toggle({
    Title = "Jump Boost",
    Default = false,
    Callback = function(v)
        getgenv().jpEnabled = v
        local char = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
        local hum = char:FindFirstChild("Humanoid")
        if hum then
            hum.JumpPower = v and getgenv().jpValue or 50
        end
    end
})

Tabs.Misc:Slider({
    Title = "Jump Power",
    Value = {Min = 50, Max = 300, Default = 60},
    Step = 1,
    Callback = function(val)
        getgenv().jpValue = val
        if getgenv().jpEnabled then
            local hum = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid")
            if hum then
                hum.JumpPower = val
            end
        end
    end
})

local fullbrightActive = false
local fullbrightThread

Tabs.Misc:Toggle({
    Title = "Fullbright",
    Default = false,
    Callback = function(state)
        fullbrightActive = state

        if state then
            -- Start a new thread that reapplies lighting every 15 seconds
            fullbrightThread = task.spawn(function()
                local Lighting = game:GetService("Lighting")
                while fullbrightActive do
                    Lighting.Ambient = Color3.new(1, 1, 1)
                    Lighting.Brightness = 10
                    Lighting.OutdoorAmbient = Color3.new(1, 1, 1)
                    Lighting.ClockTime = 12
                    task.wait(10)
                end
            end)
        else
            -- Stop the thread by setting the flag; thread ends next wait
            fullbrightActive = false
        end
    end
})


local Noclip_Mingle = false

Tabs.Misc:Toggle({
    Title = "Noclip",
    Default = false,
    Callback = function(state)
        Noclip_Mingle = state
        local LocalPlayer = game:GetService("Players").LocalPlayer
        if not state and LocalPlayer and LocalPlayer.Character then
            for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = true
                end
            end
        end
    end
})

game:GetService("RunService").Stepped:Connect(function()
    if Noclip_Mingle then
        local LocalPlayer = game:GetService("Players").LocalPlayer
        if LocalPlayer and LocalPlayer.Character then
            for _, part in pairs(LocalPlayer.Character:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CanCollide = false
                end
            end
        end
    end
end)



local showFPS, showPing = true, true
local fpsText, msText = Drawing.new("Text"), Drawing.new("Text")
fpsText.Size, fpsText.Position, fpsText.Color, fpsText.Center, fpsText.Outline, fpsText.Visible =
    16, Vector2.new(Camera.ViewportSize.X-100, 10), Color3.fromRGB(0,255,0), false, true, showFPS
msText.Size, msText.Position, msText.Color, msText.Center, msText.Outline, msText.Visible =
    16, Vector2.new(Camera.ViewportSize.X-100, 30), Color3.fromRGB(0,255,0), false, true, showPing
local fpsCounter, fpsLastUpdate = 0, tick()

RunService.RenderStepped:Connect(function()
    fpsCounter = fpsCounter + 1
    if tick() - fpsLastUpdate >= 1 then
        if showFPS then
            fpsText.Text = "FPS: " .. tostring(fpsCounter)
            fpsText.Visible = true
        else
            fpsText.Visible = false
        end
        if showPing then
            local pingStat = game:GetService("Stats").Network.ServerStatsItem["Data Ping"]
            local ping = pingStat and math.floor(pingStat:GetValue()) or 0
            msText.Text = "Ping: " .. ping .. " ms"
            if ping <= 60 then
                msText.Color = Color3.fromRGB(0, 255, 0)
            elseif ping <= 120 then
                msText.Color = Color3.fromRGB(255, 165, 0)
            else
                msText.Color = Color3.fromRGB(255, 0, 0)
            end
            msText.Visible = true
        else
            msText.Visible = false
        end
        fpsCounter = 0
        fpsLastUpdate = tick()
    end
end)
Tabs.Misc:Toggle({Title="Show FPS", Default=true, Callback=function(val) showFPS=val; fpsText.Visible=val end})
Tabs.Misc:Toggle({Title="Show Ping (ms)", Default=true, Callback=function(val) showPing=val; msText.Visible=val end})

Tabs.Misc:Button({
    Title = "FPS Boost",
    Callback = function()
        pcall(function()
            settings().Rendering.QualityLevel = Enum.QualityLevel.Level01
            local lighting = game:GetService("Lighting")
            lighting.Brightness = 0
            lighting.FogEnd = 100
            lighting.GlobalShadows = false
            lighting.EnvironmentDiffuseScale = 0
            lighting.EnvironmentSpecularScale = 0
            lighting.ClockTime = 14
            lighting.OutdoorAmbient = Color3.new(0, 0, 0)
            local terrain = workspace:FindFirstChildOfClass("Terrain")
            if terrain then
                terrain.WaterWaveSize = 0
                terrain.WaterWaveSpeed = 0
                terrain.WaterReflectance = 0
                terrain.WaterTransparency = 1
            end
            for _, obj in ipairs(lighting:GetDescendants()) do
                if obj:IsA("PostEffect") or obj:IsA("BloomEffect") or obj:IsA("ColorCorrectionEffect") or obj:IsA("SunRaysEffect") or obj:IsA("BlurEffect") then
                    obj.Enabled = false
                end
            end
            for _, obj in ipairs(game:GetDescendants()) do
                if obj:IsA("ParticleEmitter") or obj:IsA("Trail") then
                    obj.Enabled = false
                elseif obj:IsA("Texture") or obj:IsA("Decal") then
                    obj.Transparency = 1
                end
            end
            for _, part in ipairs(workspace:GetDescendants()) do
                if part:IsA("BasePart") then
                    part.CastShadow = false
                end
            end
        end)
        print("FPS Boost Applied")
    end
})

-----------------------------------------------------------------
-- ESP TAB
-----------------------------------------------------------------
local function createESPLabel(parent)
    if parent:FindFirstChild("ESP_Label") then return end
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "ESP_Label"
    billboard.Adornee = parent
    billboard.Size = UDim2.new(0, 50, 0, 50)
    billboard.StudsOffset = Vector3.new(0, 3, 0)
    billboard.AlwaysOnTop = true
    billboard.Parent = parent

    local textLabel = Instance.new("TextLabel")
    textLabel.Size = UDim2.new(1, 0, 1, 0)
    textLabel.BackgroundTransparency = 1
    textLabel.Text = parent.Name
    textLabel.TextColor3 = Color3.fromRGB(25, 25, 112)
    textLabel.TextStrokeTransparency = 0.5
    textLabel.TextScaled = true
    textLabel.Font = Enum.Font.SourceSansBold
    textLabel.Parent = billboard
end

local function createESPHighlight(item)
    if item:FindFirstChild("Highlight") then return end
    local highlight = Instance.new("Highlight")
    highlight.Name = "Highlight"
    highlight.Parent = item
    highlight.Adornee = item
    highlight.FillTransparency = 0.5
    highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
    if item.Name == "Bandage" then
        highlight.FillColor = Color3.fromRGB(0, 0, 0)
    elseif item.Name == "Log" then
        highlight.FillColor = Color3.fromRGB(139, 69, 19)
    elseif item.Name == "Coal" then
        highlight.FillColor = Color3.fromRGB(50, 50, 50)
    elseif item.Name == "Fuel Canister" then
        highlight.FillColor = Color3.fromRGB(255, 0, 0)
    elseif item.Name == "Revolver Ammo" then
        highlight.FillColor = Color3.fromRGB(255, 215, 0)
    end
end

local function removeESP(item)
    if item:FindFirstChild("Highlight") then
        item.Highlight:Destroy()
    end
    if item:FindFirstChild("ESP_Label") then
        item.ESP_Label:Destroy()
    end
end

local function ESPisFood(item)
    return item:GetAttribute("RestoreHunger")
end
local function ESPisScrappable(item)
    return item:GetAttribute("Scrappable")
end
local function ESPisFuel(item)
    return item:GetAttribute("BurnFuel")
end

local ESP_ITEMS = {
    Health = {"Bandage"},
    Fuel = {"Fuel Canister", "Coal", "Sapling", "Log"},
    Food = {"Carrot", "Apple", "Berry"},
    Scrappable = {"Alpha Wolf Corpse", "Wolf Corpse"},
    Other = {
        "Revolver Ammo", "Lost Child", "Lost Child2", "Lost Child3", "Item Chest", "Rifle Ammo",
        "Rifle", "Ammo", "Revolver", "Leather Body", "Iron Body"
    }
}

local function toggleCategoryESP(category, enabled, customCheck)
    local items = ESP_ITEMS[category]
    local Workspace = game:GetService("Workspace")
    if enabled then
        for _, item in pairs(Workspace.Items:GetChildren()) do
            if (table.find(items, item.Name) or (customCheck and customCheck(item))) then
                createESPHighlight(item)
                createESPLabel(item)
            end
        end
        for _, item in pairs(Workspace.Characters:GetChildren()) do
            if (table.find(items, item.Name) or (customCheck and customCheck(item))) then
                createESPHighlight(item)
                createESPLabel(item)
            end
        end
        if not _G["esp_"..category.."Added"] then
            _G["esp_"..category.."Added"] = Workspace.Items.ChildAdded:Connect(function(item)
                if (table.find(items, item.Name) or (customCheck and customCheck(item))) then
                    createESPHighlight(item)
                    createESPLabel(item)
                end
            end)
        end
        if not _G["esp_"..category.."CharAdded"] then
            _G["esp_"..category.."CharAdded"] = Workspace.Characters.ChildAdded:Connect(function(item)
                if (table.find(items, item.Name) or (customCheck and customCheck(item))) then
                    createESPHighlight(item)
                    createESPLabel(item)
                end
            end)
        end
    else
        for _, item in pairs(Workspace.Items:GetChildren()) do
            if (table.find(items, item.Name) or (customCheck and customCheck(item))) then
                removeESP(item)
            end
        end
        for _, item in pairs(Workspace.Characters:GetChildren()) do
            if (table.find(items, item.Name) or (customCheck and customCheck(item))) then
                removeESP(item)
            end
        end
        if _G["esp_"..category.."Added"] then
            _G["esp_"..category.."Added"]:Disconnect()
            _G["esp_"..category.."Added"] = nil
        end
        if _G["esp_"..category.."CharAdded"] then
            _G["esp_"..category.."CharAdded"]:Disconnect()
            _G["esp_"..category.."CharAdded"] = nil
        end
    end
end

Tabs.Esp:Toggle({
    Title = "Health ESP",
    Default = false,
    Callback = function(state)
        toggleCategoryESP("Health", state)
    end
})
Tabs.Esp:Toggle({
    Title = "Fuel ESP",
    Default = false,
    Callback = function(state)
        toggleCategoryESP("Fuel", state, ESPisFuel)
    end
})
Tabs.Esp:Toggle({
    Title = "Food ESP",
    Default = false,
    Callback = function(state)
        toggleCategoryESP("Food", state, ESPisFood)
    end
})
Tabs.Esp:Toggle({
    Title = "Scrappable ESP",
    Default = false,
    Callback = function(state)
        toggleCategoryESP("Scrappable", state, ESPisScrappable)
    end
})
Tabs.Esp:Toggle({
    Title = "Other ESP",
    Default = false,
    Callback = function(state)
        toggleCategoryESP("Other", state)
    end
})

Window._finishOz()
