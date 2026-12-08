--[[
    LION TOOLKIT
    Archivo unico: LION_TOOLKIT.luau

    Herramientas:
      - Generador de partes
      - Generador de estructuras y obbys
      - Corrector de esquinas (alineacion basica)
      - Unidor de partes (WeldConstraint)
      - Modo manual y generacion automatica

    Uso:
      Ejecuta este LocalScript en un entorno de prueba compatible con Roblox.
      La interfaz se crea en PlayerGui mediante ScreenGui.
      La creacion y modificacion de objetos del mundo se solicita al servidor
      mediante el RemoteEvent "LionToolkitRequest". Para usarlo en un juego
      propio, crea ese RemoteEvent en ReplicatedStorage y agrega un Script de
      servidor que valide las solicitudes antes de crear/modificar objetos.

    Nota:
      Este archivo no instala un plugin nativo de Rustudio. Requiere que
      Rustudio pueda ejecutar LocalScripts y que el proyecto permita la
      comunicacion cliente-servidor indicada abajo.
]]

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local player = Players.LocalPlayer
if not player then
    warn("[LION TOOLKIT] Ejecuta este archivo como LocalScript.")
    return
end

local remote = ReplicatedStorage:FindFirstChild("LionToolkitRequest")
if not remote then
    warn("[LION TOOLKIT] Falta ReplicatedStorage.LionToolkitRequest. La interfaz se abrira, pero las acciones de construccion necesitaran el RemoteEvent y un Script de servidor.")
end

local COLORS = {
    Background = Color3.fromRGB(18, 21, 28),
    Panel = Color3.fromRGB(27, 32, 42),
    Panel2 = Color3.fromRGB(36, 43, 55),
    Green = Color3.fromRGB(75, 220, 135),
    Text = Color3.fromRGB(240, 244, 250),
    Muted = Color3.fromRGB(160, 171, 188),
    Red = Color3.fromRGB(235, 90, 90),
}

local function make(className, props, parent)
    local object = Instance.new(className)
    for key, value in pairs(props or {}) do
        object[key] = value
    end
    object.Parent = parent
    return object
end

local gui = make("ScreenGui", {
    Name = "LionToolkitGui",
    ResetOnSpawn = false,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, player:WaitForChild("PlayerGui"))

local main = make("Frame", {
    Name = "Main",
    Size = UDim2.fromOffset(570, 430),
    Position = UDim2.new(0.5, -285, 0.5, -215),
    BackgroundColor3 = COLORS.Background,
    BorderSizePixel = 0,
}, gui)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, main)
make("UIStroke", {Color = COLORS.Green, Transparency = 0.55, Thickness = 1.5}, main)

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 48),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
}, main)
make("UICorner", {CornerRadius = UDim.new(0, 12)}, top)

make("TextLabel", {
    Size = UDim2.new(1, -100, 1, 0),
    Position = UDim2.fromOffset(16, 0),
    BackgroundTransparency = 1,
    Text = "LION TOOLKIT",
    TextColor3 = COLORS.Green,
    Font = Enum.Font.GothamBold,
    TextSize = 19,
    TextXAlignment = Enum.TextXAlignment.Left,
}, top)

local close = make("TextButton", {
    Size = UDim2.fromOffset(34, 30),
    Position = UDim2.new(1, -44, 0, 9),
    BackgroundColor3 = COLORS.Red,
    Text = "X",
    TextColor3 = Color3.new(1, 1, 1),
    Font = Enum.Font.GothamBold,
    TextSize = 14,
    BorderSizePixel = 0,
}, top)
make("UICorner", {CornerRadius = UDim.new(0, 8)}, close)
close.MouseButton1Click:Connect(function()
    gui:Destroy()
end)

local sidebar = make("Frame", {
    Position = UDim2.fromOffset(12, 60),
    Size = UDim2.fromOffset(145, 355),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
}, main)
make("UICorner", {CornerRadius = UDim.new(0, 9)}, sidebar)

