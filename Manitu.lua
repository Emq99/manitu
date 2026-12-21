-- MANITU UI library, single-file build for executors. Paste PART 1, then PART 2 directly under it.
local __modules, __cache = {}, {}
local __destroying = Instance.new("BindableEvent")
local __parent = {}
function __parent:WaitForChild(name) return name end
function __parent:FindFirstChild(name) return name end
local script = { Parent = __parent, Destroying = __destroying.Event }
local __require = require
local function require(name)
	local build = __modules[name]
	if not build then return __require(name) end
	if __cache[name] == nil then __cache[name] = build() end
	return __cache[name]
end
__modules["MANITU"] = function()
-- MANITU, adapted from the supplied UI source for Roblox Studio.
local library = {flags = {},currenttab = nil,locked = false, destroyed = false, ExecutorIcons = {}}
local connections = {}
local function connect(signal, fn)
 local c = signal:Connect(fn)
 table.insert(connections,c)
 return c
end

-- Everything shutdown has to undo. Scripts using the library register through library:Connect,
-- library:OnShutdown and library.task so that library:Shutdown() can stop their work too.
local cleanups,toggles,threads = {},{},{}
local closing = false
local rawtask = task
local function scheduleTracked(schedule,...)
 if library.destroyed then return nil end
 local thread=schedule(...)
 threads[thread]=true
 return thread
end
local task = {
 wait=rawtask.wait,
 spawn=function(fn,...)
  if library.destroyed then return nil end
  local thread=coroutine.create(fn)
  threads[thread]=true
  rawtask.spawn(thread,...)
  return thread
 end,
 delay=function(seconds,fn,...) return scheduleTracked(rawtask.delay,seconds,fn,...) end,
 defer=function(fn,...) return scheduleTracked(rawtask.defer,fn,...) end,
 cancel=function(thread) if thread then pcall(rawtask.cancel,thread) end end,
}
library.task = task
function library:Connect(signal,fn)
 if library.destroyed then return nil end
 return connect(signal,fn)
end
function library:OnShutdown(fn) table.insert(cleanups,fn) end
local mouse = game.Players.LocalPlayer:GetMouse()

local theme = {
 main = Color3.fromRGB(15,16,20),
 secondary = Color3.fromRGB(22,23,29),
 accent = Color3.fromRGB(28,29,37),
 accentsecondary = Color3.fromRGB(43,43,56),
 textcolor = Color3.fromRGB(234,233,242),
 lightcontrast = Color3.fromRGB(165,139,255)
}

local function UnHideContent(path, name)
	for i,v in next, path:GetChildren() do
		if v:IsA"Frame" and v.Name == "Section"..name then
			v.Visible = true
		else
			if v:IsA"Frame" and v.Name ~= "Section"..name then
				v.Visible = false
			end
		end
	end
end

local tabchanging = false
local function changetab(info)
 local holder,button=info[1],info[2]
 if not button then return end
 local tween=game:GetService("TweenService")
 if library.currenttab then
  local old=library.currenttab[2]
  if old and old.Parent then
   old.BackgroundTransparency=1
   old.Icon.ImageColor3=theme.textcolor
   old.TextLabel.TextColor3=theme.textcolor
   local dot=old.TextLabel:FindFirstChild("SelectedDot")
   if dot then dot.Visible=false end
  end
 end
 UnHideContent(holder,button.Name)
 button.BackgroundTransparency=0
 tween:Create(button,TweenInfo.new(.16),{BackgroundColor3=theme.accentsecondary}):Play()
 button.Icon.ImageColor3=theme.textcolor
 button.TextLabel.TextColor3=theme.textcolor
 local dot=button.TextLabel:FindFirstChild("SelectedDot")
 if dot then dot.Visible=true end
 if library.tabPillTitle then
  library.tabPillTitle.Text=button.Name
  library.tabPillTitle.Parent.Size=UDim2.fromOffset(math.clamp(42+#button.Name*7,84,180),32)
 end
 library.currenttab={holder,button}
end

local function drag(frame, hold) -- Skidded from Kiriot or Wally ~V3rmillion~
	if not hold then
		hold = frame
	end
	local dragging
	local dragInput
	local dragStart
	local startPos

	local function update(input)
		local scale=frame:FindFirstChildWhichIsA("UIScale")
		local delta = (input.Position - dragStart)/(scale and scale.Scale or 1)
		frame.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
	end

	hold.InputBegan:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 then
			dragging = true
			dragStart = input.Position
			startPos = frame.Position

			input.Changed:Connect(function()
				if input.UserInputState == Enum.UserInputState.End then
					dragging = false
				end
			end)
		end
	end)

	frame.InputChanged:Connect(function(input)
		if input.UserInputType == Enum.UserInputType.MouseMovement then
			dragInput = input
		end
	end)

	connect(game:GetService("UserInputService").InputChanged,function(input)
		if input == dragInput and dragging then
			update(input)
		end
	end)
end

local function SetParent()
 return game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui")
end

function library:Create(id)
 if library.DestroyUI then library:DestroyUI() end
 library.destroyed = false
 closing = false
 library.currenttab = nil
 library.locked = false
 library.flags = {}
	if SetParent():FindFirstChild("MANITU") then
		SetParent():FindFirstChild("MANITU"):Destroy()
	end
	local Silent = Instance.new("ScreenGui")
	local Main = Instance.new("Frame")
	local MainC = Instance.new("UICorner")
	local Side = Instance.new("Frame")
	local SideC = Instance.new("UICorner")
	local ImgBar = Instance.new("Frame")
	local Logo = Instance.new("ImageLabel")
	local TabHolder = Instance.new("ScrollingFrame")
	local TabHolderL = Instance.new("UIListLayout")
	local SideBar = Instance.new("Frame")
	local NotifyHolder = Instance.new("Frame")
	local NotifyHolderLL = Instance.new("UIListLayout")
	local NotifyHolder_2 = Instance.new("UIPadding")
	local Search = Instance.new("TextBox")
	local UICorner = Instance.new("UICorner")
	local SearchP = Instance.new("UIPadding")
	local SIcon = Instance.new("ImageLabel")
	local Holder = Instance.new("ScrollingFrame")
	local HolderL = Instance.new("UIListLayout")
	local HolderP = Instance.new("UIPadding")

	Silent.Name = "MANITU"
	Silent.Parent = SetParent()
	Silent.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

	Main.Name = "Main"
	Main.Parent = Silent
	Main.BackgroundColor3 = theme.main
	Main.BorderSizePixel = 0
	Main.Size = UDim2.fromOffset(760, 490)
	local uiScale=Instance.new("UIScale"); uiScale.Parent=Main
	local camera=workspace.CurrentCamera
	local function fit()
	 if camera then
	  local v=camera.ViewportSize
	  uiScale.Scale=math.max(.15,math.min(1,(v.X-20)/760,(v.Y-45)/490))
	 end
	end
	fit()
	if camera then connect(camera:GetPropertyChangedSignal("ViewportSize"),fit) end
	Main.ClipsDescendants = false
	Main.AnchorPoint = Vector2.new(0.5,0.5)
	Main.Position = UDim2.new(0.5,0,0.5,0)

	MainC.CornerRadius = UDim.new(0, 16)
	MainC.Name = "MainC"
	MainC.Parent = Main

	Side.Name = "Side"
	Side.Parent = Main
	Side.BackgroundColor3 = theme.secondary
	Side.BorderSizePixel = 0
	Side.Size = UDim2.new(0, 214, 1, 0)

	SideC.CornerRadius = UDim.new(0, 16)
	SideC.Name = "SideC"
	SideC.Parent = Side

	ImgBar.Name = "ImgBar"
	ImgBar.Parent = Side
	ImgBar.BackgroundColor3 = theme.main
	ImgBar.BorderSizePixel = 0
	ImgBar.Position = UDim2.fromOffset(12, 55)
	ImgBar.Size = UDim2.fromOffset(190, 1)

	Logo.Name = "Logo"
	Logo.Parent = Side
	Logo.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	Logo.BackgroundTransparency = 1.000
	Logo.BorderSizePixel = 0
	Logo.Position = UDim2.fromOffset(16, 16)
	Logo.Size = UDim2.fromOffset(26, 26)

	Logo.Image = ""
	-- Silhouette sampled from the supplied MANITU emblem.
	local mask = {{1,2,2},{54,2,1},{1,3,3},{52,3,3},{1,4,4},{51,4,4},{1,5,5},{50,5,5},{1,6,7},{49,6,6},{1,7,8},{48,7,7},{1,8,10},{46,8,9},{1,9,11},{45,9,10},{1,10,12},{44,10,11},{1,11,13},{43,11,12},{1,12,14},{42,12,13},{1,13,16},{40,13,15},{1,14,17},{39,14,16},{1,15,5},{7,15,12},{38,15,17},{1,16,5},{8,16,12},{37,16,18},{1,17,6},{9,17,12},{36,17,12},{50,17,5},{1,18,6},{11,18,11},{36,18,11},{49,18,6},{1,19,7},{12,19,11},{35,19,11},{49,19,6},{1,20,7},{13,20,11},{34,20,11},{48,20,7},{1,21,8},{14,21,11},{33,21,11},{48,21,7},{1,22,8},{15,22,11},{32,22,11},{47,22,8},{1,23,8},{16,23,10},{31,23,10},{47,23,8},{1,24,8},{17,24,10},{30,24,10},{47,24,8},{1,25,8},{18,25,9},{30,25,9},{46,25,9},{1,26,8},{19,26,9},{29,26,9},{46,26,9},{1,27,9},{20,27,8},{29,27,8},{46,27,9},{1,28,9},{13,28,2},{21,28,16},{42,28,1},{46,28,9},{1,29,9},{14,29,2},{22,29,14},{41,29,2},{46,29,9},{1,30,9},{14,30,3},{23,30,12},{40,30,3},{46,30,9},{1,31,9},{14,31,4},{23,31,11},{39,31,4},{46,31,9},{1,32,9},{14,32,5},{24,32,9},{38,32,4},{46,32,9},{1,33,9},{15,33,5},{25,33,8},{37,33,5},{46,33,9},{1,34,9},{15,34,6},{25,34,7},{36,34,6},{46,34,9},{1,35,9},{16,35,5},{26,35,5},{36,35,5},{46,35,9},{1,36,9},{16,36,6},{26,36,4},{35,36,6},{46,36,9},{1,37,9},{17,37,5},{27,37,3},{34,37,6},{46,37,9},{1,38,9},{18,38,5},{27,38,2},{34,38,5},{46,38,9},{1,39,9},{18,39,5},{27,39,2},{34,39,4},{46,39,9},{1,40,9},{19,40,4},{27,40,1},{33,40,4},{46,40,9},{1,41,9},{20,41,4},{33,41,4},{46,41,9},{1,42,9},{21,42,3},{33,42,3},{46,42,9},{1,43,9},{21,43,3},{33,43,2},{45,43,10},{2,44,8},{22,44,2},{33,44,2},{45,44,9},{2,45,9},{22,45,2},{33,45,2},{45,45,9},{3,46,8},{22,46,2},{33,46,1},{45,46,8},{4,47,7},{22,47,1},{33,47,1},{44,47,8},{5,48,7},{22,48,1},{44,48,7},{6,49,6},{43,49,7},{7,50,6},{43,50,6},{9,51,5},{42,51,5},{11,52,3},{41,52,5},{13,53,2},{41,53,3},{15,54,1},{40,54,1}}
	for _,r in ipairs(mask) do
	 local y=r[2]/55
	 local color
	 if y<.5 then color=Color3.fromRGB(255,151,15):Lerp(Color3.fromRGB(250,48,98),y*2)
	 else color=Color3.fromRGB(250,48,98):Lerp(Color3.fromRGB(155,35,244),(y-.5)*2) end
	 local piece=Instance.new("Frame")
	 piece.Parent=Logo; piece.BorderSizePixel=0; piece.BackgroundColor3=color
	 piece.Position=UDim2.fromScale(r[1]/56,r[2]/56)
	 piece.Size=UDim2.fromScale(r[3]/56,1/56)
	 piece.ZIndex=Logo.ZIndex
	end
	local brand = Instance.new("TextLabel")
	brand.Parent = Side
	brand.BackgroundTransparency = 1
	brand.Position = UDim2.fromOffset(52, 13)
	brand.Size = UDim2.fromOffset(140, 32)
	brand.Font = Enum.Font.GothamBold
	brand.Text = "manitu"
	brand.TextColor3 = theme.textcolor
	brand.TextSize = 15
	brand.TextXAlignment = Enum.TextXAlignment.Left

	TabHolder.Name = "TabHolder"
	TabHolder.Parent = Side
	TabHolder.Active = true
	TabHolder.BackgroundColor3 = Color3.fromRGB(48, 49, 54)
	TabHolder.BackgroundTransparency = 1.000
	TabHolder.BorderColor3 = Color3.fromRGB(27, 42, 53)
	TabHolder.BorderSizePixel = 0
	TabHolder.Position = UDim2.fromOffset(12, 68)
	TabHolder.Size = UDim2.new(0, 190, 1, -132)
	TabHolder.CanvasSize = UDim2.new(0, 0, 0, 0)
	TabHolder.ScrollBarThickness = 0

	TabHolderL.Name = "TabHolderL"
	TabHolderL.Parent = TabHolder
	TabHolderL.HorizontalAlignment = Enum.HorizontalAlignment.Left
	TabHolderL.SortOrder = Enum.SortOrder.LayoutOrder
	TabHolderL.Padding = UDim.new(0, 5)

	SideBar.Name = "SideBar"
	SideBar.Parent = Main
	SideBar.BackgroundColor3 = theme.secondary
	SideBar.BorderSizePixel = 0
	SideBar.Position = UDim2.fromOffset(213, 0)
	SideBar.Size = UDim2.new(0, 1, 1, 0)
	SideBar.ZIndex = 0

	NotifyHolder.Name = "NotifyHolder"
	NotifyHolder.Parent = Main
	NotifyHolder.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	NotifyHolder.BackgroundTransparency = 1.000
	NotifyHolder.BorderSizePixel = 0
	NotifyHolder.Position = UDim2.new(1, -256, 0, 12)
	NotifyHolder.Size = UDim2.fromOffset(248, 450)
	NotifyHolder.ZIndex = 30

	NotifyHolderLL.Name = "NotifyHolderLL"
	NotifyHolderLL.Parent = NotifyHolder
	NotifyHolderLL.SortOrder = Enum.SortOrder.LayoutOrder
	NotifyHolderLL.Padding = UDim.new(0, 5)

	NotifyHolder_2.Name = "NotifyHolder"
	NotifyHolder_2.Parent = NotifyHolder
	NotifyHolder_2.PaddingLeft = UDim.new(0, 3)

	-- Search field: rounded container, icon in its own slot on the left, TextBox beside it.
	-- (A UIPadding on the TextBox also shifts its child icon, which put the icon on top of the text.)
	local SearchBox = Instance.new("Frame")
	SearchBox.Name = "SearchBox"
	SearchBox.Parent = TabHolder
	SearchBox.BackgroundColor3 = theme.accent
	SearchBox.BorderSizePixel = 0
	SearchBox.Size = UDim2.fromOffset(190, 34)
	SearchBox.LayoutOrder = -1

	Search.Name = "Search"
	Search.Parent = SearchBox
	Search.BackgroundTransparency = 1
	Search.BorderSizePixel = 0
	Search.Position = UDim2.fromOffset(36, 0)
	Search.Size = UDim2.new(1, -44, 1, 0)
	Search.ClipsDescendants = true
	Search.Font = Enum.Font.GothamMedium
	Search.Text = ""
	Search.PlaceholderText = "Search"
	Search.PlaceholderColor3 = Color3.fromRGB(146,146,160)
	Search.ClearTextOnFocus = false
	Search.TextColor3 = Color3.fromRGB(255, 255, 255)
	Search.TextSize = 13.000
	Search.TextXAlignment = Enum.TextXAlignment.Left

	UICorner.CornerRadius = UDim.new(0, 9)
	UICorner.Parent = SearchBox

	SearchP.Name = "SearchP"
	-- (no padding on the TextBox: the icon slot is handled by SearchBox)

	SIcon.Name = "SIcon"
	SIcon.Parent = SearchBox
	SIcon.BackgroundTransparency = 1.000
	SIcon.BorderSizePixel = 0
	SIcon.AnchorPoint = Vector2.new(0, 0.5)
	SIcon.Position = UDim2.new(0, 10, 0.5, 0)
	SIcon.Size = UDim2.fromOffset(17,17)
	SIcon.Image = "rbxassetid://6031154871"

	Holder.Name = "Holder"
	Holder.Parent = Main
	Holder.Active = true
	Holder.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
	Holder.BackgroundTransparency = 1.000
	Holder.BorderSizePixel = 0
	Holder.Position = UDim2.fromOffset(234, 60)
	Holder.Size = UDim2.new(1, -250, 1, -72)
	Holder.CanvasSize = UDim2.new(0, 0, 0, 0)
	Holder.ScrollBarThickness = 3
	Holder.ScrollBarImageColor3 = theme.accentsecondary
	Holder.Visible = true

	HolderL.Name = "HolderL"
	HolderL.Parent = Holder
	HolderL.HorizontalAlignment = Enum.HorizontalAlignment.Left
	HolderL.SortOrder = Enum.SortOrder.LayoutOrder
	HolderL.Padding = UDim.new(0, 5)

	HolderP.Name = "HolderP"
	HolderP.Parent = Holder
	HolderP.PaddingTop = UDim.new(0, 5)

	TabHolderL:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
		TabHolder.CanvasSize = UDim2.new(0, 0, 0, TabHolderL.AbsoluteContentSize.Y + 15)
	end)

	
	local function rounded(obj,radius)
	 local c=Instance.new("UICorner"); c.CornerRadius=UDim.new(0,radius); c.Parent=obj
	end
	local function outline(obj)
	 local line=Instance.new("UIStroke"); line.Color=Color3.fromRGB(47,48,61); line.Thickness=1; line.Parent=obj
	end
	local pill=Instance.new("Frame")
	pill.Parent=Main; pill.BackgroundColor3=theme.accent; pill.BorderSizePixel=0
	pill.Position=UDim2.fromOffset(234,15); pill.Size=UDim2.fromOffset(100,32); rounded(pill,16); outline(pill)
	local pip=Instance.new("Frame"); pip.Parent=pill; pip.BackgroundColor3=theme.lightcontrast
	pip.BorderSizePixel=0; pip.Position=UDim2.fromOffset(12,13); pip.Size=UDim2.fromOffset(7,7); rounded(pip,7)
	local categories, tabCategories = {}, {}
	local pillTitle=Instance.new("TextLabel")
	pillTitle.Parent=pill; pillTitle.BackgroundTransparency=1; pillTitle.Position=UDim2.fromOffset(26,0)
	pillTitle.Size=UDim2.new(1,-30,1,0); pillTitle.Text=""; pillTitle.Font=Enum.Font.GothamMedium
	pillTitle.TextSize=12; pillTitle.TextColor3=theme.textcolor; pillTitle.TextXAlignment=Enum.TextXAlignment.Left
	library.tabPillTitle=pillTitle
	local function refreshNav()
	 local q=Search.Text:lower()
	 for _,v in ipairs(TabHolder:GetChildren()) do
	  if v:IsA("TextButton") then
	   local category=tabCategories[v]
	   if categories[v] then
	    v.Visible=q==""
	   else
	    v.Visible=(q~="" and v.Name:lower():find(q,1,true)~=nil) or (q=="" and (not category or category.expanded))
	   end
	  end
	 end
	end
	Search:GetPropertyChangedSignal("Text"):Connect(refreshNav)

	local footer=Instance.new("Frame")
	footer.Parent=Side; footer.BackgroundColor3=theme.accent; footer.BorderSizePixel=0
	footer.Position=UDim2.new(0,12,1,-52); footer.Size=UDim2.fromOffset(190,40); rounded(footer,11); outline(footer)
	local player=game:GetService("Players").LocalPlayer
	local face=Instance.new("ImageLabel"); face.Parent=footer; face.BackgroundColor3=theme.accentsecondary
	face.BorderSizePixel=0; face.Position=UDim2.fromOffset(8,6); face.Size=UDim2.fromOffset(28,28); rounded(face,14)
	task.spawn(function()
	 local ok,url=pcall(function() return game:GetService("Players"):GetUserThumbnailAsync(player.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150) end)
	 if ok and face.Parent then face.Image=url end
	end)
	local who=Instance.new("TextLabel"); who.Parent=footer; who.BackgroundTransparency=1
	who.Position=UDim2.fromOffset(44,3); who.Size=UDim2.fromOffset(105,18); who.Text=player.DisplayName
	who.TextTruncate=Enum.TextTruncate.AtEnd; who.Font=Enum.Font.GothamBold; who.TextSize=11
	who.TextColor3=theme.textcolor; who.TextXAlignment=Enum.TextXAlignment.Left
	local handle=Instance.new("TextLabel"); handle.Parent=footer; handle.BackgroundTransparency=1
	handle.Position=UDim2.fromOffset(44,19); handle.Size=UDim2.fromOffset(105,16); handle.Text="@"..player.Name
	handle.TextTruncate=Enum.TextTruncate.AtEnd; handle.Font=Enum.Font.Gotham; handle.TextSize=10
	handle.TextColor3=Color3.fromRGB(150,150,166); handle.TextXAlignment=Enum.TextXAlignment.Left
	local gear=Instance.new("TextButton"); gear.Parent=footer; gear.BackgroundColor3=theme.accentsecondary
	gear.Position=UDim2.new(1,-33,0,7); gear.Size=UDim2.fromOffset(26,26); gear.Text="⚙"
	gear.TextColor3=theme.textcolor; gear.Font=Enum.Font.Gotham; gear.TextSize=15; rounded(gear,8)
	local popup=Instance.new("Frame"); popup.Parent=Main; popup.BackgroundColor3=theme.accent
	popup.AnchorPoint=Vector2.new(.5,.5); popup.Position=UDim2.fromScale(.5,.5); popup.Size=UDim2.fromOffset(220,164)
	popup.Visible=false; popup.ZIndex=20; rounded(popup,12); outline(popup)
	local caption=Instance.new("TextLabel"); caption.Parent=popup; caption.BackgroundTransparency=1
	caption.Position=UDim2.fromOffset(12,8); caption.Size=UDim2.fromOffset(196,24); caption.Text="Interface settings"
	caption.Font=Enum.Font.GothamBold; caption.TextSize=13; caption.TextColor3=theme.textcolor; caption.ZIndex=21
	local function popupButton(text,x,fn)
	 local btn=Instance.new("TextButton"); btn.Parent=popup; btn.Position=UDim2.fromOffset(x,44)
	 btn.Size=UDim2.fromOffset(94,32); btn.Text=text; btn.Font=Enum.Font.GothamMedium; btn.TextSize=12
	 btn.BackgroundColor3=theme.accentsecondary; btn.TextColor3=theme.textcolor; btn.ZIndex=21; rounded(btn,8)
	 btn.Activated:Connect(fn)
	end
	popupButton("Reset position",10,function() Main.Position=UDim2.fromScale(.5,.5); popup.Visible=false end)
	popupButton("Close",114,function() popup.Visible=false end)
	gear.Activated:Connect(function() popup.Visible=not popup.Visible end)

	function library:Notify(title,msg,options,callback)
	 if library.destroyed then return end
	 assert(title and msg,"A title and message are required")
	 local tween=game:GetService("TweenService")
	 local card=Instance.new("CanvasGroup"); card.Parent=NotifyHolder
	 card.BackgroundColor3=theme.accent; card.BorderSizePixel=0
	 card.Size=UDim2.fromOffset(244,options and 94 or 62); card.GroupTransparency=1
	 rounded(card,10); outline(card)
	 local h=Instance.new("TextLabel"); h.Parent=card; h.BackgroundTransparency=1
	 h.Position=UDim2.fromOffset(12,5); h.Size=UDim2.new(1,-24,0,22)
	 h.Text=title; h.Font=Enum.Font.GothamBold; h.TextSize=13
	 h.TextColor3=theme.textcolor; h.TextXAlignment=Enum.TextXAlignment.Left
	 local d=Instance.new("TextLabel"); d.Parent=card; d.BackgroundTransparency=1
	 d.Position=UDim2.fromOffset(12,26); d.Size=UDim2.new(1,-24,0,30)
	 d.Text=msg; d.Font=Enum.Font.Gotham; d.TextSize=11; d.TextWrapped=true
	 d.TextColor3=Color3.fromRGB(160,160,177); d.TextXAlignment=Enum.TextXAlignment.Left
	 tween:Create(card,TweenInfo.new(.18),{GroupTransparency=0}):Play()
	 local closed=false
	 local function close(value)
	  if closed or not card.Parent then return end
	  closed=true
	  if options and callback then task.spawn(callback,value) end
	  tween:Create(card,TweenInfo.new(.18),{GroupTransparency=1}):Play()
	  task.delay(.2,function() if card.Parent then card:Destroy() end end)
	 end
	 if options then
	  for i,choice in ipairs({"Accept","Decline"}) do
	   local btn=Instance.new("TextButton"); btn.Parent=card
	   btn.Position=UDim2.fromOffset(12+(i-1)*112,61); btn.Size=UDim2.fromOffset(106,24)
	   btn.BackgroundColor3=theme.accentsecondary; btn.TextColor3=theme.textcolor
	   btn.Font=Enum.Font.GothamMedium; btn.TextSize=11; btn.Text=choice
	   rounded(btn,7); btn.Activated:Connect(function() close(i==1) end)
	  end
	 else
	  task.delay(5,function() close(nil) end)
	 end
	end

	function library:ProgressNoti(title,max,precentige)
		local precentige = precentige or false
		assert(title,"a title is required to create a progress notification")
		assert(max,"a maximum number is required")

		local ProgressNotify = Instance.new("Frame")
		local ProgressNotifyC = Instance.new("UICorner")
		local Title = Instance.new("TextLabel")
		local Inner = Instance.new("Frame")
		local InnerC = Instance.new("UICorner")
		local Bar = Instance.new("Frame")
		local BarC = Instance.new("UICorner")
		local Back = Instance.new("Frame")
		local BackC = Instance.new("UICorner")
		local Percent = Instance.new("TextLabel")
		local BackLL = Instance.new("UIListLayout")
		local BackP = Instance.new("UIPadding")

		ProgressNotify.Name = "ProgressNotify"
		ProgressNotify.Parent = NotifyHolder
		ProgressNotify.BackgroundColor3 =  theme.main
		ProgressNotify.BorderSizePixel = 0
		ProgressNotify.ClipsDescendants = true
		ProgressNotify.Position = UDim2.new(-1, 3, 0.147582695, 0)
		ProgressNotify.Size = UDim2.new(0, 255, 0, 42)

		ProgressNotifyC.CornerRadius = UDim.new(0, 8)
		ProgressNotifyC.Name = "ProgressNotifyC"
		ProgressNotifyC.Parent = ProgressNotify

		Title.Name = "Title"
		Title.Parent = ProgressNotify
		Title.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Title.BackgroundTransparency = 1.000
		Title.BorderSizePixel = 0
		Title.Size = UDim2.new(0, 186, 0, 24)
		Title.Font = Enum.Font.GothamBold
		Title.Text = " 		"..title
		Title.TextColor3 = theme.textcolor
		Title.TextSize = 13.000
		Title.TextWrapped = true
		Title.TextXAlignment = Enum.TextXAlignment.Left

		Inner.Name = "Inner"
		Inner.Parent = ProgressNotify
		Inner.BackgroundColor3 = theme.accentsecondary
		Inner.BorderSizePixel = 0
		Inner.Position = UDim2.new(0.0235294122, 0, 0.68778044, 0)
		Inner.Size = UDim2.new(0, 243, 0, 5)
		Inner.ZIndex = 3

		InnerC.CornerRadius = UDim.new(55, 1)
		InnerC.Name = "InnerC"
		InnerC.Parent = Inner

		Bar.Name = "Bar"
		Bar.Parent = Inner
		Bar.BackgroundColor3 = theme.textcolor
		Bar.BorderSizePixel = 0
		Bar.Size = UDim2.new(0, 0, 0, 5)
		Bar.ZIndex = 3

		BarC.CornerRadius = UDim.new(1, 0)
		BarC.Name = "BarC"
		BarC.Parent = Bar

		Back.Name = "Back"
		Back.Parent = ProgressNotify
		Back.BackgroundColor3 = Color3.fromRGB(54, 57, 64)
		Back.BorderSizePixel = 0
		Back.ClipsDescendants = true
		Back.Position = UDim2.new(-0.0117647061, 3, 0.00472586509, 0)
		Back.Size = UDim2.new(0, 255, 0, 42)
		Back.ZIndex = 0
		Back.Transparency = 1

		BackC.CornerRadius = UDim.new(0, 8)
		BackC.Name = "BackC"
		BackC.Parent = Back

		Percent.Name = "Percent"
		Percent.Parent = Back
		Percent.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
		Percent.BackgroundTransparency = 1.000
		Percent.BorderSizePixel = 0
		Percent.Position = UDim2.new(0.514403224, 0, 0, 0)
		Percent.Size = UDim2.new(0, 40, 0, 13)
		Percent.Font = Enum.Font.GothamBold
		Percent.Text = (precentige and "0%" or "0/"..tostring(max))
		Percent.TextColor3 = theme.textcolor
		Percent.TextSize = 13.000
		Percent.TextWrapped = true
		Percent.TextXAlignment = Enum.TextXAlignment.Right

		BackLL.Name = "BackLL"
		BackLL.Parent = Back
		BackLL.HorizontalAlignment = Enum.HorizontalAlignment.Right
		BackLL.SortOrder = Enum.SortOrder.LayoutOrder

		BackP.Name = "BackP"
		BackP.Parent = Back
		BackP.PaddingRight = UDim.new(0, 8)
		BackP.PaddingTop = UDim.new(0, 5)

		local function Close()
			game:GetService('TweenService'):Create(Inner, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
			game:GetService('TweenService'):Create(Bar, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
			game:GetService('TweenService'):Create(Title, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
			game:GetService('TweenService'):Create(Percent, TweenInfo.new(0.5), {TextTransparency = 1}):Play()
			game:GetService('TweenService'):Create(ProgressNotify, TweenInfo.new(0.5), {BackgroundTransparency = 1}):Play()
			task.wait(1)
			ProgressNotify:Destroy()
		end

		Percent:GetPropertyChangedSignal("Text"):Connect(function()
			if Percent.Text == tostring(max).."/"..tostring(max) or Percent.Text == "100%" then
				Close()
			end
		end)

		local cnum = 0

		local funcs = {
			Update = function(value)
				local newvalue = precentige and cnum + 1 or (string.split(Percent.Text,"/")[1]) + 1
				local percent = newvalue/max
				local dec = math.floor(percent * 100)
				percent = math.clamp(percent, 0, 1)
				Bar:TweenSize(UDim2.new(percent, 0, 0, 5),"Out","Sine",.1,false)
				if not precentige then
					Percent.Text = tostring(newvalue).."/"..max
				else
					Percent.Text = dec..'%'
					cnum = newvalue
				end
			end
		}
		return funcs
	end

	function library:LockUI(value)
		if library.locked and value then
			library:Notify("Error!","UI is already locked",false)
			return
		end
		library.locked = value
		if library.currenttab then library.currenttab[1].ScrollingEnabled = not value end
		if value then
			library:Notify("Warning","UI has been locked until the current task has been completed")
		else
			library:Notify("Notice","UI has been unlocked and the task has been completed")
		end
	end

	function library:Shutdown() library:DestroyUI() end -- permanent exit (X button); HideUi only hides

	function library:DestroyUI()
		if closing or library.destroyed then return end
		closing = true
		-- Switch features off first, while their callbacks can still run and restore state.
		for _, toggle in ipairs(toggles) do
			local ok, err = pcall(function() if toggle:Get() then toggle:Set(false) end end)
			if not ok then warn("[MANITU] shutdown toggle: " .. tostring(err)) end
		end
		for _, cleanup in ipairs(cleanups) do
			local ok, err = pcall(cleanup)
			if not ok then warn("[MANITU] shutdown cleanup: " .. tostring(err)) end
		end
		library.destroyed = true
		for thread in pairs(threads) do
			if thread ~= coroutine.running() then pcall(rawtask.cancel, thread) end
		end
		table.clear(threads); table.clear(toggles); table.clear(cleanups)
		if library._stopEffects then library._stopEffects(); library._stopEffects=nil end
		if library._prevMouseIcon~=nil then game:GetService("UserInputService").MouseIcon=library._prevMouseIcon; library._prevMouseIcon=nil end
		for _, connection in ipairs(connections) do connection:Disconnect() end
		table.clear(connections)
		if Silent.Parent then Silent:Destroy() end
		library.currenttab = nil
	end

	local active = true
	function library:HideUi()
		active = not active
		Silent.Enabled = active and true or false
	end

	function library:SelectPage(pagename)
		local FTab
		for i,v in next, TabHolder:GetChildren() do
			if v:IsA("TextButton") and v:FindFirstChild("TextLabel").Text == " "..pagename then
				FTab = v
			end
		end
		if FTab then changetab({Holder,FTab}) end
	end

	local dragBar=Instance.new("TextButton"); dragBar.Parent=Side; dragBar.BackgroundTransparency=1; dragBar.Text=""; dragBar.Size=UDim2.fromOffset(212,54); dragBar.ZIndex=5
	drag(Main, dragBar)

	do -- Close (X) button: top-right of the window, permanent exit.
		local tweens=game:GetService("TweenService")
		local closeButton=Instance.new("TextButton"); closeButton.Name="CloseButton"; closeButton.Parent=Main
		closeButton.AnchorPoint=Vector2.new(.5,.5); closeButton.Position=UDim2.new(1,-31,0,31)
		closeButton.Size=UDim2.fromOffset(26,26); closeButton.ZIndex=10
		closeButton.BackgroundColor3=theme.accentsecondary; closeButton.AutoButtonColor=false
		closeButton.Font=Enum.Font.GothamBold; closeButton.Text="X"; closeButton.TextSize=13
		closeButton.TextColor3=theme.textcolor
		local corner=Instance.new("UICorner"); corner.CornerRadius=UDim.new(0,8); corner.Parent=closeButton
		local edge=Instance.new("UIStroke"); edge.ApplyStrokeMode=Enum.ApplyStrokeMode.Border
		edge.Color=theme.lightcontrast; edge.Transparency=.6; edge.Parent=closeButton
		local function hover(on)
			tweens:Create(closeButton,TweenInfo.new(.14),{BackgroundColor3=on and theme.lightcontrast or theme.accentsecondary}):Play()
			tweens:Create(edge,TweenInfo.new(.14),{Transparency=on and 0 or .6}):Play()
		end
		closeButton.MouseEnter:Connect(function() hover(true) end)
		closeButton.MouseLeave:Connect(function() hover(false) end)
		closeButton.Activated:Connect(function() library:Shutdown() end)
	end

	-- Cursor: keep the standard arrow over buttons (no pointing hand). Restored in DestroyUI.
	do
		local UIS=game:GetService("UserInputService")
		if library._prevMouseIcon==nil then library._prevMouseIcon=UIS.MouseIcon end
		UIS.MouseIcon="rbxasset://textures/Cursors/KeyboardMouse/ArrowFarCursor.png"
	end

	-- Press feedback: a quick darken plus a slight shrink-and-bounce while a clickable element is held down.
	local pressTween=game:GetService("TweenService")
	local function wantsPressFx(btn)
		if btn==dragBar then return false end
		if btn.Parent==TabHolder then return true end
		if btn.Name=="Hit" then return btn.Parent~=nil and btn.Parent.Name=="SettingToggle" end
		return btn.Name=="Btn" or btn.Name=="Toggle" or btn.Name=="SubmitBtn" or btn.Name=="Option" or btn.Name=="Click"
	end
	local function addPressFx(btn)
		if not btn.Parent or btn:FindFirstChild("PressFx") or not wantsPressFx(btn) then return end
		local owner=btn.Name=="Hit" and btn.Parent or btn
		local corner=btn:FindFirstChildOfClass("UICorner") or owner:FindFirstChildOfClass("UICorner")
		local fx=Instance.new("Frame"); fx.Name="PressFx"; fx.Active=false; fx.BorderSizePixel=0
		fx.BackgroundColor3=Color3.new(0,0,0); fx.BackgroundTransparency=1
		fx.Size=UDim2.fromScale(1,1); fx.ZIndex=100
		local fxCorner=Instance.new("UICorner"); fxCorner.CornerRadius=corner and corner.CornerRadius or UDim.new(0,8); fxCorner.Parent=fx
		fx.Parent=btn
		local scale=owner:FindFirstChild("PressScale") or Instance.new("UIScale")
		scale.Name="PressScale"; scale.Parent=owner
		local function press(down)
			if library.animations==false then
				fx.BackgroundTransparency=down and .8 or 1; scale.Scale=down and .97 or 1
				return
			end
			local info=down and TweenInfo.new(.07,Enum.EasingStyle.Quad,Enum.EasingDirection.Out)
				or TweenInfo.new(.22,Enum.EasingStyle.Back,Enum.EasingDirection.Out)
			pressTween:Create(fx,info,{BackgroundTransparency=down and .8 or 1}):Play()
			pressTween:Create(scale,info,{Scale=down and .96 or 1}):Play()
		end
		btn.MouseButton1Down:Connect(function() press(true) end)
		btn.MouseButton1Up:Connect(function() press(false) end)
		btn.MouseLeave:Connect(function() press(false) end)
	end
	for _,d in ipairs(Silent:GetDescendants()) do
		if d:IsA("TextButton") then addPressFx(d) end
	end
	connect(Silent.DescendantAdded,function(d)
		if d:IsA("TextButton") then task.defer(addPressFx,d) end
	end)

	local tab = {}
	local navOrder=0
	local lastButton

	function tab:CreateTab(name,icon)
		assert(name, "a name is required to create a tab")
		local TabBtn = Instance.new("TextButton")
		local TabBtnLayout = Instance.new("UIListLayout")
		local TabBtnPadding = Instance.new("UIPadding")
		local Icon = Instance.new("ImageLabel")
		local TextLabel = Instance.new("TextLabel")

		navOrder+=1
		TabBtn.LayoutOrder=navOrder
		lastButton=TabBtn
		TabBtn.Name = name
		TabBtn.Parent = TabHolder
		TabBtn.BackgroundColor3 = Color3.fromRGB(95, 95, 95)
		TabBtn.BackgroundTransparency = 1.000
		TabBtn.BorderColor3 = Color3.fromRGB(0, 166, 255)
		TabBtn.BorderSizePixel = 0
		TabBtn.Size = UDim2.fromOffset(190, 34)
		TabBtn.AutoButtonColor = false
		TabBtn.Font = Enum.Font.Gotham
		TabBtn.Text = ""
		TabBtn.TextColor3 = Color3.fromRGB(0, 0, 0)
		TabBtn.TextSize = 15.000

		TabBtnLayout.Name = "TabBtnLayout"
		TabBtnLayout.Parent = TabBtn
		TabBtnLayout.FillDirection = Enum.FillDirection.Horizontal
		TabBtnLayout.SortOrder = Enum.SortOrder.LayoutOrder
		TabBtnLayout.VerticalAlignment = Enum.VerticalAlignment.Center
		TabBtnLayout.Padding = UDim.new(0, 7)

		TabBtnPadding.Name = "TabBtnPadding"
		TabBtnPadding.Parent = TabBtn
		TabBtnPadding.PaddingLeft = UDim.new(0, 10)
		local tabCorner=Instance.new("UICorner"); tabCorner.CornerRadius=UDim.new(0,8); tabCorner.Parent=TabBtn

		Icon.Name = "Icon"
		Icon.Parent = TabBtn
		Icon.AnchorPoint = Vector2.new(0, 0.5)
		Icon.BackgroundTransparency = 1.000
		Icon.Position = UDim2.new(-1.67533565, 12, 0.290150881, 0)
		Icon.Size = UDim2.new(0, 20, 0, 20)
		Icon.ZIndex = 3
		Icon.Image = "rbxassetid://"..tostring(icon or "6034287522")
		Icon.ScaleType = Enum.ScaleType.Fit

		TextLabel.Parent = TabBtn
		TextLabel.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
		TextLabel.BackgroundTransparency = 1.000
		TextLabel.BorderSizePixel = 0
		TextLabel.Position = UDim2.new(0.172255695, 0, 0.0745565519, 0)
		TextLabel.Size = UDim2.new(0.831201971, 0, 0.850887954, 0)
		TextLabel.Font = Enum.Font.GothamMedium
		TextLabel.Text = " "..name
		TextLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
		TextLabel.TextSize = 13.000
		TextLabel.TextXAlignment = Enum.TextXAlignment.Left

		local selectedDot=Instance.new("Frame"); selectedDot.Name="SelectedDot"; selectedDot.Parent=TextLabel
		selectedDot.BackgroundColor3=theme.lightcontrast; selectedDot.BorderSizePixel=0; selectedDot.Size=UDim2.fromOffset(6,6)
		selectedDot.Position=UDim2.new(1,-12,.5,-3); selectedDot.Visible=false
		local dc=Instance.new("UICorner"); dc.CornerRadius=UDim.new(1,0); dc.Parent=selectedDot
		TabBtn.MouseButton1Click:Connect(function()
			if library.locked then return end
			changetab({Holder,TabBtn})
		end)

		HolderL:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
			Holder.CanvasSize = UDim2.new(0, 0, 0, HolderL.AbsoluteContentSize.Y + 16)
		end)

		local section = {}

		-- Player card: avatar headshot, username, key status badge and detected executor.
	-- Key detection is not implemented; call card:SetKeyStatus("FREE" | "PREMIUM") (or
	-- library:SetKeyStatus) once it exists. The executor is auto-detected through
	-- identifyexecutor / getexecutorname when the host provides them; override or set it
	-- manually with card:SetExecutor(name, version, icon). Logos come from library.ExecutorIcons.
	function section:CreatePlayerCard()
		local Players=game:GetService("Players")
		local lp=Players.LocalPlayer
		local muted=Color3.fromRGB(150,150,166)
		local card=Instance.new("Frame"); card.Name="Section"..TabBtn.Name; card.Parent=Holder
		card.BackgroundColor3=theme.secondary; card.BorderSizePixel=0
		card.Size=UDim2.fromOffset(500,148); card.Visible=false
		rounded(card,14); outline(card)

		local function label(name,text,x,y,w,h,font,size,color)
			local l=Instance.new("TextLabel"); l.Name=name; l.Parent=card; l.BackgroundTransparency=1
			l.Position=UDim2.fromOffset(x,y); l.Size=UDim2.fromOffset(w,h); l.Text=text
			l.Font=font; l.TextSize=size; l.TextColor3=color
			l.TextXAlignment=Enum.TextXAlignment.Left; l.TextTruncate=Enum.TextTruncate.AtEnd
			return l
		end

		-- Player block
		local avatar=Instance.new("ImageLabel"); avatar.Name="Avatar"; avatar.Parent=card
		avatar.BackgroundColor3=theme.accentsecondary; avatar.BorderSizePixel=0
		avatar.Position=UDim2.fromOffset(20,30); avatar.Size=UDim2.fromOffset(88,88)
		avatar.ScaleType=Enum.ScaleType.Crop; rounded(avatar,44)
		local ring=Instance.new("UIStroke"); ring.Color=theme.lightcontrast
		ring.Thickness=2; ring.Transparency=.35; ring.Parent=avatar

		label("Username",lp.Name,124,34,144,26,Enum.Font.GothamBold,20,theme.textcolor)
		label("KeyCaption","Key status",124,68,160,14,Enum.Font.GothamMedium,11,muted)

		local badge=Instance.new("Frame"); badge.Name="KeyBadge"; badge.Parent=card
		badge.BorderSizePixel=0; badge.Position=UDim2.fromOffset(124,86); badge.Size=UDim2.fromOffset(110,28)
		rounded(badge,14)
		local badgeStroke=Instance.new("UIStroke"); badgeStroke.Thickness=1; badgeStroke.Parent=badge
		local dot=Instance.new("Frame"); dot.Name="Dot"; dot.Parent=badge; dot.BorderSizePixel=0
		dot.Position=UDim2.fromOffset(12,11); dot.Size=UDim2.fromOffset(6,6); rounded(dot,3)
		local badgeText=Instance.new("TextLabel"); badgeText.Name="Status"; badgeText.Parent=badge
		badgeText.BackgroundTransparency=1; badgeText.Position=UDim2.fromOffset(26,0)
		badgeText.Size=UDim2.new(1,-32,1,0); badgeText.Font=Enum.Font.GothamBold; badgeText.TextSize=12
		badgeText.TextXAlignment=Enum.TextXAlignment.Left

		-- Divider
		local divider=Instance.new("Frame"); divider.Name="Divider"; divider.Parent=card
		divider.BackgroundColor3=Color3.fromRGB(47,48,61); divider.BorderSizePixel=0
		divider.Position=UDim2.fromOffset(276,24); divider.Size=UDim2.fromOffset(1,100)

		-- Executor block
		label("ExecutorCaption","Executor",300,39,160,14,Enum.Font.GothamMedium,11,muted)
		local tile=Instance.new("Frame"); tile.Name="ExecutorIcon"; tile.Parent=card
		tile.BorderSizePixel=0; tile.Position=UDim2.fromOffset(300,61); tile.Size=UDim2.fromOffset(48,48)
		rounded(tile,12); outline(tile)
		local logo=Instance.new("ImageLabel"); logo.Name="Logo"; logo.Parent=tile; logo.BackgroundTransparency=1
		logo.Position=UDim2.fromOffset(6,6); logo.Size=UDim2.new(1,-12,1,-12)
		logo.ScaleType=Enum.ScaleType.Fit; logo.Visible=false
		local mono=Instance.new("TextLabel"); mono.Name="Monogram"; mono.Parent=tile; mono.BackgroundTransparency=1
		mono.Size=UDim2.fromScale(1,1); mono.Font=Enum.Font.GothamBold; mono.TextSize=22
		local exName=label("ExecutorName","Unknown",356,63,132,22,Enum.Font.GothamBold,14,theme.textcolor)
		local exSub=label("ExecutorVersion","Not detected",356,87,132,16,Enum.Font.Gotham,11,muted)

		local styles={
			FREE={fill=Color3.fromRGB(28,29,37),line=Color3.fromRGB(58,59,74),tone=Color3.fromRGB(160,160,177)},
			PREMIUM={fill=Color3.fromRGB(46,38,20),line=Color3.fromRGB(150,112,38),tone=Color3.fromRGB(255,196,84)},
		}
		local tones={Color3.fromRGB(165,139,255),Color3.fromRGB(98,168,255),Color3.fromRGB(255,151,15),
			Color3.fromRGB(250,48,98),Color3.fromRGB(76,201,160)}
		local status="FREE"
		local executor=nil
		local api={}

		function api:SetKeyStatus(value)
			local key=type(value)=="string" and value:upper() or nil
			local style=key and styles[key]
			if not style then
				warn("SetKeyStatus expects \"FREE\" or \"PREMIUM\", got "..tostring(value))
				return false
			end
			status=key
			badge.BackgroundColor3=style.fill; badgeStroke.Color=style.line
			dot.BackgroundColor3=style.tone; badgeText.TextColor3=style.tone; badgeText.Text=key
			return true
		end
		function api:GetKeyStatus() return status end

		local function iconAsset(value)
			if type(value)=="number" or (type(value)=="string" and value:match("^%d+$")) then
				return "rbxassetid://"..tostring(value)
			end
			if type(value)=="string" and value~="" then return value end
			return nil
		end
		local function registeredIcon(name)
			local key=name:lower()
			for k,v in pairs(library.ExecutorIcons) do
				local lk=type(k)=="string" and k:lower() or ""
				if lk~="" and (key==lk or key:find(lk,1,true)) then return iconAsset(v) end
			end
			return nil
		end
		function api:SetExecutor(name,version,icon)
			local known=type(name)=="string" and name~=""
			executor=known and name or nil
			exName.Text=known and name or "Unknown"
			local ver=version~=nil and tostring(version) or ""
			exSub.Text=known and (ver~="" and ver or "Detected executor") or "Not detected"
			local image=known and (iconAsset(icon) or registeredIcon(name)) or nil
			local tone=muted
			if known then
				local sum=0
				for i=1,#name do sum+=name:byte(i) end
				tone=tones[sum%#tones+1]
			end
			tile.BackgroundColor3=theme.accent:Lerp(tone,.18)
			logo.Visible=image~=nil; mono.Visible=image==nil
			if image then
				logo.Image=image
			else
				mono.Text=known and name:sub(1,1):upper() or "?"
				mono.TextColor3=tone
			end
		end
		function api:GetExecutor() return executor end

		api:SetKeyStatus("FREE")
		local okExec,detectedName,detectedVersion=pcall(function()
			local fn=identifyexecutor or getexecutorname
			if type(fn)=="function" then return fn() end
			return nil
		end)
		if okExec then api:SetExecutor(detectedName,detectedVersion) else api:SetExecutor(nil) end
		function library:SetKeyStatus(value) return api:SetKeyStatus(value) end
		function library:SetExecutor(name,version,icon) return api:SetExecutor(name,version,icon) end

		task.spawn(function()
			local ok,url=pcall(function()
				return Players:GetUserThumbnailAsync(lp.UserId,Enum.ThumbnailType.HeadShot,Enum.ThumbnailSize.Size150x150)
			end)
			if ok and avatar.Parent then avatar.Image=url end
		end)
		return api
	end

		function section:CreateSection(title)
			local Section = Instance.new("Frame")
			local SectionC = Instance.new("UICorner")
			local SectionL = Instance.new("UIListLayout")
			local SectionP = Instance.new("UIPadding")
			local TextLabel = Instance.new("TextLabel")

			Section.Name = "Section"..TabBtn.Name
			Section.Parent = Holder
			Section.BackgroundColor3 = theme.secondary
			Section.BorderSizePixel = 0
			Section.Position = UDim2.new(0.0408163257, 0, 0, 0)
			Section.Size = UDim2.new(0, 248, 0, 372)
			Section.Visible = false

			SectionC.CornerRadius = UDim.new(0, 12)
			SectionC.Name = "SectionC"
			SectionC.Parent = Section
			local border=Instance.new("UIStroke"); border.Color=Color3.fromRGB(47,48,61); border.Thickness=1; border.Parent=Section

			SectionL.Name = "SectionL"
			SectionL.Parent = Section
			SectionL.HorizontalAlignment = Enum.HorizontalAlignment.Center
			SectionL.SortOrder = Enum.SortOrder.LayoutOrder
			SectionL.Padding = UDim.new(0, 5)

			SectionP.Name = "SectionP"
			SectionP.Parent = Section
			SectionP.PaddingTop = UDim.new(0, 5)

			TextLabel.Parent = Section
			TextLabel.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
			TextLabel.BackgroundTransparency = 1.000
			TextLabel.BorderSizePixel = 0
			TextLabel.Size = UDim2.new(0, 216, 0, 30)
			TextLabel.Font = Enum.Font.GothamMedium
			TextLabel.Text = "  "..title
			TextLabel.TextColor3 = theme.textcolor
			TextLabel.TextSize = 14
			TextLabel.TextWrapped = true
			TextLabel.TextXAlignment = Enum.TextXAlignment.Left

			SectionL:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
				Section.Size = UDim2.new(0, 248, 0, SectionL.AbsoluteContentSize.Y + 14)
			end)

			local Holder = {}

			function Holder:Button(name,callback)
				local callback = callback or function() end
				assert(name,"a name is required to create a button")

				local Btn = Instance.new("TextButton")
				local BtnC = Instance.new("UICorner")

				Btn.Name = "Btn"
				Btn.Parent = Section
				Btn.BackgroundColor3 = theme.accent
				Btn.BorderSizePixel = 0
				Btn.Position = UDim2.new(0.0204359666, 0, 0.0790190771, 0)
				Btn.Size = UDim2.new(0, 216, 0, 33)
				Btn.AutoButtonColor = false
				Btn.Font = Enum.Font.GothamMedium
				Btn.TextColor3 = theme.textcolor
				Btn.TextSize = 13.000
				Btn.Text = name

				BtnC.CornerRadius = UDim.new(0, 8)
				BtnC.Name = "BtnC"
				BtnC.Parent = Btn
				local btnBorder=Instance.new("UIStroke"); btnBorder.Color=Color3.fromRGB(48,49,61); btnBorder.Parent=Btn

				local funcs = {
					ChangeText = function(self,txt)
						if Btn.Text == txt then return end
						Btn.Text = txt
					end,

					DeleteButton = function(self)
						Btn:Destroy()
					end,

					GetTxt = function(self)
						return Btn.Text
					end,
				}

				Btn.MouseButton1Click:Connect(function()
					if library.locked then return end
					task.spawn(callback)
					game:GetService("TweenService"):Create(Btn, TweenInfo.new(0.1), {BackgroundColor3 = theme.lightcontrast}):Play()
					task.wait(0.1)
					game:GetService("TweenService"):Create(Btn, TweenInfo.new(0.1), {BackgroundColor3 = theme.accent}):Play()
				end)
				return funcs
			end

			function Holder:Label(name)
				assert(name,"text is required to create a label")
				local Label = Instance.new("TextLabel")
				local LabelC = Instance.new("UICorner")
				local UIPadding = Instance.new("UIPadding")

				Label.Name = "Label"
				Label.Parent = Section
				Label.BackgroundColor3 = theme.accent
				Label.BackgroundTransparency = 1
				Label.BorderSizePixel = 0
				Label.Position = UDim2.new(0.0204359666, 0, 0.389645785, 0)
				Label.Size = UDim2.new(0, 216, 0, 24)
				Label.Font = Enum.Font.GothamMedium
				Label.Text = name
				Label.TextColor3 = theme.textcolor
				Label.TextSize = 13.000
				Label.TextWrapped = true
				Label.TextYAlignment = Enum.TextYAlignment.Top
				Label.TextXAlignment = Enum.TextXAlignment.Left
				Label.TextColor3 = Color3.fromRGB(151,151,166)

				UIPadding.Parent = Label
				UIPadding.PaddingLeft = UDim.new(0, 5)
				UIPadding.PaddingTop = UDim.new(0, 5)
				UIPadding.PaddingRight = UDim.new(0, 5)

				LabelC.CornerRadius = UDim.new(0, 8)
				LabelC.Name = "LabelC"
				LabelC.Parent = Label

				function USize()
					Label.Size = UDim2.new(Label.Size.X.Scale, Label.Size.X.Offset, 0, math.huge)
					Label.Size = UDim2.new(Label.Size.X.Scale, Label.Size.X.Offset, 0, Label.TextBounds.Y + 24/2)
				end
				USize()
				return Label
			end

			function Holder:KeyBind(name,default,callback)
				local callback = callback or function() end
				assert(name,"a name is required to create a keybind")
				assert(default,"a default key is required to create a keybind")

				local default = (typeof(default) == "string" and Enum.KeyCode[default] or default)

				local banned = {
					Return = true;
					Space = true;
					Tab = true;
					Backquote = true;
					CapsLock = true;
					Escape = true;
					Unknown = true;
				}

				local shortNames = {
					RightControl = 'Right Ctrl',
					LeftControl = 'Left Ctrl',
					LeftShift = 'Left Shift',
					RightShift = 'Right Shift',
					Semicolon = ";",
					Quote = '"',
					LeftBracket = '[',
					RightBracket = ']',
					Equals = '=',
					Minus = '-',
					RightAlt = 'Right Alt',
					LeftAlt = 'Left Alt'
				}

				local bindKey = default
				local keyTxt = (default and (shortNames[default.Name] or default.Name) or "None")

				local KeyBind = Instance.new("TextButton")
				local KeyBindC = Instance.new("UICorner")
				local Click = Instance.new("TextButton")
				local ClickC = Instance.new("UICorner")
				local UIListLayout = Instance.new("UIListLayout")
				local UIPadding = Instance.new("UIPadding")

				KeyBind.Name = "KeyBind"
				KeyBind.Parent = Section
				KeyBind.BackgroundColor3 = theme.accent
				KeyBind.BackgroundTransparency = 1
				KeyBind.BorderSizePixel = 0
				KeyBind.Position = UDim2.new(0.0204359666, 0, 0.174386919, 0)
				KeyBind.Size = UDim2.new(0, 216, 0, 33)
				KeyBind.ZIndex = 3
				KeyBind.AutoButtonColor = false
				KeyBind.Font = Enum.Font.GothamMedium
				KeyBind.Text = "  "..name
				KeyBind.TextColor3 = theme.textcolor
				KeyBind.TextSize = 13.000
				KeyBind.TextXAlignment = Enum.TextXAlignment.Left

				KeyBindC.CornerRadius = UDim.new(0, 8)
				KeyBindC.Name = "KeyBindC"
				KeyBindC.Parent = KeyBind

				Click.Name = "Click"
				Click.Parent = KeyBind
				Click.BackgroundColor3 = theme.accentsecondary 
				Click.BorderSizePixel = 0
				Click.Position = UDim2.new(0.771000028, 0, 0.170000002, 0)
				Click.Size = UDim2.new(0, 74, 0, 22)
				Click.ZIndex = 3
				Click.AutoButtonColor = false
				Click.Font = Enum.Font.GothamMedium
				Click.Text = keyTxt
				Click.TextColor3 = theme.textcolor
				Click.TextSize = 12.000

				ClickC.CornerRadius = UDim.new(0, 4)
				ClickC.Name = "ClickC"
				ClickC.Parent = Click

				UIListLayout.Parent = KeyBind
				UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
				UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
				UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center

				UIPadding.Parent = KeyBind
				UIPadding.PaddingRight = UDim.new(0, 6)

				connect(game:GetService("UserInputService").InputBegan,function(inp, gpe)
					if library.locked then return end
					if library.destroyed then return end
					if gpe then return end
					if inp.UserInputType ~= Enum.UserInputType.Keyboard then return end
					if inp.KeyCode ~= bindKey then return end
					callback(bindKey.Name)
				end)

				Click.MouseButton1Click:Connect(function()
					if library.locked then return end
					Click.Text = "..."
					wait()
					local key, uwu = game.UserInputService.InputEnded:Wait()
					if library.destroyed then return end
					local keyName = tostring(key.KeyCode.Name)
					if key.UserInputType ~= Enum.UserInputType.Keyboard then
						Click.Text = keyTxt
						return
					end
					if banned[keyName] then
						Click.Text = keyTxt
						return
					end
					wait()
					bindKey = Enum.KeyCode[keyName]
					Click.Text = shortNames[keyName] or keyName
				end)

				Click:GetPropertyChangedSignal("TextBounds"):Connect(function()
					Click.Size = UDim2.fromOffset(92, 24)
				end)
				Click.Size = UDim2.fromOffset(92, 24)
			end

			function Holder:TextBox(name,default,callback)
				local callback = callback or function() end
				local flag = name
				assert(name,"a name is required to create a textbox")
				assert(default,"default text is required to create a textbox")
				library.flags[flag] = default

				local TextBox = Instance.new("TextButton")
				local TextBoxC = Instance.new("UICorner")
				local Input = Instance.new("TextBox")
				local InputC = Instance.new("UICorner")
				local UIListLayout = Instance.new("UIListLayout")
				local UIPadding = Instance.new("UIPadding")

				TextBox.Name = "TextBox"
				TextBox.Parent = Section
				TextBox.BackgroundColor3 = theme.accent
				TextBox.BackgroundTransparency = 1
				TextBox.BorderSizePixel = 0
				TextBox.Position = UDim2.new(0.0204359666, 0, 0.174386919, 0)
				TextBox.Size = UDim2.new(0, 216, 0, 33)
				TextBox.ZIndex = 3
				TextBox.AutoButtonColor = false
				TextBox.Font = Enum.Font.GothamMedium
				TextBox.Text = "  "..name
				TextBox.TextColor3 = theme.textcolor
				TextBox.TextSize = 13.000
				TextBox.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
				TextBox.TextXAlignment = Enum.TextXAlignment.Left

				TextBoxC.CornerRadius = UDim.new(0, 8)
				TextBoxC.Name = "TextBoxC"
				TextBoxC.Parent = TextBox

				Input.Name = "Input"
				Input.Parent = TextBox
				Input.BackgroundColor3 = theme.accentsecondary 
				Input.BorderSizePixel = 0
				Input.Position = UDim2.new(0.771000028, 0, 0.170000002, 0)
				Input.Size = UDim2.new(0, 74, 0, 22)
				Input.Font = Enum.Font.GothamMedium
				Input.Text = default
				Input.TextColor3 = theme.textcolor
				Input.TextSize = 12.000
				Input.TextWrapped = true

				InputC.CornerRadius = UDim.new(0, 4)
				InputC.Name = "InputC"
				InputC.Parent = Input

				UIListLayout.Parent = TextBox
				UIListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Right
				UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
				UIListLayout.VerticalAlignment = Enum.VerticalAlignment.Center

				UIPadding.Parent = TextBox
				UIPadding.PaddingRight = UDim.new(0, 6)

				Input.FocusLost:Connect(function()
					if library.locked then
						Input.Text = default
						return 
					end
					if Input.Text == "" then
						Input.Text = default
					end
					library.flags[flag] = Input.Text
					callback(Input.Text)
				end)

				Input:GetPropertyChangedSignal("TextBounds"):Connect(function()
					Input.Size = UDim2.fromOffset(92, 24)
				end)
				Input.Size = UDim2.fromOffset(92, 24)
			end

			function Holder:Toggle(name,default,callback)
				local callback = callback or function() end
				local default = default or false
				assert(name,"a name is required to create a toggle")
				local flag = name
				library.flags[flag] = default

				local Toggle = Instance.new("TextButton")
				local ToggleC = Instance.new("UICorner")
				local Inner = Instance.new("Frame")
				local ClickC = Instance.new("UICorner")
				local Circle = Instance.new("Frame")
				local ClickC_2 = Instance.new("UICorner")

				Toggle.Name = "Toggle"
				Toggle.Parent = Section
				Toggle.BackgroundColor3 = theme.accent
				Toggle.BackgroundTransparency = 1
				Toggle.BorderSizePixel = 0
				Toggle.Position = UDim2.new(0.0395095348, 0, 0.160762936, 0)
				Toggle.Size = UDim2.new(0, 216, 0, 33)
				Toggle.ZIndex = 3
				Toggle.AutoButtonColor = false
				Toggle.Font = Enum.Font.GothamMedium
				Toggle.Text = "  "..name
				Toggle.TextColor3 = theme.textcolor
				Toggle.TextSize = 13.000
				Toggle.TextStrokeColor3 = Color3.fromRGB(255, 255, 255)
				Toggle.TextXAlignment = Enum.TextXAlignment.Left

				ToggleC.CornerRadius = UDim.new(0, 8)
				ToggleC.Name = "ToggleC"
				ToggleC.Parent = Toggle

				Inner.Name = "Inner"
				Inner.Parent = Toggle
				Inner.BackgroundColor3 = theme.accentsecondary 
				Inner.BorderSizePixel = 0
				Inner.Position = UDim2.new(1, -47, 0.5, -10)
				Inner.Size = UDim2.new(0, 41, 0, 19)
				Inner.ZIndex = 3

				ClickC.CornerRadius = UDim.new(1, 0)
				ClickC.Name = "ClickC"
				ClickC.Parent = Inner

				Circle.Name = "Circle"
				Circle.Parent = Inner
				Circle.BackgroundColor3 = theme.textcolor
				Circle.BorderSizePixel = 0
				Circle.Position = UDim2.new(0.100000001, 0, 0.158000007, 0)
				Circle.Size = UDim2.new(0, 13, 0, 13)
				Circle.ZIndex = 3

				ClickC_2.CornerRadius = UDim.new(5, 0)
				ClickC_2.Name = "ClickC"
				ClickC_2.Parent = Circle

				local funcs = {}

				funcs.Set = function(self,Value)
					if Value == nil then
						Value = not library.flags[flag]
					end
					Circle:TweenPosition(Value and UDim2.new(0.6, 0,0.158, 0) or UDim2.new(0.1, 0,0.158, 0),"Out","Sine",0.1,false)
					game:GetService("TweenService"):Create(Inner, TweenInfo.new(0.1), {BackgroundColor3 = (Value and theme.lightcontrast or theme.accentsecondary)}):Play()
					library.flags[flag] = Value
					callback(Value)
				end

				table.insert(toggles,{Get=function() return library.flags[flag] end,Set=function(_,v) funcs:Set(v) end})

				if default then
					funcs:Set(true)
				end

				Toggle.MouseButton1Click:Connect(function()
					if library.locked then return end
					funcs:Set()
				end)
				return funcs
			end

			function Holder:Slider(name,default,min,max,precise,callback)
				local callback = callback or function() end
				local min = min or 1 
				local max = max or 10
				local default = default or min
				local precise = precise or false
				local flag = name
				assert(name,"a name is required to create a slider")
				library.flags[flag] = default

				local Slider = Instance.new("TextButton")
				local SliderC = Instance.new("UICorner")
				local Title = Instance.new("TextLabel")
				local Bar = Instance.new("Frame")
				local BarC = Instance.new("UICorner")
				local Inner = Instance.new("Frame")
				local InnerC = Instance.new("UICorner")
				local Circle = Instance.new("Frame")
				local CircleC = Instance.new("UICorner")
				local Number = Instance.new("TextBox")

				Slider.Name = "Slider"
				Slider.Parent = Section
				Slider.BackgroundColor3 = theme.accent
				Slider.BackgroundTransparency = 1
				Slider.BorderSizePixel = 0
				Slider.Position = UDim2.new(0.0204359666, 0, 0.572207153, 0)
				Slider.Size = UDim2.new(0, 216, 0, 47)
				Slider.AutoButtonColor = false
				Slider.Font = Enum.Font.GothamMedium
				Slider.Text = name
				Slider.TextColor3 = theme.textcolor
				Slider.TextSize = 13.000
				Slider.TextTransparency = 1

				SliderC.CornerRadius = UDim.new(0, 8)
				SliderC.Name = "SliderC"
				SliderC.Parent = Slider

				Title.Name = "Title"
				Title.Parent = Slider
				Title.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Title.BackgroundTransparency = 1.000
				Title.Position = UDim2.new(0, 0, 0.108081058, 0)
				Title.Size = UDim2.fromOffset(140, 19)
				Title.ZIndex = 4
				Title.Font = Enum.Font.GothamMedium
				Title.Text = "  "..name
				Title.TextColor3 = theme.textcolor
				Title.TextSize = 13.000
				Title.TextXAlignment = Enum.TextXAlignment.Left

				Bar.Name = "Bar"
				Bar.Parent = Slider
				Bar.BackgroundColor3 = theme.accentsecondary
				Bar.BorderSizePixel = 0
				Bar.Position = UDim2.fromOffset(8, 33)
				Bar.Size = UDim2.new(0, 200, 0, 4)

				BarC.CornerRadius = UDim.new(1, 0)
				BarC.Name = "BarC"
				BarC.Parent = Bar

				Inner.Name = "Inner"
				Inner.Parent = Bar
				Inner.BackgroundColor3 = theme.textcolor
				Inner.BorderSizePixel = 0
				Inner.Size = UDim2.new(0.894060731, 0, 1, 0)

				InnerC.CornerRadius = UDim.new(0, 9999)
				InnerC.Name = "InnerC"
				InnerC.Parent = Inner

				Circle.Name = "Circle"
				Circle.Parent = Inner
				Circle.BackgroundColor3 = theme.textcolor
				Circle.Position = UDim2.new(0.979818106, 0, -0.75, 0)
				Circle.Size = UDim2.new(0, 10, 0, 10)

				CircleC.CornerRadius = UDim.new(0, 9999)
				CircleC.Name = "CircleC"
				CircleC.Parent = Circle

				Number.Name = "Number"
				Number.Parent = Slider
				Number.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Number.BackgroundTransparency = 1.000
				Number.Position = UDim2.new(1, -62, 0, 4)
				Number.Size = UDim2.fromOffset(54, 19)
				Number.ZIndex = 4
				Number.Font = Enum.Font.GothamMedium
				Number.Text = "200"
				Number.TextColor3 = theme.textcolor
				Number.TextSize = 13.000
				Number.TextXAlignment = Enum.TextXAlignment.Right

				local funcs = {}

				local sizeTween
				funcs.Set = function(self,value)
					local percent = (mouse.X - Bar.AbsolutePosition.X) / Bar.AbsoluteSize.X
					if value then
						percent = (value - min) / (max - min)
					end
					percent = math.clamp(percent, 0, 1)
					if precise then
						value = value or tonumber(string.format("%.1f", tostring(min + (max - min) * percent)))
					else
						value = value or math.floor(min + (max - min) * percent)
					end
					library.flags[flag] = tonumber(value)
					Number.Text = tostring(value)
					if sizeTween then sizeTween:Cancel() end
					sizeTween=game:GetService("TweenService"):Create(Inner,TweenInfo.new(.09),{Size=UDim2.new(percent,0,1,0)})
					sizeTween:Play()
					callback(tonumber(value))
				end

				funcs:Set(tonumber(default))

				local dragging, boxFocused, allowed = false, false, {
					[""] = true,
					["-"] = true
				}

				Slider.InputBegan:Connect(function(input)
					if library.locked then return end
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						funcs:Set()
						dragging = true
					end
				end)

				connect(game:GetService("UserInputService").InputEnded,function(input)
					if library.locked then return end
					if dragging and input.UserInputType == Enum.UserInputType.MouseButton1 then
						dragging = false
					end
				end)

				connect(game:GetService("UserInputService").InputChanged,function(input)
					if library.locked then return end
					if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
						funcs:Set()
					end
				end)

				Number.Focused:Connect(function()
					if library.locked then return end
					boxFocused = true
				end)

				Number.FocusLost:Connect(function()
					if library.locked then return end
					boxFocused = false
					if Number.Text == "" then
						funcs:Set(default)
					end
					if tonumber(Number.Text) < min then
						Number.Text = min
						Number.Text = tonumber(min)
					end
				end)

				Number:GetPropertyChangedSignal("Text"):Connect(function()
					if library.locked then return end
					if not boxFocused then return end
					Number.Text = Number.Text:gsub("%D+", "")

					local text = Number.Text

					if not tonumber(text) then
						Number.Text = Number.Text:gsub('%D+', '')
					elseif not allowed[text] then
						if tonumber(text) > max then
							text = max
							Number.Text = tostring(max)
						end
						if tonumber(text) >= min then
							funcs:Set(tonumber(text))
						end
					end
				end)
				return funcs
			end

			-- Setting cards (visual only): the sliders and toggles are interactive but run no game logic.
			-- Connect functionality through opts.callback; the state is also kept in library.flags[opts.flag or name].
			local function tw(obj,props,duration,style)
				if library.animations==false then
					for k,v in pairs(props) do obj[k]=v end
					return nil
				end
				local t=game:GetService("TweenService"):Create(obj,TweenInfo.new(duration or .18,style or Enum.EasingStyle.Quint,Enum.EasingDirection.Out),props)
				t:Play()
				return t
			end
			local function formatValue(v)
				if math.floor(v)==v then return tostring(v) end
				local text=string.format("%.2f",v)
				text=text:gsub("0+$","")
				text=text:gsub("%.$","")
				return text
			end
			local function iconTile(card,glyphText,tone)
				local tile=Instance.new("Frame"); tile.Name="Icon"; tile.Parent=card; tile.BorderSizePixel=0
				tile.Position=UDim2.fromOffset(10,9); tile.Size=UDim2.fromOffset(26,26)
				tile.BackgroundColor3=theme.accent:Lerp(tone,.2); rounded(tile,8)
				local glyph=Instance.new("TextLabel"); glyph.Name="Glyph"; glyph.Parent=tile; glyph.BackgroundTransparency=1
				glyph.Size=UDim2.fromScale(1,1); glyph.Font=Enum.Font.GothamBold; glyph.TextSize=15
				glyph.TextColor3=tone; glyph.Text=glyphText or ""
				return tile
			end
			local function titleLabel(card,text,width)
				local title=Instance.new("TextLabel"); title.Name="Title"; title.Parent=card; title.BackgroundTransparency=1
				title.Position=UDim2.fromOffset(44,9); title.Size=UDim2.fromOffset(width,26); title.Text=text
				title.Font=Enum.Font.GothamMedium; title.TextSize=13; title.TextColor3=theme.textcolor
				title.TextXAlignment=Enum.TextXAlignment.Left; title.TextTruncate=Enum.TextTruncate.AtEnd
				return title
			end

			-- opts: name, icon (glyph), min, max, default, step, suffix, flag, tone, callback(value)
			-- returns: Set(value, silent), Get()
			function Holder:SettingSlider(opts)
				assert(type(opts)=="table" and opts.name,"SettingSlider needs { name = ... }")
				local name=opts.name
				local min=opts.min or 0
				local max=opts.max or 100
				assert(max>min,"SettingSlider: max must be greater than min")
				local step=opts.step or 1
				local callback=opts.callback or function() end
				local flag=opts.flag or name
				local tone=opts.tone or theme.lightcontrast
				local UIS=game:GetService("UserInputService")
				local function snap(v)
					v=min+math.floor((math.clamp(v,min,max)-min)/step+.5)*step
					return math.clamp(tonumber(string.format("%.4f",v)),min,max)
				end
				local value=snap(opts.default or min)
				library.flags[flag]=value

				local card=Instance.new("Frame"); card.Name="SettingSlider"; card.Parent=Section
				card.BackgroundColor3=theme.accent; card.BorderSizePixel=0; card.Size=UDim2.fromOffset(216,66)
				rounded(card,10); outline(card)
				iconTile(card,opts.icon,tone)
				titleLabel(card,name,104)

				local pill=Instance.new("Frame"); pill.Name="ValuePill"; pill.Parent=card
				pill.BackgroundColor3=theme.secondary; pill.BorderSizePixel=0
				pill.Position=UDim2.fromOffset(154,11); pill.Size=UDim2.fromOffset(52,24); rounded(pill,12); outline(pill)
				local pillText=Instance.new("TextLabel"); pillText.Name="Value"; pillText.Parent=pill
				pillText.BackgroundTransparency=1; pillText.Size=UDim2.fromScale(1,1)
				pillText.Font=Enum.Font.GothamBold; pillText.TextSize=12; pillText.TextColor3=tone

				local bar=Instance.new("Frame"); bar.Name="Bar"; bar.Parent=card
				bar.BackgroundColor3=theme.accentsecondary; bar.BorderSizePixel=0
				bar.Position=UDim2.fromOffset(12,48); bar.Size=UDim2.fromOffset(192,6); rounded(bar,3)
				local fill=Instance.new("Frame"); fill.Name="Fill"; fill.Parent=bar
				fill.BackgroundColor3=tone; fill.BorderSizePixel=0; fill.Size=UDim2.fromScale(0,1); rounded(fill,3)
				local fillGradient=Instance.new("UIGradient"); fillGradient.Parent=fill
				fillGradient.Color=ColorSequence.new(tone:Lerp(theme.accent,.45),tone)
				local knob=Instance.new("Frame"); knob.Name="Knob"; knob.Parent=bar
				knob.AnchorPoint=Vector2.new(.5,.5); knob.BackgroundColor3=theme.textcolor; knob.BorderSizePixel=0
				knob.Position=UDim2.fromScale(0,.5); knob.Size=UDim2.fromOffset(14,14); rounded(knob,7)
				local knobRing=Instance.new("UIStroke"); knobRing.Color=tone; knobRing.Thickness=2; knobRing.Parent=knob

				local hit=Instance.new("TextButton"); hit.Name="Hit"; hit.Parent=card; hit.BackgroundTransparency=1
				hit.Text=""; hit.AutoButtonColor=false; hit.ZIndex=3
				hit.Position=UDim2.fromOffset(6,38); hit.Size=UDim2.fromOffset(204,26)

				local function render(animated)
					local percent=(value-min)/(max-min)
					pillText.Text=(opts.decimals and string.format("%."..opts.decimals.."f",value) or formatValue(value))..(opts.suffix or "")
					if animated then
						tw(fill,{Size=UDim2.fromScale(percent,1)},.1,Enum.EasingStyle.Quad)
						tw(knob,{Position=UDim2.fromScale(percent,.5)},.1,Enum.EasingStyle.Quad)
					else
						fill.Size=UDim2.fromScale(percent,1); knob.Position=UDim2.fromScale(percent,.5)
					end
				end
				render(false)

				local api={}
				function api:Set(v,silent)
					if type(v)~="number" then return false end
					v=snap(v)
					local changed=v~=value
					value=v; library.flags[flag]=v
					render(true)
					if changed and not silent then callback(v) end
					return true
				end
				function api:Get() return value end

				local dragging,hovering=false,false
				local scroller=card:FindFirstAncestorOfClass("ScrollingFrame")
				local function refreshKnob()
					local size=dragging and 18 or (hovering and 16 or 14)
					tw(knob,{Size=UDim2.fromOffset(size,size)},.12)
				end
				local function fromX(x)
					local rel=math.clamp((x-bar.AbsolutePosition.X)/math.max(bar.AbsoluteSize.X,1),0,1)
					api:Set(min+(max-min)*rel)
				end
				local function isPress(input)
					return input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch
				end
				hit.InputBegan:Connect(function(input)
					if library.locked then return end
					if isPress(input) then
						dragging=true
						if scroller then scroller.ScrollingEnabled=false end
						refreshKnob(); fromX(input.Position.X)
					end
				end)
				hit.MouseEnter:Connect(function() hovering=true; refreshKnob() end)
				hit.MouseLeave:Connect(function() hovering=false; refreshKnob() end)
				connect(UIS.InputChanged,function(input)
					if not dragging then return end
					if input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch then
						fromX(input.Position.X)
					end
				end)
				connect(UIS.InputEnded,function(input)
					if dragging and isPress(input) then
						dragging=false
						if scroller then scroller.ScrollingEnabled=true end
						refreshKnob()
					end
				end)
				return api
			end

			-- opts: name, icon (glyph), description, keybind (display text only), default, flag, tone, callback(state)
			-- returns: Set(state, silent), Get(), Toggle()
			function Holder:SettingToggle(opts)
				assert(type(opts)=="table" and opts.name,"SettingToggle needs { name = ... }")
				local name=opts.name
				local description=opts.description
				local keyText=opts.keybind
				local callback=opts.callback or function() end
				local flag=opts.flag or name
				local tone=opts.tone or theme.lightcontrast
				local muted=Color3.fromRGB(150,150,166)
				local state=opts.default==true
				library.flags[flag]=state
				local baseFill=theme.accent
				local hoverFill=theme.accent:Lerp(Color3.new(1,1,1),.04)

				local card=Instance.new("Frame"); card.Name="SettingToggle"; card.Parent=Section
				card.BackgroundColor3=baseFill; card.BorderSizePixel=0
				card.Size=UDim2.fromOffset(216,description and 70 or 44)
				rounded(card,10); outline(card)
				local tile=iconTile(card,opts.icon,tone)
				titleLabel(card,name,keyText and 82 or 113)

				if description then
					local desc=Instance.new("TextLabel"); desc.Name="Description"; desc.Parent=card
					desc.BackgroundTransparency=1; desc.Position=UDim2.fromOffset(44,35); desc.Size=UDim2.fromOffset(162,28)
					desc.Font=Enum.Font.GothamMedium; desc.TextSize=10; desc.TextColor3=muted; desc.Text=description
					desc.TextWrapped=true; desc.TextXAlignment=Enum.TextXAlignment.Left; desc.TextYAlignment=Enum.TextYAlignment.Top
				end

				local track=Instance.new("Frame"); track.Name="Switch"; track.Parent=card; track.BorderSizePixel=0
				track.Position=UDim2.fromOffset(160,11); track.Size=UDim2.fromOffset(46,22); rounded(track,11)
				local stateLabel=Instance.new("TextLabel"); stateLabel.Name="State"; stateLabel.Parent=track
				stateLabel.BackgroundTransparency=1; stateLabel.Size=UDim2.fromOffset(24,22)
				stateLabel.Font=Enum.Font.GothamBold; stateLabel.TextSize=9
				local knob=Instance.new("Frame"); knob.Name="Knob"; knob.Parent=track; knob.BorderSizePixel=0
				knob.BackgroundColor3=theme.textcolor; knob.Size=UDim2.fromOffset(16,16); rounded(knob,8)

				if keyText then
					local cap=Instance.new("Frame"); cap.Name="Keycap"; cap.Parent=card; cap.BorderSizePixel=0
					cap.BackgroundColor3=theme.secondary; cap.Position=UDim2.fromOffset(130,11); cap.Size=UDim2.fromOffset(24,22)
					rounded(cap,6)
					local capStroke=Instance.new("UIStroke"); capStroke.Color=Color3.fromRGB(58,59,74); capStroke.Thickness=1; capStroke.Parent=cap
					local capText=Instance.new("TextLabel"); capText.Name="Key"; capText.Parent=cap; capText.BackgroundTransparency=1
					capText.Size=UDim2.fromScale(1,1); capText.Font=Enum.Font.GothamBold; capText.TextSize=11
					capText.TextColor3=theme.textcolor; capText.Text=tostring(keyText)
				end

				local function apply(v,animated)
					state=v; library.flags[flag]=v
					local trackColor=v and tone or theme.accentsecondary
					local knobPos=v and UDim2.fromOffset(27,3) or UDim2.fromOffset(3,3)
					local tileColor=theme.accent:Lerp(tone,v and .42 or .2)
					stateLabel.Text=v and "ON" or "OFF"
					stateLabel.Position=v and UDim2.fromOffset(2,0) or UDim2.fromOffset(21,0)
					stateLabel.TextColor3=v and Color3.new(1,1,1) or muted
					if animated then
						tw(track,{BackgroundColor3=trackColor},.2)
						tw(knob,{Position=knobPos},.2)
						tw(tile,{BackgroundColor3=tileColor},.2)
					else
						track.BackgroundColor3=trackColor; knob.Position=knobPos; tile.BackgroundColor3=tileColor
					end
				end
				apply(state,false)

				local api={}
				function api:Set(v,silent)
					v=v==true
					local changed=v~=state
					apply(v,true)
					if changed and not silent then callback(v) end
					return true
				end
				function api:Get() return state end
				function api:Toggle() return api:Set(not state) end

				local hit=Instance.new("TextButton"); hit.Name="Hit"; hit.Parent=card; hit.BackgroundTransparency=1
				hit.Text=""; hit.AutoButtonColor=false; hit.ZIndex=3; hit.Size=UDim2.fromScale(1,1)
				hit.MouseEnter:Connect(function() tw(card,{BackgroundColor3=hoverFill},.12) end)
				hit.MouseLeave:Connect(function() tw(card,{BackgroundColor3=baseFill},.12) end)
				hit.MouseButton1Click:Connect(function()
					if library.locked then return end
					api:Toggle()
				end)
				table.insert(toggles,api)
				return api
			end

			function Holder:DropDown(name,options,reset,callback)
				local callback = callback or function() end
				local reset = reset or false
				local flag = name
				assert(name,"a name is required to create a dropdown")

				local DropDown = Instance.new("TextButton")
				local DropDownC = Instance.new("UICorner")
				local Search = Instance.new("TextBox")
				local SearchP = Instance.new("UIPadding")
				local Arrow = Instance.new("ImageButton")
				local DropDownHolder = Instance.new("Frame")
				local OptionHolder = Instance.new("ScrollingFrame")
				local OptionHolderL = Instance.new("UIListLayout")
				local DDHC = Instance.new("UICorner")

				DropDown.Name = "DropDown"
				DropDown.Parent = Section
				DropDown.BackgroundColor3 = theme.accent
				DropDown.BackgroundTransparency = 1
				DropDown.BorderSizePixel = 0
				DropDown.ClipsDescendants = true
				DropDown.Position = UDim2.new(0.0204359666, 0, 0.0790190771, 0)
				DropDown.Size = UDim2.new(0, 216, 0, 33)
				DropDown.AutoButtonColor = false
				DropDown.Font = Enum.Font.GothamMedium
				DropDown.Text = ""
				local caption = Instance.new("TextLabel")
				caption.Parent = DropDown
				caption.BackgroundTransparency = 1
				caption.Position = UDim2.fromOffset(6, 0)
				caption.Size = UDim2.new(1, -120, 1, 0)
				caption.Font = Enum.Font.GothamMedium
				caption.TextSize = 12
				caption.TextColor3 = theme.textcolor
				caption.TextXAlignment = Enum.TextXAlignment.Left
				caption.TextTruncate = Enum.TextTruncate.AtEnd
				caption.Text = name
				DropDown.TextColor3 = theme.textcolor
				DropDown.TextSize = 13.000
				DropDown.TextTransparency = 0

				DropDownC.CornerRadius = UDim.new(0, 8)
				DropDownC.Name = "DropDownC"
				DropDownC.Parent = DropDown

				Search.Name = "Search"
				Search.Parent = DropDown
				Search.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Search.BackgroundTransparency = 0
				Search.BackgroundColor3 = theme.accentsecondary
				Search.BorderColor3 = Color3.fromRGB(27, 42, 53)
				Search.BorderSizePixel = 0
				Search.Position = UDim2.new(1,-106,0.5,-12)
				Search.Size = UDim2.fromOffset(106,24)
				Search.Font = Enum.Font.GothamMedium
				Search.Text = "Select"
				Search.TextColor3 = theme.textcolor
				Search.TextSize = 11
				Search.TextXAlignment = Enum.TextXAlignment.Left

				SearchP.Name = "SearchP"
				SearchP.Parent = Search
				SearchP.PaddingLeft = UDim.new(0, 6)
				local fieldCorner=Instance.new("UICorner"); fieldCorner.CornerRadius=UDim.new(0,7); fieldCorner.Parent=Search

				Arrow.Name = "Arrow"
				Arrow.Parent = DropDown
				Arrow.BackgroundTransparency = 1.000
				Arrow.BorderSizePixel = 0
				Arrow.ClipsDescendants = true
				Arrow.Position = UDim2.new(1,-20,0.5,-8)
				Arrow.Rotation = 90.000
				Arrow.Size = UDim2.fromOffset(16,16)
				Arrow.ZIndex = 3
				Arrow.Image = "rbxassetid://5012539403"
				Arrow.SliceCenter = Rect.new(2, 2, 298, 298)
				Arrow.ImageColor3 = theme.textcolor

				DropDownHolder.Name = "DropDownHolder"
				DropDownHolder.Parent = Section
				DropDownHolder.BackgroundColor3 = theme.main
				DropDownHolder.BorderSizePixel = 0
				DropDownHolder.ClipsDescendants = true
				DropDownHolder.Position = UDim2.new(0.0204359666, 0, 0.398406386, 0)
				DropDownHolder.Size = UDim2.new(0, 216, 0, 0)
				DropDownHolder.Visible = false

				OptionHolder.Name = "OptionHolder"
				OptionHolder.Parent = DropDownHolder
				OptionHolder.Active = true
				OptionHolder.BackgroundColor3 = theme.main
				OptionHolder.BorderSizePixel = 0
				OptionHolder.Position = UDim2.new(0, 0, 0.0413798429, 0)
				OptionHolder.Size = UDim2.new(0, 215, 0, 146)
				OptionHolder.CanvasSize = UDim2.new(0, 0, 0, 0)
				OptionHolder.ScrollBarThickness = 0

				OptionHolderL.Name = "OptionHolderL"
				OptionHolderL.Parent = OptionHolder
				OptionHolderL.HorizontalAlignment = Enum.HorizontalAlignment.Center
				OptionHolderL.SortOrder = Enum.SortOrder.LayoutOrder
				OptionHolderL.Padding = UDim.new(0, 5)

				DDHC.CornerRadius = UDim.new(0, 8)
				DDHC.Name = "DDHC"
				DDHC.Parent = DropDownHolder

				Search:GetPropertyChangedSignal("Text"):connect(function()
					Search.TextXAlignment = Search.TextFits and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
				end)

				local function showall()
					for i,v in next, OptionHolder:GetChildren() do
						if v:IsA("TextButton") and v.Name == "Option" then 
							v.Visible = true
						end
					end
				end

				local function search(text)
					if text == "" then
						showall()
					end
					for i,v in next, OptionHolder:GetChildren() do
						if v:IsA("TextButton") and v.Name == "Option" then
							if v.Text:lower():match(text:lower()) then
								v.Visible = true
							else
								v.Visible = false
							end
						end
					end
				end

				local isopen = false
				local function opendd()
					isopen = not isopen
					if isopen then
						DropDownHolder.Visible = true
					end
					Arrow.Rotation = isopen and 0 or 90
					DropDownHolder:TweenSize(UDim2.new(0, 216,0, (isopen and 153 or 0)),"Out","Sine",0.3,false)
					task.wait(0.3)
					if not isopen then
						DropDownHolder.Visible = false
					end
					showall()
				end

				Search:GetPropertyChangedSignal("Text"):Connect(function()
					if not isopen then return end
					if Search.Text == name then return end
					search(Search.Text)
				end)

				local issearching = false
				Search.Focused:Connect(function()
					issearching = true
				end)

				Search.FocusLost:Connect(function()
					if Search.Text == "" then
						Search.Text = name
					end
					if reset then
						if issearching then return end
						Search.Text = name
					end
					if isopen then
						opendd()
					end
				end)

				Arrow.MouseButton1Click:Connect(function()
					if library.locked then return end
					opendd()
				end)

				OptionHolderL:GetPropertyChangedSignal('AbsoluteContentSize'):Connect(function()
					OptionHolder.CanvasSize = UDim2.new(0, 0, 0, OptionHolderL.AbsoluteContentSize.Y + 10)
				end)

				local current
				local funcs = {}

				funcs.AddOption = function(self,opname)
					local Option = Instance.new("TextButton")
					local BtnC = Instance.new("UICorner")

					Option.Name = "Option"
					Option.Parent = OptionHolder
					Option.BackgroundColor3 = theme.accentsecondary 
					Option.BorderSizePixel = 0
					Option.Position = UDim2.new(0.00997150969, 0, 0, 0)
					Option.Size = UDim2.new(0, 208, 0, 31)
					Option.AutoButtonColor = false
					Option.Font = Enum.Font.GothamMedium
					Option.Text = opname
					Option.TextColor3 = theme.textcolor
					Option.TextSize = 13.000

					BtnC.CornerRadius = UDim.new(0, 8)
					BtnC.Name = "BtnC"
					BtnC.Parent = Option

					Option.MouseButton1Click:Connect(function()
						callback(Option.Text)
						library.flags[flag] = Option.Text
						opendd()
						issearching = false
						if not reset then
							Search.Text = Option.Text
							if current ~= nil then
								current.TextColor3 = Color3.fromRGB(225,225,225)
							end
							Option.TextColor3 = Color3.fromRGB(0, 101, 195)
							current = Option
						else
							Search.Text = name
						end
					end)
				end

				funcs.SetList = function(self,options)
					for i,v in next, OptionHolder:GetChildren() do
						if v:IsA("TextButton") and v.Name == "Option" then
							v:Destroy()
						end
					end
					for i,v in next, options do
						funcs:AddOption(v)
					end
				end

				funcs.RemoveOption = function(self,name)
					for i,v in next, OptionHolder:GetChildren() do
						if v:IsA("TextButton") and v.Name == "Option" then
							if v.Text == name then
								v:Destroy()
							end
						end
					end
				end

				funcs:SetList(options)
				return funcs
			end

			function Holder:Separator()
				local SplitBack = Instance.new("Frame")
				local BtnC = Instance.new("UICorner")
				local SplitBar = Instance.new("TextButton")
				local BtnC_2 = Instance.new("UICorner")

				SplitBack.Name = "SplitBack"
				SplitBack.Parent = Section
				SplitBack.BackgroundColor3 = theme.accent
				SplitBack.BackgroundTransparency = 1
				SplitBack.BackgroundTransparency = 1.000
				SplitBack.BorderSizePixel = 0
				SplitBack.Position = UDim2.new(0.0204359666, 0, 0.405046493, 0)
				SplitBack.Size = UDim2.new(0, 216, 0, 17)

				BtnC.CornerRadius = UDim.new(0, 8)
				BtnC.Name = "BtnC"
				BtnC.Parent = SplitBack

				SplitBar.Name = "SplitBar"
				SplitBar.Parent = SplitBack
				SplitBar.BackgroundColor3 = theme.accent
				SplitBar.BorderSizePixel = 0
				SplitBar.Position = UDim2.new(0, 0, 0.405047238, 0)
				SplitBar.Size = UDim2.new(0, 216, 0, 5)
				SplitBar.AutoButtonColor = false
				SplitBar.Font = Enum.Font.GothamMedium
				SplitBar.Text = ""
				SplitBar.TextColor3 = Color3.fromRGB(255, 255, 255)
				SplitBar.TextSize = 13.000

				BtnC_2.CornerRadius = UDim.new(0, 8)
				BtnC_2.Name = "BtnC"
				BtnC_2.Parent = SplitBar
			end

			function Holder:ColorPicker(name,default,callback)
				local callback = callback or function() end
				local flag = name
				local default = default or Color3.fromRGB(225,225,225)
				assert(name,"a name is required to create a color picker")

				local ColorPicker = Instance.new("TextButton")
				local ColorPickerC = Instance.new("UICorner")
				local SelectedColor = Instance.new("TextButton")
				local SelectedColorC = Instance.new("UICorner")

				ColorPicker.Name = "ColorPicker"
				ColorPicker.Parent = Section
				ColorPicker.BackgroundColor3 = theme.accent
				ColorPicker.BackgroundTransparency = 1
				ColorPicker.BorderSizePixel = 0
				ColorPicker.Position = UDim2.new(0.0204359666, 0, 0.0790190771, 0)
				ColorPicker.Size = UDim2.new(0, 216, 0, 33)
				ColorPicker.AutoButtonColor = false
				ColorPicker.Font = Enum.Font.GothamMedium
				ColorPicker.Text = "  Color Picker"
				ColorPicker.TextColor3 = theme.textcolor
				ColorPicker.TextSize = 13.000
				ColorPicker.TextXAlignment = Enum.TextXAlignment.Left

				ColorPickerC.CornerRadius = UDim.new(0, 8)
				ColorPickerC.Name = "ColorPickerC"
				ColorPickerC.Parent = ColorPicker

				SelectedColor.Name = "SelectedColor"
				SelectedColor.Parent = ColorPicker
				SelectedColor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				SelectedColor.BorderSizePixel = 0
				SelectedColor.Position = UDim2.new(1, -48, 0.5, -11)
				SelectedColor.Size = UDim2.fromOffset(42, 22)
				SelectedColor.ZIndex = 3
				SelectedColor.AutoButtonColor = false
				SelectedColor.Font = Enum.Font.GothamMedium
				SelectedColor.Text = ""
				SelectedColor.TextColor3 = default
				SelectedColor.TextSize = 12.000

				SelectedColorC.CornerRadius = UDim.new(0, 4)
				SelectedColorC.Name = "SelectedColorC"
				SelectedColorC.Parent = SelectedColor

				--~ColorPickerFrame~--

				local ColorPickerFrame = Instance.new("Frame")
				local CPFC = Instance.new("UICorner")
				local SubmitBtn = Instance.new("TextButton")
				local ButtonUICorner = Instance.new("UICorner")
				local InputR = Instance.new("TextBox")
				local IGNORE = Instance.new("UICorner")
				local InputG = Instance.new("TextBox")
				local IGNORE_2 = Instance.new("UICorner")
				local InputB = Instance.new("TextBox")
				local IGNORE_3 = Instance.new("UICorner")
				local saturation = Instance.new("ImageLabel")
				local IGNORE_4 = Instance.new("UICorner")
				local saturationpicker = Instance.new("Frame")
				local IGNORE_5 = Instance.new("UICorner")
				local outline = Instance.new("Frame")
				local IGNORE_6 = Instance.new("UICorner")
				local huef = Instance.new("ImageLabel")
				local IGNORE_7 = Instance.new("UICorner")
				local huepicker = Instance.new("Frame")
				local Title = Instance.new("TextLabel")

				ColorPickerFrame.Name = "ColorPickerFrame"
				ColorPickerFrame.Parent = Main
				ColorPickerFrame.BackgroundColor3 = theme.main
				ColorPickerFrame.BorderColor3 = Color3.fromRGB(42, 42, 42)
				ColorPickerFrame.BorderSizePixel = 0
				ColorPickerFrame.Position = UDim2.new(1.01471806, 0, 0.23381938, 0)
				ColorPickerFrame.Size = UDim2.new(0, 208, 0, 197)
				ColorPickerFrame.Visible = false

				CPFC.CornerRadius = UDim.new(0, 5)
				CPFC.Name = "CPFC"
				CPFC.Parent = ColorPickerFrame

				SubmitBtn.Name = "SubmitBtn"
				SubmitBtn.Parent = ColorPickerFrame
				SubmitBtn.BackgroundColor3 = theme.accent
				SubmitBtn.BorderSizePixel = 0
				SubmitBtn.Position = UDim2.new(0.057692308, 0, 0.838497579, 0)
				SubmitBtn.Size = UDim2.new(0, 189, 0, 24)
				SubmitBtn.AutoButtonColor = false
				SubmitBtn.Font = Enum.Font.Gotham
				SubmitBtn.Text = "Submit"
				SubmitBtn.TextColor3 = theme.textcolor
				SubmitBtn.TextSize = 12.000

				ButtonUICorner.CornerRadius = UDim.new(0, 8)
				ButtonUICorner.Name = "ButtonUICorner"
				ButtonUICorner.Parent = SubmitBtn

				InputR.Name = "InputR"
				InputR.Parent = ColorPickerFrame
				InputR.BackgroundColor3 = theme.accent
				InputR.ClipsDescendants = true
				InputR.Position = UDim2.new(0.0192307699, 8, 0.852791846, -24)
				InputR.Size = UDim2.new(0, 58, 0, 16)
				InputR.ZIndex = 4
				InputR.Font = Enum.Font.GothamMedium
				InputR.PlaceholderText = "R"
				InputR.Text = ""
				InputR.TextColor3 = theme.textcolor
				InputR.TextSize = 11.000

				IGNORE.CornerRadius = UDim.new(0, 4)
				IGNORE.Name = "IGNORE"
				IGNORE.Parent = InputR

				InputG.Name = "InputG"
				InputG.Parent = ColorPickerFrame
				InputG.BackgroundColor3 = theme.accent
				InputG.ClipsDescendants = true
				InputG.Position = UDim2.new(0.0544230789, 66, 0.85307616, -24)
				InputG.Size = UDim2.new(0, 58, 0, 16)
				InputG.ZIndex = 4
				InputG.Font = Enum.Font.GothamMedium
				InputG.PlaceholderText = "G"
				InputG.Text = ""
				InputG.TextColor3 = theme.textcolor
				InputG.TextSize = 11.000

				IGNORE_2.CornerRadius = UDim.new(0, 4)
				IGNORE_2.Name = "IGNORE"
				IGNORE_2.Parent = InputG

				InputB.Name = "InputB"
				InputB.Parent = ColorPickerFrame
				InputB.BackgroundColor3 = theme.accent
				InputB.ClipsDescendants = true
				InputB.Position = UDim2.new(0.0913461521, 124, 0.852791905, -24)
				InputB.Size = UDim2.new(0, 58, 0, 16)
				InputB.ZIndex = 4
				InputB.Font = Enum.Font.GothamMedium
				InputB.PlaceholderText = "B"
				InputB.Text = ""
				InputB.TextColor3 = theme.textcolor
				InputB.TextSize = 11.000

				IGNORE_3.CornerRadius = UDim.new(0, 4)
				IGNORE_3.Name = "IGNORE"
				IGNORE_3.Parent = InputB

				saturation.Name = "saturation"
				saturation.Parent = ColorPickerFrame
				saturation.BackgroundColor3 = Color3.fromRGB(255, 0, 4)
				saturation.Position = UDim2.new(0, 12, 0, 29)
				saturation.Size = UDim2.new(0, 158, 0, 105)
				saturation.ZIndex = 2
				saturation.Image = "rbxassetid://8630797271"

				IGNORE_4.CornerRadius = UDim.new(0, 4)
				IGNORE_4.Name = "IGNORE"
				IGNORE_4.Parent = saturation

				saturationpicker.Name = "saturationpicker"
				saturationpicker.Parent = saturation
				saturationpicker.BackgroundColor3 = theme.textcolor
				saturationpicker.BorderColor3 = Color3.fromRGB(0, 0, 0)
				saturationpicker.Position = UDim2.new(0, 20, 0, 20)
				saturationpicker.Size = UDim2.new(0, 4, 0, 4)

				IGNORE_5.CornerRadius = UDim.new(0, 12)
				IGNORE_5.Name = "IGNORE"
				IGNORE_5.Parent = saturationpicker

				outline.Name = "outline"
				outline.Parent = saturationpicker
				outline.BackgroundColor3 = theme.textcolor
				outline.BorderColor3 = Color3.fromRGB(225, 225, 225)
				outline.Position = UDim2.new(0, -1, 0, -1)
				outline.Size = UDim2.new(0, 6, 0, 6)
				outline.ZIndex = 0

				IGNORE_6.CornerRadius = UDim.new(0, 12)
				IGNORE_6.Name = "IGNORE"
				IGNORE_6.Parent = outline

				huef.Name = "huef"
				huef.Parent = ColorPickerFrame
				huef.BackgroundColor3 = Color3.fromRGB(255, 0, 4)
				huef.BackgroundTransparency = 1.000
				huef.Position = UDim2.new(0.966346145, -24, 0.00137298123, 30)
				huef.Size = UDim2.new(0, 16, 0, 104)
				huef.Image = "rbxassetid://8630799159"
				huef.ScaleType = Enum.ScaleType.Crop

				IGNORE_7.CornerRadius = UDim.new(0, 4)
				IGNORE_7.Name = "IGNORE"
				IGNORE_7.Parent = huef

				huepicker.Name = "huepicker"
				huepicker.Parent = huef
				huepicker.BackgroundColor3 = theme.textcolor
				huepicker.Position = UDim2.new(0, 0, 0, 20)
				huepicker.Size = UDim2.new(1, 0, 0, 2)

				Title.Name = "Title"
				Title.Parent = ColorPickerFrame
				Title.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
				Title.BackgroundTransparency = 1.000
				Title.Position = UDim2.new(0, 0, 0.0253807101, 0)
				Title.Size = UDim2.new(0, 208, 0, 17)
				Title.Font = Enum.Font.GothamBold
				Title.Text = "   "..name
				Title.TextColor3 = theme.textcolor
				Title.TextSize = 14.000
				Title.TextXAlignment = Enum.TextXAlignment.Left

				local isopen = false
				local function openpicker()
					isopen = not isopen
					ColorPickerFrame.Visible = isopen and true or false
				end

				SelectedColor.MouseButton1Click:Connect(function()
					if library.locked then return end
					openpicker()
				end)

				SubmitBtn.MouseButton1Click:Connect(function()
					openpicker()
				end)

				local hue, sat, val = default:ToHSV()
				local slidingHue = false
				local slidingSaturation = false
				local hsv = Color3.fromHSV(hue, sat, val)

				local function updatehue(input)
					local sizeY = 1 - math.clamp((input.Position.Y - huef.AbsolutePosition.Y) / huef.AbsoluteSize.Y, 0, 1)
					local posY = math.clamp(((input.Position.Y - huef.AbsolutePosition.Y) / huef.AbsoluteSize.Y) * huef.AbsoluteSize.Y, 0, huef.AbsoluteSize.Y - 2)
					huepicker.Position = UDim2.new(0, 0, 0, posY)

					hue = sizeY
					hsv = Color3.fromHSV(sizeY, sat, val)

					InputR.Text = "R: "..math.clamp(math.floor(hsv.R * 255), 0, 255)
					InputG.Text = "G: "..math.clamp(math.floor(hsv.G * 255), 0, 255)
					InputB.Text = "B: "..math.clamp(math.floor(hsv.B * 255), 0, 255)

					saturation.BackgroundColor3 = hsv
					SelectedColor.BackgroundColor3 = hsv
					library.flags[flag] = Color3.fromRGB(hsv.r * 255, hsv.g * 255, hsv.b * 255)
					callback(Color3.fromRGB(hsv.r * 255, hsv.g * 255, hsv.b * 255))	
				end

				huef.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						slidingHue = true
						updatehue(input)
					end
				end)

				huef.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						slidingHue = false
					end
				end)

				connect(game:GetService("UserInputService").InputChanged,function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement then
						if slidingHue then
							updatehue(input)
						end
					end
				end)

				local function updatesatval(input)
					local sizeX = math.clamp((input.Position.X - saturation.AbsolutePosition.X) / saturation.AbsoluteSize.X, 0, 1)
					local sizeY = 1 - math.clamp((input.Position.Y - saturation.AbsolutePosition.Y) / saturation.AbsoluteSize.Y, 0, 1)
					local posY = math.clamp(((input.Position.Y - saturation.AbsolutePosition.Y) / saturation.AbsoluteSize.Y) * saturation.AbsoluteSize.Y, 0, saturation.AbsoluteSize.Y - 4)
					local posX = math.clamp(((input.Position.X - saturation.AbsolutePosition.X) / saturation.AbsoluteSize.X) * saturation.AbsoluteSize.X, 0, saturation.AbsoluteSize.X - 4)

					saturationpicker.Position = UDim2.new(0, posX, 0, posY)

					sat = sizeX
					val = sizeY
					hsv = Color3.fromHSV(hue, sizeX, sizeY)

					InputR.Text = "R: "..math.clamp(math.floor(hsv.R * 255), 0, 255)
					InputG.Text = "G: "..math.clamp(math.floor(hsv.G * 255), 0, 255)
					InputB.Text = "B: "..math.clamp(math.floor(hsv.B * 255), 0, 255)

					SelectedColor.BackgroundColor3 = hsv

					library.flags[flag] = Color3.fromRGB(hsv.r * 255, hsv.g * 255, hsv.b * 255)
					callback(Color3.fromRGB(hsv.r * 255, hsv.g * 255, hsv.b * 255))	
				end

				saturation.InputBegan:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						slidingSaturation = true
						updatesatval(input)
					end
				end)

				saturation.InputEnded:Connect(function(input)
					if input.UserInputType == Enum.UserInputType.MouseButton1 then
						slidingSaturation = false
					end
				end)

				connect(game:GetService("UserInputService").InputChanged,function(input)
					if input.UserInputType == Enum.UserInputType.MouseMovement then
						if slidingSaturation then
							updatesatval(input)
						end
					end
				end)

				local function set(color)
					if type(color) == "table" then
						color = Color3.fromRGB(unpack(color))
					end

					hue, sat, val = color:ToHSV()
					hsv = Color3.fromHSV(hue, sat, val)

					SelectedColor.BackgroundColor3 = hsv
					saturation.BackgroundColor3 = hsv
					saturationpicker.Position = UDim2.new(0, (math.clamp(sat * saturation.AbsoluteSize.X, 0, saturation.AbsoluteSize.X - 4)), 0, (math.clamp((1 - val) * saturation.AbsoluteSize.Y, 0, saturation.AbsoluteSize.Y - 4)))
					huepicker.Position = UDim2.new(0, 0, 0, math.clamp((1 - hue) * saturation.AbsoluteSize.Y, 0, saturation.AbsoluteSize.Y - 4))

					InputR.Text = "R: "..math.clamp(math.floor(hsv.R * 255), 0, 255)
					InputG.Text = "G: "..math.clamp(math.floor(hsv.G * 255), 0, 255)
					InputB.Text = "B: "..math.clamp(math.floor(hsv.B * 255), 0, 255)
					library.flags[flag] = Color3.fromRGB(hsv.r * 255, hsv.g * 255, hsv.b * 255)
					callback(Color3.fromRGB(hsv.r * 255, hsv.g * 255, hsv.b * 255))
				end

				set(default)

				local funcs = {}

				funcs.SetColor = function(self,color)
					set(color)
				end
				return funcs
			end
			return Holder
		end
		return section
	end
	
	-- Optional collapsible groups. Existing CreateTab calls remain valid.
	function tab:CreateCategory(name,expanded)
	 navOrder+=1
	 local group={expanded=expanded~=false,buttons={}}
	 local header=Instance.new("TextButton")
	 header.Name="Category_"..name; header.Parent=TabHolder
	 header.LayoutOrder=navOrder; header.Size=UDim2.fromOffset(190,32)
	 header.BackgroundColor3=theme.accent; header.BorderSizePixel=0
	 header.Font=Enum.Font.GothamBold; header.TextSize=12; header.TextColor3=theme.textcolor
	 header.TextXAlignment=Enum.TextXAlignment.Left; rounded(header,8); outline(header)
	 local function update()
	  header.Text="  "..name..(group.expanded and "  -" or "  +")
	  for _,button in ipairs(group.buttons) do button.Visible=group.expanded end
	 end
	 categories[header]=group
	 header.Activated:Connect(function() if not library.locked then group.expanded=not group.expanded; update() end end)
	 function group:CreateTab(tabName,icon)
	  local section=tab:CreateTab(tabName,icon)
	  local button=lastButton
	  table.insert(group.buttons,button); tabCategories[button]=group
	  button.TabBtnPadding.PaddingLeft=UDim.new(0,20)
	  update()
	  return section
	 end
	 update()
	 return group
	end

	local Tween=game:GetService("TweenService")
	local Debris=game:GetService("Debris")
	local stars=Instance.new("Frame")
	stars.Name="Starfield"; stars.Parent=Main; stars.BackgroundTransparency=1
	stars.Size=UDim2.fromScale(1,1); stars.ClipsDescendants=true; stars.ZIndex=0
	local rng=Random.new(29)
	local starTweens={}
	local starSpecs={}
	local function roundBody(parent,size,color,zIndex)
	 local body=Instance.new("Frame"); body.Parent=parent
	 body.AnchorPoint=Vector2.new(.5,.5); body.Position=UDim2.fromScale(.5,.5)
	 body.Size=UDim2.fromOffset(size,size); body.BorderSizePixel=0
	 body.BackgroundColor3=color; body.ZIndex=zIndex or 0; rounded(body,100)
	 return body
	end
	for n=1,52 do
	 local holder=Instance.new("Frame"); holder.Parent=stars; holder.BackgroundTransparency=1
	 holder.AnchorPoint=Vector2.new(.5,.5); holder.Size=UDim2.fromOffset(8,8); holder.ZIndex=0
	 local origin=UDim2.fromScale(rng:NextNumber(.30,.98),rng:NextNumber(.025,.975))
	 holder.Position=origin
	 local tint=n%3==0 and theme.lightcontrast or Color3.fromRGB(204,211,232)
	 local size=n%7==0 and 3 or (n%2==0 and 2 or 1)
	 local dot=roundBody(holder,size,tint,1)
	 local dim=rng:NextNumber(.58,.82); dot.BackgroundTransparency=dim
	 local halo
	 if n%3==0 then
	  halo=roundBody(holder,size+4,tint,0); halo.BackgroundTransparency=.94
	 end
	 table.insert(starSpecs,{holder=holder,dot=dot,halo=halo,origin=origin,dim=dim,
	  drift=Vector2.new(rng:NextInteger(-32,32),rng:NextInteger(-24,-10)),
	  speed=rng:NextNumber(15,27),twinkle=rng:NextNumber(3.5,8.5),phase=rng:NextNumber(0,4)})
	end
	-- Planetary orbits occupy the open canvas behind the UI.
	-- Free canvas is x 486..741 of the 760x490 Main frame (right of the 248px section column) and
	-- y 228..478 (below the 148px Home card), so the system is centred at (613,350) and stays within
	-- +-124px / +-109px. The orbits are nested ellipses
	-- (inner fully inside outer), so for any phase the bodies keep a positive gap (>=7.6px).
	local orbitPlan={sun=42,
	 {rx=62,ry=44,size=30,phase=0,rate=1},
	 {rx=105,ry=87,size=40,phase=2.3,rate=2}}
	local system=Instance.new("Frame"); system.Name="PlanetarySystem"; system.Parent=stars
	system.BackgroundTransparency=1; system.AnchorPoint=Vector2.new(.5,.5)
	system.Position=UDim2.fromScale(613/760,350/490); system.Size=UDim2.fromOffset(250,220); system.ZIndex=0
	local function orbitLine(width,height)
	 local tilt=math.rad(-18)
	 local function point(t)
	  local x,y=math.cos(t)*width/2,math.sin(t)*height/2
	  return Vector2.new(x*math.cos(tilt)-y*math.sin(tilt),x*math.sin(tilt)+y*math.cos(tilt))
	 end
	 for n=0,47 do
	  local a,b=point(n*math.pi/24),point((n+1)*math.pi/24)
	  local d=b-a; local mid=(a+b)/2
	  local line=Instance.new("Frame"); line.Parent=system; line.AnchorPoint=Vector2.new(.5,.5)
	  line.Position=UDim2.new(.5,mid.X,.5,mid.Y); line.Size=UDim2.fromOffset(d.Magnitude+1,1)
	  line.Rotation=math.deg(math.atan2(d.Y,d.X)); line.BorderSizePixel=0
	  line.BackgroundColor3=theme.lightcontrast; line.BackgroundTransparency=.84; line.ZIndex=0
	 end
	end
	for _,o in ipairs(orbitPlan) do orbitLine(o.rx*2,o.ry*2) end
	-- Shaded globe artwork uses compact horizontal color runs.
	-- It renders entirely with native GUI frames and needs no image permissions.
	local globeRuns={
	 [[1102026090a8ff1302026090c0ff1502026090a8ff1702014878a8800d0301487890800e0301487860bf0f0301789090ff100301307890ff1103013060a8ff120301306090ff130301186090ff140301486078ff150301487878ff160301486078ff170301307890ff180301487890ff190301607878ff1a0301486060801b0301306078800a0401487890800b04013060a8bf0c04011860a8ff0d0401487890ff0e04014890c0ff0f04013078a8ff100401186090ff1104011860a8ff120401607878ff1304013078a8ff140401909078ff150401787860ff160403486048ff190401606048ff1a0401486048ff1b0401306048ff1c0401486060ff1d040148607880090501607890800a05013078a8ff0b05011860a8ff0c05014890c0ff0d05014878a8ff0e05031860a8ff110502787848ff1305014890a8ff140502607848ff160501606048ff170501486030ff180501606048ff190501306030ff1a0501486030ff1b0502304848ff1d0501486060ff1e0501306060ff090601607890ff0a06011860a8ff0b06011878a8ff0c060160a8c0ff0d0601186090ff0e06021860a8ff100601307890ff110601607878ff120601307890ff130601789078ff140601306030ff150601486030ff160601607848ff170601787860ff180601787848ff190601486030ff1a0601304830ff1b0601306048ff1c0601304848ff1d0601304830ff1e0601304848ff1f0601486060bf070702487890ff0907014878a8ff0a07011878a8ff0b07016090c0ff0c0701184890ff0d07021860a8ff0f0701186090ff1007013078a8ff110701a8c0c0ff120701909078ff130701607848ff140704486030ff180702606030ff1a0701306030ff1b0701306048ff1c0701304830ff1d0701484830ff1e0701304830ff1f0701304848ff200701304860ff210701306090800708033078a8ff0a08011860a8ff0b0802186090ff0d08021860a8ff0f0801186090ff100801487860ff110801609060ff120801609078ff130801306078ff140801186090ff150801186060ff160802306030ff180803486030ff1b0801486048ff1c0801486030ff1d0801486048ff1e0801606048ff1f0801304830ff200801184830ff210801304848bf0509011878a8800609011860a8ff070901186090ff0809011860a8ff0909011878a8ff0a09031860a8ff0d09011878a8ff0e0901487878ff0f0901306060ff100902607848ff120901609078ff130902487890ff150901306060ff160902184890ff180901306078ff190901306060ff1a0901486030ff1b0902304830ff1d0901486048ff1e0901304830ff1f0901484830ff200901484848ff210901304830ff220901304860bf040a014878a880050a016090c0ff060a01186090ff070a01184890ff080a011860a8ff090a011878a8ff0a0a011860a8ff0b0a021878a8ff0d0a013090c0ff0e0a01909060ff0f0a02607848ff110a01909060ff120a02a8c0a8ff140a0190a878ff150a01909078ff160a01486030ff170a01787848ff180a01307890ff190a01186090ff1a0a01306060ff1b0a01486030ff1c0a04304830ff200a01484830ff210a01304830ff220a01183048ff230a01306090ff040b011860a8bf050b02186090ff070b023060a8ff090b014890c0ff0a0b021878a8ff0c0b014890c0ff0d0b01789090ff0e0b01789060ff0f0b02787848ff110b0190a878ff120b02c0c0a8ff140b0190a878ff150b01789060ff160b01607848ff170b01a89078ff180b01a8c0a8ff190b01606030ff1a0b01606048ff1b0b01306060ff1c0b02304830ff1e0b01304818ff1f0b01304830ff200b01486048ff210b01304830ff220b01303030ff230b01183048ff040c011860a8ff050c01186090ff060c016090c0ff070c014878a8ff080c011860a8ff090c013078a8ff0a0c016090c0ff0b0c0178c0d8ff0c0c016090c0ff0d0c01609090ff0e0c01789048ff0f0c01787848ff100c01607848ff110c01607830ff120c01789060ff130c01a8a890ff140c02607830ff160c0190a878ff170c02a8a890ff190c01789060ff1a0c01486030ff1b0c01184878ff1c0c01306060ff1d0c01607860ff1e0c01304830ff1f0c01486048ff200c01606060ff210c01486060ff220c01303030ff230c01304848ff240c0118304880030d011860a880040d02186090ff060d016090c0ff070d011860a8ff080d033078a8ff0b0d013090c0ff0c0d011878a8ff0d0d01487878ff0e0d01909060ff0f0d02789048ff110d02486030ff130d01607830ff140d01787848ff150d02607848ff170d01787848ff180d01a8a890ff190d01789060ff1a0d01606030ff1b0d01486030ff1c0d01184860ff1d0d01304830ff1e0d03484830ff210d01304860ff220d01304848ff230d01303030ff240d01184848ff030e013078a8bf040e01306090ff050e013078a8ff060e014890c0ff070e011878a8ff080e013078a8ff090e021860a8ff0b0e021878a8ff0d0e03909048ff100e01787848ff110e02486030ff130e01607830ff140e0190a890ff150e0190a878ff160e02787848ff180e01909060ff190e01789060ff1a0e01787860ff1b0e01606030ff1c0e01484848ff1d0e02486048ff1f0e02484830ff210e01304860ff220e01183048ff230e01183030ff240e01303048ff250e0118487880030f02186090ff050f023078a8ff070f01186090ff080f0178a8d8ff090f011860a8ff0a0f031878a8ff0d0f01789048ff0e0f02607848ff100f02787848ff120f01607830ff130f01486030ff140f01607830ff150f01909078ff160f01607848ff170f01607830ff180f02787848ff1a0f01787860ff1b0f01786030ff1c0f02606030ff1e0f01604830ff1f0f01606048ff200f01484830ff210f02183048ff230f01003048ff240f01183030ff250f01184860ff031002186090ff0510011860a8ff0610013078a8ff07100190c0d8ff0810014890c0ff0910021878a8ff0b10013078a8ff0c10011878a8ff0d1001487878ff0e1001789060ff0f1001607848ff101001787848ff111001907848ff121001787848ff131001486030ff141001306030ff151001486030ff161001607830ff171001606030ff181001787848ff191001606030ff1a1001786048ff1b1003606030ff1e1001484830ff1f1001486060ff201001486078ff211003003048ff241001183030ff251001183060ff021101607890ff031101487890ff0411013078a8ff0511014890a8ff0611013078a8ff07110190a8d8ff08110178a8c0ff0911014890c0ff0a11011860a8ff0b11011878a8ff0c11013078a8ff0d11014878a8ff0e110190a878ff0f1104787848ff131101789060ff141102306030ff161101607860ff171101789060ff181101787848ff191101607848ff1a1101787860ff1b1101606048ff1c1101606030ff1d1101606048ff1e1101607860ff1f1101484830ff201101183060ff211101184848ff221102003048ff241101183030ff251101183048ff26110118487880021201607890ff031201486060ff0412014878a8ff051201186090ff0612014878a8ff0712014890a8ff0812014890c0ff0912011878a8ff0a12013078a8ff0b12031860a8ff0e1201789078ff0f1201909078ff10120290a878ff121201789060ff131201607860ff141201789078ff151203909078ff181202787860ff1a1201909090ff1b1201789078ff1c1201606048ff1d1201606030ff1e1201484830ff1f1201304830ff201201183048ff211201184848ff221201003048ff231201183048ff241201001830ff251201183048ff26120118486080021301487878ff031301486048ff041301487878ff051301186090ff061301307890ff071301306090ff081302186090ff0a1301306090ff0b1301184890ff0c1302186090ff0e13016090c0ff0f1301487878ff101301609060ff111302607860ff131301486030ff141301787848ff151301787860ff161301607860ff171301607848ff181301606030ff191301786048ff1a1302606048ff1c1301606030ff1d1302484830ff1f1304183048ff231301303048ff241301001830ff251301183048ff26130118306080021402486060ff041401606048ff051401186090ff061401184878ff071402184890ff0914014878a8ff0a1401184890ff0b1401184878ff0c1401184890ff0d1401186090ff0e14014890a8ff0f14013078a8ff101401487878ff111401789078ff121401487848ff131402486030ff151401606048ff161406606030ff1c1401604830ff1d1402484830ff1f1403003048ff221401183048ff231401183030ff241401001830ff251401183048ff26140118306080021501306060ff031501306048ff041501486048ff051501486030ff061501306060ff071501184878ff081501186090ff0915016090a8ff0a1502184878ff0c1505186090ff111501486078ff121501486048ff131502486030ff151501606030ff161502486030ff181502606030ff1a1503484830ff1d1501606048ff1e1501606060ff1f1501486060ff201502183048ff221501183030ff231502001830ff251501183048ff26150118306080021601306060ff031601306048ff041601486030ff051601486048ff061602306030ff081602186090ff0a1603184878ff0d1604186090ff111601184878ff121601184848ff131601486030ff141601606030ff151601606048ff161601486030ff171603484830ff1a1602304818ff1c1602484830ff1e1601003048ff1f1601304860ff201601183048ff211604001830ff251601183048ff2616011848608002170130607880031701304848ff041701486048ff051701486030ff061702306030ff081702184878ff0a1702186090ff0c1701184878ff0d1703186090ff101703184878ff131701304848ff141701486030ff151701789078ff161701486030ff171702304830ff191701304818ff1a1701304830ff1b1701304818ff1c1702484830ff1e1701003048ff1f1701183048ff201704001830ff241701183030ff251701183048ff031801304848ff041801486048ff051801789078ff061801606048ff071801486030ff081805184878ff0d1801186078ff0e1801186090ff0f1802184878ff111802306078ff131801487890ff141801787860ff151801607860ff161804304830ff1a1801606060ff1b1801484830ff1c1801304818ff1d1801183030ff1e1801003048ff1f1801181830ff201804001830ff241801183048ff251801183060ff031901486078ff041901304848ff051901304830ff061901607860ff071901606048ff0819016090a8ff091901184878ff0a1901306078ff0b1901306090ff0c19016090a8ff0d1901306090ff0e1901184878ff0f1901186078ff101901607890ff111902184878ff131901306078ff141901184860ff151905304818ff1a1901484830ff1b1901484848ff1c1901304830ff1d1901003048ff1e1901183018ff1f1901181818ff201904001830ff241901183048ff251901184878ff031a0130606080041a01486060ff051a01607860ff061a01486048ff071a01304848ff081a01184878ff091a01306078ff0a1a01184878ff0b1a01306078ff0c1a04184878ff101a01306078ff111a02184878ff131a01184860ff141a01003060ff151a02304818ff171a01184818ff181a01304830ff191a01484830ff1a1a02486048ff1c1a01183030ff1d1a01001830ff1e1a01183018ff1f1a01001818ff201a02001830ff221a01181830ff231a01001830ff241a01183048ff031b0130609080041b01486060ff051b01486048ff061b01486060ff071b02184878ff091b01184860ff0a1b01304878ff0b1b04184878ff0f1b01184860ff101b01306078ff111b02184860ff131b01184878ff141b01184860ff151b01304830ff161b01184818ff171b01183018ff181b01486048ff191b01484830ff1a1b01606060ff1b1b01183018ff1c1b01003048ff1d1b01001830ff1e1b01183018ff1f1b03001830ff221b01181830ff231b01183048ff241b01184860ff041c01304860ff051c01304848ff061c01484830ff071c01184860ff081c01186078ff091c01184878ff0a1c02184860ff0c1c01004860ff0d1c02184860ff0f1c01184878ff101c02184860ff121c01004860ff131c01183060ff141c01003060ff151c01184848ff161c01304818ff171c01304830ff181c01183018ff191c01304830ff1a1c01303018ff1b1c01003048ff1c1c01003030ff1d1c01001830ff1e1c01181818ff1f1c03001830ff221c01183030ff231c01183048ff241c0118486080041d0130607880051d01304860ff061d01484848ff071d01184860ff081d01184878ff091d04184860ff0d1d01306078ff0e1d02184860ff101d02003060ff121d01184860ff131d01003048ff141d01304860ff151d01606078ff161d01183030ff171d01303018ff181d02183018ff1a1d01183030ff1b1d07001830ff221d01183048ff231d01184878ff051e01304860ff061e01304848ff071e01183060ff081e03184860ff0b1e01003060ff0c1e02486078ff0e1e01306078ff0f1e01304860ff101e01184860ff111e01003060ff121e01183060ff131e01184860ff141e01606078ff151e01304860ff161e01003048ff171e01183030ff181e01001830ff191e01183048ff1a1e08001830ff221e01183060ff061f01304848bf071f01304860ff081f01183060ff091f01184860ff0a1f01183060ff0b1f02184860ff0d1f01306078ff0e1f01304860ff0f1f01486078ff101f03184860ff131f01304860ff141f01183048ff151f01003048ff161f01183048ff171f02001830ff191f01183030ff1a1f04001830ff1e1f01181830ff1f1f02001830ff211f01183048ff072002304860ff092003183060ff0c2001184860ff0d2001304860ff0e2001184860ff0f2001003048ff102001183048ff112001304860ff122004003048ff162002001830ff182001183030ff192001303048ff1a2003181830ff1d2001183030ff1e2001001830ff1f2001183030ff202001183048ff2120011830608007210130609080082101304860bf092101183060ff0a2101183048ff0b2102003048ff0d2101304860ff0e2101183048ff0f2101003048ff102101183048ff112101304860ff122102003048ff142101003030ff152103001830ff182105181830ff1d2101183030ff1e2102183048ff20210118306080092201184860bf0a2201183060ff0b2201183048ff0c2201003048ff0d2201183048ff0e2201303048ff0f2201183048ff102201003048ff112202183048ff132204001830ff172201181830ff182204001830ff1c2201183030ff1d2201183048ff1e2201183060ff0a2301306090ff0b2301183060ff0c2302183048ff0e2301003048ff0f2301003030ff102307001830ff172301181830ff182303001830ff1b2302183048ff1d2301184878ff0c2401183060800d2401183060ff0e2402183048ff102407001830ff172401183030ff182403183048ff1b2401184860ff1c2401304878800e2501184878800f2502183060ff112507183048ff182501183060ff192501184878ff112602304878801326033048608016260130487880]],
	 [[110204a89060ff150201a87860ff160201907860ff170201907860800d0301a87860800e0301a89060bf0f0304a89060ff130302a89078ff150301a89060ff160301a87860ff170301907860ff180301907848ff190301786048ff1a0301786048801b0301604830800a0401784830800b0401906048bf0c0401a87860ff0d0402a87848ff0f0402a86048ff110402a87848ff130401a87860ff140403a87848ff170402906048ff190402784830ff1b0402604830ff1d040148301880090501a87860800a0502a87860ff0c0501c07860ff0d0501a87860ff0e0501c07860ff0f0501c09060ff100502c07860ff120503a87860ff150501a86048ff160502906048ff180501a87860ff190502a89060ff1b0501907860ff1c0501906048ff1d0501604830ff1e0501484830ff090602d8a878ff0b0603d8c090ff0e0602d8a890ff100604d8c090ff140601d8a890ff150601d8a878ff160601c0a878ff170602c09078ff190601a89060ff1a0601a87860ff1b0602907860ff1d0602786048ff1f0601604848bf070701a87860ff080701c0a878ff090702d8a878ff0b0701d8c090ff0c0701d8a890ff0d0707d8a878ff140701d8a890ff150701d8a878ff160703c09078ff190701a89078ff1a0701a87860ff1b0701907860ff1c0701906048ff1d0702786048ff1f0701604848ff200701484830ff21070130301880070801a89060ff080802c09060ff0a0801c09078ff0b080ad8a878ff150801c0a878ff160802c09078ff180801a89060ff190801a87860ff1a0801907848ff1b0802906048ff1d0802786048ff1f0802604830ff210801483030bf05090190483080060901906048ff070901a86048ff080901a87860ff090901c07860ff0a0901c07848ff0b0901a87848ff0c0903c07848ff0f0901a87848ff100901c07860ff110901c09060ff120902c07860ff140902c09060ff160901a87860ff170901a87848ff180904906048ff1c0901786030ff1d0901784830ff1e0903604830ff210901483018ff220901301818bf040a0178483080050a01906048ff060a01c09060ff070a01d8a878ff080a01d8a890ff090a01d8a878ff0a0a01d8a890ff0b0a01d8a878ff0c0a01d89078ff0d0a03a87848ff100a01c09060ff110a01c07860ff120a05a86048ff170a01a87848ff180a01a87860ff190a02a89060ff1b0a02a87860ff1d0a01907860ff1e0a01906048ff1f0a01786048ff200a01604848ff210a01604830ff220a01303018ff230a01181818ff040b01a89060bf050b01c0a878ff060b02d8a890ff080b02d8c090ff0a0b03f0c090ff0d0b01d8a890ff0e0b01d8a878ff0f0b02d8c090ff110b01f0c090ff120b01d8a890ff130b01c0a878ff140b02c09060ff160b03c0a878ff190b01c09078ff1a0b02a89060ff1c0b01a87860ff1d0b02907860ff1f0b02786048ff210b01604848ff220b01484830ff230b01303018ff040c02c0a878ff060c05d8a878ff0b0c01d8c090ff0c0c01d8a890ff0d0c01d8a878ff0e0c02d8c090ff100c01f0c090ff110c02d8a890ff130c02d8c090ff150c01d8a890ff160c01c0a878ff170c01c09078ff180c01a89060ff190c03a87860ff1c0c02907860ff1e0c01907848ff1f0c02786048ff210c01604830ff220c01483030ff230c01303018ff240c0130181880030d01a8906080040d01c09078ff050d03d8a878ff080d01d89078ff090d01c09060ff0a0d01d8a878ff0b0d02d89078ff0d0d07d8a878ff140d02c09078ff160d02c09060ff180d01a89060ff190d02a87860ff1b0d01907860ff1c0d02906048ff1e0d02786048ff200d02604830ff220d01484830ff230d01303018ff240d01301818ff030e01906048bf040e05a87848ff090e01c07860ff0a0e01c09060ff0b0e04c07860ff0f0e01c07848ff100e01a87848ff110e03c07860ff140e02a87848ff160e01a86048ff170e02906048ff190e02906030ff1b0e03784830ff1e0e02604830ff200e01603030ff210e01483030ff220e01483018ff230e02301818ff250e0130301880030f01906048ff040f01a87860ff050f01c09060ff060f02d8a878ff080f01d8c090ff090f07f0c090ff100f01d8a878ff110f01c09078ff120f01a87848ff130f04a86048ff170f01a87848ff180f04a87860ff1c0f01907860ff1d0f01907848ff1e0f01784830ff1f0f03604830ff220f01484830ff230f01483030ff240f01303018ff250f01301818ff031001a89078ff041001c0a878ff051002d8a890ff071001d8a878ff081003d8a890ff0b1002d8a878ff0d1004d8c090ff111002d8a890ff131001d8a878ff141003c0a878ff171002c09078ff191002a89078ff1b1002a89060ff1d1001907860ff1e1001907848ff1f1002786048ff211001606048ff221001484830ff231001483030ff241001303018ff251001301818ff021101907860ff031103c09078ff061101c0a878ff071108d8a878ff0f1102c09078ff111102d8a878ff131102c0a878ff151101c09060ff161103a89060ff191101a87860ff1a1103907860ff1d1103786048ff201101604848ff211101604830ff221102483030ff241102301818ff26110118181880021201907848ff031202a89060ff051202a87860ff071204a87848ff0b1201a87860ff0c1203c09060ff0f1201c0a878ff101202c09078ff121201c0a878ff131201c09060ff141205a87860ff191202907860ff1b1202907848ff1d1203786048ff201202604830ff221201483030ff231202301818ff251201181818ff26120118181880021301784830ff031302906048ff051302a87848ff071301a87860ff081303c09060ff0b1301a87848ff0c1306a86048ff121301a87848ff131305906048ff181303786030ff1b1302784830ff1d1303604830ff201301483030ff211301483018ff221301303018ff231303301818ff26130130181880021401907860ff031401a89078ff041401c0a878ff051401c0a890ff061403d8c090ff091401d8a890ff0a1401d8c090ff0b1401d8a890ff0c1403c09060ff0f1401a89060ff101401a87860ff111401a87848ff121402a87860ff141402c09078ff161402a89060ff181401a87860ff191401907848ff1a1401907860ff1b1401786048ff1c1401784830ff1d1402604830ff1f1403483018ff221404303018ff26140130301880021501907848ff031501a87860ff041501a89060ff051503c09078ff081502c0a878ff0a1501c09078ff0b1501c0a878ff0c1501d8a878ff0d1501d8a890ff0e1501c0a878ff0f1501d8a878ff101501d8a890ff111502c0a878ff131502c09078ff151503a89060ff181502a87860ff1a1503907860ff1d1502786048ff1f1501604848ff201501604830ff211501484830ff221501483030ff231501303018ff241502301818ff26150130181880021601786048ff031601907860ff041602a87860ff061602a89060ff081601c09060ff091602c09078ff0b1602c09060ff0d1602c09078ff0f1601c0a878ff101603c09078ff131601a89060ff141603a87860ff171602907860ff191602907848ff1b1603786048ff1e1601606048ff1f1601604830ff201601484830ff211601483030ff221601303018ff231603301818ff2616013018188002170178604880031701786048ff041701906048ff051701906030ff061704906048ff0a1701a86048ff0b1701906048ff0c1701a86048ff0d1705a87848ff121701907848ff131704906048ff171701786048ff181704784830ff1c1703604830ff1f1701483030ff201701483018ff211701303018ff221702301818ff241702181818ff031801784830ff041801907860ff051801a87860ff061802a89060ff081801a89078ff091804c09078ff0d1801a89060ff0e1808a87860ff161801907860ff171801907848ff181802784830ff1a1801783018ff1b1803603018ff1e1801483018ff1f1802483030ff211801303018ff221804301818ff031901786048ff041903907860ff071902a87860ff091904a89060ff0d1901a89078ff0e1901c0a878ff0f1901c09078ff101902a89078ff121901a87860ff131903907860ff161901906048ff171901784830ff181902783018ff1a1903603018ff1d1901483018ff1e1901481818ff1f1901483018ff201901483030ff211901303018ff221901301818ff231903303018ff031a0178604880041a01786048ff051a03906048ff081a01907848ff091a01907860ff0a1a04a87860ff0e1a01a89060ff0f1a01a87860ff101a04907860ff141a01907848ff151a01906048ff161a01784830ff171a01783030ff181a01783018ff191a04603018ff1d1a02481818ff1f1a01483018ff201a01303018ff211a04301818ff031b0160483080041b01604830ff051b03784830ff081b01786048ff091b01906048ff0a1b04907848ff0e1b01907860ff0f1b02906048ff111b01907848ff121b01906048ff131b03786048ff161b01784830ff171b01604830ff181b04603018ff1c1b02481818ff1e1b01483018ff1f1b01303018ff201b05301818ff041c01483018ff051c03604830ff081c0d784830ff151c02604830ff171c01603018ff181c05483018ff1d1c02303018ff1f1c03301818ff221c02181818ff241c0118181880041d0148483080051d01604848ff061d05786048ff0b1d03906048ff0e1d03786048ff111d01907848ff121d05786048ff171d01606048ff181d02604830ff1a1d01484830ff1b1d02483030ff1d1d01303018ff1e1d01301818ff1f1d02181818ff211d03301818ff051e01484830ff061e01606048ff071e02786048ff091e01787860ff0a1e04907860ff0e1e01787848ff0f1e01787860ff101e04786048ff141e01604848ff151e02606048ff171e03604830ff1a1e01484830ff1b1e02483030ff1d1e06303018ff061f01484830bf071f02604830ff091f01606048ff0a1f07786048ff111f01604848ff121f05604830ff171f01484830ff181f03483030ff1b1f01303018ff1c1f06301818ff072001483018ff082001483030ff092003604830ff0c2001604848ff0d2005604830ff122006483030ff182003303018ff1b2006301818ff2120013018188007210118181880082101301818bf092104483018ff0d2102483030ff0f2105483018ff142101303018ff152106301818ff1b2105181818ff20210118181880092201303018bf0a2203303018ff0d2202483018ff0f2204483030ff132201483018ff142203303018ff172208301818ff0a2302301818ff0c2302303018ff0e2301303030ff0f2302303018ff112301303030ff122302303018ff142304301818ff182302303018ff1a2301301818ff1b2301303018ff1c2302301818ff0c2401301818800d240f301818ff1c2401301818800e2501301818800f2502301818ff112504181818ff152504301818ff192501181818ff11260618181880]],
	 [[1208039078488015080190604880160801786030800f0901d8c07880100901c0a878ff110901d8a878ff120903c0a878ff150901c09060ff160902a89060ff180901907848bf190901786048800d0a01a89048800e0a08c09060ff160a01a89060ff170a01a87848ff180a01907848ff190a01786048ff1a0a01604830ff0c0b01d8a878800d0b01d8a878ff0e0b04d8c078ff120b02d8a878ff140b02c0a860ff160b01c09060ff170b01a89060ff180b01a87860ff190b01907848ff1a0b01786048ff1b0b01604830ff0b0c01c09060800c0c01c0a860ff0d0c01d8a878ff0e0c02f0c078ff100c03d8c078ff130c01f0c078ff140c01d8c090ff150c01d8c078ff160c01c0a878ff170c01c0a860ff180c02a89060ff1a0c01907848ff1b0c01786048ff1c0c01604830ff1d0c01c0a878bf1e0c02d8c090bf200c02a89060bf220c01c0a878bf230c01a89078bf0a0d01a89060800b0d01c0a860ff0c0d07d8a878ff130d01d8a860ff140d01c0a860ff150d02c09060ff170d01a89060ff180d01a87848ff190d02907848ff1b0d01786048ff1c0d02604830ff1e0d02a89078bf200d01a8a878bf210d01907860bf220d01a89078bf230d01a89060bf240d01c0a878bf250d01907860bf0a0e01c0a878ff0b0e02d8c078ff0d0e05f0c078ff120e02d8c078ff140e02d8a878ff160e01c0a878ff170e01c0a860ff180e02a89060ff1a0e01907848ff1b0e01787848ff1c0e01786048ff1d0e01484830ff1e0e0130181880210e01a8906080220e01c0a878bf230e01a89078bf240e01907860bf250e01c0a878bf260e01a89060bf090f01c09060800a0f01c0a860ff0b0f02d8a860ff0d0f02d8a878ff0f0f04d8a860ff130f02c0a860ff150f02c09060ff170f01a89060ff180f01a87848ff190f02907848ff1b0f01786048ff1c0f01606030ff1d0f01484830ff1e0f01303018ff220f01a89060bf230f01c0a878bf240f01c0a878ff250f01909060ff260f01a89078ff270f01d8c09080091001c0a860ff0a1001d8a878ff0b1002d8c078ff0d1001f0c078ff0e1001f0c090ff0f1003f0c078ff121002d8c078ff141001d8a878ff151002c0a878ff171001c0a860ff181002a89060ff1a1001907848ff1b1002786048ff1d1001484830ff1e1001303018ff1f100130301880221001a8907880231002c0a878ff251001a89078ff261001a89060ff091101c09060ff0a1101c0a860ff0b1107d8a878ff121101d8a860ff131101c0a860ff141102c09060ff161102a89060ff181102907848ff1a1101906048ff1b1101786048ff1c1101606030ff1d1101484830ff1e1101303018ff1f110130181880221103907860ff251101909060ff261101a8907880081201a89060bf091201c0a860ff0a1202d8a878ff0c1206d8c078ff121202d8a878ff141202c0a878ff161201c0a860ff171202a89060ff191201907860ff1a1201907848ff1b1201786048ff1c1201606030ff1d1201484830ff1e1201303018ff1f1201301818ff221201c0a878ff231201c0c090ff241201d8c090ff251201d8c09080061301a8907880071301c0a878bf081301907848ff091301a89060ff0a1302c09060ff0c1306c0a860ff121302c09060ff141302a89060ff161301a89048ff171301a87848ff181301907848ff191301906048ff1a1301786048ff1b1301606030ff1c1301604830ff1d1301483018ff1e1301303018ff1f1301301818ff201301c0a87880211301d8c090ff221302c0a878ff051401a89078bf061401a89060bf071401c0a878bf081401a89078ff091402c0a878ff0b1401d8a878ff0c1405d8c078ff111401d8a878ff121401d8c078ff131401d8a878ff141402c0a878ff161401c0a860ff171402a89060ff191401907860ff1a1401787848ff1b1401786048ff1c1401606030ff1d1401484830ff1e1401303018ff1f1401606048ff201401907860ff211401909060ff221401907860ff041501c0a878bf051501a89060bf061501d8c090bf08150190784880091501a87848ff0a1501a89060ff0b1508c09060ff131503a89060ff161501a87848ff171502907848ff191501786048ff1a1501786030ff1b1501604830ff1c1501484830ff1d1501606048ff1e1501c0a890ff1f1502c0a878ff211501c0a878bf031601d8c090bf041601a89060bf051601c0a878bf08160178784880091601a89060ff0a1601c0a860ff0b1607c0a878ff121601c09060ff131602a89060ff151601a87848ff161602907848ff181603786048ff1b1601604830ff1c1602907860ff1e1602a89060ff021701a89078bf031701907860bf041702a89060bf091702907848ff0b1709a89060ff141701a87860ff151703907848ff181701786048ff191701a89060ff1a1701a89078ff1b1701a89060ff1c1701909060ff1d1701787848ff1e1701606048ff1f170130301880011801c0a87880021801a89060bf031801907860bf041801c0a878bf051801a89078bf091801786048bf0a1802907848ff0c1801a87848ff0d1802a89060ff0f1802a87848ff111806907848ff171801a89060ff181801a89078ff191801c0a878ff1a1801a89060ff1b1801786048ff1c1801484830ff1d1802301818ff011901c0a878bf021901a89060bf031901c0a878ff041901a89078ff051901d8c090ff061901a89060ff091901786048800a1901786048ff0b1901907848ff0c1902907860ff0e1903a89060ff111902907860ff131901a89060ff141901c0a878ff151901a89078ff161901c0a878ff171901a89060ff181901d8c090ff191901484830ff1a1901483030ff1b1904303018ff011a01c0a87880021a01a89078ff031a02c0a878ff051a01a89060ff061a01c0a878ff071a01a89060ff081a01c0a878bf091a01907860800a1a01787848ff0b1a03907848ff0e1a01a89060ff0f1a01786048ff101a01c0a878ff111a01a8a878ff121a01c0a878ff131a01a89078ff141a01c0a878ff151a01907848ff161a01907860ff171a01786048ff181a01483030ff191a01483018ff1a1a01303018ff1b1a03301818ff031b02c0a878ff051b01a89078ff061b02c0a878ff081b01907860ff091b01c0a878ff0a1b01d8c090ff0b1b01c0a878ff0c1b01907860ff0d1b01a89078ff0e1b01c0a878ff0f1b01a89078ff101b01c0a878ff111b01d8c090ff121b01907848ff131b01786048ff141b01606030ff151b02604830ff171b01484830ff181b01483030ff191b04303018ff1d1b0130301880041c01a8907880051c01d8c09080061c01a8907880071c01a8906080081c01c0a878ff091c01d8c090bf0a1c01d8c090800b1c01a89060800c1c01786048ff0d1c01907848ff0e1c01786048ff0f1c01907860ff101c04604830ff141c02484830ff161c01483018ff171c01303018ff181c04301818ff1c1c01301818bf0d1d01303018bf0e1d01483030ff0f1d04484830ff131d01483030ff141d07303018ff1b1d01301818800e1e01301818800f1e0b301818ff101f0230181880121f05303018ff171f0130181880]]
	}
	local function globe(kind,size,z)
	 local body=Instance.new("Frame"); body.Parent=system; body.AnchorPoint=Vector2.new(.5,.5)
	 body.Position=UDim2.fromScale(.5,.5); body.Size=UDim2.fromOffset(size,size)
	 body.BackgroundTransparency=1; body.ZIndex=z
	 local runs=globeRuns[kind+1]
	 local function byte(at) return tonumber(runs:sub(at,at+1),16) end
	 for i=1,#runs,14 do
	  local x,y,w=byte(i),byte(i+2),byte(i+4)
	  local pixel=Instance.new("Frame"); pixel.Parent=body; pixel.BorderSizePixel=0
	  pixel.Position=UDim2.fromScale(x/40,y/40)
	  pixel.Size=UDim2.new(w/40,.25,1/40,.25)
	  pixel.BackgroundColor3=Color3.fromRGB(byte(i+6),byte(i+8),byte(i+10))
	  pixel.BackgroundTransparency=1-byte(i+12)/255
	 end
	 return body
	end
	local sun=globe(0,orbitPlan.sun,1)
	local moons={
	 {body=globe(1,orbitPlan[1].size,2),rx=orbitPlan[1].rx,ry=orbitPlan[1].ry,phase=orbitPlan[1].phase,rate=orbitPlan[1].rate},
	 {body=globe(2,orbitPlan[2].size,2),rx=orbitPlan[2].rx,ry=orbitPlan[2].ry,phase=orbitPlan[2].phase,rate=orbitPlan[2].rate}
	}
	local angle=Instance.new("NumberValue"); angle.Name="OrbitAngle"; angle.Parent=system
	local tilt=math.rad(-18)
	local function positionMoons()
	 for _,moon in ipairs(moons) do
	  local t=angle.Value*moon.rate+moon.phase
	  local x,y=math.cos(t)*moon.rx,math.sin(t)*moon.ry
	  local dx=x*math.cos(tilt)-y*math.sin(tilt)
	  local dy=x*math.sin(tilt)+y*math.cos(tilt)
	  moon.body.Position=UDim2.new(.5,dx,.5,dy)
	 end
	end
	connect(angle:GetPropertyChangedSignal("Value"),positionMoons)
	positionMoons()
	-- Clicking a planet fires a tiny meteor at the clicked spot. Effects are children of the
-- globe, so they follow its orbit and are destroyed with the GUI.
local function impactPart(body,size,color,position)
 local part=roundBody(body,size,color,6)
 part.Position=position
 return part
end
local function explode(body,hit)
 local flash=impactPart(body,4,Color3.fromRGB(255,244,214),hit)
 Tween:Create(flash,TweenInfo.new(.25,Enum.EasingStyle.Quad),{Size=UDim2.fromOffset(16,16),BackgroundTransparency=1}):Play()
 Debris:AddItem(flash,.3)
 local ring=impactPart(body,4,Color3.new(),hit)
 ring.BackgroundTransparency=1
 local stroke=Instance.new("UIStroke"); stroke.Parent=ring; stroke.Thickness=1
 stroke.Color=Color3.fromRGB(255,170,90)
 Tween:Create(ring,TweenInfo.new(.45,Enum.EasingStyle.Quad),{Size=UDim2.fromOffset(24,24)}):Play()
 Tween:Create(stroke,TweenInfo.new(.45),{Transparency=1}):Play()
 Debris:AddItem(ring,.5)
 for n=1,8 do
  local spark=impactPart(body,n%2==0 and 3 or 2,Color3.fromRGB(255,n%2==0 and 150 or 205,80),hit)
  local a=n*math.pi/4+rng:NextNumber(-.3,.3)
  local reach=rng:NextNumber(7,14)
  Tween:Create(spark,TweenInfo.new(.45,Enum.EasingStyle.Quad),{
   Position=hit+UDim2.fromOffset(math.cos(a)*reach,math.sin(a)*reach),BackgroundTransparency=1}):Play()
  Debris:AddItem(spark,.5)
 end
 local scorch=impactPart(body,6,Color3.fromRGB(40,18,12),hit)
 scorch.BackgroundTransparency=.35; scorch.ZIndex=5
 Tween:Create(scorch,TweenInfo.new(1.4,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{BackgroundTransparency=1}):Play()
 Debris:AddItem(scorch,1.5)
end
local function strike(body,hit)
 local a=math.rad(rng:NextNumber(-160,-20))
 local from=hit+UDim2.fromOffset(math.cos(a)*48,math.sin(a)*48)
 local rock=impactPart(body,4,Color3.fromRGB(255,232,190),from)
 local tail=Instance.new("Frame"); tail.Parent=rock; tail.BorderSizePixel=0
 tail.AnchorPoint=Vector2.new(.5,.5); tail.Size=UDim2.fromOffset(14,2); tail.ZIndex=6
 tail.Position=UDim2.new(.5,math.cos(a)*7,.5,math.sin(a)*7); tail.Rotation=math.deg(a)
 tail.BackgroundColor3=Color3.fromRGB(255,160,90)
 local fade=Instance.new("UIGradient"); fade.Parent=tail; fade.Transparency=NumberSequence.new(0,1)
 local flight=Tween:Create(rock,TweenInfo.new(.28,Enum.EasingStyle.Quad,Enum.EasingDirection.In),{Position=hit})
 flight.Completed:Once(function()
  rock:Destroy()
  if body.Parent then explode(body,hit) end
 end)
 flight:Play()
end
local function makeClickable(body)
 local button=Instance.new("TextButton"); button.Name="MeteorTarget"; button.Parent=body
 button.Size=UDim2.fromScale(1,1); button.BackgroundTransparency=1; button.Text=""
 button.AutoButtonColor=false; button.ZIndex=10; rounded(button,100)
 local readyAt=0
 connect(button.Activated,function(input)
  if library.locked or os.clock()<readyAt then return end
  readyAt=os.clock()+.2
  -- Offset from the planet centre as a fraction of its size, so UIScale does not matter.
  local offset=Vector2.zero
  if input and (input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch) then
   local centre=body.AbsolutePosition+body.AbsoluteSize/2
   offset=(Vector2.new(input.Position.X,input.Position.Y)-centre)/body.AbsoluteSize.X
  end
  if offset.Magnitude>.4 then offset=offset.Unit*.4 end
  strike(body,UDim2.fromScale(.5+offset.X,.5+offset.Y))
 end)
end
makeClickable(sun)
for _,moon in ipairs(moons) do makeClickable(moon.body) end
-- Occasional meteors use one transient GUI and no frame loop.
	local meteorGeneration=0
	local activeMeteor,meteorMotion
	local function stopMeteors()
	 meteorGeneration+=1
	 if meteorMotion then meteorMotion:Cancel(); meteorMotion=nil end
	 if activeMeteor then activeMeteor:Destroy(); activeMeteor=nil end
	end
	local function scheduleMeteor(token)
	 local delaySeconds=rng:NextNumber(50,95)
	 task.delay(delaySeconds,function()
	  if token~=meteorGeneration or not stars.Parent or not stars.Visible then return end
	  local duration=rng:NextNumber(7,11)
	  local meteor=Instance.new("CanvasGroup")
	  meteor.Name="PassingMeteor"; meteor.Parent=stars; activeMeteor=meteor
	  meteor.BackgroundTransparency=1; meteor.AnchorPoint=Vector2.new(.5,.5)
	  meteor.Size=UDim2.fromOffset(96,16); meteor.Rotation=-16; meteor.ZIndex=3
	  local y=rng:NextNumber(.10,.48)
	  meteor.Position=UDim2.fromScale(1.08,y); meteor.GroupTransparency=1
	  local tail=Instance.new("Frame"); tail.Parent=meteor; tail.BorderSizePixel=0
	  tail.Position=UDim2.fromOffset(12,7); tail.Size=UDim2.fromOffset(79,2)
	  tail.BackgroundColor3=Color3.fromRGB(211,197,255); rounded(tail,3)
	  local fade=Instance.new("UIGradient"); fade.Parent=tail
	  fade.Transparency=NumberSequence.new({NumberSequenceKeypoint.new(0,0),
	   NumberSequenceKeypoint.new(.25,.45),NumberSequenceKeypoint.new(1,1)})
	  local glow=Instance.new("Frame"); glow.Parent=meteor; glow.BorderSizePixel=0
	  glow.Position=UDim2.fromOffset(5,3); glow.Size=UDim2.fromOffset(10,10)
	  glow.BackgroundColor3=theme.lightcontrast; glow.BackgroundTransparency=.78; rounded(glow,8)
	  local head=Instance.new("Frame"); head.Parent=meteor; head.BorderSizePixel=0
	  head.Position=UDim2.fromOffset(8,6); head.Size=UDim2.fromOffset(4,4)
	  head.BackgroundColor3=Color3.fromRGB(241,232,255); rounded(head,4)
	  Tween:Create(meteor,TweenInfo.new(.9,Enum.EasingStyle.Sine),{GroupTransparency=.12}):Play()
	  meteorMotion=Tween:Create(meteor,TweenInfo.new(duration,Enum.EasingStyle.Linear),{
	   Position=UDim2.fromScale(.23,y+.30)})
	  meteorMotion:Play()
	  task.delay(duration-1.4,function()
	   if meteor.Parent then Tween:Create(meteor,TweenInfo.new(1.3,Enum.EasingStyle.Sine),{GroupTransparency=1}):Play() end
	  end)
	  task.delay(duration+.1,function()
	   if meteor.Parent then meteor:Destroy() end
	   if activeMeteor==meteor then activeMeteor=nil; meteorMotion=nil end
	  end)
	  if token==meteorGeneration then scheduleMeteor(token) end
	 end)
	end
	local function setMeteorEnabled(enabled)
	 stopMeteors()
	 if enabled then scheduleMeteor(meteorGeneration) end
	end
	library.animations=true
	function library:SetStarsEnabled(enabled)
	 for _,t in ipairs(starTweens) do t:Cancel() end
	 table.clear(starTweens)
	 stars.Visible=enabled==true
	 setMeteorEnabled(stars.Visible)
	 if stars.Visible then
	  local function play(obj,seconds,delay,props)
	   local info=TweenInfo.new(seconds,Enum.EasingStyle.Sine,Enum.EasingDirection.InOut,-1,true,delay)
	   local t=Tween:Create(obj,info,props); table.insert(starTweens,t); t:Play()
	  end
	  for _,spec in ipairs(starSpecs) do
	   spec.holder.Position=spec.origin; spec.dot.BackgroundTransparency=spec.dim
	   play(spec.holder,spec.speed,spec.phase,{Position=spec.origin+UDim2.fromOffset(spec.drift.X,spec.drift.Y)})
	   if spec.halo then
	    spec.halo.BackgroundTransparency=.94
	    play(spec.dot,spec.twinkle,spec.phase,{BackgroundTransparency=.92})
	    play(spec.halo,spec.twinkle,spec.phase,{BackgroundTransparency=.985})
	   end
	  end
	  angle.Value=0
	  local orbit=Tween:Create(angle,TweenInfo.new(36,Enum.EasingStyle.Linear,Enum.EasingDirection.In,-1,false),{Value=math.pi*2})
	  table.insert(starTweens,orbit); orbit:Play()
	 end
	end
	function library:SetAnimationsEnabled(enabled) library.animations=enabled==true end
	library._stopEffects=function()
	 stopMeteors()
	 for _,t in ipairs(starTweens) do t:Cancel() end
	 table.clear(starTweens)
	end
	library:SetStarsEnabled(true)
	local function effect(obj,burst,at)
	 if not library.animations or not obj.Parent then return end
	 local scale=Main:FindFirstChildWhichIsA("UIScale")
	 local factor=scale and scale.Scale or 1
	 local isTab=obj.Parent==TabHolder
	 local center=isTab and (obj.AbsolutePosition+Vector2.new(19*factor,obj.AbsoluteSize.Y/2)) or (at or (obj.AbsolutePosition+obj.AbsoluteSize/2))
	 local pos=(center-Main.AbsolutePosition)/factor
	 if isTab then
	  local flash=Instance.new("Frame"); flash.Parent=Main; flash.Name="TabFlash"
	  flash.BorderSizePixel=0; flash.BackgroundColor3=theme.lightcontrast
	  flash.BackgroundTransparency=.78; flash.ZIndex=40
	  local at=(obj.AbsolutePosition-Main.AbsolutePosition)/factor
	  flash.Position=UDim2.fromOffset(at.X,at.Y)
	  flash.Size=UDim2.fromOffset(obj.AbsoluteSize.X/factor,obj.AbsoluteSize.Y/factor)
	  rounded(flash,8)
	  Tween:Create(flash,TweenInfo.new(.32,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{BackgroundTransparency=1}):Play()
	  Debris:AddItem(flash,.35)
	 end
	 local ring=Instance.new("Frame"); ring.Name="ClickRipple"; ring.Parent=Main
	 ring.AnchorPoint=Vector2.new(.5,.5); ring.Position=UDim2.fromOffset(pos.X,pos.Y)
	 ring.Size=UDim2.fromOffset(5,5); ring.BackgroundTransparency=1; ring.ZIndex=50
	 rounded(ring,30)
	 local edge=Instance.new("UIStroke"); edge.Color=theme.lightcontrast; edge.Transparency=.3; edge.Thickness=1; edge.Parent=ring
	 Tween:Create(ring,TweenInfo.new(.22,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{Size=UDim2.fromOffset(28,28)}):Play()
	 Tween:Create(edge,TweenInfo.new(.22),{Transparency=1}):Play()
	 Debris:AddItem(ring,.26)
	 if burst then
	  for n=1,4 do
	   local a=n*math.pi/2+.4
	   local dot=Instance.new("Frame"); dot.Parent=Main; dot.ZIndex=51; dot.BorderSizePixel=0
	   dot.AnchorPoint=Vector2.new(.5,.5); dot.Position=UDim2.fromOffset(pos.X,pos.Y)
	   dot.Size=UDim2.fromOffset(3,3); dot.BackgroundColor3=theme.lightcontrast; rounded(dot,3)
	   Tween:Create(dot,TweenInfo.new(.24,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),{
	    Position=UDim2.fromOffset(pos.X+math.cos(a)*17,pos.Y+math.sin(a)*12),BackgroundTransparency=1}):Play()
	   Debris:AddItem(dot,.27)
	  end
	 end
	end
	local hooked=setmetatable({},{__mode="k"})
	local function hook(obj)
	 if hooked[obj] or not obj.Parent then return end
	 if obj:IsA("TextButton") or obj:IsA("ImageButton") then
	  hooked[obj]=true
	  if obj.Parent==TabHolder then
	   obj.Activated:Connect(function() effect(obj,true) end)
	  else
	   obj.InputBegan:Connect(function(input)
	    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
	     effect(obj,obj.Name=="Toggle",Vector2.new(input.Position.X,input.Position.Y))
	    end
	   end)
	  end
	 end
	end
	for _,obj in ipairs(Main:GetDescendants()) do hook(obj) end
	connect(Main.DescendantAdded,function(obj) task.defer(function() if obj.Parent then hook(obj) end end) end)

	-- Appearance controls in the existing profile settings popup.
	local function setting(text,y,fn)
	 local b=Instance.new("TextButton"); b.Parent=popup; b.Position=UDim2.fromOffset(10,y)
	 b.Size=UDim2.fromOffset(200,28); b.BackgroundColor3=theme.accentsecondary
	 b.TextColor3=theme.textcolor; b.TextSize=12; b.Font=Enum.Font.GothamMedium
	 b.Text=text; b.ZIndex=21; rounded(b,8)
	 b.Activated:Connect(function() b.Text=fn() end)
	 return b
	end
	local starsOn=true
	setting("Star background: On",82,function()
	 starsOn=not starsOn; library:SetStarsEnabled(starsOn)
	 return "Star background: "..(starsOn and "On" or "Off")
	end)
	setting("Click effects: On",118,function()
	 library:SetAnimationsEnabled(not library.animations)
	 return "Click effects: "..(library.animations and "On" or "Off")
	end)

return tab
end


return library

end
__modules["ManituSettings"] = function()
-- Settings tab content, accent theming and the EMQ billboard for the MANITU hub.
local Settings = {}

local DEFAULT_ACCENT = Color3.fromRGB(165, 139, 255) -- the library's `lightcontrast`
local ACCENT_BASES = { Color3.fromRGB(28, 29, 37), Color3.fromRGB(43, 43, 56), Color3.fromRGB(22, 23, 29), Color3.fromRGB(15, 16, 20) }
local ACCENT_PROPERTIES = {
	GuiObject = { "BackgroundColor3" }, TextLabel = { "TextColor3" }, TextButton = { "TextColor3" },
	TextBox = { "TextColor3", "PlaceholderColor3" }, ImageLabel = { "ImageColor3" }, ImageButton = { "ImageColor3" },
	ScrollingFrame = { "ScrollBarImageColor3" }, UIStroke = { "Color" },
}

local function close(a, b)
	local limit = 1.6 / 255
	return math.abs(a.R - b.R) <= limit and math.abs(a.G - b.G) <= limit and math.abs(a.B - b.B) <= limit
end

-- Is this colour the default accent, or a blend of a dark surface and the accent? Returns base, amount.
local function classify(color)
	if close(color, DEFAULT_ACCENT) then return ACCENT_BASES[1], 1 end
	for _, base in ipairs(ACCENT_BASES) do
		local dr, dg, db = DEFAULT_ACCENT.R - base.R, DEFAULT_ACCENT.G - base.G, DEFAULT_ACCENT.B - base.B
		local t = ((color.R - base.R) * dr + (color.G - base.G) * dg + (color.B - base.B) * db) / (dr * dr + dg * dg + db * db)
		if t >= 0.1 and t < 1 and close(color, base:Lerp(DEFAULT_ACCENT, t)) then return base, t end
	end
	return nil
end

function Settings.Attach(library, settingsTab)
	local Players = game:GetService("Players")
	local UIS = game:GetService("UserInputService")
	local TweenService = game:GetService("TweenService")
	local HttpService = game:GetService("HttpService")

	local player = Players.LocalPlayer
	local gui = player:WaitForChild("PlayerGui"):WaitForChild("MANITU")
	local holder = gui.Main.Holder
	local task = library.task

	local guiDestroyed = false
	local ACCENT = DEFAULT_ACCENT
	local THEMES = { Manitu = { accent = DEFAULT_ACCENT }, Custom = { accent = DEFAULT_ACCENT } }
	local currentThemeName = "Manitu"
	local listeners, cleanups = {}, {}

	local Session = {}
	function Session.track(connection) return connection end
	local function connect(signal, fn) return library:Connect(signal, fn) end
	Session.track = function(connection) table.insert(cleanups, function() connection:Disconnect() end); return connection end
	function Session.onShutdown(fn) table.insert(cleanups, fn) end
	Session.spawn = task.spawn

	local function accentNow() return THEMES[currentThemeName].accent end
	local function onThemeChange(fn) table.insert(listeners, fn) end
	local function notify(title, message) library:Notify(title, message) end

	---------------------------------------------------------------- accent engine
	local tracked = setmetatable({}, { __mode = "k" })
	local function recolour(instance, property, entry)
		entry.written = entry.base:Lerp(accentNow(), entry.amount)
		instance[property] = entry.written
	end
	local function inspect(instance, property)
		local value = instance[property]
		local entries = tracked[instance]
		local entry = entries[property]
		if entry and close(value, entry.written) then return end
		local base, amount = classify(value)
		if not base and close(value, accentNow()) and currentThemeName ~= "Manitu" then base, amount = ACCENT_BASES[1], 1 end
		if base then
			entry = { base = base, amount = amount, written = value }
			entries[property] = entry
			recolour(instance, property, entry)
		else
			entries[property] = nil
		end
	end
	-- For scripts that re-assert a purple-based colour: true if the current value is that colour, rethemed.
	library.IsThemed = function(instance, property, source)
		local entry = tracked[instance] and tracked[instance][property]
		return entry ~= nil and close(instance[property], entry.written) and close(entry.base:Lerp(DEFAULT_ACCENT, entry.amount), source)
			 or false
	end

	local function watch(instance)
		if tracked[instance] or instance:GetAttribute("NoAccent") then return end
		for class, properties in pairs(ACCENT_PROPERTIES) do
			if instance:IsA(class) then
				tracked[instance] = tracked[instance] or {}
				for _, property in ipairs(properties) do
					inspect(instance, property)
					connect(instance:GetPropertyChangedSignal(property), function() inspect(instance, property) end)
				end
			end
		end
	end

	local function applyTheme(name)
		currentThemeName = name
		for instance, entries in pairs(tracked) do
			for property, entry in pairs(entries) do recolour(instance, property, entry) end
		end
		for _, fn in ipairs(listeners) do fn(THEMES[name]) end
	end

	---------------------------------------------------------------- UI helpers
	local CARD, INSET = Color3.fromRGB(22, 23, 29), Color3.fromRGB(15, 16, 20)
	local BUTTON, EDGE = Color3.fromRGB(43, 43, 56), Color3.fromRGB(47, 48, 61)
	local TEXT, MUTED = Color3.fromRGB(234, 233, 242), Color3.fromRGB(150, 150, 166)
	local WHITE = Color3.new(1, 1, 1)

	local function make(class, props, parent)
		local inst = Instance.new(class)
		if inst:IsA("GuiObject") then inst.BorderSizePixel = 0 end
		for key, value in pairs(props) do inst[key] = value end
		inst.Parent = parent
		return inst
	end
	local function corner(parent, radius) make("UICorner", { CornerRadius = UDim.new(0, radius) }, parent) end
	local function stroke(parent, color, transparency, thickness)
		return make("UIStroke", { Color = color or EDGE, Transparency = transparency or 0, Thickness = thickness or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
	end
	local function label(parent, text, x, y, w, h, size, color, font)
		return make("TextLabel", { BackgroundTransparency = 1, Text = text, Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), TextSize = size, TextColor3 = color or TEXT, Font = font or Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left, TextTruncate = Enum.TextTruncate.AtEnd }, parent)
	end
	-- Same containers as the other tabs: a library section holding 216 px cards.
	local order = {}
	local function newSection(title)
		settingsTab:CreateSection(title)
		for _, frame in ipairs(holder:GetChildren()) do
			local heading = frame.Name == "SectionSettings" and frame:FindFirstChildOfClass("TextLabel")
			if heading and heading.Text == "  " .. title then return frame end
		end
		error("section not found: " .. title)
	end
	local function card(section, height, name)
		order[section] = (order[section] or 0) + 1
		local f = make("Frame", { Name = name or "Card", Size = UDim2.fromOffset(216, height), BackgroundColor3 = Color3.fromRGB(28, 29, 37), LayoutOrder = order[section] }, section)
		corner(f, 10)
		stroke(f)
		return f
	end
	local function tween(inst, props, seconds)
		if library.animations == false then
			for key, value in pairs(props) do inst[key] = value end
			return
		end
		TweenService:Create(inst, TweenInfo.new(seconds or 0.15, Enum.EasingStyle.Quad), props):Play()
	end
	local function hover(button, grow)
		local scale = make("UIScale", {}, button)
		button.MouseEnter:Connect(function() tween(scale, { Scale = grow or 1.03 }) end)
		button.MouseLeave:Connect(function() tween(scale, { Scale = 1 }) end)
		button.MouseButton1Down:Connect(function() tween(scale, { Scale = 0.96 }, 0.06) end)
		button.MouseButton1Up:Connect(function() tween(scale, { Scale = grow or 1.03 }) end)
	end

	---------------------------------------------------------------- overview
	local overview = newSection("Overview")
	local grid = card(overview, 120, "Grid")
	grid.BackgroundTransparency = 1
	grid:FindFirstChildOfClass("UIStroke"):Destroy()
	local function statCard(index, title, value)
		local column, row = (index - 1) % 2, (index - 1) // 2
		local tile = make("Frame", { Position = UDim2.fromOffset(column * 112, row * 64), Size = UDim2.fromOffset(104, 56), BackgroundColor3 = Color3.fromRGB(28, 29, 37) }, grid)
		corner(tile, 10)
		stroke(tile)
		label(tile, title, 12, 8, 84, 14, 11, MUTED)
		return label(tile, value, 12, 28, 86, 18, 14, TEXT, Enum.Font.GothamBold)
	end

	local currentHotkey, listening = Enum.KeyCode.RightShift, false
	local executorName = "Unknown"
	local detect = identifyexecutor or getexecutorname
	if detect then
		local ok, name = pcall(detect)
		if ok and name then executorName = tostring(name) end
	end

	local themeValue = statCard(1, "Theme", currentThemeName)
	local hotkeyValue = statCard(2, "Hotkey", currentHotkey.Name)
	statCard(3, "Executor", executorName)
	local mobileValue = statCard(4, "Mobile", "")
	local function updateMobile() mobileValue.Text = UIS.PreferredInput == Enum.PreferredInput.Touch and "Yes" or "No" end
	updateMobile()
	connect(UIS:GetPropertyChangedSignal("PreferredInput"), updateMobile)
	onThemeChange(function() themeValue.Text = currentThemeName end)

	---------------------------------------------------------------- hotkey
	local hotkeyCard = card(newSection("Toggle Hotkey"), 98, "HotkeyCard")
	local tile = make("Frame", { Position = UDim2.fromOffset(12, 11), Size = UDim2.fromOffset(26, 26), BackgroundColor3 = Color3.fromRGB(28, 29, 37):Lerp(DEFAULT_ACCENT, 0.2) }, hotkeyCard)
	corner(tile, 8)
	label(tile, "⌨", 0, 0, 26, 26, 15, DEFAULT_ACCENT).TextXAlignment = Enum.TextXAlignment.Center
	label(hotkeyCard, "Toggle Hotkey", 48, 10, 160, 16, 13, TEXT, Enum.Font.GothamMedium)
	label(hotkeyCard, "Show or hide the hub", 48, 28, 160, 14, 11, MUTED)
	local keyButton = make("TextButton", { Name = "KeyButton", Position = UDim2.fromOffset(12, 54), Size = UDim2.fromOffset(192, 32), BackgroundColor3 = BUTTON, AutoButtonColor = false, Font = Enum.Font.GothamBold, TextSize = 12, TextColor3 = DEFAULT_ACCENT, Text = currentHotkey.Name }, hotkeyCard)
	corner(keyButton, 8)
	local keyStroke = stroke(keyButton, DEFAULT_ACCENT, 0.45)
	hover(keyButton)
	local pulse = TweenService:Create(keyStroke, TweenInfo.new(0.5, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { Thickness = 3, Transparency = 0 })

	keyButton.Activated:Connect(function()
		if listening then return end
		listening = true
		keyButton.Text = "Press a key..."
		pulse:Play()
	end)
	connect(UIS.InputBegan, function(input, processed)
		if input.UserInputType ~= Enum.UserInputType.Keyboard or input.KeyCode == Enum.KeyCode.Unknown then return end
		if processed or UIS:GetFocusedTextBox() then return end
		if listening then
			listening = false
			currentHotkey = input.KeyCode
			pulse:Cancel()
			keyStroke.Thickness, keyStroke.Transparency = 1, 0.45
			keyButton.Text, hotkeyValue.Text = currentHotkey.Name, currentHotkey.Name
			notify("Settings", "Hotkey set to " .. currentHotkey.Name)
		elseif input.KeyCode == currentHotkey then
			library:HideUi()
		end
	end)

	---------------------------------------------------------------- theme selector
	local themeSection = newSection("Theme Selector")

	local function fixed(class, props, parent)
		local inst = Instance.new(class)
		inst:SetAttribute("NoAccent", true) -- shows a literal colour, so the accent engine must leave it alone
		if inst:IsA("GuiObject") then inst.BorderSizePixel = 0 end
		for key, value in pairs(props) do inst[key] = value end
		inst.Parent = parent
		return inst
	end

	local presetHolder = card(themeSection, 103, "Presets")
	presetHolder.BackgroundTransparency = 1
	presetHolder:FindFirstChildOfClass("UIStroke"):Destroy()
	make("UIGridLayout", { CellSize = UDim2.fromOffset(22, 22), CellPadding = UDim2.fromOffset(5, 5), HorizontalAlignment = Enum.HorizontalAlignment.Center, SortOrder = Enum.SortOrder.LayoutOrder }, presetHolder)
	local mixer = card(themeSection, 112, "Mixer")
	mixer.BackgroundTransparency = 1
	mixer:FindFirstChildOfClass("UIStroke"):Destroy()
	local picker = fixed("ImageLabel", { Name = "Picker", Position = UDim2.fromOffset(1, 1), Size = UDim2.fromOffset(188, 110), Image = "rbxassetid://4155801252", Active = true }, mixer)
	corner(picker, 8)
	stroke(picker)
	local pickerCursor = fixed("Frame", { Size = UDim2.fromOffset(12, 12), AnchorPoint = Vector2.new(0.5, 0.5), BackgroundTransparency = 1, ZIndex = 3 }, picker)
	corner(pickerCursor, 12)
	fixed("UIStroke", { Color = WHITE, Thickness = 2 }, pickerCursor)
	local hueBar = fixed("Frame", { Name = "Hue", Position = UDim2.fromOffset(197, 1), Size = UDim2.fromOffset(18, 110), BackgroundColor3 = WHITE, Active = true }, mixer)
	corner(hueBar, 6)
	local hueKeys = {}
	for i = 0, 6 do hueKeys[i + 1] = ColorSequenceKeypoint.new(i / 6, Color3.fromHSV((i % 6) / 6, 1, 1)) end
	make("UIGradient", { Color = ColorSequence.new(hueKeys), Rotation = 90 }, hueBar)
	local hueCursor = fixed("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Size = UDim2.new(1, 6, 0, 5), BackgroundColor3 = WHITE }, hueBar)
	corner(hueCursor, 3)

	local previewCard = card(themeSection, 64, "Preview")
	local preview = fixed("Frame", { Position = UDim2.fromOffset(10, 10), Size = UDim2.fromOffset(44, 44), BackgroundColor3 = DEFAULT_ACCENT }, previewCard)
	corner(preview, 8)
	local nameLabel = label(previewCard, "", 66, 8, 140, 16, 13, TEXT, Enum.Font.GothamBold)
	local hexLabel = label(previewCard, "", 66, 26, 140, 14, 12, TEXT, Enum.Font.Code)
	local rgbLabel = label(previewCard, "", 66, 43, 144, 14, 11, MUTED, Enum.Font.Code)

	local hue, sat, val = DEFAULT_ACCENT:ToHSV()
	local swatches = {}
	local function showColor()
		local col = accentNow()
		preview.BackgroundColor3 = col
		picker.BackgroundColor3 = Color3.fromHSV(hue, 1, 1)
		pickerCursor.Position = UDim2.fromScale(sat, 1 - val)
		hueCursor.Position = UDim2.fromScale(0.5, hue)
		local r, g, b = math.round(col.R * 255), math.round(col.G * 255), math.round(col.B * 255)
		nameLabel.Text = currentThemeName
		hexLabel.Text = string.format("#%02X%02X%02X", r, g, b)
		rgbLabel.Text = string.format("R %d  G %d  B %d", r, g, b)
		for _, swatch in ipairs(swatches) do
			local selected = close(swatch.color, col)
			swatch.ring.Color = selected and WHITE or EDGE
			swatch.ring.Thickness = selected and 2 or 1
			swatch.mark.Visible = selected
		end
	end
	local function setCustom(col)
		THEMES.Custom.accent = col
		applyTheme(close(col, DEFAULT_ACCENT) and "Manitu" or "Custom")
		showColor()
	end
	local function setColor(col)
		hue, sat, val = col:ToHSV()
		setCustom(col)
	end

	local presets = {
		{165,139,255},
		{255,0,0}, {255,128,0}, {255,255,0}, {128,255,0}, {0,255,0}, {0,255,128}, {0,255,255}, {0,128,255}, {0,0,255},
		{128,0,255}, {255,0,255}, {255,0,128}, {255,255,255}, {220,220,220}, {180,180,180}, {140,140,140}, {100,100,100},
		{60,60,60}, {30,30,30}, {0,0,0}, {255,170,200}, {0,220,255}, {80,230,120}, {255,160,60}, {180,100,255}, {255,80,80},
	}
	for index, rgb in ipairs(presets) do
		local color = Color3.fromRGB(rgb[1], rgb[2], rgb[3])
		local button = fixed("TextButton", { Name = "Swatch" .. index, LayoutOrder = index, Text = "", AutoButtonColor = false, BackgroundColor3 = color }, presetHolder)
		corner(button, 6)
		local ring = fixed("UIStroke", { Color = EDGE, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, button)
		local mark = fixed("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = UDim2.fromOffset(7, 7), BackgroundColor3 = WHITE, Visible = false }, button)
		corner(mark, 7)
		fixed("UIStroke", { Color = Color3.new(0, 0, 0), Transparency = 0.4 }, mark)
		hover(button, 1.15)
		table.insert(swatches, { color = color, ring = ring, mark = mark })
		button.Activated:Connect(function()
			setColor(color)
			notify("Theme Selector", "Theme changed")
		end)
	end

	local dragging
	local function isPress(input)
		return input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch
	end
	local function dragTo(position)
		if dragging == picker then
			sat = math.clamp((position.X - picker.AbsolutePosition.X) / math.max(picker.AbsoluteSize.X, 1), 0, 1)
			val = 1 - math.clamp((position.Y - picker.AbsolutePosition.Y) / math.max(picker.AbsoluteSize.Y, 1), 0, 1)
		else
			hue = math.clamp((position.Y - hueBar.AbsolutePosition.Y) / math.max(hueBar.AbsoluteSize.Y, 1), 0, 1)
		end
		setCustom(Color3.fromHSV(hue, sat, val))
	end
	for _, area in ipairs({ picker, hueBar }) do
		area.InputBegan:Connect(function(input)
			if not isPress(input) then return end
			dragging = area
			holder.ScrollingEnabled = false
			dragTo(input.Position)
		end)
	end
	connect(UIS.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			dragTo(input.Position)
		end
	end)
	connect(UIS.InputEnded, function(input)
		if dragging and isPress(input) then
			dragging = nil
			holder.ScrollingEnabled = true
		end
	end)

	---------------------------------------------------------------- save / load
	local THEME_FOLDER = "MyHubThemes"
	local THEME_FILE = THEME_FOLDER .. "/theme.json"
	local function saveTheme()
		if not writefile then return false end
		return (pcall(function()
			if makefolder and isfolder and not isfolder(THEME_FOLDER) then makefolder(THEME_FOLDER) end
			local col = accentNow()
			writefile(THEME_FILE, HttpService:JSONEncode({ R = math.round(col.R * 255), G = math.round(col.G * 255), B = math.round(col.B * 255) }))
		end))
	end
	local function loadTheme()
		if not (readfile and isfile) then return false end
		local ok, col = pcall(function()
			if not isfile(THEME_FILE) then return nil end
			local data = HttpService:JSONDecode(readfile(THEME_FILE))
			local function channel(v) assert(type(v) == "number" and v >= 0 and v <= 255); return v end
			return Color3.fromRGB(channel(data.R), channel(data.G), channel(data.B))
		end)
		if not (ok and col) then return false end
		setColor(col)
		return true
	end
	local function actionButton(name, text, fill)
		order[themeSection] += 1
		local button = make("TextButton", { Name = name, LayoutOrder = order[themeSection], Size = UDim2.fromOffset(216, 34), Text = text, Font = Enum.Font.GothamMedium, TextSize = 13, TextColor3 = TEXT, BackgroundColor3 = fill, AutoButtonColor = false }, themeSection)
		corner(button, 8)
		hover(button)
		return button
	end
	local saveButton = actionButton("SaveButton", "💾  Save", DEFAULT_ACCENT)
	local loadButton = actionButton("LoadButton", "📂  Load", Color3.fromRGB(28, 29, 37))
	stroke(loadButton)
	onThemeChange(function(theme)
		local a = theme.accent
		saveButton.TextColor3 = a.R * 0.3 + a.G * 0.59 + a.B * 0.11 > 0.6 and INSET or WHITE
	end)
	saveButton.Activated:Connect(function()
		notify("Theme Selector", saveTheme() and "Theme saved" or "Saving is not available here")
	end)
	loadButton.Activated:Connect(function()
		notify("Theme Selector", loadTheme() and "Theme loaded" or "No saved theme found")
	end)

	---------------------------------------------------------------- start
	for _, instance in ipairs(gui:GetDescendants()) do watch(instance) end
	connect(gui.DescendantAdded, function(instance) task.defer(watch, instance) end)
	showColor()
	applyTheme(currentThemeName)

	library:OnShutdown(function()
		if guiDestroyed then return end
		guiDestroyed = true
		pulse:Cancel()
		library.IsThemed = nil
		for i = #cleanups, 1, -1 do pcall(cleanups[i]) end
		table.clear(cleanups)
		table.clear(listeners)
	end)

	if loadTheme() then notify("Theme Selector", "Loaded saved theme") end

	----------------------------------------------------------------
-- EMQ STASH BILLBOARD v4
Session.spawn(function()
	task.wait(2)
	if guiDestroyed then return end

	local TweenService = game:GetService("TweenService")
	local POS = Vector3.new(40.067, 52, 54.0)
	local signCF = CFrame.new(POS) * CFrame.Angles(0, math.rad(-105), 0)
	local W, H = 42, 20

	local old = workspace:FindFirstChild("EMQ_Billboard")
	if old then old:Destroy() end
	local model = Instance.new("Folder")
	model.Name = "EMQ_Billboard"
	model.Parent = workspace

	local painters, loops = {}, {}
	local function accentNow()
		local theme = THEMES[currentThemeName]
		return theme and theme.accent or ACCENT
	end
	local function paint(fn)
		table.insert(painters, fn)
		fn(accentNow())
	end
	onThemeChange(function(t)
		if guiDestroyed or not model.Parent then return end
		for _, fn in ipairs(painters) do fn(t.accent) end
	end)
	local function breathe(inst, props, seconds)
		local tw = TweenService:Create(inst, TweenInfo.new(seconds, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), props)
		table.insert(loops, tw)
		tw:Play()
	end
	local function cleanup()
		for _, tw in ipairs(loops) do tw:Cancel() end
		table.clear(loops)
		table.clear(painters)
		model:Destroy()
	end
	Session.onShutdown(cleanup)
	Session.track(gui.AncestryChanged:Connect(function()
		if not gui.Parent then cleanup() end
	end))

	local function part(size, offset, color, material, transparency)
		local p = Instance.new("Part")
		p.Size = size
		p.CFrame = signCF * offset
		p.Color = color
		p.Material = material or Enum.Material.Metal
		p.Transparency = transparency or 0
		p.Anchored, p.CanCollide, p.CanQuery, p.CanTouch, p.CastShadow = true, false, false, false, false
		p.Parent = model
		return p
	end
	local function neon(size, offset, transparency)
		local p = part(size, offset, accentNow(), Enum.Material.Neon, transparency)
		paint(function(a) p.Color = a end)
		return p
	end

	-- The sign faces the part's Front (-Z); structure goes toward +Z.
	local dark, steel, gunmetal = Color3.fromRGB(12, 12, 15), Color3.fromRGB(34, 33, 40), Color3.fromRGB(20, 19, 25)
	local displayPart = part(Vector3.new(W, H, 0.3), CFrame.new(), Color3.fromRGB(4, 0, 12), Enum.Material.SmoothPlastic)
	part(Vector3.new(W - 1, H - 1, 2.5), CFrame.new(0, 0, 1.8), gunmetal)
	for _, s in ipairs({ -1, 1 }) do
		-- outer frame, raised inner lip, neon strip and soft halo
		part(Vector3.new(W + 3.2, 1.6, 3), CFrame.new(0, s * (H / 2 + 0.8), 1.4), dark)
		part(Vector3.new(1.6, H, 3), CFrame.new(s * (W / 2 + 0.8), 0, 1.4), dark)
		part(Vector3.new(W + 0.8, 0.4, 0.8), CFrame.new(0, s * (H / 2 + 0.2), 0), steel)
		part(Vector3.new(0.4, H, 0.8), CFrame.new(s * (W / 2 + 0.2), 0, 0), steel)
		breathe(neon(Vector3.new(W - 1, 0.16, 0.16), CFrame.new(0, s * (H / 2 + 0.8), -0.18)), { Transparency = 0.45 }, 2.4)
		breathe(neon(Vector3.new(0.16, H - 1, 0.16), CFrame.new(s * (W / 2 + 0.8), 0, -0.18)), { Transparency = 0.45 }, 2.4)
		for _, t in ipairs({ -1, 1 }) do
			part(Vector3.new(2.6, 2.6, 0.7), CFrame.new(s * (W / 2 + 0.8), t * (H / 2 + 0.8), -0.3), steel)
			neon(Vector3.new(0.8, 0.8, 0.2), CFrame.new(s * (W / 2 + 0.8), t * (H / 2 + 0.8), -0.7) * CFrame.Angles(0, 0, math.pi / 4))
		end
	end
	neon(Vector3.new(W + 4, H + 4, 0.1), CFrame.new(0, 0, 3), 0.75)
	part(Vector3.new(W - 1, 1.4, 2.5), CFrame.new(0, 0, 3.6), steel)
	for _, sx in ipairs({ -W / 2 + 4, 0, W / 2 - 4 }) do
		part(Vector3.new(2, 8, 2), CFrame.new(sx, -H / 2 - 5, 1.5), gunmetal)
		part(Vector3.new(2.6, 0.5, 2.6), CFrame.new(sx, -H / 2 - 2, 1.5), steel)
		part(Vector3.new(5, 0.6, 4.5), CFrame.new(sx, -H / 2 - 9.4, 1.5), dark)
	end

	-- SURFACE GUI: laid out on a 420x200 design canvas and scaled x4, because TextSize is capped at 100.
	local sg = Instance.new("SurfaceGui")
	sg.Face = Enum.NormalId.Front
	sg.SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud
	sg.PixelsPerStud = 40
	sg.LightInfluence = 0
	sg.MaxDistance = 500
	sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
	sg.Adornee = displayPart
	sg.Parent = displayPart

	local function ui(class, props, parent)
		local inst = Instance.new(class)
		if inst:IsA("GuiObject") then inst.BorderSizePixel = 0 end
		for key, value in pairs(props) do inst[key] = value end
		inst.Parent = parent
		return inst
	end
	local function round(parent, radius) ui("UICorner", { CornerRadius = radius or UDim.new(1, 0) }, parent) end
	local function box(parent, x, y, w, h, color, transparency, z)
		return ui("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundColor3 = color or Color3.new(1, 1, 1), BackgroundTransparency = transparency or 0, ZIndex = z or 2 }, parent)
	end
	local function accentBox(parent, x, y, w, h, transparency, z)
		local f = box(parent, x, y, w, h, nil, transparency, z)
		paint(function(a) f.BackgroundColor3 = a end)
		return f
	end
	local function text(parent, str, x, y, w, h, size, font, color, z)
		return ui("TextLabel", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Text = str, TextSize = size, Font = font, TextColor3 = color or Color3.new(1, 1, 1), ZIndex = z or 4 }, parent)
	end
	local function outline(parent, thickness, transparency)
		local s = ui("UIStroke", { Thickness = thickness, Transparency = transparency or 0, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, parent)
		paint(function(a) s.Color = a end)
		return s
	end

	local canvas = ui("Frame", { Size = UDim2.fromOffset(420, 200), BackgroundColor3 = Color3.new(1, 1, 1), ClipsDescendants = true }, sg)
	ui("UIScale", { Scale = 4 }, canvas)
	local bg = ui("UIGradient", { Rotation = 90 }, canvas)
	paint(function(a)
		local black = Color3.fromRGB(3, 2, 8)
		bg.Color = ColorSequence.new({
			ColorSequenceKeypoint.new(0, black),
			ColorSequenceKeypoint.new(0.5, black:Lerp(a, 0.13)),
			ColorSequenceKeypoint.new(1, black),
		})
	end)
	-- central glow: stacked soft ellipses
	for i = 1, 5 do
		local g = accentBox(canvas, 210, 80, 370 - i * 48, 140 - i * 18, 0.975, 1)
		round(g)
	end

	-- inner border and corner brackets
	local inner = box(canvas, 210, 100, 408, 188, nil, 1)
	round(inner, UDim.new(0, 6))
	breathe(outline(inner, 1, 0.55), { Transparency = 0.82 }, 2.4)
	for _, sx in ipairs({ -1, 1 }) do
		for _, sy in ipairs({ -1, 1 }) do
			accentBox(canvas, 210 + sx * 192, 100 + sy * 92, 24, 2)
			accentBox(canvas, 210 + sx * 203, 100 + sy * 81, 2, 24)
		end
	end

	-- LT2 EXCLUSIVE badge
	local badge = box(canvas, 210, 19, 164, 20, Color3.fromRGB(14, 9, 26), 0, 3)
	round(badge)
	outline(badge, 1.2, 0.1)
	text(badge, "LT2  EXCLUSIVE", 82, 10, 130, 18, 11, Enum.Font.GothamBlack)
	for _, x in ipairs({ 12, 152 }) do accentBox(badge, x, 10, 5, 5, 0, 4).Rotation = 45 end
	for _, s in ipairs({ -1, 1 }) do accentBox(canvas, 210 + s * 128, 19, 66, 1, 0.35) end

	-- LOGO: cloned from the hub sidebar so both always show the same emblem.
	-- 84 px keeps each of its 56 rows on whole pixels at the canvas scale of 4.
	local source = gui.Main.Side:FindFirstChild("Logo")
	if source then
		local logo = source:Clone()
		logo.AnchorPoint = Vector2.new(0.5, 0.5)
		logo.Position = UDim2.fromOffset(210, 76)
		logo.Size = UDim2.fromOffset(84, 84)
		logo.ZIndex = 4
		logo.Parent = canvas
	else
		warn("[MANITU] billboard: sidebar logo not found")
	end

	-- MANITU: drop shadow, breathing glow, then a face in the logo's gradient
	text(canvas, "MANITU", 212, 141, 340, 46, 44, Enum.Font.GothamBlack, Color3.new(0, 0, 0), 2).TextTransparency = 0.25
	local glowText = text(canvas, "MANITU", 210, 139, 340, 46, 44, Enum.Font.GothamBlack, nil, 3)
	local glowStroke = ui("UIStroke", { Thickness = 3, Transparency = 0.6 }, glowText)
	paint(function(a) glowStroke.Color = a; glowText.TextColor3 = a end)
	breathe(glowStroke, { Transparency = 0.85 }, 2.4)
	local face = text(canvas, "MANITU", 210, 139, 340, 46, 44, Enum.Font.GothamBlack, nil, 4)
	ui("UIGradient", { Color = ColorSequence.new({
		ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 151, 15)),
		ColorSequenceKeypoint.new(0.5, Color3.fromRGB(250, 48, 98)),
		ColorSequenceKeypoint.new(1, Color3.fromRGB(155, 35, 244)),
	}) }, face)

	-- STASH
	for _, s in ipairs({ -1, 1 }) do
		accentBox(canvas, 210 + s * 130, 174, 74, 1.5, 0.1)
		accentBox(canvas, 210 + s * 88, 174, 6, 6).Rotation = 45
	end
	local stash = text(canvas, "S  T  A  S  H", 210, 174, 160, 22, 18, Enum.Font.GothamBold)
	paint(function(a) stash.TextColor3 = a:Lerp(Color3.new(1, 1, 1), 0.45) end)

	notify("MANITU", "📃  V1.1")
end)

end

return Settings

end
__modules["ManituInfo"] = function()
-- ManituInfo: reusable Tab Information popup for the MANITU UI library.
-- UI only: it never touches game logic, tabs, sliders or toggles, and the library is not modified.
--
--   local TabInfo = require(script.Parent:WaitForChild("ManituInfo"))
--   local info = TabInfo.Attach(library, require(script.Parent:WaitForChild("ManituInfoData")))
--
-- Call Attach after library:Create(). It adds a small round "i" button to the top-right corner of
-- the window and one floating popup that shows the information for whichever tab is selected.
--
-- Returned handle:
--   info:Open(tabName?)   open the popup (defaults to the current tab); a second call never makes a copy
--   info:Close()          close with the fade-out animation
--   info:Toggle()
--   info:IsOpen()
--   info:Register(tabName, entry)   add or replace one tab's information at any time
--   info:Refresh()        redraw the popup for the current tab
--   info:Destroy()        remove everything (also happens automatically when the MANITU gui is destroyed)
--
-- Options (third argument of Attach):
--   closeOnOutsideClick = true   clicking outside the popup closes it

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

-- Same palette as the MANITU library's local `theme` table (the library does not export it).
local THEME = {
	secondary = Color3.fromRGB(22, 23, 29),
	accent = Color3.fromRGB(28, 29, 37),
	accentsecondary = Color3.fromRGB(43, 43, 56),
	text = Color3.fromRGB(234, 233, 242),
	purple = Color3.fromRGB(165, 139, 255),
	muted = Color3.fromRGB(150, 150, 166),
	body = Color3.fromRGB(196, 195, 210),
	stroke = Color3.fromRGB(47, 48, 61),
}

local FONT = Enum.Font.Gotham
local FONT_MEDIUM = Enum.Font.GothamMedium
local FONT_BOLD = Enum.Font.GothamBold

local MAX_WIDTH = 400
local MAX_HEIGHT = 470
local SCREEN_MARGIN = 12
local HEADER_HEIGHT = 64
local BACKDROP_TRANSPARENCY = 0.55

local activeByGui = setmetatable({}, { __mode = "k" })

local TabInfo = {}

local function new(className, props, parent)
	local inst = Instance.new(className)
	for key, value in pairs(props) do
		inst[key] = value
	end
	inst.Parent = parent
	return inst
end

local function corner(parent, radius)
	return new("UICorner", { CornerRadius = radius }, parent)
end

local function stroke(parent, color, thickness, transparency)
	return new("UIStroke", {
		Color = color,
		Thickness = thickness or 1,
		Transparency = transparency or 0,
		ApplyStrokeMode = Enum.ApplyStrokeMode.Border,
	}, parent)
end

local function padding(parent, top, right, bottom, left)
	return new("UIPadding", {
		PaddingTop = UDim.new(0, top),
		PaddingRight = UDim.new(0, right),
		PaddingBottom = UDim.new(0, bottom),
		PaddingLeft = UDim.new(0, left),
	}, parent)
end

local function trim(text)
	local trimmed = string.gsub(tostring(text), "^%s*(.-)%s*$", "%1")
	return trimmed
end

local function keyOf(name)
	return string.lower(trim(name))
end

function TabInfo.Attach(library, registry, options)
	assert(type(library) == "table", "TabInfo.Attach needs the MANITU library as its first argument")
	options = options or {}
	local closeOnOutsideClick = options.closeOnOutsideClick ~= false

	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")
	local gui = options.gui or playerGui:FindFirstChild("MANITU")
	assert(gui and gui:IsA("ScreenGui"), "MANITU ScreenGui not found: call TabInfo.Attach after library:Create()")
	local main = gui:FindFirstChild("Main")
	assert(main and main:IsA("GuiObject"), "MANITU Main frame not found")

	-- Never keep two copies: remove a previous attachment to this gui and any leftover instances.
	if activeByGui[gui] then
		activeByGui[gui]:Destroy()
	end
	for _, name in ipairs({ "InfoBackdrop", "InfoWindow" }) do
		local stale = gui:FindFirstChild(name)
		if stale then stale:Destroy() end
	end
	local staleButton = main:FindFirstChild("InfoButton")
	if staleButton then staleButton:Destroy() end

	local connections = {}
	local tweens = {}
	local entries = {}
	local destroyed = false
	local state = "closed" -- closed | open | closing
	local token = 0
	local userMoved = false
	local lastCenter = Vector2.zero
	local windowSize = Vector2.new(MAX_WIDTH, MAX_HEIGHT)

	local api = {}

	local function track(signal, fn)
		local connection = signal:Connect(fn)
		table.insert(connections, connection)
		return connection
	end

	local function animationsOn()
		return library.animations ~= false
	end

	local function play(inst, duration, props, style, direction)
		local previous = tweens[inst]
		if previous then previous:Cancel() end
		local info = TweenInfo.new(animationsOn() and duration or 0, style or Enum.EasingStyle.Quint, direction or Enum.EasingDirection.Out)
		local tween = TweenService:Create(inst, info, props)
		tweens[inst] = tween
		tween:Play()
		return tween
	end

	---------------------------------------------------------------- registry
	local function register(tabName, entry)
		if type(tabName) ~= "string" or type(entry) ~= "table" then
			warn("[ManituInfo] Register needs a tab name and an entry table")
			return
		end
		entries[keyOf(tabName)] = { name = tabName, entry = entry }
	end

	for tabName, entry in pairs(registry or {}) do
		register(tabName, entry)
	end

	local function currentTabName()
		local current = library.currenttab
		if current and current[2] and current[2].Parent then
			return current[2].Name
		end
		local pill = library.tabPillTitle
		if pill and pill.Text ~= "" then
			return pill.Text
		end
		return nil
	end

	---------------------------------------------------------------- info button
	local button = new("TextButton", {
		Name = "InfoButton",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -63, 0, 31), -- vertically centred with the tab-name pill, left of the close button
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = THEME.accent,
		ZIndex = 10,
	}, main)
	corner(button, UDim.new(1, 0))
	local buttonStroke = stroke(button, THEME.purple, 1, 0.45)
	local buttonGlyph = new("TextLabel", {
		Name = "Glyph",
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Font = FONT_BOLD,
		Text = "i",
		TextSize = 14,
		TextColor3 = THEME.purple,
		ZIndex = 11,
	}, button)

	local function buttonLook(hovered)
		play(button, 0.14, {
			BackgroundColor3 = hovered and THEME.accentsecondary or THEME.accent,
			Size = hovered and UDim2.fromOffset(28, 28) or UDim2.fromOffset(26, 26),
		})
		play(buttonStroke, 0.14, { Transparency = hovered and 0 or 0.45 })
		play(buttonGlyph, 0.14, { TextColor3 = hovered and THEME.text or THEME.purple })
	end
	track(button.MouseEnter, function() buttonLook(true) end)
	track(button.MouseLeave, function() buttonLook(false) end)
	track(button.MouseButton1Down, function()
		play(button, 0.07, { Size = UDim2.fromOffset(24, 24) }, Enum.EasingStyle.Quad)
	end)
	track(button.MouseButton1Up, function()
		play(button, 0.16, { Size = UDim2.fromOffset(28, 28) }, Enum.EasingStyle.Back)
	end)

	---------------------------------------------------------------- popup
	local backdrop = new("TextButton", {
		Name = "InfoBackdrop",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		BackgroundColor3 = Color3.new(0, 0, 0),
		BackgroundTransparency = 1,
		Size = UDim2.fromScale(1, 1),
		Active = closeOnOutsideClick,
		ZIndex = 49,
		Visible = false,
	}, gui)

	local window = new("Frame", {
		Name = "InfoWindow",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromOffset(0, 0),
		Size = UDim2.fromOffset(MAX_WIDTH, MAX_HEIGHT),
		ZIndex = 50,
		Visible = false,
	}, gui)

	-- The scaler holds the open/close scale animation. UIScale also scales its parent's own offsets,
	-- so it sits on this centred, scale-positioned child and never on the draggable window itself.
	local scaler = new("Frame", {
		Name = "Scaler",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
	}, window)
	local scale = new("UIScale", { Scale = 0.94 }, scaler)

	local card = new("CanvasGroup", {
		Name = "Card",
		BackgroundColor3 = THEME.secondary,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		GroupTransparency = 1,
		ZIndex = 1,
	}, scaler)
	corner(card, UDim.new(0, 14))

	-- The outline lives outside the CanvasGroup so it is not clipped by it.
	local edge = new("Frame", {
		Name = "Edge",
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Size = UDim2.fromScale(1, 1),
		ZIndex = 2,
	}, scaler)
	corner(edge, UDim.new(0, 14))
	local edgeStroke = stroke(edge, THEME.stroke, 1, 1)

	-- Header: drag handle, title, close button.
	local header = new("TextButton", {
		Name = "InfoDragHandle",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, HEADER_HEIGHT),
		ZIndex = 2,
	}, card)

	local badge = new("TextLabel", {
		Name = "Badge",
		Position = UDim2.fromOffset(18, 16),
		Size = UDim2.fromOffset(32, 32),
		BackgroundColor3 = THEME.accentsecondary,
		BorderSizePixel = 0,
		Font = FONT_BOLD,
		Text = "i",
		TextSize = 16,
		TextColor3 = THEME.purple,
		ZIndex = 3,
	}, header)
	corner(badge, UDim.new(1, 0))

	new("TextLabel", {
		Name = "Caption",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(62, 13),
		Size = UDim2.new(1, -112, 0, 12),
		Font = FONT_BOLD,
		Text = "TAB INFORMATION",
		TextSize = 10,
		TextColor3 = THEME.purple,
		TextXAlignment = Enum.TextXAlignment.Left,
		ZIndex = 3,
	}, header)

	local titleLabel = new("TextLabel", {
		Name = "Title",
		BackgroundTransparency = 1,
		Position = UDim2.fromOffset(62, 26),
		Size = UDim2.new(1, -112, 0, 24),
		Font = FONT_BOLD,
		Text = "",
		TextSize = 17,
		TextColor3 = THEME.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		TextTruncate = Enum.TextTruncate.AtEnd,
		ZIndex = 3,
	}, header)

	local closeButton = new("TextButton", {
		Name = "InfoClose",
		AutoButtonColor = false,
		Text = "",
		BorderSizePixel = 0,
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.new(1, -31, 0, 32),
		Size = UDim2.fromOffset(26, 26),
		BackgroundColor3 = THEME.accent,
		ZIndex = 4,
	}, header)
	corner(closeButton, UDim.new(1, 0))
	local closeStroke = stroke(closeButton, THEME.stroke, 1, 0)
	local crossBars = {}
	for _, rotation in ipairs({ 45, -45 }) do
		local bar = new("Frame", {
			Name = "Cross",
			AnchorPoint = Vector2.new(0.5, 0.5),
			Position = UDim2.fromScale(0.5, 0.5),
			Size = UDim2.fromOffset(12, 2),
			Rotation = rotation,
			BackgroundColor3 = THEME.muted,
			BorderSizePixel = 0,
			ZIndex = 5,
		}, closeButton)
		corner(bar, UDim.new(1, 0))
		table.insert(crossBars, bar)
	end
	local function closeLook(hovered)
		play(closeButton, 0.12, { BackgroundColor3 = hovered and THEME.accentsecondary or THEME.accent })
		play(closeStroke, 0.12, { Color = hovered and THEME.purple or THEME.stroke })
		for _, bar in ipairs(crossBars) do
			play(bar, 0.12, { BackgroundColor3 = hovered and THEME.text or THEME.muted })
		end
	end
	track(closeButton.MouseEnter, function() closeLook(true) end)
	track(closeButton.MouseLeave, function() closeLook(false) end)

	new("Frame", {
		Name = "Divider",
		BackgroundColor3 = THEME.stroke,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, HEADER_HEIGHT - 1),
		Size = UDim2.new(1, 0, 0, 1),
		ZIndex = 2,
	}, card)

	-- Scrollable body.
	local body = new("ScrollingFrame", {
		Name = "Body",
		Active = true,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		Position = UDim2.fromOffset(0, HEADER_HEIGHT),
		Size = UDim2.new(1, 0, 1, -HEADER_HEIGHT),
		CanvasSize = UDim2.new(),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollBarThickness = 3,
		ScrollBarImageColor3 = THEME.accentsecondary,
		ZIndex = 2,
	}, card)
	padding(body, 14, 18, 18, 18)
	new("UIListLayout", {
		SortOrder = Enum.SortOrder.LayoutOrder,
		Padding = UDim.new(0, 8),
	}, body)

	---------------------------------------------------------------- content
	local function clearBody()
		for _, child in ipairs(body:GetChildren()) do
			if child:IsA("GuiObject") then
				child:Destroy()
			end
		end
	end

	local function textBlock(name, order, text, font, size, color)
		return new("TextLabel", {
			Name = name,
			LayoutOrder = order,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Font = font,
			Text = text,
			TextSize = size,
			TextColor3 = color,
			LineHeight = 1.15,
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextYAlignment = Enum.TextYAlignment.Top,
		}, body)
	end

	local function buildFeature(item, order)
		local row = new("Frame", {
			Name = "Feature",
			LayoutOrder = order,
			BackgroundColor3 = THEME.accent,
			BorderSizePixel = 0,
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, body)
		corner(row, UDim.new(0, 10))
		stroke(row, THEME.stroke, 1, 0)
		padding(row, 11, 12, 11, 12)
		new("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 11),
		}, row)

		local chip = new("TextLabel", {
			Name = "Icon",
			LayoutOrder = 1,
			BackgroundColor3 = THEME.accentsecondary,
			BorderSizePixel = 0,
			Size = UDim2.fromOffset(28, 28),
			Font = FONT_BOLD,
			Text = item.icon and tostring(item.icon) or "•",
			TextSize = 14,
			TextColor3 = THEME.purple,
		}, row)
		corner(chip, UDim.new(0, 8))

		local column = new("Frame", {
			Name = "Text",
			LayoutOrder = 2,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, -39, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
		}, row)
		new("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, 3),
		}, column)

		local nameRow = new("Frame", {
			Name = "NameRow",
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 0, 18),
		}, column)
		new("TextLabel", {
			Name = "Name",
			BackgroundTransparency = 1,
			Size = UDim2.new(1, item.keybind and -64 or 0, 1, 0),
			Font = FONT_BOLD,
			Text = tostring(item.name),
			TextSize = 13,
			TextColor3 = THEME.text,
			TextXAlignment = Enum.TextXAlignment.Left,
			TextTruncate = Enum.TextTruncate.AtEnd,
		}, nameRow)
		if item.keybind then
			local pill = new("TextLabel", {
				Name = "Keybind",
				AnchorPoint = Vector2.new(1, 0.5),
				Position = UDim2.new(1, 0, 0.5, 0),
				Size = UDim2.fromOffset(0, 18),
				AutomaticSize = Enum.AutomaticSize.X,
				BackgroundColor3 = THEME.accentsecondary,
				BorderSizePixel = 0,
				Font = FONT_BOLD,
				Text = tostring(item.keybind),
				TextSize = 10,
				TextColor3 = THEME.purple,
			}, nameRow)
			corner(pill, UDim.new(0, 6))
			padding(pill, 0, 7, 0, 7)
		end

		if item.description and item.description ~= "" then
			local description = textBlock("Description", 2, tostring(item.description), FONT, 12, THEME.muted)
			description.Parent = column
		end
	end

	local shownTab = nil -- the tab the popup is currently describing

	local function renderBody(tabName)
		clearBody()
		shownTab = tabName
		local record = tabName and entries[keyOf(tabName)] or nil
		local displayName = record and record.name or (tabName and trim(tabName)) or ""
		titleLabel.Text = displayName ~= "" and (displayName .. " Tab") or "Tab Information"
		body.CanvasPosition = Vector2.zero

		local order = 0
		local function nextOrder()
			order += 1
			return order
		end

		if not record then
			textBlock("Empty", nextOrder(), "No information has been added for this tab yet.", FONT, 13, THEME.muted)
			return
		end

		local entry = record.entry
		if entry.description and entry.description ~= "" then
			textBlock("Summary", nextOrder(), tostring(entry.description), FONT, 13, THEME.body)
		end

		local features = type(entry.features) == "table" and entry.features or {}
		local count = 0
		for _, item in ipairs(features) do
			if type(item) == "table" and item.name then count += 1 end
		end
		if count > 0 then
			local label = textBlock("FeaturesLabel", nextOrder(), string.format("FEATURES  ·  %d", count), FONT_BOLD, 11, THEME.purple)
			padding(label, 6, 0, 0, 0)
		end
		for _, item in ipairs(features) do
			if type(item) == "table" then
				if item.heading then
					local label = textBlock("Heading", nextOrder(), string.upper(tostring(item.heading)), FONT_BOLD, 10, THEME.muted)
					padding(label, 4, 0, 0, 2)
				elseif item.name then
					buildFeature(item, nextOrder())
				end
			end
		end
	end

	---------------------------------------------------------------- layout and clamping
	local function screenSize()
		local size = gui.AbsoluteSize
		if size.X < 1 or size.Y < 1 then
			local camera = workspace.CurrentCamera
			size = camera and camera.ViewportSize or Vector2.new(800, 600)
		end
		return size
	end

	local function clampCenter(center)
		local screen = screenSize()
		local halfW, halfH = windowSize.X / 2, windowSize.Y / 2
		local x = math.clamp(center.X, halfW, math.max(halfW, screen.X - halfW))
		local y = math.clamp(center.Y, halfH, math.max(halfH, screen.Y - halfH))
		return Vector2.new(x, y)
	end

	local function setCenter(center)
		lastCenter = clampCenter(center)
		window.Position = UDim2.fromOffset(lastCenter.X, lastCenter.Y)
	end

	local function applyLayout()
		local screen = screenSize()
		local width = math.min(MAX_WIDTH, screen.X - SCREEN_MARGIN * 2)
		local height = math.min(MAX_HEIGHT, screen.Y - SCREEN_MARGIN * 2)
		windowSize = Vector2.new(math.max(width, math.min(200, screen.X)), math.max(height, math.min(160, screen.Y)))
		window.Size = UDim2.fromOffset(windowSize.X, windowSize.Y)
		if userMoved then
			setCenter(lastCenter)
		else
			setCenter(main.AbsolutePosition + main.AbsoluteSize / 2 - gui.AbsolutePosition)
		end
	end

	---------------------------------------------------------------- open / close
	function api:Open(tabName)
		if destroyed then return end
		renderBody(tabName or currentTabName())
		if state == "open" then return end -- already showing: the single popup is just refreshed, never duplicated

		token += 1
		applyLayout()
		if state == "closed" then
			card.GroupTransparency = 1
			scale.Scale = 0.94
			edgeStroke.Transparency = 1
			backdrop.BackgroundTransparency = 1
		end
		state = "open"
		backdrop.Visible = true
		window.Visible = true
		play(card, 0.18, { GroupTransparency = 0 })
		play(scale, 0.24, { Scale = 1 })
		play(edgeStroke, 0.18, { Transparency = 0 })
		play(backdrop, 0.18, { BackgroundTransparency = BACKDROP_TRANSPARENCY })
	end

	function api:Close()
		if destroyed or state ~= "open" then return end
		state = "closing"
		token += 1
		local mine = token
		local duration = animationsOn() and 0.16 or 0
		play(card, 0.16, { GroupTransparency = 1 }, Enum.EasingStyle.Quad)
		play(scale, 0.16, { Scale = 0.96 }, Enum.EasingStyle.Quad)
		play(edgeStroke, 0.16, { Transparency = 1 }, Enum.EasingStyle.Quad)
		play(backdrop, 0.16, { BackgroundTransparency = 1 }, Enum.EasingStyle.Quad)
		task.delay(duration + 0.02, function()
			if destroyed or token ~= mine then return end -- reopened (or destroyed) while closing
			state = "closed"
			window.Visible = false
			backdrop.Visible = false
		end)
	end

	function api:Toggle()
		if state == "open" then api:Close() else api:Open() end
	end

	function api:IsOpen()
		return state == "open"
	end

	function api:Refresh()
		if destroyed or state ~= "open" then return end
		renderBody(shownTab or currentTabName())
	end

	function api:Register(tabName, entry)
		register(tabName, entry)
		api:Refresh()
	end

	function api:Destroy()
		if destroyed then return end
		destroyed = true
		for _, connection in ipairs(connections) do connection:Disconnect() end
		table.clear(connections)
		for _, tween in pairs(tweens) do tween:Cancel() end
		table.clear(tweens)
		if activeByGui[gui] == api then activeByGui[gui] = nil end
		button:Destroy()
		window:Destroy()
		backdrop:Destroy()
	end

	api.Button = button
	api.Window = window

	---------------------------------------------------------------- wiring
	track(button.Activated, function() api:Toggle() end)
	track(closeButton.Activated, function() api:Close() end)
	if closeOnOutsideClick then
		track(backdrop.Activated, function() api:Close() end)
	end

	-- Follow the selected tab: the library rewrites this label every time a tab is chosen.
	if library.tabPillTitle then
		track(library.tabPillTitle:GetPropertyChangedSignal("Text"), function()
			if state == "open" then renderBody(currentTabName()) end
		end)
	else
		warn("[ManituInfo] library.tabPillTitle not found: the popup will read the tab only when it is opened")
	end

	-- Dragging by the header (mouse and touch).
	local dragging = false
	local dragStart = Vector2.zero
	local dragOrigin = Vector2.zero
	track(header.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = true
			dragStart = Vector2.new(input.Position.X, input.Position.Y)
			dragOrigin = Vector2.new(window.Position.X.Offset, window.Position.Y.Offset)
		end
	end)
	track(UserInputService.InputChanged, function(input)
		if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			local delta = Vector2.new(input.Position.X, input.Position.Y) - dragStart
			userMoved = true
			setCenter(dragOrigin + delta)
		end
	end)
	track(UserInputService.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			dragging = false
		end
	end)

	-- Keep the popup on screen when the viewport changes.
	track(gui:GetPropertyChangedSignal("AbsoluteSize"), function()
		if state ~= "closed" then applyLayout() end
	end)

	-- DestroyUI destroys the gui; release the input connections with it.
	track(gui.Destroying, function() api:Destroy() end)

	activeByGui[gui] = api
	return api
end

return TabInfo

end
__modules["ManituInfoData"] = function()
-- ManituInfoData: the text shown by the Tab Information popup (the "i" button on every tab).
-- UI text only. To document a new tab, add an entry keyed by the tab's exact name (the string
-- passed to ui:CreateTab). To document a new feature, add one line to that tab's `features` list.
--
--   ["Tab Name"] = {
--       description = "What the tab is for.",
--       features = {
--           { heading = "Optional group title" },
--           { name = "Feature name", icon = "*", description = "What it does.", keybind = "Q" },
--       },
--   }
--
-- `icon` is one short text glyph (the same kind the library uses for its settings icons).
-- `keybind` is optional and shows a small key badge next to the feature name.
-- Tab names are matched ignoring case and surrounding spaces. A tab with no entry shows a
-- "no information yet" message instead of an error.

return {
	Home = {
		description = "Your starting page. It gives you an overview of MANITU and shows who you are signed in as.",
		features = {
			{ name = "Dashboard Overview", icon = "◈", description = "A quick summary of your MANITU session in one place." },
			{ name = "Announcements", icon = "✉", description = "News and updates about MANITU." },
			{ name = "Statistics", icon = "▲", description = "Usage numbers for your session." },
			{ name = "Player Profile", icon = "☺", description = "Shows your avatar and username, your key status (FREE or PREMIUM) and the executor you are running." },
		},
	},

	Player = {
		description = "Settings for your own character: how it moves and a few handy utilities.",
		features = {
			{ heading = "Movement" },
			{ name = "Walk Speed", icon = "»", description = "Sets how fast your character walks. The slider goes from 16 to 200; 16 is the Roblox default." },
			{ name = "Jump Power", icon = "⬆", description = "Sets how high your character jumps. The slider goes from 50 to 300; 50 is the Roblox default." },
			{ name = "Fly", icon = "☁", keybind = "Q", description = "Main switch for flying. While it is on, press the key shown beside it (Q by default) to start or stop flying; click the key to change it. While the switch is off, the key does nothing." },
			{ name = "No Clip", icon = "⊘", description = "Lets your character move through solid objects." },
			{ name = "Infinite Jump", icon = "∞", description = "Lets you jump again while you are already in the air." },
			{ heading = "Utilities" },
			{ name = "Hard Dragger", icon = "⇄", description = "A player utility setting for the Hard Dragger tool." },
			{ name = "Anti-AFK Reminder", icon = "!", description = "AFK reminder setting that nudges you before you go idle." },
		},
	},

	World = {
		description = "Settings for the world around you: lighting, shadows, water and time of day.",
		features = {
			{ heading = "Environment" },
			{ name = "Full Bright", icon = "☼", description = "Lights up dark areas so you can see." },
			{ name = "Shadows", icon = "◐", description = "Turns scene shadows on or off." },
			{ name = "Walk on Water", icon = "≈", description = "Lets you stand on the water surface." },
			{ name = "Always Day", icon = "☀", description = "Keeps the time of day fixed at day." },
			{ name = "Always Night", icon = "🌙", description = "Keeps the time of day fixed at night." },
			{ name = "Remove Water", icon = "💧", description = "Hides water from the scene." },
			{ heading = "World" },
			{ name = "Place ID and Clock", icon = "#", description = "Shows the current place ID and the in-game clock time." },
		},
	},

	Wood = {
		description = "Wood tools and settings: pick a tree and an amount, run the tree and plank tools, preview the axe mod, view the End Times tree and set up live wood value labels. This tab is a visual preview for now.",
		features = {
			{ heading = "Tree Selection" },
			{ name = "Selected Tree", icon = "◈", description = "Shows the tree type you have selected." },
			{ name = "Tree Selection", icon = "▼", description = "Opens a list of tree types. Pick one to select it." },
			{ heading = "Amount" },
			{ name = "Amount", icon = "#", description = "Sets how many trees to use. The slider goes from 1 to 50 and works with mouse and touch." },
			{ heading = "Tree Actions" },
			{ name = "Bring Tree", icon = "↓", description = "Starts bringing the selected tree and fills the progress bar." },
			{ name = "Stop", icon = "■", description = "Stops and resets the progress bar." },
			{ name = "Progress", icon = "▲", description = "A bar and a counter such as 0 / 10 trees." },
			{ heading = "Plank Tools" },
			{ name = "Sell All Planks", icon = "$", description = "Sells all of your planks." },
			{ name = "Click to Sell Log", icon = "$", description = "Click a log to sell it." },
			{ name = "Dismember Tree", icon = "⊘", description = "Dismembers a tree." },
			{ name = "Click to Cut Plank into 1 Unit", icon = "✂", description = "Click a plank to cut it into one unit." },
			{ name = "Bring Selected Plank (by Tree Class)", icon = "↓", description = "Brings the planks of the selected tree class." },
			{ heading = "Mod Wood" },
			{ name = "Status", icon = "●", description = "Shows Idle, Waiting for tree selection, Waiting for sawmill selection, Running, Stopped or Finished." },
			{ name = "Start Mod (Axe Method)", icon = "▶", description = "Press Start Mod, click your cut tree, then click your sawmill." },
			{ name = "Stop Mod", icon = "■", description = "Stops the mod." },
			{ heading = "End Times Tree" },
			{ name = "View End Times Tree", icon = "◎", description = "Switches between viewing the End Times tree and stopping the view." },
			{ heading = "Live Wood Values" },
			{ name = "Show Wood Value", icon = "$", description = "Turns the floating wood value labels on or off." },
			{ name = "Value Distance", icon = "↔", description = "How far away labels are shown. The slider goes from 20 to 500; the default is 30." },
			{ name = "Refresh Values", icon = "⇄", description = "Refreshes the wood values." },
			{ name = "Label Preview", icon = "◈", description = "Example labels showing the tree class and the wood value in dollars." },
		},
	},

	Teleport = {
		description = "Jump to a set location, to another player, or to another player's base.",
		features = {
			{ heading = "Locations" },
			{ name = "Select Location", icon = "▼", description = "Pick one of the 20 listed locations to teleport there. You land 3 studs above the spot and get a notification." },
			{ heading = "Players" },
			{ name = "Select Player", icon = "☺", description = "Lists every other player in the server. The list updates when players join or leave, and the selection clears if that player leaves." },
			{ name = "Teleport to Player", icon = "→", description = "Teleports you 3 studs above the selected player." },
			{ name = "Teleport to Player Base", icon = "⌂", description = "Teleports you 5 studs above the selected player's base, if they have one." },
		},
	},
	Item = {
		description = "Item selection tools: choose how items are selected, set the teleport speed, and watch the selection status. This tab is a visual preview for now.",
		features = {
			{ heading = "Selection" },
			{ name = "Lasso Selection", icon = "\u{25CC}", description = "Turns lasso selection mode on or off. Visual only for now." },
			{ name = "Click Selection", icon = "\u{2196}", description = "Turns click selection mode on or off. Visual only for now." },
			{ name = "Group Selection", icon = "\u{25A6}", description = "Turns group selection mode on or off. Visual only for now." },
			{ name = "Mode", icon = "\u{25CF}", description = "A small indicator showing which selection modes are on." },
			{ heading = "Actions" },
			{ name = "Teleport Speed", icon = "\u{00BB}", description = "Sets the teleport speed. The slider goes from 1 to 10, the default is 3, and it works with mouse and touch." },
			{ name = "Teleport Items", icon = "\u{2192}", description = "Shows click feedback only. It does not move anything." },
			{ name = "Deselect All", icon = "\u{2298}", description = "Resets the selected-item counter and clears the highlighted items in the preview." },
			{ heading = "Selection Status" },
			{ name = "Selected Items", icon = "#", description = "A placeholder counter of the items selected in the preview below." },
			{ name = "Selection Mode", icon = "\u{25C8}", description = "Shows None, or the modes that are on, such as Lasso + Click." },
			{ name = "Group, Lasso and Click", icon = "\u{25A0}", description = "Three ON / OFF cards that follow the toggles above." },
			{ heading = "Lasso Preview" },
			{ name = "Selection Box", icon = "\u{25A6}", description = "A demo rectangle that represents lasso mode. While a mode is on, click the placeholder items to see the counter change; Group Selection picks a whole row. It never touches the game." },
		},
	},

	Sorter = {
		description = "Stacks items into a grid: pick a player, pick an item, set the grid size and speed, then sort. This tab is a visual preview for now; nothing in the game is touched.",
		features = {
			{ heading = "Overview" },
			{ name = "Sorter Statistics", icon = "#", description = "Four cards showing the selected item count, the grid size, the rotation and the speed. They update as you change the settings." },
			{ heading = "Setup" },
			{ name = "Target Player", icon = "\u{25CF}", description = "Pick who the items go to. You are listed first and highlighted." },
			{ name = "Click to Select Items", icon = "\u{2196}", description = "Turns item selection on or off. While it is on, tap the Selected Item panel to pick a placeholder item." },
			{ name = "X, Y and Z", icon = "\u{2194}", description = "The grid width, height and depth, from 1 to 25 each." },
			{ name = "Speed", icon = "\u{00BB}", description = "How fast sorting runs, from 1 (slow) to 10 (fast)." },
			{ name = "Rotate Grid", icon = "\u{21BB}", description = "Turns the grid 0, 90, 180 and 270 degrees." },
			{ name = "Grid Preview", icon = "\u{25A6}", description = "A picture of the grid. Tap it to place or lift the grid. Bright blocks are filled by the selected items." },
			{ name = "Clear Selection & Grid", icon = "\u{2298}", description = "Clears the selected item and the grid placement. Your sliders and rotation stay as they are." },
			{ heading = "Sort" },
			{ name = "Sort Items", icon = "\u{25B6}", description = "Runs a simulated sort with a progress bar. Only one run at a time." },
			{ name = "Stop", icon = "\u{25A0}", description = "Stops the simulated sort." },
			{ name = "Sorter Status", icon = "\u{25C8}", description = "Shows what the tab is doing right now, such as Idle, Ready or Sorting." },
		},
	},

	Autobuy = {
		description = "Buys an item from a store in bulk: pick a store, an item and an amount, then start. This tab is a visual preview for now; nothing is bought and nothing in the game is touched.",
		features = {
			{ heading = "Overview" },
			{ name = "AutoBuy Statistics", icon = "#", description = "Four cards showing the store, item, amount and status." },
			{ heading = "Setup" },
			{ name = "Select Store", icon = "\u{2302}", description = "Choose one of the six stores. Picking a new store resets the item." },
			{ name = "Select Item", icon = "\u{25A0}", description = "Choose an item from the selected store. Each row shows the name and the price." },
			{ name = "Amount", icon = "#", description = "How many to buy, from 1 to 500." },
			{ name = "Open Box After Purchase", icon = "\u{25A3}", description = "Switch on to open each box after buying it. Off by default." },
			{ name = "Total Cost", icon = "$", description = "The item price times the amount, or Price unknown when an item has no price." },
			{ heading = "Actions" },
			{ name = "Start AutoBuy", icon = "\u{25B6}", description = "Needs a store and an item. Runs a simulated purchase with a progress bar." },
			{ name = "Stop", icon = "\u{25A0}", description = "Stops the simulated purchase and sets the status back to Idle." },
			{ name = "AutoBuy Status", icon = "\u{25C8}", description = "Shows what the tab is doing right now, such as Ready, Buying or Done." },
		},
	},

	Slot = {
		description = "Plot slot tools: pick a slot, run the plot actions, choose a plot colour and view plot stats. This tab is a visual preview for now.",
		features = {
			{ heading = "Slot Selector" },
			{ name = "Selected Slot", icon = "#", description = "Shows the slot you have selected and how far along the six slots it is." },
			{ name = "Next Slot", icon = "\u{2192}", description = "Cycles through Slot 1 to Slot 6 and back to Slot 1." },
			{ heading = "Plot Actions" },
			{ name = "Free Land", icon = "\u{2302}", description = "Visual button only for now." },
			{ name = "Max Land", icon = "\u{25B2}", description = "Visual button only for now." },
			{ name = "Sell Sold Sign", icon = "$", description = "Visual button only for now." },
			{ name = "Load Slot", icon = "\u{2193}", description = "Visual button only for now." },
			{ name = "Force Save", icon = "\u{25A0}", description = "Visual button only for now." },
			{ heading = "Plot Management" },
			{ name = "Clear Plot Structures", icon = "\u{2298}", description = "Visual button only for now." },
			{ heading = "Plot Color" },
			{ name = "Choose Plot Color", icon = "\u{25CE}", description = "Opens or closes a palette of ten preset colours. Click a colour to select it." },
			{ name = "Apply Plot Color", icon = "\u{25B6}", description = "Marks the selected colour as applied in this preview. It does not change your plot." },
			{ heading = "Plot Stats" },
			{ name = "Plot Stats", icon = "\u{25C8}", description = "Placeholder numbers for axes, gifts, wood, 1x1 wood, structures, decorations, vehicles and items." },
			{ name = "Refresh Plot Stats", icon = "\u{21C4}", description = "Replays the placeholder numbers. Nothing is read from your plot." },
		},
	},

	Build = {
		description = "Plank to blueprint tools: add the tool, pick a blueprint and a plank, then place the plank. This tab is a visual preview for now; no tool is created and nothing in the game is touched.",
		features = {
			{ heading = "Overview" },
			{ name = "Build Statistics", icon = "#", description = "Two cards: Tool (Not Added or Active) and Mode (Plank \u{2192} BP)." },
			{ heading = "Blueprint Tools" },
			{ name = "Give Plank \u{2192} Blueprint Tool", icon = "\u{25B6}", description = "Adds the tool in this preview. The Tool card changes to Active and the button stays highlighted. Pressing it again starts fresh." },
			{ heading = "Selection" },
			{ name = "Blueprint and Plank", icon = "\u{25A0}", description = "Click the blue Blueprint card and the green Plank card to simulate selecting them, in either order. You need to add the tool first." },
			{ name = "Build Status", icon = "\u{25C8}", description = "Shows the current step: waiting for a selection, what is selected, placing, or placed." },
			{ name = "Placement", icon = "\u{25B2}", description = "Once both are selected, a progress bar runs a short simulated placement, then the selection resets." },
			{ heading = "Remove" },
			{ name = "Remove Plank-BP Tool", icon = "\u{2298}", description = "Sets the Tool card back to Not Added, clears both selections and stops any placement in progress." },
		},
	},

	Vehicle = {
		description = "Car color, car spawner and truck speed controls. This tab is a visual preview for now; no vehicle is spawned, searched for or changed.",
		features = {
			{ heading = "Overview" },
			{ name = "Vehicle Overview", icon = "#", description = "Four cards: the selected Color, the Speed, the Spawner state (Idle or Active) and what it is Waiting for." },
			{ heading = "Car Color" },
			{ name = "Color dropdown", icon = "\u{25CE}", description = "Opens a scrollable list of 15 colours. Picking one closes the list, updates the Color card and shows a notification." },
			{ heading = "Actions" },
			{ name = "Start Car Spawner", icon = "\u{25B6}", description = "Starts the simulated spawner and waits for a spawn button. Tap the status panel to simulate selecting one; it then searches for the chosen colour and reports it found. It times out after 30 seconds without a click." },
			{ name = "Stop Car Spawner", icon = "\u{2298}", description = "Stops the simulation and sets the Spawner card back to Idle." },
			{ heading = "Vehicle Speed" },
			{ name = "Truck Speed", icon = "\u{00BB}", description = "Slider from 1.1 to 6.0 in steps of 0.1. It only changes the number shown; no vehicle is touched." },
		},
	},

}

end
__modules["ManituUI"] = function()
-- MANITU UI library. Builds the whole hub; features connect to it from outside.
--   local UI = require(script.Parent:WaitForChild("ManituUI"))
--   UI.Start()
--   UI.On("Player.WalkSpeed", function(value) ... end)
-- UI.Display.* (available after Start) updates what the hub shows. UI.Tabs.<Name> adds new controls.
local UI = { Display = {}, Tabs = {} }
local handlers = {}
local started = false

-- every event and the arguments its handler receives
UI.Events = {
	["Autobuy.AmountChanged"] = "amount",
	["Autobuy.ItemSelected"] = "entry",
	["Autobuy.OpenBoxToggled"] = "enabled",
	["Autobuy.StartAutoBuy"] = "storeName, entry, amount",
	["Autobuy.StopAutoBuy"] = "",
	["Autobuy.StoreSelected"] = "storeName",
	["Build.BlueprintSelected"] = "",
	["Build.PlacePlank"] = "",
	["Build.PlankSelected"] = "",
	["Build.ToolAdded"] = "",
	["Build.ToolRemoved"] = "",
	["Item.ClickToggled"] = "enabled",
	["Item.DeselectAll"] = "",
	["Item.GroupToggled"] = "enabled",
	["Item.LassoToggled"] = "enabled",
	["Item.TeleportItems"] = "",
	["Item.TeleportSpeedChanged"] = "speed",
	["Player.AntiAfk"] = "enabled",
	["Player.Fly"] = "active",
	["Player.HardDragger"] = "enabled",
	["Player.InfiniteJump"] = "enabled",
	["Player.JumpPower"] = "value",
	["Player.NoClip"] = "enabled",
	["Player.WalkSpeed"] = "value",
	["Slot.ApplyPlotColor"] = "name, color",
	["Slot.ClearPlotStructures"] = "",
	["Slot.ForceSave"] = "",
	["Slot.FreeLand"] = "",
	["Slot.LoadSlot"] = "",
	["Slot.MaxLand"] = "",
	["Slot.PlotColorSelected"] = "name, color",
	["Slot.RefreshPlotStats"] = "",
	["Slot.SellSoldSign"] = "",
	["Slot.SlotChanged"] = "slot",
	["Sorter.Cleared"] = "",
	["Sorter.GridChanged"] = "x, y, z",
	["Sorter.GridPlacedChanged"] = "placed",
	["Sorter.Rotated"] = "degrees",
	["Sorter.SelectModeChanged"] = "enabled",
	["Sorter.SortStarted"] = "",
	["Sorter.SortStopped"] = "",
	["Sorter.SpeedChanged"] = "speed",
	["Sorter.TargetPlayerSelected"] = "name",
	["Teleport.Location"] = "location",
	["Teleport.PlayerSelected"] = "playerName",
	["Teleport.ToPlayer"] = "",
	["Teleport.ToPlayerBase"] = "",
	["Vehicle.ColorChanged"] = "colorName",
	["Vehicle.SpawnerStarted"] = "",
	["Vehicle.SpawnerStopped"] = "",
	["Vehicle.SpeedChanged"] = "value",
	["Wood.AmountChanged"] = "amount",
	["Wood.BringSelectedPlank"] = "",
	["Wood.BringTree"] = "",
	["Wood.ClickToCutPlank"] = "",
	["Wood.ClickToSellLog"] = "",
	["Wood.DismemberTree"] = "",
	["Wood.RefreshValues"] = "",
	["Wood.SellAllPlanks"] = "",
	["Wood.ShowWoodValue"] = "enabled",
	["Wood.StartMod"] = "",
	["Wood.StopBringing"] = "",
	["Wood.StopMod"] = "",
	["Wood.TreeSelected"] = "treeName",
	["Wood.ValueDistance"] = "distance",
	["Wood.ViewEndTree"] = "viewing",
	["World.AlwaysDay"] = "enabled",
	["World.AlwaysNight"] = "enabled",
	["World.FullBright"] = "enabled",
	["World.RemoveWater"] = "enabled",
	["World.Shadows"] = "enabled",
	["World.WalkOnWater"] = "enabled",
}

function UI.On(name, fn)
	assert(UI.Events[name], "unknown MANITU event: " .. tostring(name))
	assert(type(fn) == "function", "UI.On needs a function")
	handlers[name] = fn
end

-- current value of a control, by its flag name
function UI.Get(flag) return UI.Library and UI.Library.flags[flag] end
function UI.Notify(title, message) UI.Library:Notify(title, message) end
function UI.OnShutdown(fn) UI.Library:OnShutdown(fn) end

function UI.Start()
if started then return UI end
started = true
-- MANITU starter using the supplied Create / CreateTab / CreateSection API.
local library = require(script.Parent:WaitForChild("MANITU"))
UI.Library = library
local function connected(name) return handlers[name] ~= nil end
local function emit(name, ...)
	if handlers[name] then library.task.spawn(handlers[name], ...) end
end
local task = library.task -- tracked, so closing the hub cancels every scheduled task
local player = game:GetService("Players").LocalPlayer
local ui = library:Create("15816006370")
UI.Window = ui
local createTab = ui.CreateTab
function ui:CreateTab(name, icon)
	local tab = createTab(self, name, icon)
	UI.Tabs[name] = tab
	return tab
end

-- Sidebar icon for tabs that have no icon asset: a filled location pin, drawn with frames and kept in
-- the same colour as the library's other tab icons (the library recolours Icon.ImageColor3 on selection).
local function applyPinIcon(tabName)
	local gui = player:WaitForChild("PlayerGui"):FindFirstChild("MANITU")
	local icon
	if gui then
		for _, d in ipairs(gui:GetDescendants()) do
			if d:IsA("TextButton") and d.Name == tabName and d:FindFirstChild("TabBtnLayout") then
				icon = d:FindFirstChild("Icon")
				break
			end
		end
	end
	if not (icon and icon:IsA("ImageLabel")) then
		warn("[MANITU] could not find the sidebar icon of tab '" .. tabName .. "'; keeping the default icon")
		return
	end
	icon.Image = ""
	local head = Instance.new("Frame")
	head.Name = "PinHead"; head.BackgroundTransparency = 1; head.BorderSizePixel = 0
	head.AnchorPoint = Vector2.new(.5, .5); head.Position = UDim2.fromOffset(10, 8); head.Size = UDim2.fromOffset(8, 8)
	head.ZIndex = icon.ZIndex; head.Parent = icon
	local headCorner = Instance.new("UICorner"); headCorner.CornerRadius = UDim.new(.5, 0); headCorner.Parent = head
	local headRing = Instance.new("UIStroke"); headRing.Thickness = 3; headRing.Parent = head
	local tail = Instance.new("Frame")
	tail.Name = "PinTail"; tail.BackgroundTransparency = 1; tail.BorderSizePixel = 0; tail.ClipsDescendants = true
	tail.Position = UDim2.fromOffset(0, 13); tail.Size = UDim2.fromOffset(20, 5); tail.ZIndex = icon.ZIndex; tail.Parent = icon
	local tip = Instance.new("Frame")
	tip.Name = "Tip"; tip.BorderSizePixel = 0; tip.AnchorPoint = Vector2.new(.5, .5)
	tip.Position = UDim2.fromOffset(10, -5); tip.Size = UDim2.fromOffset(14, 14); tip.Rotation = 45
	tip.ZIndex = icon.ZIndex; tip.Parent = tail
	local function recolour()
		headRing.Color = icon.ImageColor3
		tip.BackgroundColor3 = icon.ImageColor3
	end
	recolour()
	icon:GetPropertyChangedSignal("ImageColor3"):Connect(recolour)
end

-- Home tab: player card. Key detection is not implemented yet; when it exists,
-- call homeCard:SetKeyStatus("FREE") or homeCard:SetKeyStatus("PREMIUM").
-- The executor is auto-detected (identifyexecutor / getexecutorname). To show a logo, register
-- it by lowercase executor name before the card is created (or call homeCard:SetExecutor again), e.g.:
--   library.ExecutorIcons["<executor name>"] = "rbxassetid://<image id>"
-- Without a registered logo the card shows a letter tile.
local homeTab = ui:CreateTab("Home")
local homeCard = homeTab:CreatePlayerCard()
homeCard:SetKeyStatus("FREE")

local playerTab = ui:CreateTab("Player", "5012544693")
local worldTab = ui:CreateTab("World", "6034287522")

-- Player tab. UI ONLY: every callback below is intentionally empty. Connect the real behaviour
-- inside the callbacks later (they receive the new value / state). Current values are also readable
-- from library.flags["Walk Speed"], library.flags["Fly"], etc., and every control returns a handle
-- with :Set(value, silent) and :Get() (toggles also :Toggle()).
local movement = playerTab:CreateSection("Movement")
local walkSpeed = movement:SettingSlider({
	name = "Walk Speed", icon = "»", min = 16, max = 200, default = 16, -- 16 = Roblox default
	callback = function(value) emit("Player.WalkSpeed", value) end,
})
local jumpPower = movement:SettingSlider({
	name = "Jump Power", icon = "⬆", min = 50, max = 300, default = 50, -- 50 = Roblox default
	callback = function(value) emit("Player.JumpPower", value) end,
})
-- Fly key. The Fly toggle is the main switch: while it is OFF the key does nothing. Click the key badge next to
-- the toggle, then press any key to rebind it (Escape cancels). While the toggle is ON, the key starts or stops
-- flying. Only that state is tracked here: connect the real flight inside onFlyActiveChanged.
-- Readable from library.flags["Fly"] (main switch), library.flags["Fly Key"] and library.flags["Fly Active"].
local flyKey = Enum.KeyCode.Q
local flyActive = false
local flyKeyListening = false
local refreshFlyKey = function() end -- redraws the key badge; assigned once the toggle exists
library.flags["Fly Key"] = flyKey.Name
library.flags["Fly Active"] = false
local function onFlyActiveChanged(active) emit("Player.Fly", active) end
local function setFlyActive(active)
	if flyActive == active then return end
	flyActive = active
	library.flags["Fly Active"] = active
	refreshFlyKey()
	onFlyActiveChanged(active)
end
local fly = movement:SettingToggle({
	name = "Fly", icon = "☁", keybind = "Q", -- the key badge is wired up below
	callback = function(enabled) -- main switch: turning it OFF also stops flying
		if not enabled then setFlyActive(false) end
		refreshFlyKey()
	end,
})
do -- key badge: click it to rebind, and it follows the main switch
	local UserInputService = game:GetService("UserInputService")
	local KEY_NAMES = {
		LeftShift = "LSh", RightShift = "RSh", LeftControl = "LCt", RightControl = "RCt", LeftAlt = "LAl", RightAlt = "RAl",
		Space = "Spc", Return = "Ent", Backspace = "Bks", CapsLock = "Cap", Zero = "0", One = "1", Two = "2", Three = "3",
		Four = "4", Five = "5", Six = "6", Seven = "7", Eight = "8", Nine = "9", Backquote = "`", Minus = "-",
		Equals = "=", LeftBracket = "[", RightBracket = "]", Semicolon = ";", Quote = "'", Comma = ",", Period = ".",
		Slash = "/", BackSlash = "\\",
	}
	local function keyLabel(keyCode)
		return KEY_NAMES[keyCode.Name] or keyCode.Name:sub(1, 3)
	end

	local gui = player:WaitForChild("PlayerGui"):FindFirstChild("MANITU")
	local card
	if gui then
		for _, d in ipairs(gui:GetDescendants()) do
			if d.Name == "SettingToggle" and d:IsA("Frame") and d:FindFirstChild("Keycap") then
				local title = d:FindFirstChildOfClass("TextLabel")
				if title and title.Text == "Fly" then card = d; break end
			end
		end
	end
	local cap = card and card:FindFirstChild("Keycap")
	local capText = cap and cap:FindFirstChild("Key")
	local capStroke = cap and cap:FindFirstChildOfClass("UIStroke")
	if cap and capText and capStroke then
		local TweenService = game:GetService("TweenService")
		local baseFill, baseStroke = cap.BackgroundColor3, capStroke.Color
		local accent = Color3.fromRGB(165, 139, 255)
		local muted = Color3.fromRGB(150, 150, 166)
		capText.TextScaled = true
		local limit = Instance.new("UITextSizeConstraint"); limit.MaxTextSize = 11; limit.MinTextSize = 7; limit.Parent = capText

		local function tween(inst, props)
			if library.animations == false then
				for property, value in pairs(props) do inst[property] = value end
			else
				TweenService:Create(inst, TweenInfo.new(.15, Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props):Play()
			end
		end
		refreshFlyKey = function()
			local masterOn = fly:Get()
			local fill, line, text, textFade = baseFill, baseStroke, Color3.fromRGB(234, 233, 242), 0
			if flyKeyListening then
				fill, line, text = baseFill:Lerp(accent, .25), accent, accent
				capText.Text = "..."
			else
				capText.Text = keyLabel(flyKey)
				if not masterOn then
					text, textFade = muted, .35 -- main switch off: the key is inactive
				elseif flyActive then
					fill, line, text = baseFill:Lerp(accent, .4), accent, Color3.new(1, 1, 1)
				end
			end
			tween(cap, { BackgroundColor3 = fill })
			tween(capStroke, { Color = line })
			tween(capText, { TextColor3 = text, TextTransparency = textFade })
		end

		local hit = Instance.new("TextButton") -- sits above the card's own click area, so only the badge is affected
		hit.Name = "KeycapHit"; hit.Parent = cap; hit.BackgroundTransparency = 1; hit.Text = ""
		hit.AutoButtonColor = false; hit.ZIndex = 5; hit.Size = UDim2.fromScale(1, 1)
		hit.Activated:Connect(function() -- mouse and touch
			if library.locked then return end
			flyKeyListening = not flyKeyListening
			refreshFlyKey()
		end)

		library:Connect(UserInputService.InputBegan, function(input, processed)
			if input.UserInputType ~= Enum.UserInputType.Keyboard then return end
			if flyKeyListening then -- the next key press becomes the new Fly key
				flyKeyListening = false
				if input.KeyCode ~= Enum.KeyCode.Escape and input.KeyCode ~= Enum.KeyCode.Unknown then
					flyKey = input.KeyCode
					library.flags["Fly Key"] = flyKey.Name
				end
				refreshFlyKey()
				return
			end
			if processed or input.KeyCode ~= flyKey then return end
			if not fly:Get() then return end -- main switch off: the key does nothing
			setFlyActive(not flyActive)
		end)
		refreshFlyKey()
	else
		warn("[MANITU Player] could not find the Fly key badge; the key stays a display label")
	end
end

local noClip = movement:SettingToggle({
	name = "No Clip", icon = "⊘",
	callback = function(enabled) emit("Player.NoClip", enabled) end,
})
local infiniteJump = movement:SettingToggle({
	name = "Infinite Jump", icon = "∞",
	callback = function(enabled) emit("Player.InfiniteJump", enabled) end,
})

local utilities = playerTab:CreateSection("Utilities")
local hardDragger = utilities:SettingToggle({
	name = "Hard Dragger", icon = "⇄",
	callback = function(enabled) emit("Player.HardDragger", enabled) end,
})
local antiAfk = utilities:SettingToggle({
	name = "Anti-AFK Reminder", icon = "!",
	description = "AFK reminder setting that nudges you before you go idle.",
	callback = function(enabled) emit("Player.AntiAfk", enabled) end,
})


-- World tab. UI ONLY: every callback below is intentionally empty. Connect the real behaviour inside
-- the callbacks later (they receive the new state). Current values are also readable from
-- library.flags["Full Bright"], etc., and every toggle returns a handle with :Set(state, silent),
-- :Get() and :Toggle().
local worldSettings = worldTab:CreateSection("Environment")
local fullBright = worldSettings:SettingToggle({
	name = "Full Bright", icon = "☼",
	description = "Lights up dark areas so you can see.",
	callback = function(enabled) emit("World.FullBright", enabled) end,
})
local shadows = worldSettings:SettingToggle({
	name = "Shadows", icon = "◐",
	description = "Turns scene shadows on or off.",
	callback = function(enabled) emit("World.Shadows", enabled) end,
})
local walkOnWater = worldSettings:SettingToggle({
	name = "Walk on Water", icon = "≈",
	description = "Lets you stand on the water surface.",
	callback = function(enabled) emit("World.WalkOnWater", enabled) end,
})
local alwaysDay = worldSettings:SettingToggle({
	name = "Always Day", icon = "☀",
	description = "Keeps the time of day fixed at day.",
	callback = function(enabled) emit("World.AlwaysDay", enabled) end,
})
local alwaysNight = worldSettings:SettingToggle({
	name = "Always Night", icon = "🌙",
	description = "Keeps the time of day fixed at night.",
	callback = function(enabled) emit("World.AlwaysNight", enabled) end,
})
local removeWater = worldSettings:SettingToggle({
	name = "Remove Water", icon = "💧",
	description = "Hides water from the scene.",
	callback = function(enabled) emit("World.RemoveWater", enabled) end,
})

local environment = worldTab:CreateSection("World")
environment:Label("Place ID: " .. game.PlaceId)
environment:Label("Clock: " .. string.format("%.2f", game:GetService("Lighting").ClockTime))


-- Teleport tab. UI ONLY: every callback below is intentionally empty. Connect the real behaviour
-- inside the callbacks later (the dropdown callbacks receive the selected option's text).
do
	local teleportTab = ui:CreateTab("Teleport")
	applyPinIcon("Teleport")

	local locationNames = {
		"SpawnPoint", "Wood R Us", "Land Store", "Boxed Cars", "Fancy Furnishings",
		"Bob's Shack", "Link's Logic", "Fine Arts Shop", "Cave", "Volcano",
		"Swamp", "Palm Island", "Dock", "Bridge", "End Times",
		"Shrine Of Sight", "The Den", "Green Box", "Ski Lodge", "Strange Man",
	}
	local LOCATION_DROPDOWN = "Select Location"
	local selectedLocation = nil
	local function onLocationSelected(location)
		selectedLocation = location
		emit("Teleport.Location", location)
	end

	local locationSection = teleportTab:CreateSection("Locations")
	locationSection:DropDown(LOCATION_DROPDOWN, locationNames, false, onLocationSelected)

	-- Type-to-select: type part of a location name in the dropdown's text field and press Enter to fill in
	-- the first match (exact, then starts-with, then contains). The library keeps the field private, so it is
	-- found here by section and caption.
	local function findDropdownField(dropdownName)
		local gui = player:WaitForChild("PlayerGui"):FindFirstChild("MANITU")
		local holder = gui and gui:FindFirstChild("Main") and gui.Main:FindFirstChild("Holder")
		if not holder then return nil end
		for _, frame in ipairs(holder:GetChildren()) do
			if frame:IsA("Frame") and frame.Name == "SectionTeleport" then
				for _, child in ipairs(frame:GetChildren()) do
					if child.Name == "DropDown" and child:IsA("TextButton") then
						local caption = child:FindFirstChildOfClass("TextLabel")
						local field = child:FindFirstChild("Search")
						if caption and caption.Text == dropdownName and field and field:IsA("TextBox") then
							return field
						end
					end
				end
			end
		end
		return nil
	end

	local function matchLocation(query)
		query = string.lower((string.gsub(query, "^%s*(.-)%s*$", "%1")))
		if query == "" then return nil end
		local prefixMatch, partialMatch
		for _, name in ipairs(locationNames) do
			local lower = string.lower(name)
			if lower == query then return name end
			if not prefixMatch and string.sub(lower, 1, #query) == query then prefixMatch = name end
			if not partialMatch and string.find(lower, query, 1, true) then partialMatch = name end
		end
		return prefixMatch or partialMatch
	end

	local locationField = findDropdownField(LOCATION_DROPDOWN)
	if locationField then
		locationField.FocusLost:Connect(function(enterPressed)
			if not enterPressed or locationField.Text == "Select" then return end
			local match = matchLocation(locationField.Text)
			if match then
				locationField.Text = match
				library.flags[LOCATION_DROPDOWN] = match
				onLocationSelected(match)
			else
				locationField.Text = selectedLocation or LOCATION_DROPDOWN -- no match: keep the previous choice
			end
		end)
	else
		warn("[MANITU Teleport] could not find the location dropdown text field; type-to-select is disabled")
	end

	local playerSection = teleportTab:CreateSection("Players")
	local playerDropdown = playerSection:DropDown("Select Player", {}, false, function(playerName) emit("Teleport.PlayerSelected", playerName) end)
	UI.Display.TeleportPlayers = function(names) playerDropdown:SetList(names) end
	playerSection:Button("Teleport to Player", function() emit("Teleport.ToPlayer") end)
	playerSection:Button("Teleport to Player Base", function() emit("Teleport.ToPlayerBase") end)
end

-- Wood tab. UI ONLY: nothing in this block touches the game (no remotes, teleporting, tree detection, camera or
-- game interaction). Every control keeps a local visual state only. Connect the real behaviour later inside the
-- on... functions below; each one is called with the new value or state. Control values are also readable from
-- library.flags (for example library.flags["Amount"]).
do
	local TweenService = game:GetService("TweenService")
	local woodTab = ui:CreateTab("Wood")

	-- Same palette as the MANITU library's local `theme` table (the library does not export it), plus the
	-- status tones the library already uses for its key badge and executor tiles.
	local WOOD_THEME = {
		main = Color3.fromRGB(15, 16, 20),
		secondary = Color3.fromRGB(22, 23, 29),
		accent = Color3.fromRGB(28, 29, 37),
		accentsecondary = Color3.fromRGB(43, 43, 56),
		stroke = Color3.fromRGB(48, 49, 61),
		outline = Color3.fromRGB(47, 48, 61),
		textcolor = Color3.fromRGB(234, 233, 242),
		muted = Color3.fromRGB(150, 150, 166),
		purple = Color3.fromRGB(165, 139, 255),
		amber = Color3.fromRGB(255, 196, 84),
		green = Color3.fromRGB(76, 201, 160),
		red = Color3.fromRGB(250, 48, 98),
	}

	---------------------------------------------------------------- placeholder data (replace later)
	-- PLACEHOLDER tree list: swap in the real tree classes, or call treeSelect:SetList({ ... }) / :AddOption("...") later.
	local TREE_TYPES = {
		"Generic", "Oak", "Birch", "Walnut", "Cherry", "Pine", "Fir", "Koa", "Palm",
		"Volcano", "SnowGlow", "CaveCrawler", "GreenSwampy", "GoldSwampy", "Spooky", "SpookyNeon", "LoneCave",
	}
	-- PLACEHOLDER floating labels for the preview (tree class + wood value in dollars). Illustrative numbers only.
	local PREVIEW_LABELS = {
		{ class = "Generic", value = 42 },
		{ class = "Walnut", value = 118 },
		{ class = "Volcano", value = 1250 },
		{ class = "SnowGlow", value = 560 },
	}
	local MOD_INFO_TEXT = "Press Start Mod, click your cut tree, then click your sawmill."

	local BRING_TREE_TEXT = "Bring Tree"
	local STOP_TEXT = "Stop"
	local START_MOD_TEXT = "Start Mod (Axe Method)"
	local STOP_MOD_TEXT = "Stop Mod"
	local VIEW_END_TEXT = "View End Times Tree"
	local STOP_VIEW_END_TEXT = "Stop Viewing End Tree"
	local REFRESH_TEXT = "Refresh Values"
	local DEFAULT_AMOUNT = 10
	local DEFAULT_DISTANCE = 30

	---------------------------------------------------------------- callbacks (all empty for now)
	local function onTreeSelected(treeName) emit("Wood.TreeSelected", treeName) end
	local function onAmountChanged(amount) emit("Wood.AmountChanged", amount) end
	local function onBringTree() emit("Wood.BringTree") end
	local function onStopBringing() emit("Wood.StopBringing") end
	local function onSellAllPlanks() emit("Wood.SellAllPlanks") end
	local function onClickToSellLog() emit("Wood.ClickToSellLog") end
	local function onDismemberTree() emit("Wood.DismemberTree") end
	local function onClickToCutPlank() emit("Wood.ClickToCutPlank") end
	local function onBringSelectedPlank() emit("Wood.BringSelectedPlank") end
	local function onStartMod() emit("Wood.StartMod") end
	local function onStopMod() emit("Wood.StopMod") end
	local function onViewEndTree(viewing) emit("Wood.ViewEndTree", viewing) end
	local function onShowWoodValue(enabled) emit("Wood.ShowWoodValue", enabled) end
	local function onValueDistance(distance) emit("Wood.ValueDistance", distance) end
	local function onRefreshValues() emit("Wood.RefreshValues") end

	---------------------------------------------------------------- helpers
	local function getHolder()
		local gui = player:WaitForChild("PlayerGui"):FindFirstChild("MANITU")
		return gui and gui:FindFirstChild("Main") and gui.Main:FindFirstChild("Holder")
	end
	local function rounded(obj, radius)
		local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, radius); c.Parent = obj
	end
	local function outlined(obj)
		local line = Instance.new("UIStroke"); line.Color = WOOD_THEME.outline; line.Thickness = 1; line.Parent = obj
	end
	local function tween(inst, props, duration, style)
		if library.animations == false then
			for property, value in pairs(props) do inst[property] = value end
			return nil
		end
		local t = TweenService:Create(inst, TweenInfo.new(duration or .18, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
		t:Play()
		return t
	end
	-- The library's CreateSection returns only its control handle, so find the section's frame by its title.
	local function findSectionFrame(title)
		local holder = getHolder()
		if not holder then return nil end
		for _, frame in ipairs(holder:GetChildren()) do
			if frame:IsA("Frame") and frame.Name == "SectionWood" then
				local heading = frame:FindFirstChildOfClass("TextLabel")
				if heading and heading.Text == "  " .. title then return frame end
			end
		end
		return nil
	end
	local function newSection(title)
		local section = woodTab:CreateSection(title)
		local frame = findSectionFrame(title)
		if not frame then warn("[MANITU Wood] could not find the frame of section '" .. title .. "'; its custom cards are skipped") end
		return section, frame
	end
	local function findButton(frame, text)
		if not frame then return nil end
		for _, child in ipairs(frame:GetChildren()) do
			if child.Name == "Btn" and child:IsA("TextButton") and child.Text == text then return child end
		end
		return nil
	end
	-- The library's Button already gives click feedback (purple flash and a press-and-bounce); this adds hover,
	-- plus an optional "active" look (used while Bring Tree is running and while the End Times tree is being viewed).
	local function makeInteractive(button)
		if not button then
			warn("[MANITU Wood] a button was not found, so it has no hover effect")
			return nil
		end
		local border = button:FindFirstChildOfClass("UIStroke")
		local hovering, active = false, false
		local function paint()
			local fill, line, text = WOOD_THEME.accent, WOOD_THEME.stroke, WOOD_THEME.textcolor
			if active then
				fill = WOOD_THEME.accent:Lerp(WOOD_THEME.purple, hovering and .26 or .18)
				line = WOOD_THEME.purple
				text = WOOD_THEME.purple
			elseif hovering then
				fill = WOOD_THEME.accentsecondary
				line = WOOD_THEME.purple
			end
			tween(button, { BackgroundColor3 = fill, TextColor3 = text }, .12)
			if border then tween(border, { Color = line }, .12) end
		end
		button.MouseEnter:Connect(function() hovering = true; paint() end)
		button.MouseLeave:Connect(function() hovering = false; paint() end)
		button.MouseButton1Click:Connect(function()
			task.delay(.25, function() -- the library resets the colour after its click flash
				if button.Parent then paint() end
			end)
		end)
		return { SetActive = function(_, value) active = value == true; paint() end }
	end
	local function makeLabel(parent, name, text, x, y, w, h, font, size, color, alignment)
		local label = Instance.new("TextLabel")
		label.Name = name; label.Parent = parent; label.BackgroundTransparency = 1
		label.Position = UDim2.fromOffset(x, y); label.Size = UDim2.fromOffset(w, h)
		label.Font = font; label.TextSize = size; label.TextColor3 = color; label.Text = text
		label.TextXAlignment = alignment or Enum.TextXAlignment.Left
		label.TextTruncate = Enum.TextTruncate.AtEnd
		return label
	end
	local function makeCard(parent, name, height)
		local card = Instance.new("Frame")
		card.Name = name; card.Parent = parent
		card.BackgroundColor3 = WOOD_THEME.accent; card.BorderSizePixel = 0
		card.Size = UDim2.fromOffset(216, height)
		rounded(card, 10); outlined(card)
		return card
	end
	local function makeIconTile(parent, glyph, x, y)
		local tile = Instance.new("Frame")
		tile.Name = "Icon"; tile.Parent = parent; tile.BorderSizePixel = 0
		tile.Position = UDim2.fromOffset(x, y); tile.Size = UDim2.fromOffset(26, 26)
		tile.BackgroundColor3 = WOOD_THEME.accent:Lerp(WOOD_THEME.purple, .2)
		rounded(tile, 8)
		local glyphLabel = Instance.new("TextLabel")
		glyphLabel.Name = "Glyph"; glyphLabel.Parent = tile; glyphLabel.BackgroundTransparency = 1
		glyphLabel.Size = UDim2.fromScale(1, 1); glyphLabel.Font = Enum.Font.GothamBold; glyphLabel.TextSize = 15
		glyphLabel.TextColor3 = WOOD_THEME.purple; glyphLabel.Text = glyph
		return tile
	end
	-- Same look as the SettingSlider track and fill. Returns the fill frame.
	local function makeBar(parent, x, y)
		local track = Instance.new("Frame")
		track.Name = "Bar"; track.Parent = parent; track.BorderSizePixel = 0
		track.BackgroundColor3 = WOOD_THEME.accentsecondary
		track.Position = UDim2.fromOffset(x, y); track.Size = UDim2.fromOffset(192, 8)
		rounded(track, 4)
		local fill = Instance.new("Frame")
		fill.Name = "Fill"; fill.Parent = track; fill.BorderSizePixel = 0
		fill.BackgroundColor3 = WOOD_THEME.purple; fill.Size = UDim2.fromScale(0, 1)
		rounded(fill, 4)
		local gradient = Instance.new("UIGradient")
		gradient.Color = ColorSequence.new(WOOD_THEME.purple:Lerp(WOOD_THEME.accent, .45), WOOD_THEME.purple)
		gradient.Parent = fill
		return fill
	end
	-- Placeholder info row, styled like the Home player card (muted caption above a bold value).
	-- Returns a setter: setValue("text").
	local function addInfoRow(frame, section, glyph, caption, value)
		if not frame then -- fallback: a plain library label (the section frame could not be found)
			local label = section:Label(glyph .. "  " .. caption .. ": " .. value)
			return function(text) label.Text = glyph .. "  " .. caption .. ": " .. text end
		end
		local card = makeCard(frame, "WoodInfoRow", 52)
		makeIconTile(card, glyph, 10, 13)
		makeLabel(card, "Caption", caption, 44, 8, 162, 14, Enum.Font.GothamMedium, 11, WOOD_THEME.muted)
		local valueLabel = makeLabel(card, "Value", value, 44, 24, 162, 20, Enum.Font.GothamBold, 13, WOOD_THEME.textcolor)
		return function(text) valueLabel.Text = text end
	end
	local function formatMoney(amount)
		local digits = tostring(math.floor(amount))
		local grouped = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()
		grouped = grouped:gsub("^,", "")
		return "$" .. grouped
	end

	---------------------------------------------------------------- 🌲 TREE SELECTION
	local treeSection, treeFrame = newSection("Tree Selection")
	local setSelectedTree = addInfoRow(treeFrame, treeSection, "◈", "Selected Tree", "None")
	local treeSelect = treeSection:DropDown("Tree Selection", TREE_TYPES, false, function(treeName)
		setSelectedTree(treeName)
		onTreeSelected(treeName)
	end)

	---------------------------------------------------------------- 🔢 AMOUNT
	UI.Display.TreeList = function(names) treeSelect:SetList(names) end
local treeAmount = DEFAULT_AMOUNT
	local updateProgressTotal -- assigned in Tree Actions; keeps the "x / N trees" text in step with the slider
	local amountSection = woodTab:CreateSection("Amount")
	local amountSlider = amountSection:SettingSlider({
		name = "Amount", icon = "#", min = 1, max = 50, default = DEFAULT_AMOUNT, step = 1,
		callback = function(amount)
			treeAmount = amount
			if updateProgressTotal then updateProgressTotal() end
			onAmountChanged(amount)
		end,
	})

	---------------------------------------------------------------- ⚡ TREE ACTIONS
	local actionSection, actionFrame = newSection("Tree Actions")
	local progressText, progressFill
	local progressCount, progressToken, progressRunning = 0, 0, false
	local bringHover

	local function renderProgress(animated)
		if not progressText then return end
		local total = treeAmount
		local percent = math.clamp(progressCount / total, 0, 1)
		progressText.Text = ("%d / %d %s"):format(progressCount, total, total == 1 and "tree" or "trees")
		if animated then
			tween(progressFill, { Size = UDim2.fromScale(percent, 1) }, .3, Enum.EasingStyle.Quad)
		else
			progressFill.Size = UDim2.fromScale(percent, 1)
		end
	end
	updateProgressTotal = function()
		progressCount = math.min(progressCount, treeAmount)
		renderProgress(true)
	end
	-- Placeholder animation only: counts up on a timer so the bar and text can be seen moving. No game logic.
	local function startProgress()
		if progressRunning or not progressText then return end
		progressRunning = true
		progressToken += 1
		local token = progressToken
		if progressCount >= treeAmount then progressCount = 0; renderProgress(false) end
		if bringHover then bringHover:SetActive(true) end
		task.spawn(function()
			while progressRunning and token == progressToken and progressCount < treeAmount do
				task.wait(.4)
				if not progressRunning or token ~= progressToken or not progressText.Parent then return end
				progressCount += 1
				renderProgress(true)
			end
			if token == progressToken then
				progressRunning = false
				if bringHover then bringHover:SetActive(false) end
			end
		end)
	end
	local function stopProgress()
		progressRunning = false
		progressToken += 1
		progressCount = 0
		if bringHover then bringHover:SetActive(false) end
		renderProgress(true)
	end

	actionSection:Button(BRING_TREE_TEXT, function() onBringTree(); if not connected("Wood.BringTree") then startProgress() end end)
	actionSection:Button(STOP_TEXT, function() onStopBringing(); stopProgress() end)
	if actionFrame then
		local card = makeCard(actionFrame, "TreeProgress", 56)
		makeLabel(card, "Caption", "Progress", 12, 9, 70, 16, Enum.Font.GothamMedium, 11, WOOD_THEME.muted)
		progressText = makeLabel(card, "ProgressText", "", 84, 7, 120, 20, Enum.Font.GothamBold, 12, WOOD_THEME.textcolor, Enum.TextXAlignment.Right)
		progressFill = makeBar(card, 12, 38)
		renderProgress(false)
	end
	bringHover = makeInteractive(findButton(actionFrame, BRING_TREE_TEXT))
UI.Display.TreeProgress = function(count) progressCount = math.clamp(count, 0, treeAmount); renderProgress(true) end
	makeInteractive(findButton(actionFrame, STOP_TEXT))

	---------------------------------------------------------------- 📏 PLANK TOOLS
	local plankSection, plankFrame = newSection("Plank Tools")
	local plankButtons = {
		{ text = "Sell All Planks", callback = onSellAllPlanks },
		{ text = "Click to Sell Log", callback = onClickToSellLog },
		{ text = "Dismember Tree", callback = onDismemberTree },
		{ text = "Click to Cut Plank into 1 Unit", callback = onClickToCutPlank },
		{ text = "Bring Selected Plank (by Tree Class)", callback = onBringSelectedPlank },
	}
	for _, def in ipairs(plankButtons) do
		plankSection:Button(def.text, def.callback)
		local button = findButton(plankFrame, def.text)
		if button then -- one consistent size; the two long labels wrap onto a second line
			button.Size = UDim2.fromOffset(216, 38)
			button.TextSize = 12
			button.TextWrapped = true
			local pad = Instance.new("UIPadding")
			pad.PaddingLeft = UDim.new(0, 10); pad.PaddingRight = UDim.new(0, 10); pad.Parent = button
		end
		makeInteractive(button)
	end

	---------------------------------------------------------------- 🛠️ MOD WOOD
	local modSection, modFrame = newSection("Mod Wood")
	local modStatusText, modDot
	if modFrame then
		local info = makeCard(modFrame, "ModInfo", 64)
		makeIconTile(info, "i", 10, 10)
		local infoText = makeLabel(info, "Text", MOD_INFO_TEXT, 44, 9, 162, 48, Enum.Font.GothamMedium, 11, WOOD_THEME.muted)
		infoText.TextWrapped = true; infoText.TextTruncate = Enum.TextTruncate.None; infoText.TextYAlignment = Enum.TextYAlignment.Top

		local status = makeCard(modFrame, "ModStatus", 56)
		makeLabel(status, "Caption", "Status", 14, 8, 120, 14, Enum.Font.GothamMedium, 11, WOOD_THEME.muted)
		modDot = Instance.new("Frame")
		modDot.Name = "Dot"; modDot.Parent = status; modDot.BorderSizePixel = 0
		modDot.Position = UDim2.fromOffset(14, 31); modDot.Size = UDim2.fromOffset(8, 8)
		rounded(modDot, 4)
		modStatusText = makeLabel(status, "State", "Idle", 30, 24, 176, 28, Enum.Font.GothamBold, 12, WOOD_THEME.muted)
		modStatusText.TextWrapped = true; modStatusText.TextTruncate = Enum.TextTruncate.None
		modStatusText.TextYAlignment = Enum.TextYAlignment.Top
		modDot.BackgroundColor3 = WOOD_THEME.muted
	end

	-- Visual states only. The tone colours reuse the library palette (purple accent, key badge amber, tile red / green).
	local MOD_STATES = {
		["Idle"] = { tone = WOOD_THEME.muted, pulse = false },
		["Waiting for tree selection"] = { tone = WOOD_THEME.amber, pulse = true },
		["Waiting for sawmill selection"] = { tone = WOOD_THEME.amber, pulse = true },
		["Running"] = { tone = WOOD_THEME.purple, pulse = true },
		["Stopped"] = { tone = WOOD_THEME.red, pulse = false },
		["Finished"] = { tone = WOOD_THEME.green, pulse = false },
	}
	local modPulse, modToken, modStartHover = nil, 0, nil
	local function setModState(stateName)
		local state = MOD_STATES[stateName]
		if not state or not modStatusText then return end
		modStatusText.Text = stateName
		tween(modStatusText, { TextColor3 = state.tone }, .18)
		tween(modDot, { BackgroundColor3 = state.tone }, .18)
		if modPulse then modPulse:Cancel(); modPulse = nil end
		modDot.BackgroundTransparency = 0
		if state.pulse and library.animations ~= false then
			modPulse = TweenService:Create(modDot, TweenInfo.new(.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = .65 })
			modPulse:Play()
		end
	end
	-- Placeholder sequence so every state can be seen: it just steps through the labels on a timer.
	local MOD_STEPS = {
		{ "Waiting for tree selection", 1.6 },
		{ "Waiting for sawmill selection", 1.6 },
		{ "Running", 2.4 },
	}
	local function startModPreview()
		modToken += 1
		local token = modToken
		if modStartHover then modStartHover:SetActive(true) end
		task.spawn(function()
			for _, step in ipairs(MOD_STEPS) do
				if token ~= modToken then return end
				setModState(step[1])
				task.wait(step[2])
			end
			if token ~= modToken then return end
			setModState("Finished")
			if modStartHover then modStartHover:SetActive(false) end
		end)
	end
	local function stopModPreview()
		modToken += 1
		setModState("Stopped")
		if modStartHover then modStartHover:SetActive(false) end
	end

	modSection:Button(START_MOD_TEXT, function() onStartMod(); if not connected("Wood.StartMod") then startModPreview() end end)
	modSection:Button(STOP_MOD_TEXT, function() onStopMod(); stopModPreview() end)
	modStartHover = makeInteractive(findButton(modFrame, START_MOD_TEXT))
UI.Display.ModState = setModState
	makeInteractive(findButton(modFrame, STOP_MOD_TEXT))

	---------------------------------------------------------------- 🌋 END TIMES TREE
	local endSection, endFrame = newSection("End Times Tree")
	local viewingEndTree = false
	local endButton, endHover
	endButton = endSection:Button(VIEW_END_TEXT, function()
		viewingEndTree = not viewingEndTree
		endButton:ChangeText(viewingEndTree and STOP_VIEW_END_TEXT or VIEW_END_TEXT)
		if endHover then endHover:SetActive(viewingEndTree) end
		onViewEndTree(viewingEndTree)
	end)
	endHover = makeInteractive(findButton(endFrame, VIEW_END_TEXT))

	---------------------------------------------------------------- 🏷️ LIVE WOOD VALUES
	local valuesSection, valuesFrame = newSection("Live Wood Values")
	local previewLayer, previewChipText
	local previewShown, previewDistance = true, DEFAULT_DISTANCE
	local HIDDEN_TRANSPARENCY = .7
	local function renderPreviewChip()
		if not previewChipText then return end
		previewChipText.Text = previewShown and (tostring(previewDistance) .. " studs") or "Hidden"
		tween(previewChipText, { TextColor3 = previewShown and WOOD_THEME.purple or WOOD_THEME.muted }, .15)
	end
	local function setPreviewShown(shown)
		previewShown = shown == true
		if previewLayer then tween(previewLayer, { GroupTransparency = previewShown and 0 or HIDDEN_TRANSPARENCY }, .2) end
		renderPreviewChip()
	end
	local function setPreviewDistance(distance)
		previewDistance = distance
		renderPreviewChip()
	end

	local showValueToggle = valuesSection:SettingToggle({
		name = "Show Wood Value", icon = "$", default = true,
		description = "Shows each wood's value in a floating label.",
		callback = function(enabled)
			setPreviewShown(enabled)
			onShowWoodValue(enabled)
		end,
	})
	local valueDistance = valuesSection:SettingSlider({
		name = "Value Distance", icon = "↔", min = 20, max = 500, default = DEFAULT_DISTANCE, step = 1,
		callback = function(distance)
			setPreviewDistance(distance)
			onValueDistance(distance)
		end,
	})

	local refreshButton, refreshing
	refreshButton = valuesSection:Button(REFRESH_TEXT, function()
		onRefreshValues()
		if refreshing then return end
		refreshing = true
		refreshButton:ChangeText("Refreshing...")
		if previewLayer then tween(previewLayer, { GroupTransparency = .8 }, .18) end
		task.wait(.4)
		if previewLayer then tween(previewLayer, { GroupTransparency = previewShown and 0 or HIDDEN_TRANSPARENCY }, .25) end
		refreshButton:ChangeText("Values Refreshed")
		task.wait(.9)
		refreshButton:ChangeText(REFRESH_TEXT)
		refreshing = false
	end)
	makeInteractive(findButton(valuesFrame, REFRESH_TEXT))

	-- Preview area: a small scene with example floating wood value labels (tree class + wood value in dollars).
	if valuesFrame then
		local card = makeCard(valuesFrame, "ValuePreview", 172)
		makeLabel(card, "Caption", "Label Preview", 12, 9, 100, 16, Enum.Font.GothamMedium, 11, WOOD_THEME.muted)

		local chip = Instance.new("Frame")
		chip.Name = "RangeChip"; chip.Parent = card; chip.BorderSizePixel = 0
		chip.BackgroundColor3 = WOOD_THEME.secondary
		chip.Position = UDim2.fromOffset(120, 7); chip.Size = UDim2.fromOffset(84, 20)
		rounded(chip, 10); outlined(chip)
		previewChipText = makeLabel(chip, "Text", "", 0, 0, 84, 20, Enum.Font.GothamBold, 10, WOOD_THEME.purple, Enum.TextXAlignment.Center)

		local scene = Instance.new("Frame")
		scene.Name = "Scene"; scene.Parent = card; scene.BorderSizePixel = 0; scene.ClipsDescendants = true
		scene.BackgroundColor3 = Color3.new(1, 1, 1)
		scene.Position = UDim2.fromOffset(10, 34); scene.Size = UDim2.fromOffset(196, 128)
		rounded(scene, 8); outlined(scene)
		local sky = Instance.new("UIGradient")
		sky.Rotation = 90; sky.Color = ColorSequence.new(WOOD_THEME.main, WOOD_THEME.secondary); sky.Parent = scene

		previewLayer = Instance.new("CanvasGroup")
		previewLayer.Name = "Labels"; previewLayer.Parent = scene
		previewLayer.BackgroundTransparency = 1; previewLayer.BorderSizePixel = 0
		previewLayer.Size = UDim2.fromScale(1, 1)

		local slots = { Vector2.new(6, 6), Vector2.new(104, 14), Vector2.new(20, 66), Vector2.new(106, 74) }
		for index, entry in ipairs(PREVIEW_LABELS) do
			local slot = slots[index]
			if not slot then break end
			-- anchor dot and stem stay put; only the label bobs, so it reads as floating above the wood
			local stem = Instance.new("Frame")
			stem.Name = "Stem"; stem.Parent = previewLayer; stem.BorderSizePixel = 0
			stem.BackgroundColor3 = WOOD_THEME.purple; stem.BackgroundTransparency = .55
			stem.Position = UDim2.fromOffset(slot.X + 41, slot.Y + 34); stem.Size = UDim2.fromOffset(2, 8)
			local dot = Instance.new("Frame")
			dot.Name = "Anchor"; dot.Parent = previewLayer; dot.BorderSizePixel = 0
			dot.BackgroundColor3 = WOOD_THEME.purple
			dot.Position = UDim2.fromOffset(slot.X + 39, slot.Y + 42); dot.Size = UDim2.fromOffset(6, 6)
			rounded(dot, 3)

			local label = Instance.new("Frame")
			label.Name = "WoodValueLabel"; label.Parent = previewLayer; label.BorderSizePixel = 0
			label.BackgroundColor3 = WOOD_THEME.accent
			label.Position = UDim2.fromOffset(slot.X, slot.Y); label.Size = UDim2.fromOffset(84, 34)
			rounded(label, 8)
			local ring = Instance.new("UIStroke")
			ring.Color = WOOD_THEME.purple; ring.Transparency = .55; ring.Thickness = 1; ring.Parent = label
			makeLabel(label, "TreeClass", entry.class, 0, 4, 84, 14, Enum.Font.GothamMedium, 10, WOOD_THEME.muted, Enum.TextXAlignment.Center)
			makeLabel(label, "WoodValue", formatMoney(entry.value), 0, 17, 84, 15, Enum.Font.GothamBold, 13, WOOD_THEME.purple, Enum.TextXAlignment.Center)

			if library.animations ~= false then
				TweenService:Create(label, TweenInfo.new(1.3 + index * .25, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true, index * .15),
					{ Position = UDim2.fromOffset(slot.X, slot.Y - 3) }):Play()
			end
		end
		setPreviewShown(showValueToggle:Get())
		renderPreviewChip()
	end
end

-- Slot tab. UI ONLY: nothing in this block touches the game (no remotes, saving, loading, plot changes, teleporting
-- or game interaction). Every control keeps a local visual state only. Connect the real behaviour later inside the
-- on... functions below; each one is called with the new value or state. Values are also readable from
-- library.flags["Selected Slot"] and library.flags["Plot Color"].
do
	local TweenService = game:GetService("TweenService")
	local slotTab = ui:CreateTab("Slot")

	-- false = clean look that matches the other tabs (plain section titles, single-glyph icons).
	-- true  = emoji in the section titles and stat names.
	local USE_EMOJI_LABELS = false

	-- Same palette as the MANITU library's local `theme` table (the library does not export it).
	local SLOT_THEME = {
		main = Color3.fromRGB(15, 16, 20),
		secondary = Color3.fromRGB(22, 23, 29),
		accent = Color3.fromRGB(28, 29, 37),
		accentsecondary = Color3.fromRGB(43, 43, 56),
		stroke = Color3.fromRGB(48, 49, 61),
		outline = Color3.fromRGB(47, 48, 61),
		textcolor = Color3.fromRGB(234, 233, 242),
		muted = Color3.fromRGB(150, 150, 166),
		purple = Color3.fromRGB(165, 139, 255),
	}

	---------------------------------------------------------------- placeholder data (replace later)
	local TOTAL_SLOTS = 6
	local DEFAULT_SLOT = 1
	local PALETTE_HEIGHT = 114
	local PLOT_COLORS = {
		{ name = "Red", color = Color3.fromRGB(237, 66, 69) },
		{ name = "Orange", color = Color3.fromRGB(249, 138, 50) },
		{ name = "Yellow", color = Color3.fromRGB(250, 204, 60) },
		{ name = "Green", color = Color3.fromRGB(76, 201, 120) },
		{ name = "Blue", color = Color3.fromRGB(66, 135, 245) },
		{ name = "Purple", color = Color3.fromRGB(150, 100, 230) },
		{ name = "Pink", color = Color3.fromRGB(245, 120, 180) },
		{ name = "White", color = Color3.fromRGB(240, 240, 245) },
		{ name = "Grey", color = Color3.fromRGB(130, 132, 145) },
		{ name = "Black", color = Color3.fromRGB(20, 20, 24) },
	}
	local DEFAULT_COLOR_INDEX = 8 -- White
	-- PLACEHOLDER numbers. They are illustrative only and are not read from any plot.
	local PLOT_STATS = {
		{ name = "Axes", emoji = "\u{1FA93}", glyph = "\u{2702}", value = 3 },
		{ name = "Gifts", emoji = "\u{1F381}", glyph = "\u{25C8}", value = 12 },
		{ name = "Wood", emoji = "\u{1F333}", glyph = "\u{25CF}", value = 48 },
		{ name = "1x1 Wood", emoji = "\u{1F4CF}", glyph = "#", value = 120 },
		{ name = "Structures", emoji = "\u{1F3D7}\u{FE0F}", glyph = "\u{2302}", value = 7 },
		{ name = "Decorations", emoji = "\u{1F3A8}", glyph = "\u{263A}", value = 15 },
		{ name = "Vehicles", emoji = "\u{1F697}", glyph = "\u{2192}", value = 2 },
		{ name = "Items", emoji = "\u{1F4E6}", glyph = "\u{25A0}", value = 64 },
	}

	local NEXT_SLOT_TEXT = "Next Slot"
	local CHOOSE_COLOR_TEXT = "Choose Plot Color"
	local APPLY_COLOR_TEXT = "Apply Plot Color"
	local REFRESH_STATS_TEXT = "Refresh Plot Stats"

	local function sectionTitle(emoji, text)
		return USE_EMOJI_LABELS and (emoji .. " " .. text) or text
	end

	---------------------------------------------------------------- callbacks (all empty for now)
	local function onSlotChanged(slot) emit("Slot.SlotChanged", slot) end
	local function onFreeLand() emit("Slot.FreeLand") end
	local function onMaxLand() emit("Slot.MaxLand") end
	local function onSellSoldSign() emit("Slot.SellSoldSign") end
	local function onLoadSlot() emit("Slot.LoadSlot") end
	local function onForceSave() emit("Slot.ForceSave") end
	local function onClearPlotStructures() emit("Slot.ClearPlotStructures") end
	local function onPlotColorSelected(name, color) emit("Slot.PlotColorSelected", name, color) end
	local function onApplyPlotColor(name, color) emit("Slot.ApplyPlotColor", name, color) end
	local function onRefreshPlotStats() emit("Slot.RefreshPlotStats") end

	---------------------------------------------------------------- helpers
	local function getHolder()
		local gui = player:WaitForChild("PlayerGui"):FindFirstChild("MANITU")
		return gui and gui:FindFirstChild("Main") and gui.Main:FindFirstChild("Holder")
	end
	local function rounded(obj, radius)
		local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, radius); c.Parent = obj
	end
	local function outlined(obj)
		local line = Instance.new("UIStroke"); line.Color = SLOT_THEME.outline; line.Thickness = 1; line.Parent = obj
		return line
	end
	local function tween(inst, props, duration, style)
		if library.animations == false then
			for property, value in pairs(props) do inst[property] = value end
			return nil
		end
		local t = TweenService:Create(inst, TweenInfo.new(duration or .18, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
		t:Play()
		return t
	end
	-- The library's CreateSection returns only its control handle, so find the section's frame by its title.
	local function findSectionFrame(title)
		local holder = getHolder()
		if not holder then return nil end
		for _, frame in ipairs(holder:GetChildren()) do
			if frame:IsA("Frame") and frame.Name == "SectionSlot" then
				local heading = frame:FindFirstChildOfClass("TextLabel")
				if heading and heading.Text == "  " .. title then return frame end
			end
		end
		return nil
	end
	local function newSection(title)
		local section = slotTab:CreateSection(title)
		local frame = findSectionFrame(title)
		if not frame then warn("[MANITU Slot] could not find the frame of section '" .. title .. "'; its custom cards are skipped") end
		return section, frame
	end
	local function findButton(frame, text)
		if not frame then return nil end
		for _, child in ipairs(frame:GetChildren()) do
			if child.Name == "Btn" and child:IsA("TextButton") and child.Text == text then return child end
		end
		return nil
	end
	-- The library's Button already gives click feedback (purple flash and a press-and-bounce); this adds hover,
	-- plus an optional "active" look (used while the colour palette is open).
	local function makeInteractive(button)
		if not button then
			warn("[MANITU Slot] a button was not found, so it has no hover effect")
			return nil
		end
		local border = button:FindFirstChildOfClass("UIStroke")
		local hovering, active = false, false
		local function paint()
			local fill, line, text = SLOT_THEME.accent, SLOT_THEME.stroke, SLOT_THEME.textcolor
			if active then
				fill = SLOT_THEME.accent:Lerp(SLOT_THEME.purple, hovering and .26 or .18)
				line = SLOT_THEME.purple
				text = SLOT_THEME.purple
			elseif hovering then
				fill = SLOT_THEME.accentsecondary
				line = SLOT_THEME.purple
			end
			tween(button, { BackgroundColor3 = fill, TextColor3 = text }, .12)
			if border then tween(border, { Color = line }, .12) end
		end
		button.MouseEnter:Connect(function() hovering = true; paint() end)
		button.MouseLeave:Connect(function() hovering = false; paint() end)
		button.MouseButton1Click:Connect(function()
			task.delay(.25, function() -- the library resets the colour after its click flash
				if button.Parent then paint() end
			end)
		end)
		return { SetActive = function(_, value) active = value == true; paint() end }
	end
	local function makeLabel(parent, name, text, x, y, w, h, font, size, color, alignment)
		local label = Instance.new("TextLabel")
		label.Name = name; label.Parent = parent; label.BackgroundTransparency = 1
		label.Position = UDim2.fromOffset(x, y); label.Size = UDim2.fromOffset(w, h)
		label.Font = font; label.TextSize = size; label.TextColor3 = color; label.Text = text
		label.TextXAlignment = alignment or Enum.TextXAlignment.Left
		label.TextTruncate = Enum.TextTruncate.AtEnd
		return label
	end
	local function makeCard(parent, name, height)
		local card = Instance.new("Frame")
		card.Name = name; card.Parent = parent
		card.BackgroundColor3 = SLOT_THEME.accent; card.BorderSizePixel = 0
		card.Size = UDim2.fromOffset(216, height)
		rounded(card, 10); outlined(card)
		return card
	end
	local function makeIconTile(parent, glyph, x, y)
		local tile = Instance.new("Frame")
		tile.Name = "Icon"; tile.Parent = parent; tile.BorderSizePixel = 0
		tile.Position = UDim2.fromOffset(x, y); tile.Size = UDim2.fromOffset(26, 26)
		tile.BackgroundColor3 = SLOT_THEME.accent:Lerp(SLOT_THEME.purple, .2)
		rounded(tile, 8)
		local glyphLabel = Instance.new("TextLabel")
		glyphLabel.Name = "Glyph"; glyphLabel.Parent = tile; glyphLabel.BackgroundTransparency = 1
		glyphLabel.Size = UDim2.fromScale(1, 1); glyphLabel.Font = Enum.Font.GothamBold; glyphLabel.TextSize = 15
		glyphLabel.TextColor3 = SLOT_THEME.purple; glyphLabel.Text = glyph
		return tile
	end
	-- Same look as the SettingSlider track and fill. Returns the fill frame.
	local function makeBar(parent, x, y)
		local track = Instance.new("Frame")
		track.Name = "Bar"; track.Parent = parent; track.BorderSizePixel = 0
		track.BackgroundColor3 = SLOT_THEME.accentsecondary
		track.Position = UDim2.fromOffset(x, y); track.Size = UDim2.fromOffset(192, 8)
		rounded(track, 4)
		local fill = Instance.new("Frame")
		fill.Name = "Fill"; fill.Parent = track; fill.BorderSizePixel = 0
		fill.BackgroundColor3 = SLOT_THEME.purple; fill.Size = UDim2.fromScale(0, 1)
		rounded(fill, 4)
		local gradient = Instance.new("UIGradient")
		gradient.Color = ColorSequence.new(SLOT_THEME.purple:Lerp(SLOT_THEME.accent, .45), SLOT_THEME.purple)
		gradient.Parent = fill
		return fill
	end

	---------------------------------------------------------------- SLOT SELECTOR
	local selectedSlot = DEFAULT_SLOT
	local slotValue, slotCount, slotFill
	local function renderSlot(animated)
		if not slotValue then return end
		slotValue.Text = "Slot " .. selectedSlot
		slotCount.Text = selectedSlot .. " / " .. TOTAL_SLOTS
		local size = UDim2.fromScale(selectedSlot / TOTAL_SLOTS, 1)
		if animated then
			tween(slotFill, { Size = size }, .3, Enum.EasingStyle.Quad)
			slotValue.TextColor3 = SLOT_THEME.purple
			tween(slotValue, { TextColor3 = SLOT_THEME.textcolor }, .35)
		else
			slotFill.Size = size
		end
		library.flags["Selected Slot"] = selectedSlot
	end

	local slotSection, slotFrame = newSection(sectionTitle("\u{1F4BE}", "Slot Selector"))
	if slotFrame then
		local card = makeCard(slotFrame, "SlotCard", 76)
		makeIconTile(card, "#", 10, 10)
		makeLabel(card, "Caption", "Selected Slot", 44, 8, 100, 14, Enum.Font.GothamMedium, 11, SLOT_THEME.muted)
		slotValue = makeLabel(card, "Value", "", 44, 24, 100, 20, Enum.Font.GothamBold, 13, SLOT_THEME.textcolor)
		slotCount = makeLabel(card, "Count", "", 120, 16, 86, 20, Enum.Font.GothamBold, 12, SLOT_THEME.purple, Enum.TextXAlignment.Right)
		slotFill = makeBar(card, 12, 56)
		renderSlot(false)
	end
	slotSection:Button(NEXT_SLOT_TEXT, function()
		selectedSlot = selectedSlot % TOTAL_SLOTS + 1
		renderSlot(true)
		onSlotChanged(selectedSlot)
	end)
	makeInteractive(findButton(slotFrame, NEXT_SLOT_TEXT))

	---------------------------------------------------------------- PLOT ACTIONS
	local actionSection, actionFrame = newSection(sectionTitle("\u{1F3E1}", "Plot Actions"))
	local actionButtons = {
		{ text = "Free Land", callback = function() onFreeLand() end },
		{ text = "Max Land", callback = function() onMaxLand() end },
		{ text = "Sell Sold Sign", callback = function() onSellSoldSign() end },
		{ text = "Load Slot", callback = function() onLoadSlot() end },
		{ text = "Force Save", callback = function() onForceSave() end },
	}
	for _, def in ipairs(actionButtons) do
		actionSection:Button(def.text, def.callback)
		makeInteractive(findButton(actionFrame, def.text))
	end

	---------------------------------------------------------------- PLOT MANAGEMENT
	local manageSection, manageFrame = newSection(sectionTitle("\u{1F3D7}\u{FE0F}", "Plot Management"))
	local CLEAR_TEXT = "Clear Plot Structures"
	manageSection:Button(CLEAR_TEXT, function() onClearPlotStructures() end)
	makeInteractive(findButton(manageFrame, CLEAR_TEXT))

	---------------------------------------------------------------- PLOT COLOR
	local selectedIndex, appliedIndex = DEFAULT_COLOR_INDEX, nil
	local colorChip, colorChipStroke, colorName, colorTag
	local paletteCard, chooseHover
	local swatches = {}
	local paletteOpen, paletteToken = false, 0

	local function renderColor()
		local entry = PLOT_COLORS[selectedIndex]
		if colorName then
			colorName.Text = entry.name
			tween(colorChip, { BackgroundColor3 = entry.color }, .18)
			local applied = appliedIndex == selectedIndex
			colorTag.Text = applied and "Applied" or "Not applied"
			tween(colorTag, { TextColor3 = applied and SLOT_THEME.purple or SLOT_THEME.muted }, .15)
		end
		for index, swatch in ipairs(swatches) do
			local picked = index == selectedIndex
			swatch.stroke.Thickness = picked and 2 or 1
			tween(swatch.stroke, { Color = picked and SLOT_THEME.purple or SLOT_THEME.outline }, .12)
		end
		library.flags["Plot Color"] = entry.name
	end

	local function setPalette(open)
		if not paletteCard then return end
		paletteOpen = open
		paletteToken += 1
		local token = paletteToken
		if chooseHover then chooseHover:SetActive(open) end
		if open then
			paletteCard.Visible = true
			tween(paletteCard, { Size = UDim2.fromOffset(216, PALETTE_HEIGHT) }, .22)
		else
			local closing = tween(paletteCard, { Size = UDim2.fromOffset(216, 0) }, .18)
			if closing then
				closing.Completed:Connect(function()
					if token == paletteToken and not paletteOpen then paletteCard.Visible = false end
				end)
			else
				paletteCard.Visible = false
			end
		end
	end

	local colorSection, colorFrame = newSection(sectionTitle("\u{1F3A8}", "Plot Color"))
	if colorFrame then
		local summary = makeCard(colorFrame, "PlotColorSummary", 60)
		colorChip = Instance.new("Frame")
		colorChip.Name = "Preview"; colorChip.Parent = summary; colorChip.BorderSizePixel = 0
		colorChip.Position = UDim2.fromOffset(12, 12); colorChip.Size = UDim2.fromOffset(36, 36)
		colorChip.BackgroundColor3 = PLOT_COLORS[selectedIndex].color
		rounded(colorChip, 8)
		colorChipStroke = outlined(colorChip)
		makeLabel(summary, "Caption", "Selected Color", 58, 10, 100, 14, Enum.Font.GothamMedium, 11, SLOT_THEME.muted)
		colorName = makeLabel(summary, "Name", "", 58, 26, 80, 20, Enum.Font.GothamBold, 13, SLOT_THEME.textcolor)
		colorTag = makeLabel(summary, "Tag", "", 126, 10, 80, 14, Enum.Font.GothamBold, 10, SLOT_THEME.muted, Enum.TextXAlignment.Right)
	end

	colorSection:Button(CHOOSE_COLOR_TEXT, function() setPalette(not paletteOpen) end)

	if colorFrame then
		paletteCard = makeCard(colorFrame, "PlotColorPalette", PALETTE_HEIGHT)
		paletteCard.ClipsDescendants = true
		makeLabel(paletteCard, "Caption", "Preset Colors", 12, 9, 120, 14, Enum.Font.GothamMedium, 11, SLOT_THEME.muted)
		local grid = Instance.new("Frame")
		grid.Name = "Grid"; grid.Parent = paletteCard; grid.BackgroundTransparency = 1; grid.BorderSizePixel = 0
		grid.Position = UDim2.fromOffset(7, 28); grid.Size = UDim2.fromOffset(202, 76)
		local gridLayout = Instance.new("UIGridLayout")
		gridLayout.CellSize = UDim2.fromOffset(34, 34); gridLayout.CellPadding = UDim2.fromOffset(8, 8)
		gridLayout.SortOrder = Enum.SortOrder.LayoutOrder; gridLayout.Parent = grid
		for index, entry in ipairs(PLOT_COLORS) do
			local swatch = Instance.new("TextButton")
			swatch.Name = entry.name; swatch.Parent = grid; swatch.LayoutOrder = index
			swatch.AutoButtonColor = false; swatch.Text = ""; swatch.BorderSizePixel = 0
			swatch.BackgroundColor3 = entry.color
			rounded(swatch, 8)
			local stroke = outlined(swatch)
			stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border -- a stroke on a TextButton defaults to outlining its text
			swatches[index] = { button = swatch, stroke = stroke }
			swatch.MouseEnter:Connect(function()
				if index ~= selectedIndex then tween(stroke, { Color = SLOT_THEME.muted }, .1) end
			end)
			swatch.MouseLeave:Connect(function()
				if index ~= selectedIndex then tween(stroke, { Color = SLOT_THEME.outline }, .1) end
			end)
			swatch.Activated:Connect(function() -- mouse and touch
				selectedIndex = index
				renderColor()
				onPlotColorSelected(entry.name, entry.color)
				setPalette(false)
			end)
		end
		paletteCard.Size = UDim2.fromOffset(216, 0)
		paletteCard.Visible = false
	end

	colorSection:Button(APPLY_COLOR_TEXT, function()
		appliedIndex = selectedIndex
		renderColor()
		if colorChipStroke then -- preview-only feedback: the chip outline pulses purple
			colorChipStroke.Color = SLOT_THEME.purple; colorChipStroke.Thickness = 3
			tween(colorChipStroke, { Color = SLOT_THEME.outline, Thickness = 1 }, .6)
		end
		local entry = PLOT_COLORS[selectedIndex]
		onApplyPlotColor(entry.name, entry.color)
	end)
	chooseHover = makeInteractive(findButton(colorFrame, CHOOSE_COLOR_TEXT))
	makeInteractive(findButton(colorFrame, APPLY_COLOR_TEXT))
	renderColor()

	---------------------------------------------------------------- PLOT STATS
	local statsSection, statsFrame = newSection(sectionTitle("\u{1F4CA}", "Plot Stats"))
	local statCells = {}
	if statsFrame then
		local card = makeCard(statsFrame, "PlotStats", 230)
		makeLabel(card, "Caption", "Placeholder values", 12, 9, 160, 14, Enum.Font.GothamMedium, 11, SLOT_THEME.muted)
		local grid = Instance.new("Frame")
		grid.Name = "Grid"; grid.Parent = card; grid.BackgroundTransparency = 1; grid.BorderSizePixel = 0
		grid.Position = UDim2.fromOffset(6, 28); grid.Size = UDim2.fromOffset(204, 192)
		local gridLayout = Instance.new("UIGridLayout")
		gridLayout.CellSize = UDim2.fromOffset(98, 42); gridLayout.CellPadding = UDim2.fromOffset(8, 8)
		gridLayout.SortOrder = Enum.SortOrder.LayoutOrder; gridLayout.Parent = grid
		for index, stat in ipairs(PLOT_STATS) do
			local cell = Instance.new("Frame")
			cell.Name = "Stat"; cell.Parent = grid; cell.LayoutOrder = index; cell.BorderSizePixel = 0
			cell.BackgroundColor3 = SLOT_THEME.secondary
			rounded(cell, 8); outlined(cell)
			local nameText = USE_EMOJI_LABELS and (stat.emoji .. " " .. stat.name) or stat.name
			makeLabel(cell, "Name", nameText, 8, 5, USE_EMOJI_LABELS and 82 or 66, 14, Enum.Font.GothamMedium, 10, SLOT_THEME.muted)
			if not USE_EMOJI_LABELS then
				makeLabel(cell, "Glyph", stat.glyph, 76, 4, 16, 16, Enum.Font.GothamBold, 12, SLOT_THEME.purple, Enum.TextXAlignment.Center)
			end
			local valueLabel = makeLabel(cell, "Value", tostring(stat.value), 8, 20, 82, 18, Enum.Font.GothamBold, 14, SLOT_THEME.textcolor)
			statCells[index] = { value = valueLabel, target = stat.value }
		end
	end

	UI.Display.PlotStat = function(name, value)
	for index, stat in ipairs(PLOT_STATS) do
		local cell = statCells[index]
		if cell and stat.name == name then cell.target = value; cell.value.Text = tostring(value) end
	end
end
local refreshingStats = false
	local refreshButton
	refreshButton = statsSection:Button(REFRESH_STATS_TEXT, function()
		onRefreshPlotStats()
if connected("Slot.RefreshPlotStats") then return end
		if refreshingStats then return end
		refreshingStats = true
		refreshButton:ChangeText("Refreshing...")
		-- Visual refresh only: the placeholder numbers count up again from zero.
		local steps = library.animations == false and 1 or 12
		for step = 1, steps do
			for _, cell in ipairs(statCells) do
				if cell.value.Parent then cell.value.Text = tostring(math.floor(cell.target * step / steps + .5)) end
			end
			if steps > 1 then task.wait(.04) end
		end
		refreshButton:ChangeText("Stats Refreshed")
		task.wait(.9)
		refreshButton:ChangeText(REFRESH_STATS_TEXT)
		refreshingStats = false
	end)
	makeInteractive(findButton(statsFrame, REFRESH_STATS_TEXT))
end

-- Dupe, Item, Sorter, Autobuy, Build, Vehicle and Settings tabs. UI ONLY: nothing below touches the game.
-- Only the Item tab has content so far; the other new tabs are empty pages with a sidebar icon.
do
	-- Sidebar icons for the new tabs: drawn with frames (no image assets), kept in the same colour as the
	-- library's other tab icons (the library recolours Icon.ImageColor3 on selection), like the Teleport pin above.
	-- draw(shape) receives shape(x, y, w, h, opts) in a 20 x 20 space. opts: radius (px), round (circle),
	-- outline (stroke thickness instead of a fill), alpha (fill transparency), center + rotation (degrees).
	local function applyDrawnIcon(tabName, draw)
		local gui = player:WaitForChild("PlayerGui"):FindFirstChild("MANITU")
		local icon
		if gui then
			for _, d in ipairs(gui:GetDescendants()) do
				if d:IsA("TextButton") and d.Name == tabName and d:FindFirstChild("TabBtnLayout") then
					icon = d:FindFirstChild("Icon")
					break
				end
			end
		end
		if not (icon and icon:IsA("ImageLabel")) then
			warn("[MANITU] could not find the sidebar icon of tab '" .. tabName .. "'; keeping the default icon")
			return
		end
		icon.Image = ""
		local painters = {}
		local function shape(x, y, w, h, opts)
			opts = opts or {}
			local part = Instance.new("Frame")
			part.Name = "IconPart"; part.BorderSizePixel = 0; part.BackgroundTransparency = 1
			part.Size = UDim2.fromOffset(w, h); part.Position = UDim2.fromOffset(x, y)
			if opts.center then part.AnchorPoint = Vector2.new(.5, .5) end
			part.Rotation = opts.rotation or 0
			part.ZIndex = icon.ZIndex
			part.Parent = icon
			if opts.round or opts.radius then
				local corner = Instance.new("UICorner")
				corner.CornerRadius = opts.round and UDim.new(.5, 0) or UDim.new(0, opts.radius)
				corner.Parent = part
			end
			if opts.outline then
				local ring = Instance.new("UIStroke")
				ring.Thickness = opts.outline; ring.Parent = part
				painters[#painters + 1] = function(color) ring.Color = color end
			else
				part.BackgroundTransparency = opts.alpha or 0
				painters[#painters + 1] = function(color) part.BackgroundColor3 = color end
			end
		end
		draw(shape)
		local function recolour()
			for _, paint in ipairs(painters) do paint(icon.ImageColor3) end
		end
		recolour()
		icon:GetPropertyChangedSignal("ImageColor3"):Connect(recolour)
	end

	local ICONS = {
		-- two overlapping sheets
		Dupe = function(shape)
			shape(7, 2, 10, 10, { radius = 2, alpha = .55 })
			shape(3, 8, 10, 10, { radius = 2 })
		end,
		-- a box: lid, hollow body and a handle slot
		Item = function(shape)
			shape(2, 3, 16, 5, { radius = 2 })
			shape(4, 9, 12, 7, { outline = 2, radius = 1 })
			shape(8, 11, 4, 2, { radius = 1 })
		end,
		-- three bars getting shorter
		Sorter = function(shape)
			shape(2, 4, 16, 3, { radius = 1 })
			shape(2, 9, 11, 3, { radius = 1 })
			shape(2, 14, 6, 3, { radius = 1 })
		end,
		-- a shopping cart: handle, basket and two wheels
		Autobuy = function(shape)
			shape(1, 3, 4, 2, { radius = 1 })
			shape(4, 5, 14, 8, { radius = 2, alpha = .15 })
			shape(6, 15, 3, 3, { round = true })
			shape(13, 15, 3, 3, { round = true })
		end,
		-- a hammer, tilted 45 degrees
		Build = function(shape)
			shape(9.5, 11.5, 3, 14, { center = true, rotation = 45, radius = 1 })
			shape(14.5, 6.5, 9, 4, { center = true, rotation = 45, radius = 2 })
		end,
		-- a car from the side: body, cabin and two wheels
		Vehicle = function(shape)
			shape(2, 9, 16, 5, { radius = 2 })
			shape(5, 5, 10, 5, { radius = 2, alpha = .4 })
			shape(4, 13, 4, 4, { round = true })
			shape(12, 13, 4, 4, { round = true })
		end,
		-- a gear: ring with eight teeth
		Settings = function(shape)
			shape(7, 7, 6, 6, { outline = 2, round = true })
			for i = 0, 7 do
				local angle = math.rad(i * 45)
				shape(10 + math.sin(angle) * 6.8, 10 - math.cos(angle) * 6.8, 3, 4, { center = true, rotation = i * 45, radius = 1 })
			end
		end,
	}

	ui:CreateTab("Dupe")
	applyDrawnIcon("Dupe", ICONS.Dupe)

	-- Item tab. UI ONLY: nothing in this block touches the game (no item selection, group detection, teleporting,
	-- dragging, remotes, highlights, SelectionBoxes or workspace access). Every control keeps a local visual state only.
	-- Connect the real behaviour later inside the on... functions below; each one is called with the new value or
	-- state. Values are also readable from library.flags["Lasso Selection"], library.flags["Click Selection"],
	-- library.flags["Group Selection"], library.flags["Teleport Speed"], library.flags["Selected Items"] and
	-- library.flags["Selection Mode"].
	do
		local TweenService = game:GetService("TweenService")
		local itemTab = ui:CreateTab("Item")
		applyDrawnIcon("Item", ICONS.Item)

		-- Same palette as the MANITU library's local `theme` table (the library does not export it), plus the amber
		-- tone the library already uses for its key badge.
		local ITEM_THEME = {
			main = Color3.fromRGB(15, 16, 20),
			secondary = Color3.fromRGB(22, 23, 29),
			accent = Color3.fromRGB(28, 29, 37),
			accentsecondary = Color3.fromRGB(43, 43, 56),
			stroke = Color3.fromRGB(48, 49, 61),
			outline = Color3.fromRGB(47, 48, 61),
			textcolor = Color3.fromRGB(234, 233, 242),
			muted = Color3.fromRGB(150, 150, 166),
			purple = Color3.fromRGB(165, 139, 255),
			amber = Color3.fromRGB(255, 196, 84),
		}

		---------------------------------------------------------------- placeholder data (replace later)
		local DEFAULT_TELEPORT_SPEED = 3
		local TILE_COUNT = 6 -- placeholder items in the preview; the selected count can only reach this number
		local TILES_PER_GROUP = 3 -- one row of the preview is one group
		local TELEPORT_ITEMS_TEXT = "Teleport Items"
		local DESELECT_ALL_TEXT = "Deselect All"

		---------------------------------------------------------------- callbacks (all empty for now)
		local function onLassoToggled(enabled) emit("Item.LassoToggled", enabled) end
		local function onClickToggled(enabled) emit("Item.ClickToggled", enabled) end
		local function onGroupToggled(enabled) emit("Item.GroupToggled", enabled) end
		local function onTeleportSpeedChanged(speed) emit("Item.TeleportSpeedChanged", speed) end
		local function onTeleportItems() emit("Item.TeleportItems") end
		local function onDeselectAll() emit("Item.DeselectAll") end

		---------------------------------------------------------------- helpers
		local function getHolder()
			local gui = player:WaitForChild("PlayerGui"):FindFirstChild("MANITU")
			return gui and gui:FindFirstChild("Main") and gui.Main:FindFirstChild("Holder")
		end
		local function rounded(obj, radius)
			local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, radius); c.Parent = obj
		end
		local function outlined(obj)
			local line = Instance.new("UIStroke"); line.Color = ITEM_THEME.outline; line.Thickness = 1; line.Parent = obj
			return line
		end
		local function tween(inst, props, duration, style)
			if library.animations == false then
				for property, value in pairs(props) do inst[property] = value end
				return nil
			end
			local t = TweenService:Create(inst, TweenInfo.new(duration or .18, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
			t:Play()
			return t
		end
		-- While the tab is being built every change is applied instantly; after that it is tweened.
		local booting = true
		local function paint(inst, props, duration)
			if booting then
				for property, value in pairs(props) do inst[property] = value end
			else
				tween(inst, props, duration)
			end
		end
		-- The library's CreateSection returns only its control handle, so find the section's frame by its title.
		local function findSectionFrame(title)
			local holder = getHolder()
			if not holder then return nil end
			for _, frame in ipairs(holder:GetChildren()) do
				if frame:IsA("Frame") and frame.Name == "SectionItem" then
					local heading = frame:FindFirstChildOfClass("TextLabel")
					if heading and heading.Text == "  " .. title then return frame end
				end
			end
			return nil
		end
		local function newSection(title)
			local section = itemTab:CreateSection(title)
			local frame = findSectionFrame(title)
			if not frame then warn("[MANITU Item] could not find the frame of section '" .. title .. "'; its custom cards are skipped") end
			return section, frame
		end
		local function findButton(frame, text)
			if not frame then return nil end
			for _, child in ipairs(frame:GetChildren()) do
				if child.Name == "Btn" and child:IsA("TextButton") and child.Text == text then return child end
			end
			return nil
		end
		-- The library's Button already gives click feedback (purple flash and a press-and-bounce); this adds hover.
		local function makeInteractive(button)
			if not button then
				warn("[MANITU Item] a button was not found, so it has no hover effect")
				return nil
			end
			local border = button:FindFirstChildOfClass("UIStroke")
			local hovering = false
			local function repaint()
				local fill, line = ITEM_THEME.accent, ITEM_THEME.stroke
				if hovering then
					fill = ITEM_THEME.accentsecondary
					line = ITEM_THEME.purple
				end
				tween(button, { BackgroundColor3 = fill }, .12)
				if border then tween(border, { Color = line }, .12) end
			end
			button.MouseEnter:Connect(function() hovering = true; repaint() end)
			button.MouseLeave:Connect(function() hovering = false; repaint() end)
			button.MouseButton1Click:Connect(function()
				task.delay(.25, function() -- the library resets the colour after its click flash
					if button.Parent then repaint() end
				end)
			end)
			return button
		end
		local function makeLabel(parent, name, text, x, y, w, h, font, size, color, alignment)
			local label = Instance.new("TextLabel")
			label.Name = name; label.Parent = parent; label.BackgroundTransparency = 1
			label.Position = UDim2.fromOffset(x, y); label.Size = UDim2.fromOffset(w, h)
			label.Font = font; label.TextSize = size; label.TextColor3 = color; label.Text = text
			label.TextXAlignment = alignment or Enum.TextXAlignment.Left
			label.TextTruncate = Enum.TextTruncate.AtEnd
			return label
		end
		local function makeCard(parent, name, height)
			local card = Instance.new("Frame")
			card.Name = name; card.Parent = parent
			card.BackgroundColor3 = ITEM_THEME.accent; card.BorderSizePixel = 0
			card.Size = UDim2.fromOffset(216, height)
			rounded(card, 10); outlined(card)
			return card
		end
		local function makeIconTile(parent, glyph, x, y)
			local tile = Instance.new("Frame")
			tile.Name = "Icon"; tile.Parent = parent; tile.BorderSizePixel = 0
			tile.Position = UDim2.fromOffset(x, y); tile.Size = UDim2.fromOffset(26, 26)
			tile.BackgroundColor3 = ITEM_THEME.accent:Lerp(ITEM_THEME.purple, .2)
			rounded(tile, 8)
			local glyphLabel = Instance.new("TextLabel")
			glyphLabel.Name = "Glyph"; glyphLabel.Parent = tile; glyphLabel.BackgroundTransparency = 1
			glyphLabel.Size = UDim2.fromScale(1, 1); glyphLabel.Font = Enum.Font.GothamBold; glyphLabel.TextSize = 15
			glyphLabel.TextColor3 = ITEM_THEME.purple; glyphLabel.Text = glyph
			return tile
		end
		-- Compact status row: a caption and an ON / OFF pill (purple when ON, muted grey when OFF).
		-- Returns a setter: setState(true / false).
		local function makeStateRow(parent, name, caption)
			local row = makeCard(parent, name, 34)
			makeLabel(row, "Caption", caption, 12, 0, 130, 34, Enum.Font.GothamMedium, 12, ITEM_THEME.textcolor)
			local pill = Instance.new("Frame")
			pill.Name = "Pill"; pill.Parent = row; pill.BorderSizePixel = 0
			pill.Position = UDim2.fromOffset(154, 7); pill.Size = UDim2.fromOffset(50, 20)
			pill.BackgroundColor3 = ITEM_THEME.secondary
			rounded(pill, 10)
			local pillStroke = outlined(pill)
			local pillText = makeLabel(pill, "State", "OFF", 0, 0, 50, 20, Enum.Font.GothamBold, 10, ITEM_THEME.muted, Enum.TextXAlignment.Center)
			return function(on)
				pillText.Text = on and "ON" or "OFF"
				paint(pill, { BackgroundColor3 = on and ITEM_THEME.accent:Lerp(ITEM_THEME.purple, .25) or ITEM_THEME.secondary }, .15)
				paint(pillStroke, { Color = on and ITEM_THEME.purple or ITEM_THEME.outline }, .15)
				paint(pillText, { TextColor3 = on and ITEM_THEME.purple or ITEM_THEME.muted }, .15)
			end
		end

		---------------------------------------------------------------- local UI state (nothing here reads or changes the game)
		local modes = { Lasso = false, Click = false, Group = false }
		local selected = {} -- [tile index] = true, for the placeholder items in the preview
		local render -- redraws every indicator from the state above; assigned at the end

		local function modeText()
			local parts = {}
			if modes.Lasso then parts[#parts + 1] = "Lasso" end
			if modes.Click then parts[#parts + 1] = "Click" end
			if modes.Group then parts[#parts + 1] = "Group" end
			return #parts == 0 and "None" or table.concat(parts, " + ")
		end

		-- Indicators filled in by the sections below.
		local modeDot, modeValue, modePulse
		local countValue, modeCardValue
		local setGroupRow, setLassoRow, setClickRow
		local chipText, lassoBox, lassoStroke, lassoHandles, lassoPulse
		local tiles = {}

		---------------------------------------------------------------- SELECTION
		local selectionSection, selectionFrame = newSection("Selection")
		selectionSection:SettingToggle({
			name = "Lasso Selection", icon = "\u{25CC}",
			description = "Drag a box around items to select them.",
			callback = function(enabled) modes.Lasso = enabled; render(); onLassoToggled(enabled) end,
		})
		selectionSection:SettingToggle({
			name = "Click Selection", icon = "\u{2196}",
			description = "Click an item to select it.",
			callback = function(enabled) modes.Click = enabled; render(); onClickToggled(enabled) end,
		})
		selectionSection:SettingToggle({
			name = "Group Selection", icon = "\u{25A6}",
			description = "Select a whole group of items at once.",
			callback = function(enabled) modes.Group = enabled; render(); onGroupToggled(enabled) end,
		})
		if selectionFrame then -- small status indicator: a dot (pulses while a mode is on) and the current mode
			local card = makeCard(selectionFrame, "SelectionModeIndicator", 36)
			modeDot = Instance.new("Frame")
			modeDot.Name = "Dot"; modeDot.Parent = card; modeDot.BorderSizePixel = 0
			modeDot.Position = UDim2.fromOffset(14, 14); modeDot.Size = UDim2.fromOffset(8, 8)
			modeDot.BackgroundColor3 = ITEM_THEME.muted
			rounded(modeDot, 4)
			makeLabel(card, "Caption", "Mode", 30, 0, 50, 36, Enum.Font.GothamMedium, 11, ITEM_THEME.muted)
			modeValue = makeLabel(card, "Value", "None", 70, 0, 136, 36, Enum.Font.GothamBold, 12, ITEM_THEME.muted, Enum.TextXAlignment.Right)
		end

		---------------------------------------------------------------- ACTIONS
		local actionSection, actionFrame = newSection("Actions")
		actionSection:SettingSlider({
			name = "Teleport Speed", icon = "\u{00BB}", min = 1, max = 10, default = DEFAULT_TELEPORT_SPEED, step = 1,
			callback = function(speed) onTeleportSpeedChanged(speed) end,
		})

		local teleporting = false
		local teleportButton
		teleportButton = actionSection:Button(TELEPORT_ITEMS_TEXT, function()
			onTeleportItems()
			if teleporting then return end
			teleporting = true
			teleportButton:ChangeText("Teleport Triggered") -- visual feedback only; nothing is moved
			task.wait(.9)
			teleportButton:ChangeText(TELEPORT_ITEMS_TEXT)
			teleporting = false
		end)
		actionSection:Button(DESELECT_ALL_TEXT, function()
			table.clear(selected)
			render()
			onDeselectAll()
		end)
		makeInteractive(findButton(actionFrame, TELEPORT_ITEMS_TEXT))
		makeInteractive(findButton(actionFrame, DESELECT_ALL_TEXT))

		---------------------------------------------------------------- SELECTION STATUS
		local statusSection, statusFrame = newSection("Selection Status")
		if statusFrame then
			local countCard = makeCard(statusFrame, "SelectedItemsCard", 52)
			makeIconTile(countCard, "#", 10, 13)
			makeLabel(countCard, "Caption", "Selected Items", 44, 8, 162, 14, Enum.Font.GothamMedium, 11, ITEM_THEME.muted)
			countValue = makeLabel(countCard, "Value", "0", 44, 24, 162, 20, Enum.Font.GothamBold, 13, ITEM_THEME.textcolor)

			local modeCard = makeCard(statusFrame, "SelectionModeCard", 52)
			makeIconTile(modeCard, "\u{25C8}", 10, 13)
			makeLabel(modeCard, "Caption", "Selection Mode", 44, 8, 162, 14, Enum.Font.GothamMedium, 11, ITEM_THEME.muted)
			modeCardValue = makeLabel(modeCard, "Value", "None", 44, 24, 162, 20, Enum.Font.GothamBold, 13, ITEM_THEME.textcolor)

			setGroupRow = makeStateRow(statusFrame, "GroupSelectionRow", "Group Selection")
			setLassoRow = makeStateRow(statusFrame, "LassoSelectionRow", "Lasso Selection")
			setClickRow = makeStateRow(statusFrame, "ClickSelectionRow", "Click Selection")
		end

		---------------------------------------------------------------- LASSO PREVIEW
		-- A small demo area. The rectangle only illustrates the lasso mode: it is drawn inside this card, detects nothing
		-- and never touches the game. The placeholder items can be clicked while a selection mode is on, so the
		-- selected-item counter has something to count (Group Selection picks a whole row at once).
		local previewSection, previewFrame = newSection("Lasso Preview")
		local hintToken = 0
		local function renderChip()
			if not chipText then return end
			chipText.Text = modes.Lasso and "Lasso ON" or "Lasso OFF"
			paint(chipText, { TextColor3 = modes.Lasso and ITEM_THEME.purple or ITEM_THEME.muted }, .15)
		end
		local function showHint()
			if not chipText then return end
			hintToken += 1
			local token = hintToken
			chipText.Text = "Pick a mode"
			tween(chipText, { TextColor3 = ITEM_THEME.amber }, .12)
			task.delay(1.4, function()
				if token == hintToken and chipText.Parent then renderChip() end
			end)
		end
		local function onTileActivated(index)
			if not (modes.Lasso or modes.Click or modes.Group) then showHint(); return end
			if modes.Group then
				local first = math.floor((index - 1) / TILES_PER_GROUP) * TILES_PER_GROUP + 1
				local allSelected = true
				for i = first, first + TILES_PER_GROUP - 1 do
					if not selected[i] then allSelected = false end
				end
				for i = first, first + TILES_PER_GROUP - 1 do
					selected[i] = (not allSelected) or nil
				end
			else
				selected[index] = (not selected[index]) or nil
			end
			render()
		end

		if previewFrame then
			local card = makeCard(previewFrame, "LassoPreview", 206)
			makeLabel(card, "Caption", "Selection Box", 12, 9, 100, 16, Enum.Font.GothamMedium, 11, ITEM_THEME.muted)

			local chip = Instance.new("Frame")
			chip.Name = "LassoChip"; chip.Parent = card; chip.BorderSizePixel = 0
			chip.BackgroundColor3 = ITEM_THEME.secondary
			chip.Position = UDim2.fromOffset(120, 7); chip.Size = UDim2.fromOffset(84, 20)
			rounded(chip, 10); outlined(chip)
			chipText = makeLabel(chip, "Text", "", 0, 0, 84, 20, Enum.Font.GothamBold, 10, ITEM_THEME.muted, Enum.TextXAlignment.Center)

			local scene = Instance.new("Frame")
			scene.Name = "Scene"; scene.Parent = card; scene.BorderSizePixel = 0; scene.ClipsDescendants = true
			scene.BackgroundColor3 = Color3.new(1, 1, 1)
			scene.Position = UDim2.fromOffset(10, 34); scene.Size = UDim2.fromOffset(196, 112)
			rounded(scene, 8); outlined(scene)
			local sky = Instance.new("UIGradient")
			sky.Rotation = 90; sky.Color = ColorSequence.new(ITEM_THEME.main, ITEM_THEME.secondary); sky.Parent = scene

			for index = 1, TILE_COUNT do
				local column = (index - 1) % TILES_PER_GROUP
				local row = math.floor((index - 1) / TILES_PER_GROUP)
				local tile = Instance.new("TextButton")
				tile.Name = "Item" .. index; tile.Parent = scene
				tile.AutoButtonColor = false; tile.BorderSizePixel = 0
				tile.Font = Enum.Font.GothamMedium; tile.TextSize = 10; tile.TextColor3 = ITEM_THEME.muted
				tile.Text = "Item " .. index
				tile.BackgroundColor3 = ITEM_THEME.accent
				tile.Position = UDim2.fromOffset(10 + column * 62, 14 + row * 48); tile.Size = UDim2.fromOffset(50, 36)
				rounded(tile, 8)
				local stroke = outlined(tile)
				stroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border -- a stroke on a TextButton defaults to outlining its text
				tiles[index] = { button = tile, stroke = stroke }
				tile.MouseEnter:Connect(function()
					if not selected[index] then tween(stroke, { Color = ITEM_THEME.muted }, .1) end
				end)
				tile.MouseLeave:Connect(function()
					if not selected[index] then tween(stroke, { Color = ITEM_THEME.outline }, .1) end
				end)
				tile.Activated:Connect(function() onTileActivated(index) end) -- mouse and touch
			end

			-- The rectangle: thin purple outline, subtle transparent fill, four small corner handles. It sits above the
			-- items but does not take input (Active stays false), so the items underneath can still be clicked.
			lassoBox = Instance.new("Frame")
			lassoBox.Name = "LassoBox"; lassoBox.Parent = scene; lassoBox.BorderSizePixel = 0; lassoBox.Active = false
			lassoBox.BackgroundColor3 = ITEM_THEME.purple; lassoBox.BackgroundTransparency = .96
			lassoBox.Position = UDim2.fromOffset(4, 8); lassoBox.Size = UDim2.fromOffset(124, 96)
			rounded(lassoBox, 4)
			lassoStroke = Instance.new("UIStroke")
			lassoStroke.Color = ITEM_THEME.purple; lassoStroke.Thickness = 1; lassoStroke.Transparency = .75; lassoStroke.Parent = lassoBox
			lassoHandles = {}
			for _, corner in ipairs({ { 0, 0 }, { 1, 0 }, { 0, 1 }, { 1, 1 } }) do
				local handle = Instance.new("Frame")
				handle.Name = "Handle"; handle.Parent = lassoBox; handle.BorderSizePixel = 0; handle.Active = false
				handle.BackgroundColor3 = ITEM_THEME.purple; handle.BackgroundTransparency = .8
				handle.Position = UDim2.new(corner[1], -3, corner[2], -3); handle.Size = UDim2.fromOffset(6, 6)
				rounded(handle, 2)
				lassoHandles[#lassoHandles + 1] = handle
			end

			local note = makeLabel(card, "Note", "This box represents Lasso Selection mode: drag a rectangle around items. Visual only.", 12, 152, 192, 46, Enum.Font.GothamMedium, 11, ITEM_THEME.muted)
			note.TextWrapped = true; note.TextTruncate = Enum.TextTruncate.None; note.TextYAlignment = Enum.TextYAlignment.Top
		end

		local function renderLasso()
			if not lassoBox then return end
			local on = modes.Lasso
			if lassoPulse then lassoPulse:Cancel(); lassoPulse = nil end
			paint(lassoStroke, { Transparency = on and 0 or .75 }, .2)
			for _, handle in ipairs(lassoHandles) do paint(handle, { BackgroundTransparency = on and 0 or .8 }, .2) end
			if on and library.animations ~= false and not booting then
				lassoBox.BackgroundTransparency = .9
				lassoPulse = TweenService:Create(lassoBox, TweenInfo.new(.9, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = .8 })
				lassoPulse:Play()
			else
				paint(lassoBox, { BackgroundTransparency = on and .86 or .96 }, .2)
			end
		end
		local function renderTiles()
			for index, entry in ipairs(tiles) do
				local picked = selected[index] == true
				paint(entry.button, {
					BackgroundColor3 = picked and ITEM_THEME.accent:Lerp(ITEM_THEME.purple, .22) or ITEM_THEME.accent,
					TextColor3 = picked and ITEM_THEME.purple or ITEM_THEME.muted,
				}, .12)
				entry.stroke.Thickness = picked and 2 or 1
				paint(entry.stroke, { Color = picked and ITEM_THEME.purple or ITEM_THEME.outline }, .12)
			end
		end

		---------------------------------------------------------------- render
		render = function()
			local count = 0
			for _ in pairs(selected) do count += 1 end
			local mode = modeText()
			local anyMode = mode ~= "None"
			library.flags["Selected Items"] = count
			library.flags["Selection Mode"] = mode

			if countValue then
				countValue.Text = tostring(count)
				paint(countValue, { TextColor3 = count > 0 and ITEM_THEME.purple or ITEM_THEME.textcolor }, .15)
			end
			if modeCardValue then
				modeCardValue.Text = mode
				paint(modeCardValue, { TextColor3 = anyMode and ITEM_THEME.purple or ITEM_THEME.textcolor }, .15)
			end
			if setGroupRow then
				setGroupRow(modes.Group); setLassoRow(modes.Lasso); setClickRow(modes.Click)
			end
			if modeValue then
				modeValue.Text = mode
				paint(modeValue, { TextColor3 = anyMode and ITEM_THEME.purple or ITEM_THEME.muted }, .15)
				paint(modeDot, { BackgroundColor3 = anyMode and ITEM_THEME.purple or ITEM_THEME.muted }, .15)
				if modePulse then modePulse:Cancel(); modePulse = nil end
				modeDot.BackgroundTransparency = 0
				if anyMode and library.animations ~= false then
					modePulse = TweenService:Create(modeDot, TweenInfo.new(.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = .65 })
					modePulse:Play()
				end
			end
			renderChip()
			renderLasso()
			renderTiles()
		end
		render()
		booting = false
	end

	-- Shared helpers for the Sorter and AutoBuy tabs (same palette and look as the Wood, Slot and Item tabs).
	-- USE_EMOJI_LABELS = false keeps the clean look of the other tabs (no emoji in titles, buttons and status
	-- text). Set it to true to get the emoji versions of those labels.
	local USE_EMOJI_LABELS = false
	local function E(emoji, text)
		return USE_EMOJI_LABELS and (emoji .. " " .. text) or text
	end

	local KIT_THEME = {
		main = Color3.fromRGB(15, 16, 20),
		secondary = Color3.fromRGB(22, 23, 29),
		accent = Color3.fromRGB(28, 29, 37),
		accentsecondary = Color3.fromRGB(43, 43, 56),
		stroke = Color3.fromRGB(48, 49, 61),
		outline = Color3.fromRGB(47, 48, 61),
		textcolor = Color3.fromRGB(234, 233, 242),
		muted = Color3.fromRGB(150, 150, 166),
		purple = Color3.fromRGB(165, 139, 255),
		amber = Color3.fromRGB(255, 196, 84),
		green = Color3.fromRGB(76, 201, 160),
		red = Color3.fromRGB(250, 48, 98),
	}
	-- Button colour schemes: fill, hover fill and text colour.
	local KIT_PALETTES = {
		neutral = { fill = KIT_THEME.accent, hover = KIT_THEME.accentsecondary, text = KIT_THEME.textcolor },
		green = { fill = Color3.fromRGB(38, 112, 86), hover = Color3.fromRGB(50, 138, 106), text = Color3.new(1, 1, 1) },
		red = { fill = Color3.fromRGB(150, 38, 58), hover = Color3.fromRGB(180, 50, 72), text = Color3.new(1, 1, 1) },
		darkred = { fill = Color3.fromRGB(104, 28, 42), hover = Color3.fromRGB(132, 36, 54), text = Color3.fromRGB(255, 225, 230) },
	}

	local function createKit(tab, tabName)
		local TweenService = game:GetService("TweenService")
		local T = KIT_THEME
		local K = { theme = T, palettes = KIT_PALETTES }
		local booting = true -- while a tab is being built every change is applied instantly

		local function getHolder()
			local gui = player:WaitForChild("PlayerGui"):FindFirstChild("MANITU")
			return gui and gui:FindFirstChild("Main") and gui.Main:FindFirstChild("Holder")
		end
		local function rounded(obj, radius)
			local c = Instance.new("UICorner"); c.CornerRadius = UDim.new(0, radius); c.Parent = obj
		end
		local function outlined(obj)
			local line = Instance.new("UIStroke"); line.Color = T.outline; line.Thickness = 1; line.Parent = obj
			return line
		end
		local function tween(inst, props, duration, style)
			if library.animations == false then
				for property, value in pairs(props) do inst[property] = value end
				return nil
			end
			local t = TweenService:Create(inst, TweenInfo.new(duration or .18, style or Enum.EasingStyle.Quint, Enum.EasingDirection.Out), props)
			t:Play()
			return t
		end
		local function paint(inst, props, duration)
			if booting then
				for property, value in pairs(props) do inst[property] = value end
			else
				tween(inst, props, duration)
			end
		end
		-- The library's CreateSection returns only its control handle, so find the section's frame by its title.
		local function findSectionFrame(title)
			local holder = getHolder()
			if not holder then return nil end
			for _, frame in ipairs(holder:GetChildren()) do
				if frame:IsA("Frame") and frame.Name == "Section" .. tabName then
					local heading = frame:FindFirstChildOfClass("TextLabel")
					if heading and heading.Text == "  " .. title then return frame end
				end
			end
			return nil
		end
		local function newSection(title)
			local section = tab:CreateSection(title)
			local frame = findSectionFrame(title)
			if not frame then warn("[MANITU " .. tabName .. "] could not find the frame of section '" .. title .. "'; its custom cards are skipped") end
			return section, frame
		end
		local function findButton(frame, text)
			if not frame then return nil end
			for _, child in ipairs(frame:GetChildren()) do
				if child.Name == "Btn" and child:IsA("TextButton") and child.Text == text then return child end
			end
			return nil
		end
		local function makeLabel(parent, name, text, x, y, w, h, font, size, color, alignment)
			local label = Instance.new("TextLabel")
			label.Name = name; label.Parent = parent; label.BackgroundTransparency = 1
			label.Position = UDim2.fromOffset(x, y); label.Size = UDim2.fromOffset(w, h)
			label.Font = font; label.TextSize = size; label.TextColor3 = color; label.Text = text
			label.TextXAlignment = alignment or Enum.TextXAlignment.Left
			label.TextTruncate = Enum.TextTruncate.AtEnd
			return label
		end
		local function makeCard(parent, name, height)
			local card = Instance.new("Frame")
			card.Name = name; card.Parent = parent
			card.BackgroundColor3 = T.accent; card.BorderSizePixel = 0
			card.Size = UDim2.fromOffset(216, height)
			rounded(card, 10); outlined(card)
			return card
		end
		-- Four compact cards in a 2 x 2 grid. defs = { { key, caption, value }, ... }.
		-- Returns setStat(key, text, tone). The value text shrinks to fit its card.
		local function makeStatGrid(parent, defs)
			local grid = Instance.new("Frame")
			grid.Name = "StatGrid"; grid.Parent = parent; grid.BackgroundTransparency = 1; grid.BorderSizePixel = 0
			grid.Size = UDim2.fromOffset(216, 96)
			local layout = Instance.new("UIGridLayout")
			layout.CellSize = UDim2.fromOffset(104, 44); layout.CellPadding = UDim2.fromOffset(8, 8)
			layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = grid
			local values = {}
			for index, def in ipairs(defs) do
				local cell = Instance.new("Frame")
				cell.Name = "Stat"; cell.Parent = grid; cell.LayoutOrder = index
				cell.BackgroundColor3 = T.accent; cell.BorderSizePixel = 0
				rounded(cell, 10); outlined(cell)
				makeLabel(cell, "Caption", def.caption, 10, 5, 84, 14, Enum.Font.GothamMedium, 10, T.muted)
				local value = makeLabel(cell, "Value", def.value, 10, 19, 84, 20, Enum.Font.GothamBold, 14, T.textcolor)
				value.TextTruncate = Enum.TextTruncate.None; value.TextScaled = true
				local limit = Instance.new("UITextSizeConstraint"); limit.MaxTextSize = 14; limit.MinTextSize = 8; limit.Parent = value
				values[def.key] = value
			end
			return function(key, text, tone)
				local value = values[key]
				if not value then return end
				value.Text = text
				if tone then paint(value, { TextColor3 = tone }, .15) end
			end
		end
		-- Dark status panel: a dot (pulses while something is in progress) and wrapped text.
		-- Returns setStatus(message, tone, pulsing).
		local function makeStatusPanel(parent, name)
			local card = makeCard(parent, name, 52)
			card.BackgroundColor3 = T.main
			local dot = Instance.new("Frame")
			dot.Name = "Dot"; dot.Parent = card; dot.BorderSizePixel = 0
			dot.Position = UDim2.fromOffset(14, 22); dot.Size = UDim2.fromOffset(8, 8)
			dot.BackgroundColor3 = T.muted
			rounded(dot, 4)
			local text = makeLabel(card, "Status", "", 30, 5, 176, 42, Enum.Font.GothamMedium, 12, T.textcolor)
			text.TextWrapped = true; text.TextTruncate = Enum.TextTruncate.None
			local pulse
			return function(message, tone, pulsing)
				text.Text = message
				paint(dot, { BackgroundColor3 = tone }, .15)
				if pulse then pulse:Cancel(); pulse = nil end
				dot.BackgroundTransparency = 0
				if pulsing and library.animations ~= false then
					pulse = TweenService:Create(dot, TweenInfo.new(.65, Enum.EasingStyle.Sine, Enum.EasingDirection.InOut, -1, true), { BackgroundTransparency = .65 })
					pulse:Play()
				end
			end
		end
		-- Progress card: caption, "count / total unit" and a bar in the accent colour. Returns setProgress(count, total).
		local function makeProgressCard(parent, name, caption, unit)
			local card = makeCard(parent, name, 56)
			makeLabel(card, "Caption", caption, 12, 9, 70, 16, Enum.Font.GothamMedium, 11, T.muted)
			local readout = makeLabel(card, "Readout", "", 84, 7, 120, 20, Enum.Font.GothamBold, 12, T.textcolor, Enum.TextXAlignment.Right)
			local track = Instance.new("Frame")
			track.Name = "Track"; track.Parent = card; track.BorderSizePixel = 0
			track.BackgroundColor3 = T.accentsecondary
			track.Position = UDim2.fromOffset(12, 38); track.Size = UDim2.fromOffset(192, 6)
			rounded(track, 3)
			local fill = Instance.new("Frame")
			fill.Name = "Fill"; fill.Parent = track; fill.BorderSizePixel = 0
			fill.BackgroundColor3 = T.purple; fill.Size = UDim2.fromScale(0, 1)
			rounded(fill, 3)
			local gradient = Instance.new("UIGradient")
			gradient.Color = ColorSequence.new(T.purple:Lerp(T.accent, .45), T.purple); gradient.Parent = fill
			return function(count, total)
				local fraction = total > 0 and math.clamp(count / total, 0, 1) or 0
				readout.Text = ("%d / %d %s"):format(count, total, unit)
				paint(fill, { Size = UDim2.fromScale(fraction, 1) }, .08)
			end
		end
		-- Gives a library Button a colour scheme (palette = { fill, hover, text }) with hover feedback.
		-- The library's own click flash still plays and the scheme is restored right after it.
		-- api:SetPalette(palette) swaps the scheme, api:SetActive(true / false) keeps the hover colour on.
		local function makeColorButton(button, palette)
			if not button then
				warn("[MANITU " .. tabName .. "] a button was not found, so it has no colour scheme")
				return nil
			end
			local hovering, active, current = false, false, palette
			local api = {}
			local function repaint(instant)
				local props = { BackgroundColor3 = (hovering or active) and current.hover or current.fill, TextColor3 = current.text }
				if instant then
					for property, value in pairs(props) do button[property] = value end
				else
					tween(button, props, .12)
				end
			end
			button.MouseEnter:Connect(function() hovering = true; repaint() end)
			button.MouseLeave:Connect(function() hovering = false; repaint() end)
			button.MouseButton1Click:Connect(function()
				task.delay(.25, function()
					if button.Parent then repaint() end
				end)
			end)
			function api:SetPalette(newPalette)
				if newPalette == current then return end
				current = newPalette
				repaint()
			end
			function api:SetActive(value)
				value = value == true
				if value == active then return end
				active = value
				repaint()
			end
			repaint(true)
			return api
		end
		-- A SettingSlider's title is only 104 px wide; wrap long titles onto two lines instead of cutting them off.
		local function wrapSliderTitle(frame, title)
			if not frame then return end
			for _, card in ipairs(frame:GetChildren()) do
				if card.Name == "SettingSlider" then
					local label = card:FindFirstChildOfClass("TextLabel")
					if label and label.Text == title then
						label.TextWrapped = true; label.TextTruncate = Enum.TextTruncate.None; label.TextSize = 11
						return
					end
				end
			end
		end
		-- Styles a library DropDown: the selected row is highlighted in the accent colour (the library would use a
		-- blue), and rewrite(text) can swap the text shown in the field after a pick. getSelected() returns the
		-- text of the selected row. Returns { field, repaint() }.
		local function enhanceDropdown(sectionFrame, caption, getSelected, rewrite)
			if not sectionFrame then return nil end
			local dropdown
			for _, child in ipairs(sectionFrame:GetChildren()) do
				if child.Name == "DropDown" and child:IsA("TextButton") then
					local label = child:FindFirstChildOfClass("TextLabel")
					if label and label.Text == caption then dropdown = child; break end
				end
			end
			local field = dropdown and dropdown:FindFirstChild("Search")
			local holder = sectionFrame:FindFirstChild("DropDownHolder")
			local optionHolder = holder and holder:FindFirstChild("OptionHolder")
			if not (field and field:IsA("TextBox") and optionHolder) then
				warn("[MANITU " .. tabName .. "] could not find the '" .. caption .. "' dropdown; its highlight styling is skipped")
				return nil
			end
			local function paintOption(option)
				local picked = option.Text == getSelected()
				local textColor = picked and T.purple or T.textcolor
				local fill = picked and T.accentsecondary:Lerp(T.purple, .25) or T.accentsecondary
				local themed = library.IsThemed -- set by ManituSettings; the themed colour already counts as painted
				if option.TextColor3 ~= textColor and not (themed and themed(option, "TextColor3", textColor)) then option.TextColor3 = textColor end
				if option.BackgroundColor3 ~= fill and not (themed and themed(option, "BackgroundColor3", fill)) then option.BackgroundColor3 = fill end
			end
			local function hook(option)
				if not (option:IsA("TextButton") and option.Name == "Option") then return end
				paintOption(option)
				option:GetPropertyChangedSignal("TextColor3"):Connect(function() paintOption(option) end)
			end
			for _, option in ipairs(optionHolder:GetChildren()) do hook(option) end
			optionHolder.ChildAdded:Connect(function(option) task.defer(hook, option) end)
			if rewrite then
				field:GetPropertyChangedSignal("Text"):Connect(function()
					local replacement = rewrite(field.Text)
					if replacement and replacement ~= field.Text then field.Text = replacement end
				end)
			end
			return {
				field = field,
				repaint = function()
					for _, option in ipairs(optionHolder:GetChildren()) do
						if option:IsA("TextButton") and option.Name == "Option" then paintOption(option) end
					end
				end,
			}
		end

		K.rounded, K.outlined, K.tween, K.paint = rounded, outlined, tween, paint
		K.newSection, K.findButton, K.makeLabel, K.makeCard = newSection, findButton, makeLabel, makeCard
		K.makeStatGrid, K.makeStatusPanel, K.makeProgressCard = makeStatGrid, makeStatusPanel, makeProgressCard
		K.makeColorButton, K.wrapSliderTitle, K.enhanceDropdown = makeColorButton, wrapSliderTitle, enhanceDropdown
		function K.finishBuild() booting = false end
		return K
	end

	-- Sorter tab. UI ONLY: nothing in this block touches the game (no item sorting, player targeting, Workspace
	-- scanning, item movement, raycasting, remotes or character changes). The grid preview is drawn with frames
	-- inside the tab, never with Parts. Items and players below are mock data. Connect real behaviour later inside
	-- the on... functions; each one is called with the new value or state.
	do
		local TweenService = game:GetService("TweenService")
		local sorterTab = ui:CreateTab("Sorter")
		applyDrawnIcon("Sorter", ICONS.Sorter)
		local K = createKit(sorterTab, "Sorter")
		local T, PAL = K.theme, K.palettes
		local rounded, outlined, tween, paint = K.rounded, K.outlined, K.tween, K.paint
		local newSection, findButton, makeLabel, makeCard = K.newSection, K.findButton, K.makeLabel, K.makeCard

		---------------------------------------------------------------- placeholder data (replace later)
		local DEFAULT_X, DEFAULT_Y, DEFAULT_Z, DEFAULT_SPEED = 4, 1, 4, 10
		local PLACEHOLDER_PLAYERS = { player.Name, "BuilderBob", "LumberLily", "AxeAlex", "SawmillSam", "TimberTess", "CartCarl", "PlankPaige", "StackSteve" }
		local CATEGORIES = {
			boxed = { label = E("\u{1F4E6}", "Boxed item"), tone = T.purple },
			loose = { label = E("\u{1FA93}", "Loose item"), tone = T.amber },
			axe = { label = E("\u{1FA93}", "Unboxed axe"), tone = T.green },
		}
		local PLACEHOLDER_ITEMS = { -- each click on the panel while selecting picks the next one
			{ name = "Wooden Box", category = "boxed", count = 6 },
			{ name = "Oak Plank", category = "loose", count = 12 },
			{ name = "Basic Hatchet", category = "axe", count = 3 },
		}
		local PREVIEW_MAX_COLS, PREVIEW_MAX_ROWS, PREVIEW_MAX_LAYERS = 12, 12, 3 -- the preview draws at most this many blocks per axis
		local SCENE_W, SCENE_H = 196, 132
		local SELECT_TEXT = E("\u{1F5B1}\u{FE0F}", "Click to Select Items")
		local SELECTING_TEXT = E("\u{2705}", "Selecting... (click item in world)")
		local SORT_TEXT = E("\u{25B6}", "Sort Items")
		local STOP_TEXT = E("\u{26D4}", "Stop")
		local CLEAR_TEXT = "Clear Selection & Grid"
		local ROTATE_TEXT = "Rotate Grid"
		local SPEED_TITLE = "Speed (1=slow 10=fast)"

		---------------------------------------------------------------- callbacks (all empty for now)
		local function onTargetPlayerSelected(name) emit("Sorter.TargetPlayerSelected", name) end
		local function onSelectModeChanged(enabled) emit("Sorter.SelectModeChanged", enabled) end
		local function onGridChanged(x, y, z) emit("Sorter.GridChanged", x, y, z) end
		local function onSpeedChanged(speed) emit("Sorter.SpeedChanged", speed) end
		local function onRotated(degrees) emit("Sorter.Rotated", degrees) end
		local function onGridPlacedChanged(placed) emit("Sorter.GridPlacedChanged", placed) end
		local function onSortStarted() emit("Sorter.SortStarted") end
		local function onSortStopped() emit("Sorter.SortStopped") end
		local function onCleared() emit("Sorter.Cleared") end

		---------------------------------------------------------------- local UI state (nothing here reads or changes the game)
		local gridX, gridY, gridZ, speed = DEFAULT_X, DEFAULT_Y, DEFAULT_Z, DEFAULT_SPEED
		local rotation = 0 -- 0, 90, 180 or 270
		local targetPlayer = player.Name
		local item, itemCursor = nil, 0 -- the selected placeholder item
		local gridPlaced = false
		-- base = derived from item and gridPlaced, selecting, sorting, stopped, cleared
		local mode = "base"
		local sortToken, sortCount, sortTotal, sortShown = 0, 0, 0, false

		local render, renderProgress
		local selectClicked, itemPicked, gridTapped, rotateClicked, sortClicked, stopClicked, clearClicked
		local setStat, setProgress, setStatus
		local selectHandle, selectColor, rotateHandle, sortColor
		local pickName, pickDetail, pickChipText, pickChipStroke, pickHit
		local blockLayer, blockPool, frontBar, sceneStroke, previewChipText, previewDims, previewNote, placeHit

		---------------------------------------------------------------- STATISTICS
		local statsSection, statsFrame = newSection("Sorter Statistics")
		setStat = statsFrame and K.makeStatGrid(statsFrame, {
			{ key = "selected", caption = "Selected", value = "0" },
			{ key = "grid", caption = "Grid", value = "4\u{00D7}1\u{00D7}4" },
			{ key = "rotation", caption = "Rotation", value = "0\u{00B0}" },
			{ key = "speed", caption = "Speed", value = "10" },
		}) or function() end

		---------------------------------------------------------------- TARGET PLAYER
		local playerSection, playerFrame = newSection(E("\u{1F464}", "Target Player"))
		local playerStyle
		local sorterPlayers = playerSection:DropDown("Player", PLACEHOLDER_PLAYERS, false, function(name)
			targetPlayer = name
			if playerStyle then playerStyle.repaint() end
			onTargetPlayerSelected(name)
		end)
		playerStyle = K.enhanceDropdown(playerFrame, "Player", function() return targetPlayer end)
		if playerStyle then
			playerStyle.field.Text = targetPlayer -- the local player is listed first and starts selected
			playerStyle.repaint()
		end

		---------------------------------------------------------------- CLICK ITEM TO SORT
		local selectSection, selectFrame = newSection(E("\u{1F5B1}\u{FE0F}", "Click Item to Sort"))
		selectHandle = selectSection:Button(SELECT_TEXT, function() selectClicked() end)
		local selectButton = findButton(selectFrame, SELECT_TEXT)
		if selectButton then
			selectButton.Size = UDim2.fromOffset(216, 38)
			selectButton.TextSize = 12; selectButton.TextWrapped = true
			local pad = Instance.new("UIPadding")
			pad.PaddingLeft = UDim.new(0, 10); pad.PaddingRight = UDim.new(0, 10); pad.Parent = selectButton
		end
		selectColor = K.makeColorButton(selectButton, PAL.neutral)

		if selectFrame then -- dark panel: caption, category badge, item name and matching count
			local card = makeCard(selectFrame, "SelectedItemPanel", 72)
			card.BackgroundColor3 = T.main
			makeLabel(card, "Caption", "Selected Item", 12, 8, 96, 14, Enum.Font.GothamMedium, 11, T.muted)
			local chip = Instance.new("Frame")
			chip.Name = "CategoryBadge"; chip.Parent = card; chip.BorderSizePixel = 0
			chip.BackgroundColor3 = T.secondary
			chip.Position = UDim2.fromOffset(108, 6); chip.Size = UDim2.fromOffset(98, 20)
			rounded(chip, 10)
			pickChipStroke = outlined(chip)
			pickChipText = makeLabel(chip, "Text", "None", 0, 0, 98, 20, Enum.Font.GothamBold, 10, T.muted, Enum.TextXAlignment.Center)
			pickName = makeLabel(card, "Name", "No item selected", 12, 28, 192, 20, Enum.Font.GothamBold, 13, T.muted)
			pickDetail = makeLabel(card, "Detail", "", 12, 49, 192, 16, Enum.Font.GothamMedium, 11, T.muted)
			pickHit = Instance.new("TextButton") -- only active while selecting: stands in for clicking an item in the world
			pickHit.Name = "PickHit"; pickHit.Parent = card; pickHit.BackgroundTransparency = 1
			pickHit.Text = ""; pickHit.AutoButtonColor = false; pickHit.ZIndex = 3
			pickHit.Size = UDim2.fromScale(1, 1); pickHit.Visible = false
			pickHit.Activated:Connect(function() itemPicked() end) -- mouse and touch
		end

		---------------------------------------------------------------- STACK GRID
		local gridSection, gridFrame = newSection(E("\u{1F4E6}", "Stack Grid (X \u{00B7} Y \u{00B7} Z) | R = Rotate"))
		local function gridChanged()
			if mode ~= "sorting" then sortShown = false end
			render()
			onGridChanged(gridX, gridY, gridZ)
		end
		gridSection:SettingSlider({
			name = "X (Width)", icon = "\u{2194}", min = 1, max = 25, default = DEFAULT_X, step = 1, flag = "Sorter X",
			callback = function(value) gridX = value; gridChanged() end,
		})
		gridSection:SettingSlider({
			name = "Y (Height)", icon = "\u{2195}", min = 1, max = 25, default = DEFAULT_Y, step = 1, flag = "Sorter Y",
			callback = function(value) gridY = value; gridChanged() end,
		})
		gridSection:SettingSlider({
			name = "Z (Depth)", icon = "\u{2197}", min = 1, max = 25, default = DEFAULT_Z, step = 1, flag = "Sorter Z",
			callback = function(value) gridZ = value; gridChanged() end,
		})
		gridSection:SettingSlider({
			name = SPEED_TITLE, icon = "\u{00BB}", min = 1, max = 10, default = DEFAULT_SPEED, step = 1, flag = "Sorter Speed",
			callback = function(value) speed = value; render(); onSpeedChanged(value) end,
		})
		K.wrapSliderTitle(gridFrame, SPEED_TITLE)
		-- Rotation interaction (stands in for the R key; no keyboard input is read): cycles 0, 90, 180, 270 degrees.
		rotateHandle = gridSection:Button(ROTATE_TEXT, function() rotateClicked() end)
		K.makeColorButton(findButton(gridFrame, ROTATE_TEXT), PAL.neutral)

		---------------------------------------------------------------- GRID PREVIEW + CLEAR
		-- Frames only. Tap the preview to place or lift the grid. Bright blocks are filled by the selected items, dim
		-- blocks are empty slots, the light bar marks the front of the grid. At most 12 x 12 x 3 blocks are drawn.
		local previewSection, previewFrame = newSection("Grid Preview")
		if previewFrame then
			local card = makeCard(previewFrame, "GridPreview", 206)
			makeLabel(card, "Caption", "Grid Preview", 12, 9, 100, 16, Enum.Font.GothamMedium, 11, T.muted)
			local chip = Instance.new("Frame")
			chip.Name = "BlockCount"; chip.Parent = card; chip.BorderSizePixel = 0
			chip.BackgroundColor3 = T.secondary
			chip.Position = UDim2.fromOffset(112, 7); chip.Size = UDim2.fromOffset(92, 20)
			rounded(chip, 10); outlined(chip)
			previewChipText = makeLabel(chip, "Text", "", 0, 0, 92, 20, Enum.Font.GothamBold, 10, T.purple, Enum.TextXAlignment.Center)

			local scene = Instance.new("Frame")
			scene.Name = "Scene"; scene.Parent = card; scene.BorderSizePixel = 0; scene.ClipsDescendants = true
			scene.BackgroundColor3 = Color3.new(1, 1, 1)
			scene.Position = UDim2.fromOffset(10, 34); scene.Size = UDim2.fromOffset(SCENE_W, SCENE_H)
			rounded(scene, 8)
			sceneStroke = outlined(scene)
			local sky = Instance.new("UIGradient")
			sky.Rotation = 90; sky.Color = ColorSequence.new(T.main, T.secondary); sky.Parent = scene

			blockLayer = Instance.new("CanvasGroup")
			blockLayer.Name = "Blocks"; blockLayer.Parent = scene; blockLayer.BackgroundTransparency = 1; blockLayer.BorderSizePixel = 0
			blockLayer.Size = UDim2.fromScale(1, 1)
			blockPool = {} -- built once; the preview only moves, resizes and shows or hides these frames
			for layer = 1, PREVIEW_MAX_LAYERS do
				for row = 1, PREVIEW_MAX_ROWS do
					for col = 1, PREVIEW_MAX_COLS do
						local block = Instance.new("Frame")
						block.Name = "Block"; block.BorderSizePixel = 0; block.Visible = false
						block.BackgroundColor3 = T.purple
						block.Parent = blockLayer
						rounded(block, 2)
						blockPool[#blockPool + 1] = block
					end
				end
			end

			frontBar = Instance.new("Frame")
			frontBar.Name = "FrontMarker"; frontBar.Parent = scene; frontBar.BorderSizePixel = 0
			frontBar.BackgroundColor3 = T.textcolor
			rounded(frontBar, 2)

			previewDims = makeLabel(scene, "Dims", "", 8, 5, 180, 14, Enum.Font.GothamMedium, 10, T.muted)

			placeHit = Instance.new("TextButton")
			placeHit.Name = "PlaceHit"; placeHit.Parent = scene; placeHit.BackgroundTransparency = 1
			placeHit.Text = ""; placeHit.AutoButtonColor = false; placeHit.ZIndex = 5
			placeHit.Size = UDim2.fromScale(1, 1); placeHit.Visible = false
			placeHit.Activated:Connect(function() gridTapped() end) -- mouse and touch

			previewNote = makeLabel(card, "Note", "", 12, 172, 192, 30, Enum.Font.GothamMedium, 11, T.muted)
			previewNote.TextWrapped = true; previewNote.TextTruncate = Enum.TextTruncate.None; previewNote.TextYAlignment = Enum.TextYAlignment.Top
		end
		previewSection:Button(CLEAR_TEXT, function() clearClicked() end)
		K.makeColorButton(findButton(previewFrame, CLEAR_TEXT), PAL.darkred)

		---------------------------------------------------------------- SORT
		local sortSection, sortFrame = newSection(E("\u{26A1}", "Sort"))
		sortSection:Button(SORT_TEXT, function() sortClicked() end)
		sortSection:Button(STOP_TEXT, function() stopClicked() end)
		sortColor = K.makeColorButton(findButton(sortFrame, SORT_TEXT), PAL.green)
		K.makeColorButton(findButton(sortFrame, STOP_TEXT), PAL.red)
		setProgress = sortFrame and K.makeProgressCard(sortFrame, "SortProgress", "Progress", "items") or function() end

		---------------------------------------------------------------- STATUS
		local statusSection, statusFrame = newSection("Sorter Status")
		setStatus = statusFrame and K.makeStatusPanel(statusFrame, "SorterStatusPanel") or function() end

		---------------------------------------------------------------- derived state
		local function itemCount() return item and item.count or 0 end
		local function effectiveMode()
			if mode ~= "base" then return mode end
			if item and gridPlaced then return "ready" end
			if item then return "placing" end
			if gridPlaced then return "gridplaced" end
			return "idle"
		end
		local function statusInfo(current)
			if current == "sorting" then
				return E("\u{26A1}", ("Sorting... | %dx%dx%d | %d\u{00B0} | Spd %d"):format(gridX, gridY, gridZ, rotation, speed)), T.purple, true
			elseif current == "selecting" then
				return E("\u{1F5B1}\u{FE0F}", "Click an item in the world..."), T.amber, true
			elseif current == "placing" then
				return E("\u{1F4CD}", "Click in world to place grid | R = rotate"), T.amber, true
			elseif current == "gridplaced" then
				return ("Grid placed | Select items then %s"):format(USE_EMOJI_LABELS and "\u{25B6}" or "Sort Items"), T.purple, false
			elseif current == "ready" then
				return E("\u{2705}", ("Ready | %d items | Press %s to sort"):format(itemCount(), USE_EMOJI_LABELS and "\u{25B6}" or "Sort Items")), T.green, false
			elseif current == "stopped" then
				return "Stopped", T.red, false
			elseif current == "cleared" then
				return "Selection cleared", T.muted, false
			end
			return "Idle", T.muted, false
		end
		local function noteText(current)
			if current == "selecting" then return "Pick an item first; the preview shows how many slots it fills." end
			if current == "sorting" then return "Sorting preview is running. Press Stop to cancel it." end
			if gridPlaced then return "Grid placed. Tap the preview to lift it again. The light bar marks the front." end
			return "Tap the preview to place the grid. The light bar marks the front."
		end

		---------------------------------------------------------------- preview drawing
		local function drawPreview()
			if not blockPool then return end
			local cols, rows = gridX, gridZ
			if rotation == 90 or rotation == 270 then cols, rows = gridZ, gridX end
			local showCols = math.min(cols, PREVIEW_MAX_COLS)
			local showRows = math.min(rows, PREVIEW_MAX_ROWS)
			local layers = math.min(gridY, PREVIEW_MAX_LAYERS)
			local layerStep = 5
			local lift = (layers - 1) * layerStep
			local cell = math.floor(math.clamp(math.min((SCENE_W - 28 - lift) / showCols, (SCENE_H - 44 - lift) / showRows), 5, 24))
			local gridW, gridH = showCols * cell, showRows * cell
			local left = math.floor((SCENE_W - gridW - lift) / 2)
			local top = math.floor((SCENE_H - gridH - lift) / 2) + lift
			local size = math.max(cell - 1, 2)
			local shownTotal = showCols * showRows * layers
			local fraction = math.min(itemCount() / (gridX * gridY * gridZ), 1)
			local occupied = 0
			if fraction > 0 then occupied = math.max(math.ceil(fraction * shownTotal - 1e-6), 1) end
			local index = 0
			for layer = 1, PREVIEW_MAX_LAYERS do
				local shade = layers > 1 and (layers - layer) / (layers - 1) * .5 or 0
				local color = T.purple:Lerp(T.accent, shade)
				for row = 1, PREVIEW_MAX_ROWS do
					for col = 1, PREVIEW_MAX_COLS do
						local block = blockPool[(layer - 1) * PREVIEW_MAX_ROWS * PREVIEW_MAX_COLS + (row - 1) * PREVIEW_MAX_COLS + col]
						if layer <= layers and row <= showRows and col <= showCols then
							index += 1
							block.Visible = true
							block.Position = UDim2.fromOffset(left + (col - 1) * cell + (layer - 1) * layerStep, top + (row - 1) * cell - (layer - 1) * layerStep)
							block.Size = UDim2.fromOffset(size, size)
							block.BackgroundColor3 = color
							block.BackgroundTransparency = index <= occupied and 0 or .45
						else
							block.Visible = false
						end
					end
				end
			end
			-- the front of the grid: bottom at 0, left at 90, top at 180, right at 270 degrees
			local centerX = left + (gridW + lift) / 2
			local centerY = (top - lift) + (gridH + lift) / 2
			if rotation == 0 then
				frontBar.Size = UDim2.fromOffset(32, 3); frontBar.Position = UDim2.fromOffset(centerX - 16, top + gridH + 5)
			elseif rotation == 90 then
				frontBar.Size = UDim2.fromOffset(3, 32); frontBar.Position = UDim2.fromOffset(left - 8, centerY - 16)
			elseif rotation == 180 then
				frontBar.Size = UDim2.fromOffset(32, 3); frontBar.Position = UDim2.fromOffset(centerX - 16, top - lift - 8)
			else
				frontBar.Size = UDim2.fromOffset(3, 32); frontBar.Position = UDim2.fromOffset(left + gridW + lift + 5, centerY - 16)
			end
		end
		local previewDirty = false
		local function schedulePreview() -- several slider callbacks in one frame redraw only once
			if previewDirty then return end
			previewDirty = true
			task.defer(function()
				previewDirty = false
				drawPreview()
			end)
		end

		renderProgress = function()
			local current = effectiveMode()
			if current == "sorting" or sortShown then
				setProgress(sortCount, sortTotal)
			else
				setProgress(0, gridX * gridY * gridZ)
			end
		end

		---------------------------------------------------------------- render: redraws every indicator from the state above
		render = function()
			local current = effectiveMode()
			local selecting = current == "selecting"
			local count = itemCount()
			local total = gridX * gridY * gridZ

			setStat("selected", tostring(count), count > 0 and T.purple or T.textcolor)
			setStat("grid", ("%d\u{00D7}%d\u{00D7}%d"):format(gridX, gridY, gridZ))
			setStat("rotation", rotation .. "\u{00B0}", rotation ~= 0 and T.purple or T.textcolor)
			setStat("speed", tostring(speed))

			if selectHandle then selectHandle:ChangeText(selecting and SELECTING_TEXT or SELECT_TEXT) end
			if selectColor then selectColor:SetPalette(selecting and PAL.green or PAL.neutral) end

			if pickName then
				pickName.Text = item and item.name or "No item selected"
				paint(pickName, { TextColor3 = item and T.textcolor or T.muted }, .15)
				if selecting then
					pickDetail.Text = "Tap here to pick a placeholder item"
				elseif item then
					pickDetail.Text = ("%d matching item%s selected"):format(item.count, item.count == 1 and "" or "s")
				else
					pickDetail.Text = ""
				end
				local badgeText, badgeTone = "None", T.muted
				if selecting then
					badgeText, badgeTone = "Selecting...", T.amber
				elseif item then
					badgeText, badgeTone = CATEGORIES[item.category].label, CATEGORIES[item.category].tone
				end
				pickChipText.Text = badgeText
				paint(pickChipText, { TextColor3 = badgeTone }, .15)
				paint(pickChipStroke, { Color = badgeTone:Lerp(T.outline, .5) }, .15)
				pickHit.Visible = selecting
			end

			if previewChipText then previewChipText.Text = ("%d block%s"):format(total, total == 1 and "" or "s") end
			if previewDims then
				previewDims.Text = ("%d\u{00D7}%d\u{00D7}%d \u{00B7} %d\u{00B0}"):format(gridX, gridY, gridZ, rotation) .. (count > 0 and (" \u{00B7} " .. count .. " items") or "")
			end
			if blockLayer then paint(blockLayer, { GroupTransparency = gridPlaced and 0 or .25 }, .2) end
			if sceneStroke then paint(sceneStroke, { Color = (current == "placing" or current == "gridplaced" or current == "idle" or current == "ready") and T.purple:Lerp(T.outline, .6) or T.outline }, .15) end
			if placeHit then placeHit.Visible = current ~= "selecting" and current ~= "sorting" end
			if previewNote then previewNote.Text = noteText(current) end
			schedulePreview()

			if rotateHandle then rotateHandle:ChangeText(ROTATE_TEXT .. " (" .. rotation .. "\u{00B0})") end
			if sortColor then sortColor:SetActive(current == "sorting") end
			renderProgress()
			setStatus(statusInfo(current))
		end

		---------------------------------------------------------------- interactions (local UI simulation only)
		selectClicked = function()
			if mode == "sorting" then return end
			mode = mode == "selecting" and "base" or "selecting"
			render()
			onSelectModeChanged(mode == "selecting")
		end
		itemPicked = function() -- stands in for clicking an item in the world
			if mode ~= "selecting" or connected("Sorter.SelectModeChanged") then return end
			itemCursor = itemCursor % #PLACEHOLDER_ITEMS + 1
			item = PLACEHOLDER_ITEMS[itemCursor]
			mode = "base"
			render()
			onSelectModeChanged(false)
		end
		gridTapped = function() -- stands in for clicking in the world to place the grid
			if mode == "selecting" or mode == "sorting" then return end
			gridPlaced = not gridPlaced
			mode = "base"
			render()
			onGridPlacedChanged(gridPlaced)
		end
		rotateClicked = function()
			rotation = (rotation + 90) % 360
			render()
			onRotated(rotation)
		end
		sortClicked = function()
			if mode == "sorting" then return end -- only one simulated session at a time
			sortToken += 1
			local token = sortToken
			sortTotal = gridX * gridY * gridZ
			sortCount = 0
			sortShown = true
			mode = "sorting"
			render()
			onSortStarted()
if connected("Sorter.SortStarted") then return end
			task.spawn(function()
				local duration = 1.2 + (10 - speed) * .45 -- seconds; slower speeds take longer
				local started = os.clock()
				while token == sortToken do
					local fraction = math.min((os.clock() - started) / duration, 1)
					sortCount = math.floor(sortTotal * fraction + .5)
					renderProgress()
					if fraction >= 1 then break end
					task.wait(.05)
				end
				if token ~= sortToken then return end
				mode = "base"
				render()
			end)
		end
		stopClicked = function()
			sortToken += 1 -- cancels a running simulation
			sortCount, sortShown = 0, false
			mode = "stopped"
			render()
			onSortStopped()
		end
		UI.Display.SorterPlayers = function(names) sorterPlayers:SetList(names) end
UI.Display.SorterState = function()
	return { x = gridX, y = gridY, z = gridZ, speed = speed, rotation = rotation, item = item, target = targetPlayer }
end
UI.Display.SorterItem = function(name, category, count)
	assert(CATEGORIES[category], "category must be boxed, loose or axe")
	item = { name = name, category = category, count = count }; mode = "base"; render()
end
UI.Display.SortProgress = function(count, total) sortCount, sortTotal, sortShown = count, total, true; renderProgress() end
UI.Display.SortDone = function() mode = "base"; render() end
clearClicked = function() -- the slider values, speed and rotation stay as they are
			sortToken += 1
			sortCount, sortShown = 0, false
			item, itemCursor = nil, 0
			gridPlaced = false
			mode = "cleared"
			render()
			onCleared()
		end

		render()
		K.finishBuild()
	end

	-- AutoBuy tab. UI ONLY: nothing in this block buys, opens boxes, talks to NPCs, collects cashier IDs, teleports or
	-- touches the game in any way (no remotes, no Workspace access). Stores, items and prices are mock data, and
	-- Start AutoBuy only runs a visual simulation. Connect real behaviour later inside the on... functions.
	do
		local TweenService = game:GetService("TweenService")
		local autoTab = ui:CreateTab("Autobuy")
		applyDrawnIcon("Autobuy", ICONS.Autobuy)
		local K = createKit(autoTab, "Autobuy")
		local T, PAL = K.theme, K.palettes
		local rounded, outlined, tween, paint = K.rounded, K.outlined, K.tween, K.paint
		local newSection, findButton, makeLabel, makeCard = K.newSection, K.findButton, K.makeLabel, K.makeCard

		---------------------------------------------------------------- placeholder data (replace later)
		local STORES = { -- the six stores, in this order; every item and price below is a placeholder
			{ name = "Wood R Us", items = {
				{ name = "BasicHatchet", price = 100 }, { name = "SteelAxe", price = 250 }, { name = "Sawmill Blade", price = 400 },
				{ name = "Plank Cart", price = 650 }, { name = "Wood Chest", price = 90 }, { name = "Lumber Crate", price = 120 },
			} },
			{ name = "Link's Logic", items = {
				{ name = "Switch", price = 50 }, { name = "Wire Spool", price = 30 }, { name = "Lever", price = 25 },
				{ name = "Timer Block", price = 80 }, { name = "Relay", price = 120 }, { name = "Sensor", price = 150 },
			} },
			{ name = "Bob's Shack", items = {
				{ name = "Wooden Stool", price = 45 }, { name = "Table Lamp", price = 60 }, { name = "Wall Sign", price = 20 },
				{ name = "Shelf", price = 75 }, { name = "Floor Rug", price = 30 }, { name = "Fence Kit", price = 55 },
			} },
			{ name = "Fine Arts Shop", items = {
				{ name = "Canvas", price = 40 }, { name = "Paint Set", price = 85 }, { name = "Easel", price = 120 },
				{ name = "Picture Frame", price = 60 }, { name = "Statue", price = 300 }, { name = "Gallery Light", price = 95 },
			} },
			{ name = "Boxed Cars", items = {
				{ name = "Basic Cart", price = 400 }, { name = "Small Truck", price = 1200 }, { name = "Trailer", price = 650 },
				{ name = "Wheel Set", price = 150 }, { name = "Engine Block", price = 900 }, { name = "Spare Seat", price = 75 },
			} },
			{ name = "Fancy Furnishings", items = {
				{ name = "Armchair", price = 220 }, { name = "Couch", price = 500 }, { name = "Dining Table", price = 260 },
				{ name = "Wardrobe", price = 340 }, { name = "Chandelier", price = 800 },
				{ name = "Mystery Crate" }, -- no price: shows "Price unknown"
			} },
		}
		-- Placeholder: the first Start AutoBuy for these stores only shows the "Need ID" warning (nothing is collected);
		-- pressing it again carries on with the simulation.
		local STORES_NEEDING_ID = { ["Wood R Us"] = true }
		local DEFAULT_AMOUNT = 1
		local DASH = "\u{2014}"
		local START_TEXT = E("\u{1F6D2}", "Start AutoBuy")
		local STOP_TEXT = E("\u{26D4}", "Stop")
		local OPEN_BOX_TEXT = "Open Box After Purchase"
		local ACTIVE_TEXT = USE_EMOJI_LABELS and "Active \u{2705}" or "Active"

		---------------------------------------------------------------- callbacks (all empty for now)
		local function onStoreSelected(storeName) emit("Autobuy.StoreSelected", storeName) end
		local function onItemSelected(entry) emit("Autobuy.ItemSelected", entry) end
		local function onAmountChanged(amount) emit("Autobuy.AmountChanged", amount) end
		local function onOpenBoxToggled(enabled) emit("Autobuy.OpenBoxToggled", enabled) end
		local function onStartAutoBuy(storeName, entry, amount) emit("Autobuy.StartAutoBuy", storeName, entry, amount) end
		local function onStopAutoBuy() emit("Autobuy.StopAutoBuy") end

		---------------------------------------------------------------- helpers
		local function formatMoney(value)
			local digits = tostring(math.floor(value + .5))
			local grouped = digits:reverse():gsub("(%d%d%d)", "%1,"):reverse()
			if grouped:sub(1, 1) == "," then grouped = grouped:sub(2) end
			return "$" .. grouped
		end
		local function rowText(entry)
			return entry.name .. " " .. DASH .. " " .. (entry.price and formatMoney(entry.price) or "$?")
		end

		---------------------------------------------------------------- local UI state (nothing here reads or changes the game)
		local storeName -- the selected store's name
		local item, selectedRow -- the selected placeholder item and its row text in the dropdown
		local rowMap = {} -- row text -> item, for the selected store
		local amount = DEFAULT_AMOUNT
		local openBox = false
		local buying, bought, total, progressShown = false, 0, 0, false
		local runToken = 0
		local idKnown = {}
		local message, messageToken = nil, 0 -- a message replaces the derived status until the next change

		local render, renderProgress
		local storeSelected, itemSelected, startClicked, stopClicked
		local setStat, setStatus, setProgress
		local totalValue
		local storeStyle, itemStyle, itemDropdown, startColor

		local function setMessage(text, tone, seconds)
			messageToken += 1
			local token = messageToken
			message = { text = text, tone = tone }
			if seconds then
				task.delay(seconds, function()
					if token == messageToken and message then
						message = nil
						render()
					end
				end)
			end
		end
		local function clearMessage()
			messageToken += 1
			message = nil
		end
		local function cancelRun() -- a setting changed while the simulation was running
			runToken += 1
			buying, bought, progressShown = false, 0, false
		end

		---------------------------------------------------------------- STATISTICS
		local statsSection, statsFrame = newSection("AutoBuy Statistics")
		setStat = statsFrame and K.makeStatGrid(statsFrame, {
			{ key = "store", caption = "Store", value = DASH },
			{ key = "item", caption = "Item", value = DASH },
			{ key = "amount", caption = "Amount", value = tostring(DEFAULT_AMOUNT) },
			{ key = "status", caption = "Status", value = "Idle" },
		}) or function() end

		---------------------------------------------------------------- STORE
		local storeSection, storeFrame = newSection(E("\u{1F3EA}", "Store"))
		local storeNames = {}
		for _, entry in ipairs(STORES) do storeNames[#storeNames + 1] = entry.name end
		storeSection:DropDown("Select Store", storeNames, false, function(name) storeSelected(name) end)
		storeStyle = K.enhanceDropdown(storeFrame, "Select Store", function() return storeName end)

		---------------------------------------------------------------- ITEM
		local itemSection, itemFrame = newSection(E("\u{1F6D2}", "Item"))
		itemDropdown = itemSection:DropDown("Select Item", {}, false, function(text) itemSelected(text) end)
		-- the field shows just the item's name after a pick (the rows read "Name - $Price")
		itemStyle = K.enhanceDropdown(itemFrame, "Select Item", function() return selectedRow end, function(text)
			local entry = rowMap[text]
			return entry and entry.name or nil
		end)

		---------------------------------------------------------------- AMOUNT
		local amountSection = newSection(E("\u{1F522}", "Amount"))
		amountSection:SettingSlider({
			name = "Amount", icon = "#", min = 1, max = 500, default = DEFAULT_AMOUNT, step = 1, flag = "AutoBuy Amount",
			callback = function(value)
				cancelRun(); clearMessage()
				amount = value
				render()
				onAmountChanged(value)
			end,
		})

		---------------------------------------------------------------- OPTIONS + TOTAL COST
		local optionsSection, optionsFrame = newSection(E("\u{1F4E6}", "Options"))
		optionsSection:SettingToggle({
			name = OPEN_BOX_TEXT, icon = "\u{25A0}", default = false,
			callback = function(enabled) openBox = enabled; onOpenBoxToggled(enabled) end,
		})
		if optionsFrame then
			for _, card in ipairs(optionsFrame:GetChildren()) do -- the toggle's title is narrow: let it wrap instead of being cut off
				if card.Name == "SettingToggle" then
					local label = card:FindFirstChildOfClass("TextLabel")
					if label and label.Text == OPEN_BOX_TEXT then
						label.TextWrapped = true; label.TextTruncate = Enum.TextTruncate.None; label.TextSize = 12
					end
				end
			end
			local card = makeCard(optionsFrame, "TotalCostPanel", 64)
			card.BackgroundColor3 = T.main
			makeLabel(card, "Caption", "Total Cost", 12, 8, 192, 14, Enum.Font.GothamMedium, 11, T.muted)
			totalValue = makeLabel(card, "Value", DASH, 12, 24, 192, 34, Enum.Font.GothamBold, 12, T.muted)
			totalValue.TextWrapped = true; totalValue.TextTruncate = Enum.TextTruncate.None; totalValue.TextYAlignment = Enum.TextYAlignment.Top
		end

		---------------------------------------------------------------- STATUS
		local statusSection, statusFrame = newSection("AutoBuy Status")
		setStatus = statusFrame and K.makeStatusPanel(statusFrame, "AutoBuyStatusPanel") or function() end

		---------------------------------------------------------------- ACTIONS
		local actionSection, actionFrame = newSection(E("\u{26A1}", "Actions"))
		actionSection:Button(START_TEXT, function() startClicked() end)
		actionSection:Button(STOP_TEXT, function() stopClicked() end)
		startColor = K.makeColorButton(findButton(actionFrame, START_TEXT), PAL.green)
		K.makeColorButton(findButton(actionFrame, STOP_TEXT), PAL.red)
		setProgress = actionFrame and K.makeProgressCard(actionFrame, "BuyProgress", "Progress", "bought") or function() end

		---------------------------------------------------------------- derived status
		local function statusInfo()
			if buying then
				return E("\u{1F6D2}", "Buying " .. item.name .. "..."), T.purple, true
			end
			if message then return message.text, message.tone, false end
			if not storeName then return "Idle | Pick a store & item", T.muted, false end
			if not item then return E("\u{1F3EA}", storeName .. " | Pick an item"), T.purple, false end
			return E("\u{2705}", "Ready: " .. storeName .. " \u{2192} " .. item.name), T.green, false
		end

		renderProgress = function()
			if progressShown then setProgress(bought, total) else setProgress(0, amount) end
		end

		---------------------------------------------------------------- render: redraws every indicator from the state above
		render = function()
			setStat("store", storeName or DASH)
			setStat("item", item and item.name or DASH)
			setStat("amount", tostring(amount))
			setStat("status", buying and ACTIVE_TEXT or "Idle", buying and T.green or T.textcolor)

			if totalValue then
				local text, tone
				if not item then
					text, tone = DASH, T.muted
				elseif item.price == nil then
					text, tone = "Price unknown", T.amber
				else
					text, tone = ("%s for %d\u{00D7} %s"):format(formatMoney(item.price * amount), amount, item.name), T.purple
				end
				totalValue.Text = USE_EMOJI_LABELS and ("\u{1F4B0} " .. text) or text
				paint(totalValue, { TextColor3 = tone }, .15)
			end

			if startColor then startColor:SetActive(buying) end
			renderProgress()
			setStatus(statusInfo())
		end

		---------------------------------------------------------------- interactions (local UI simulation only)
		UI.Display.BuyProgress = function(count) bought, progressShown = count, true; renderProgress() end
UI.Display.BuyDone = function()
	buying = false; setMessage(("Done! Bought %d/%d"):format(bought, total), T.green); render()
end
storeSelected = function(name)
			if storeName == name then return end
			cancelRun(); clearMessage()
			storeName = name
			item, selectedRow = nil, nil -- the item selection resets with the store
			rowMap = {}
			local rows = {}
			for _, entry in ipairs(STORES) do
				if entry.name == name then
					for _, product in ipairs(entry.items) do
						local row = rowText(product)
						rows[#rows + 1] = row
						rowMap[row] = product
					end
				end
			end
			itemDropdown:SetList(rows)
			if itemStyle then
				itemStyle.field.Text = "Select"
				itemStyle.repaint()
			end
			library.flags["Select Item"] = nil
			if storeStyle then storeStyle.repaint() end
			render()
			onStoreSelected(name)
		end
		itemSelected = function(text)
			local entry = rowMap[text]
			if not entry then return end
			cancelRun(); clearMessage()
			item, selectedRow = entry, text
			if itemStyle then itemStyle.repaint() end
			render()
			onItemSelected(entry)
		end
		startClicked = function()
			if buying then return end -- only one simulated purchase run at a time
			if not storeName then
				setMessage(E("\u{26A0}\u{FE0F}", "Select a store first"), T.amber, 2.5)
				render()
				return
			end
			if not item then
				setMessage(E("\u{26A0}\u{FE0F}", "Select an item first"), T.amber, 2.5)
				render()
				return
			end
			if STORES_NEEDING_ID[storeName] and not idKnown[storeName] and not connected("Autobuy.StartAutoBuy") then
				idKnown[storeName] = true -- placeholder: nothing is collected; the next press carries on
				setMessage(E("\u{26A0}\u{FE0F}", "Need ID for " .. storeName), T.amber)
				render()
				return
			end
			clearMessage()
			runToken += 1
			local token = runToken
			buying, total, bought, progressShown = true, amount, 0, true
			render()
			onStartAutoBuy(storeName, item, amount)
if connected("Autobuy.StartAutoBuy") then return end
			task.spawn(function()
				local duration = math.clamp(total * .35, 1.5, 6) -- seconds
				local started = os.clock()
				while token == runToken do
					local fraction = math.min((os.clock() - started) / duration, 1)
					bought = math.floor(total * fraction + .5)
					renderProgress()
					if fraction >= 1 then break end
					task.wait(.05)
				end
				if token ~= runToken then return end
				buying = false
				setMessage(E("\u{2705}", ("Done! Bought %d/%d"):format(total, total)), T.green)
				render()
			end)
		end
		stopClicked = function()
			cancelRun()
			setMessage(E("\u{1F6D1}", "Stopped"), T.red)
			render()
			onStopAutoBuy()
		end

		render()
		K.finishBuild()
	end

	-- Build tab. UI ONLY: nothing in this block creates a Tool, touches the Backpack, selects or moves anything in the
	-- Workspace, adds adornments, edits blueprints or planks, or uses remotes. The tool, the two selections and the
	-- placement are a local visual simulation: click the Blueprint and Plank cards to simulate selecting them.
	-- Connect real behaviour later inside the on... functions below. The state is readable from
	-- library.flags["Build Tool"], library.flags["Build Blueprint Selected"], library.flags["Build Plank Selected"]
	-- and library.flags["Build Placing"] (all true / false).
	do
		local buildTab = ui:CreateTab("Build")
		applyDrawnIcon("Build", ICONS.Build)
		local K = createKit(buildTab, "Build")
		local T, PAL = K.theme, K.palettes
		local rounded, paint = K.rounded, K.paint
		local newSection, findButton, makeLabel, makeCard = K.newSection, K.findButton, K.makeLabel, K.makeCard

		---------------------------------------------------------------- text and colours
		local ARROW = "\u{2192}"
		local BLUE = Color3.fromRGB(70, 156, 255) -- blueprint selection (Roblox "Electric blue", lightened to read on the dark UI)
		local MODE_TEXT = "Plank " .. ARROW .. " BP"
		local GIVE_TEXT = E("\u{1F535}", "Give Plank " .. ARROW .. " Blueprint Tool")
		local REMOVE_TEXT = E("\u{1F5D1}\u{FE0F}", "Remove Plank-BP Tool")
		local INFO_TEXT = E("\u{2139}\u{FE0F}", "Equip tool " .. ARROW .. " click your Blueprint, then click your Plank to place it.")
		local ACTIVE_TEXT = USE_EMOJI_LABELS and "Active \u{2705}" or "Active"
		local PLACED_TEXT = E("\u{2705}", "Plank placed!")
		local TOOL_ADDED_TEXT = "Tool added! Equip it, then click your blueprint (blue), then your plank (green)."
		local TOOL_REMOVED_TEXT = "Plank-BP tool removed."
		local PLACE_STEPS = 60 -- the simulated placement runs 60 steps
		local PLACE_SECONDS = 1.6
		-- the Give button keeps the dark neutral fill; hover and the "tool added" state use the Manitu accent
		local GIVE_PALETTE = { fill = T.accent, hover = T.accentsecondary:Lerp(T.purple, .25), text = T.textcolor }

		---------------------------------------------------------------- callbacks (all empty for now)
		local function onToolAdded() emit("Build.ToolAdded") end
		local function onToolRemoved() emit("Build.ToolRemoved") end
		local function onBlueprintSelected() emit("Build.BlueprintSelected") end
		local function onPlankSelected() emit("Build.PlankSelected") end
		local function onPlacePlank() emit("Build.PlacePlank") end

		---------------------------------------------------------------- local UI state (nothing here reads or changes the game)
		local toolAdded, blueprintSelected, plankSelected, placing = false, false, false, false
		local placed = 0
		local runToken = 0
		local message, messageToken = nil, 0 -- a message replaces the derived status until it expires or the state changes

		local render
		local addToolClicked, removeClicked, selectClicked
		local setStat, setStatus, setProgress = function() end, function() end, function() end
		local setBlueprintStage, setPlankStage = function() end, function() end
		local giveColor, giveStroke

		local function setMessage(text, tone, seconds)
			messageToken += 1
			local token = messageToken
			message = { text = text, tone = tone }
			if seconds then
				task.delay(seconds, function()
					if token == messageToken and message then
						message = nil
						render()
					end
				end)
			end
		end
		local function clearMessage()
			messageToken += 1
			message = nil
		end
		local function cancelRun() -- stops a running placement simulation
			runToken += 1
			placing, placed = false, 0
		end
		local function notify(text)
			library:Notify("Build", text)
		end

		-- One selection card (Blueprint or Plank): a colour bar, a title and a state line. Clicking it simulates the
		-- selection. Returns set(selected, clickable).
		local function makeStage(parent, name, title, accent, onClick)
			local card = makeCard(parent, name, 44)
			local line = card:FindFirstChildOfClass("UIStroke")
			local bar = Instance.new("Frame")
			bar.Name = "Bar"; bar.Parent = card; bar.BorderSizePixel = 0
			bar.Position = UDim2.fromOffset(10, 10); bar.Size = UDim2.fromOffset(4, 24)
			bar.BackgroundColor3 = T.accentsecondary
			rounded(bar, 2)
			makeLabel(card, "Title", title, 24, 5, 180, 16, Enum.Font.GothamBold, 12, T.textcolor)
			local state = makeLabel(card, "State", "Waiting", 24, 23, 180, 16, Enum.Font.GothamMedium, 11, T.muted)
			local hit = Instance.new("TextButton")
			hit.Name = "StageHit"; hit.Parent = card; hit.BackgroundTransparency = 1; hit.Text = ""
			hit.AutoButtonColor = false; hit.ZIndex = 5; hit.Size = UDim2.fromScale(1, 1)
			local hovering, clickable = false, false
			local function repaintCard()
				paint(card, { BackgroundColor3 = (hovering and clickable) and T.accentsecondary or T.accent }, .12)
			end
			hit.MouseEnter:Connect(function() hovering = true; repaintCard() end)
			hit.MouseLeave:Connect(function() hovering = false; repaintCard() end)
			hit.Activated:Connect(function() -- mouse and touch
				if library.locked then return end
				onClick()
			end)
			return function(selected, canClick)
				clickable = canClick
				state.Text = selected and "Selected" or (canClick and "Waiting - click to select" or "Waiting")
				paint(bar, { BackgroundColor3 = selected and accent or T.accentsecondary }, .15)
				if line then paint(line, { Color = selected and accent or T.outline }, .15) end
				paint(state, { TextColor3 = selected and accent or T.muted }, .15)
				repaintCard()
			end
		end

		---------------------------------------------------------------- STATISTICS (the two information cards)
		local statsSection, statsFrame = newSection("Build Statistics")
		if statsFrame then
			setStat = K.makeStatGrid(statsFrame, {
				{ key = "tool", caption = "Tool", value = "Not Added" },
				{ key = "mode", caption = "Mode", value = MODE_TEXT },
			})
			local grid = statsFrame:FindFirstChild("StatGrid")
			if grid then grid.Size = UDim2.fromOffset(216, 44) end -- only two cards: a single row
		end

		---------------------------------------------------------------- BLUEPRINT TOOLS
		local toolSection, toolFrame = newSection(E("\u{1F535}", "Blueprint Tools"))
		if toolFrame then
			local panel = makeCard(toolFrame, "BlueprintInfoPanel", 56)
			panel.BackgroundColor3 = T.main
			local text = makeLabel(panel, "Text", INFO_TEXT, 12, 6, 192, 44, Enum.Font.GothamMedium, 11, T.muted)
			text.TextWrapped = true; text.TextTruncate = Enum.TextTruncate.None
		end
		toolSection:Button(GIVE_TEXT, function() addToolClicked() end)
		local giveButton = findButton(toolFrame, GIVE_TEXT)
		giveColor = K.makeColorButton(giveButton, GIVE_PALETTE)
		giveStroke = giveButton and giveButton:FindFirstChildOfClass("UIStroke")

		---------------------------------------------------------------- SELECTION (stages, status, placement progress)
		local selSection, selFrame = newSection("Selection")
		if selFrame then
			setBlueprintStage = makeStage(selFrame, "BlueprintStage", "Blueprint", BLUE, function() selectClicked("blueprint") end)
			setPlankStage = makeStage(selFrame, "PlankStage", "Plank", T.green, function() selectClicked("plank") end)
			setStatus = K.makeStatusPanel(selFrame, "BuildStatusPanel")
			setProgress = K.makeProgressCard(selFrame, "PlaceProgress", "Placement", "steps")
		end

		---------------------------------------------------------------- REMOVE
		local removeSection, removeFrame = newSection("Remove Tool")
		removeSection:Button(REMOVE_TEXT, function() removeClicked() end)
		K.makeColorButton(findButton(removeFrame, REMOVE_TEXT), PAL.darkred)

		---------------------------------------------------------------- derived status
		local function statusInfo()
			if placing then return "Placing plank into blueprint...", T.purple, true end
			if message then return message.text, message.tone, false end
			if not toolAdded then return "Tool not added | Add the tool to begin", T.muted, false end
			if blueprintSelected then return "Blueprint selected! Now click your plank.", BLUE, false end
			if plankSelected then return "Plank selected!\nWaiting for blueprint selection", T.green, false end
			return "Waiting for blueprint selection", BLUE, false
		end

		---------------------------------------------------------------- render: redraws every indicator from the state above
		render = function()
			setStat("tool", toolAdded and ACTIVE_TEXT or "Not Added", toolAdded and T.green or T.textcolor)
			local canSelect = toolAdded and not placing
			setBlueprintStage(blueprintSelected, canSelect)
			setPlankStage(plankSelected, canSelect)
			if giveColor then giveColor:SetActive(toolAdded) end
			if giveStroke then paint(giveStroke, { Color = toolAdded and T.purple or T.stroke }, .15) end
			setProgress(placed, PLACE_STEPS)
			setStatus(statusInfo())
			library.flags["Build Tool"] = toolAdded
			library.flags["Build Blueprint Selected"] = blueprintSelected
			library.flags["Build Plank Selected"] = plankSelected
			library.flags["Build Placing"] = placing
		end

		---------------------------------------------------------------- interactions (local UI simulation only)
		local function startPlacement()
			runToken += 1
			local token = runToken
			placing, placed = true, 0
			clearMessage()
			render()
			onPlacePlank()
if connected("Build.PlacePlank") then return end
			task.spawn(function()
				local started = os.clock()
				while token == runToken do
					local fraction = math.min((os.clock() - started) / PLACE_SECONDS, 1)
					placed = math.floor(PLACE_STEPS * fraction + .5)
					setProgress(placed, PLACE_STEPS)
					if fraction >= 1 then break end
					task.wait(.05)
				end
				if token ~= runToken then return end -- removed or re-added while placing
				placing = false
				blueprintSelected, plankSelected = false, false -- ready for the next pair
				setMessage(PLACED_TEXT, T.green, 3)
				render()
			end)
		end
		selectClicked = function(which)
			if placing then return end
			if not toolAdded then
				setMessage(E("\u{26A0}\u{FE0F}", "Add the tool first"), T.amber, 2.5)
				render()
				return
			end
			if which == "blueprint" then
				if blueprintSelected then return end
				blueprintSelected = true
				clearMessage()
				onBlueprintSelected()
			else
				if plankSelected then return end
				plankSelected = true
				clearMessage()
				onPlankSelected()
			end
			if blueprintSelected and plankSelected then
				startPlacement()
			else
				render()
			end
		end
		addToolClicked = function()
			cancelRun() -- like the original, adding again gives a fresh tool: selections start over
			toolAdded, blueprintSelected, plankSelected = true, false, false
			setMessage(TOOL_ADDED_TEXT, T.green, 4)
			render()
			notify(TOOL_ADDED_TEXT)
			onToolAdded()
		end
		UI.Display.BuildProgress = function(step) placed = math.clamp(step, 0, PLACE_STEPS); setProgress(placed, PLACE_STEPS) end
UI.Display.BuildSelection = function(blueprint, plank) blueprintSelected, plankSelected = blueprint == true, plank == true; render() end
UI.Display.BuildDone = function()
	placing, blueprintSelected, plankSelected = false, false, false; setMessage(PLACED_TEXT, T.green, 3); render()
end
removeClicked = function()
			cancelRun()
			toolAdded, blueprintSelected, plankSelected = false, false, false
			setMessage(TOOL_REMOVED_TEXT, T.red, 3)
			render()
			notify(TOOL_REMOVED_TEXT)
			onToolRemoved()
		end

		render()
		K.finishBuild()
	end

	-- Vehicle tab. UI ONLY: nothing in this block spawns or touches vehicles, searches the Workspace for vehicles or
	-- spawn buttons, changes vehicle properties or speeds, or uses remotes. The colour list, the speed and the car
	-- spawner (waiting, searching, found, stopped, timed out) are a local visual simulation: while the spawner is
	-- waiting, tap its status panel to simulate selecting a spawn button.
	-- Connect real behaviour later inside the on... functions below; each one is called with the new value or state.
	-- State is readable from library.flags["Vehicle Color"] (string), library.flags["Vehicle Speed"] (number) and
	-- library.flags["Vehicle Spawner"] (idle / waiting / searching / found / stopped / timeout).
	do
		local UserInputService = game:GetService("UserInputService")
		local vehicleTab = ui:CreateTab("Vehicle")
		applyDrawnIcon("Vehicle", ICONS.Vehicle)
		local K = createKit(vehicleTab, "Vehicle")
		local T, PAL = K.theme, K.palettes
		local rounded, outlined, tween, paint = K.rounded, K.outlined, K.tween, K.paint
		local newSection, findButton = K.newSection, K.findButton

		---------------------------------------------------------------- placeholder data (replace later)
		local DASH = "\u{2014}"
		local COLORS = {
			"Hot pink", "Medium stone grey", "Sand green", "Sand red", "Faded green", "Dark grey metallic", "Dark grey",
			"Earth yellow", "Earth orange", "Silver", "Brick yellow", "Dark red", "Rust", "Really black", "Lemon metalic",
		}
		local DEFAULT_COLOR = "Hot pink"
		local MIN_SPEED, MAX_SPEED, SPEED_STEP, DEFAULT_SPEED = 1.1, 6.0, 0.1, 1.1
		local WAIT_TIMEOUT = 30 -- seconds the simulated spawner waits for a spawn button before it times out
		local SEARCH_SECONDS = 1.6 -- how long the simulated colour search takes
		local ARROW_CLOSED, ARROW_OPEN = "\u{25BC}", "\u{25B2}"
		local START_TEXT = E("\u{1F697}", "Start Car Spawner")
		local RUNNING_TEXT = E("\u{1F697}", "Car Spawner Running")
		local STOP_TEXT = E("\u{26D4}", "Stop Car Spawner")
		local ACTIVE_TEXT = USE_EMOJI_LABELS and "Active \u{2705}" or "Active"
		local STOPPED_TEXT = E("\u{1F6D1}", "Car spawner stopped.")

		---------------------------------------------------------------- callbacks (all empty for now)
		local function onColorChanged(colorName) emit("Vehicle.ColorChanged", colorName) end
		local function onSpeedChanged(value) emit("Vehicle.SpeedChanged", value) end
		local function onSpawnerStarted() emit("Vehicle.SpawnerStarted") end
		local function onSpawnerStopped() emit("Vehicle.SpawnerStopped") end

		---------------------------------------------------------------- local UI state (nothing here reads or changes the game)
		local selectedColor, speed = DEFAULT_COLOR, DEFAULT_SPEED
		local spawner = "idle" -- idle, waiting, searching, found, stopped, timeout
		local runToken = 0
		local speedDirty = false -- the speed changed and the drag has not ended yet

		local render
		local setStat, setStatus = function() end, function() end
		local startColor, startHandle
		local dropdown, statusHit
		local startClicked, stopClicked, spawnButtonClicked, colorPicked

		local function notify(text)
			library:Notify("Vehicle", text)
		end

		-- Full-width colour dropdown. The list opens inline under the field (so it is never clipped by the scrolling
		-- page), grows with a short animation, scrolls, highlights the selected row in the accent colour and closes
		-- when a row is picked or when the tab is hidden. Returns { refresh(), close() }.
		local function makeColorDropdown(parent, getSelected, onPick)
			local OPTION_HEIGHT, OPTION_GAP, VISIBLE_ROWS = 30, 4, 5
			local OPEN_HEIGHT = VISIBLE_ROWS * (OPTION_HEIGHT + OPTION_GAP) + 4
			local api = {}
			local isOpen, hovering, hoveredOption, token = false, false, nil, 0

			local header = Instance.new("TextButton")
			header.Name = "Btn"; header.Parent = parent
			header.AutoButtonColor = false; header.BorderSizePixel = 0
			header.BackgroundColor3 = T.accent; header.Size = UDim2.fromOffset(216, 34)
			header.Font = Enum.Font.GothamMedium; header.TextSize = 12; header.TextColor3 = T.textcolor
			header.TextXAlignment = Enum.TextXAlignment.Left
			local headerPad = Instance.new("UIPadding")
			headerPad.PaddingLeft = UDim.new(0, 12); headerPad.PaddingRight = UDim.new(0, 12); headerPad.Parent = header
			rounded(header, 10)
			local headerStroke = outlined(header)
			headerStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border -- a stroke on a TextButton defaults to outlining its text

			local holder = Instance.new("Frame")
			holder.Name = "ColorList"; holder.Parent = parent
			holder.BackgroundColor3 = T.main; holder.BorderSizePixel = 0; holder.ClipsDescendants = true
			holder.Size = UDim2.fromOffset(216, 0); holder.Visible = false
			rounded(holder, 10)
			outlined(holder)

			local list = Instance.new("ScrollingFrame")
			list.Name = "Options"; list.Parent = holder; list.BackgroundTransparency = 1; list.BorderSizePixel = 0
			list.Position = UDim2.fromOffset(4, 4); list.Size = UDim2.fromOffset(208, OPEN_HEIGHT - 8)
			list.CanvasSize = UDim2.new(); list.AutomaticCanvasSize = Enum.AutomaticSize.Y
			list.ScrollingDirection = Enum.ScrollingDirection.Y
			list.ScrollBarThickness = 3; list.ScrollBarImageColor3 = T.accentsecondary
			local layout = Instance.new("UIListLayout")
			layout.Padding = UDim.new(0, OPTION_GAP); layout.SortOrder = Enum.SortOrder.LayoutOrder; layout.Parent = list

			local options = {}
			local function repaintHeader()
				header.Text = "Color: " .. getSelected() .. " " .. (isOpen and ARROW_OPEN or ARROW_CLOSED)
				local lit = hovering or isOpen
				paint(header, { BackgroundColor3 = lit and T.accentsecondary or T.accent }, .12)
				paint(headerStroke, { Color = lit and T.purple or T.outline }, .12)
			end
			local function repaintOptions()
				for name, option in pairs(options) do
					local picked = name == getSelected()
					local fill = picked and T.accent:Lerp(T.purple, .28) or (hoveredOption == name and T.accentsecondary or T.accent)
					paint(option, { BackgroundColor3 = fill, TextColor3 = picked and T.purple or T.textcolor }, .1)
				end
			end
			local function scrollToSelected()
				for index, name in ipairs(COLORS) do
					if name == getSelected() then
						local step = OPTION_HEIGHT + OPTION_GAP
						list.CanvasPosition = Vector2.new(0, math.max(0, (index - 1) * step - 2 * step))
						return
					end
				end
			end
			local function setOpen(open, instant)
				if open == isOpen and not instant then return end
				isOpen = open
				token += 1
				local mine = token
				repaintHeader()
				if open then
					holder.Visible = true
					task.defer(scrollToSelected)
				end
				local goal = UDim2.fromOffset(216, open and OPEN_HEIGHT or 0)
				local running
				if instant then holder.Size = goal else running = tween(holder, { Size = goal }, .22) end
				if not open then
					local function hide()
						if mine == token and not isOpen then holder.Visible = false end
					end
					if running then running.Completed:Connect(hide) else hide() end
				end
			end

			for index, name in ipairs(COLORS) do
				local option = Instance.new("TextButton")
				option.Name = "Option"; option.Parent = list; option.LayoutOrder = index
				option.AutoButtonColor = false; option.BorderSizePixel = 0
				option.Size = UDim2.new(1, -6, 0, OPTION_HEIGHT)
				option.Font = Enum.Font.GothamMedium; option.TextSize = 12; option.Text = name
				option.TextXAlignment = Enum.TextXAlignment.Left
				local pad = Instance.new("UIPadding"); pad.PaddingLeft = UDim.new(0, 10); pad.Parent = option
				rounded(option, 8)
				options[name] = option
				option.MouseEnter:Connect(function() hoveredOption = name; repaintOptions() end)
				option.MouseLeave:Connect(function()
					if hoveredOption == name then hoveredOption = nil end
					repaintOptions()
				end)
				option.MouseButton1Click:Connect(function()
					setOpen(false)
					onPick(name)
				end)
			end
			header.MouseEnter:Connect(function() hovering = true; repaintHeader() end)
			header.MouseLeave:Connect(function() hovering = false; repaintHeader() end)
			header.MouseButton1Click:Connect(function() setOpen(not isOpen) end)
			parent:GetPropertyChangedSignal("Visible"):Connect(function()
				if not parent.Visible then setOpen(false, true) end
			end)

			function api.refresh() repaintHeader(); repaintOptions() end
			function api.close() setOpen(false) end
			api.refresh()
			return api
		end

		---------------------------------------------------------------- OVERVIEW
		local overviewSection, overviewFrame = newSection("Vehicle Overview")
		setStat = overviewFrame and K.makeStatGrid(overviewFrame, {
			{ key = "color", caption = "Color", value = DEFAULT_COLOR },
			{ key = "speed", caption = "Speed", value = string.format("%.1f", DEFAULT_SPEED) },
			{ key = "spawner", caption = "Spawner", value = "Idle" },
			{ key = "waiting", caption = "Waiting", value = DASH },
		}) or function() end

		---------------------------------------------------------------- CAR COLOR
		local colorSection, colorFrame = newSection(E("\u{1F697}", "Car Color"))
		if colorFrame then
			dropdown = makeColorDropdown(colorFrame, function() return selectedColor end, function(name) colorPicked(name) end)
		end

		---------------------------------------------------------------- ACTIONS
		local actionSection, actionFrame = newSection(E("\u{1F680}", "Actions"))
		startHandle = actionSection:Button(START_TEXT, function() startClicked() end)
		actionSection:Button(STOP_TEXT, function() stopClicked() end)
		startColor = K.makeColorButton(findButton(actionFrame, START_TEXT), PAL.neutral)
		K.makeColorButton(findButton(actionFrame, STOP_TEXT), PAL.darkred)
		if actionFrame then
			setStatus = K.makeStatusPanel(actionFrame, "SpawnerStatusPanel")
			local statusCard = actionFrame:FindFirstChild("SpawnerStatusPanel")
			if statusCard then -- only active while waiting: stands in for selecting a spawn button in the world
				statusHit = Instance.new("TextButton")
				statusHit.Name = "SpawnHit"; statusHit.Parent = statusCard; statusHit.BackgroundTransparency = 1
				statusHit.Text = ""; statusHit.AutoButtonColor = false; statusHit.ZIndex = 5
				statusHit.Size = UDim2.fromScale(1, 1); statusHit.Visible = false
				statusHit.Activated:Connect(function() spawnButtonClicked() end) -- mouse and touch
			end
		end

		---------------------------------------------------------------- VEHICLE SPEED
		local speedSection = newSection(E("\u{1F697}", "Vehicle Speed"))
		speedSection:SettingSlider({
			name = "Truck Speed", icon = "\u{00BB}", min = MIN_SPEED, max = MAX_SPEED, default = DEFAULT_SPEED,
			step = SPEED_STEP, decimals = 1, flag = "Vehicle Speed",
			callback = function(value)
				speed = value; speedDirty = true
				render()
				onSpeedChanged(value)
			end,
		})
		-- "Truck speed set to X" is shown once the drag ends (mouse or touch released).
		local releaseConnection = library:Connect(UserInputService.InputEnded, function(input)
			if not speedDirty then return end
			if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
				speedDirty = false
				notify("Truck speed set to " .. string.format("%.1f", speed))
			end
		end)
		script.Destroying:Connect(function() releaseConnection:Disconnect() end)

		---------------------------------------------------------------- simulated spawner
		local function beginSearch()
			runToken += 1
			local token = runToken
			spawner = "searching"
			render()
			task.delay(SEARCH_SECONDS, function()
				if token == runToken and spawner == "searching" then
					spawner = "found"
					render()
					notify("Color found: " .. selectedColor)
				end
			end)
		end
		startClicked = function()
			runToken += 1
			local token = runToken
			spawner = "waiting"
			render()
			notify("Car spawner started. Waiting for a spawn button selection.")
			onSpawnerStarted()
if connected("Vehicle.SpawnerStarted") then return end
			task.delay(WAIT_TIMEOUT, function()
				if token == runToken and spawner == "waiting" then
					spawner = "timeout"
					render()
					notify("Car spawner timed out waiting for a spawn button.")
				end
			end)
		end
		stopClicked = function()
			runToken += 1
			spawner = "stopped"
			render()
			notify(STOPPED_TEXT)
			onSpawnerStopped()
		end
		UI.Display.VehicleState = function(state) spawner = state; render() end
spawnButtonClicked = function()
			if spawner == "waiting" and not connected("Vehicle.SpawnerStarted") then beginSearch() end
		end
		colorPicked = function(name)
			local changed = name ~= selectedColor
			selectedColor = name
			if spawner == "searching" then beginSearch() else render() end -- a new colour restarts a running search
			if changed then
				notify("Car color set to " .. name)
				onColorChanged(name)
			end
		end

		render = function()
			local active = spawner == "waiting" or spawner == "searching"
			setStat("color", selectedColor, T.textcolor)
			setStat("speed", string.format("%.1f", speed), T.textcolor)
			setStat("spawner", active and ACTIVE_TEXT or "Idle", active and T.green or T.muted)
			if spawner == "waiting" then
				setStat("waiting", "Click btn...", T.amber)
			elseif spawner == "searching" then
				setStat("waiting", "Searching...", T.purple)
			elseif spawner == "found" then
				setStat("waiting", "Found", T.green)
			else
				setStat("waiting", DASH, T.muted)
			end

			local message, tone, pulsing = "Idle. Press Start Car Spawner to begin.", T.muted, false
			if spawner == "waiting" then
				message, tone, pulsing = "Waiting for spawn button - tap here to simulate it.", T.amber, true
			elseif spawner == "searching" then
				message, tone, pulsing = "Searching for the selected color: " .. selectedColor, T.purple, true
			elseif spawner == "found" then
				message, tone = "Color found: " .. selectedColor, T.green
			elseif spawner == "stopped" then
				message, tone = STOPPED_TEXT, T.red
			elseif spawner == "timeout" then
				message, tone = "Timed out waiting for a spawn button.", T.red
			end
			setStatus(message, tone, pulsing)
			if statusHit then statusHit.Visible = spawner == "waiting" end

			if startColor then startColor:SetPalette(active and PAL.green or PAL.neutral) end
			if startHandle then startHandle:ChangeText(active and RUNNING_TEXT or START_TEXT) end
			if dropdown then dropdown.refresh() end
			library.flags["Vehicle Color"] = selectedColor
			library.flags["Vehicle Spawner"] = spawner
		end

		render()
		K.finishBuild()
	end

	local settingsTab = ui:CreateTab("Settings")
	applyDrawnIcon("Settings", ICONS.Settings)
	local settingsOk, settingsError = pcall(function()
		require(script.Parent:WaitForChild("ManituSettings")).Attach(library, settingsTab)
	end)
	if not settingsOk then warn("[MANITU] Settings tab failed: " .. tostring(settingsError)) end
end

-- Tab Information popup (UI only). Adds the "i" button in the top-right of the window; it opens a
-- popup describing the tab you are viewing. The text lives in the ManituInfoData module: add an entry
-- there for every new tab. Wrapped in pcall so a problem here can never break the rest of the UI.
local infoOk, infoError = pcall(function()
	local TabInfo = require(script.Parent:WaitForChild("ManituInfo"))
	local infoData = require(script.Parent:WaitForChild("ManituInfoData"))
	TabInfo.Attach(library, infoData)
end)
if not infoOk then
	warn("[MANITU] Tab information popup disabled: " .. tostring(infoError))
end

library:SelectPage("Home")
script.Destroying:Connect(function() library:DestroyUI() end)

return UI
end

return UI

end
local UI = require("ManituUI")
local env = getgenv and getgenv()
if env and env.ManituUI then pcall(function() env.ManituUI.Library:DestroyUI() end) end
UI.Start()
if env then env.ManituUI = UI end
return UI
