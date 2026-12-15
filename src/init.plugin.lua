local InsertService = game:GetService("InsertService")
local Selection = game:GetService("Selection")

local toolbar = plugin:CreateToolbar("Package Loader")
local toggleButton = toolbar:CreateButton(
    "TogglePackageLoader",
    "Open the package loader",
    "rbxassetid://4458901886",
    "Package Loader"
)
toggleButton.ClickableWhenViewportHidden = true

local widgetInfo = DockWidgetPluginGuiInfo.new(
    Enum.InitialDockState.Float,
    false,
    false,
    360,
    200,
    280,
    160
)
local widget = plugin:CreateDockWidgetPluginGui("RobloxPluginLoader", widgetInfo)
widget.Title = "Package Loader"

local frame = Instance.new("Frame")
frame.Name = "Content"
frame.Size = UDim2.fromScale(1, 1)
frame.BackgroundColor3 = Color3.fromRGB(35, 37, 43)
frame.BorderSizePixel = 0
frame.Parent = widget

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 12)
padding.PaddingBottom = UDim.new(0, 12)
padding.PaddingLeft = UDim.new(0, 12)
padding.PaddingRight = UDim.new(0, 12)
padding.Parent = frame

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = frame

local assetIdInput = Instance.new("TextBox")
assetIdInput.Name = "AssetId"
assetIdInput.LayoutOrder = 1
assetIdInput.Size = UDim2.new(1, 0, 0, 34)
assetIdInput.BackgroundColor3 = Color3.fromRGB(52, 55, 63)
assetIdInput.BorderSizePixel = 0
assetIdInput.ClearTextOnFocus = false
assetIdInput.Font = Enum.Font.SourceSans
assetIdInput.PlaceholderText = "Roblox model asset ID"
assetIdInput.Text = ""
assetIdInput.TextColor3 = Color3.fromRGB(240, 240, 240)
assetIdInput.TextSize = 16
assetIdInput.Parent = frame

local installButton = Instance.new("TextButton")
installButton.Name = "Install"
installButton.LayoutOrder = 2
installButton.Size = UDim2.new(1, 0, 0, 34)
installButton.BackgroundColor3 = Color3.fromRGB(0, 120, 215)
installButton.BorderSizePixel = 0
installButton.Font = Enum.Font.SourceSansBold
installButton.Text = "Install"
installButton.TextColor3 = Color3.fromRGB(255, 255, 255)
installButton.TextSize = 16
installButton.Parent = frame

local status = Instance.new("TextLabel")
status.Name = "Status"
status.LayoutOrder = 3
status.Size = UDim2.new(1, 0, 0, 48)
status.BackgroundTransparency = 1
status.Font = Enum.Font.SourceSans
status.Text = "Only load assets you trust; inspect scripts before publishing."
status.TextColor3 = Color3.fromRGB(220, 220, 220)
status.TextSize = 14
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = frame

local installing = false

local function setStatus(message, isError)
    status.Text = message
    status.TextColor3 = if isError then Color3.fromRGB(255, 125, 125) else Color3.fromRGB(220, 220, 220)
end

installButton.Activated:Connect(function()
    if installing then
        return
    end

    local assetId = tonumber(assetIdInput.Text)
    if not assetId or assetId <= 0 or assetId % 1 ~= 0 then
        setStatus("Enter a positive whole-number asset ID.", true)
        return
    end

    installing = true
    installButton.Text = "Loading..."
    setStatus("Loading asset " .. tostring(assetId) .. "...", false)

    local success, model = pcall(InsertService.LoadAsset, InsertService, assetId)
    if not success then
        setStatus("Asset load failed: " .. tostring(model), true)
        installing = false
        installButton.Text = "Install"
        return
    end

    if not model:IsA("Model") then
        model:Destroy()
        setStatus("The asset did not load as a model.", true)
        installing = false
        installButton.Text = "Install"
        return
    end

    model.Name = "Package_" .. tostring(assetId)
    local selected = Selection:Get()
    model.Parent = selected[1] or workspace
    Selection:Set({ model })

    setStatus("Installed " .. model.Name .. ". Review its contents before use.", false)
    installing = false
    installButton.Text = "Install"
end)

toggleButton.Click:Connect(function()
    widget.Enabled = not widget.Enabled
end)
