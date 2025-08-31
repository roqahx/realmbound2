--> Services <--
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--> Events <--
local InventoryRequest = ReplicatedStorage.Remotes:WaitForChild("InventoryRequest")

--> Data <--
local ItemData = require(script.Parent.Parent:WaitForChild("Data"):WaitForChild("ItemData"))

--> Tables <--
local InventoryModule = {}
InventoryModule.PlayerInventories = {}

--> Functions <--
function InventoryModule:InitInventory(Player: Player) --> Create a new inventory for the player when they join the game.
    --> Create an inventory table for the player once they join.
    self.PlayerInventories[Player.UserId] = {
        Items = {}
    }
    print("Inventory created for:", Player.Name, self.PlayerInventories[Player.UserId])
end

function InventoryModule:OnLeave(Player: Player) --> Remove the player's inventory from the game's data as they are leaving.
    self.PlayerInventories[Player.UserId] = nil
    print("Inventory removed for:", Player.Name, self.PlayerInventories)
end

function InventoryModule:CheckItemExists(ItemIdentifer: number) --> Check if the item exists in the game's data
    local ItemInfo = ItemData[ItemIdentifer]
    if ItemInfo then
        return {
            ID = ItemIdentifer,
            Info = ItemInfo
        }
    end
    return nil
end

function InventoryModule:AddItem(Player: Player, ItemIdentifer: number, Amount: number) --> Adds an item to the player's inventory.
    local Inventory = self.PlayerInventories[Player.UserId]
    if not Inventory then return warn("Cannot add item, player has no inventory.") end

    --> Check if the item exists
    local Result = InventoryModule:CheckItemExists(ItemIdentifer)
    if not Result  then return warn("Inventory checked if the item exists, returned false. ItemID given:", ItemIdentifer) end

    local ItemID = Result.ID
    local PlayerItems = Inventory.Items

    PlayerItems[ItemID] = (PlayerItems[ItemID] or 0) + Amount

    print("Added", Amount, Result.Info.Name, "to", Player.Name .. "'s inventory.")
end

function InventoryModule:RemoveItem(Player: Player, ItemIdentifer: number, Amount: number) --> Remove an item from the player's inventory.
    local Inventory = self.PlayerInventories[Player.UserId]
    if not Inventory then return warn("Cannot remove item, player has no inventory.") end

    local Result = InventoryModule:CheckItemExists(ItemIdentifer)
    if not Result then return warn("Inventory checked if the item exists, returned false. ItemID given:", ItemIdentifer) end

    local ItemID = Result.ID
    local PlayerItems = Inventory.Items
    local CurrentAmount = PlayerItems[ItemID]

    if not CurrentAmount or CurrentAmount <= 0 then
        return warn("Player does not have this item to remove:", ItemID)
    end

    if Amount >= CurrentAmount then
        PlayerItems[ItemID] = nil -- remove completely
        print("Removed all of", Result.Info.Name, "from", Player.Name .. "'s inventory.")
    else
        PlayerItems[ItemID] = CurrentAmount - Amount
        print("Removed", Amount, Result.Info.Name, "from", Player.Name .. "'s inventory.")
    end
end



--> Event Listener(s) <--
InventoryRequest.OnServerEvent:Connect(function(Player, Action, Payload) --> Allow the client to request data.
    --warn("server received:", Player, Action, Payload)
    if Action == "AddItem" then
        InventoryModule:AddItem(Player, Payload.ItemIdentifer, Payload.Amount)
    elseif Action == "RemoveItem" then
        InventoryModule:RemoveItem(Player, Payload.ItemIdentifer, Payload.Amount)
    elseif Action == "PrintInventory" then
        print(InventoryModule.PlayerInventories[Player.UserId])
    end
end)

--> Return <--
return InventoryModule