--> Services <--
local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--> Variables <--
local RegionStreamers = game.Workspace.WorldRoot:WaitForChild("RegionStreamers") --> Folder containing all the regions (aka maps)
local Remotes = ReplicatedStorage.Remotes --> Folder containing all the remote events/functions
local CommandServiceRequest = Remotes:FindFirstChild("CommandServiceRequest") --> Remove event for CommandService
local PlayerServiceContainer = script.Parent.Modules:WaitForChild("PlayerService")

--> Requires <--
local InventoryModule = require(ServerScriptService.Server.Modules:WaitForChild("InventoryModule"))
local CommandService = require(ServerScriptService.Server.Modules:WaitForChild("CommandService"))
local PlayerService = require(PlayerServiceContainer:WaitForChild("InitialisePlayer"))


--> Functions <--
local function IsRegionLoaded(RegionStreamers) : boolean --> Check if there is a region loaded.
    if typeof(RegionStreamers) ~= "Instance" or not RegionStreamers:IsA("Folder") then
        warn("Got passed a", type(RegionStreamers), "instead of a folder, cannot load player.")
        return false
    end

    if #RegionStreamers:GetChildren() <= 0 or RegionStreamers:GetChildren() == nil then
        warn("Could not load the player, as there is no region loaded in WorldRoot!")
        return false
    end

    warn("There is a region loaded.")
    return true
end

local function LoadRegionFor(Player : Player, Region : Model) --> Load a specific region for the player who is requesting the function.
    
end

--> Listener(s) <--

Players.PlayerAdded:Connect(function(Player) --> Initialise the server when the player joins the game.
    --> Initialise the player's inventory.
    InventoryModule:InitInventory(Player)

    --> Initialise the player's root service
    PlayerService:InitialisePlayerRoot(Player)

    --> Don't let the player spawn in (this should be removed when finished region system)
    Players.CharacterAutoLoads = true --IsRegionLoaded(RegionStreamers)
end)

Players.PlayerRemoving:Connect(function(Player)
    InventoryModule:OnLeave(Player)
    PlayerService:RemovePlayerRoot(Player)
end)

CommandServiceRequest.OnServerEvent:Connect(function(Player, Raw: string)
    if typeof(Raw) ~= "string" or Raw == "" then
         return
    end

    local Ok, Msg = CommandService:Execute(Player, Raw)
    CommandServiceRequest:FireClient(Player, {type="print", text = Msg ~= "" and Msg or (Ok and "(ok)" or "(failed)")})
end)