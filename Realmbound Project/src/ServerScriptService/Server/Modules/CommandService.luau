--> Services <--
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local ServerScriptService = game:GetService("ServerScriptService")

--> Variables <--
local ServerStartTime = os.clock()

--> Requires <--
local InventoryModule = require(script.Parent:WaitForChild("InventoryModule"))
local ItemData = require(script.Parent.Parent.Data.ItemData)
local PlayerService = require(ServerScriptService.Server.Modules.PlayerService.InitialisePlayer)
local XPService = require(ServerScriptService.Server.Modules.PlayerService.XPService)

local CommandService = {}

--> Command Library <--
CommandService.Commands = {
    help = {
        description = "Lists available commands (and details for one).",
        run = function(_, arguments)
            local YELLOW = "#FFD54A"
            local function colorCmd(s)
                return string.format('<font color="%s"><b>%s</b></font>', YELLOW, s)
            end

            local q = arguments[1]
            if q and CommandService.Commands[q] then
                local def = CommandService.Commands[q]
                local usage = def.usage and ("\nUsage: " .. def.usage) or ""
                return string.format("%s — %s%s", colorCmd(q), def.description or "no description", usage)
            end

            local rows = {}
            for name, def in pairs(CommandService.Commands) do
                table.insert(rows, {name = name, desc = def.description or ""})
            end
            table.sort(rows, function(a,b) return a.name < b.name end)

            local lines = {}
            for _, r in ipairs(rows) do
                table.insert(lines, string.format("%s — %s", colorCmd(r.name), r.desc))
            end
            return "Root: Commands:\n" .. table.concat(lines, "\n")
        end
    },

    giveitem = {
        description = "Gives an item to the player.",
        run = function(player, arguments)
            local Item = arguments[1]
            local Amount = tonumber(arguments[2]) or 1

            if not Item then
                return "Root: usage > giveitem <item identifier> <amount>"
            end

            local ItemID = tonumber(Item)
            if not ItemID then
                return "Root: <item identifier> must be a number"
            end

            local Result = InventoryModule:CheckItemExists(ItemID)
            if not Result then
                return ("Root: item not found (identifier=%s)"):format(Item)
            end

            if Amount < 1 then
                Amount = 1
            end

            InventoryModule:AddItem(player, ItemID, Amount)

            return string.format("Root: gave %dx %s.", Amount, Result.Info.Name)
        end
    },

    echo = {
        description = "Echo back your input.",
        run = function(_, arguments)
            return "Root: " .. table.concat(arguments, " ")
        end
    },

    whereami = {
        description = "Prints the position of the player.",
        run = function(player)
            local HumanoidRootPart = player.Character and player.Character:FindFirstChild("HumanoidRootPart")

            if not HumanoidRootPart then
                return "Root: no character found"
            end

            local p = HumanoidRootPart.Position

            return "Root: " .. string.format("(%.1f, %.1f, %.1f)", p.X, p.Y, p.Z)
        end
    },

    items = {
        description = "Prints all the items in database.",
        run = function()
            local rows = {}
            for id, info in pairs(ItemData) do
                local name = (type(info) == "table" and info.Name) or "?"
                table.insert(rows, string.format("%d — %s", id, name))
            end
            table.sort(rows)
            return "Root: Items:\n" .. table.concat(rows, "\n")
        end
    },

    inventory = {
        description = "Prints the player's inventory.",
        run = function(player, arguments)
            local _UserID = arguments[1]

            if not _UserID then
                return "Root: usage > inventory <user id>"
            end

            local _PlayerInventory = {}
            
            for pi in pairs(InventoryModule.PlayerInventories[player.UserId].Items) do
                table.insert(_PlayerInventory, pi)
            end

            print(_PlayerInventory)
            return table.concat(_PlayerInventory, ", ")
        end
    },

    player_ids = {
        description = "Prints all the player IDs in the server.",
        run = function()
            local lines = {}
            for _, plr in ipairs(Players:GetPlayers()) do
                table.insert(lines, string.format("%s (%d)", plr.Name, plr.UserId))
            end
            table.sort(lines)
            return "Players:\n" .. table.concat(lines, "\n")
        end
    },

    player_speed = {
        description = "Changes the player speed.",
        run = function(player)
            
        end
    },

    player_jump = {
        description = "Changes the player jump power.",
        run = function(player)
            
        end
    },

    server_time = {
        description = "Prints the server up-time.",
        run = function()
            local seconds = os.clock() - ServerStartTime
            local minutes = math.floor(seconds / 60)
            local hours = math.floor(minutes / 60)
            local days = math.floor(hours / 24)

            seconds = math.floor(seconds % 60)
            minutes = minutes % 60
            hours = hours % 24

            return "Root: " .. string.format("%d days, %02d:%02d:%02d", days, hours, minutes, seconds)
        end
    },

    set_time = {
        description = "Sets the time of day.",
        run = function(player, arguments)
            local RequestedTime = arguments[1]

            if not RequestedTime then
                return "Root: usage > set_time <HH:MM[:SS]>"
            end

            local h, m, s = string.match(RequestedTime, "(%d+):(%d+):?(%d*)")
            if not h or not m then
                return "Root: invalid format > use HH:MM or HH:MM:SS"
            end

            if s == "" then
                s = "00"
            end

            h, m, s = tonumber(h), tonumber(m), tonumber(s)
            if h > 23 or m > 59 or s > 59 then
                return "Root: invalid time > hours 0–23, minutes/seconds 0–59."
            end

            Lighting.TimeOfDay = string.format("%02d:%02d:%02d", h, m, s)
            return "Root: time set to " .. Lighting.TimeOfDay
        end
    },

    player_heal = {
        description = "Heals the player.",
        run = function(player)
            local character = player.Character or player.Character:Wait()
            local humanoid = character and character:FindFirstChild("Humanoid")

            if not humanoid then
                return "Root: no humanoid found."
            end

            humanoid.Health = humanoid.MaxHealth
            return "Root: healed to full"
        end
    },

    player_damage = {
        description = "Do damage to the player.",
        run = function(player, arguments)
            local DamageAmount = tonumber(arguments[1] or "")

            if not DamageAmount or DamageAmount <= 0 then
                return "Root: usage > player_damage <amount>"
            end

            local character = player.Character or player.CharacterAdded:Wait()
            local humanoid = character and character:FindFirstChild("Humanoid")

            if not humanoid then
                return "Root: no humanoid found."
            end

            humanoid:TakeDamage(DamageAmount)
            return ("Root: took %d damage."):format(DamageAmount)
        end
    },

    give_xp = {
        description = "Give XP to a player.",
        run = function(player, arguments)
            local XPAmount = tonumber(arguments[1])
            if not XPAmount or XPAmount <= 0 then
                return "Root: usage > give_xp <amount>"
            end

            XPService:AddXP(player, XPAmount)
            return "Root: gave " .. XPAmount .. " XP to " .. player.Name
        end
    }
}

--> Parser <--
local function Tokenize(Input: string) : {string}
    local Out, Buf, InQ = {}, "", false

    for i = 1, #Input do
        local Ch = Input:sub(i, i)

        if Ch == '"' then
            InQ = not InQ
        elseif Ch == " " and not InQ then
            if #Buf > 0 then table.insert(Out, Buf); Buf = "" end
        else
            Buf ..= Ch
        end
    end

    if #Buf > 0  then table.insert(Out, Buf) end
    return Out
end

--> Execute <--
function CommandService:Execute(Player : Player, Raw : string) : (boolean, string)
    local Tokens = Tokenize(Raw)
    local Cmd = Tokens[1]

    if not Cmd then
        return false, "Root: no command"
    end

    if Cmd:sub(1, 1) == "/" then 
        Cmd = Cmd:sub(1 + 1) 
    end

    table.remove(Tokens, 1)

    local Def = CommandService.Commands[Cmd]
    if not Def then
        return false, "Root: unknown command > " .. Cmd
    end

    local Ok, Res = pcall(Def.run, Player, Tokens)
    if not Ok then
        return false, "Root: error > " .. tostring(Res)
    end

    return true, tostring(Res or "")
end

return CommandService