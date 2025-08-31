--> Root <--
local PlayerService = {}
PlayerService.Players = {}

--> Functions <--
function PlayerService:InitialisePlayerRoot(Player : Player)
    self.Players[Player.UserId] = {
        Stats = {
            XP = 0
        }
    }
    print("Player root has been initialised on server for:", Player.Name, Player.UserId)
end

function PlayerService:RemovePlayerRoot(Player : Player)
    self.Players[Player.UserId] = nil
    print("Player root has been removed on server for:", Player.Name, Player.UserId)
end

function PlayerService:GetPlayerRoot(Player : Player)
    return self.Players[Player.UserId]
end

--> Return <--
return PlayerService