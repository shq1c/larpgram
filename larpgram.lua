-- LARPGRAM Auto Farm — shqscirpt UI Edition
-- Mobile hub, draggable, closable
-- Executor: Delta / Fluxus / Arceus X / Xeno

local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local VirtualUser = game:GetService("VirtualUser")

local LocalPlayer = Players.LocalPlayer

-- ========== CONFIG ==========
local CFG = {
    GiftNames = {"Gift", "Box", "Present", "Crate", "Подарок", "подарок"},
    StarNames = {"Star", "Stars", "Звезда", "Звёзды", "звезда", "звёзды", "Coin", "Money"},
    UpgradeNames = {"Upgrade", "Улучшить", "LevelUp", "UpgradeGift"},
    SellNames = {"Sell", "Market", "Продать", "Рынок", "Trade"},
    HoldNames = {"Hold", "Press", "Удерживать", "MiniGame"},

    Accent = Color3.fromRGB(160, 90, 255),
    Bg = Color3.fromRGB(18, 18, 24),
    Bg2 = Color3.fromRGB(26, 26, 36),
    Text = Color3.fromRGB(240, 240, 250),
    Sub = Color3.fromRGB(150, 150, 170),
    EspColor = Color3.fromRGB(255, 215, 0),
    ImageId = "", -- свой id картинки, если встроенная не грузится
}

-- ========== STATE ==========
local State = {
    Open = false, -- запуск сразу кнопкой с аватаркой
    AutoFarmStars = true,
    AutoBuyGifts = true,
    AutoUpgradeGifts = true,
    AutoSellGifts = true,
    ESP = true,
    AntiAFK = true,

    FarmInterval = 0.15,
    ActionDelay = 0.3,
    BuyDelay = 1.0,
    UpgradeDelay = 0.8,
    SellDelay = 1.2,
    WalkSpeed = 120,
    JumpPower = 100,
    Debug = false,
}

-- ========== CLEANUP ==========
if _G.larpgramCleanup then pcall(_G.larpgramCleanup) end
pcall(function() LocalPlayer.PlayerGui:FindFirstChild("LARPGRAM_UI"):Destroy() end)

-- ========== HELPERS ==========
local running = true
local conns = {}
local function bind(signal, fn)
    table.insert(conns, signal:Connect(fn))
end

local function isPress(i)
    return i.UserInputType == Enum.UserInputType.Touch or i.UserInputType == Enum.UserInputType.MouseButton1
end
local function isMove(active, i) -- только тот же палец или мышь
    return i == active or (active.UserInputType == Enum.UserInputType.MouseButton1 and i.UserInputType == Enum.UserInputType.MouseMovement)
end
local function isRelease(active, i)
    return i == active or i.UserInputType == Enum.UserInputType.MouseButton1
end

local function corner(p, r)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, r or 14)
    c.Parent = p
    return c
end

local function stroke(p, color, th)
    local s = Instance.new("UIStroke")
    s.Color = color or CFG.Accent
    s.Thickness = th or 1.2
    s.Transparency = 0.3
    s.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    s.Parent = p
    return s
end

local function gradient(p, c1, c2, rot)
    local g = Instance.new("UIGradient")
    g.Color = ColorSequence.new{
        ColorSequenceKeypoint.new(0, c1),
        ColorSequenceKeypoint.new(1, c2),
    }
    g.Rotation = rot or 45
    g.Parent = p
    return g
end

-- ========== GUI ==========
local gui = Instance.new("ScreenGui")
gui.Name = "LARPGRAM_UI"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.IgnoreGuiInset = false -- не залезать под верхнюю панель Roblox
gui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Window
local window = Instance.new("Frame")
window.Name = "Window"
window.Size = UDim2.new(0, 270, 0, 300)
window.Position = UDim2.new(0.5, -135, 0, 8)
window.BackgroundColor3 = Color3.new(1, 1, 1)
window.BorderSizePixel = 0
window.Visible = State.Open
window.Active = true
window.ClipsDescendants = true
window.Parent = gui
corner(window, 18)
stroke(window, CFG.Accent, 1.5)
gradient(window, CFG.Bg2, CFG.Bg, 135)

