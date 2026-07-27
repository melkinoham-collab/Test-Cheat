local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Anti-Cheat Tester",
   LoadingTitle = "Chargement...",
   LoadingSubtitle = "par Noham",
})

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local StarterPlayer = game:GetService("StarterPlayer")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local ESPEnabled = false
local FlyEnabled = false
local FlySpeed = 50
local SpeedHackEnabled = false
local WalkSpeed = 16
local NoClipEnabled = false
local InfiniteJumpEnabled = false
local TeleportEnabled = false
local AimbotEnabled = false

local ESPConnections = {}
local FlyConnection = nil
local SpeedConnection = nil
local NoClipConnection = nil

-- ======================== ESP ========================
local function CreateESP()
   RemoveESP()
   for _, player in pairs(Players:GetPlayers()) do
      if player ~= LocalPlayer and player.Character then
         local highlight = Instance.new("Highlight")
         highlight.Name = "ACESP"
         highlight.FillColor = Color3.fromRGB(255, 0, 0)
         highlight.OutlineColor = Color3.fromRGB(255, 255, 255)
         highlight.FillTransparency = 0.5
         highlight.OutlineTransparency = 0
         highlight.Adornee = player.Character
         highlight.Parent = player.Character
         table.insert(ESPConnections, highlight)
      end
   end
end

function RemoveESP()
   for _, obj in pairs(ESPConnections) do
      if obj and obj.Parent then
         obj:Destroy()
      end
   end
   ESPConnections = {}
   for _, player in pairs(Players:GetPlayers()) do
      if player ~= LocalPlayer and player.Character then
         for _, child in pairs(player.Character:GetChildren()) do
            if child.Name == "ACESP" then
               child:Destroy()
            end
         end
      end
   end
end

local ESPTab = Window:CreateTab("ESP")

ESPTab:CreateToggle({
   Name = "Activer ESP (Joueurs)",
   CurrentValue = false,
   Flag = "ESPToggle",
   Callback = function(value)
      ESPEnabled = value
      if value then
         CreateESP()
      else
         RemoveESP()
      end
   end,
})

ESPTab:CreateButton({
   Name = "Refresh ESP",
   Callback = function()
      if ESPEnabled then
         CreateESP()
      end
   end,
})

Players.PlayerAdded:Connect(function(player)
   player.CharacterAdded:Connect(function()
      if ESPEnabled then
         task.wait(1)
         CreateESP()
      end
   end)
end)

-- ======================== FLY ========================
local TabFly = Window:CreateTab("Fly")

local bodyVelocity = nil
local bodyGyro = nil

local function StartFly()
   local char = LocalPlayer.Character
   if not char then return end
   local hrp = char:FindFirstChild("HumanoidRootPart")
   local hum = char:FindFirstChildOfClass("Humanoid")
   if not hrp or not hum then return end

   bodyVelocity = Instance.new("BodyVelocity")
   bodyVelocity.MaxForce = Vector3.new(math.huge, math.huge, math.huge)
   bodyVelocity.Velocity = Vector3.zero
   bodyVelocity.Parent = hrp

   bodyGyro = Instance.new("BodyGyro")
   bodyGyro.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
   bodyGyro.P = 9000
   bodyGyro.D = 500
   bodyGyro.Parent = hrp

   FlyConnection = RunService.RenderStepped:Connect(function()
      local camCF = Camera.CFrame
      local dir = Vector3.zero
      if UserInputService:IsKeyDown(Enum.KeyCode.W) then
         dir = dir + camCF.LookVector
      end
      if UserInputService:IsKeyDown(Enum.KeyCode.S) then
         dir = dir - camCF.LookVector
      end
      if UserInputService:IsKeyDown(Enum.KeyCode.A) then
         dir = dir - camCF.RightVector
      end
      if UserInputService:IsKeyDown(Enum.KeyCode.D) then
         dir = dir + camCF.RightVector
      end
      if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
         dir = dir + Vector3.new(0, 1, 0)
      end
      if UserInputService:IsKeyDown(Enum.KeyCode.LeftShift) then
         dir = dir - Vector3.new(0, 1, 0)
      end
      if bodyVelocity then
         bodyVelocity.Velocity = dir.Unit * FlySpeed
      end
      if bodyGyro then
         bodyGyro.CFrame = camCF
      end
   end)
end

local function StopFly()
   if FlyConnection then
      FlyConnection:Disconnect()
      FlyConnection = nil
   end
   if bodyVelocity then
      bodyVelocity:Destroy()
      bodyVelocity = nil
   end
   if bodyGyro then
      bodyGyro:Destroy()
      bodyGyro = nil
   end
