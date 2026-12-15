local InsertService = game:GetService("InsertService")
local Selection = game:GetService("Selection")
local PerformanceAdvisor = require(script.Packages.PerformanceAdvisor)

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
    360,
    280,
    340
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

local analyzeButton = Instance.new("TextButton")
analyzeButton.Name = "AnalyzePerformance"
analyzeButton.LayoutOrder = 3
analyzeButton.Size = UDim2.new(1, 0, 0, 34)
analyzeButton.BackgroundColor3 = Color3.fromRGB(61, 140, 96)
analyzeButton.BorderSizePixel = 0
analyzeButton.Font = Enum.Font.SourceSansBold
analyzeButton.Text = "Analyze Workspace / Selection"
analyzeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
analyzeButton.TextSize = 16
analyzeButton.Parent = frame

local results = Instance.new("ScrollingFrame")
results.Name = "Results"
results.LayoutOrder = 4
results.Size = UDim2.new(1, 0, 0, 170)
results.AutomaticCanvasSize = Enum.AutomaticSize.Y
results.BackgroundTransparency = 1
results.BorderSizePixel = 0
results.CanvasSize = UDim2.new(0, 0, 0, 0)
results.ScrollBarThickness = 6
results.Parent = frame

local status = Instance.new("TextLabel")
status.Name = "Status"
status.Size = UDim2.new(1, -8, 0, 0)
status.AutomaticSize = Enum.AutomaticSize.Y
status.BackgroundTransparency = 1
status.Font = Enum.Font.SourceSans
status.Text = "Only install trusted assets. Performance analysis is local and makes no changes."
status.TextColor3 = Color3.fromRGB(220, 220, 220)
status.TextSize = 14
status.TextWrapped = true
status.TextXAlignment = Enum.TextXAlignment.Left
status.TextYAlignment = Enum.TextYAlignment.Top
status.Parent = results

local busy = false

local function setStatus(message, isError)
    status.Text = message
    status.TextColor3 = if isError then Color3.fromRGB(255, 125, 125) else Color3.fromRGB(220, 220, 220)
    results.CanvasPosition = Vector2.zero
end

installButton.Activated:Connect(function()
    if busy then
        return
    end

    local assetId = tonumber(assetIdInput.Text)
    if not assetId or assetId <= 0 or assetId % 1 ~= 0 then
        setStatus("Enter a positive whole-number asset ID.", true)
        return
    end

    busy = true
    installButton.Text = "Loading..."
    setStatus("Loading asset " .. tostring(assetId) .. "...", false)

    local success, model = pcall(InsertService.LoadAsset, InsertService, assetId)
    if not success then
        setStatus("Asset load failed: " .. tostring(model), true)
        busy = false
        installButton.Text = "Install"
        return
    end

    if not model:IsA("Model") then
        model:Destroy()
        setStatus("The asset did not load as a model.", true)
        busy = false
        installButton.Text = "Install"
        return
    end

    model.Name = "Package_" .. tostring(assetId)
    local selected = Selection:Get()
    model.Parent = selected[1] or workspace
    Selection:Set({ model })

    setStatus("Installed " .. model.Name .. ". Review its contents before use.", false)
    busy = false
    installButton.Text = "Install"
end)

analyzeButton.Activated:Connect(function()
    if busy then
        return
    end

    busy = true
    analyzeButton.Text = "Analyzing..."

    local selected = Selection:Get()
    local root = selected[1] or workspace
    setStatus("Scanning " .. root:GetFullName() .. "...", false)

    local success, result = pcall(PerformanceAdvisor.Analyze, root)
    if not success then
        setStatus("Performance scan failed: " .. tostring(result), true)
    else
        local metrics = result.metrics
        local lines = {
            string.format(
                "Scanned %d instances: %d parts, %d unanchored, %d scripts.",
                metrics.instanceCount,
                metrics.partCount,
                metrics.unanchoredPartCount,
                metrics.scriptCount
            ),
            string.format(
                "%d particle emitters (rate %.0f), %d lights (%d casting shadows).",
                metrics.particleEmitterCount,
                metrics.particleRate,
                metrics.lightCount,
                metrics.shadowCastingLightCount
            ),
        }

        for _, recommendation in ipairs(result.recommendations) do
            table.insert(lines, "- " .. recommendation)
        end
        table.insert(lines, "Local heuristic scan only; no changes made.")
        setStatus(table.concat(lines, "\n"), false)
    end

    busy = false
    analyzeButton.Text = "Analyze Workspace / Selection"
end)

toggleButton.Click:Connect(function()
    widget.Enabled = not widget.Enabled
end)
