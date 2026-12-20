--!nonstrict
-- USSI Explorer UI: Explorer + Properties + menu de toque longo.
-- Mostra somente instâncias acessíveis ao cliente e usa o SaveInstance normal.

local function fetchModule(url, name)
    local okHttp, source = pcall(game.HttpGet, game, url, true)
    if not okHttp or type(source) ~= "string" then
        error("[USSI UI] Não foi possível baixar o SaveInstance: " .. tostring(source), 2)
    end
    local okCompile, fn, err = pcall(loadstring, source, name)
    if not okCompile or type(fn) ~= "function" then
        local fallback, fallbackErr = loadstring(source)
        if type(fallback) ~= "function" then
            error("[USSI UI] Falha ao compilar: " .. tostring(fallbackErr or err), 2)
        end
        fn = fallback
    end
    local okRun, result = pcall(fn)
    if not okRun or type(result) ~= "function" then
        error("[USSI UI] Falha ao inicializar o SaveInstance: " .. tostring(result), 2)
    end
    return result
end

local SaveInstance = fetchModule(
    "https://raw.githubusercontent.com/luaaaaagkkkkkkk/UniversalSynSaveInstance/main/saveinstance.lua?ui=2",
    "saveinstance"
)

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local LocalPlayer = Players.LocalPlayer

