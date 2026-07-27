-- 1. On charge la bibliothèque d'interface (Orion)
local OrionLib = loadstring(game:HttpGet(('https://raw.githubusercontent.com/shlexware/Orion/main/source')))()

-- 2. On crée la fenêtre principale
local Window = OrionLib:MakeWindow({Name = "Mon Menu", HidePremium = false, SaveConfig = false, IntroText = "Chargement..."})

-- 3. On ajoute un onglet
local Tab = Window:MakeTab({
	Name = "Fonctions",
	Icon = "rbxassetid://4483345998",
	PremiumOnly = false
})

-- 4. On ajoute des éléments dans l'onglet (Boutons, Toggles, etc.)
Tab:AddButton({
	Name = "Bouton de test",
	Callback = function()
      	print("Le bouton a été cliqué !")
        -- Ton code s'exécute ici
  	end    
})

Tab:AddToggle({
	Name = "Option activable",
	Default = false,
	Callback = function(Value)
		print("L'option est sur :", Value)
        -- Ton code pour activer/désactiver quelque chose ici
	end    
})

-- 5. On initialise l'interface
OrionLib:Init()
