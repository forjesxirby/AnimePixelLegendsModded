local DataStoreService = game:GetService("DataStoreService")

local Store = DataStoreService:GetDataStore(
    "AnimePixelLegendsModded_V1"
)

local PlayerDataService = {}
local Profiles = {}

local DEFAULT_DATA = {
    SelectedPreset = "Normal",
    Gems = 0,
    Gold = 0,
    Level = 1
}

function PlayerDataService:Load(player)
    local key = "Player_" .. player.UserId

    local success, data = pcall(function()
        return Store:GetAsync(key)
    end)

    if not success then
        warn("Failed to load data:", player.Name)
        return nil
    end

    local profile = DEFAULT_DATA

    if type(data) == "table" then
        profile = table.clone(DEFAULT_DATA)

        for keyName, value in pairs(data) do
            if profile[keyName] ~= nil then
                profile[keyName] = value
            end
        end
    else
        profile = table.clone(DEFAULT_DATA)
    end

    Profiles[player.UserId] = profile

    player:SetAttribute("PlayerLevel", profile.Level)

    return profile
end

function PlayerDataService:Get(player)
    return Profiles[player.UserId]
end

function PlayerDataService:SetPreset(player, preset)
    local profile = self:Get(player)

    if not profile then
        return false
    end

    profile.SelectedPreset = preset
    return true
end

function PlayerDataService:Save(player)
    local profile = self:Get(player)

    if not profile then
        return false
    end

    local key = "Player_" .. player.UserId
    local snapshot = table.clone(profile)

    local success, err = pcall(function()
        Store:UpdateAsync(key, function()
            return snapshot
        end)
    end)

    if not success then
        warn("Data save failed:", err)
        return false
    end

    return true
end

function PlayerDataService:Remove(player)
    Profiles[player.UserId] = nil
end

return PlayerDataService
