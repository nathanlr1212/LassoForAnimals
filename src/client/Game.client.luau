-- A projeção dos animais é local. Os alvos e tempos pertencem ao servidor.
for _, name in { "UI", "RopeVisual", "GameContext", "AnimalVisual", "LassoController" } do
	script.Parent:WaitForChild(name)
end
-- O HUD já equipa o único laço. A mochila padrão intercepta os toques no mirante.
game:GetService("StarterGui"):SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
require(script.Parent.AnimalVisual)
require(script.Parent.LassoController)
require(script.Parent:WaitForChild("RangeVisual"))
require(script.Parent:WaitForChild("Reveal"))
require(script.Parent:WaitForChild("InventoryController"))
require(script.Parent:WaitForChild("ShopController"))
require(script.Parent:WaitForChild("Journal"))
require(script.Parent:WaitForChild("Preferences"))
