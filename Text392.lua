--------------------------------------------------
-- TOGGLE
--------------------------------------------------
getgenv().ALARM_ESP = not getgenv().ALARM_ESP

if not getgenv().ALARM_ESP then
	for _,v in pairs(workspace:GetDescendants()) do
		if v.Name == "ESP_BOX" or v.Name == "ESP_TEXT" then
			v:Destroy()
		end
	end
	return
end

--------------------------------------------------

repeat task.wait() until game:IsLoaded()

local workspace = game:GetService("Workspace")

local alarmsFolder = workspace:WaitForChild("Map")
	:WaitForChild("Util")
	:WaitForChild("Alarms")

local enemiesFolder = workspace:WaitForChild("Enemies")

--------------------------------------------------
-- FUNCIONES
--------------------------------------------------

local function getModelSize(model)
	local cf, size = model:GetBoundingBox()
	return cf, size
end

local function createText(part, color)
	if part:FindFirstChild("ESP_TEXT") then return end

	local billboard = Instance.new("BillboardGui")
	billboard.Name = "ESP_TEXT"
	billboard.Size = UDim2.new(0,100,0,40)
	billboard.StudsOffset = Vector3.new(0,3,0)
	billboard.AlwaysOnTop = true

	local text = Instance.new("TextLabel")
	text.Size = UDim2.new(1,0,1,0)
	text.BackgroundTransparency = 1
	text.Text = "ALARM!!"
	text.TextColor3 = color
	text.TextStrokeColor3 = Color3.fromRGB(0,0,0)
	text.TextStrokeTransparency = 0
	text.TextScaled = true
	text.Font = Enum.Font.SourceSansBold

	text.Parent = billboard
	billboard.Parent = part
end

local function createBox(part, color)
	if part:FindFirstChild("ESP_BOX") then return end

	local model = part:FindFirstChildOfClass("Model")
	if not model then return end

	local cf, size = getModelSize(model)

	local box = Instance.new("BoxHandleAdornment")
	box.Name = "ESP_BOX"
	box.Adornee = part
	box.AlwaysOnTop = true
	box.ZIndex = 10
	box.Size = size
	box.CFrame = part.CFrame:ToObjectSpace(cf)
	box.Color3 = color
	box.Transparency = 0.5
	box.Parent = part
end

local function removeESP(part)
	local box = part:FindFirstChild("ESP_BOX")
	if box then box:Destroy() end

	local text = part:FindFirstChild("ESP_TEXT")
	if text then text:Destroy() end
end

--------------------------------------------------
-- LOGICA
--------------------------------------------------

local function updatePart(part)
	if not getgenv().ALARM_ESP then return end
	if not part:IsA("BasePart") or part.Name ~= "Part" then return end

	local prompt = part:FindFirstChildOfClass("ProximityPrompt")
	if not prompt then
		removeESP(part)
		return
	end

	local ceo = enemiesFolder:FindFirstChild("CEO")

	local color

	if prompt.Enabled then
		color = Color3.fromRGB(255,0,0)
	elseif ceo then
		color = Color3.fromRGB(0,255,0)
	else
		removeESP(part)
		return
	end

	createBox(part, color)
	createText(part, color)
end

--------------------------------------------------
-- LOOP CONTROLADO
--------------------------------------------------

task.spawn(function()
	while getgenv().ALARM_ESP do
		for _, part in pairs(alarmsFolder:GetChildren()) do
			updatePart(part)
		end
		task.wait(1)
	end
end)

--------------------------------------------------
-- EVENTOS
--------------------------------------------------

alarmsFolder.ChildAdded:Connect(function(part)
	task.wait(0.2)
	updatePart(part)
end)

alarmsFolder.ChildRemoved:Connect(function(part)
	if part:IsA("BasePart") then
		removeESP(part)
	end
end)
