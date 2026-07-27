local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Anti-Cheat Tester",
   LoadingTitle = "Chargement...",
   LoadingSubtitle = "par Noham",
})

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

local ESPEnabled = false
local FlyEnabled = false
local FlySpeed = 50
local SpeedHackEnabled = false
local WalkSpeed = 50
local NoClipEnabled = false
local InfiniteJumpEnabled = false
local TeleportEnabled = false
local AimbotEnabled = false

local ActiveConnections = {}
local ESPObjects = {}

local function CleanConnections(tag)
   if tag then
      if ActiveConnections[tag] then
         ActiveConnections[tag]:Disconnect()
         ActiveConnections[tag] = nil
      end
   else
      for k, v in pairs(ActiveConnections) do
         v:Disconnect()
      end
      ActiveConnections = {}
   end
end

-- ======================== ESP ========================
local function CreatePlayerESP(player)
   if player == LocalPlayer then return end
   local function Setup(char)
      if not char then return end
      task.wait(1)

      local head = char:WaitForChild("Head", 5)
      if not head then return end

      if ESPObjects[player] then
         pcall(function() ESPObjects[player]:Destroy() end)
         ESPObjects[player] = nil
      end

      local bb = Instance.new("BillboardGui")
      bb.Name = "ACEESP"
      bb.Adornee = head
      bb.Size = UDim2.new(0, 200, 0, 50)
      bb.StudsOffset = Vector3.new(0, 2.5, 0)
      bb.AlwaysOnTop = true
      bb.LightInfluence = 0
      bb.MaxDistance = 5000
      bb.Parent = head

      local frame = Instance.new("Frame")
      frame.Size = UDim2.new(1, 0, 1, 0)
      frame.BackgroundColor3 = Color3.fromRGB(255, 0, 0)
      frame.BackgroundTransparency = 0.4
      frame.BorderSizePixel = 0
      frame.Parent = bb

      local corner = Instance.new("UICorner")
      corner.CornerRadius = UDim.new(0, 6)
      corner.Parent = frame

      local nameLabel = Instance.new("TextLabel")
      nameLabel.Size = UDim2.new(1, 0, 0.5, 0)
      nameLabel.BackgroundTransparency = 1
      nameLabel.Text = player.Name
      nameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
      nameLabel.TextScaled = true
      nameLabel.Font = Enum.Font.GothamBold
      nameLabel.TextStrokeTransparency = 0
      nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
      nameLabel.Parent = frame

      local distLabel = Instance.new("TextLabel")
      distLabel.Size = UDim2.new(1, 0, 0.5, 0)
      distLabel.Position = UDim2.new(0, 0, 0.5, 0)
      distLabel.BackgroundTransparency = 1
      distLabel.Text = ""
      distLabel.TextColor3 = Color3.fromRGB(255, 255, 0)
      distLabel.TextScaled = true
      distLabel.Font = Enum.Font.Gotham
      distLabel.TextStrokeTransparency = 0
      distLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
      distLabel.Parent = frame

      ESPObjects[player] = bb
   end

   if player.Character then
      Setup(player.Character)
   end
   player.CharacterAdded:Connect(Setup)
end

local function RemoveAllESP()
   for player, bb in pairs(ESPObjects) do
      pcall(function() bb:Destroy() end)
   end
   ESPObjects = {}
end

local function RefreshAllESP()
   RemoveAllESP()
   if not ESPEnabled then return end
   for _, player in pairs(Players:GetPlayers()) do
      CreatePlayerESP(player)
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
         RefreshAllESP()
         ActiveConnections["ESPUpdate"] = RunService.RenderStepped:Connect(function()
            if not ESPEnabled then return end
            local myChar = LocalPlayer.Character
            local myHRP = myChar and myChar:FindFirstChild("HumanoidRootPart")
            if not myHRP then return end
            for player, bb in pairs(ESPObjects) do
               if player.Character and bb and bb.Parent then
                  local hrp = player.Character:FindFirstChild("HumanoidRootPart")
                  if hrp then
                     local dist = math.floor((myHRP.Position - hrp.Position).Magnitude)
                     local frame = bb:FindFirstChildOfClass("Frame")
                     if frame then
                        local labels = frame:GetChildren()
                        if #labels >= 2 then
                           labels[2].Text = dist .. "m"
                        end
                     end
                  end
               end
            end
         end)
      else
         CleanConnections("ESPUpdate")
         RemoveAllESP()
      end
   end,
})