end

TabFly:CreateToggle({
   Name = "Activer Fly",
   CurrentValue = false,
   Flag = "FlyToggle",
   Callback = function(value)
      FlyEnabled = value
      if value then
         StartFly()
      else
         StopFly()
      end
   end,
})

TabFly:CreateSlider({
   Name = "Vitesse Fly",
   Range = {10, 200},
   Increment = 5,
   Suffix = " studs/s",
   CurrentValue = 50,
   Flag = "FlySpeedSlider",
   Callback = function(value)
      FlySpeed = value
   end,
})

-- ======================== SPEED HACK ========================
local TabSpeed = Window:CreateTab("SpeedHack")

TabSpeed:CreateToggle({
   Name = "Activer SpeedHack",
   CurrentValue = false,
   Flag = "SpeedToggle",
   Callback = function(value)
      SpeedHackEnabled = value
      local char = LocalPlayer.Character
      if char then
         local hum = char:FindFirstChildOfClass("Humanoid")
         if hum then
            hum.WalkSpeed = value and WalkSpeed or 16
         end
      end
   end,
})

TabSpeed:CreateSlider({
   Name = "Vitesse de marche",
   Range = {16, 500},
   Increment = 1,
   Suffix = " studs/s",
   CurrentValue = 50,
   Flag = "WalkSpeedSlider",
   Callback = function(value)
      WalkSpeed = value
      if SpeedHackEnabled then
         local char = LocalPlayer.Character
         if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
               hum.WalkSpeed = value
            end
         end
      end
   end,
})

TabSpeed:CreateSlider({
   Name = "JumpPower",
   Range = {50, 300},
   Increment = 5,
   CurrentValue = 50,
   Flag = "JumpPowerSlider",
   Callback = function(value)
      local char = LocalPlayer.Character
      if char then
         local hum = char:FindFirstChildOfClass("Humanoid")
         if hum then
            hum.UseJumpPower = true
            hum.JumpPower = value
         end
      end
   end,
})

LocalPlayer.CharacterAdded:Connect(function(char)
   task.wait(0.5)
   if SpeedHackEnabled then
      local hum = char:FindFirstChildOfClass("Humanoid")
      if hum then
         hum.WalkSpeed = WalkSpeed
      end
   end
end)

-- ======================== NOCLIP ========================
local TabNoClip = Window:CreateTab("NoClip")

TabNoClip:CreateToggle({
   Name = "Activer NoClip",
   CurrentValue = false,
   Flag = "NoClipToggle",
   Callback = function(value)
      NoClipEnabled = value
      if value then
         NoClipConnection = RunService.Stepped:Connect(function()
            local char = LocalPlayer.Character
            if char then
               for _, part in pairs(char:GetDescendants()) do
                  if part:IsA("BasePart") then
                     part.CanCollide = false
                  end
               end
            end
         end)
      else
         if NoClipConnection then
            NoClipConnection:Disconnect()
            NoClipConnection = nil
         end
      end
   end,
})

-- ======================== INFINITE JUMP ========================
local TabJump = Window:CreateTab("Infinite Jump")

TabJump:CreateToggle({
   Name = "Activer Infinite Jump",
   CurrentValue = false,
   Flag = "InfJumpToggle",
   Callback = function(value)
      InfiniteJumpEnabled = value
   end,
})

UserInputService.JumpRequest:Connect(function()
   if InfiniteJumpEnabled then
      local char = LocalPlayer.Character
      if char then
         local hum = char:FindFirstChildOfClass("Humanoid")
         if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
         end
      end
   end
end)

-- ======================== TELEPORT / CLICK ========================
local TabTP = Window:CreateTab("Teleport")

TabTP:CreateToggle({
   Name = "Click to TP",
   CurrentValue = false,
   Flag = "ClickTPToggle",
   Callback = function(value)
      TeleportEnabled = value
   end,
})

TabTP:CreateButton({
   Name = "TP au Joueur le plus proche",
   Callback = function()
      local char = LocalPlayer.Character
      if not char then return end
      local hrp = char:FindFirstChild("HumanoidRootPart")
      if not hrp then return end

      local closest = nil
      local closestDist = math.huge

      for _, player in pairs(Players:GetPlayers()) do
         if player ~= LocalPlayer and player.Character then
            local targetHRP = player.Character:FindFirstChild("HumanoidRootPart")
            if targetHRP then
               local dist = (hrp.Position - targetHRP.Position).Magnitude
               if dist < closestDist then
                  closestDist = dist
                  closest = targetHRP
               end
            end
         end
      end

      if closest then
         hrp.CFrame = closest.CFrame + Vector3.new(0, 0, -5)
      end
   end,
})