-- Header
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundColor3 = CFG.Bg2
header.BackgroundTransparency = 0.2
header.BorderSizePixel = 0
header.Parent = window
corner(header, 18)

local headerFix = Instance.new("Frame")
headerFix.Size = UDim2.new(1, 0, 0, 16)
headerFix.Position = UDim2.new(0, 0, 1, -16)
headerFix.BackgroundColor3 = CFG.Bg2
headerFix.BackgroundTransparency = 0.2
headerFix.BorderSizePixel = 0
headerFix.Parent = header

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -80, 0, 34)
title.Position = UDim2.new(0, 16, 0, 0)
title.BackgroundTransparency = 1
title.Text = "LARPGRAM"
title.Font = Enum.Font.GothamBlack
title.TextSize = 19
title.TextColor3 = CFG.Text
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = header
gradient(title, Color3.fromRGB(200, 140, 255), Color3.fromRGB(120, 90, 255), 90)

local sub = Instance.new("TextLabel")
sub.Size = UDim2.new(0, 140, 0, 12)
sub.Position = UDim2.new(0, 16, 1, -18)
sub.BackgroundTransparency = 1
sub.Text = "shqscirpt  •  auto farm"
sub.Font = Enum.Font.Gotham
sub.TextSize = 10
sub.TextColor3 = CFG.Sub
sub.TextXAlignment = Enum.TextXAlignment.Left
sub.Parent = header

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0, 40, 0, 40)
closeBtn.Position = UDim2.new(1, -44, 0, 4)
closeBtn.BackgroundColor3 = Color3.fromRGB(240, 70, 70)
closeBtn.Text = "×"
closeBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
closeBtn.Font = Enum.Font.GothamBlack
closeBtn.TextSize = 22
closeBtn.AutoButtonColor = false
closeBtn.Parent = header
corner(closeBtn, 10)

-- Body
local body = Instance.new("ScrollingFrame")
body.Size = UDim2.new(1, -24, 1, -78)
body.Position = UDim2.new(0, 12, 0, 60)
body.BackgroundTransparency = 1
body.BorderSizePixel = 0
body.ScrollBarThickness = 3
body.ScrollBarImageColor3 = CFG.Accent
body.CanvasSize = UDim2.new(0, 0, 0, 0)
body.AutomaticCanvasSize = Enum.AutomaticSize.Y
body.Parent = window

local bodyLayout = Instance.new("UIListLayout")
bodyLayout.Padding = UDim.new(0, 8)
bodyLayout.SortOrder = Enum.SortOrder.LayoutOrder
bodyLayout.Parent = body

-- Toggle Button
local toggle = Instance.new("TextButton")
toggle.Size = UDim2.new(0, 60, 0, 60)
toggle.Position = UDim2.new(0, 12, 0.3, 0)
toggle.BackgroundColor3 = CFG.Accent
toggle.Text = "L"
toggle.TextColor3 = Color3.fromRGB(255, 255, 255)
toggle.Font = Enum.Font.GothamBlack
toggle.TextSize = 22
toggle.AutoButtonColor = false
toggle.Visible = not State.Open
toggle.Parent = gui
corner(toggle, 30)
stroke(toggle, Color3.fromRGB(255, 255, 255), 1.5)

-- ========== АВАТАРКА ==========
local AVATAR_B64 = [[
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
LdB/6E3/AAEUAffY6UUUUAFFFFABRRRQB//Z
]]

