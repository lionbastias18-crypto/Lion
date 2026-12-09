-- Modo compatible con importadores que ejecutan el archivo como LocalScript.
-- En LocalScript las piezas se crean localmente en el cliente; para editar el proyecto
-- de forma permanente, Rustudio debe cargar la rama de Plugin (más abajo).
if plugin == nil then
    local Players = game:GetService("Players")
    local UserInputService = game:GetService("UserInputService")
    local Workspace = game:GetService("Workspace")
    local player = Players.LocalPlayer
    if not player then return end
    local playerGui = player:WaitForChild("PlayerGui")

    local oldGui = playerGui:FindFirstChild("LION_TOOLKIT_RUNTIME")
    if oldGui then oldGui:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = "LION_TOOLKIT_RUNTIME"
    gui.ResetOnSpawn = false
    gui.DisplayOrder = 20
    gui.Parent = playerGui

    local panel = Instance.new("Frame")
    panel.Name = "Panel"
    panel.Size = UDim2.fromOffset(285, 440)
    panel.Position = UDim2.new(0, 12, 0.2, 0)
    panel.BackgroundColor3 = Color3.fromRGB(28, 31, 39)
    panel.BorderSizePixel = 0
    panel.Parent = gui
    Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 10)

    local padding = Instance.new("UIPadding")
    padding.PaddingTop = UDim.new(0, 10)
    padding.PaddingLeft = UDim.new(0, 10)
    padding.PaddingRight = UDim.new(0, 10)
    padding.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 6)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = panel

    local function makeLabel(text, height, color)
        local item = Instance.new("TextLabel")
        item.Size = UDim2.new(1, 0, 0, height or 26)
        item.BackgroundTransparency = 1
        item.Text = text
        item.TextColor3 = color or Color3.fromRGB(235, 238, 245)
        item.TextXAlignment = Enum.TextXAlignment.Left
        item.TextWrapped = true
        item.Font = Enum.Font.GothamSemibold
        item.TextSize = 13
        item.Parent = panel
        return item
    end

    local status = makeLabel("LION TOOLKIT · modo LocalScript", 32, Color3.fromRGB(110, 190, 255))
    local function report(text)
        status.Text = "Estado: " .. text
    end

    local function makeButton(text, callback)
        local b = Instance.new("TextButton")
        b.Size = UDim2.new(1, 0, 0, 32)
        b.BackgroundColor3 = Color3.fromRGB(55, 105, 175)
        b.BorderSizePixel = 0
        b.Text = text
        b.TextColor3 = Color3.new(1, 1, 1)
        b.Font = Enum.Font.GothamSemibold
        b.TextSize = 12
        b.Parent = panel
        Instance.new("UICorner", b).CornerRadius = UDim.new(0, 6)
        b.Activated:Connect(callback)
        return b
    end

    local countBox = Instance.new("TextBox")
    countBox.Size = UDim2.new(1, 0, 0, 32)
    countBox.BackgroundColor3 = Color3.fromRGB(45, 49, 60)
    countBox.BorderSizePixel = 0
    countBox.Text = "10"
    countBox.PlaceholderText = "Cantidad / etapas"
    countBox.TextColor3 = Color3.new(1, 1, 1)
    countBox.Font = Enum.Font.Gotham
    countBox.TextSize = 13
    countBox.ClearTextOnFocus = false
    countBox.Parent = panel
    Instance.new("UICorner", countBox).CornerRadius = UDim.new(0, 6)

    local function amount(default, min, max)
        local n = tonumber(countBox.Text) or default
        return math.clamp(math.floor(n), min, max)
    end

    local function getOrigin()
        local camera = Workspace.CurrentCamera
        if camera then return camera.CFrame.Position + camera.CFrame.LookVector * 24 end
        local character = player.Character
        local rootPart = character and character:FindFirstChild("HumanoidRootPart")
        return rootPart and rootPart.Position + Vector3.new(0, 0, -24) or Vector3.new(0, 8, 0)
    end

    local function newModel(name)
        local m = Instance.new("Model")
        m.Name = name
        m.Parent = Workspace
        return m
    end

    local function makePart(parent, name, size, pos, color)
        local p = Instance.new("Part")
        p.Name = name
        p.Size = size
        p.Position = pos
        p.Anchored = true
        p.TopSurface = Enum.SurfaceType.Smooth
        p.BottomSurface = Enum.SurfaceType.Smooth
        p.Material = Enum.Material.SmoothPlastic
        p.Color = color or Color3.fromRGB(70, 160, 240)
        p.Parent = parent
        return p
    end

    makeLabel("GENERADORES", 22, Color3.fromRGB(110, 190, 255))
    makeButton("Crear piezas", function()
        local n = amount(10, 1, 80)
        local o = getOrigin()
        local m = newModel("LION_GeneratedParts")
        for i = 1, n do
            local x = ((i - 1) % 5) * 5
            local z = math.floor((i - 1) / 5) * 5
            makePart(m, "LionPart_" .. i, Vector3.new(4, 4, 4), o + Vector3.new(x, 0, z), Color3.fromHSV((i * 0.11) % 1, 0.65, 1))
        end
        report(tostring(n) .. " piezas creadas localmente.")
    end)

    local function structure(kind)
        local o = getOrigin()
        local m = newModel("LION_" .. kind)
        local wood = Color3.fromRGB(145, 100, 62)
        local wall = Color3.fromRGB(210, 205, 190)
        local metal = Color3.fromRGB(105, 120, 140)
        if kind == "Casa" then
            makePart(m, "Piso", Vector3.new(24,1,20), o, wood)
            makePart(m, "ParedTrasera", Vector3.new(24,10,1), o + Vector3.new(0,5,-9.5), wall)
            makePart(m, "ParedIzquierda", Vector3.new(1,10,20), o + Vector3.new(-11.5,5,0), wall)
            makePart(m, "ParedDerecha", Vector3.new(1,10,20), o + Vector3.new(11.5,5,0), wall)
            makePart(m, "FrenteIzquierdo", Vector3.new(8,10,1), o + Vector3.new(-8,5,9.5), wall)
            makePart(m, "FrenteDerecho", Vector3.new(8,10,1), o + Vector3.new(8,5,9.5), wall)
            makePart(m, "SobrePuerta", Vector3.new(8,3,1), o + Vector3.new(0,8.5,9.5), wall)
            makePart(m, "Techo", Vector3.new(26,1,22), o + Vector3.new(0,10.5,0), Color3.fromRGB(155,65,65))
        elseif kind == "Torre" then
            for level = 0, 7 do
                makePart(m, "Plataforma_" .. level, Vector3.new(12,1,12), o + Vector3.new(0,level*5,0), metal)
                for _, x in ipairs({-5,5}) do
                    for _, z in ipairs({-5,5}) do
                        makePart(m, "Pilar_" .. level, Vector3.new(1,4,1), o + Vector3.new(x,level*5+2.5,z), wall)
                    end
                end
            end
        elseif kind == "Puente" then
            for i = 0, 11 do
                makePart(m, "Tramo_" .. i, Vector3.new(6,1,5), o + Vector3.new(0,math.sin(i*0.35)*2,i*5), wood)
                makePart(m, "BarandaI_" .. i, Vector3.new(1,3,5), o + Vector3.new(-2.8,2,i*5), metal)
                makePart(m, "BarandaD_" .. i, Vector3.new(1,3,5), o + Vector3.new(2.8,2,i*5), metal)
            end
        elseif kind == "Escaleras" then
            for i = 1, 12 do
                makePart(m, "Escalon_" .. i, Vector3.new(10,1,3), o + Vector3.new(0,i*1.1,i*2.5), wood)
            end
        else
            for x = -2, 2 do
                for z = -2, 2 do
                    makePart(m, "Baldosa_" .. x .. "_" .. z, Vector3.new(8,1,8), o + Vector3.new(x*8,0,z*8), Color3.fromRGB(70+(x+2)*20,145,210))
                end
            end
        end
        report(kind .. " creada localmente.")
    end

    makeButton("Generar casa", function() structure("Casa") end)
    makeButton("Generar torre", function() structure("Torre") end)
    makeButton("Generar puente", function() structure("Puente") end)
    makeButton("Generar escaleras", function() structure("Escaleras") end)
    makeButton("Generar plataforma", function() structure("Plataforma") end)

    makeLabel("OBBY", 22, Color3.fromRGB(110, 190, 255))
    makeButton("Generar obby completo", function()
        local stages = amount(10, 2, 40)
        local o = getOrigin()
        local m = newModel("LION_OBBY")
        local colors = {Color3.fromRGB(70,170,255), Color3.fromRGB(90,210,150), Color3.fromRGB(255,190,70), Color3.fromRGB(205,110,245)}
        makePart(m, "Inicio", Vector3.new(18,1,18), o, Color3.fromRGB(80,210,120))
        for stage = 1, stages do
            local z = stage * 18
            local c = colors[((stage - 1) % #colors) + 1]
            makePart(m, "Etapa_" .. stage, Vector3.new(12,1,12), o + Vector3.new(0,0,z), c)
            makePart(m, "Obstaculo_" .. stage, Vector3.new(3,4,3), o + Vector3.new(0,2.5,z-6), Color3.fromRGB(235,75,75))
            if stage % 3 == 0 then
                local cp = Instance.new("SpawnLocation")
                cp.Name = "Checkpoint_" .. stage
                cp.Size = Vector3.new(7,1,7)
                cp.Position = o + Vector3.new(0,1,z)
                cp.Anchored = true
                cp.Neutral = true
                cp.Duration = 0
                cp.Parent = m
            end
        end
        makePart(m, "Final", Vector3.new(18,1,18), o + Vector3.new(0,0,(stages+1)*18), Color3.fromRGB(255,220,70))
        report("Obby de " .. stages .. " etapas creado localmente.")
    end)

    makeLabel("NOTA: modo LocalScript = cambios locales del cliente.", 38, Color3.fromRGB(255, 205, 120))
    makeButton("Cerrar LION TOOLKIT", function() gui:Destroy() end)
    report("Interfaz LocalScript iniciada.")
    return
end

--!strict
-- LION TOOLKIT | Rustudio Android 1.1.2-r4+
-- Plugin de editor (NO es LocalScript ni ScreenGui de un juego).
-- Herramientas: piezas, estructuras, obby, alineacion y WeldConstraints.

local Selection = game:GetService("Selection")
local ChangeHistoryService = game:GetService("ChangeHistoryService")
local Workspace = game:GetService("Workspace")

local toolbar = plugin:CreateToolbar("LION TOOLKIT")
local toggle = toolbar:CreateButton("LION_TOOLKIT", "Abrir LION TOOLKIT", "", "LION TOOLKIT")
toggle.ClickableWhenViewportHidden = true

local widget = plugin:CreateDockWidgetPluginGui(
    "LION_TOOLKIT_WIDGET",
    DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 340, 520, 280, 320)
)
widget.Title = "LION TOOLKIT"
widget.Name = "LION_TOOLKIT"

local function mark(label)
    pcall(function()
        ChangeHistoryService:SetWaypoint("LION TOOLKIT: " .. label)
    end)
end

local function origin()
    local camera = Workspace.CurrentCamera
    if camera then
        return camera.CFrame.Position + camera.CFrame.LookVector * 24
    end
    return Vector3.new(0, 8, 0)
end

local function folder(name)
    local f = Instance.new("Folder")
    f.Name = name
    f.Parent = Workspace
    return f
end

local function model(name)
    local m = Instance.new("Model")
    m.Name = name
    m.Parent = Workspace
    return m
end

local function part(parent, name, size, position, color, material)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Position = position
    p.Anchored = true
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Material = material or Enum.Material.SmoothPlastic
    p.Color = color or Color3.fromRGB(70, 160, 240)
    p.Parent = parent
    return p
end

local function number(box, default, minimum, maximum)
    local n = tonumber(box.Text)
    if not n then n = default end
    return math.clamp(math.floor(n), minimum, maximum)
end

local function selectedParts()
    local result = {}
    for _, item in ipairs(Selection:Get()) do
        if item:IsA("BasePart") then
            table.insert(result, item)
        elseif item:IsA("Model") then
            for _, child in ipairs(item:GetDescendants()) do
                if child:IsA("BasePart") then
                    table.insert(result, child)
                end
            end
        end
    end
    return result
end

-- Interfaz de plugin nativa: ventana acoplable y botones de editor.
local root = Instance.new("ScrollingFrame")
root.Name = "Main"
root.Size = UDim2.fromScale(1, 1)
root.BackgroundColor3 = Color3.fromRGB(29, 32, 39)
root.BorderSizePixel = 0
root.ScrollBarThickness = 6
root.AutomaticCanvasSize = Enum.AutomaticSize.Y
root.CanvasSize = UDim2.new()
root.Parent = widget

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 12)
padding.PaddingBottom = UDim.new(0, 14)
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = root

