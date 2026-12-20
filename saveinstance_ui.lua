--!nonstrict
-- UniversalSynSaveInstance - Explorer UI loader
-- Seleciona instâncias acessíveis e chama o SaveInstance normal.

local HttpGet = game.HttpGet
local SOURCE = "https://raw.githubusercontent.com/luaaaaagkkkkkkk/UniversalSynSaveInstance-Custom/0a5e92b/saveinstance.lua?ui=1"
local SaveInstance = loadstring(HttpGet(game, SOURCE, true), "saveinstance")()

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")
local UserInputService = game:GetService("UserInputService")
local LocalPlayer = Players.LocalPlayer

local function getGuiParent()
    local gethui = rawget(getfenv(), "gethui")
    if type(gethui) == "function" then
        local ok, result = pcall(gethui)
        if ok and result then return result end
    end
    local okCore, resultCore = pcall(function() return CoreGui end)
    if okCore and resultCore then return resultCore end
    return LocalPlayer:WaitForChild("PlayerGui")
end

local old = getGuiParent():FindFirstChild("USSI_Explorer")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "USSI_Explorer"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = getGuiParent()

local function make(className, props, parent)
    local obj = Instance.new(className)
    for key, value in props do
        obj[key] = value
    end
    obj.Parent = parent
    return obj
end

local main = make("Frame", {
    Name = "Main",
    Size = UDim2.fromScale(0.42, 0.72),
    Position = UDim2.fromScale(0.03, 0.14),
    BackgroundColor3 = Color3.fromRGB(24, 25, 31),
    BorderSizePixel = 0,
}, gui)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, main)

local top = make("Frame", {
    Size = UDim2.new(1, 0, 0, 42),
    BackgroundColor3 = Color3.fromRGB(35, 37, 46),
    BorderSizePixel = 0,
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 8) }, top)

local title = make("TextLabel", {
    Size = UDim2.new(1, -90, 1, 0),
    Position = UDim2.fromOffset(12, 0),
    BackgroundTransparency = 1,
    Text = "USSI Explorer",
    TextColor3 = Color3.fromRGB(240, 240, 245),
    TextSize = 16,
    Font = Enum.Font.SourceSansBold,
    TextXAlignment = Enum.TextXAlignment.Left,
}, top)

local close = make("TextButton", {
    Size = UDim2.fromOffset(40, 34),
    Position = UDim2.new(1, -46, 0, 4),
    BackgroundColor3 = Color3.fromRGB(170, 55, 60),
    Text = "X",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 16,
    Font = Enum.Font.SourceSansBold,
}, top)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, close)
close.Activated:Connect(function() gui:Destroy() end)

