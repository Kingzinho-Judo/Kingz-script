-- ZERO | Kingz RS🍫 - Ragdoll Soccer (Amethyst UI)
-- Silent Aim, Auto Shoot, Infinite Stamina, Anti-Ragdoll, Auto Poke, Auto Pickup
-- Key fixa: Kingz | Discord: https://discord.gg/Krx4QShqw

-- ============================================================
-- 1. KEY SYSTEM
-- ============================================================
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local DISCORD_URL = "https://discord.gg/Krx4QShqw"
local VALID_KEY = "Kingz"

local function askKey()
    local sg = Instance.new("ScreenGui")
    sg.Name = "KingzRS_Key"
    sg.ResetOnSpawn = false
    sg.IgnoreGuiInset = true
    sg.Parent = game.CoreGui

    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 360, 0, 220)
    frame.Position = UDim2.new(0.5, -180, 0.5, -110)
    frame.BackgroundColor3 = Color3.fromRGB(20, 16, 30)
    frame.BorderSizePixel = 0
    frame.Parent = sg

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 12)
    corner.Parent = frame

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.BackgroundTransparency = 1
    title.Text = "Kingz RS🍫 — Key"
    title.TextColor3 = Color3.fromRGB(200, 150, 255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 18
    title.Parent = frame

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(0.9, 0, 0, 30)
    sub.Position = UDim2.new(0.05, 0, 0, 40)
    sub.BackgroundTransparency = 1
    sub.Text = "Insira a key ou pegue no Discord:"
    sub.TextColor3 = Color3.fromRGB(180, 170, 200)
    sub.Font = Enum.Font.Gotham
    sub.TextSize = 12
    sub.Parent = frame

    local discordBtn = Instance.new("TextButton")
    discordBtn.Size = UDim2.new(0.9, 0, 0, 30)
    discordBtn.Position = UDim2.new(0.05, 0, 0, 75)
    discordBtn.BackgroundColor3 = Color3.fromRGB(88, 101, 242)
    discordBtn.Text = DISCORD_URL
    discordBtn.TextColor3 = Color3.new(1, 1, 1)
    discordBtn.Font = Enum.Font.GothamSemibold
    discordBtn.TextSize = 11
    discordBtn.Parent = frame
    Instance.new("UICorner", discordBtn).CornerRadius = UDim.new(0, 6)
    discordBtn.MouseButton1Click:Connect(function()
        pcall(function() setclipboard(DISCORD_URL) end)
    end)

    local box = Instance.new("TextBox")
    box.Size = UDim2.new(0.9, 0, 0, 36)
    box.Position = UDim2.new(0.05, 0, 0, 115)
    box.BackgroundColor3 = Color3.fromRGB(35, 30, 50)
    box.PlaceholderText = "Digite: Kingz"
    box.Text = ""
    box.TextColor3 = Color3.new(1, 1, 1)
    box.Font = Enum.Font.GothamSemibold
    box.TextSize = 14
    box.Parent = frame
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 6)

    local confirm = Instance.new("TextButton")
    confirm.Size = UDim2.new(0.9, 0, 0, 34)
    confirm.Position = UDim2.new(0.05, 0, 0, 160)
    confirm.BackgroundColor3 = Color3.fromRGB(120, 82, 182)
    confirm.Text = "Confirmar"
    confirm.TextColor3 = Color3.new(1, 1, 1)
    confirm.Font = Enum.Font.GothamBold
    confirm.TextSize = 14
    confirm.Parent = frame
    Instance.new("UICorner", confirm).CornerRadius = UDim.new(0, 6)

    local ok = false
    confirm.MouseButton1Click:Connect(function()
        if box.Text == VALID_KEY then
            ok = true
            sg:Destroy()
        else
            box.Text = ""
            box.PlaceholderText = "Key inválida. Tente: Kingz"
        end
    end)

    while not ok do task.wait(0.1) end
end

askKey()

-- ============================================================
-- 2. CARREGAR AMETHYST UI
-- ============================================================
local Library = loadstring(game:HttpGet("https://raw.githubusercontent.com/J0se-j/My-Lua-Library/refs/heads/main/Booting-the-library.lua"))()

