-- LARPGRAM Auto Tap (под GUI-интерфейс игры)
local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")
local GuiService = game:GetService("GuiService")
local VIM = game:GetService("VirtualInputManager")
local VirtualUser = game:GetService("VirtualUser")

local player = Players.LocalPlayer
local pg = player:WaitForChild("PlayerGui")

if _G.larpgramCleanup then pcall(_G.larpgramCleanup) end

local running = true
local conns = {}
local State = {Tap = false, AutoOpen = true, AntiAFK = true, Touch = false, Hold = true, Games = false, Delay = 0.4}

-- ===== поиск элементов игры =====
local function find(path)
    local obj = pg:FindFirstChild("LARPGRAM")
    for name in path:gmatch("[^%.]+") do
        if not obj then return nil end
        obj = obj:FindFirstChild(name)
    end
    return obj
end

local function visible(obj)
    while obj and obj ~= pg do
        if obj:IsA("GuiObject") and not obj.Visible then return false end
        if obj:IsA("ScreenGui") and not obj.Enabled then return false end
        obj = obj.Parent
    end
    return true
end

local function press(btn)
    if not State.Touch and firesignal then
        firesignal(btn.Activated)
        return
    end
    local pos = btn.AbsolutePosition + btn.AbsoluteSize / 2
    local gui = btn:FindFirstAncestorOfClass("ScreenGui")
    if gui and not gui.IgnoreGuiInset then
        pos = pos + GuiService:GetGuiInset()
    end
    VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
    task.wait(0.05)
    VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, false, game, 0)
end

local held -- где сейчас зажато
local heldAt = 0

local function release()
    if held then
        VIM:SendMouseButtonEvent(held.X, held.Y, 0, false, game, 0)
        held = nil
    end
end

local function hold(btn)
    if held and os.clock() - heldAt < 10 then return end
    release() -- раз в 10 с перезажимаем, вдруг удержание слетело
    local pos = btn.AbsolutePosition + btn.AbsoluteSize / 2
    local gui = btn:FindFirstAncestorOfClass("ScreenGui")
    if gui and not gui.IgnoreGuiInset then
        pos = pos + GuiService:GetGuiInset()
    end
    VIM:SendMouseButtonEvent(pos.X, pos.Y, 0, true, game, 0)
    held, heldAt = pos, os.clock()
end

-- мини-игры: случайные нажатия
local gameSteps = 0

