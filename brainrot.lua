-- Serviços
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- Variável para controle do menu
local menuAberto = false

-- Cria GUI base
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "BrainrotUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = game.CoreGui

-- Tela Loading
local LoadingFrame = Instance.new("Frame", ScreenGui)
LoadingFrame.Size = UDim2.new(1,0,1,0)
LoadingFrame.BackgroundColor3 = Color3.fromRGB(15,15,15)
LoadingFrame.ZIndex = 10

local LoadingLabel = Instance.new("TextLabel", LoadingFrame)
LoadingLabel.Size = UDim2.new(0,300,0,50)
LoadingLabel.Position = UDim2.new(0.5,-150,0.5,-25)
LoadingLabel.BackgroundTransparency = 1
LoadingLabel.TextColor3 = Color3.new(1,1,1)
LoadingLabel.Font = Enum.Font.SourceSansBold
LoadingLabel.TextSize = 32
LoadingLabel.Text = "Carregando"

-- Animação dos pontos do "Carregando..."
coroutine.wrap(function()
    local dots = 0
    while LoadingFrame.Parent do
        dots = (dots + 1) % 4
        LoadingLabel.Text = "Carregando" .. string.rep(".", dots)
        wait(0.5)
    end
end)()

-- Função para fazer fade out do loading
local function fadeOutLoading()
    local tween = TweenService:Create(LoadingFrame, TweenInfo.new(1), {BackgroundTransparency = 1})
    tween:Play()
    tween.Completed:Wait()
    LoadingFrame:Destroy()
end

-- Criar menu principal (começa invisível)
local menuFrame

local function criarBotao(texto, posY, parent, callback)
    local btn = Instance.new("TextButton", parent)
    btn.Size = UDim2.new(0, 180, 0, 40)
    btn.Position = UDim2.new(0, 20, 0, posY)
    btn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    btn.BorderSizePixel = 0
    btn.TextColor3 = Color3.new(1, 1, 1)
    btn.Font = Enum.Font.SourceSansSemibold
    btn.TextSize = 20
    btn.Text = texto
    btn.AutoButtonColor = false

    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(70,70,70)}):Play()
    end)
    btn.MouseLeave:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.3), {BackgroundColor3 = Color3.fromRGB(50,50,50)}):Play()
    end)

    btn.MouseButton1Click:Connect(callback)
    return btn
end

local function criarMenu()
    menuFrame = Instance.new("Frame", ScreenGui)
    menuFrame.Size = UDim2.new(0, 220, 0, 300)
    menuFrame.Position = UDim2.new(0, 50, 0, 100)
    menuFrame.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    menuFrame.BorderSizePixel = 0
    menuFrame.AnchorPoint = Vector2.new(0,0)
    menuFrame.ClipsDescendants = true
    menuFrame.Visible = false -- começa invisível

    -- Título
    local titulo = Instance.new("TextLabel", menuFrame)
    titulo.Size = UDim2.new(1, 0, 0, 50)
    titulo.BackgroundTransparency = 1
    titulo.TextColor3 = Color3.new(1, 1, 1)
    titulo.Font = Enum.Font.SourceSansBold
    titulo.TextSize = 24
    titulo.Text = "Brainrot GUI"
    titulo.TextStrokeTransparency = 0.7

    -- Botões principais
    criarBotao("Super Jump", 60, menuFrame, function()
        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.JumpPower = 120
            print("Super Jump ativado!")
        end
    end)

    criarBotao("Speed Boost", 110, menuFrame, function()
        local humanoid = LocalPlayer.Character and LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.WalkSpeed = 40
            print("Speed Boost ativado!")
        end
    end)

    criarBotao("Fly (Toggle)", 160, menuFrame, function()
        toggleFly()
    end)

    criarBotao("Roubar Brainrot", 210, menuFrame, function()
        roubarBrainrot()
    end)

    criarBotao("Desativar Fly", 260, menuFrame, function()
        desativarFly()
    end)
end

-- Função para alternar menu (abrir/fechar)
local function toggleMenu()
    menuAberto = not menuAberto
    if menuFrame then
        menuFrame.Visible = menuAberto
    end
