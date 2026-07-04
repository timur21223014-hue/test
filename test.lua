-- ===================================================
--         ROBLOX MENU SCRIPT (END TO OPEN)
--   Fly | Anti-Aim | Third Person | Silent Aim
-- ===================================================

local player = game.Players.LocalPlayer
local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local rootPart = character:WaitForChild("HumanoidRootPart")

-- ========== ПЕРЕМЕННЫЕ ==========
local flying = false
local flySpeed = 50
local antiAimEnabled = false
local thirdPersonEnabled = false
local silentAimEnabled = false
local aimFOV = 200
local defaultGravity = game.Workspace.Gravity

-- ========== СОЗДАНИЕ GUI ==========
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "UltimateMenu"
screenGui.Parent = player.PlayerGui

-- Основное окно
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 280, 0, 320)
mainFrame.Position = UDim2.new(0.5, -140, 0.5, -160)
mainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
mainFrame.BackgroundTransparency = 0.05
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Color3.fromRGB(0, 200, 255)
mainFrame.Active = true
mainFrame.Draggable = true
mainFrame.Visible = false
mainFrame.Parent = screenGui

-- Заголовок
local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 35)
title.Position = UDim2.new(0, 0, 0, 0)
title.BackgroundColor3 = Color3.fromRGB(0, 150, 255)
title.Text = "🔧 ULTIMATE MENU"
title.TextColor3 = Color3.fromRGB(255, 255, 255)
title.TextScaled = true
title.Font = Enum.Font.GothamBold
title.Parent = mainFrame

-- ========== ФУНКЦИЯ СОЗДАНИЯ КНОПОК ==========
local function createButton(text, yPos, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0.85, 0, 0, 35)
    button.Position = UDim2.new(0.075, 0, 0, yPos)
    button.BackgroundColor3 = Color3.fromRGB(40, 40, 60)
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextScaled = true
    button.Font = Enum.Font.GothamBold
    button.Parent = mainFrame
    
    button.MouseButton1Click:Connect(callback)
    return button
end

local function createSlider(text, yPos, minVal, maxVal, defaultVal, callback)
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0.85, 0, 0, 50)
    frame.Position = UDim2.new(0.075, 0, 0, yPos)
    frame.BackgroundTransparency = 1
    frame.Parent = mainFrame
    
    local label = Instance.new("TextLabel")
    label.Size = UDim2.new(1, 0, 0, 20)
    label.Position = UDim2.new(0, 0, 0, 0)
    label.BackgroundTransparency = 1
    label.Text = text .. " " .. defaultVal
    label.TextColor3 = Color3.fromRGB(200, 200, 200)
    label.TextScaled = true
    label.Font = Enum.Font.Gotham
    label.Parent = frame
    
    local slider = Instance.new("Frame")
    slider.Size = UDim2.new(1, 0, 0, 15)
    slider.Position = UDim2.new(0, 0, 0, 25)
    slider.BackgroundColor3 = Color3.fromRGB(60, 60, 80)
    slider.BorderSizePixel = 0
    slider.Parent = frame
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((defaultVal - minVal) / (maxVal - minVal), 0, 1, 0)
    fill.BackgroundColor3 = Color3.fromRGB(0, 200, 255)
    fill.BorderSizePixel = 0
    fill.Parent = slider
    
    local dragging = false
    local value = defaultVal
    
    local function updateSlider(input)
        local relativeX = math.clamp((input.Position.X - slider.AbsolutePosition.X) / slider.AbsoluteSize.X, 0, 1)
        fill.Size = UDim2.new(relativeX, 0, 1, 0)
        value = minVal + (maxVal - minVal) * relativeX
        label.Text = text .. " " .. math.floor(value)
        callback(math.floor(value))
    end
    
    slider.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            updateSlider(input)
        end
    end)
    
    slider.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)
    
    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            updateSlider(input)
        end
    end)
    
    return frame
end