local content = make("Frame", {
    Position = UDim2.fromOffset(169, 60),
    Size = UDim2.fromOffset(389, 355),
    BackgroundColor3 = COLORS.Panel,
    BorderSizePixel = 0,
}, main)
make("UICorner", {CornerRadius = UDim.new(0, 9)}, content)

local pages = {}
local currentPage
local function showPage(name)
    for pageName, page in pairs(pages) do
        page.Visible = (pageName == name)
    end
    currentPage = name
end

local function newPage(name)
    local page = make("ScrollingFrame", {
        Name = name,
        Size = UDim2.new(1, -16, 1, -16),
        Position = UDim2.fromOffset(8, 8),
        BackgroundTransparency = 1,
        BorderSizePixel = 0,
        ScrollBarThickness = 5,
        CanvasSize = UDim2.new(),
        AutomaticCanvasSize = Enum.AutomaticSize.Y,
    }, content)
    make("UIListLayout", {
        Padding = UDim.new(0, 8),
        SortOrder = Enum.SortOrder.LayoutOrder,
    }, page)
    pages[name] = page
    return page
end

local function label(parent, text)
    return make("TextLabel", {
        Size = UDim2.new(1, -4, 0, 28),
        BackgroundTransparency = 1,
        Text = text,
        TextColor3 = COLORS.Text,
        Font = Enum.Font.GothamBold,
        TextSize = 15,
        TextXAlignment = Enum.TextXAlignment.Left,
    }, parent)
end

local function button(parent, text, callback)
    local b = make("TextButton", {
        Size = UDim2.new(1, -4, 0, 36),
        BackgroundColor3 = COLORS.Panel2,
        Text = text,
        TextColor3 = COLORS.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 13,
        BorderSizePixel = 0,
        AutoButtonColor = true,
    }, parent)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, b)
    b.MouseButton1Click:Connect(callback)
    return b
end

local function textBox(parent, placeholder, defaultText)
    local box = make("TextBox", {
        Size = UDim2.new(1, -4, 0, 34),
        BackgroundColor3 = COLORS.Panel2,
        Text = defaultText or "",
        PlaceholderText = placeholder,
        PlaceholderColor3 = COLORS.Muted,
        TextColor3 = COLORS.Text,
        Font = Enum.Font.Gotham,
        TextSize = 13,
        ClearTextOnFocus = false,
        BorderSizePixel = 0,
    }, parent)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, box)
    return box
end

local function notify(message)
    warn("[LION TOOLKIT] " .. message)
end

local function send(action, data)
    if not remote then
        notify("No se ejecuto: falta el RemoteEvent LionToolkitRequest y su manejador seguro en el servidor.")
        return
    end
    remote:FireServer(action, data or {})
end

-- Pagina: Partes
local partsPage = newPage("Partes")
label(partsPage, "GENERADOR DE PARTES")
local partName = textBox(partsPage, "Nombre de la parte", "LionPart")
local partSize = textBox(partsPage, "Tamano X,Y,Z", "4,1,4")
local partColor = textBox(partsPage, "Color RGB (0-255)", "75,220,135")
local partMaterial = textBox(partsPage, "Material (Plastic, Neon, Metal)", "Plastic")
button(partsPage, "Crear bloque", function()
    send("CreatePart", {
        shape = "Block",
        name = partName.Text,
        size = partSize.Text,
        color = partColor.Text,
        material = partMaterial.Text,
    })
end)
button(partsPage, "Crear esfera", function()
    send("CreatePart", {
        shape = "Ball",
        name = partName.Text,
        size = partSize.Text,
        color = partColor.Text,
        material = partMaterial.Text,
    })
end)
button(partsPage, "Crear cilindro", function()
    send("CreatePart", {
        shape = "Cylinder",
        name = partName.Text,
        size = partSize.Text,
        color = partColor.Text,
        material = partMaterial.Text,
    })
end)
button(partsPage, "Crear cuña", function()
    send("CreatePart", {
        shape = "Wedge",
        name = partName.Text,
        size = partSize.Text,
        color = partColor.Text,
        material = partMaterial.Text,
    })
end)