local list = Instance.new("UIListLayout")
list.Padding = UDim.new(0, 7)
list.SortOrder = Enum.SortOrder.LayoutOrder
list.Parent = root

local function label(text, height, isTitle)
    local x = Instance.new("TextLabel")
    x.Size = UDim2.new(1, 0, 0, height or 25)
    x.BackgroundTransparency = 1
    x.Text = text
    x.TextColor3 = isTitle and Color3.fromRGB(110, 190, 255) or Color3.fromRGB(230, 234, 242)
    x.Font = isTitle and Enum.Font.GothamBold or Enum.Font.Gotham
    x.TextSize = isTitle and 15 or 12
    x.TextWrapped = true
    x.TextXAlignment = Enum.TextXAlignment.Left
    x.Parent = root
    return x
end

local status = label("Estado: listo.", 30, false)
local function report(message, failed)
    status.Text = "Estado: " .. message
    status.TextColor3 = failed and Color3.fromRGB(255, 140, 130) or Color3.fromRGB(145, 225, 160)
end

local function input(caption, defaultText)
    local row = Instance.new("Frame")
    row.Size = UDim2.new(1, 0, 0, 34)
    row.BackgroundTransparency = 1
    row.Parent = root

    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(0.48, -4, 1, 0)
    title.BackgroundTransparency = 1
    title.Text = caption
    title.TextColor3 = Color3.fromRGB(215, 220, 230)
    title.Font = Enum.Font.Gotham
    title.TextSize = 12
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = row

    local box = Instance.new("TextBox")
    box.Position = UDim2.new(0.5, 0, 0, 0)
    box.Size = UDim2.new(0.5, 0, 1, 0)
    box.BackgroundColor3 = Color3.fromRGB(46, 50, 60)
    box.BorderSizePixel = 0
    box.Text = defaultText
    box.TextColor3 = Color3.new(1, 1, 1)
    box.Font = Enum.Font.Gotham
    box.TextSize = 13
    box.ClearTextOnFocus = false
    box.Parent = row
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 5)
    c.Parent = box
    return box