-- ========== КНОПКИ МЕНЮ ==========
local flyButton = createButton("🌊 FLY: OFF", 50, function()
    flying = not flying
    flyButton.Text = flying and "🌊 FLY: ON" or "🌊 FLY: OFF"
    flyButton.BackgroundColor3 = flying and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(40, 40, 60)
    toggleFly()
end)

local antiAimButton = createButton("🔄 ANTI-AIM: OFF", 95, function()
    antiAimEnabled = not antiAimEnabled
    antiAimButton.Text = antiAimEnabled and "🔄 ANTI-AIM: ON" or "🔄 ANTI-AIM: OFF"
    antiAimButton.BackgroundColor3 = antiAimEnabled and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(40, 40, 60)
    toggleAntiAim()
end)

local thirdPersonButton = createButton("👤 THIRD PERSON: OFF", 140, function()
    thirdPersonEnabled = not thirdPersonEnabled
    thirdPersonButton.Text = thirdPersonEnabled and "👤 THIRD PERSON: ON" or "👤 THIRD PERSON: OFF"
    thirdPersonButton.BackgroundColor3 = thirdPersonEnabled and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(40, 40, 60)
    toggleThirdPerson()
end)

local silentAimButton = createButton("🎯 SILENT AIM: OFF", 185, function()
    silentAimEnabled = not silentAimEnabled
    silentAimButton.Text = silentAimEnabled and "🎯 SILENT AIM: ON" or "🎯 SILENT AIM: OFF"
    silentAimButton.BackgroundColor3 = silentAimEnabled and Color3.fromRGB(0, 200, 100) or Color3.fromRGB(40, 40, 60)
end)

-- Ползунок FOV для Silent Aim
createSlider("🎯 FOV:", 230, 50, 500, 200, function(value)
    aimFOV = value
end)

-- ========== ЛОГИКА FLY ==========
local flyConnections = nil

function toggleFly()
    if not character or not rootPart then return end
    
    if flying then
        local bodyVelocity = Instance.new("BodyVelocity")
        bodyVelocity.Velocity = Vector3.new(0, 0, 0)
        bodyVelocity.MaxForce = Vector3.new(1, 1, 1) * 100000
        bodyVelocity.Parent = rootPart
        
        local bodyGyro = Instance.new("BodyGyro")
        bodyGyro.CFrame = rootPart.CFrame
        bodyGyro.MaxTorque = Vector3.new(1, 1, 1) * 100000
        bodyGyro.Parent = rootPart
        
        game.Workspace.Gravity = 0
        
        local userInput = game:GetService("UserInputService")
        local runService = game:GetService("RunService")
        
        local moveConnection = userInput.InputBegan:Connect(function(input, gameProcessed)
            if gameProcessed or not flying then return end
            
            local vel = Vector3.new(0, 0, 0)
            if input.KeyCode == Enum.KeyCode.W then
                vel = rootPart.CFrame.LookVector * flySpeed
            elseif input.KeyCode == Enum.KeyCode.S then
                vel = -rootPart.CFrame.LookVector * flySpeed
            elseif input.KeyCode == Enum.KeyCode.A then
                vel = -rootPart.CFrame.RightVector * flySpeed
            elseif input.KeyCode == Enum.KeyCode.D then
                vel = rootPart.CFrame.RightVector * flySpeed
            elseif input.KeyCode == Enum.KeyCode.Space then
                vel = Vector3.new(0, flySpeed, 0)
            elseif input.KeyCode == Enum.KeyCode.LeftShift then
                vel = Vector3.new(0, -flySpeed, 0)
            end
            bodyVelocity.Velocity = vel
        end)
        
        local updateConnection = runService.Heartbeat:Connect(function()
            if flying then
                bodyGyro.CFrame = rootPart.CFrame
            end
        end)
        
        flyConnections = {moveConnection, updateConnection, bodyVelocity, bodyGyro}
    else
        game.Workspace.Gravity = defaultGravity
        if flyConnections then
            for _, conn in ipairs(flyConnections) do
                if conn:IsA("RBXScriptConnection") then
                    conn:Disconnect()
                elseif conn:IsA("BasePart") then
                    conn:Destroy()
                end
            end
            flyConnections = nil
        end
    end