local Window = Library:CreateWindow({
    Name = "Kingz RS🍫",
    LoadingTitle = "Kingz RS🍫",
    LoadingSubtitle = "Ragdoll Soccer",
    ToggleUIKeybind = Enum.KeyCode.K,
})

-- ============================================================
-- 3. UTILITÁRIOS E ESTADO
-- ============================================================
local RunService = game:GetService("RunService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local State = {
    SilentAim        = false,
    AutoShoot        = false,
    AutoShootRange   = 40,
    InfiniteStamina  = false,
    AntiRagdoll      = false,
    AutoPoke         = false,
    PokeRange        = 12,
    AutoPickup       = false,
    PickupRange      = 20,
    AutoTricks       = false,
}

local origFireServer = nil
local hooked = false

-- ============================================================
-- 4. DETECÇÃO DE BOLA, GOL E OPONENTES
-- ============================================================
local function findBall()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and string.find(string.lower(obj.Name), "ball") then
            return obj
        end
    end
    return nil
end

local function findGoal()
    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("BasePart") and (string.find(string.lower(obj.Name), "goal") or string.find(string.lower(obj.Name), "net")) then
            return obj
        end
    end
    return nil
end

local function getNearestOpponent(maxDist)
    local char = LocalPlayer.Character
    local hrp = char and char:FindFirstChild("HumanoidRootPart")
    if not hrp then return nil end
    local best, bestD = nil, maxDist or 50
    for _, plr in ipairs(Players:GetPlayers()) do
        if plr == LocalPlayer then continue end
        local c = plr.Character
        local r = c and c:FindFirstChild("HumanoidRootPart")
        if r then
            local d = (r.Position - hrp.Position).Magnitude
            if d < bestD then bestD = d; best = r end
        end
    end
    return best
end

-- ============================================================
-- 5. SILENT AIM (HOOK NO FIRESERVER)
-- ============================================================
local function installSilentAimHook()
    if hooked then return end
    hooked = true

    local mt = getrawmetatable(game)
    local oldNamecall = mt.__namecall
    setreadonly(mt, false)

    mt.__namecall = newcclosure(function(self, ...)
        local method = getnamecallmethod()
        local args = {...}

        if State.SilentAim and method == "FireServer" then
            -- Redireciona argumentos de direção/posição para o gol
            local goal = findGoal()
            if goal then
                for i, arg in ipairs(args) do
                    if typeof(arg) == "Vector3" then
                        args[i] = goal.Position
                    end
                end
                return oldNamecall(self, unpack(args))
            end
        end

        return oldNamecall(self, ...)
    end)

    setreadonly(mt, true)
end

installSilentAimHook()

-- ============================================================
-- 6. LOOPS DE AUTOMAÇÃO
-- ============================================================
RunService.Heartbeat:Connect(function()
    local char = LocalPlayer.Character
    if not char then return end
    local hum = char:FindFirstChildOfClass("Humanoid")
    local hrp = char:FindFirstChild("HumanoidRootPart")

    -- Infinite Stamina
    if State.InfiniteStamina and hum then
        if hum:GetAttribute("Stamina") then
            hum:SetAttribute("Stamina", 100)
        end
        -- Fallback: se existir um valor de stamina no Humanoid
        pcall(function()
            hum.Stamina = 100
        end)
    end

    -- Anti-Ragdoll
    if State.AntiRagdoll and hum then
        if hum.PlatformStand then
            hum.PlatformStand = false
        end
    end

    -- Auto Poke
    if State.AutoPoke and hrp then
        local opp = getNearestOpponent(State.PokeRange)
        if opp then
            pcall(function()
                -- Tenta ativar a ferramenta de poke (se houver)
                local tool = char:FindFirstChildOfClass("Tool")
                if tool then tool:Activate() end
            end)
        end
    end

    -- Auto Pickup
    if State.AutoPickup and hrp then
        local ball = findBall()
        if ball and (ball.Position - hrp.Position).Magnitude <= State.PickupRange then
            pcall(function()
                hrp.CFrame = CFrame.new(ball.Position + Vector3.new(0, 3, 0))
            end)
        end
    end

    -- Auto Shoot
    if State.AutoShoot and hrp then
        local ball = findBall()
        local goal = findGoal()
        if ball and goal then
            local distToGoal = (ball.Position - goal.Position).Magnitude
            if distToGoal <= State.AutoShootRange then
                pcall(function()
                    -- Tenta chutar: ativa ferramenta ou dispara remote
                    local tool = char:FindFirstChildOfClass("Tool")
                    if tool then tool:Activate() end
                end)
            end
        end
    end
end)

