local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
   Name = "Mon Cheat",
   LoadingTitle = "Chargement...",
   LoadingSubtitle = "par Noham",
})

local Tab = Window:CreateTab("Fonctions")

Tab:CreateButton({
   Name = "Bouton Test",
   Callback = function()
      print("Ça marche !")
   end,
})