local function guiParent()
    local env = getfenv and getfenv() or _G
    local gethui = rawget(env, "gethui")
    if type(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then return result end
    end
    local ok, result = pcall(function() return CoreGui end)
    if ok and result then return result end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local parent = guiParent()
local old = parent:FindFirstChild("USSI_Explorer")
if old then old:Destroy() end

local function new(className, props, parentObject)
    local object = Instance.new(className)
    for key, value in props do object[key] = value end
    object.Parent = parentObject
    return object
end

local function corner(object, radius)
    new("UICorner", { CornerRadius = UDim.new(0, radius or 6) }, object)
end

local gui = new("ScreenGui", {
    Name = "USSI_Explorer",
    ResetOnSpawn = false,
    IgnoreGuiInset = true,
    ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
}, parent)

local dock = new("Frame", {
    Name = "Dock",
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.new(0.985, 0, 0.5, 0),
    Size = UDim2.fromScale(0.43, 0.86),
    BackgroundColor3 = Color3.fromRGB(31, 32, 38),
    BorderSizePixel = 0,
}, gui)
corner(dock, 8)

local header = new("Frame", {
    Size = UDim2.new(1, 0, 0, 38),
    BackgroundColor3 = Color3.fromRGB(47, 49, 58),
    BorderSizePixel = 0,
}, dock)
corner(header, 8)
new("TextLabel", {
    Size = UDim2.new(1, -48, 1, 0),
    Position = UDim2.fromOffset(11, 0),
    BackgroundTransparency = 1,
    Text = "USSI  •  Explorer",
    TextColor3 = Color3.fromRGB(245, 245, 248),
    TextSize = 16,
    Font = Enum.Font.SourceSansBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, header)
local close = new("TextButton", {
    Size = UDim2.fromOffset(32, 30),
    Position = UDim2.new(1, -36, 0, 4),
    BackgroundColor3 = Color3.fromRGB(155, 55, 62),
    Text = "×",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 21,
    Font = Enum.Font.SourceSansBold,
}, header)
corner(close, 5)
close.Activated:Connect(function() gui:Destroy() end)

local explorerTitle = new("TextLabel", {
    Size = UDim2.new(1, -16, 0, 23),
    Position = UDim2.fromOffset(8, 44),
    BackgroundTransparency = 1,
    Text = "Explorer",
    TextColor3 = Color3.fromRGB(220, 221, 228),
    TextSize = 15,
    Font = Enum.Font.SourceSansBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, dock)

local search = new("TextBox", {
    Size = UDim2.new(1, -16, 0, 30),
    Position = UDim2.fromOffset(8, 68),
    BackgroundColor3 = Color3.fromRGB(22, 23, 28),
    PlaceholderText = "Search workspace",
    PlaceholderColor3 = Color3.fromRGB(145, 147, 157),
    Text = "",
    TextColor3 = Color3.fromRGB(240, 240, 244),
    TextSize = 14,
    ClearTextOnFocus = false,
}, dock)
corner(search, 5)

local explorer = new("ScrollingFrame", {
    Size = UDim2.new(1, -16, 0.48, 0),
    Position = UDim2.fromOffset(8, 104),
    BackgroundColor3 = Color3.fromRGB(19, 20, 25),
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
}, dock)
corner(explorer, 5)
new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, explorer)
new("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }, explorer)

local propertiesTitle = new("TextLabel", {
    Size = UDim2.new(1, -16, 0, 23),
    Position = UDim2.new(0, 8, 0.48, 112),
    BackgroundTransparency = 1,
    Text = "Properties",
    TextColor3 = Color3.fromRGB(220, 221, 228),
    TextSize = 15,
    Font = Enum.Font.SourceSansBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, dock)

local properties = new("ScrollingFrame", {
    Size = UDim2.new(1, -16, 0.30, 0),
    Position = UDim2.new(0, 8, 0.48, 136),
    BackgroundColor3 = Color3.fromRGB(19, 20, 25),
    BorderSizePixel = 0,
    ScrollBarThickness = 5,
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    CanvasSize = UDim2.new(),
}, dock)
corner(properties, 5)
new("UIListLayout", { Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }, properties)
new("UIPadding", { PaddingTop = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) }, properties)

local status = new("TextLabel", {
    Size = UDim2.new(1, -16, 0, 24),
    Position = UDim2.new(0, 8, 1, -62),
    BackgroundTransparency = 1,
    Text = "Nenhum objeto selecionado",
    TextColor3 = Color3.fromRGB(172, 174, 185),
    TextSize = 13,
    Font = Enum.Font.SourceSans,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
}, dock)

local saveButton = new("TextButton", {
    Size = UDim2.new(0.58, -12, 0, 32),
    Position = UDim2.new(0, 8, 1, -35),
    BackgroundColor3 = Color3.fromRGB(48, 126, 82),
    Text = "Save to File",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 14,
    Font = Enum.Font.SourceSansBold,
}, dock)
corner(saveButton, 5)
local saveGameButton = new("TextButton", {
    Size = UDim2.new(0.42, -12, 0, 32),
    Position = UDim2.new(0.58, 4, 1, -35),
    BackgroundColor3 = Color3.fromRGB(62, 84, 135),
    Text = "Save game",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 14,
    Font = Enum.Font.SourceSansBold,
}, dock)
corner(saveGameButton, 5)

local selected
local expanded = {}
local rowList = {}
local refreshExplorer
local refreshProperties
local contextMenu
local saveObject

local function fullName(instance)
    local ok, value = pcall(instance.GetFullName, instance)
    return ok and value or instance.Name
end

local function clear(container)
    for _, child in container:GetChildren() do
        if not child:IsA("UIListLayout") and not child:IsA("UIPadding") then child:Destroy() end
    end
end

local function showProperties(instance)
    clear(properties)
    if not instance then
        new("TextLabel", { Size = UDim2.new(1, -10, 0, 24), BackgroundTransparency = 1, Text = "Selecione um objeto", TextColor3 = Color3.fromRGB(160, 162, 172), TextSize = 13, Font = Enum.Font.SourceSans, TextXAlignment = Enum.TextXAlignment.Left }, properties)
        return
    end
    local values = {
        { "Name", instance.Name },
        { "ClassName", instance.ClassName },
        { "FullName", fullName(instance) },
        { "Parent", instance.Parent and fullName(instance.Parent) or "nil" },
    }
    for _, item in values do
        new("TextLabel", { Size = UDim2.new(1, -10, 0, 23), BackgroundTransparency = 1, Text = item[1] .. "  =  " .. tostring(item[2]), TextColor3 = Color3.fromRGB(205, 207, 216), TextSize = 13, Font = Enum.Font.SourceSans, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, properties)
    end
    local common = { "Archivable", "CanCollide", "Transparency", "Visible", "Enabled", "Anchored" }
    for _, propertyName in common do
        local ok, value = pcall(function() return instance[propertyName] end)
        if ok then
            new("TextLabel", { Size = UDim2.new(1, -10, 0, 23), BackgroundTransparency = 1, Text = propertyName .. "  =  " .. tostring(value), TextColor3 = Color3.fromRGB(178, 181, 192), TextSize = 13, Font = Enum.Font.SourceSans, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, properties)
        end
    end
end

local function selectObject(instance)
    selected = instance
    status.Text = "Selecionado: " .. fullName(instance) .. "  [" .. instance.ClassName .. "]"
    showProperties(instance)
end

local function makeContext(instance, anchor)
    if contextMenu then contextMenu:Destroy() end
    contextMenu = new("Frame", {
        Size = UDim2.fromOffset(178, 172),
        Position = UDim2.new(1, -188, 0, math.clamp(anchor.AbsolutePosition.Y - dock.AbsolutePosition.Y, 42, dock.AbsoluteSize.Y - 182)),
        BackgroundColor3 = Color3.fromRGB(48, 50, 60),
        BorderSizePixel = 0,
        ZIndex = 20,
    }, dock)
    corner(contextMenu, 6)
    local actions = { "Save to File", "Copy Path", "Select Children", "Expand All", "Collapse All" }
    for index, action in actions do
        local button = new("TextButton", { Size = UDim2.new(1, -10, 0, 28), Position = UDim2.fromOffset(5, 5 + (index - 1) * 32), BackgroundColor3 = Color3.fromRGB(61, 64, 76), Text = action, TextColor3 = Color3.fromRGB(240, 240, 244), TextSize = 13, Font = Enum.Font.SourceSans, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 21 }, contextMenu)
        corner(button, 4)
        button.Activated:Connect(function()
            if action == "Save to File" then
                selectObject(instance)
                saveButton:Activate()
            elseif action == "Copy Path" then
                local env = getfenv and getfenv() or _G
                local setclip = rawget(env, "setclipboard") or rawget(env, "toclipboard")
                if type(setclip) == "function" then pcall(setclip, fullName(instance)) end
                status.Text = "Path copiado: " .. fullName(instance)
            elseif action == "Select Children" then
                selectObject(instance)
                status.Text = "Filhos selecionados: " .. tostring(#instance:GetChildren())
            elseif action == "Expand All" then
                expanded[instance] = true
                refreshExplorer()
            elseif action == "Collapse All" then
                expanded[instance] = false
                refreshExplorer()
            end
            if contextMenu then contextMenu:Destroy(); contextMenu = nil end
        end)
    end
end

local function matches(instance)
    local query = string.lower(search.Text or "")
    if query == "" then return true end
    return string.find(string.lower(instance.Name), query, 1, true) ~= nil or string.find(string.lower(instance.ClassName), query, 1, true) ~= nil
end

local function addRow(instance, depth)
    if not matches(instance) then return end
    local ok, children = pcall(instance.GetChildren, instance)
    if not ok then children = {} end
    table.sort(children, function(a, b) return (a.Name .. a.ClassName) < (b.Name .. b.ClassName) end)
    local row = new("TextButton", { Size = UDim2.new(1, -8, 0, 27), BackgroundColor3 = selected == instance and Color3.fromRGB(52, 88, 137) or Color3.fromRGB(28, 30, 37), BorderSizePixel = 0, Text = string.rep("   ", depth) .. (#children > 0 and (expanded[instance] and "▾ " or "▸ ") or "  ") .. instance.Name .. "  [" .. instance.ClassName .. "]", TextColor3 = Color3.fromRGB(230, 231, 237), TextSize = 13, Font = Enum.Font.SourceSans, TextXAlignment = Enum.TextXAlignment.Left, ZIndex = 2 }, explorer)
    rowList[#rowList + 1] = row
    local token = 0
    local longPress = false
    row.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then
            token += 1
            local mine = token
            task.delay(0.55, function()
                if mine == token then
                    longPress = true
                    selectObject(instance)
                    makeContext(instance, row)
                end
            end)
        end
    end)
    row.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch or input.UserInputType == Enum.UserInputType.MouseButton1 then token += 1 end
    end)
    row.Activated:Connect(function()
        selectObject(instance)
        if not longPress and #children > 0 then expanded[instance] = not expanded[instance]; refreshExplorer() end
        longPress = false
    end)
    if expanded[instance] then for _, child in children do addRow(child, depth + 1) end end
end

refreshExplorer = function()
    for _, row in rowList do row:Destroy() end
    table.clear(rowList)
    addRow(game, 0)
end

refreshProperties = function() showProperties(selected) end
search:GetPropertyChangedSignal("Text"):Connect(refreshExplorer)
refreshExplorer()
showProperties(nil)

saveObject = function(object)
    if not object or not object.Parent then status.Text = "Objeto indisponível"; return end
    status.Text = "Salvando: " .. fullName(object)
    task.spawn(function()
        local ok, result = pcall(SaveInstance, { Object = object, IsModel = true, SaveNotCreatable = false, NilInstances = false, SaveBytecode = false, TreatUnionsAsParts = false, ShowStatus = true })
        status.Text = ok and ("Salvo: " .. tostring(result)) or ("Falha: " .. tostring(result))
    end)
end

saveButton.Activated:Connect(function() saveObject(selected) end)
saveGameButton.Activated:Connect(function()
    status.Text = "Salvando jogo inteiro..."
    task.spawn(function()
        local ok, result = pcall(SaveInstance, { SaveNotCreatable = false, NilInstances = false, SaveBytecode = false, TreatUnionsAsParts = false, ShowStatus = true })
        status.Text = ok and ("Salvo: " .. tostring(result)) or ("Falha: " .. tostring(result))
    end)
end)

return gui