end

local function button(text, callback, tint)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, 0, 0, 36)
    b.BackgroundColor3 = tint or Color3.fromRGB(55, 112, 190)
    b.BorderSizePixel = 0
    b.AutoButtonColor = true
    b.Text = text
    b.TextColor3 = Color3.new(1, 1, 1)
    b.Font = Enum.Font.GothamSemibold
    b.TextSize = 13
    b.Parent = root
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 6)
    c.Parent = b
    b.Activated:Connect(callback)
    return b
end

label("LION TOOLKIT", 30, true)
label("Constructor para Rustudio. Todo se crea en el lugar abierto.", 30, false)
local partCount = input("Cantidad de piezas", "5")
local partSize = input("Tamaño (studs)", "4")
local obbyStages = input("Etapas del obby", "10")

-- Generador de piezas.
label("GENERADOR DE PARTES", 24, true)
button("Crear piezas", function()
    local count = number(partCount, 5, 1, 100)
    local size = number(partSize, 4, 1, 100)
    local base = origin()
    local f = folder("LION_GeneratedParts")
    for i = 1, count do
        local col = Color3.fromHSV((i * 0.11) % 1, 0.65, 1)
        local offset = Vector3.new(((i - 1) % 5) * (size + 1), 0, math.floor((i - 1) / 5) * (size + 1))
        part(f, "LionPart_" .. i, Vector3.new(size, size, size), base + offset, col)
    end
    Selection:Set(f:GetChildren())
    mark("Crear piezas")
    report(tostring(count) .. " piezas creadas.")
end)