local function b64decode(data)
    local chars = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
    local map = {}
    for i = 1, 64 do map[chars:byte(i)] = i - 1 end
    local out, acc, bits = {}, 0, 0
    for i = 1, #data do
        local v = map[data:byte(i)]
        if v then
            acc, bits = acc * 64 + v, bits + 6
            if bits >= 8 then
                bits = bits - 8
                out[#out + 1] = string.char(math.floor(acc / 2 ^ bits))
                acc = acc % 2 ^ bits
            end
        end
    end
    return table.concat(out)
end

local function loadAvatar()
    if CFG.ImageId ~= "" then return CFG.ImageId end
    local ok, id = pcall(function()
        writefile("larpgram_avatar.jpg", b64decode(AVATAR_B64))
        return (getcustomasset or getsynasset)("larpgram_avatar.jpg")
    end)
    if ok then return id end
    warn("[LARPGRAM] аватарка не загрузилась:", id)
    return nil
end

local avatar = loadAvatar()
if avatar then
    local function addAvatar(parent, size, pos)
        local img = Instance.new("ImageLabel")
        img.Size = size
        img.Position = pos
        img.BackgroundColor3 = Color3.new(1, 1, 1)
        img.BorderSizePixel = 0
        img.Image = avatar
        img.Parent = parent
        corner(img, 30)
    end
    toggle.Text = ""
    addAvatar(toggle, UDim2.new(1, 0, 1, 0), UDim2.new(0, 0, 0, 0))
    addAvatar(header, UDim2.new(0, 36, 0, 36), UDim2.new(0, 8, 0, 6))
    title.Position = UDim2.new(0, 52, 0, 0)
    sub.Position = UDim2.new(0, 52, 1, -18)
end

-- ========== UI BUILDERS ==========
local function makeToggle(name, get, set, desc)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 52)
    holder.BackgroundColor3 = CFG.Bg2
    holder.BackgroundTransparency = 0.25
    holder.BorderSizePixel = 0
    holder.Parent = body
    corner(holder, 12)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -90, 0, 24)
    lbl.Position = UDim2.new(0, 14, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Text = name
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 15
    lbl.TextColor3 = CFG.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = holder

    local d = Instance.new("TextLabel")
    d.Size = UDim2.new(1, -90, 0, 16)
    d.Position = UDim2.new(0, 14, 0, 28)
    d.BackgroundTransparency = 1
    d.Text = desc or ""
    d.Font = Enum.Font.Gotham
    d.TextSize = 11
    d.TextColor3 = CFG.Sub
    d.TextXAlignment = Enum.TextXAlignment.Left
    d.Parent = holder

    local sw = Instance.new("Frame")
    sw.Size = UDim2.new(0, 52, 0, 28)
    sw.Position = UDim2.new(1, -66, 0.5, -14)
    sw.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    sw.BorderSizePixel = 0
    sw.Parent = holder
    corner(sw, 14)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 22, 0, 22)
    knob.Position = UDim2.new(0, 3, 0, 3)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = sw
    corner(knob, 11)

    local function refresh()
        local on = get()
        TweenService:Create(sw, TweenInfo.new(0.15), {
            BackgroundColor3 = on and CFG.Accent or Color3.fromRGB(60, 60, 80)
        }):Play()
        TweenService:Create(knob, TweenInfo.new(0.15), {
            Position = on and UDim2.new(1, -25, 0, 3) or UDim2.new(0, 3, 0, 3)
        }):Play()
    end

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 1, 0)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = holder
    btn.MouseButton1Click:Connect(function()
        set(not get())
        refresh()
    end)
    refresh()
end

