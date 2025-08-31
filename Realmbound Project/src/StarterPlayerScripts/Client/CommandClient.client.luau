--> Services <--
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

--> Variables <--
local Remotes = ReplicatedStorage:WaitForChild("Remotes")
local CommandServiceRequest= Remotes:WaitForChild("CommandServiceRequest")
local Player = Players.LocalPlayer
local PlayerGui = Player:WaitForChild("PlayerGui")
local GUI = PlayerGui:WaitForChild("CommandLine") :: ScreenGui
local Input = GUI:WaitForChild("Input") :: TextBox
local Output = GUI:WaitForChild("Output") :: TextLabel

--> Output Template <--
local Assets = ReplicatedStorage:WaitForChild("Assets")
local UI_Assets = Assets:WaitForChild("UI")
local CommandServiceOutputUI = UI_Assets:WaitForChild("CommandServiceOutputUI")

local Layout = Output:WaitForChild("ScrollingFrame")

--> Functions <--
local function PrintLine(t: string)
    local Line = CommandServiceOutputUI:Clone()
    Line.Text = t
    Line.Parent = Output:WaitForChild("ScrollingFrame")
    print(Line.Parent)
end

--> Input <--
Input.FocusLost:Connect(function(EnterPressed)
    if not EnterPressed then return end
    local txt = Input.Text
    if txt == "" then return end
    CommandServiceRequest:FireServer(txt)
    Input.Text = ""
end)

UserInputService.InputBegan:Connect(function(Input, IsTyping)
    if IsTyping then return end

    --print(Input.KeyCode)

    if Input.KeyCode == Enum.KeyCode.RightControl then
        GUI.Enabled = not GUI.Enabled
    end
end)

--> Listener(s) <--
CommandServiceRequest.OnClientEvent:Connect(function(payload)
    if typeof(payload) == "table" and payload.type == "print" then
        PrintLine(payload.text)
    end
end)