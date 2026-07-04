-- Ryzen Stealth Fly + Noclip (Mobile/PC) – полностью рабочий, компактный
local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")
local runService = game:GetService("RunService")

local flying = false
local noclipEnabled = false
local flySpeed = 25
local bodyVel, bodyGyro = nil, nil
local moveDir = {forward=false, back=false, left=false, right=false, up=false, down=false}

-- Функция применения ноклипа
local function applyNoclip(state)
    local char = player.Character
    if not char then return end
    for _, part in ipairs(char:GetDescendants()) do
        if part:IsA("BasePart") then
            part.CanCollide = not state
        end
    end
end

-- Создание GUI (компактное)
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "StealthMenu"
screenGui.ResetOnSpawn = false
screenGui.Parent = player.PlayerGui

local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 150, 0, 200) -- уменьшено
mainFrame.Position = UDim2.new(0.5, -75, 0.5, -100)
mainFrame.BackgroundColor3 = Color3.fromRGB(30,30,30)
mainFrame.BackgroundTransparency = 0
mainFrame.BorderSizePixel = 0
mainFrame.Parent = screenGui

-- Заголовок (перетаскивание + сворачивание)
local titleBar = Instance.new("Frame")
titleBar.Size = UDim2.new(1,0,0,25)
titleBar.BackgroundColor3 = Color3.fromRGB(50,50,50)
titleBar.Parent = mainFrame

local titleLabel = Instance.new("TextLabel")
titleLabel.Size = UDim2.new(1,-30,1,0)
titleLabel.Position = UDim2.new(0,5,0,0)
titleLabel.BackgroundTransparency = 1
titleLabel.Text = "Stlth"
titleLabel.TextColor3 = Color3.fromRGB(255,255,255)
titleLabel.TextScaled = true
titleLabel.Font = Enum.Font.GothamBold
titleLabel.TextXAlignment = Enum.TextXAlignment.Left
titleLabel.Parent = titleBar

local collapseBtn = Instance.new("TextButton")
collapseBtn.Size = UDim2.new(0,18,1,0)
collapseBtn.Position = UDim2.new(1,-23,0,0)
collapseBtn.BackgroundTransparency = 1
collapseBtn.Text = "−"
collapseBtn.TextColor3 = Color3.fromRGB(255,255,255)
collapseBtn.TextScaled = true
collapseBtn.Font = Enum.Font.GothamBold
collapseBtn.Parent = titleBar

local closeBtn = Instance.new("TextButton")
closeBtn.Size = UDim2.new(0,18,1,0)
closeBtn.Position = UDim2.new(1,-0,0,0)
closeBtn.BackgroundTransparency = 1
closeBtn.Text = "X"
closeBtn.TextColor3 = Color3.fromRGB(255,100,100)
closeBtn.TextScaled = true
closeBtn.Font = Enum.Font.GothamBold
closeBtn.Parent = titleBar

-- Контент
local content = Instance.new("Frame")
content.Size = UDim2.new(1,-10,1,-30)
content.Position = UDim2.new(0,5,0,30)
content.BackgroundTransparency = 1
content.Parent = mainFrame

-- Кнопки Fly и Noclip (рядом)
local flyBtn = Instance.new("TextButton")
flyBtn.Size = UDim2.new(0,60,0,25)
flyBtn.Position = UDim2.new(0,0,0,0)
flyBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
flyBtn.Text = "Fly"
flyBtn.TextColor3 = Color3.fromRGB(255,255,255)
flyBtn.TextScaled = true
flyBtn.Font = Enum.Font.GothamBold
flyBtn.Parent = content

local noclipBtn = Instance.new("TextButton")
noclipBtn.Size = UDim2.new(0,60,0,25)
noclipBtn.Position = UDim2.new(1,-60,0,0)
noclipBtn.BackgroundColor3 = Color3.fromRGB(60,60,60)
noclipBtn.Text = "NoClip"
noclipBtn.TextColor3 = Color3.fromRGB(255,255,255)
noclipBtn.TextScaled = true
noclipBtn.Font = Enum.Font.GothamBold
noclipBtn.Parent = content

-- Управление (крестовина) – компактно
local ctrl = Instance.new("Frame")
ctrl.Size = UDim2.new(1,0,0,120)
ctrl.Position = UDim2.new(0,0,0,35)
ctrl.BackgroundTransparency = 1
ctrl.Parent = content

local function makeBtn(text, x, y, w, h)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(0, w or 40, 0, h or 30)
    b.Position = UDim2.new(x,0,y,0)
    b.BackgroundColor3 = Color3.fromRGB(70,70,70)
    b.Text = text
    b.TextColor3 = Color3.fromRGB(255,255,255)
    b.TextScaled = true
    b.Font = Enum.Font.GothamBold
    b.Parent = ctrl
    return b
end

local fwd = makeBtn("▲", 0.35, 0)
local back = makeBtn("▼", 0.35, 0.4)
local left = makeBtn("◄", 0.1, 0.4)
local right = makeBtn("►", 0.6, 0.4)
local up = makeBtn("▲▲", 0.1, 0.7)
local down = makeBtn("▼▼", 0.6, 0.7)

-- Плавающая кнопка для разворачивания
local floatBtn = Instance.new("TextButton")
floatBtn.Size = UDim2.new(0,40,0,40)
floatBtn.Position = UDim2.new(1,-50,1,-50)
floatBtn.BackgroundColor3 = Color3.fromRGB(30,30,30)
floatBtn.Text = "S"
floatBtn.TextColor3 = Color3.fromRGB(255,255,255)
floatBtn.TextScaled = true
floatBtn.Font = Enum.Font.GothamBold
floatBtn.Visible = false
floatBtn.Parent = screenGui