local function makeSlider(name, min, max, init, onChange)
    local holder = Instance.new("Frame")
    holder.Size = UDim2.new(1, 0, 0, 64)
    holder.BackgroundColor3 = CFG.Bg2
    holder.BackgroundTransparency = 0.25
    holder.BorderSizePixel = 0
    holder.Parent = body
    corner(holder, 12)

    local lbl = Instance.new("TextLabel")
    lbl.Size = UDim2.new(1, -20, 0, 22)
    lbl.Position = UDim2.new(0, 14, 0, 6)
    lbl.BackgroundTransparency = 1
    lbl.Text = name .. ": " .. tostring(init)
    lbl.Font = Enum.Font.GothamBold
    lbl.TextSize = 14
    lbl.TextColor3 = CFG.Text
    lbl.TextXAlignment = Enum.TextXAlignment.Left
    lbl.Parent = holder

    local track = Instance.new("Frame")
    track.Size = UDim2.new(1, -28, 0, 8)
    track.Position = UDim2.new(0, 14, 0, 40)
    track.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    track.BorderSizePixel = 0
    track.Parent = holder
    corner(track, 4)

    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((init - min) / (max - min), 0, 1, 0)
    fill.BackgroundColor3 = CFG.Accent
    fill.BorderSizePixel = 0
    fill.Parent = track
    corner(fill, 4)

    local knob = Instance.new("Frame")
    knob.Size = UDim2.new(0, 18, 0, 18)
    knob.AnchorPoint = Vector2.new(0.5, 0.5)
    knob.Position = UDim2.new((init - min) / (max - min), 0, 0.5, 0)
    knob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    knob.BorderSizePixel = 0
    knob.Parent = track
    corner(knob, 9)

    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 32)
    btn.Position = UDim2.new(0, 0, 1, -32)
    btn.BackgroundTransparency = 1
    btn.Text = ""
    btn.Parent = holder

    local drag
    local function setX(x)
        local t = math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1)
        local v = math.floor(min + (max - min) * t + 0.5)
        fill.Size = UDim2.new(t, 0, 1, 0)
        knob.Position = UDim2.new(t, 0, 0.5, 0)
        lbl.Text = name .. ": " .. tostring(v)
        onChange(v)
    end

    btn.InputBegan:Connect(function(i)
        if isPress(i) then
            drag = i
            body.ScrollingEnabled = false -- чтобы список не ехал вместе со слайдером
            setX(i.Position.X)
        end
    end)
    bind(UserInputService.InputChanged, function(i)
        if drag and isMove(drag, i) then setX(i.Position.X) end
    end)
    bind(UserInputService.InputEnded, function(i)
        if drag and isRelease(drag, i) then
            drag = nil
            body.ScrollingEnabled = true
        end
    end)
end

-- ========== POPULATE UI ==========
makeToggle("Auto Farm Stars", function() return State.AutoFarmStars end, function(v) State.AutoFarmStars = v end, "Зажатие подарков / мини-игры")
makeToggle("Auto Buy Gifts", function() return State.AutoBuyGifts end, function(v) State.AutoBuyGifts = v end, "Покупка подарков")
makeToggle("Auto Upgrade", function() return State.AutoUpgradeGifts end, function(v) State.AutoUpgradeGifts = v end, "Улучшение подарков")
makeToggle("Auto Sell", function() return State.AutoSellGifts end, function(v) State.AutoSellGifts = v end, "Продажа на маркете")
makeToggle("ESP Gifts", function() return State.ESP end, function(v) State.ESP = v end, "Подсветка подарков")
makeToggle("Anti-AFK", function() return State.AntiAFK end, function(v) State.AntiAFK = v end, "Не кикает за неактивность")

makeSlider("Farm Interval", 5, 100, 15, function(v) State.FarmInterval = v / 100 end)
makeSlider("Action Delay", 10, 200, 30, function(v) State.ActionDelay = v / 100 end)
makeSlider("WalkSpeed", 16, 250, 120, function(v) State.WalkSpeed = v end)
makeSlider("JumpPower", 50, 400, 100, function(v) State.JumpPower = v end)

-- ========== DRAG ==========
local function clampToScreen(obj)
    local screen = gui.AbsoluteSize
    if screen.Y < 100 then return end
    local p = obj.Position
    obj.Position = UDim2.fromOffset(
        math.clamp(p.X.Scale * screen.X + p.X.Offset, 0, math.max(0, screen.X - obj.Size.X.Offset)),
        math.clamp(p.Y.Scale * screen.Y + p.Y.Offset, 0, math.max(0, screen.Y - obj.Size.Y.Offset)))
end

