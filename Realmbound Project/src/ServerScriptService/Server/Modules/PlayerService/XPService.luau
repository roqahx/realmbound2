--> Root <--
local XPService = {}

--> Requires <--
local PlayerService = require(script.Parent:WaitForChild("InitialisePlayer"))

--> Functions <--
function XPService:AddXP(Player : Player, Amount : number)
    local PlayerRoot = PlayerService:GetPlayerRoot(Player)
    if not PlayerRoot then
        return warn("error")
    end

    PlayerRoot.Stats.XP += Amount
    print("XP updated for", Player.Name, ":", PlayerRoot.Stats.XP)
end

--> Return <--
return XPService