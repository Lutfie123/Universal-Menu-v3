-- ==================== PART 2/4 - Toggle Button & Combat Tab ====================

-- Create draggable toggle button
local function CreateToggleButton()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "MenuToggleButton"
    screenGui.Parent = CoreGui
    screenGui.ResetOnSpawn = false

    local button = Instance.new("TextButton")
    button.Name = "ToggleButton"
    button.Size = UDim2.new(0, 60, 0, 60)
    button.Position = UDim2.new(0, 10, 0, 10)
    button.BackgroundColor3 = Color3.fromRGB(255, 50, 50)
    button.BackgroundTransparency = 0.2
    button.BorderSizePixel = 0
    button.Text = "Menu"
    button.TextColor3 = Color3.new(1, 1, 1)
    button.TextScaled = true
    button.Font = Enum.Font.GothamBold
    button.Parent = screenGui
    button.Active = true
    button.Draggable = true

    button.MouseButton1Click:Connect(function()
        MenuOpen = not MenuOpen
        if MenuOpen then
            Rayfield:Notify({Title = "Menu", Content = "Press the keybind or use the UI to navigate", Duration = 3})
        end
    end)

    ToggleButton = button
end

-- Create all menu tabs and elements
local function CreateMenu()
    if not Window then return end

    -- Helper function for key conversion
    local function StringToKey(keyStr)
        local keyMap = {
            MouseButton2 = Enum.UserInputType.MouseButton2,
            Q = Enum.KeyCode.Q,
            E = Enum.KeyCode.E,
            F = Enum.KeyCode.F,
            LeftControl = Enum.KeyCode.LeftControl,
            RightControl = Enum.KeyCode.RightControl,
            LeftShift = Enum.KeyCode.LeftShift,
            Space = Enum.KeyCode.Space
        }
        return keyMap[keyStr] or Enum.UserInputType.MouseButton2
    end

    -- ==================== COMBAT TAB ====================
    local CombatTab = Window:CreateTab("Combat", "rbxassetid://4483345998")
    
    -- Aimbot Section
    CombatTab:CreateToggle({
        Name = "Enable Aimbot",
        CurrentValue = AimbotEnv and AimbotEnv.Settings.Enabled or false,
        Flag = "AimbotToggle",
        Callback = function(value)
            if AimbotEnv then
                AimbotEnv.Settings.Enabled = value
                Notify("Aimbot", value and "Enabled" or "Disabled", 3)
            end
        end
    })

    CombatTab:CreateDropdown({
        Name = "Body Part",
        Options = {"Head", "Torso", "HumanoidRootPart", "LeftLeg", "RightLeg"},
        CurrentOption = AimbotEnv and AimbotEnv.Settings.LockPart or "Head",
        Flag = "AimbotBodyPart",
        Callback = function(option)
            if AimbotEnv then AimbotEnv.Settings.LockPart = option end
        end
    })

    CombatTab:CreateDropdown({
        Name = "Aim Mode",
        Options = {"Hold", "Toggle"},
        CurrentOption = (AimbotEnv and AimbotEnv.Settings.Toggle) and "Toggle" or "Hold",
        Flag = "AimbotMode",
        Callback = function(option)
            if AimbotEnv then AimbotEnv.Settings.Toggle = (option == "Toggle") end
        end
    })

    CombatTab:CreateDropdown({
        Name = "Aim Type",
        Options = {"Camera", "Mouse"},
        CurrentOption = (AimbotEnv and AimbotEnv.Settings.LockMode == 1) and "Camera" or "Mouse",
        Flag = "AimbotType",
        Callback = function(option)
            if AimbotEnv then AimbotEnv.Settings.LockMode = (option == "Camera") and 1 or 2 end
        end
    })

    CombatTab:CreateDropdown({
        Name = "Keybind",
        Options = {"MouseButton2", "Q", "E", "F", "LeftControl", "LeftShift", "Space"},
        CurrentOption = "MouseButton2",
        Flag = "AimbotKey",
        Callback = function(option)
            if AimbotEnv then AimbotEnv.Settings.TriggerKey = StringToKey(option) end
        end
    })

    CombatTab:CreateSlider({
        Name = "Smoothness (seconds)",
        Range = {0, 1},
        Increment = 0.01,
        CurrentValue = AimbotEnv and AimbotEnv.Settings.Sensitivity or 0,
        Flag = "AimbotSmooth",
        Callback = function(value)
            if AimbotEnv then AimbotEnv.Settings.Sensitivity = value end
        end
    })

    CombatTab:CreateSlider({
        Name = "FOV Radius",
        Range = {10, 500},
        Increment = 5,
        CurrentValue = AimbotEnv and AimbotEnv.FOVSettings.Radius or 90,
        Flag = "AimbotFOV",
        Callback = function(value)
            if AimbotEnv then AimbotEnv.FOVSettings.Radius = value end
        end
    })

    CombatTab:CreateToggle({
        Name = "Show FOV Circle",
        CurrentValue = AimbotEnv and AimbotEnv.FOVSettings.Visible or true,
        Flag = "FOVCircle",
        Callback = function(value)
            if AimbotEnv then 
                AimbotEnv.FOVSettings.Visible = value 
                AimbotEnv.FOVSettings.Enabled = value
            end
            Notify("FOV Circle", value and "Visible" or "Hidden", 3)
        end
    })

    CombatTab:CreateColorPicker({
        Name = "FOV Circle Color",
        CurrentColor = AimbotEnv and AimbotEnv.FOVSettings.Color or Color3.fromRGB(255, 255, 255),
        Flag = "FOVColor",
        Callback = function(color)
            if AimbotEnv then AimbotEnv.FOVSettings.Color = color end
        end
    })

    CombatTab:CreateToggle({
        Name = "Team Check",
        CurrentValue = AimbotEnv and AimbotEnv.Settings.TeamCheck or false,
        Flag = "AimbotTeamCheck",
        Callback = function(value)
            if AimbotEnv then AimbotEnv.Settings.TeamCheck = value end
            Notify("Team Check", value and "Enabled - Ignores teammates" or "Disabled", 3)
        end
    })

    CombatTab:CreateToggle({
        Name = "Wall Check",
        CurrentValue = AimbotEnv and AimbotEnv.Settings.WallCheck or false,
        Flag = "AimbotWallCheck",
        Callback = function(value)
            if AimbotEnv then AimbotEnv.Settings.WallCheck = value end
            Notify("Wall Check", value and "Enabled - Only visible targets" or "Disabled", 3)
        end
    })

    CombatTab:CreateToggle({
        Name = "Alive Check",
        CurrentValue = AimbotEnv and AimbotEnv.Settings.AliveCheck or true,
        Flag = "AimbotAliveCheck",
        Callback = function(value)
            if AimbotEnv then AimbotEnv.Settings.AliveCheck = value end
        end
    })

    -- Auto Clicker Section
    CombatTab:CreateSection("Auto Clicker")
    
    Config.AutoClickerEnabled = false
    Config.AutoClickerCPS = 10

    local function fireClick()
        if NetworkModule and type(NetworkModule.FireServer) == "function" then
            pcall(function() NetworkModule:FireServer("Tap", true) end)
        else
            pcall(function()
                local remote = ReplicatedStorage:FindFirstChild("Tap", true)
                if remote and remote:IsA("RemoteEvent") then
                    remote:FireServer(true)
                end
            end)
        end
    end

    local function startAutoClicker()
        if Connections["AutoClicker"] then
            pcall(function() task.cancel(Connections["AutoClicker"]) end)
        end
        
        local thread = task.spawn(function()
            while Config.AutoClickerEnabled do
                fireClick()
                task.wait(1 / Config.AutoClickerCPS)
            end
        end)
        Connections["AutoClicker"] = thread
    end

    CombatTab:CreateToggle({
        Name = "Enable Auto Clicker",
        CurrentValue = false,
        Flag = "AutoClickerToggle",
        Callback = function(value)
            Config.AutoClickerEnabled = value
            Notify("Auto Clicker", value and "Enabled" or "Disabled", 3)
            if value then
                if not NetworkModule then
                    Notify("Warning", "Network module not found, may not work in this game", 5)
                end
                startAutoClicker()
            else
                if Connections["AutoClicker"] then
                    pcall(function() task.cancel(Connections["AutoClicker"]) end)
                end
            end
        end
    })

    CombatTab:CreateSlider({
        Name = "Clicks Per Second",
        Range = {1, 100},
        Increment = 1,
        CurrentValue = 10,
        Flag = "AutoClickerCPS",
        Callback = function(value)
            Config.AutoClickerCPS = value
        end
    })

-- END OF PART 2/4
