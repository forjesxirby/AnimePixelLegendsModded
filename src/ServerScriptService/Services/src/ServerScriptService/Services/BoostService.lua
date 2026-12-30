local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(
    ReplicatedStorage:WaitForChild("Shared"):WaitForChild("BoostConfig")
)

local BoostService = {}

-- We will replace this placeholder with your Roblox UserId later.
local ADMIN_USER_IDS = {
    [123456789] = true
}

local GlobalBoosts = {
    Damage = 1,
    Luck = 1,
    XP = 1,
    Gems = 1,
    Drops = 1,
    Speed = 1
}

local function isAdmin(player)
    return ADMIN_USER_IDS[player.UserId] == true
end

function BoostService:GetState(player, dataService)
    local profile = dataService:Get(player)

    if not profile then
        return nil
    end

    local presetName = profile.SelectedPreset or "Normal"
    local preset = Config.Presets[presetName]

    if not preset then
        presetName = "Normal"
        preset = Config.Presets.Normal
    end

    return {
        Preset = presetName,
        Values = preset,
        GlobalBoosts = GlobalBoosts,
        IsAdmin = isAdmin(player)
    }
end

function BoostService:HandleAction(player, action, payload, dataService)
    if action == "RequestState" then
        return self:GetState(player, dataService)
    end

    if action == "SelectPreset" then
        if type(payload) ~= "string" then
            return nil
        end

        if not Config.Presets[payload] then
            return nil
        end

        if not dataService:SetPreset(player, payload) then
            return nil
        end

        return self:GetState(player, dataService)
    end

    if action == "SetCustom" then
        if not isAdmin(player) then
            warn("Unauthorized boost modification:", player.Name)
            return nil
        end

        if type(payload) ~= "table" then
            return nil
        end

        local updated = {}

        for stat, maximum in pairs(Config.Limits) do
            local value = payload[stat]

            if type(value) ~= "number"
                or value ~= value
                or value == math.huge
                or value == -math.huge
                or value < 1
                or value > maximum then
                return nil
            end

            updated[stat] = value
        end

        for stat, value in pairs(updated) do
            GlobalBoosts[stat] = value
        end

        return self:GetState(player, dataService)
    end

    return nil
end

function BoostService:GetMultiplier(player, stat, dataService)
    local profile = dataService:Get(player)

    if not profile then
        return 1
    end

    local preset = Config.Presets[
        profile.SelectedPreset
    ] or Config.Presets.Normal

    local presetValue = preset[stat] or 1
    local globalValue = GlobalBoosts[stat] or 1

    return presetValue * globalValue
end

return BoostService
