--[[
 Universal Mod Menu v2.1 - FIXED VERSION
 Part 1 of 4: Services, Variables, and Aimbot Module
]]

-- Services
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Lighting = game:GetService("Lighting")
local Workspace = game:GetService("Workspace")
local CoreGui = game:GetService("CoreGui")
local StarterGui = game:GetService("StarterGui")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")

-- Variables
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()
local Camera = Workspace.CurrentCamera
local Rayfield = nil
local Window = nil
local ToggleButton = nil
local MenuOpen = false
local Connections = {}
local Config = {}

-- Auto Clicker specific variables
local NetworkModule = nil
pcall(function()
    local modulesFolder = ReplicatedStorage:WaitForChild("Modules", 5)
    if modulesFolder then
        local network = modulesFolder:FindFirstChild("Network")
        if network then
            NetworkModule = require(network)
        end
    end
end)

-- Utility functions
local function Cleanup()
    for _, conn in pairs(Connections) do
        pcall(function() 
            if typeof(conn) == "RBXScriptConnection" then
                conn:Disconnect()
            elseif type(conn) == "thread" then
                task.cancel(conn)
            end
        end)
    end
    Connections = {}
    if ToggleButton then 
        pcall(function() ToggleButton:Destroy() end)
    end
    if Window then 
        pcall(function() Window:Destroy() end)
    end
    if Rayfield then 
        pcall(function() Rayfield:Destroy() end)
    end
    if getgenv().ExunysDeveloperAimbot then
        pcall(function() getgenv().ExunysDeveloperAimbot:Exit() end)
    end
end

local function Notify(title, text, duration)
    duration = duration or 5
    if Rayfield and Rayfield.Notify then
        pcall(function()
            Rayfield:Notify({Title = title, Content = text, Duration = duration})
        end)
    else
        pcall(function()
            StarterGui:SetCore("SendNotification", {
                Title = title, 
                Text = text, 
                Duration = duration
            })
        end)
    end
end

-- Load Rayfield
local success, RayfieldLib = pcall(function()
    return loadstring(game:HttpGet('https://sirius.menu/rayfield'))()
end)

if not success or not RayfieldLib then
    Notify("Error", "Failed to load Rayfield UI library!", 10)
    return
end

Rayfield = RayfieldLib
Window = Rayfield:CreateWindow({
    Name = "Universal Mod Menu v2.1",
    LoadingTitle = "Loading Universal Menu...",
    LoadingSubtitle = "by Lutfie (Fixed)",
    ConfigurationSaving = {
        Enabled = true,
        FolderName = "UniversalModMenu",
        FileName = "Config_v2"
    },
    Discord = {
        Enabled = false,
        Invite = "",
        RememberJoins = true
    },
    KeySystem = false
})

