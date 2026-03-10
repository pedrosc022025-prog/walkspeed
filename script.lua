-- Criação da GUI principal
local screenGui = Instance.new("ScreenGui")
screenGui.Name = "SpeedController"
screenGui.ResetOnSpawn = false
screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

-- Tenta colocar no PlayerGui ou CoreGui para maior compatibilidade em mobile
local player = game.Players.LocalPlayer
if player and player.PlayerGui then
    screenGui.Parent = player.PlayerGui
else
    screenGui.Parent = game:GetService("CoreGui")
end

-- Frame principal com fundo semi-transparente
local mainFrame = Instance.new("Frame")
mainFrame.Size = UDim2.new(0, 140, 0, 60)
mainFrame.Position = UDim2.new(0.02, 0, 0.45, 0) -- Mais pra cima, próximo à metade da tela
mainFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
mainFrame.BackgroundTransparency = 0.2
mainFrame.BorderSizePixel = 2
mainFrame.BorderColor3 = Color3.fromRGB(0, 255, 255)
mainFrame.Parent = screenGui

-- Arredondamento das bordas
local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 10)
corner.Parent = mainFrame

-- Layout para organizar os botões horizontalmente
local layout = Instance.new("UIListLayout")
layout.FillDirection = Enum.FillDirection.Horizontal
layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
layout.VerticalAlignment = Enum.VerticalAlignment.Center
layout.Padding = UDim.new(0, 10)
layout.Parent = mainFrame

-- Padding interno
local padding = Instance.new("UIPadding")
padding.PaddingLeft = UDim.new(0, 10)
padding.PaddingRight = UDim.new(0, 10)
padding.PaddingTop = UDim.new(0, 5)
padding.PaddingBottom = UDim.new(0, 5)
padding.Parent = mainFrame

-- Função para criar botões estilizados (sem mudar de cor ao clicar)
local function createButton(text, color)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(0, 50, 0, 40)
    button.Text = text
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextScaled = true
    button.BackgroundColor3 = color
    button.BorderSizePixel = 2
    button.BorderColor3 = Color3.fromRGB(0, 200, 200)
    button.AutoButtonColor = false -- Desativa a mudança automática de cor ao clicar
    
    -- Arredondamento do botão
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 8)
    btnCorner.Parent = button
    
    return button
end

-- Criando os botões
local plusButton = createButton("+", Color3.fromRGB(0, 170, 0))
local minusButton = createButton("-", Color3.fromRGB(170, 0, 0))

plusButton.Parent = mainFrame
minusButton.Parent = mainFrame

-- Variáveis de controle
local defaultSpeed = 16
local minSpeed = 16
local currentSpeed = defaultSpeed

-- Função para obter o Humanoid atual
local function getHumanoid()
    local player = game.Players.LocalPlayer
    if player and player.Character then
        return player.Character:FindFirstChildOfClass("Humanoid")
    end
    return nil
end

-- Função para aplicar a velocidade de forma segura
local function setWalkSpeed(speed)
    local humanoid = getHumanoid()
    if humanoid then
        -- Garante que não ultrapasse o mínimo
        if speed < minSpeed then
            speed = minSpeed
        end
        currentSpeed = speed
        humanoid.WalkSpeed = currentSpeed
    end
end

-- Conexão dos botões com tratamento para touch
plusButton.MouseButton1Click:Connect(function()
    setWalkSpeed(currentSpeed + 5)
end)

minusButton.MouseButton1Click:Connect(function()
    setWalkSpeed(currentSpeed - 5)
end)

-- Suporte para Mobile (TouchTap)
plusButton.TouchTap:Connect(function()
    setWalkSpeed(currentSpeed + 5)
end)

minusButton.TouchTap:Connect(function()
    setWalkSpeed(currentSpeed - 5)
end)

-- Atualiza quando o personagem spawnar (importante para mobile)
game.Players.LocalPlayer.CharacterAdded:Connect(function(character)
    -- Aguarda o Humanoid carregar
    local humanoid = character:WaitForChild("Humanoid")
    if humanoid then
        humanoid.WalkSpeed = currentSpeed -- Mantém a velocidade atual ao trocar de personagem
    end
end)

-- Aplica a velocidade inicial assim que possível
local function tryApplyInitialSpeed()
    local humanoid = getHumanoid()
    if humanoid then
        humanoid.WalkSpeed = defaultSpeed
    else
        -- Se não tiver personagem, aguarda
        game.Players.LocalPlayer.CharacterAdded:Connect(function(character)
            character:WaitForChild("Humanoid").WalkSpeed = defaultSpeed
        end)
    end
end

tryApplyInitialSpeed()