-- Перетаскивание
local dragging, dragOffset = false, Vector2.new()
titleBar.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragOffset = Vector2.new(input.Position.X - mainFrame.AbsolutePosition.X, input.Position.Y - mainFrame.AbsolutePosition.Y)
    end
end)
game:GetService("UserInputService").InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        mainFrame.Position = UDim2.new(0, input.Position.X - dragOffset.X, 0, input.Position.Y - dragOffset.Y)
    end
end)
game:GetService("UserInputService").InputEnded:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch) then
        dragging = false
    end
end)

-- Сворачивание
local collapsed = false
local function toggleCollapse()
    collapsed = not collapsed
    mainFrame.Visible = not collapsed
    floatBtn.Visible = collapsed
end
collapseBtn.MouseButton1Click:Connect(toggleCollapse)
collapseBtn.TouchTap:Connect(toggleCollapse)
floatBtn.MouseButton1Click:Connect(toggleCollapse)
floatBtn.TouchTap:Connect(toggleCollapse)
closeBtn.MouseButton1Click:Connect(function() screenGui:Destroy() end)
closeBtn.TouchTap:Connect(function() screenGui:Destroy() end)

-- Логика полёта (BodyVelocity с маскировкой)
local function toggleFly()
    flying = not flying
    flyBtn.BackgroundColor3 = flying and Color3.fromRGB(0,200,0) or Color3.fromRGB(60,60,60)
    flyBtn.Text = flying and "Fly" or "Fly" -- можно "ON" но оставляем коротко

    if flying then
        humanoid.PlatformStand = true
        -- Создаём BodyVelocity
        bodyVel = Instance.new("BodyVelocity")
        bodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
        bodyVel.Velocity = Vector3.new()
        bodyVel.Parent = rootPart

        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(1e5, 1e5, 1e5)
        bodyGyro.CFrame = rootPart.CFrame
        bodyGyro.Parent = rootPart

        -- Запускаем цикл обновления скорости
        runService.RenderStepped:Connect(function()
            if not flying then return end
            local cam = workspace.CurrentCamera
            if not cam then return end
            local forward = (cam.CFrame.LookVector * Vector3.new(1,0,1)).Unit
            local right = (cam.CFrame.RightVector * Vector3.new(1,0,1)).Unit
            local up = Vector3.new(0,1,0)

            local mv = Vector3.new()
            if moveDir.forward then mv = mv + forward end
            if moveDir.back    then mv = mv - forward end
            if moveDir.left    then mv = mv - right end
            if moveDir.right   then mv = mv + right end
            if moveDir.up      then mv = mv + up end
            if moveDir.down    then mv = mv - up end

            if mv.Magnitude > 0 then
                mv = mv.Unit * flySpeed
                -- добавляем шум для маскировки
                local noise = Vector3.new(math.random(-10,10)*0.02, math.random(-10,10)*0.02, math.random(-10,10)*0.02)
                bodyVel.Velocity = mv + noise
                bodyGyro.CFrame = cam.CFrame
            else
                bodyVel.Velocity = Vector3.new()
            end
        end)
    else
        humanoid.PlatformStand = false
        if bodyVel then bodyVel:Destroy(); bodyVel = nil end
        if bodyGyro then bodyGyro:Destroy(); bodyGyro = nil end
    end
end
flyBtn.MouseButton1Click:Connect(toggleFly)
flyBtn.TouchTap:Connect(toggleFly)

-- Логика ноклипа
local function toggleNoclip()
    noclipEnabled = not noclipEnabled
    noclipBtn.BackgroundColor3 = noclipEnabled and Color3.fromRGB(0,200,0) or Color3.fromRGB(60,60,60)
    noclipBtn.Text = noclipEnabled and "NC" or "NoClip" -- коротко
    applyNoclip(noclipEnabled)
end
noclipBtn.MouseButton1Click:Connect(toggleNoclip)
noclipBtn.TouchTap:Connect(toggleNoclip)

-- Привязка кнопок управления
local function bind(btn, key)
    btn.MouseButton1Down:Connect(function() moveDir[key]=true end)
    btn.MouseButton1Up:Connect(function() moveDir[key]=false end)
    btn.TouchBegan:Connect(function() moveDir[key]=true end)
    btn.TouchEnded:Connect(function() moveDir[key]=false end)
end
bind(fwd, "forward")
bind(back, "back")
bind(left, "left")
bind(right, "right")
bind(up, "up")
bind(down, "down")

-- Обработка респавна (переприменяем ноклип, восстанавливаем полёт)
player.CharacterAdded:Connect(function(newChar)
    character = newChar
    rootPart = character:WaitForChild("HumanoidRootPart")
    humanoid = character:WaitForChild("Humanoid")
    if noclipEnabled then
        applyNoclip(true)
    end
    if flying then
        -- пересоздаём BodyVelocity и BodyGyro
        humanoid.PlatformStand = true
        if bodyVel then bodyVel:Destroy() end
        if bodyGyro then bodyGyro:Destroy() end
        bodyVel = Instance.new("BodyVelocity")
        bodyVel.MaxForce = Vector3.new(1e5,1e5,1e5)
        bodyVel.Velocity = Vector3.new()
        bodyVel.Parent = rootPart
        bodyGyro = Instance.new("BodyGyro")
        bodyGyro.MaxTorque = Vector3.new(1e5,1e5,1e5)
        bodyGyro.CFrame = rootPart.CFrame
        bodyGyro.Parent = rootPart
    end
end)

print("Stealth Menu загружена. Управление: стрелки – движение, ▲▲ – вверх, ▼▼ – вниз.")
