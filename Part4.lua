-- ==================== PART 4/4 - World Tab, Misc Tab & Initialization ====================

    -- ==================== WORLD TAB ====================
    local WorldTab = Window:CreateTab("World", "rbxassetid://4483345998")

    WorldTab:CreateSlider({
        Name = "Custom Time",
        Range = {0, 24},
        Increment = 0.5,
        CurrentValue = 14,
        Flag = "CustomTime",
        Callback = function(value)
            Lighting.ClockTime = value
        end
    })

    WorldTab:CreateColorPicker({
        Name = "Ambient Color",
        CurrentColor = Lighting.Ambient,
        Flag = "Ambient",
        Callback = function(color)
            Lighting.Ambient = color
        end
    })

    WorldTab:CreateButton({
        Name = "Reset World Settings",
        Callback = function()
            Lighting.Brightness = 1
            Lighting.ClockTime = 14
            Lighting.FogEnd = 1000
            Lighting.Ambient = Color3.new(0, 0, 0)
            Workspace.Gravity = 196.2
            Notify("World", "Settings reset", 3)
        end
    })

    -- ==================== MISC TAB ====================
    local MiscTab = Window:CreateTab("Misc", "rbxassetid://4483345998")

    MiscTab:CreateToggle({
        Name = "Anti-AFK",
        CurrentValue = false,
        Flag = "AntiAFK",
        Callback = function(value)
            Config.AntiAFK = value
            Notify("Anti-AFK", value and "Enabled" or "Disabled", 3)
            
            if value then
                local VirtualUserService = game:GetService("VirtualUser")
                local afkConnection
                afkConnection = LocalPlayer.Idled:Connect(function()
                    if Config.AntiAFK then
                        VirtualUserService:CaptureController()
                        VirtualUserService:ClickButton2(Vector2.new())
                    end
                end)
                Connections["AntiAFK"] = afkConnection
            else
                if Connections["AntiAFK"] then
                    pcall(function() Connections["AntiAFK"]:Disconnect() end)
                end
            end
        end
    })

    MiscTab:CreateButton({
        Name = "Rejoin Server",
        Callback = function()
            Notify("Rejoin", "Rejoining...", 3)
            TeleportService:Teleport(game.PlaceId, LocalPlayer)
        end
    })

    MiscTab:CreateButton({
        Name = "Server Hop",
        Callback = function()
            Notify("Server Hop", "Finding new server...", 3)
            local HttpService = game:GetService("HttpService")
            local servers = {}
            local req = request or syn.request or http_request
            
            if req then
                local res = req({
                    Url = string.format("https://games.roblox.com/v1/games/%d/servers/Public?sortOrder=Asc&limit=100", game.PlaceId),
                    Method = "GET"
                })
                
                if res and res.Body then
                    local success, data = pcall(function()
                        return HttpService:JSONDecode(res.Body)
                    end)
                    
                    if success and data and data.data then
                        for _, server in ipairs(data.data) do
                            if server.id ~= game.JobId and server.playing < server.maxPlayers then
                                table.insert(servers, server.id)
                            end
                        end
                    end
                end
                
                if #servers > 0 then
                    TeleportService:TeleportToPlaceInstance(game.PlaceId, servers[math.random(1, #servers)], LocalPlayer)
                else
                    Notify("Error", "No servers found", 3)
                end
            else
                Notify("Error", "HTTP requests not supported", 3)
            end
        end
    })

    MiscTab:CreateButton({
        Name = "Unload GUI",
        Callback = function()
            Cleanup()
            Notify("Menu", "Unloaded successfully!", 3)
        end
    })

    MiscTab:CreateLabel("Universal Menu v2.1 - Fixed Version")
    MiscTab:CreateLabel("Features: Exunys Aimbot, Auto Clicker, Player Mods")
end

-- Initialize
local function Initialize()
    CreateToggleButton()
    CreateMenu()
    Notify("Menu Loaded", "Universal Mod Menu v2.1 ready!", 5)
end

local initSuccess, initError = pcall(Initialize)
if not initSuccess then
    Notify("Initialization Error", tostring(initError), 10)
    warn("Menu Initialization Error:", initError)
end

-- Cleanup on game close
game:BindToClose(function()
    Cleanup()
end)

-- END OF PART 4/4 - SCRIPT COMPLETE
