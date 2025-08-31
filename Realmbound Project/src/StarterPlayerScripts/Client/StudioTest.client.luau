--> Services
local ReplicatedStorage = game:GetService("ReplicatedStorage")

--> Listener
local InventoryRequest = ReplicatedStorage.Remotes:WaitForChild("InventoryRequest")

InventoryRequest:FireServer("AddItem", {
    ["ItemIdentifer"] = 326,
    ["Amount"] = 3
})

InventoryRequest:FireServer("PrintInventory")

InventoryRequest:FireServer("RemoveItem", {
    ["ItemIdentifer"] = 326,
    ["Amount"] = 2
})