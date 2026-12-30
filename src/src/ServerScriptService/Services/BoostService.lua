local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Services = script.Parent:WaitForChild("Services")

local PlayerDataService = require(
    Services:WaitForChild("PlayerDataService")
)

local BoostService = require(
    Services:WaitForChild("BoostService")
)

-- Create the RemoteEvent.

local remotes = ReplicatedStorage:FindFirstChild("Remotes")

if not remotes then
    remotes = Instance.new("Folder")
    remotes.Name = "Remotes"
    remotes.Parent = ReplicatedStorage
end

local boostEvent = remotes:FindFirstChild("BoostAction")

if not boostEvent then
    boostEvent = Instance.new("RemoteEvent")
    boostEvent.Name = "BoostAction"
    boostEvent.Parent = remotes
end

local function sendState(player)
    local state = BoostService:GetState(
        player,
        PlayerDataService
    )

    if state then
        boostEvent:FireClient(player, "State", state)
    end
end

-- Load player data.

local function setupPlayer(player)
    local profile = PlayerDataService:Load(player)

    if not profile then
        player:Kick("Your data could not load. Please rejoin.")
        return
    end

    sendState(player)
end

Players.PlayerAdded:Connect(setupPlayer)

-- Handle players already connected.

for _, player in ipairs(Players:GetPlayers()) do
    task.spawn(setupPlayer, player)
end

-- Handle boost menu requests.

local lastRequest = {}

boostEvent.OnServerEvent:Connect(function(
    player,
    action,
    payload
)
    if type(action) ~= "string" then
        return
    end

    local now = os.clock()

    if lastRequest[player.UserId]
        and now - lastRequest[player.UserId] < 0.25 then
        return
    end

    lastRequest[player.UserId] = now

    if not PlayerDataService:Get(player) then
        return
    end

    local state = BoostService:HandleAction(
        player,
        action,
        payload,
        PlayerDataService
    )

    if state then
        if action == "SetCustom" then
            for _, target in ipairs(Players:GetPlayers()) do
                sendState(target)
            end
        else
            sendState(player)
        end
    end
end)

-- Save player data when leaving.

Players.PlayerRemoving:Connect(function(player)
    PlayerDataService:Save(player)
    PlayerDataService:Remove(player)
    lastRequest[player.UserId] = nil
end)

-- Autosave every 60 seconds.

task.spawn(function()
    while true do
        task.wait(60)

        for _, player in ipairs(Players:GetPlayers()) do
            PlayerDataService:Save(player)
        end
    end
end)

-- Save data when the server shuts down.

game:BindToClose(function()
    for _, player in ipairs(Players:GetPlayers()) do
        PlayerDataService:Save(player)
    end
end)

print("AnimePixelLegendsModded server initialized!")