end

-- ========== ЛОГИКА ANTI-AIM (Крутилка) ==========
local antiAimConnection = nil

function toggleAntiAim()
    if antiAimEnabled then
        antiAimConnection = game:GetService("RunService").Heartbeat:Connect(function()
            if character and rootPart then
                local currentCFrame = rootPart.CFrame
                local newCFrame = currentCFrame * CFrame.Angles(0, math.rad(1), 0) -- Вращение на 1 градус каждый тик
                rootPart.CFrame = newCFrame
            end
        end)
    else
        if antiAimConnection then
            antiAimConnection:Disconnect()
            antiAimConnection = nil
        end
    end
end

-- ========== ЛОГИКА THIRD PERSON ==========
function toggleThirdPerson()
    local camera = game.Workspace.CurrentCamera
    if thirdPersonEnabled then
        camera.CameraType = Enum.CameraType.Scriptable
        game:GetService("RunService").Heartbeat:Connect(function()
            if character and rootPart and thirdPersonEnabled then
                local offset = Vector3.new(0, 5, 15)
                local targetPos = rootPart.Position + offset
                camera.CFrame = CFrame.new(targetPos, rootPart.Position)
            end
        end)
    else
        camera.CameraType = Enum.CameraType.Custom
    end
end

-- ========== ЛОГИКА SILENT AIM (Headshot) ==========
local function getClosestPlayer()
    local closestPlayer = nil
    local shortestDistance = aimFOV
    
    for _, otherPlayer in ipairs(game.Players:GetPlayers()) do
        if otherPlayer ~= player and otherPlayer.Character and otherPlayer.Character:FindFirstChild("HumanoidRootPart") then
            local otherRoot = otherPlayer.Character.HumanoidRootPart
            local screenPos, onScreen = game.Workspace.CurrentCamera:WorldToViewportPoint(otherRoot.Position)
            
            if onScreen then
                local distance = (Vector2.new(screenPos.X, screenPos.Y) - Vector2.new(game.Workspace.CurrentCamera.ViewportSize.X/2, game.Workspace.CurrentCamera.ViewportSize.Y/2)).Magnitude
                
                if distance < shortestDistance then
                    shortestDistance = distance
                    closestPlayer = otherPlayer
                end
            end
        end
    end
    
    return closestPlayer
end

-- Перехват выстрелов
local oldShoot
local tool = character:FindFirstChildOfClass("Tool")

local function hookTool(newTool)
    if newTool and newTool:IsA("Tool") then
        tool = newTool
        local oldFire = tool.FindFirstChild("RemoteEvent") and tool:FindFirstChild("RemoteEvent").FireServer
        
        if oldFire then
            tool:FindFirstChild("RemoteEvent").FireServer = function(self, ...)
                if silentAimEnabled then
                    local target = getClosestPlayer()
                    if target and target.Character and target.Character:FindFirstChild("Head") then
                        local args = {...}
                        if args[1] and type(args[1]) == "Vector3" then
                            args[1] = target.Character.Head.Position
                        end
                        return oldFire(self, unpack(args))
                    end
                end
                return oldFire(self, ...)
            end
        end
    end
end

player.CharacterAdded:Connect(function(newChar)
    character = newChar
    humanoid = character:WaitForChild("Humanoid")
    rootPart = character:WaitForChild("HumanoidRootPart")
    
    if flying then
        toggleFly()
        flying = true
        toggleFly()
    end
    
    -- Перехватываем инструменты
    character.ChildAdded:Connect(function(child)
        if child:IsA("Tool") then
            hookTool(child)
        end
    end)
end)

-- ========== ОТКРЫТИЕ МЕНЮ ПО END ==========
game:GetService("UserInputService").InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.End then
        mainFrame.Visible = not mainFrame.Visible
    end
end)

-- ========== ИНИЦИАЛИЗАЦИЯ ==========
print("✅ Меню загружено! Нажмите END для открытия.")
print("📌 Функции: Fly | Anti-Aim | Third Person | Silent Aim")
