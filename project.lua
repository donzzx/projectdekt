local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

getgenv().SilentAimEnabled = false
getgenv().EspEnabled = false
getgenv().FullBrightEnabled = false
getgenv().AimbotFov = 200

local Window = Rayfield:CreateWindow({
   Name = "Project Delta | Custom Script",
   LoadingTitle = "Загрузка всех функций...",
   ConfigurationSaving = { Enabled = false }
})

local MainTab = Window:CreateTab("Главная", 4483362458)

MainTab:CreateToggle({
   Name = "Silent Aim (Аимбот)",
   CurrentValue = false,
   Callback = function(Value) getgenv().SilentAimEnabled = Value end,
})

MainTab:CreateToggle({
   Name = "ESP Players (ВХ и Ники)",
   CurrentValue = false,
   Callback = function(Value) getgenv().EspEnabled = Value end,
})

MainTab:CreateToggle({
   Name = "FullBright (Ночное зрение)",
   CurrentValue = false,
   Callback = function(Value)
      getgenv().FullBrightEnabled = Value
      if Value then
          game:GetService("Lighting").Brightness = 2
          game:GetService("Lighting").ClockTime = 14
      else
          game:GetService("Lighting").Brightness = 1
          game:GetService("Lighting").ClockTime = 0
      end
   end,
})

MainTab:CreateSlider({
   Name = "Радиус Аима (FOV)",
   Range = {50, 800},
   Increment = 10,
   CurrentValue = 200,
   Callback = function(Value) getgenv().AimbotFov = Value end,
})

local Player = game.Players.LocalPlayer
local Mouse = Player:GetMouse()
local Camera = workspace.CurrentCamera

-- Логика ВХ
task.spawn(function()
    while task.wait(1) do
        if getgenv().EspEnabled then
            for _, v in pairs(game.Players:GetPlayers()) do
                if v ~= Player and v.Character and v.Character:FindFirstChild("Head") then
                    if not v.Character:FindFirstChild("EspBox") then
                        local esp = Instance.new("BoxHandleAdornment", v.Character)
                        esp.Name = "EspBox"
                        esp.Adornee = v.Character
                        esp.AlwaysOnTop = true
                        esp.Size = Vector3.new(4, 5.5, 1)
                        esp.Transparency = 0.7
                        esp.Color3 = Color3.fromRGB(255, 0, 0)
                        
                        local tag = Instance.new("BillboardGui", v.Character.Head)
                        tag.Name = "NameTag"
                        tag.AlwaysOnTop = true
                        tag.Size = UDim2.new(0, 100, 0, 50)
                        tag.StudsOffset = Vector3.new(0, 3, 0)
                        local lbl = Instance.new("TextLabel", tag)
                        lbl.BackgroundTransparency = 1
                        lbl.Size = UDim2.new(1, 0, 1, 0)
                        lbl.Text = v.Name
                        lbl.TextColor3 = Color3.new(1, 1, 1)
                        lbl.TextSize = 14
                    end
                end
            end
        end
    end
end)

local function GetClosest()
    local target = nil
    local dist = getgenv().AimbotFov
    for _, v in pairs(game.Players:GetPlayers()) do
        if v ~= Player and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
            local pos, onScreen = Camera:WorldToScreenPoint(v.Character.HumanoidRootPart.Position)
            if onScreen then
                local mDist = (Vector2.new(Mouse.X, Mouse.Y) - Vector2.new(pos.X, pos.Y)).Magnitude
                if mDist < dist then
                    dist = mDist
                    target = v.Character.HumanoidRootPart
                end
            end
        end
    end
    return target
end

pcall(function()
    local old; old = hookmetamethod(game, "__index", function(self, key)
        if self == Mouse and key == "Hit" and getgenv().SilentAimEnabled then
            local t = GetClosest()
            if t then return t.CFrame end
        end
        return old(self, key)
    end)
end)