ESPTab:CreateButton({
   Name = "Refresh ESP",
   Callback = function()
      RefreshAllESP()
   end,
})

for _, player in pairs(Players:GetPlayers()) do
   if ESPEnabled then
      CreatePlayerESP(player)
   end
end

Players.PlayerAdded:Connect(function(player)
   if ESPEnabled then
      CreatePlayerESP(player)
   end
end)

Players.PlayerRemoving:Connect(function(player)
   if ESPObjects[player] then
      pcall(function() ESPObjects[player]:Destroy() end)
      ESPObjects[player] = nil
   end
end)

-- ======================== FLY ========================
local TabFly = Window:CreateTab("Fly")

local function StartFly()
   local char = LocalPlayer.Character
   if not char then return end
   local hrp = char:FindFirstChild("HumanoidRootPart")
   local hum = char:FindFirstChildOfClass("Humanoid")
   if not hrp or not hum then return end

   hum.PlatformStand = true

   ActiveConnections["Fly"] = RunService.RenderStepped:Connect(function()
      if not FlyEnabled then return end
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
      if dir.Magnitude > 0 then
         hrp.CFrame = hrp.CFrame + dir.Unit * FlySpeed * RunService.RenderStepped:Wait()
      end
      hrp.CFrame = CFrame.new(hrp.CFrame.Position, hrp.CFrame.Position + camCF.LookVector)
   end)
end

local function StopFly()
   CleanConnections("Fly")
   local char = LocalPlayer.Character
   if char then
      local hum = char:FindFirstChildOfClass("Humanoid")
      if hum then
         hum.PlatformStand = false
      end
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

local function ApplySpeed()
   if not SpeedHackEnabled then return end
   local char = LocalPlayer.Character
   if not char then return end
   local hum = char:FindFirstChildOfClass("Humanoid")
   if not hum then return end
   hum.WalkSpeed = WalkSpeed
   hum.JumpPower = WalkSpeed * 1.2
   hum.JumpHeight = WalkSpeed * 0.15
end

TabSpeed:CreateToggle({
   Name = "Activer SpeedHack",
   CurrentValue = false,
   Flag = "SpeedToggle",
   Callback = function(value)
      SpeedHackEnabled = value
      if value then
         ActiveConnections["Speed"] = RunService.Heartbeat:Connect(function()
            ApplySpeed()
         end)
         ApplySpeed()
      else
         CleanConnections("Speed")
         local char = LocalPlayer.Character
         if char then
            local hum = char:FindFirstChildOfClass("Humanoid")
            if hum then
               hum.WalkSpeed = 16
               hum.JumpPower = 50
               hum.JumpHeight = 7.2
            end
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
      ApplySpeed()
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

LocalPlayer.CharacterAdded:Connect(function()
   task.wait(0.5)
   ApplySpeed()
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
         ActiveConnections["NoClip"] = RunService.Stepped:Connect(function()
            local char = LocalPlayer.Character
            if char then
               for _, part in pairs(char:GetDescendants()) do
                  if part:IsA("BasePart") then
                     part.CanCollide = false
                  end
               end
               local hrp = char:FindFirstChild("HumanoidRootPart")
               if hrp then
                  hrp.Velocity = Vector3.new(hrp.Velocity.X, 0, hrp.Velocity.Z)
               end
            end
         end)
      else
         CleanConnections("NoClip")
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
   if not InfiniteJumpEnabled then return end
   local char = LocalPlayer.Character
   if not char then return end
   local hrp = char:FindFirstChild("HumanoidRootPart")
   local hum = char:FindFirstChildOfClass("Humanoid")
   if not hrp or not hum then return end

   hum:ChangeState(Enum.HumanoidStateType.Jumping)
   hrp.Velocity = Vector3.new(hrp.Velocity.X, hum.JumpPower, hrp.Velocity.Z)
end)

UserInputService.InputBegan:Connect(function(input, gpe)
   if gpe then return end
   if input.KeyCode == Enum.KeyCode.Space and InfiniteJumpEnabled then
      local char = LocalPlayer.Character
      if char then
         local hum = char:FindFirstChildOfClass("Humanoid")
         if hum then
            hum:ChangeState(Enum.HumanoidStateType.Jumping)
         end
      end
   end
end)

-- ======================== TELEPORT ========================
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
         hrp.CFrame = closest.CFrame
      end
   end,
})