local search = make("TextBox", {
    Size = UDim2.new(1, -20, 0, 32),
    Position = UDim2.fromOffset(10, 50),
    BackgroundColor3 = Color3.fromRGB(42, 44, 54),
    PlaceholderText = "Pesquisar por nome ou classe...",
    PlaceholderColor3 = Color3.fromRGB(150, 152, 160),
    Text = "",
    TextColor3 = Color3.fromRGB(240, 240, 245),
    TextSize = 14,
    ClearTextOnFocus = false,
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, search)

local tree = make("ScrollingFrame", {
    Size = UDim2.new(1, -20, 1, -154),
    Position = UDim2.fromOffset(10, 90),
    BackgroundColor3 = Color3.fromRGB(18, 19, 24),
    BorderSizePixel = 0,
    CanvasSize = UDim2.new(),
    AutomaticCanvasSize = Enum.AutomaticSize.Y,
    ScrollBarThickness = 6,
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, tree)
local layout = make("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }, tree)
make("UIPadding", { PaddingTop = UDim.new(0, 5), PaddingBottom = UDim.new(0, 5) }, tree)

local selectedLabel = make("TextLabel", {
    Size = UDim2.new(1, -20, 0, 22),
    Position = UDim2.new(0, 10, 1, -60),
    BackgroundTransparency = 1,
    Text = "Selecionado: nada",
    TextColor3 = Color3.fromRGB(190, 192, 202),
    TextSize = 13,
    Font = Enum.Font.SourceSans,
    TextXAlignment = Enum.TextXAlignment.Left,
    TextTruncate = Enum.TextTruncate.AtEnd,
}, main)

local save = make("TextButton", {
    Size = UDim2.new(0.58, -12, 0, 34),
    Position = UDim2.new(0, 10, 1, -38),
    BackgroundColor3 = Color3.fromRGB(50, 125, 82),
    Text = "Salvar selecionado",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 14,
    Font = Enum.Font.SourceSansBold,
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, save)

local saveAll = make("TextButton", {
    Size = UDim2.new(0.42, -12, 0, 34),
    Position = UDim2.new(0.58, 2, 1, -38),
    BackgroundColor3 = Color3.fromRGB(65, 88, 140),
    Text = "Salvar jogo",
    TextColor3 = Color3.new(1, 1, 1),
    TextSize = 14,
    Font = Enum.Font.SourceSansBold,
}, main)
make("UICorner", { CornerRadius = UDim.new(0, 6) }, saveAll)

local selected
local expanded = {}
local rows = {}
local refresh

local function pathOf(instance)
    local ok, result = pcall(function() return instance:GetFullName() end)
    return ok and result or instance.Name
end

local function matches(instance)
    local query = string.lower(search.Text or "")
    if query == "" then return true end
    return string.find(string.lower(instance.Name), query, 1, true) ~= nil
        or string.find(string.lower(instance.ClassName), query, 1, true) ~= nil
end

local function selectInstance(instance, label)
    selected = instance
    selectedLabel.Text = "Selecionado: " .. label .. " [" .. instance.ClassName .. "]"
end

local function addRow(instance, depth, hasChildren, isOpen)
    if not matches(instance) then return end
    local row = make("TextButton", {
        Size = UDim2.new(1, -10, 0, 29),
        BackgroundColor3 = selected == instance and Color3.fromRGB(55, 80, 120) or Color3.fromRGB(27, 29, 36),
        BorderSizePixel = 0,
        Text = string.rep("   ", depth) .. (hasChildren and (isOpen and "▾ " or "▸ ") or "  ") .. instance.Name .. "  [" .. instance.ClassName .. "]",
        TextColor3 = Color3.fromRGB(225, 226, 232),
        TextSize = 13,
        Font = Enum.Font.SourceSans,
        TextXAlignment = Enum.TextXAlignment.Left,
        AutoButtonColor = true,
    }, tree)
    rows[#rows + 1] = row
    local pressToken = 0
    local longPressed = false

    local function beginPress()
        pressToken += 1
        local token = pressToken
        longPressed = false
        task.delay(0.55, function()
            if token == pressToken then
                longPressed = true
                selectInstance(instance, pathOf(instance))
                selectedLabel.Text = "Selecionado por toque longo: " .. pathOf(instance)
            end
        end)
    end

    local function endPress()
        pressToken += 1
    end

    row.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            beginPress()
        end
    end)
    row.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.Touch
            or input.UserInputType == Enum.UserInputType.MouseButton1 then
            endPress()
        end
    end)
    row.Activated:Connect(function()
        selectInstance(instance, pathOf(instance))
        if not longPressed and hasChildren then
            expanded[instance] = not expanded[instance]
            refresh()
        end
        longPressed = false
    end)
end

local function appendTree(instance, depth)
    local ok, children = pcall(instance.GetChildren, instance)
    if not ok then return end
    table.sort(children, function(a, b)
        return (a.ClassName .. a.Name) < (b.ClassName .. b.Name)
    end)
    for _, child in children do
        local okChild, grand = pcall(child.GetChildren, child)
        local hasChildren = okChild and #grand > 0
        addRow(child, depth, hasChildren, expanded[child] == true)
        if hasChildren and expanded[child] then
            appendTree(child, depth + 1)
        end
    end
end

refresh = function()
    for _, row in rows do row:Destroy() end
    table.clear(rows)
    appendTree(game, 0)
end

search:GetPropertyChangedSignal("Text"):Connect(refresh)
refresh()

local function saveSelected()
    if not selected or not selected.Parent then
        selectedLabel.Text = "Selecionado: objeto indisponível"
        return
    end
    selectedLabel.Text = "Salvando: " .. pathOf(selected)
    task.spawn(function()
        local ok, result = pcall(SaveInstance, {
            Object = selected,
            IsModel = true,
            SaveNotCreatable = false,
            NilInstances = false,
            SaveBytecode = false,
            TreatUnionsAsParts = false,
            ShowStatus = true,
        })
        if ok then
            selectedLabel.Text = "Salvo: " .. tostring(result)
        else
            selectedLabel.Text = "Falha: " .. tostring(result)
        end
    end)
end

save.Activated:Connect(saveSelected)
saveAll.Activated:Connect(function()
    selectedLabel.Text = "Salvando jogo inteiro..."
    task.spawn(function()
        local ok, result = pcall(SaveInstance, {
            SaveNotCreatable = false,
            NilInstances = false,
            SaveBytecode = false,
            TreatUnionsAsParts = false,
            ShowStatus = true,
        })
        selectedLabel.Text = ok and ("Salvo: " .. tostring(result)) or ("Falha: " .. tostring(result))
    end)
end)

return gui