local function makeDraggable(handle, target, onTap)
    local active, start, startPos
    handle.InputBegan:Connect(function(i)
        if isPress(i) then
            active, start, startPos = i, i.Position, target.Position
        end
    end)
    bind(UserInputService.InputChanged, function(i)
        if active and isMove(active, i) then
            local d = i.Position - start
            target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
            clampToScreen(target)
        end
    end)
    bind(UserInputService.InputEnded, function(i)
        if active and isRelease(active, i) then
            local d = i.Position - start
            active = nil
            if onTap and d.Magnitude < 10 then onTap() end
        end
    end)
end

makeDraggable(header, window)
makeDraggable(toggle, toggle, function()
    State.Open = true
    window.Visible = true
    toggle.Visible = false
end)

-- подгонка под экран телефона и поворот
local function fit()
    local screen = gui.AbsoluteSize
    if screen.Y < 100 then return end
    window.Size = UDim2.fromOffset(270, math.min(400, screen.Y - 16))
    clampToScreen(window)
    clampToScreen(toggle)
end
bind(gui:GetPropertyChangedSignal("AbsoluteSize"), fit)
fit()

-- ========== CLOSE / OPEN ==========
closeBtn.MouseButton1Click:Connect(function()
    State.Open = false
    window.Visible = false
    toggle.Visible = true
end)

-- ========== LARPGRAM LOGIC ==========
local function getChar()
    return LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
end

local function getHRP()
    local c = getChar()
    return c and c:FindFirstChild("HumanoidRootPart")
end

local function getPos(obj)
    return obj:IsA("Model") and obj:GetPivot().Position or obj.Position
end

local function tp(pos)
    local hrp = getHRP()
    if hrp then hrp.CFrame = CFrame.new(pos + Vector3.new(0, 3, 0)) end
end

-- Совпадение по целым словам: "Start" больше не "Star", "Hitbox" не "Box"
local function matches(name, patterns)
    local words = name:gsub("(%l)(%u)", "%1 %2"):lower()
    local flat = name:lower():gsub("[%s_%-%d]", "")
    if flat:find("hitbox", 1, true) then return false end
    for _, pat in ipairs(patterns) do
        local p = pat:lower()
        if p:match("^%a+$") then
            if flat == p or flat == p .. "s" then return true end
            for w in words:gmatch("%a+") do
                if w == p or w == p .. "s" then return true end
            end
        elseif name:find(pat, 1, true) then -- кириллица
            return true
        end
    end
    return false
end

local function emptyCache()
    return {gift = {}, star = {}, upgrade = {}, sell = {}, hold = {}}
end
local cache = emptyCache()

-- Один скан Workspace в секунду вместо нескольких за каждый цикл
local function scan()
    local new = emptyCache()
    local char = LocalPlayer.Character
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if (obj:IsA("BasePart") or obj:IsA("Model")) and not (char and obj:IsDescendantOf(char)) then
            local n = obj.Name
            local isUpgrade = matches(n, CFG.UpgradeNames)
            local isSell = matches(n, CFG.SellNames)
            if isUpgrade then table.insert(new.upgrade, obj) end
            if isSell then table.insert(new.sell, obj) end
            -- "UpgradeGift" это улучшение, а не подарок
            if not (isUpgrade or isSell) and matches(n, CFG.GiftNames) then table.insert(new.gift, obj) end
            if matches(n, CFG.StarNames) then table.insert(new.star, obj) end
            if matches(n, CFG.HoldNames) then table.insert(new.hold, obj) end
        end
    end
    cache = new
end

local function findNearest(list, maxDist, skip)
    local hrp = getHRP()
    if not hrp then return nil end
    local best, bestDist = nil, maxDist
    for _, obj in ipairs(list) do
        if obj.Parent and not (skip and (skip[obj] or 0) > os.clock()) then
            local d = (getPos(obj) - hrp.Position).Magnitude
            if d < bestDist then best, bestDist = obj, d end
        end
    end
    return best
end