-- ============================================================
-- 7. INTERFACE (AMETHYST UI)
-- ============================================================
local MainTab = Window:CreateTab("Principal", 4483362458)
local MainSection = MainTab:CreateSection("Key & Info")
MainSection:CreateButton({
    Name = "Key: Kingz (válida)",
    Callback = function()
        pcall(function() setclipboard(DISCORD_URL) end)
    end
})

local CombatTab = Window:CreateTab("Combate", 4483362458)
local CombatSection = CombatTab:CreateSection("Silent Aim & Auto Shoot")

CombatSection:CreateButton({
    Name = "[OFF] Silent Aim",
    Callback = function(self)
        State.SilentAim = not State.SilentAim
        self.Name = (State.SilentAim and "[ON] Silent Aim" or "[OFF] Silent Aim")
    end
})

CombatSection:CreateButton({
    Name = "[OFF] Auto Shoot",
    Callback = function(self)
        State.AutoShoot = not State.AutoShoot
        self.Name = (State.AutoShoot and "[ON] Auto Shoot" or "[OFF] Auto Shoot")
    end
})

CombatSection:CreateSlider({
    Name = "Auto Shoot Range",
    Min = 10,
    Max = 100,
    Default = 40,
    Callback = function(v) State.AutoShootRange = v end
})

CombatSection:CreateButton({
    Name = "[OFF] Auto Poke",
    Callback = function(self)
        State.AutoPoke = not State.AutoPoke
        self.Name = (State.AutoPoke and "[ON] Auto Poke" or "[OFF] Auto Poke")
    end
})

CombatSection:CreateSlider({
    Name = "Poke Range",
    Min = 5,
    Max = 30,
    Default = 12,
    Callback = function(v) State.PokeRange = v end
})

local MovementTab = Window:CreateTab("Movimento", 4483362458)
local MovementSection = MovementTab:CreateSection("Stamina & Ragdoll")

MovementSection:CreateButton({
    Name = "[OFF] Infinite Stamina",
    Callback = function(self)
        State.InfiniteStamina = not State.InfiniteStamina
        self.Name = (State.InfiniteStamina and "[ON] Infinite Stamina" or "[OFF] Infinite Stamina")
    end
})

MovementSection:CreateButton({
    Name = "[OFF] Anti-Ragdoll",
    Callback = function(self)
        State.AntiRagdoll = not State.AntiRagdoll
        self.Name = (State.AntiRagdoll and "[ON] Anti-Ragdoll" or "[OFF] Anti-Ragdoll")
    end
})

local ExtraTab = Window:CreateTab("Extras", 4483362458)
local ExtraSection = ExtraTab:CreateSection("Ball & Misc")

ExtraSection:CreateButton({
    Name = "[OFF] Auto Pickup",
    Callback = function(self)
        State.AutoPickup = not State.AutoPickup
        self.Name = (State.AutoPickup and "[ON] Auto Pickup" or "[OFF] Auto Pickup")
    end
})

ExtraSection:CreateSlider({
    Name = "Pickup Range",
    Min = 5,
    Max = 50,
    Default = 20,
    Callback = function(v) State.PickupRange = v end
})

ExtraSection:CreateButton({
    Name = "[OFF] Auto Tricks",
    Callback = function(self)
        State.AutoTricks = not State.AutoTricks
        self.Name = (State.AutoTricks and "[ON] Auto Tricks" or "[OFF] Auto Tricks")
    end
})

-- Notificação final
Library:Notify({
    Title = "Kingz RS🍫",
    Content = "Carregado. Key válida. Pressione K para abrir/fechar a UI.",
    Duration = 5,
})