-- ==================== Exunys Aimbot Module ====================
local aimbotModuleCode = [[
-- Exunys Aimbot Module (Embedded)
local game, workspace = game, workspace
local getrawmetatable, getmetatable, setmetatable, pcall, getgenv, next, tick = 
    getrawmetatable, getmetatable, setmetatable, pcall, getgenv, next, tick
local Vector2new, Vector3zero, CFramenew, Color3fromRGB, Color3fromHSV, Drawingnew, TweenInfonew = 
    Vector2.new, Vector3.zero, CFrame.new, Color3.fromRGB, Color3.fromHSV, Drawing.new, TweenInfo.new
local getupvalue, mousemoverel, tablefind, tableremove, stringlower, stringsub, mathclamp = 
    debug.getupvalue, mousemoverel or (Input and Input.MouseMove), table.find, table.remove, string.lower, string.sub, math.clamp

local GameMetatable = getrawmetatable and getrawmetatable(game) or {
    __index = function(self, Index) return self[Index] end,
    __newindex = function(self, Index, Value) self[Index] = Value end
}

local __index = GameMetatable.__index
local __newindex = GameMetatable.__newindex
local getrenderproperty, setrenderproperty = getrenderproperty or __index, setrenderproperty or __newindex
local GetService = __index(game, "GetService")

local RunService = GetService(game, "RunService")
local UserInputService = GetService(game, "UserInputService")
local TweenService = GetService(game, "TweenService")
local Players = GetService(game, "Players")

local LocalPlayer = __index(Players, "LocalPlayer")
local Camera = __index(workspace, "CurrentCamera")
local FindFirstChild = __index(game, "FindFirstChild")
local FindFirstChildOfClass = __index(game, "FindFirstChildOfClass")
local GetDescendants = __index(game, "GetDescendants")
local WorldToViewportPoint = __index(Camera, "WorldToViewportPoint")
local GetPartsObscuringTarget = __index(Camera, "GetPartsObscuringTarget")
local GetMouseLocation = __index(UserInputService, "GetMouseLocation")
local GetPlayers = __index(Players, "GetPlayers")

local RequiredDistance, Typing, Running, ServiceConnections, Animation, OriginalSensitivity = 2000, false, false, {}
local Connect = __index(game, "DescendantAdded").Connect
local Disconnect

do
    local TemporaryConnection = Connect(__index(game, "DescendantAdded"), function() end)
    Disconnect = TemporaryConnection.Disconnect
    Disconnect(TemporaryConnection)
end

if ExunysDeveloperAimbot and ExunysDeveloperAimbot.Exit then
    ExunysDeveloperAimbot:Exit()
end

getgenv().ExunysDeveloperAimbot = {
    DeveloperSettings = {
        UpdateMode = "RenderStepped",
        TeamCheckOption = "TeamColor",
        RainbowSpeed = 1
    },
    Settings = {
        Enabled = false,
        TeamCheck = false,
        AliveCheck = true,
        WallCheck = false,
        OffsetToMoveDirection = false,
        OffsetIncrement = 15,
        Sensitivity = 0,
        Sensitivity2 = 3.5,
        LockMode = 1,
        LockPart = "Head",
        TriggerKey = Enum.UserInputType.MouseButton2,
        Toggle = false
    },
    FOVSettings = {
        Enabled = true,
        Visible = true,
        Radius = 90,
        NumSides = 60,
        Thickness = 1,
        Transparency = 1,
        Filled = false,
        RainbowColor = false,
        RainbowOutlineColor = false,
        Color = Color3fromRGB(255, 255, 255),
        OutlineColor = Color3fromRGB(0, 0, 0),
        LockedColor = Color3fromRGB(255, 150, 150)
    },
    Blacklisted = {},
    FOVCircleOutline = Drawingnew("Circle"),
    FOVCircle = Drawingnew("Circle")
}

local Environment = getgenv().ExunysDeveloperAimbot
setrenderproperty(Environment.FOVCircle, "Visible", false)
setrenderproperty(Environment.FOVCircleOutline, "Visible", false)

local function FixUsername(String)
    local Result
    for _, Value in next, GetPlayers(Players) do
        local Name = __index(Value, "Name")
        if stringsub(stringlower(Name), 1, #String) == stringlower(String) then
            Result = Name
        end
    end
    return Result
end

local function GetRainbowColor()
    local RainbowSpeed = Environment.DeveloperSettings.RainbowSpeed
    return Color3fromHSV(tick() % RainbowSpeed / RainbowSpeed, 1, 1)
end

local function ConvertVector(Vector)
    return Vector2new(Vector.X, Vector.Y)
end

local function CancelLock()
    Environment.Locked = nil
    local FOVCircle = Environment.FOVCircle
    setrenderproperty(FOVCircle, "Color", Environment.FOVSettings.Color)
    __newindex(UserInputService, "MouseDeltaSensitivity", OriginalSensitivity or 1)
    if Animation then
        Animation:Cancel()
    end
end

local function GetClosestPlayer()
    local Settings = Environment.Settings
    local LockPart = Settings.LockPart

    if not Environment.Locked then
        RequiredDistance = Environment.FOVSettings.Enabled and Environment.FOVSettings.Radius or 2000
        
        for _, Value in next, GetPlayers(Players) do
            local Character = __index(Value, "Character")
            local Humanoid = Character and FindFirstChildOfClass(Character, "Humanoid")

            if Value ~= LocalPlayer and not tablefind(Environment.Blacklisted, __index(Value, "Name")) 
               and Character and FindFirstChild(Character, LockPart) and Humanoid then
                
                local PartPosition = __index(Character[LockPart], "Position")
                local TeamCheckOption = Environment.DeveloperSettings.TeamCheckOption

                if Settings.TeamCheck and __index(Value, TeamCheckOption) == __index(LocalPlayer, TeamCheckOption) then
                    continue
                end

                if Settings.AliveCheck and __index(Humanoid, "Health") <= 0 then
                    continue
                end

                if Settings.WallCheck then
                    local BlacklistTable = GetDescendants(__index(LocalPlayer, "Character"))
                    for _, Val in next, GetDescendants(Character) do
                        BlacklistTable[#BlacklistTable + 1] = Val
                    end
                    if #GetPartsObscuringTarget(Camera, {PartPosition}, BlacklistTable) > 0 then
                        continue
                    end
                end

                local Vector, OnScreen = WorldToViewportPoint(Camera, PartPosition)
                Vector = ConvertVector(Vector)
                local Distance = (GetMouseLocation(UserInputService) - Vector).Magnitude

                if Distance < RequiredDistance and OnScreen then
                    RequiredDistance = Distance
                    Environment.Locked = Value
                end
            end
        end
    else
        local lockedChar = __index(Environment.Locked, "Character")
        if not lockedChar then 
            CancelLock()
            return 
        end
        local lockedPart = FindFirstChild(lockedChar, LockPart)
        if not lockedPart then
            CancelLock()
            return
        end
        local pos = __index(lockedPart, "Position")
        local screenPos = WorldToViewportPoint(Camera, pos)
        local distance = (GetMouseLocation(UserInputService) - ConvertVector(screenPos)).Magnitude
        
        if distance > RequiredDistance then
            CancelLock()
        end
    end
end

local function Load()
    OriginalSensitivity = __index(UserInputService, "MouseDeltaSensitivity") or 1
    
    local Settings = Environment.Settings
    local FOVCircle = Environment.FOVCircle
    local FOVCircleOutline = Environment.FOVCircleOutline
    local FOVSettings = Environment.FOVSettings

    ServiceConnections.RenderSteppedConnection = Connect(__index(RunService, Environment.DeveloperSettings.UpdateMode), function()
        local OffsetToMoveDirection = Settings.OffsetToMoveDirection
        local LockPart = Settings.LockPart

        if FOVSettings.Enabled and Settings.Enabled then
            for Index, Value in next, FOVSettings do
                if Index == "Color" then continue end
                if pcall(getrenderproperty, FOVCircle, Index) then
                    setrenderproperty(FOVCircle, Index, Value)
                    setrenderproperty(FOVCircleOutline, Index, Value)
                end
            end
            
            setrenderproperty(FOVCircle, "Color", (Environment.Locked and FOVSettings.LockedColor) 
                or (FOVSettings.RainbowColor and GetRainbowColor()) or FOVSettings.Color)
            setrenderproperty(FOVCircleOutline, "Color", FOVSettings.RainbowOutlineColor 
                and GetRainbowColor() or FOVSettings.OutlineColor)
            setrenderproperty(FOVCircleOutline, "Thickness", FOVSettings.Thickness + 1)
            
            local mousePos = GetMouseLocation(UserInputService)
            setrenderproperty(FOVCircle, "Position", mousePos)
            setrenderproperty(FOVCircleOutline, "Position", mousePos)
        else
            setrenderproperty(FOVCircle, "Visible", false)
            setrenderproperty(FOVCircleOutline, "Visible", false)
        end

        if Running and Settings.Enabled then
            GetClosestPlayer()
            local Offset = OffsetToMoveDirection 
                and __index(FindFirstChildOfClass(__index(Environment.Locked, "Character"), "Humanoid"), "MoveDirection") 
                   * (mathclamp(Settings.OffsetIncrement, 1, 30) / 10) 
                or Vector3zero

            if Environment.Locked then
                local LockedChar = __index(Environment.Locked, "Character")
                local LockedPart = FindFirstChild(LockedChar, LockPart)
                if not LockedPart then CancelLock() return end
                
                local LockedPosition_Vector3 = __index(LockedPart, "Position")
                local LockedPosition = WorldToViewportPoint(Camera, LockedPosition_Vector3 + Offset)

                if Settings.LockMode == 2 then
                    local mousePos = GetMouseLocation(UserInputService)
                    mousemoverel((LockedPosition.X - mousePos.X) / Settings.Sensitivity2, 
                                (LockedPosition.Y - mousePos.Y) / Settings.Sensitivity2)
                else
                    if Settings.Sensitivity > 0 then
                        Animation = TweenService:Create(Camera, 
                            TweenInfonew(Settings.Sensitivity, Enum.EasingStyle.Sine, Enum.EasingDirection.Out), 
                            {CFrame = CFramenew(Camera.CFrame.Position, LockedPosition_Vector3)})
                        Animation:Play()
                    else
                        __newindex(Camera, "CFrame", CFramenew(Camera.CFrame.Position, LockedPosition_Vector3 + Offset))
                    end
                    __newindex(UserInputService, "MouseDeltaSensitivity", 0)
                end
                setrenderproperty(FOVCircle, "Color", FOVSettings.LockedColor)
            end
        end
    end)

    ServiceConnections.InputBeganConnection = Connect(__index(UserInputService, "InputBegan"), function(Input)
        if Typing then return end
        
        local TriggerKey, Toggle = Settings.TriggerKey, Settings.Toggle
        
        if (Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode == TriggerKey) 
           or Input.UserInputType == TriggerKey then
            if Toggle then
                Running = not Running
                if not Running then CancelLock() end
            else
                Running = true
            end
        end
    end)

    ServiceConnections.InputEndedConnection = Connect(__index(UserInputService, "InputEnded"), function(Input)
        if Toggle or Typing then return end
        
        local TriggerKey = Settings.TriggerKey
        if (Input.UserInputType == Enum.UserInputType.Keyboard and Input.KeyCode == TriggerKey) 
           or Input.UserInputType == TriggerKey then
            Running = false
            CancelLock()
        end
    end)
end

ServiceConnections.TypingStartedConnection = Connect(__index(UserInputService, "TextBoxFocused"), function()
    Typing = true
end)

ServiceConnections.TypingEndedConnection = Connect(__index(UserInputService, "TextBoxFocusReleased"), function()
    Typing = false
end)

function Environment.Exit(self)
    assert(self, "Missing self parameter")
    for Index, _ in next, ServiceConnections do
        pcall(function() Disconnect(ServiceConnections[Index]) end)
    end
    Load = nil; ConvertVector = nil; CancelLock = nil; GetClosestPlayer = nil
    GetRainbowColor = nil; FixUsername = nil
    
    pcall(function() self.FOVCircle:Remove() end)
    pcall(function() self.FOVCircleOutline:Remove() end)
    getgenv().ExunysDeveloperAimbot = nil
end

function Environment.Restart()
    for Index, _ in next, ServiceConnections do
        pcall(function() Disconnect(ServiceConnections[Index]) end)
    end
    Load()
end

function Environment.Blacklist(self, Username)
    assert(self and Username, "Missing parameters")
    Username = FixUsername(Username)
    if Username then
        table.insert(self.Blacklisted, Username)
    end
end

function Environment.Whitelist(self, Username)
    assert(self and Username, "Missing parameters")
    Username = FixUsername(Username)
    if Username then
        local Index = tablefind(self.Blacklisted, Username)
        if Index then
            tableremove(self.Blacklisted, Index)
        end
    end
end

function Environment.GetClosestPlayer()
    GetClosestPlayer()
    local Value = Environment.Locked
    CancelLock()
    return Value
end

Environment.Load = Load
setmetatable(Environment, {__call = Load})
return Environment
]]

-- Load aimbot
local AimbotSuccess, Aimbot = pcall(function()
    return loadstring(aimbotModuleCode)()
end)

if not AimbotSuccess then
    Notify("Error", "Failed to load Aimbot module!", 10)
    Aimbot = nil
else
    Aimbot.Load()
end

local AimbotEnv = getgenv().ExunysDeveloperAimbot

-- END OF PART 1/4