-- Ищет prompt на любой глубине и держит столько, сколько требует игра
local function firePrompt(obj)
    local p = obj:FindFirstChildWhichIsA("ProximityPrompt", true)
    if p and p.Enabled then
        p:InputHoldBegin()
        task.wait(p.HoldDuration + 0.1)
        p:InputHoldEnd()
    end
end

local function clickTap()
    VirtualUser:CaptureController()
    VirtualUser:ClickButton1(Vector2.new(0, 0))
end

local function visit(obj, delay)
    tp(getPos(obj))
    task.wait(delay)
    firePrompt(obj)
end

local visited = setmetatable({}, {__mode = "k"})

local function autoFarmStars()
    if not State.AutoFarmStars then return end
    local hold = findNearest(cache.hold, 150)
    if hold then
        visit(hold, 0.1)
        clickTap()
    else
        local star = findNearest(cache.star, 250, visited)
        if not star then return end
        visit(star, 0.1)
        visited[star] = os.clock() + 3 -- не застревать на одной звезде
    end
    task.wait(State.FarmInterval)
end

local function interact(enabled, list, after)
    if not enabled then return end
    local obj = findNearest(list, 250)
    if obj then
        visit(obj, State.ActionDelay)
        task.wait(after)
    end
end

-- ========== ESP ==========
local highlights = {}

local function clearESP()
    for _, hl in pairs(highlights) do hl:Destroy() end
    highlights = {}
end

local function updateESP()
    if not State.ESP then return clearESP() end
    local count = 0
    for obj, hl in pairs(highlights) do
        if obj.Parent and hl.Parent then
            count = count + 1
        else
            hl:Destroy()
            highlights[obj] = nil
        end
    end
    for _, obj in ipairs(cache.gift) do
        if count >= 31 then break end -- лимит Roblox на Highlight
        local covered = highlights[obj] ~= nil
        for other in pairs(highlights) do
            if obj:IsDescendantOf(other) then covered = true break end
        end
        if not covered then
            local hl = Instance.new("Highlight")
            hl.Name = "LarpESP"
            hl.FillColor = CFG.EspColor
            hl.OutlineColor = Color3.fromRGB(255, 255, 255)
            hl.FillTransparency = 0.55
            hl.OutlineTransparency = 0
            hl.Parent = obj
            highlights[obj] = hl
            count = count + 1
        end
    end
end

-- ========== MAIN LOOPS ==========
task.spawn(function()
    while running do
        pcall(scan)
        pcall(updateESP)
        task.wait(1)
    end
end)

task.spawn(function()
    while running do
        local ok, err = pcall(function()
            autoFarmStars()
            interact(State.AutoBuyGifts, cache.gift, State.BuyDelay)
            interact(State.AutoUpgradeGifts, cache.upgrade, State.UpgradeDelay)
            interact(State.AutoSellGifts, cache.sell, State.SellDelay)
        end)
        if not ok and State.Debug then warn("[LARPGRAM]", err) end
        task.wait(0.1)
    end
end)

local originals = {}
bind(RunService.Heartbeat, function()
    local char = LocalPlayer.Character
    local hum = char and char:FindFirstChildOfClass("Humanoid")
    if hum then
        if not originals[hum] then originals[hum] = {hum.WalkSpeed, hum.JumpPower, hum.UseJumpPower} end
        hum.UseJumpPower = true
        hum.WalkSpeed = State.WalkSpeed
        hum.JumpPower = State.JumpPower
    end
end)

bind(LocalPlayer.Idled, function()
    if State.AntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end
end)

-- ========== CLEANUP HOOK ==========
_G.larpgramCleanup = function()
    running = false
    for _, c in ipairs(conns) do c:Disconnect() end
    clearESP()
    for hum, o in pairs(originals) do
        hum.WalkSpeed, hum.JumpPower, hum.UseJumpPower = o[1], o[2], o[3]
    end
    gui:Destroy()
end

print("[LARPGRAM] shqscirpt UI loaded")