-- Generador de estructuras.
label("GENERADOR DE ESTRUCTURAS", 24, true)
local function structure(kind)
    local o = origin()
    local m = model("LION_" .. kind)
    local wood = Color3.fromRGB(145, 100, 62)
    local wall = Color3.fromRGB(210, 205, 190)
    local metal = Color3.fromRGB(105, 120, 140)

    if kind == "Casa" then
        part(m, "Piso", Vector3.new(24, 1, 20), o, wood)
        part(m, "ParedTrasera", Vector3.new(24, 10, 1), o + Vector3.new(0, 5, -9.5), wall)
        part(m, "ParedIzquierda", Vector3.new(1, 10, 20), o + Vector3.new(-11.5, 5, 0), wall)
        part(m, "ParedDerecha", Vector3.new(1, 10, 20), o + Vector3.new(11.5, 5, 0), wall)
        part(m, "FrenteIzquierdo", Vector3.new(8, 10, 1), o + Vector3.new(-8, 5, 9.5), wall)
        part(m, "FrenteDerecho", Vector3.new(8, 10, 1), o + Vector3.new(8, 5, 9.5), wall)
        part(m, "SobrePuerta", Vector3.new(8, 3, 1), o + Vector3.new(0, 8.5, 9.5), wall)
        part(m, "Techo", Vector3.new(26, 1, 22), o + Vector3.new(0, 10.5, 0), Color3.fromRGB(155, 65, 65))
    elseif kind == "Torre" then
        for level = 0, 7 do
            part(m, "Plataforma_" .. level, Vector3.new(12, 1, 12), o + Vector3.new(0, level * 5, 0), metal)
            for _, x in ipairs({-5, 5}) do
                for _, z in ipairs({-5, 5}) do
                    part(m, "Pilar_" .. level .. "_" .. x .. "_" .. z, Vector3.new(1, 4, 1), o + Vector3.new(x, level * 5 + 2.5, z), wall)
                end
            end
        end
    elseif kind == "Puente" then
        for i = 0, 11 do
            part(m, "Tramo_" .. i, Vector3.new(6, 1, 5), o + Vector3.new(0, math.sin(i * 0.35) * 2, i * 5), wood)
            part(m, "BarandaI_" .. i, Vector3.new(1, 3, 5), o + Vector3.new(-2.8, 2, i * 5), metal)
            part(m, "BarandaD_" .. i, Vector3.new(1, 3, 5), o + Vector3.new(2.8, 2, i * 5), metal)
        end
    elseif kind == "Escaleras" then
        for i = 1, 12 do
            part(m, "Escalon_" .. i, Vector3.new(10, 1, 3), o + Vector3.new(0, i * 1.1, i * 2.5), wood)
        end
    elseif kind == "Plataforma" then
        for x = -2, 2 do
            for z = -2, 2 do
                part(m, "Baldosa_" .. x .. "_" .. z, Vector3.new(8, 1, 8), o + Vector3.new(x * 8, 0, z * 8), Color3.fromRGB(70 + (x + 2) * 20, 145, 210))
            end
        end
    end

    Selection:Set({m})
    mark("Generar " .. kind)
    report(kind .. " generada.")
