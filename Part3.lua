-- ==================== PART 3/4 - Visuals & Player Tabs ====================

    -- ==================== VISUALS TAB ====================
    local VisualsTab = Window:CreateTab("Visuals", "rbxassetid://4483345998")

    VisualsTab:CreateToggle({
        Name = "Fullbright",
        CurrentValue = false,
        Flag = "Fullbright",
        Callback = function(value)
            Lighting.Brightness = value and 2 or 1
            Lighting.GlobalShadows = not value
            Lighting.FogEnd = value and 100000 or 1000
            Notify("Fullbright", value and "Enabled" or "Disabled", 3)
        end
    })

    VisualsTab:CreateToggle({
        Name = "Night Mode",
        CurrentValue = false,
        Flag = "NightMode",
        Callback = function(value)
            Lighting.ClockTime = value and 0 or 14
            Notify("Night Mode", value and "Enabled" or "Disabled", 3)
        end
    })

    VisualsTab:CreateToggle({
        Name = "No Fog",
        CurrentValue = false,
        Flag = "NoFog",
        Callback = function(value)
            Lighting.FogEnd = value and 100000 or 1000
            Notify("No Fog", value and "Enabled" or "Disabled", 3)
        end
    })

    -- ==================== PLAYER TAB ====================
    local PlayerTab = Window:CreateTab("Player", "rbxassetid://4483345998")

    PlayerTab:CreateSlider({
        Name = "Walkspeed",
        Range = {16, 200},
        Increment = 1,
        CurrentValue = 16,
        Flag = "Walkspeed",
        Callback = function(value)
            if LocalPlayer.Character then
                local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum.WalkSpeed = value end
            end
        end
    })

    PlayerTab:CreateSlider({
        Name = "Jump Power",
        Range = {50, 200},
        Increment = 1,
        CurrentValue = 50,
        Flag = "JumpPower",
        Callback = function(value)
            if LocalPlayer.Character then
                local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
                if hum then hum.JumpPower = value end
            end
        end
    })

    PlayerTab:CreateSlider({
        Name = "Gravity",
        Range = {0, 200},
        Increment = 1,
        CurrentValue = 196.2,
        Flag = "Gravity",
        Callback = function(value)
            Workspace.Gravity = value
        end
    })

    PlayerTab:CreateSlider({
        Name = "FOV Changer",
        Range = {70, 120},
        Increment = 1,
        CurrentValue = 70,
        Flag = "FOV",
        Callback = function(value)
            Camera.FieldOfView = value
        end
    })

    -- Fly System
    Config.Fly = false
    Config.FlySpeed = 10
    local flyConnection

    PlayerTab:CreateToggle({
        Name = "Fly Mode",
        CurrentValue = false,
        Flag = "Fly",
        Callback = function(value)
            Config.Fly = value
            Notify("Fly", value and "Enabled" or "Disabled", 3)
            
            if value then
                local char = LocalPlayer.Character
                if not char then return end
                local hrp = char:FindFirstChild("HumanoidRootPart")
                if not hrp then return end
                
                flyConnection = RunService.RenderStepped:Connect(function()
                    if not Config.Fly then return end
                    local camCF = Camera.CFrame
                    local moveDir = Vector3.new(0, 0, 0)
                    
                    if UserInputService:IsKeyDown(Enum.KeyCode.W) then
                        moveDir = moveDir + camCF.LookVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.S) then
                        moveDir = moveDir - camCF.LookVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.A) then
                        moveDir = moveDir - camCF.RightVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.D) then
                        moveDir = moveDir + camCF.RightVector
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
                        moveDir = moveDir + Vector3.new(0, 1, 0)
                    end
                    if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
                        moveDir = moveDir - Vector3.new(0, 1, 0)
                    end
                    
                    if moveDir.Magnitude > 0 then
                        hrp.Velocity = moveDir.Unit * Config.FlySpeed
                    else
                        hrp.Velocity = Vector3.new(0, 0, 0)
                    end
                end)
            else
                if flyConnection then
                    flyConnection:Disconnect()
                    flyConnection = nil
                end
            end
        end
    })

    PlayerTab:CreateSlider({
        Name = "Fly Speed",
        Range = {1, 100},
        Increment = 1,
        CurrentValue = 10,
        Flag = "FlySpeed",
        Callback = function(value)
            Config.FlySpeed = value
        end
    })

    -- Noclip
    Config.Noclip = false
    local noclipConnection

    PlayerTab:CreateToggle({
        Name = "Noclip",
        CurrentValue = false,
        Flag = "Noclip",
        Callback = function(value)
            Config.Noclip = value
            Notify("Noclip", value and "Enabled" or "Disabled", 3)
            
            if value then
                noclipConnection = RunService.Stepped:Connect(function()
                    if not Config.Noclip then return end
                    if LocalPlayer.Character then
                        for _, part in ipairs(LocalPlayer.Character:GetDescendants()) do
                            if part:IsA("BasePart") then
                                part.CanCollide = false
                            end
                        end
                    end
                end)
            else
                if noclipConnection then
                    noclipConnection:Disconnect()
                    noclipConnection = nil
                end
            end
        end
    })

    -- Infinite Jump
    Config.InfiniteJump = false
    PlayerTab:CreateToggle({
        Name = "Infinite Jump",
        CurrentValue = false,
        Flag = "InfiniteJump",
        Callback = function(value)
            Config.InfiniteJump = value
            Notify("Infinite Jump", value and "Enabled" or "Disabled", 3)
        end
    })

    UserInputService.JumpRequest:Connect(function()
        if Config.InfiniteJump and LocalPlayer.Character then
            local hum = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
            if hum then
                hum:ChangeState(Enum.HumanoidStateType.Jumping)
            end
        end
    end)

    -- Player List Dropdown (Auto-updating)
    local playerList = {}
    local selectedPlayer = ""

    local function updatePlayerList()
        playerList = {}
        for _, player in ipairs(Players:GetPlayers()) do
            if player ~= LocalPlayer then
                table.insert(playerList, player.Name)
            end
        end
        return playerList
    end

    local playerDropdown = PlayerTab:CreateDropdown({
        Name = "Select Player",
        Options = updatePlayerList(),
        CurrentOption = "",
        Flag = "SelectedPlayer",
        Callback = function(option)
            selectedPlayer = option
        end
    })

    -- Update player list when players join/leave
    Players.PlayerAdded:Connect(function()
        task.wait(0.5)
        playerDropdown:Refresh(updatePlayerList(), true)
    end)
    
    Players.PlayerRemoving:Connect(function()
        task.wait(0.5)
        playerDropdown:Refresh(updatePlayerList(), true)
    end)

    PlayerTab:CreateButton({
        Name = "Teleport to Player",
        Callback = function()
            if selectedPlayer ~= "" then
                local target = Players:FindFirstChild(selectedPlayer)
                if target and target.Character and target.Character:FindFirstChild("HumanoidRootPart") 
                   and LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                    LocalPlayer.Character.HumanoidRootPart.CFrame = target.Character.HumanoidRootPart.CFrame
                    Notify("Teleport", "Teleported to " .. selectedPlayer, 3)
                end
            end
        end
    })

-- END OF PART 3/4
