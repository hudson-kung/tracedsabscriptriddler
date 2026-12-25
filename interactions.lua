local gui = script.Parent
local panel = gui:WaitForChild("PhoneCanvas")
local inputService = game:GetService("UserInputService")
local scale = panel:FindFirstChild("DeviceScale") or Instance.new("UIScale")
scale.Name = "DeviceScale"
scale.Parent = panel
local function updateScale()
 local camera = workspace.CurrentCamera
 if not camera then return end
 local size = camera.ViewportSize
 scale.Scale = math.min(1, math.max(0.1, (size.X - 16) / 308), math.max(0.1, (size.Y - 16) / 540))
end
local cameraConnection
local function watchCamera()
 if cameraConnection then cameraConnection:Disconnect() end
 local camera = workspace.CurrentCamera
 if camera then cameraConnection = camera:GetPropertyChangedSignal("ViewportSize"):Connect(updateScale) end
 updateScale()
end
workspace:GetPropertyChangedSignal("CurrentCamera"):Connect(watchCamera)
watchCamera()
local pink = Color3.fromRGB(238, 82, 171)
local off = Color3.fromRGB(64, 59, 75)
local white = Color3.fromRGB(240, 235, 247)
local muted = Color3.fromRGB(181, 169, 198)
local buttons = {}
for _, obj in ipairs(gui:GetDescendants()) do
 if obj:IsA("TextButton") and obj.Name ~= "Toggle" then buttons[obj.Text] = obj end
end
local function setSwitch(button, enabled)
 local knob = button:FindFirstChild("Knob")
 local inset = button.AbsoluteSize.Y >= 24 and 4 or 3
 local diameter = knob.AbsoluteSize.X
 button:SetAttribute("Enabled", enabled)
 button.BackgroundColor3 = enabled and pink or off
 knob.Position = UDim2.new(enabled and 1 or 0, enabled and -diameter-inset or inset, 0.5, -diameter/2)
 local label = button.Parent:FindFirstChildWhichIsA("TextLabel")
 if label and (label.Text:find("^AI") or label.Text:find("^LISTEN")) then
  local name = label.Text:match("^(%u+)")
  label.Text = name .. "  · " .. (enabled and "ON" or "OFF")
 end
end
for _, button in ipairs(gui:GetDescendants()) do
 if button:IsA("TextButton") and button.Name == "Toggle" then
  local knob = button:WaitForChild("Knob")
  button:SetAttribute("Enabled", knob.Position.X.Offset > 10)
  local startX, moved
  button.InputBegan:Connect(function(input)
   if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
    startX, moved = input.Position.X, false
   end
  end)
  inputService.InputChanged:Connect(function(input)
   if startX and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
    if math.abs(input.Position.X - startX) > 4 then
     moved = true
     setSwitch(button, input.Position.X >= button.AbsolutePosition.X + button.AbsoluteSize.X / 2)
    end
   end
  end)
  button.Activated:Connect(function()
   if not moved then setSwitch(button, not button:GetAttribute("Enabled")) end
   startX = nil
  end)
  inputService.InputEnded:Connect(function(input)
   if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
    if startX and moved then setSwitch(button, input.Position.X >= button.AbsolutePosition.X + button.AbsoluteSize.X / 2) end
    task.defer(function() startX = nil end)
   end
  end)
 end
end
local answer
for _, obj in ipairs(gui:GetDescendants()) do
 if obj:IsA("TextLabel") and obj.Name == "Body" and obj.Text:find("answer appears") then answer = obj end
end
if buttons.CLEAR and answer then buttons.CLEAR.Activated:Connect(function() answer.Text = "answer appears here..." end) end
for _, name in ipairs({"FAST", "SMART"}) do
 if buttons[name] then buttons[name].Activated:Connect(function()
  for _, option in ipairs({"FAST", "SMART"}) do
   local b = buttons[option]
   b.BackgroundTransparency = option == name and 0 or 1
   b.BackgroundColor3 = pink
   b.TextColor3 = option == name and white or muted
  end
  gui:SetAttribute("Model", name)
 end) end
end
for _, name in ipairs({"Test", "Feed", "Facts", "COPY", "REDEEM"}) do
 if buttons[name] then buttons[name].Activated:Connect(function()
  gui:SetAttribute("LastAction", name)
  local b = buttons[name]
  local previous = b.BackgroundColor3
  b.BackgroundColor3 = pink
  task.delay(.18, function() if b.Parent then b.BackgroundColor3 = previous end end)
 end) end
end
local minimized = false
if buttons["−"] then buttons["−"].Activated:Connect(function()
 minimized = not minimized
 for _, child in ipairs(buttons["−"].Parent:GetChildren()) do
  if child:IsA("GuiObject") and child ~= buttons["−"] then
   if not child:GetAttribute("HeaderElement") then
    if minimized then child:SetAttribute("WasVisible", child.Visible); child.Visible = child.AbsolutePosition.Y < panel.AbsolutePosition.Y + 42
    else child.Visible = child:GetAttribute("WasVisible") ~= false end
   end
  end
 end
 panel.Size = UDim2.fromOffset(308, minimized and 42 or 540)
 buttons["−"].Text = minimized and "+" or "−"
end) end
panel.Active = true
local dragging, dragInput, dragStart, startPosition
panel.InputBegan:Connect(function(input)
 if (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
  and input.Position.Y - panel.AbsolutePosition.Y <= 42 then
  dragging, dragStart, startPosition = true, input.Position, panel.Position
  input.Changed:Connect(function() if input.UserInputState == Enum.UserInputState.End then dragging = false end end)
 end
end)
panel.InputChanged:Connect(function(input)
 if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then dragInput = input end
end)
inputService.InputChanged:Connect(function(input)
 if dragging and input == dragInput then
  local delta = input.Position - dragStart
  panel.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X, startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
 end
end)