local function playRandom()
    local body = find("App.Windows.Window.Body")
    if not body or not visible(body) then return false end
    local board = body:FindFirstChild("Minefield") or body:FindFirstChild("PairBoard")
    if board then
        local tiles = {}
        for _, c in ipairs(board:GetChildren()) do
            if c:IsA("GuiButton") and visible(c) then table.insert(tiles, c) end
        end
        if #tiles == 0 then return false end
        press(tiles[math.random(#tiles)])
        return true, 0.7
    end
    return false
end

local function number(s)
    return tonumber((s:gsub("[^%d,%.]", ""):gsub(",", ".")))
end

-- читает "2 185 из 40 000 · Лимит обновится через 45:51"
local function limitInfo()
    local body = find("App.Windows.Window.Body")
    if not body then return nil end
    for _, d in ipairs(body:GetDescendants()) do
        if d:IsA("TextLabel") and d.Text:find("Лимит обновится", 1, true) then
            local a, b = d.Text:match("^(.-)из(.-)·")
            if a then return number(a), number(b), d.Text end
        end
    end
end

-- ===== меню =====
local ui = Instance.new("ScreenGui")
ui.Name = "LARP_HELPER"
ui.ResetOnSpawn = false
ui.DisplayOrder = 999
ui.Parent = pg

local function make(class, parent, props)
    local o = Instance.new(class)
    for k, v in pairs(props) do o[k] = v end
    o.Parent = parent
    if o:IsA("GuiObject") then
        Instance.new("UICorner", o).CornerRadius = UDim.new(0, 10)
    end
    return o
end

local function button(parent, text, y)
    return make("TextButton", parent, {
        Text = text, Size = UDim2.new(1, -16, 0, 32), Position = UDim2.fromOffset(8, y),
        BackgroundColor3 = Color3.fromRGB(45, 45, 60), TextColor3 = Color3.new(1, 1, 1),
        Font = Enum.Font.GothamBold, TextSize = 13, BorderSizePixel = 0,
    })
end

local open = make("TextButton", ui, {
    Text = "L", Size = UDim2.fromOffset(44, 44), Position = UDim2.new(0, 6, 0.4, 0),
    BackgroundColor3 = Color3.fromRGB(160, 90, 255), TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBlack, TextSize = 20,
})

local win = make("Frame", ui, {
    Size = UDim2.fromOffset(220, 328), Position = UDim2.new(0.5, -110, 0, 8),
    BackgroundColor3 = Color3.fromRGB(20, 20, 28), Visible = false,
    Active = true, BorderSizePixel = 0,
})

open.Activated:Connect(function() win.Visible = not win.Visible end)

local function toggle(label, key, y)
    local b = button(win, "", y)
    local function refresh()
        b.Text = label .. ": " .. (State[key] and "ВКЛ" or "выкл")
        b.BackgroundColor3 = State[key] and Color3.fromRGB(120, 70, 210) or Color3.fromRGB(45, 45, 60)
    end
    b.Activated:Connect(function()
        State[key] = not State[key]
        refresh()
    end)
    refresh()
end

toggle("Авто-тап", "Tap", 8)
toggle("Открывать «Заработок»", "AutoOpen", 46)
toggle("Нажатие касанием", "Touch", 84)
toggle("Анти-AFK", "AntiAFK", 122)
toggle("Зажимать подарок", "Hold", 160)
toggle("Мини-игры рандом", "Games", 198)

local speed = button(win, "Пауза: 0.4 с", 236)
local delays, index = {0.4, 0.6, 1, 0.2}, 1
speed.Activated:Connect(function()
    index = index % #delays + 1
    State.Delay = delays[index]
    speed.Text = "Пауза: " .. State.Delay .. " с"
end)

local status = make("TextLabel", win, {
    Size = UDim2.new(1, -16, 0, 50), Position = UDim2.fromOffset(8, 272),
    BackgroundTransparency = 1, TextColor3 = Color3.fromRGB(170, 170, 190),
    Font = Enum.Font.Gotham, TextSize = 12, TextWrapped = true, Text = "Готов",
})

-- ===== цикл =====
task.spawn(function()
    while running do
        local wait = State.Delay
        local holding = false
        if State.Tap or State.Games then
            local ok, err = pcall(function()
                if State.Games then
                    local played, pause = playRandom()
                    if played then
                        gameSteps = gameSteps + 1
                        status.Text = "Мини-игра: ход " .. gameSteps
                        wait = pause
                        if gameSteps >= 40 then -- выходим и выбираем заново
                            local close = find("App.Windows.Window.Header.CloseSheet")
                            if close then press(close) end
                            gameSteps, wait = 0, 1.5
                        end
                        return
                    end
                    gameSteps = 0
                    if find("App.Windows.Window.Body.Fly") then -- полёт не играем
                        local close = find("App.Windows.Window.Header.CloseSheet")
                        if close then press(close) end
                        wait = 1.5
                        return
                    end
                    local games = find("App.Windows.Window.Footer.Games")
                    if games and visible(games) then
                        local names = {"FindPairs", "Mines"}
                        local choice = games:FindFirstChild(names[math.random(#names)])
                        if choice then press(choice) end
                        wait = 1.5
                        return
                    end
                end

                local target = find("App.Windows.Window.Body.Frame.Frame.TapTarget")
                if State.Tap and target and visible(target) then
                    local used, max = limitInfo()
                    if used and max and used >= max then
                        status.Text = "Лимит исчерпан, жду обновления"
                        wait = 5
                        return
                    end
                    if State.Hold then
                        hold(target)
                        holding = true
                        wait = 0.5
                    else
                        press(target)
                    end
                    status.Text = used and ("Тапаю: " .. used .. " / " .. max) or "Тапаю"
                elseif State.AutoOpen then
                    local nav = find("App.Rail.Nav_earn")
                    if nav then
                        press(nav)
                        status.Text = "Открываю «Заработок»"
                        wait = 1.5
                    else
                        status.Text = "Интерфейс игры не найден"
                    end
                else
                    status.Text = "Открой окно «Заработок»"
                end
            end)
            if not ok then status.Text = "Ошибка: " .. tostring(err) end
        end
        if not holding then release() end
        task.wait(wait)
    end
end)

table.insert(conns, player.Idled:Connect(function()
    if State.AntiAFK then
        VirtualUser:CaptureController()
        VirtualUser:ClickButton2(Vector2.new(0, 0))
    end
end))

_G.larpgramCleanup = function()
    running = false
    release()
    for _, c in ipairs(conns) do c:Disconnect() end
    ui:Destroy()
end