UserInputService.InputBegan:Connect(function(input, gpe)
   if gpe then return end
   if input.UserInputType == Enum.UserInputType.MouseButton1 and TeleportEnabled then
      local char = LocalPlayer.Character
      if not char then return end
      local hrp = char:FindFirstChild("HumanoidRootPart")
      if not hrp then return end

      local unitRay = Camera:ScreenPointToRay(UserInputService:GetMouseLocation().X, UserInputService:GetMouseLocation().Y)
      local raycastParams = RaycastParams.new()
      raycastParams.FilterType = Enum.RaycastFilterType.Exclude
      raycastParams.FilterDescendantsInstances = {char}

      local result = workspace:Raycast(unitRay.Origin, unitRay.Direction * 1000, raycastParams)
      if result then
         hrp.CFrame = CFrame.new(result.Position + Vector3.new(0, 3, 0))
      else
         hrp.CFrame = CFrame.new(unitRay.Origin + unitRay.Direction * 100)
      end
   end
end)

-- ======================== AIMBOT ========================
local TabAimbot = Window:CreateTab("Aimbot")

local AimbotFOV = 150
local AimbotPart = "Head"

TabAimbot:CreateToggle({
   Name = "Activer Aimbot (hold RightClick)",
   CurrentValue = false,
   Flag = "AimbotToggle",
   Callback = function(value)
      AimbotEnabled = value
      if value then
         ActiveConnections["Aimbot"] = RunService.RenderStepped:Connect(function()
            if not AimbotEnabled then return end
            if not UserInputService:IsMouseButtonPressed(Enum.UserInputType.MouseButton2) then return end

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
         end)
      else
         CleanConnections("Aimbot")
      end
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
   Options = {"Head", "HumanoidRootPart", "UpperTorso"},
   CurrentOption = {"Head"},
   Flag = "AimbotPart",
   Callback = function(value)
      AimbotPart = value[1]
   end,
})

TabAimbot:CreateButton({
   Name = "Lock une seule fois",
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

-- ======================== MISC ========================
local TabMisc = Window:CreateTab("Misc")

TabMisc:CreateButton({
   Name = "Fling Test (spin rapide)",
   Callback = function()
      local char = LocalPlayer.Character
      if not char then return end
      local hrp = char:FindFirstChild("HumanoidRootPart")
      if not hrp then return end

      local bv = Instance.new("BodyAngularVelocity")
      bv.Name = "FlingSpin"
      bv.MaxTorque = Vector3.new(math.huge, math.huge, math.huge)
      bv.AngularVelocity = Vector3.new(0, 100, 0)
      bv.P = 1000000
      bv.Parent = hrp
      task.delay(2, function()
         if bv then bv:Destroy() end
      end)
   end,
})

TabMisc:CreateButton({
   Name = "Position Spam (fake lag test)",
   Callback = function()
      task.spawn(function()
         for i = 1, 30 do
            local char = LocalPlayer.Character
            if not char then break end
            local hrp = char:FindFirstChild("HumanoidRootPart")
            if not hrp then break end
            hrp.CFrame = hrp.CFrame * CFrame.new(0, 0.1, 0)
            RunService.RenderStepped:Wait()
         end
      end)
   end,
})

TabMisc:CreateButton({
   Name = "Respawn (reset tout)",
   Callback = function()
      FlyEnabled = false
      ESPEnabled = false
      SpeedHackEnabled = false
      NoClipEnabled = false
      InfiniteJumpEnabled = false
      TeleportEnabled = false
      AimbotEnabled = false
      CleanConnections()
      RemoveAllESP()
      local char = LocalPlayer.Character
      if char then
         local hum = char:FindFirstChildOfClass("Humanoid")
         if hum then
            hum.WalkSpeed = 16
            hum.JumpPower = 50
            hum.PlatformStand = false
         end
      end
      local ok = pcall(function()
         LocalPlayer:LoadCharacter()
      end)
      if not ok then
         pcall(function()
            LocalPlayer.Character:BreakJoints()
         end)
      end
   end,
})

-- ======================== RESPAWN HANDLER ========================
LocalPlayer.CharacterAdded:Connect(function(char)
   task.wait(1)
   Camera = workspace.CurrentCamera
   if NoClipEnabled then
      ActiveConnections["NoClip"] = RunService.Stepped:Connect(function()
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
      RefreshAllESP()
   end
   if SpeedHackEnabled then
      ApplySpeed()
   end
   if FlyEnabled then
      StartFly()
   end
end)
