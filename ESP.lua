-- Roblox ESP External
-- Author: ogkabus
-- Date: 2026-03-24
-- Description: Player ESP and detection system for Roblox

local ESP = {}
ESP.__index = ESP

-- Configuration
local Config = {
    Enabled = true,
    ShowNames = true,
    ShowHealth = true,
    ShowDistance = true,
    ShowTeamColor = true,
    MaxDistance = 500,
    UpdateRate = 0.1
}

-- Create a new ESP instance
function ESP.new()
    local self = setmetatable({}, ESP)
    self.players = {}
    self.lastUpdate = tick()
    return self
end

-- Update ESP for all players
function ESP:Update()
    if not Config.Enabled then return end
    
    local currentTime = tick()
    if currentTime - self.lastUpdate < Config.UpdateRate then return end
    
    self.lastUpdate = currentTime
    
    for _, player in pairs(game:GetService("Players"):GetPlayers()) do
        if player ~= game:GetService("Players").LocalPlayer then
            self:UpdatePlayer(player)
        end
    end
end

-- Update ESP for a specific player
function ESP:UpdatePlayer(player)
    local character = player.Character
    if not character or not character:FindFirstChild("HumanoidRootPart") then
        self:RemovePlayer(player.UserId)
        return
    end
    
    local humanoid = character:FindFirstChild("Humanoid")
    if not humanoid then return end
    
    local distance = (character.HumanoidRootPart.Position - game:GetService("Players").LocalPlayer.Character.HumanoidRootPart.Position).Magnitude
    
    if distance > Config.MaxDistance then
        self:RemovePlayer(player.UserId)
        return
    end
    
    local espData = {
        player = player,
        character = character,
        health = humanoid.Health,
        maxHealth = humanoid.MaxHealth,
        distance = distance
    }
    
    self.players[player.UserId] = espData
end

-- Remove player from ESP
function ESP:RemovePlayer(userId)
    self.players[userId] = nil
end

-- Get all active ESP targets
function ESP:GetTargets()
    return self.players
end

-- Set configuration
function ESP:SetConfig(key, value)
    if Config[key] ~= nil then
        Config[key] = value
    end
end

-- Get configuration
function ESP:GetConfig(key)
    return Config[key]
end

-- Toggle ESP
function ESP:Toggle()
    Config.Enabled = not Config.Enabled
    return Config.Enabled
end

return ESP