end

-- Tecla para abrir/fechar menu no PC (tecla M)
UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.M then
        toggleMenu()
    end
end)

-- Ícone para abrir/fechar menu no Mobile
local iconButton = Instance.new("ImageButton", ScreenGui)
iconButton.Size = UDim2.new(0, 50, 0, 50)
iconButton.Position = UDim2.new(0, 10, 0, 10)
iconButton.BackgroundTransparency = 1
iconButton.Image = "rbxassetid://6031094673" -- Ícone que pode trocar para outro assetid
iconButton.ZIndex = 100

iconButton.MouseButton1Click:Connect(function()
    toggleMenu()
end)

-- Fly toggle e funções
local flying = false
local flySpeed = 80
local flyConnection

function ativarFly()
    local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()
    local HumanoidRootPart = Character:WaitForChild("HumanoidRootPart")

    local bodyGyro = Instance.new("BodyGyro")
    bodyGyro.P = 9e4
    bodyGyro.MaxTorque = Vector3.new(9e9, 9e9, 9e9)
    bodyGyro.CFrame = HumanoidRootPart.CFrame
    bodyGyro.Parent = HumanoidRootPart

    local bodyVelocity = Instance.new("BodyVelocity")
    bodyVelocity.Velocity = Vector3.new(0, 0, 0)
    bodyVelocity.MaxForce = Vector3.new(9e9, 9e9, 9e9)
    bodyVelocity.Parent = HumanoidRootPart

    flying = true

    flyConnection = RunService.RenderStepped:Connect(function()
        local camera = workspace.CurrentCamera
        local moveDirection = Vector3.new()

        if UserInputService:IsKeyDown(Enum.KeyCode.W) then
            moveDirection = moveDirection + camera.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then
            moveDirection = moveDirection - camera.CFrame.LookVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then
            moveDirection = moveDirection - camera.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then
            moveDirection = moveDirection + camera.CFrame.RightVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.Space) then
            moveDirection = moveDirection + camera.CFrame.UpVector
        end
        if UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) then
            moveDirection = moveDirection - camera.CFrame.UpVector
        end

        if moveDirection.Magnitude > 0 then
            bodyVelocity.Velocity = moveDirection.Unit * flySpeed
        else
            bodyVelocity.Velocity = Vector3.new(0,0,0)
        end

        bodyGyro.CFrame = camera.CFrame
    end)
end

function desativarFly()
    flying = false
    local Character = LocalPlayer.Character
    if Character then
        local root = Character:FindFirstChild("HumanoidRootPart")
        if root then
            for _, v in pairs(root:GetChildren()) do
                if v:IsA("BodyGyro") or v:IsA("BodyVelocity") then
                    v:Destroy()
                end
            end
        end
    end
    if flyConnection then
        flyConnection:Disconnect()
        flyConnection = nil
    end
end

function toggleFly()
    if flying then
        desativarFly()
        print("Fly desativado")
    else
        ativarFly()
        print("Fly ativado")
    end
end

-- Função roubar brainrot (simplificada)
local basePosition = Vector3.new(0,10,0) -- Altere para a posição da sua base

function roubarBrainrot()
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
        print("Personagem ou HumanoidRootPart não encontrado!")
        return
    end

    for _, obj in ipairs(workspace:GetDescendants()) do
        if obj:IsA("Tool") or obj:IsA("Model") then
            if string.find(string.lower(obj.Name), "brainrot") then
                local handle = obj:FindFirstChild("Handle") or obj:FindFirstChildWhichIsA("BasePart")
                if handle then
                    firetouchinterest(LocalPlayer.Character.HumanoidRootPart, handle, 0)
                    firetouchinterest(LocalPlayer.Character.HumanoidRootPart, handle, 1)
                    print("Brainrot coletado: " .. obj.Name)
                    wait(0.5)
                    LocalPlayer.Character:MoveTo(basePosition)
                    print("Teleportado para base")
                    break
                end
            end
        end
    end
end

-- Iniciar carregamento e depois criar menu
delay(3, function()
    fadeOutLoading()
    criarMenu()
end)