UserInputService.InputBegan:Connect(function(input, gpe)
   if gpe then return end
   if input.UserInputType == Enum.UserInputType.MouseButton1 and TeleportEnabled then
      local char = LocalPlayer.Character
      if char then
         local hrp = char:FindFirstChild("HumanoidRootPart")
         if hrp then
            hrp.CFrame = Camera.CFrame + Camera.CFrame.LookVector * 50
         end
      end
   end
end)

-- ======================== AIMBOT ========================
local TabAimbot = Window:CreateTab("Aimbot")

local AimbotFOV = 150
local AimbotPart = "Head"

TabAimbot:CreateToggle({
   Name = "Activer Aimbot",
   CurrentValue = false,
   Flag = "AimbotToggle",
   Callback = function(value)
      AimbotEnabled = value
   end,
})

TabAimbot:CreateSlider({
   Name = "FOV Aimbot",
   Range = {50, 500},
   Increment = 10,
   Suffix = " px",
   CurrentValue = 150,
   Flag = "AimbotFOV",
   Callback = function(value)
      AimbotFOV = value
   end,
})

TabAimbot:CreateDropdown({
   Name = "Partie ciblee",
   Options = {"Head", "HumanoidRootPart", "Torso"},
   CurrentOption = {"Head"},
   Flag = "AimbotPart",
   Callback = function(value)
      AimbotPart = value[1]
   end,
})

TabAimbot:CreateButton({
   Name = "Lock une seule fois (pas toggle)",
   Callback = function()
      local char = LocalPlayer.Character
      if not char then return end
      local hrp = char:FindFirstChild("HumanoidRootPart")
      if not hrp then return end

      local closest = nil
      local closestDist = AimbotFOV

      local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)

      for _, player in pairs(Players:GetPlayers()) do
         if player ~= LocalPlayer and player.Character then
            local targetPart = player.Character:FindFirstChild(AimbotPart)
            if targetPart then
               local screenPos, onScreen = Camera:WorldToScreenPoint(targetPart.Position)
               if onScreen then
                  local dist = (Vector2.new(screenPos.X, screenPos.Y) - screenCenter).Magnitude
                  if dist < closestDist then
                     closestDist = dist
                     closest = targetPart
                  end
               end
            end
         end
      end

      if closest then
         Camera.CFrame = CFrame.new(Camera.CFrame.Position, closest.Position)
      end
   end,
})

-- ======================== FAKE LAG / PACKET SPAM ========================
local TabMisc = Window:CreateTab("Misc")

TabMisc:CreateButton({
   Name = "Position Spam (fake lag test)",
   Callback = function()
      local char = LocalPlayer.Character
      if char then
         local hrp = char:FindFirstChild("HumanoidRootPart")
         if hrp then
            for i = 1, 20 do
               hrp.CFrame = hrp.CFrame * CFrame.new(0, 0.1, 0)
               task.wait()
            end
         end
      end
   end,
})

TabMisc:CreateButton({
   Name = "Fling Test (spin rapide)",
   Callback = function()
      local char = LocalPlayer.Character
      if char then
         local hrp = char:FindFirstChild("HumanoidRootPart")
         if hrp then
            local bv = Instance.new("BodyAngularVelocity")
            bv.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
            bv.AngularVelocity = Vector3.new(0, 100, 0)
            bv.Parent = hrp
            task.delay(2, function()
               bv:Destroy()
            end)
         end
      end
   end,
})

TabMisc:CreateButton({
   Name = "Respawn (reset)",
   Callback = function()
      StopFly()
      RemoveESP()
      FlyEnabled = false
      ESPEnabled = false
      SpeedHackEnabled = false
      NoClipEnabled = false
      InfiniteJumpEnabled = false
      TeleportEnabled = false
      AimbotEnabled = false
      LocalPlayer:LoadCharacter()
   end,
})

-- ======================== CLEANUP ON RESPAWN ========================
LocalPlayer.CharacterAdded:Connect(function(char)
   task.wait(1)
   if NoClipEnabled then
      NoClipConnection = RunService.Stepped:Connect(function()
         local c = LocalPlayer.Character
         if c then
            for _, part in pairs(c:GetDescendants()) do
               if part:IsA("BasePart") then
                  part.CanCollide = false
               end
            end
         end
      end)
   end
   if ESPEnabled then
      CreateESP()
   end
end)