-- Pagina: Estructuras
local structuresPage = newPage("Estructuras")
label(structuresPage, "GENERADOR DE ESTRUCTURAS")
local structureCount = textBox(structuresPage, "Cantidad de piezas", "8")
button(structuresPage, "Crear escalera", function()
    send("CreateStructure", {kind = "Stairs", count = structureCount.Text})
end)
button(structuresPage, "Crear puente", function()
    send("CreateStructure", {kind = "Bridge", count = structureCount.Text})
end)
button(structuresPage, "Crear torre", function()
    send("CreateStructure", {kind = "Tower", count = structureCount.Text})
end)
button(structuresPage, "Crear casa sencilla", function()
    send("CreateStructure", {kind = "House"})
end)

-- Pagina: Obby
local obbyPage = newPage("Obby")
label(obbyPage, "GENERADOR DE OBBY")
local stageCount = textBox(obbyPage, "Cantidad de etapas (1-30)", "10")
local stageGap = textBox(obbyPage, "Separacion entre etapas", "18")
button(obbyPage, "Generar obby", function()
    send("GenerateObby", {
        stages = stageCount.Text,
        gap = stageGap.Text,
        checkpoints = true,
        finish = true,
    })
end)
button(obbyPage, "Agregar checkpoint", function()
    send("CreateCheckpoint", {})
end)
button(obbyPage, "Agregar plataforma", function()
    send("CreateObbyPlatform", {})
end)
button(obbyPage, "Agregar obstaculo", function()
    send("CreateObbyObstacle", {})
end)

-- Pagina: Esquinas y uniones
local fixPage = newPage("Edicion")
label(fixPage, "CORRECTOR DE ESQUINAS")
button(fixPage, "Alinear piezas seleccionadas", function()
    send("AlignSelectedCorners", {})
end)
button(fixPage, "Ajustar piezas a la cuadricula", function()
    send("SnapSelectedToGrid", {grid = 1})
end)
label(fixPage, "UNIDOR DE PARTES")
button(fixPage, "Unir piezas seleccionadas (Weld)", function()
    send("WeldSelectedParts", {})
end)
button(fixPage, "Crear union rigida (WeldConstraint)", function()
    send("WeldConstraintSelectedParts", {})
end)

-- Pagina: Automatica
local autoPage = newPage("Auto")
label(autoPage, "MODO AUTOMATICO")
local autoPrompt = textBox(autoPage, "Describe lo que quieres construir", "Obby de 10 etapas")
button(autoPage, "Enviar instruccion", function()
    send("BuildFromDescription", {description = autoPrompt.Text})
end)
label(autoPage, "Las instrucciones deben ser interpretadas y validadas por el servidor del proyecto.")

local navItems = {
    {"Partes", "Partes"},
    {"Estructuras", "Estructuras"},
    {"Obby", "Obby"},
    {"Esquinas / Uniones", "Edicion"},
    {"Automatico", "Auto"},
}

for index, item in ipairs(navItems) do
    local nav = make("TextButton", {
        Size = UDim2.new(1, -12, 0, 39),
        Position = UDim2.fromOffset(6, 6),
        BackgroundColor3 = COLORS.Panel2,
        Text = item[1],
        TextColor3 = COLORS.Text,
        Font = Enum.Font.GothamMedium,
        TextSize = 12,
        BorderSizePixel = 0,
        LayoutOrder = index,
    }, sidebar)
    make("UICorner", {CornerRadius = UDim.new(0, 7)}, nav)
    nav.MouseButton1Click:Connect(function()
        showPage(item[2])
    end)
end
make("UIListLayout", {
    Padding = UDim.new(0, 7),
    SortOrder = Enum.SortOrder.LayoutOrder,
}, sidebar)

showPage("Partes")

-- Arrastre de ventana mediante la barra superior
local UserInputService = game:GetService("UserInputService")
local dragging = false
local dragStart
local startPosition

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = main.Position
    end
end)

top.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale,
            startPosition.X.Offset + delta.X,
            startPosition.Y.Scale,
            startPosition.Y.Offset + delta.Y
        )
    end
end)

print("[LION TOOLKIT] Interfaz cargada. Comprueba la compatibilidad de Rustudio y configura el manejador de servidor.")