end

button("Generar casa", function() structure("Casa") end)
button("Generar torre", function() structure("Torre") end)
button("Generar puente", function() structure("Puente") end)
button("Generar escaleras", function() structure("Escaleras") end)
button("Generar plataforma", function() structure("Plataforma") end)

-- Generador de obby.
label("GENERADOR DE OBBY", 24, true)
button("Generar obby completo", function()
    local stages = number(obbyStages, 10, 2, 40)
    local o = origin()
    local m = model("LION_OBBY")
    local palette = {
        Color3.fromRGB(70, 170, 255),
        Color3.fromRGB(90, 210, 150),
        Color3.fromRGB(255, 190, 70),
        Color3.fromRGB(205, 110, 245),
    }
    part(m, "Inicio", Vector3.new(18, 1, 18), o, Color3.fromRGB(80, 210, 120))
    for stage = 1, stages do
        local z = stage * 18
        local color = palette[((stage - 1) % #palette) + 1]
        part(m, "Etapa_" .. stage, Vector3.new(12, 1, 12), o + Vector3.new(0, 0, z), color)
        part(m, "Obstaculo_" .. stage, Vector3.new(3, 4, 3), o + Vector3.new(0, 2.5, z - 6), Color3.fromRGB(235, 75, 75))
        if stage % 3 == 0 then
            local checkpoint = Instance.new("SpawnLocation")
            checkpoint.Name = "Checkpoint_" .. stage
            checkpoint.Size = Vector3.new(7, 1, 7)
            checkpoint.Position = o + Vector3.new(0, 1, z)
            checkpoint.Anchored = true
            checkpoint.Neutral = true
            checkpoint.Duration = 0
            checkpoint.Color = Color3.fromRGB(80, 230, 130)
            checkpoint.Parent = m
        end
        if stage % 2 == 0 then
            part(m, "PlataformaLateral_" .. stage, Vector3.new(5, 1, 5), o + Vector3.new(9, 1, z - 5), color)
        end
    end
    part(m, "Final", Vector3.new(18, 1, 18), o + Vector3.new(0, 0, (stages + 1) * 18), Color3.fromRGB(255, 220, 70))
    Selection:Set({m})
    mark("Generar obby")
    report("Obby de " .. stages .. " etapas generado.")
end)

-- Corrector: cuadrícula de 1 stud, conserva la rotación.
label("CORRECTOR DE ESQUINAS", 24, true)
label("Ajusta la posición de cada pieza seleccionada a la cuadrícula de 1 stud.", 32, false)
button("Corregir / alinear selección", function()
    local parts = selectedParts()
    if #parts == 0 then
        report("Selecciona piezas primero.", true)
        return
    end
    for _, p in ipairs(parts) do
        local pos = p.Position
        local snapped = Vector3.new(math.round(pos.X), math.round(pos.Y), math.round(pos.Z))
        p.CFrame = CFrame.new(snapped) * p.CFrame.Rotation
    end
    mark("Corregir esquinas")
    report(tostring(#parts) .. " piezas alineadas.")
end)

-- Unidor: conecta todas las piezas seleccionadas a la primera con WeldConstraint.
label("UNIDOR DE PIEZAS", 24, true)
label("Une las piezas seleccionadas sin moverlas de su posición actual.", 30, false)
button("Unir piezas seleccionadas (WeldConstraint)", function()
    local parts = selectedParts()
    if #parts < 2 then
        report("Selecciona al menos 2 piezas.", true)
        return
    end
    local rootPart = parts[1]
    local made = 0
    for i = 2, #parts do
        local other = parts[i]
        if other ~= rootPart and other:IsDescendantOf(Workspace) then
            local weld = Instance.new("WeldConstraint")
            weld.Name = "LION_Weld"
            weld.Part0 = rootPart
            weld.Part1 = other
            weld.Parent = rootPart
            made += 1
        end
    end
    mark("Unir piezas")
    report(tostring(made) .. " uniones creadas.")
end)

button("Seleccionar todas las piezas de los modelos", function()
    local found = selectedParts()
    Selection:Set(found)
    report(tostring(#found) .. " piezas seleccionadas.")
end, Color3.fromRGB(75, 88, 112))

toggle.Click:Connect(function()
    widget.Enabled = not widget.Enabled
    toggle:SetActive(widget.Enabled)
end)

widget:GetPropertyChangedSignal("Enabled"):Connect(function()
    toggle:SetActive(widget.Enabled)
end)

plugin.Unloading:Connect(function()
    widget.Enabled = false
end)

report("Plugin cargado. Abre el panel desde Plugins.")
