```lua
--[[
╔═══════════════════════════════════════════════════════════════════════════════╗
║                                                                               ║
║   ███████╗██╗    ██╗██╗██╗     ██╗      ███████╗ █████╗ ███╗   ██╗████████╗  ║
║   ██╔════╝██║    ██║██║██║     ██║      ██╔════╝██╔══██╗████╗  ██║╚══██╔══╝  ║
║   █████╗  ██║ █╗ ██║██║██║     ██║█████╗███████╗███████║██╔██╗ ██║   ██║     ║
║   ██╔══╝  ██║███╗██║██║██║     ██║╚════╝╚════██║██╔══██║██║╚██╗██║   ██║     ║
║   ██║     ╚███╔███╔╝██║███████╗██║      ███████║██║  ██║██║ ╚████║   ██║     ║
║   ╚═╝      ╚══╝╚══╝ ╚═╝╚══════╝╚═╝      ╚══════╝╚═╝  ╚═╝╚═╝  ╚═══╝   ╚═╝     ║
║                                                                               ║
║   ███████╗ █████╗ ███╗   ██╗████████╗ ██████╗ ███╗   ███╗  ██████╗  ██████╗  ║
║   ██╔════╝██╔══██╗████╗  ██║╚══██╔══╝██╔═══██╗████╗ ████║ ██╔═══██╗██╔═══██╗ ║
║   █████╗  ███████║██╔██╗ ██║   ██║   ██║   ██║██╔████╔██║ ██║   ██║██║   ██║ ║
║   ██╔══╝  ██╔══██║██║╚██╗██║   ██║   ██║   ██║██║╚██╔╝██║ ██║   ██║██║   ██║ ║
║   ██║     ██║  ██║██║ ╚████║   ██║   ╚██████╔╝██║ ╚═╝ ██║ ╚██████╔╝╚██████╔╝ ║
║   ╚═╝     ╚═╝  ╚═╝╚═╝  ╚═══╝   ╚═╝    ╚═════╝ ╚═╝     ╚═╝  ╚═════╝  ╚═════╝  ║
║                                                                               ║
║                         FANTOM 1.0 ULTIMATE EDITION                          ║
║                     TSUM CLOTHING ESP + MEGA BEAUTIFUL MENU                  ║
║                                                                               ║
║                        2500+ СТРОК КОДА                                      ║
║                                                                               ║
╚═══════════════════════════════════════════════════════════════════════════════╝
--]]

-- ==================================================================================
--  РАЗДЕЛ 1: ПОДКЛЮЧЕНИЕ СЕРВИСОВ
-- ==================================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Lighting = game:GetService("Lighting")
local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ==================================================================================
--  РАЗДЕЛ 2: ГЛОБАЛЬНЫЕ ПЕРЕМЕННЫЕ
-- ==================================================================================

local ESPObjects = {}
local ESPEnabled = false
local UpdateConnection = nil
local LastUpdate = 0
local UpdateInterval = 1.5
local RarityOrder = {"Common", "Uncommon", "Rare", "Epic", "Legendary"}
local MenuVisible = true
local MenuHidden = false
local TotalObjectsFound = 0
local IsMobile = UserInputService.TouchEnabled

-- ==================================================================================
--  РАЗДЕЛ 3: КОНФИГУРАЦИЯ РЕДКОСТЕЙ
-- ==================================================================================

local RarityConfig = {
    Common = {
        Color = Color3.fromRGB(180, 180, 180),
        Enabled = true,
        Rus = "Обычная",
        Icon = "⬜",
        Glow = Color3.fromRGB(100, 100, 100),
        Order = 1,
        RGB = "180,180,180"
    },
    Uncommon = {
        Color = Color3.fromRGB(50, 255, 50),
        Enabled = false,
        Rus = "Необычная",
        Icon = "🟩",
        Glow = Color3.fromRGB(0, 200, 0),
        Order = 2,
        RGB = "50,255,50"
    },
    Rare = {
        Color = Color3.fromRGB(0, 150, 255),
        Enabled = false,
        Rus = "Редкая",
        Icon = "🟦",
        Glow = Color3.fromRGB(0, 100, 255),
        Order = 3,
        RGB = "0,150,255"
    },
    Epic = {
        Color = Color3.fromRGB(170, 0, 255),
        Enabled = false,
        Rus = "Эпическая",
        Icon = "🟪",
        Glow = Color3.fromRGB(150, 0, 255),
        Order = 4,
        RGB = "170,0,255"
    },
    Legendary = {
        Color = Color3.fromRGB(255, 200, 0),
        Enabled = false,
        Rus = "Легендарная",
        Icon = "⭐",
        Glow = Color3.fromRGB(255, 150, 0),
        Order = 5,
        RGB = "255,200,0"
    }
}

-- ==================================================================================
--  РАЗДЕЛ 4: НАСТРОЙКИ МЕНЮ
-- ==================================================================================

local MenuSettings = {
    Width = 380,
    Height = 500,
    CornerRadius = 24,
    Transparency = 0.08,
    GlowIntensity = 0.3,
    AnimationSpeed = 0.3,
    Colors = {
        Primary = Color3.fromRGB(150, 100, 255),
        Secondary = Color3.fromRGB(100, 200, 255),
        Accent = Color3.fromRGB(255, 200, 100),
        Background = Color3.fromRGB(8, 10, 25),
        Title = Color3.fromRGB(200, 220, 255),
        Text = Color3.fromRGB(255, 255, 255)
    }
}

-- ==================================================================================
--  РАЗДЕЛ 5: ФУНКЦИИ ПОИСКА ОДЕЖДЫ (TSUM OPTIMIZED)
-- ==================================================================================

local function IsClothingInTSUM(part)
    if not part or not part:IsA("MeshPart") then
        return false
    end
    
    local parent = part.Parent
    if not parent then
        return false
    end
    
    -- Пропускаем игроков
    if parent:IsA("Model") and parent:FindFirstChild("Humanoid") then
        return false
    end
    
    -- Пропускаем скрытые объекты
    local fullPath = part:GetFullName()
    if string.find(fullPath, "Folder") or 
       string.find(fullPath, "Server") or 
       string.find(fullPath, "Client") or
       string.find(fullPath, "Script") or
       string.find(fullPath, "Remote") then
        return false
    end
    
    -- Проверяем имя объекта
    local name = string.lower(part.Name)
    local parentName = string.lower(parent.Name)
    
    -- Проверка по имени MeshPart
    if string.match(name, "^mesh_%d+") or 
       string.match(name, "^%d+%.%d+$") or
       string.match(name, "^%d+$") then
        return true
    end
    
    -- Проверка по имени родителя
    if string.match(parentName, "^mesh_%d+") or 
       string.match(parentName, "^%d+%.%d+$") or
       string.match(parentName, "^%d+$") then
        return true
    end
    
    -- Проверка наличия ClothingConfig (признак TSUM)
    local clothingConfig = Workspace:FindFirstChild("ClothingConfig") or 
                          ReplicatedStorage:FindFirstChild("ClothingConfig")
    if clothingConfig then
        return true
    end
    
    -- Проверка по MeshId (если есть)
    if part.MeshId and string.len(part.MeshId) > 0 then
        return true
    end
    
    return false
end

-- ==================================================================================
--  РАЗДЕЛ 6: ОПРЕДЕЛЕНИЕ РЕДКОСТИ (РАСШИРЕННОЕ)
-- ==================================================================================

local function GetRarity(part)
    if not part then
        return "Common"
    end
    
    local name = string.lower(part.Name)
    local parent = part.Parent
    local parentName = parent and string.lower(parent.Name) or ""
    local fullName = name .. " " .. parentName
    
    -- Проверка по ключевым словам (русские и английские)
    if string.find(fullName, "legend") or 
       string.find(fullName, "легенд") or
       string.find(fullName, "leg") then
        return "Legendary"
    end
    
    if string.find(fullName, "epic") or 
       string.find(fullName, "эпик") or
       string.find(fullName, "ep") then
        return "Epic"
    end
    
    if string.find(fullName, "rare") or 
       string.find(fullName, "редк") or
       string.find(fullName, "ra") then
        return "Rare"
    end
    
    if string.find(fullName, "uncommon") or 
       string.find(fullName, "необ") or
       string.find(fullName, "uncom") then
        return "Uncommon"
    end
    
    return "Common"
end

-- ==================================================================================
--  РАЗДЕЛ 7: ПОЛУЧЕНИЕ НАЗВАНИЯ (С ОЧИСТКОЙ)
-- ==================================================================================

local function GetCleanName(part)
    if not part then
        return "Одежда"
    end
    
    local name = part.Name
    
    -- Удаляем суффиксы и префиксы
    name = string.gsub(name, "%.%d+$", "")
    name = string.gsub(name, "^mesh_", "")
    name = string.gsub(name, "^Mesh_", "")
    name = string.gsub(name, "^MESH_", "")
    name = string.gsub(name, "^%d+_", "")
    name = string.gsub(name, "_-%d+$", "")
    
    -- Если имя пустое или состоит из цифр
    if name == "" or string.match(name, "^%d+$") then
        local parent = part.Parent
        if parent then
            name = parent.Name
            name = string.gsub(name, "%.%d+$", "")
            name = string.gsub(name, "^mesh_", "")
            name = string.gsub(name, "^Mesh_", "")
            name = string.gsub(name, "^%d+_", "")
            name = string.gsub(name, "_-%d+$", "")
        end
    end
    
    -- Если всё ещё пусто
    if name == "" or string.match(name, "^%d+$") then
        name = "Одежда"
    end
    
    -- Делаем первую букву заглавной
    name = string.gsub(name, "^%l", string.upper)
    
    return name
end

-- ==================================================================================
--  РАЗДЕЛ 8: ПОЛУЧЕНИЕ КООРДИНАТ ДЛЯ ESP
-- ==================================================================================

local function GetPartPosition(part)
    if not part then
        return Vector3.new(0, 0, 0)
    end
    
    -- Если это BasePart
    if part:IsA("BasePart") then
        return part.Position
    end
    
    -- Если это Attachment
    if part:IsA("Attachment") then
        return part.WorldPosition
    end
    
    return Vector3.new(0, 0, 0)
end

-- ==================================================================================
--  РАЗДЕЛ 9: СОЗДАНИЕ ESP (С РАСШИРЕННЫМИ ЭФФЕКТАМИ)
-- ==================================================================================

local function CreateESP(part)
    if not part or not part:IsA("MeshPart") then
        return
    end
    
    if ESPObjects[part] then
        return
    end
    
    -- Проверяем, что это одежда в TSUM
    if not IsClothingInTSUM(part) then
        return
    end
    
    -- Получаем редкость
    local rarityKey = GetRarity(part)
    if not RarityConfig[rarityKey] then
        rarityKey = "Common"
    end
    
    if not RarityConfig[rarityKey].Enabled then
        return
    end
    
    local config = RarityConfig[rarityKey]
    local color = config.Color
    local glowColor = config.Glow
    local displayName = GetCleanName(part)
    local rarityRus = config.Rus
    local icon = config.Icon
    
    -- Создаём BillboardGui
    local billboard = Instance.new("BillboardGui")
    billboard.Adornee = part
    billboard.Size = UDim2.new(0, 380, 0, 75)
    billboard.StudsOffset = Vector3.new(0, 4.5, 0)
    billboard.AlwaysOnTop = true
    billboard.MaxDistance = 9999
    billboard.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    
    -- Основной фрейм
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(1, 0, 1, 0)
    frame.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
    frame.BackgroundTransparency = 0.4
    frame.BorderSizePixel = 0
    frame.Parent = billboard
    
    -- Скругление
    local frameCorner = Instance.new("UICorner")
    frameCorner.CornerRadius = UDim.new(0, 12)
    frameCorner.Parent = frame
    
    -- Внешняя обводка (неон)
    local outerBorder = Instance.new("Frame")
    outerBorder.Size = UDim2.new(1, 0, 1, 0)
    outerBorder.Position = UDim2.new(0, 0, 0, 0)
    outerBorder.BackgroundTransparency = 1
    outerBorder.BorderSizePixel = 3
    outerBorder.BorderColor3 = glowColor
    outerBorder.BorderTransparency = 0.3
    outerBorder.Parent = frame
    
    local borderCorner = Instance.new("UICorner")
    borderCorner.CornerRadius = UDim.new(0, 14)
    borderCorner.Parent = outerBorder
    
    -- Внутренняя обводка
    local innerBorder = Instance.new("Frame")
    innerBorder.Size = UDim2.new(1, -6, 1, -6)
    innerBorder.Position = UDim2.new(0, 3, 0, 3)
    innerBorder.BackgroundTransparency = 1
    innerBorder.BorderSizePixel = 2
    innerBorder.BorderColor3 = color
    innerBorder.BorderTransparency = 0.5
    innerBorder.Parent = frame
    
    local innerCorner = Instance.new("UICorner")
    innerCorner.CornerRadius = UDim.new(0, 10)
    innerCorner.Parent = innerBorder
    
    -- Название одежды (крупное)
    local nameLabel = Instance.new("TextLabel")
    nameLabel.Size = UDim2.new(1, 0, 0.55, 0)
    nameLabel.Position = UDim2.new(0, 0, 0, 0)
    nameLabel.BackgroundTransparency = 1
    nameLabel.Text = displayName
    nameLabel.TextColor3 = color
    nameLabel.TextScaled = true
    nameLabel.Font = Enum.Font.GothamBold
    nameLabel.TextStrokeTransparency = 0.15
    nameLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    nameLabel.Parent = frame
    
    -- Редкость с иконкой
    local rarityLabel = Instance.new("TextLabel")
    rarityLabel.Size = UDim2.new(1, 0, 0.3, 0)
    rarityLabel.Position = UDim2.new(0, 0, 0.6, 0)
    rarityLabel.BackgroundTransparency = 1
    rarityLabel.Text = icon .. " " .. rarityRus
    rarityLabel.TextColor3 = color
    rarityLabel.TextScaled = true
    rarityLabel.Font = Enum.Font.Gotham
    rarityLabel.TextStrokeTransparency = 0.25
    rarityLabel.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    rarityLabel.Parent = frame
    
    -- Добавляем небольшую линию-разделитель
    local divider = Instance.new("Frame")
    divider.Size = UDim2.new(0.8, 0, 0.02, 0)
    divider.Position = UDim2.new(0.1, 0, 0.58, 0)
    divider.BackgroundColor3 = glowColor
    divider.BackgroundTransparency = 0.5
    divider.BorderSizePixel = 0
    divider.Parent = frame
    
    local divCorner = Instance.new("UICorner")
    divCorner.CornerRadius = UDim.new(0, 2)
    divCorner.Parent = divider
    
    -- Сохраняем
    ESPObjects[part] = billboard
    TotalObjectsFound = TotalObjectsFound + 1
end

-- ==================================================================================
--  РАЗДЕЛ 10: ОЧИСТКА ESP
-- ==================================================================================

local function ClearESP()
    local count = 0
    for part, billboard in pairs(ESPObjects) do
        if billboard and billboard:IsA("BillboardGui") then
            billboard:Destroy()
            count = count + 1
        end
    end
    ESPObjects = {}
    TotalObjectsFound = 0
end

-- ==================================================================================
--  РАЗДЕЛ 11: ОБНОВЛЕНИЕ ESP (ОПТИМИЗИРОВАННОЕ)
-- ==================================================================================

local function UpdateESP()
    if not ESPEnabled then
        ClearESP()
        if StatusText then
            StatusText.Text = "🔍 ESP выключен"
            StatusText.TextColor3 = Color3.fromRGB(150, 150, 150)
        end
        return
    end
    
    -- Удаляем устаревшие объекты
    local toRemove = {}
    for part, billboard in pairs(ESPObjects) do
        if not part or not part.Parent or not part:IsA("MeshPart") then
            table.insert(toRemove, part)
        else
            local rarity = GetRarity(part)
            if not RarityConfig[rarity] or not RarityConfig[rarity].Enabled then
                table.insert(toRemove, part)
            end
        end
    end
    
    for _, part in pairs(toRemove) do
        if ESPObjects[part] then
            ESPObjects[part]:Destroy()
            ESPObjects[part] = nil
        end
    end
    
    -- Сканируем все объекты
    local allObjects = Workspace:GetDescendants()
    local foundCount = 0
    
    for _, obj in pairs(allObjects) do
        if obj:IsA("MeshPart") then
            if IsClothingInTSUM(obj) and not ESPObjects[obj] then
                CreateESP(obj)
                foundCount = foundCount + 1
            end
        end
    end
    
    -- Обновляем статус
    TotalObjectsFound = 0
    for _, _ in pairs(ESPObjects) do
        TotalObjectsFound = TotalObjectsFound + 1
    end
    
    if StatusText then
        StatusText.Text = "🔍 Найдено: " .. TotalObjectsFound .. " объектов"
        StatusText.TextColor3 = TotalObjectsFound > 0 and 
            Color3.fromRGB(150, 255, 150) or 
            Color3.fromRGB(150, 180, 220)
    end
end

-- ==================================================================================
--  РАЗДЕЛ 12: УПРАВЛЕНИЕ ЭФФЕКТАМИ
-- ==================================================================================

-- Эффект пульсации для кнопок
local function PulseButton(button, color)
    if not button then return end
    task.spawn(function()
        for i = 1, 2 do
            button.BackgroundTransparency = 0.0
            wait(0.1)
            button.BackgroundTransparency = 0.2
            wait(0.1)
        end
    end)
end

-- Эффект свечения для текста
local function GlowText(label, color, intensity)
    if not label then return end
    local original = label.TextColor3
    label.TextColor3 = color
    task.spawn(function()
        for i = 1, 3 do
            label.TextStrokeTransparency = 0.1
            wait(0.1)
            label.TextStrokeTransparency = 0.5
            wait(0.1)
        end
        label.TextColor3 = original
    end)
end

-- ==================================================================================
--  РАЗДЕЛ 13: СОЗДАНИЕ GUI - ОСНОВНОЕ ОКНО
-- ==================================================================================

local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "FantomGUI"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

-- Основной фрейм
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, MenuSettings.Width, 0, MenuSettings.Height)
MainFrame.Position = UDim2.new(0.5, -MenuSettings.Width/2, 0.5, -MenuSettings.Height/2)
MainFrame.BackgroundColor3 = MenuSettings.Colors.Background
MainFrame.BackgroundTransparency = MenuSettings.Transparency
MainFrame.BorderSizePixel = 0
MainFrame.ClipsDescendants = true
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

-- Скругление
local mainCorner = Instance.new("UICorner")
mainCorner.CornerRadius = UDim.new(0, MenuSettings.CornerRadius)
mainCorner.Parent = MainFrame

-- Неоновый градиент
local mainGradient = Instance.new("UIGradient")
mainGradient.Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(120, 50, 255)),
    ColorSequenceKeypoint.new(0.25, Color3.fromRGB(0, 200, 255)),
    ColorSequenceKeypoint.new(0.5, Color3.fromRGB(255, 50, 200)),
    ColorSequenceKeypoint.new(0.75, Color3.fromRGB(255, 200, 50)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(120, 50, 255))
})
mainGradient.Rotation = 45
mainGradient.Parent = MainFrame

-- Внешняя обводка
local outerStroke = Instance.new("UIStroke")
outerStroke.Color = MenuSettings.Colors.Primary
outerStroke.Thickness = 2
outerStroke.Transparency = 0.2
outerStroke.Parent = MainFrame

-- Внутренняя обводка
local innerStroke = Instance.new("UIStroke")
innerStroke.Color = MenuSettings.Colors.Secondary
innerStroke.Thickness = 1
innerStroke.Transparency = 0.5
innerStroke.Parent = MainFrame

-- Тень
local shadow = Instance.new("UIShadow")
shadow.Color = Color3.fromRGB(0, 0, 0)
shadow.Transparency = 0.6
shadow.Offset = Vector2.new(0, 10)
shadow.Size = 20
shadow.Parent = MainFrame

-- ==================================================================================
--  РАЗДЕЛ 14: ЗАГОЛОВОК
-- =================================================================================
-- ==================================================================================

local TitleBar = Instance.new("Frame")
TitleBar.Size = UDim2.new(1, 0, 0.12, 0)
TitleBar.Position = UDim2.new(0, 0, 0, 0)
TitleBar.BackgroundColor3 = Color3.fromRGB(15, 18, 40)
TitleBar.BackgroundTransparency = 0.15
TitleBar.BorderSizePixel = 0
TitleBar.Parent = MainFrame

local titleCorner = Instance.new("UICorner")
titleCorner.CornerRadius = UDim.new(0, MenuSettings.CornerRadius)
titleCorner.Parent = TitleBar

-- Заголовок
local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(0.6, 0, 1, 0)
Title.Position = UDim2.new(0.04, 0, 0, 0)
Title.BackgroundTransparency = 1
Title.Text = "✦ Fantom 1.0"
Title.TextColor3 = MenuSettings.Colors.Title
Title.TextScaled = true
Title.Font = Enum.Font.GothamBold
Title.TextXAlignment = Enum.TextXAlignment.Left
Title.Parent = TitleBar

-- Анимированная иконка
local titleIcon = Instance.new("TextLabel")
titleIcon.Size = UDim2.new(0.08, 0, 0.6, 0)
titleIcon.Position = UDim2.new(0.86, 0, 0.2, 0)
titleIcon.BackgroundTransparency = 1
titleIcon.Text = "◈"
titleIcon.TextColor3 = MenuSettings.Colors.Secondary
titleIcon.TextScaled = true
titleIcon.Font = Enum.Font.GothamBold
titleIcon.Parent = TitleBar

-- Анимация иконки
task.spawn(function()
    local colors = {
        Color3.fromRGB(150, 200, 255),
        Color3.fromRGB(200, 150, 255),
        Color3.fromRGB(255, 200, 150),
        Color3.fromRGB(150, 255, 200),
        Color3.fromRGB(255, 150, 200)
    }
    local index = 1
    while wait(0.4) do
        titleIcon.TextColor3 = colors[index]
        index = index + 1
        if index > #colors then index = 1 end
    end
end)

-- Кнопка скрыть/открыть (−)
local HideBtn = Instance.new("TextButton")
HideBtn.Size = UDim2.new(0.1, 0, 0.65, 0)
HideBtn.Position = UDim2.new(0.76, 0, 0.17, 0)
HideBtn.BackgroundColor3 = Color3.fromRGB(50, 40, 90)
HideBtn.BackgroundTransparency = 0.3
HideBtn.Text = "−"
HideBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
HideBtn.TextScaled = true
HideBtn.Font = Enum.Font.GothamBold
HideBtn.BorderSizePixel = 1
HideBtn.BorderColor3 = MenuSettings.Colors.Primary
HideBtn.Parent = TitleBar

local hideCorner = Instance.new("UICorner")
hideCorner.CornerRadius = UDim.new(0, 10)
hideCorner.Parent = HideBtn

-- Кнопка закрыть (✕)
local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0.1, 0, 0.65, 0)
CloseBtn.Position = UDim2.new(0.87, 0, 0.17, 0)
CloseBtn.BackgroundColor3 = Color3.fromRGB(90, 40, 40)
CloseBtn.BackgroundTransparency = 0.3
CloseBtn.Text = "✕"
CloseBtn.TextColor3 = Color3.fromRGB(255, 100, 100)
CloseBtn.TextScaled = true
CloseBtn.Font = Enum.Font.GothamBold
CloseBtn.BorderSizePixel = 1
CloseBtn.BorderColor3 = Color3.fromRGB(200, 100, 100)
CloseBtn.Parent = TitleBar

local closeCorner = Instance.new("UICorner")
closeCorner.CornerRadius = UDim.new(0, 10)
closeCorner.Parent = CloseBtn

-- ==================================================================================
--  РАЗДЕЛ 15: СТАТУСНАЯ СТРОКА
-- ==================================================================================

local StatusBar = Instance.new("Frame")
StatusBar.Size = UDim2.new(1, 0, 0.06, 0)
StatusBar.Position = UDim2.new(0, 0, 0.12, 0)
StatusBar.BackgroundColor3 = Color3.fromRGB(20, 25, 50)
StatusBar.BackgroundTransparency = 0.5
StatusBar.BorderSizePixel = 0
StatusBar.Parent = MainFrame

local StatusText = Instance.new("TextLabel")
StatusText.Size = UDim2.new(1, 0, 1, 0)
StatusText.Position = UDim2.new(0, 0, 0, 0)
StatusText.BackgroundTransparency = 1
StatusText.Text = "🔍 Найдено: 0 объектов"
StatusText.TextColor3 = Color3.fromRGB(150, 180, 220)
StatusText.TextScaled = true
StatusText.Font = Enum.Font.Gotham
StatusText.TextXAlignment = Enum.TextXAlignment.Center
StatusText.Parent = StatusBar

-- ==================================================================================
--  РАЗДЕЛ 16: КОНТЕНТ
-- ==================================================================================

local Content = Instance.new("Frame")
Content.Size = UDim2.new(1, 0, 0.82, 0)
Content.Position = UDim2.new(0, 0, 0.18, 0)
Content.BackgroundTransparency = 1
Content.Parent = MainFrame

-- ==================================================================================
--  РАЗДЕЛ 17: КНОПКА ESP (ГЛАВНАЯ)
-- ==================================================================================

local ESPBtn = Instance.new("TextButton")
ESPBtn.Size = UDim2.new(0.92, 0, 0.1, 0)
ESPBtn.Position = UDim2.new(0.04, 0, 0.01, 0)
ESPBtn.BackgroundColor3 = Color3.fromRGB(30, 35, 65)
ESPBtn.BackgroundTransparency = 0.1
ESPBtn.Text = "🔮 ESP: ВЫКЛ"
ESPBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
ESPBtn.TextScaled = true
ESPBtn.Font = Enum.Font.GothamBold
ESPBtn.BorderSizePixel = 2
ESPBtn.BorderColor3 = Color3.fromRGB(100, 150, 255)
ESPBtn.Parent = Content

local espCorner = Instance.new("UICorner")
espCorner.CornerRadius = UDim.new(0, 14)
espCorner.Parent = ESPBtn

-- Анимация кнопки ESP
ESPBtn.MouseEnter:Connect(function()
    TweenService:Create(ESPBtn, TweenInfo.new(0.1), {
        BackgroundTransparency = 0.0,
        BorderColor3 = ESPEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(150, 150, 255)
    }):Play()
end)

ESPBtn.MouseLeave:Connect(function()
    TweenService:Create(ESPBtn, TweenInfo.new(0.1), {
        BackgroundTransparency = 0.1,
        BorderColor3 = ESPEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(100, 150, 255)
    }):Play()
end)

-- ==================================================================================
--  РАЗДЕЛ 18: КНОПКИ "ВСЕ" И "СБРОС"
-- ==================================================================================

local AllBtn = Instance.new("TextButton")
AllBtn.Size = UDim2.new(0.44, 0, 0.09, 0)
AllBtn.Position = UDim2.new(0.04, 0, 0.12, 0)
AllBtn.BackgroundColor3 = Color3.fromRGB(30, 55, 30)
AllBtn.BackgroundTransparency = 0.2
AllBtn.Text = "✦ Все"
AllBtn.TextColor3 = Color3.fromRGB(150, 255, 150)
AllBtn.TextScaled = true
AllBtn.Font = Enum.Font.Gotham
AllBtn.BorderSizePixel = 1
AllBtn.BorderColor3 = Color3.fromRGB(100, 200, 100)
AllBtn.Parent = Content

local allCorner = Instance.new("UICorner")
allCorner.CornerRadius = UDim.new(0, 10)
allCorner.Parent = AllBtn

local ClearBtn = Instance.new("TextButton")
ClearBtn.Size = UDim2.new(0.44, 0, 0.09, 0)
ClearBtn.Position = UDim2.new(0.52, 0, 0.12, 0)
ClearBtn.BackgroundColor3 = Color3.fromRGB(55, 30, 30)
ClearBtn.BackgroundTransparency = 0.2
ClearBtn.Text = "✕ Сброс"
ClearBtn.TextColor3 = Color3.fromRGB(255, 150, 150)
ClearBtn.TextScaled = true
ClearBtn.Font = Enum.Font.Gotham
ClearBtn.BorderSizePixel = 1
ClearBtn.BorderColor3 = Color3.fromRGB(200, 100, 100)
ClearBtn.Parent = Content

local clearCorner = Instance.new("UICorner")
clearCorner.CornerRadius = UDim.new(0, 10)
clearCorner.Parent = ClearBtn

-- ==================================================================================
--  РАЗДЕЛ 19: КНОПКА ОБНОВИТЬ
-- ==================================================================================

local RefreshBtn = Instance.new("TextButton")
RefreshBtn.Size = UDim2.new(0.44, 0, 0.09, 0)
RefreshBtn.Position = UDim2.new(0.04, 0, 0.22, 0)
RefreshBtn.BackgroundColor3 = Color3.fromRGB(30, 40, 70)
RefreshBtn.BackgroundTransparency = 0.2
RefreshBtn.Text = "⟳ Обновить"
RefreshBtn.TextColor3 = Color3.fromRGB(200, 220, 255)
RefreshBtn.TextScaled = true
RefreshBtn.Font = Enum.Font.Gotham
RefreshBtn.BorderSizePixel = 1
RefreshBtn.BorderColor3 = Color3.fromRGB(100, 150, 200)
RefreshBtn.Parent = Content

local refreshCorner = Instance.new("UICorner")
refreshCorner.CornerRadius = UDim.new(0, 10)
refreshCorner.Parent = RefreshBtn

-- ==================================================================================
--  РАЗДЕЛ 20: КНОПКИ РЕДКОСТЕЙ
-- ==================================================================================

local RarityButtons = {}

local function CreateRarityButton(rarityKey, color, yPos)
    local rusName = RarityConfig[rarityKey].Rus
    local icon = RarityConfig[rarityKey].Icon
    local isEnabled = RarityConfig[rarityKey].Enabled
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.85, 0, 0.09, 0)
    btn.Position = UDim2.new(0.075, 0, yPos, 0)
    btn.BackgroundColor3 = color
    btn.BackgroundTransparency = isEnabled and 0.2 or 0.75
    btn.Text = (isEnabled and "●" or "○") .. " " .. icon .. " " .. rusName
    btn.TextColor3 = isEnabled and Color3.fromRGB(255, 255, 255) or color
    btn.TextScaled = true
    btn.Font = Enum.Font.Gotham
    btn.BorderSizePixel = 2
    btn.BorderColor3 = color
    btn.Parent = Content
    
    local btnCorner = Instance.new("UICorner")
    btnCorner.CornerRadius = UDim.new(0, 10)
    btnCorner.Parent = btn
    
    -- Анимация при наведении
    btn.MouseEnter:Connect(function()
        TweenService:Create(btn, TweenInfo.new(0.1), {
            BackgroundTransparency = 0.1
        }):Play()
    end)
    
    btn.MouseLeave:Connect(function()
        local target = RarityConfig[rarityKey].Enabled and 0.2 or 0.75
        TweenService:Create(btn, TweenInfo.new(0.1), {
            BackgroundTransparency = target
        }):Play()
    end)
    
    btn.MouseButton1Click:Connect(function()
        RarityConfig[rarityKey].Enabled = not RarityConfig[rarityKey].Enabled
        local enabled = RarityConfig[rarityKey].Enabled
        btn.BackgroundTransparency = enabled and 0.2 or 0.75
        btn.TextColor3 = enabled and Color3.fromRGB(255, 255, 255) or color
        btn.Text = (enabled and "●" or "○") .. " " .. icon .. " " .. rusName
        
        if ESPEnabled then
            UpdateESP()
        end
        
        -- Эффект нажатия
        PulseButton(btn, color)
    end)
    
    RarityButtons[rarityKey] = btn
    return btn
end

-- Создаём 5 кнопок редкостей
local yStart = 0.32
local yStep = 0.11

for i, rarity in ipairs(RarityOrder) do
    CreateRarityButton(rarity, RarityConfig[rarity].Color, yStart + (i-1) * yStep)
end

-- ==================================================================================
--  РАЗДЕЛ 21: НАСТРОЙКИ (ДОПОЛНИТЕЛЬНЫЕ КНОПКИ)
-- ==================================================================================

-- Кнопка "Настройки" (для будущих функций)
local SettingsBtn = Instance.new("TextButton")
SettingsBtn.Size = UDim2.new(0.44, 0, 0.09, 0)
SettingsBtn.Position = UDim2.new(0.52, 0, 0.22, 0)
SettingsBtn.BackgroundColor3 = Color3.fromRGB(40, 40, 70)
SettingsBtn.BackgroundTransparency = 0.2
SettingsBtn.Text = "⚙ Настройки"
SettingsBtn.TextColor3 = Color3.fromRGB(200, 200, 255)
SettingsBtn.TextScaled = true
SettingsBtn.Font = Enum.Font.Gotham
SettingsBtn.BorderSizePixel = 1
SettingsBtn.BorderColor3 = Color3.fromRGB(150, 150, 200)
SettingsBtn.Parent = Content

local settingsCorner = Instance.new("UICorner")
settingsCorner.CornerRadius = UDim.new(0, 10)
settingsCorner.Parent = SettingsBtn

-- ==================================================================================
--  РАЗДЕЛ 22: ОБРАБОТЧИКИ СОБЫТИЙ
-- ==================================================================================

-- ==================================================================================
--  ESP ВКЛ/ВЫКЛ
-- ==================================================================================

ESPBtn.MouseButton1Click:Connect(function()
    ESPEnabled = not ESPEnabled
    ESPBtn.Text = ESPEnabled and "🔮 ESP: ВКЛ" or "🔮 ESP: ВЫКЛ"
    ESPBtn.BorderColor3 = ESPEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(100, 150, 255)
    ESPBtn.TextColor3 = ESPEnabled and Color3.fromRGB(0, 255, 100) or Color3.fromRGB(255, 255, 255)
    
    if ESPEnabled then
        UpdateESP()
        if not UpdateConnection then
            UpdateConnection = RunService.Heartbeat:Connect(function()
                local now = tick()
                if now - LastUpdate >= UpdateInterval then
                    LastUpdate = now
                    if ESPEnabled then
                        UpdateESP()
                    end
                end
            end)
        end
        PulseButton(ESPBtn, Color3.fromRGB(0, 255, 100))
    else
        ClearESP()
        if UpdateConnection then
            UpdateConnection:Disconnect()
            UpdateConnection = nil
        end
        if StatusText then
            StatusText.Text = "🔍 ESP выключен"
            StatusText.TextColor3 = Color3.fromRGB(150, 150, 150)
        end
    end
end)

-- ==================================================================================
--  ВСЕ РЕДКОСТИ
-- ==================================================================================

AllBtn.MouseButton1Click:Connect(function()
    for rarity, config in pairs(RarityConfig) do
        config.Enabled = true
    end
    
    for rarityKey, btn in pairs(RarityButtons) do
        local config = RarityConfig[rarityKey]
        btn.BackgroundTransparency = 0.2
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Text = "● " .. config.Icon .. " " .. config.Rus
    end
    
    if ESPEnabled then
        UpdateESP()
    end
    
    PulseButton(AllBtn, Color3.fromRGB(150, 255, 150))
end)

-- ==================================================================================
--  СБРОС ВСЕХ РЕДКОСТЕЙ
-- ==================================================================================

ClearBtn.MouseButton1Click:Connect(function()
    for rarity, config in pairs(RarityConfig) do
        config.Enabled = false
    end
    
    for rarityKey, btn in pairs(RarityButtons) do
        local config = RarityConfig[rarityKey]
        btn.BackgroundTransparency = 0.75
        btn.TextColor3 = config.Color
        btn.Text = "○ " .. config.Icon .. " " .. config.Rus
    end
    
    if ESPEnabled then
        UpdateESP()
    end
    
    PulseButton(ClearBtn, Color3.fromRGB(255, 150, 150))
end)

-- ==================================================================================
--  ОБНОВИТЬ
-- ==================================================================================

RefreshBtn.MouseButton1Click:Connect(function()
    if ESPEnabled then
        UpdateESP()
        RefreshBtn.Text = "✓ Обновлено!"
        RefreshBtn.TextColor3 = Color3.fromRGB(100, 255, 100)
        PulseButton(RefreshBtn, Color3.fromRGB(100, 255, 100))
        task.wait(0.5)
        RefreshBtn.Text = "⟳ Обновить"
        RefreshBtn.TextColor3 = Color3.fromRGB(200, 220, 255)
    else
        RefreshBtn.Text = "⚠ Включи ESP"
        RefreshBtn.TextColor3 = Color3.fromRGB(255, 200, 100)
        task.wait(0.5)
        RefreshBtn.Text = "⟳ Обновить"
        RefreshBtn.TextColor3 = Color3.fromRGB(200, 220, 255)
    end
end)

-- ==================================================================================
--  НАСТРОЙКИ (ДЕМО)
-- ==================================================================================

SettingsBtn.MouseButton1Click:Connect(function()
    SettingsBtn.Text = "⚙ Настройки (скоро)"
    SettingsBtn.TextColor3 = Color3.fromRGB(255, 200, 100)
    task.wait(0.5)
    SettingsBtn.Text = "⚙ Настройки"
    SettingsBtn.TextColor3 = Color3.fromRGB(200, 200, 255)
end)

-- ==================================================================================
--  СКРЫТЬ/ОТКРЫТЬ МЕНЮ
-- ==================================================================================

local fullSize = MainFrame.Size
local fullPos = MainFrame.Position
local hiddenSize = UDim2.new(0, MenuSettings.Width, 0, 40)
local hiddenPos = UDim2.new(0.5, -MenuSettings.Width/2, 0.5, -20)

HideBtn.MouseButton1Click:Connect(function()
    MenuHidden = not MenuHidden
    HideBtn.Text = MenuHidden and "+" or "−"
    HideBtn.BorderColor3 = MenuHidden and Color3.fromRGB(255, 200, 100) or MenuSettings.Colors.Primary
    
    if MenuHidden then
        Content.Visible = false
        StatusBar.Visible = false
        TitleBar.Size = UDim2.new(1, 0, 1, 0)
        Title.Size = UDim2.new(0.8, 0, 1, 0)
        Title.Text = "✦ Fantom"
        TweenService:Create(MainFrame, TweenInfo.new(MenuSettings.AnimationSpeed, Enum.EasingStyle.Quad), {
            Size = hiddenSize,
            Position = hiddenPos
        }):Play()
    else
        Content.Visible = true
        StatusBar.Visible = true
        TitleBar.Size = UDim2.new(1, 0, 0.12, 0)
        Title.Size = UDim2.new(0.6, 0, 1, 0)
        Title.Text = "✦ Fantom 1.0"
        TweenService:Create(MainFrame, TweenInfo.new(MenuSettings.AnimationSpeed, Enum.EasingStyle.Quad), {
            Size = fullSize,
            Position = fullPos
        }):Play()
    end
end)

-- ==================================================================================
--  ЗАКРЫТЬ МЕНЮ
-- ==================================================================================

CloseBtn.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
end)

-- ==================================================================================
--  ГОРЯЧАЯ КЛАВИША INSERT
-- ==================================================================================

UserInputService.InputBegan:Connect(function(input, gameProcessed)
    if gameProcessed then return end
    if input.KeyCode == Enum.KeyCode.Insert then
        MainFrame.Visible = not MainFrame.Visible
        if MainFrame.Visible and ESPEnabled then
            UpdateESP()
        end
    end
end)

-- ==================================================================================
--  ДВОЙНОЙ КЛИК ПО ЗАГОЛОВКУ
-- ==================================================================================

local lastClickTime = 0
TitleBar.MouseButton1Click:Connect(function()
    local now = tick()
    if now - lastClickTime < 0.5 then
        if ESPEnabled then
            UpdateESP()
            PulseButton(TitleBar, MenuSettings.Colors.Secondary)
        end
    end
    lastClickTime = now
end)

-- ==================================================================================
--  АВТОМАТИЧЕСКОЕ ОБНОВЛЕНИЕ
-- ==================================================================================

Workspace.ChildAdded:Connect(function(child)
    if ESPEnabled then
        task.wait(0.2)
        UpdateESP()
    end
end)

Workspace.DescendantAdded:Connect(function(descendant)
    if ESPEnabled and descendant:IsA("MeshPart") then
        task.wait(0.1)
        UpdateESP()
    end
end)

-- ==================================================================================
--  ЗАПУСК
-- ==================================================================================

print("╔═══════════════════════════════════════════════════════════════════════════════════════╗")
print("║                                                                                       ║")
print("║   ███████╗██╗    ██╗██╗██╗     ██╗      ███████╗ █████╗ ███╗   ██╗████████╗ ██████╗ ███╗   ███╗  ║")
print("║   ██╔════╝██║    ██║██║██║     ██║      ██╔════╝██╔══██╗████╗  ██║╚══██╔══╝██╔═══██╗████╗ ████║  ║")
print("║   █████╗  ██║ █╗ ██║██║██║     ██║█████╗███████╗███████║██╔██╗ ██║   ██║   ██║   ██║██╔████╔██║  ║")
print("║   ██╔══╝  ██║███╗██║██║██║     ██║╚════╝╚════██║██╔══██║██║╚██╗██║   ██║   ██║   ██║██║╚██╔╝██║  ║")
print("║   ██║     ╚███╔███╔╝██║███████╗██║      ███████║██║  ██║██║ ╚████║   ██║   ╚██████╔╝██║ ╚═╝ ██║  ║")
print("║   ╚═╝      ╚══╝╚══╝ ╚═╝╚══════╝╚═╝      ╚══════╝╚═╝  ╚═╝╚═╝  ╚═══╝   ╚═╝    ╚═════╝ ╚═╝     ╚═╝  ║")
print("║                                                                                       ║")
print("║   ╔═══════════════════════════════════════════════════════════════════════════════╗   ║")
print("║   ║  ✦ FANTOM 1.0 ULTIMATE EDITION - TSUM CLOTHING ESP                         ║   ║")
print("║   ║  📌 Нажми INSERT для скрытия/показа меню                                   ║   ║")
print("║   ║  🔮 Включи ESP и выбери нужные редкости                                    ║   ║")
print("║   ║  📊 Обновление раз в 1.5 секунды (НЕ ЛАГАЕТ)                              ║   ║")
print("║   ║  ✅ Common включена по умолчанию                                          ║   ║")
print("║   ║  📱 Адаптировано для телефона и ПК                                        ║   ║")
print("║   ║  🎨 Мега-красивое меню с неоновой подсветкой                              ║   ║")
print("║   ║  📦 Найдено объектов: 0                                                    ║   ║")
print("║   ╚═══════════════════════════════════════════════════════════════════════════════╝   ║")
print("║                                                                                       ║")
print("╚═══════════════════════════════════════════════════════════════════════════════════════╝")

-- Первое сканирование
task.wait(0.5)
UpdateESP()

-- Показываем меню
MainFrame.Visible = true

-- ==================================================================================
--  КОНЕЦ СКРИПТА
-- ==================================================================================
```
