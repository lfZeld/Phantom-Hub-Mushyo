-- Phantom Hub
-- PERFORMANCE EDITION

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local temp = workspace:WaitForChild("Temp",10)
if not temp then warn("[YANG] Temp indisponível") return end
local characters = workspace:WaitForChild("Characters",10)
if not characters then warn("[YANG] Characters indisponível") return end

local env = getgenv and getgenv() or _G
local S = {} -- paginas/abas fora dos registradores locais (Delta)

if env.YangGrabCleanup then
    env.YangGrabCleanup()
end
if env.YangVelhaCleanup then pcall(env.YangVelhaCleanup) end

if env.YangRingTestCleanup then
    env.YangRingTestCleanup()
end

-- CONFIGURAÇÕES

S.enabled = false
S.showCircle = false
S.showHighlight = false
S.adaptivePing = false

S.anticipation = 0.400
S.cooldown = 1.600
S.lastParry = -math.huge

S.basePing = 50
S.currentPing = 0
S.smoothPing = nil
S.compensation = 0
S.pingAvailable = false

S.tracked = {}
S.highlights = {}
S.connections = {}

local white = Color3.fromRGB(240,240,250)
local muted = Color3.fromRGB(150,150,170)
local purple = Color3.fromRGB(155,90,255)
local green = Color3.fromRGB(60,255,140)
local red = Color3.fromRGB(255,0,0)

local function create(class,parent,props)
    local obj = Instance.new(class)

    for k,v in pairs(props) do
        obj[k] = v
    end

    obj.Parent = parent
    return obj
end

local function connect(signal,callback)
    local connection = signal:Connect(callback)
    table.insert(S.connections,connection)
    return connection
end

local function round(obj,radius)
    create("UICorner",obj,{
        CornerRadius = UDim.new(0,radius)
    })
end

local function executeParry()
    if type(mouse1click) ~= "function" then
        return false
    end

    local success = pcall(mouse1click)
    return success
end

-- PHANTOM HUB V1.0
local gui = create("ScreenGui",player:WaitForChild("PlayerGui"),{
 Name="PhantomHub",ResetOnSpawn=false,DisplayOrder=100
})
local frame=create("Frame",gui,{Size=UDim2.fromOffset(490,350),Position=UDim2.new(0.5,-245,0.5,-175),BackgroundColor3=Color3.fromRGB(17,17,22),BorderSizePixel=0,Active=true,Draggable=false,ClipsDescendants=true})
round(frame,12)
create("UIStroke",frame,{Color=Color3.fromRGB(57,48,71),Thickness=1})
local function label(parent,text,x,y,w,h,size,color)
 return create("TextLabel",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundTransparency=1,Text=text,TextSize=size,TextColor3=color,Font=Enum.Font.GothamMedium,TextXAlignment=Enum.TextXAlignment.Left})
end
local function button(parent,text,x,y,w,h)
 local btn=create("TextButton",parent,{Position=UDim2.fromOffset(x,y),Size=UDim2.fromOffset(w,h),BackgroundColor3=Color3.fromRGB(30,30,40),TextColor3=white,Text=text,TextSize=13,Font=Enum.Font.GothamBold,BorderSizePixel=0,AutoButtonColor=false})
 round(btn,7)
 return btn
end
label(frame,"Phantom Hub",16,8,180,28,19,purple)
label(frame,"V1.0",165,8,65,28,11,muted)
local minimize=button(frame,"−",414,10,28,26)
local close=button(frame,"×",448,10,28,26)
local minimized=false
local activeHeight=390
local hubFooter, hubCredit
local UIS=game:GetService("UserInputService")
local TweenService=game:GetService("TweenService")
do
    frame.Visible = false
    local vpSplash = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(800, 600)
    local splash = create("Frame", gui, {Name = "PhantomSplash", AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.5, 0), Size = UDim2.fromOffset(math.min(490, vpSplash.X * 0.92), math.min(390, vpSplash.Y * 0.7)), BackgroundColor3 = Color3.fromRGB(17, 17, 22), BackgroundTransparency = 0.05, BorderSizePixel = 0, ZIndex = 200})
    round(splash, 12)
    create("UIStroke", splash, {Color = Color3.fromRGB(57, 48, 71), Thickness = 1})
    local simbolo = create("TextLabel", splash, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.38, 0), Size = UDim2.fromOffset(120, 120), BackgroundTransparency = 1, Text = "☯", TextSize = 95, TextColor3 = white, Font = Enum.Font.GothamBold, ZIndex = 201})
    local tituloSplash = create("TextLabel", splash, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.60, 0), Size = UDim2.new(0.9, 0, 0, 30), BackgroundTransparency = 1, Text = "Phantom Hub", TextSize = 22, TextColor3 = purple, Font = Enum.Font.GothamBold, ZIndex = 201})
    local barraBg = create("Frame", splash, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.72, 0), Size = UDim2.new(0.6, 0, 0, 10), BackgroundColor3 = Color3.fromRGB(35, 35, 45), BorderSizePixel = 0, ClipsDescendants = true, ZIndex = 201})
    round(barraBg, 5)
    local barraFill = create("Frame", barraBg, {Size = UDim2.fromScale(0, 1), BackgroundColor3 = purple, BorderSizePixel = 0, ZIndex = 202})
    round(barraFill, 5)
    local carregando = create("TextLabel", splash, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.79, 0), Size = UDim2.new(0.9, 0, 0, 22), BackgroundTransparency = 1, Text = "Carregando Phantom Hub", TextSize = 13, TextColor3 = muted, Font = Enum.Font.GothamMedium, ZIndex = 201})
    local creditoSplash = create("TextLabel", splash, {AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(0.5, 0, 0.87, 0), Size = UDim2.new(0.9, 0, 0, 18), BackgroundTransparency = 1, Text = "By Yang", TextSize = 11, TextColor3 = muted, Font = Enum.Font.GothamMedium, ZIndex = 201})

    task.spawn(function()
        local t0 = os.clock()
        local durSplash = 1.6
        while splash.Parent and os.clock() - t0 < durSplash do
            local pSplash = math.clamp((os.clock() - t0) / durSplash, 0, 1)
            simbolo.Rotation = (os.clock() * 160) % 360
            barraFill.Size = UDim2.fromScale(pSplash, 1)
            carregando.Text = "Carregando Phantom Hub" .. string.rep(".", 1 + (math.floor(os.clock() * 3) % 3))
            task.wait()
        end
        if splash.Parent then
            pcall(function()
                TweenService:Create(splash, TweenInfo.new(0.35), {BackgroundTransparency = 1}):Play()
                TweenService:Create(simbolo, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
                TweenService:Create(tituloSplash, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
                TweenService:Create(carregando, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
                TweenService:Create(creditoSplash, TweenInfo.new(0.35), {TextTransparency = 1}):Play()
            end)
            task.wait(0.4)
            if splash.Parent then splash:Destroy() end
        end
        if gui.Parent then
            frame.Visible = true
        end
    end)
end
do
    local ultimoVp = nil
    task.spawn(function()
        while gui.Parent do
            task.wait(0.5)
            local camVp = workspace.CurrentCamera
            local vpVer = camVp and camVp.ViewportSize
            if vpVer and ultimoVp and (vpVer.X ~= ultimoVp.X or vpVer.Y ~= ultimoVp.Y) then
                if env.PhantomSelectTab then env.PhantomSelectTab(env.PhantomCurrentTab or 11) end
            end
            ultimoVp = vpVer
        end
    end)
end
S.bindKey=Enum.KeyCode.H
local capturing=false
local busy=false
local destroyed=false
local activeTween
do
    local containerCfg = Instance.new("Frame")
    containerCfg.Name = "PhantomLeftNotifs"
    containerCfg.Size = UDim2.fromOffset(260, 220)
    containerCfg.Position = UDim2.new(0, 12, 0.55, 0)
    containerCfg.BackgroundTransparency = 1
    containerCfg.Parent = gui
    local layoutCfg = Instance.new("UIListLayout")
    layoutCfg.SortOrder = Enum.SortOrder.LayoutOrder
    layoutCfg.Padding = UDim.new(0, 6)
    layoutCfg.HorizontalAlignment = Enum.HorizontalAlignment.Left
    layoutCfg.Parent = containerCfg
    env.PhantomNotifyLeft = function(texto, cor)
        if not containerCfg.Parent then return end
        local f = Instance.new("Frame")
        f.Size = UDim2.fromOffset(250, 36)
        f.BackgroundTransparency = 0.25
        f.BorderSizePixel = 0
        f.LayoutOrder = math.floor(os.clock() * 1000) % 1000000
        f.Parent = containerCfg
        Instance.new("UICorner", f).CornerRadius = UDim.new(0, 8)
        local st = Instance.new("UIStroke")
        st.Color = cor or green
        st.Thickness = 1
        st.Parent = f
        local tx = Instance.new("TextLabel")
        tx.Size = UDim2.new(1, -14, 1, 0)
        tx.Position = UDim2.fromOffset(7, 0)
        tx.BackgroundTransparency = 1
        tx.Text = texto
        tx.Font = Enum.Font.GothamBold
        tx.TextSize = 12
        tx.TextColor3 = cor or green
        tx.TextXAlignment = Enum.TextXAlignment.Left
        tx.Parent = f
        task.spawn(function()
            task.wait(3.2)
            if f.Parent then
                pcall(function()
                    TweenService:Create(f, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
                    TweenService:Create(tx, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
                    TweenService:Create(st, TweenInfo.new(0.4), {Transparency = 1}):Play()
                end)
                task.wait(0.45)
                if f.Parent then f:Destroy() end
            end
        end)
    end
end
local floating=button(gui,"☯",0,0,54,54)
floating.Position=UDim2.new(0,18,0.5,-27)
floating.TextSize=40
floating.TextColor3=white
floating.BackgroundColor3=Color3.fromRGB(28,23,40)
floating.Visible=false
round(floating,27)
create("UIStroke",floating,{Color=purple,Thickness=2})
local savedPosition=frame.Position
local function toggleMenu()
 if busy or destroyed then return end
 if not minimized and env.PhantomConfigSave then pcall(env.PhantomConfigSave,"fechar o hub") end
 busy=true
 local info=TweenInfo.new(0.23,Enum.EasingStyle.Quad,Enum.EasingDirection.InOut)
 if not minimized then
  savedPosition=frame.Position
  minimized=true
  floating.Visible=true
  local pos=floating.AbsolutePosition
  local t=TweenService:Create(frame,info,{Position=UDim2.fromOffset(pos.X,pos.Y),Size=UDim2.fromOffset(54,54)})
  activeTween=t
  t:Play()
  t.Completed:Wait()
  activeTween=nil
  if destroyed then return end
  frame.Visible=false
 else
  minimized=false
  local pos=floating.AbsolutePosition
  frame.Position=UDim2.fromOffset(pos.X,pos.Y)
  frame.Visible=true
  local t=TweenService:Create(frame,info,{Position=savedPosition,Size=UDim2.fromOffset(frame:GetAttribute("HubWidth") or 490,activeHeight)})
  activeTween=t
  t:Play()
  t.Completed:Wait()
  activeTween=nil
  if destroyed then return end
  floating.Visible=false
 end
 busy=false
end
connect(minimize.Activated,toggleMenu)
connect(close.Activated,toggleMenu)
-- Arrastar o botão com mouse ou toque; toque curto abre o menu.
local dragInput, dragOrigin, buttonOrigin
local moved=false
connect(floating.InputBegan,function(input)
 if busy or dragInput then return end
 if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
 dragInput=input
 dragOrigin=Vector2.new(input.Position.X,input.Position.Y)
 buttonOrigin=floating.AbsolutePosition
 moved=false
end)
connect(UIS.InputChanged,function(input)
 if not dragInput then return end
 if dragInput.UserInputType==Enum.UserInputType.Touch then
  if input~=dragInput then return end
 elseif input.UserInputType~=Enum.UserInputType.MouseMovement then return end
 local delta=Vector2.new(input.Position.X,input.Position.Y)-dragOrigin
 if delta.Magnitude>=6 then moved=true end
 if not moved then return end
 local camera=workspace.CurrentCamera
 if not camera then return end
 local viewport=camera.ViewportSize
 local inset=game:GetService("GuiService"):GetGuiInset()
 local limit=viewport-(gui.IgnoreGuiInset and Vector2.zero or inset)
 local pos=buttonOrigin+delta
 floating.Position=UDim2.fromOffset(
  math.clamp(pos.X,0,math.max(0,limit.X-floating.AbsoluteSize.X)),
  math.clamp(pos.Y,0,math.max(0,limit.Y-floating.AbsoluteSize.Y))
 )
end)
connect(UIS.InputEnded,function(input)
 if input~=dragInput then return end
 dragInput=nil
 if not moved and floating.Visible and not busy then toggleMenu() end
end)
-- Arraste preciso do menu, independente da posição do cursor sobre a GUI.
local dragHeader=create("Frame",frame,{
 Name="DragHeader",Position=UDim2.fromOffset(0,0),
 Size=UDim2.fromOffset(405,46),BackgroundTransparency=1,
 Active=true,ZIndex=5
})
local menuDrag, menuOrigin, menuStart
local function moveMenu(point)
 if not menuDrag or busy or minimized then return end
 local delta=point-menuOrigin
 frame.Position=UDim2.new(menuStart.X.Scale,menuStart.X.Offset+delta.X,
  menuStart.Y.Scale,menuStart.Y.Offset+delta.Y)
end
connect(dragHeader.InputBegan,function(input)
 if busy or minimized or menuDrag then return end
 if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
 menuDrag=input
 menuOrigin=input.UserInputType==Enum.UserInputType.MouseButton1 and UIS:GetMouseLocation() or Vector2.new(input.Position.X,input.Position.Y)
 menuStart=frame.Position
end)
connect(UIS.InputChanged,function(input)
 if not menuDrag then return end
 if menuDrag.UserInputType==Enum.UserInputType.Touch and input==menuDrag then
  moveMenu(Vector2.new(input.Position.X,input.Position.Y))
 elseif menuDrag.UserInputType==Enum.UserInputType.MouseButton1 and input.UserInputType==Enum.UserInputType.MouseMovement then
  moveMenu(UIS:GetMouseLocation())
 end
end)
connect(RunService.RenderStepped,function()
 if menuDrag and menuDrag.UserInputType==Enum.UserInputType.MouseButton1 then
  if not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then menuDrag=nil return end
  moveMenu(UIS:GetMouseLocation())
 end
end)
connect(UIS.InputEnded,function(input)
 if input==menuDrag then menuDrag=nil end
end)
connect(UIS.WindowFocusReleased,function() menuDrag=nil end)
local sidebar=create("ScrollingFrame",frame,{Position=UDim2.fromOffset(10,52),Size=UDim2.fromOffset(142,254),BackgroundColor3=Color3.fromRGB(22,22,30),BorderSizePixel=0,CanvasSize=UDim2.fromOffset(0,430),ScrollBarThickness=4,ScrollingEnabled=true,ElasticBehavior=Enum.ElasticBehavior.WhenScrollable})
round(sidebar,8)
label(sidebar,"GAMES",12,5,120,22,11,muted)
S.page=create("Frame",frame,{Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,333),BackgroundTransparency=1})
S.tab=button(sidebar,"🏀 Queimada",7,32,128,34)
S.tab.BackgroundColor3=Color3.fromRGB(48,35,68)
label(S.page,"Queimada",8,0,302,25,19,purple).TextXAlignment=Enum.TextXAlignment.Center
label(S.page,"Auto Grab • Performance Edition",8,26,302,19,11,muted).TextXAlignment=Enum.TextXAlignment.Center
create("UIGradient", create("Frame", S.page, {Position = UDim2.fromOffset(48, 47), Size = UDim2.fromOffset(222, 2), BackgroundColor3 = white, BorderSizePixel = 0}), {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 180)), ColorSequenceKeypoint.new(0.5, purple), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))})})
local toggle=button(S.page,"AUTO GRAB — OFF",8,52,302,32)
toggle.BackgroundColor3=Color3.fromRGB(70,30,42)
create("UIStroke",toggle,{Color=purple,Thickness=1})
local function switch(text,y,initial,callback)
 local row=create("Frame",S.page,{Position=UDim2.fromOffset(8,y),Size=UDim2.fromOffset(302,32),BackgroundColor3=Color3.fromRGB(28,28,37),BorderSizePixel=0})
 round(row,7)
 label(row,text,10,0,230,32,12,white)
 local btn=button(row,"",248,5,44,22)
 round(btn,11)
 local knob=create("Frame",btn,{Size=UDim2.fromOffset(16,16),BackgroundColor3=white,BorderSizePixel=0})
 round(knob,8)
 local state=initial
 local function refresh()
  btn.BackgroundColor3=state and purple or Color3.fromRGB(55,55,65)
  knob.Position=UDim2.fromOffset(state and 25 or 3,3)
 end
 connect(btn.MouseButton1Click,function()
  state=not state
  refresh()
  callback(state)
 end)
 refresh()
 return function(novoEstado)
  state=novoEstado==true
  refresh()
 end
end
switch("Adaptive Ping",90,false,function(state) S.adaptivePing=state end)
switch("Círculo de alcance",127,false,function(state) S.showCircle=state end)
switch("Highlight da bola",164,false,function(state)
 S.showHighlight=state
 for obj,highlight in pairs(S.highlights) do
  if highlight.Parent then highlight.Enabled=state else S.highlights[obj]=nil end
 end
end)
env.PhantomNoCooldown = false
env.PhantomNoCooldownSwitch = switch("Coletar a Bola Sem Cooldown",201,false,function(state) env.PhantomNoCooldown = state end)
env.PhantomThrowBack = false
env.PhantomThrowBackSwitch = switch("Devolver pro Arremessador",238,false,function(state) env.PhantomThrowBack = state end)
local pingLabel=label(S.page,"Ping: --",8,274,135,20,11,muted)
local effectiveLabel=label(S.page,"Efetivo: --",155,274,155,20,11,muted)
pingLabel.Visible=false
effectiveLabel.Visible=false
local minus=button(S.page,"−",8,298,35,28)
local plus=button(S.page,"+",275,298,35,28)
local timing=button(S.page,"400 ms",49,298,220,28)
timing.Active=false
local function adjust(amount)
 S.anticipation=math.clamp(S.anticipation+amount,0.1,0.8)
 timing.Text=string.format("%d ms",math.round(S.anticipation*1000))
end
connect(minus.MouseButton1Click,function() adjust(-0.025) end)
connect(plus.MouseButton1Click,function() adjust(0.025) end)
hubFooter=label(frame,"●  Sistema Online",16,318,250,22,11,green)
hubCredit=label(frame,"By Yang",420,318,65,22,11,muted)
do
	local grip = button(frame, "▶", 0, 0, 18, 18)
	grip.Name = "ResizeGrip"
	grip.AnchorPoint = Vector2.new(1, 1)
	grip.Position = UDim2.new(1, -2, 1, -2)
	grip.Rotation = 45
	grip.TextSize = 11
	grip.BackgroundColor3 = Color3.fromRGB(48, 35, 68)
	grip.ZIndex = 10
	create("UIStroke", grip, { Color = purple, Thickness = 1 })
	local resizing, startPos, startSize, startAbs
	connect(grip.InputBegan, function(input)
		if input.UserInputType ~= Enum.UserInputType.MouseButton1 and input.UserInputType ~= Enum.UserInputType.Touch then return end
		resizing = input
		startPos = Vector2.new(input.Position.X, input.Position.Y)
		startSize = frame.Size
		startAbs = frame.AbsolutePosition
	end)
	connect(UIS.InputChanged, function(input)
		if not resizing then return end
		if resizing.UserInputType == Enum.UserInputType.Touch then
			if input ~= resizing then return end
		elseif input.UserInputType ~= Enum.UserInputType.MouseMovement then
			return
		end
		local delta = Vector2.new(input.Position.X, input.Position.Y) - startPos
		local vp = workspace.CurrentCamera.ViewportSize
		local maxW = math.max(490, vp.X - startAbs.X)
		local maxH = math.max(390, vp.Y - startAbs.Y)
		local novoW = math.clamp(startSize.X.Offset + delta.X, 490, maxW)
		local novoH = math.clamp(startSize.Y.Offset + delta.Y, 390, maxH)
		frame.Size = UDim2.fromOffset(novoW, novoH)
		frame:SetAttribute("HubWidth", novoW)
		if env.PhantomEscalaHub then env.PhantomEscalaHub() end
		sidebar.Size = UDim2.fromOffset(142, math.max(120, novoH - 96))
		hubFooter.Position = UDim2.fromOffset(16, novoH - 32)
		hubCredit.Position = UDim2.fromOffset(novoW - 70, novoH - 32)
	end)
	connect(UIS.InputEnded, function(input)
		if input == resizing then resizing = nil end
	end)
end
-- CACHE DO PERSONAGEM

S.character = nil
S.root = nil
S.humanoid = nil
S.ringHeight = 2.8

local function updateCharacter()
    S.character = player.Character

    S.root = S.character
        and S.character:FindFirstChild("HumanoidRootPart")

    S.humanoid = S.character
        and S.character:FindFirstChildOfClass("Humanoid")

    if S.root and S.humanoid then
        S.ringHeight = S.humanoid.HipHeight+S.root.Size.Y/2

        if S.humanoid.RigType == Enum.HumanoidRigType.R6 then
            local leg = S.character:FindFirstChild("Left Leg")

            S.ringHeight = S.ringHeight
                +(leg and leg.Size.Y or 2)
        end
    end
end

updateCharacter()

connect(player.CharacterAdded,function()
    task.defer(updateCharacter)
end)

connect(player.CharacterRemoving,function()
    S.character = nil
    S.root = nil
    S.humanoid = nil
end)

-- CÍRCULO DE ALTO DESEMPENHO
-- Apenas um objeto.

S.idleRadius = 8
S.visualRadius = S.idleRadius
S.desiredRadius = S.idleRadius
S.lastValidRadius = S.idleRadius
S.lastValidTime = -math.huge

S.expandSmoothness = 5
S.shrinkSmoothness = 3
S.maxRadiusChange = 60

S.ringThickness = 0.10
S.ringColor = purple

S.ring = create("CylinderHandleAdornment",workspace,{
    Name = "YangPerformanceRing",
    Color3 = purple,
    Transparency = 0.15,
    AlwaysOnTop = false,
    Height = 0.05,
    Radius = S.idleRadius,
    Visible = false
})

-- Verifica suporte à abertura central.

S.innerRadiusSupported = pcall(function()
    S.ring.InnerRadius = S.idleRadius-S.ringThickness
end)

if not S.innerRadiusSupported then
    warn("[YANG] InnerRadius indisponível.")
end

S.previousRadius = -1
S.previousColor = nil
S.bestRadius = nil
S.ballReady = false
S.lastReadyTime = -math.huge

local function updateRing(dt)
    if not S.enabled
        or not S.showCircle
        or not S.innerRadiusSupported then

        if S.ring.Visible then
            S.ring.Visible = false
        end

        return
    end

    if not S.root or not S.root.Parent then
        updateCharacter()

        if not S.root then
            S.ring.Visible = false
            return
        end
    end

    if S.ring.Adornee ~= S.root then
        S.ring.Adornee = S.root
    end

    local now = os.clock()

    -- Mantém o maior raio visual até reiniciar o Auto Grab.
    if S.bestRadius then
        S.desiredRadius = math.max(S.desiredRadius,S.bestRadius)
    end

    local visualDt = math.min(dt,0.05)

    local smoothing = S.desiredRadius > S.visualRadius
        and S.expandSmoothness
        or S.shrinkSmoothness

    local alpha = 1-math.exp(-smoothing*visualDt)
    local difference = S.desiredRadius-S.visualRadius
    local maxChange = S.maxRadiusChange*visualDt

    S.visualRadius = S.visualRadius+math.clamp(
        difference*alpha,
        -maxChange,
        maxChange
    )

    -- Atualiza tamanho apenas quando necessário.

    if math.abs(S.visualRadius-S.previousRadius) >= 0.01 then

        if S.visualRadius < S.ring.Radius then
            S.ring.InnerRadius = math.max(
                0,S.visualRadius-S.ringThickness
            )

            S.ring.Radius = S.visualRadius
        else
            S.ring.Radius = S.visualRadius

            S.ring.InnerRadius = math.max(
                0,S.visualRadius-S.ringThickness
            )
        end

        S.previousRadius = S.visualRadius
    end

    -- Cor suave do círculo.

    local ready = S.ballReady
        or now-S.lastReadyTime < 0.15

    local targetColor = ready and green or purple

    S.ringColor = S.ringColor:Lerp(
        targetColor,
        1-math.exp(-10*visualDt)
    )

    if not S.previousColor
        or math.abs(S.ringColor.R-S.previousColor.R) > 0.005
        or math.abs(S.ringColor.G-S.previousColor.G) > 0.005
        or math.abs(S.ringColor.B-S.previousColor.B) > 0.005 then

        S.ring.Color3 = S.ringColor
        S.previousColor = S.ringColor
    end

    -- Acompanha o personagem sem suavizar a posição.

    local center = S.root.Position
        -Vector3.new(0,S.ringHeight-0.08,0)

    S.ring.CFrame = S.root.CFrame:ToObjectSpace(
        CFrame.new(center)
        *CFrame.Angles(math.rad(90),0,0)
    )

    if not S.ring.Visible then
        S.ring.Visible = true
    end
end

-- HIGHLIGHT VERMELHO FIXO

local function removeHighlight(obj)
    local highlight = S.highlights[obj]

    if not highlight then return end

    -- Adiado: pegar/equipar/largar reparenta a bola no mesmo frame;
    -- so destroi se ela sumiu mesmo (sem pai).
    task.defer(function()
        pcall(function()
            if S.highlights[obj] ~= highlight then return end
            if obj.Parent then
                highlight.Enabled = S.showHighlight
                return
            end
            highlight:Destroy()
            S.highlights[obj] = nil
        end)
    end)
end

local function addHighlight(obj)
    local atual = S.highlights[obj]
    if atual then
        if atual.Parent then
            atual.Enabled = S.showHighlight
            return
        end
        S.highlights[obj] = nil
    end

    if not obj:IsA("Model")
        and not obj:IsA("Tool")
        and not obj:IsA("BasePart") then

        return
    end

    S.highlights[obj] = create("Highlight",obj,{
        Name = "YangBallHighlight",
        Adornee = obj,
        FillColor = red,
        OutlineColor = red,
        FillTransparency = 0.50,
        OutlineTransparency = 0,
        DepthMode = Enum.HighlightDepthMode.AlwaysOnTop,
        Enabled = S.showHighlight
    })
end

-- Identifica a bola equipada.
-- Evita destacar o personagem inteiro.

local function inspectBall(obj)
    if obj.Name ~= "Dodgeball" then return end

    if obj:IsA("Tool") then
        local model = obj:FindFirstChild("Dodgeball")

        if model and model:IsA("Model") then
            addHighlight(model)
        else
            local handle = obj:FindFirstChild("Handle")

            if handle and handle:IsA("BasePart") then
                addHighlight(handle)
            end
        end

    elseif obj:IsA("Model") then
        addHighlight(obj)
    end
end

-- Bola no chão.

for _,obj in ipairs(workspace:GetChildren()) do
    inspectBall(obj)
end

connect(workspace.ChildAdded,inspectBall)

connect(workspace.ChildRemoved,function(obj)
    removeHighlight(obj)
end)

-- Bolas equipadas pelos jogadores.

for _,obj in ipairs(characters:GetDescendants()) do
    if obj.Name == "Dodgeball" then
        inspectBall(obj)
    end
end

connect(characters.DescendantAdded,function(obj)
    if obj.Name == "Dodgeball" then
        inspectBall(obj)

    elseif obj.Name == "Handle" then
        local parent = obj.Parent

        if parent and parent.Name == "Dodgeball" then
            inspectBall(parent)
        end
    end
end)

connect(characters.DescendantRemoving,function(obj)
    if S.highlights[obj] then
        removeHighlight(obj)
    end
end)

-- Varredura periodica: garante highlight mesmo se o evento de adicao se
-- perder na troca (pegar/largar/equip/arremessar) ou o remove disparar antes.
local cicloVarredura = 0
task.spawn(function()
    while not destroyed do
        task.wait(1)
        if destroyed then break end
        cicloVarredura = cicloVarredura + 1
        pcall(function()
            for obj, hl in pairs(S.highlights) do
                if not hl.Parent then S.highlights[obj] = nil end
            end
        end)
        pcall(function()
            for _, obj in ipairs(workspace:GetChildren()) do inspectBall(obj) end
        end)
        pcall(function()
            for _, obj in ipairs(temp:GetChildren()) do inspectBall(obj) end
        end)
        if cicloVarredura % 3 == 0 then
            pcall(function()
                for _, obj in ipairs(characters:GetDescendants()) do
                    if obj.Name == "Dodgeball" then inspectBall(obj) end
                end
            end)
        end
    end
end)


-- ADAPTIVE PING

local lastPingUpdate = -math.huge

local function updatePing(now)
    if now-lastPingUpdate < 0.25 then return end

    lastPingUpdate = now

    local success,ping = pcall(function()
        return player:GetNetworkPing()*2000
    end)

    if success and type(ping) == "number" then
        S.currentPing = math.max(ping,0)
        S.pingAvailable = true

        if not S.smoothPing then
            S.smoothPing = S.currentPing
        else
            local alpha = S.currentPing > S.smoothPing
                and 0.60 or 0.15

            S.smoothPing = S.smoothPing
                +(S.currentPing-S.smoothPing)*alpha
        end
    else
        S.pingAvailable = false
    end

    S.compensation = math.clamp(
        ((S.smoothPing or S.basePing)-S.basePing)*0.5,
        0,180
    )/1000
end

local function getAnticipation()
    return S.anticipation
        +(S.adaptivePing and S.compensation or 0)
end

-- IDENTIFICAÇÃO DO ALVO
-- Usa o highlight original do jogo.

local function isLocalTarget(highlight)
    if not highlight
        or not highlight:IsA("Highlight")
        or not highlight.Enabled then

        return false
    end

    local color = highlight.FillColor

    return color.R >= 0.95
        and math.abs(color.G-90/255) <= 0.08
        and math.abs(color.B-90/255) <= 0.08
end

-- BOLAS EM MOVIMENTO

local function track(obj)
    if obj.Name ~= "Dodgeball" then return end
    if S.tracked[obj] then return end

    S.tracked[obj] = {
        handle = obj:FindFirstChild("Handle"),
        highlight = obj:FindFirstChild("DodgeballTargetHighlight"),
        lastPosition = nil,
        lastTime = nil,
        velocity = nil,
        triggered = false,
        thrower = nil
    }

    local h0 = S.tracked[obj].handle
    if h0 then
        local melhorP = nil
        local melhorD = 12
        for _, p in ipairs(Players:GetPlayers()) do
            if p ~= player and p.Character then
                local r0 = p.Character:FindFirstChild("HumanoidRootPart")
                if r0 then
                    local d0 = (r0.Position - h0.Position).Magnitude
                    if d0 < melhorD then melhorP = p; melhorD = d0 end
                end
            end
        end
        S.tracked[obj].thrower = melhorP
    end

    addHighlight(obj)
end

for _,obj in ipairs(temp:GetChildren()) do
    track(obj)
end

connect(temp.ChildAdded,track)

connect(temp.ChildRemoved,function(obj)
    S.tracked[obj] = nil
    removeHighlight(obj)
end)

-- Coletar a Bola Sem Cooldown: prompts SO da bola com HoldDuration=0 (pegar instantaneo)
do
    local PPS = game:GetService("ProximityPromptService")
    local origPrompts = {}
    local function ehPromptDaBola(prompt)
        local no = prompt.Parent
        local nivel = 0
        while no and nivel < 6 do
            if string.lower(no.Name or ""):find("dodgeball", 1, true) then
                return true
            end
            no = no.Parent
            nivel = nivel + 1
        end
        local texto = string.lower((prompt.ActionText or "") .. " " .. (prompt.ObjectText or "") .. " " .. (prompt.Name or ""))
        return texto:find("dodgeball", 1, true) ~= nil or texto:find("bola", 1, true) ~= nil
    end
    local function otimizarPrompt(prompt)
        if not prompt:IsA("ProximityPrompt") then return end
        if not ehPromptDaBola(prompt) then return end
        local orig = origPrompts[prompt]
        if not orig then
            orig = { H = prompt.HoldDuration, L = prompt.RequiresLineOfSight }
            origPrompts[prompt] = orig
        end
        if env.PhantomNoCooldown then
            prompt.HoldDuration = 0
            prompt.RequiresLineOfSight = false
        else
            prompt.HoldDuration = orig.H
            prompt.RequiresLineOfSight = orig.L
        end
    end
    local function aplicarPrompts()
        for _, prompt in pairs(game:GetDescendants()) do
            otimizarPrompt(prompt)
        end
    end
    pcall(aplicarPrompts)
    connect(game.DescendantAdded, function(obj)
        otimizarPrompt(obj)
    end)
    connect(PPS.PromptButtonHoldBegan, function(prompt)
        otimizarPrompt(prompt)
    end)
    task.spawn(function()
        local ultimoFlag = false
        while not destroyed do
            task.wait(0.5)
            if destroyed then break end
            local flag = env.PhantomNoCooldown == true
            if flag ~= ultimoFlag then
                ultimoFlag = flag
                pcall(aplicarPrompts)
            end
        end
    end)
end

-- ATIVAR / DESATIVAR

connect(toggle.MouseButton1Click,function()
    S.enabled = not S.enabled
    pingLabel.Visible = S.enabled
    effectiveLabel.Visible = S.enabled
    pingLabel.Text = "Ping: --"
    effectiveLabel.Text = "Efetivo: --"
    lastPingUpdate = -math.huge

    toggle.Text = S.enabled
        and "AUTO GRAB — ON"
        or "AUTO GRAB — OFF"

    toggle.BackgroundColor3 = S.enabled
        and Color3.fromRGB(25,100,65)
        or Color3.fromRGB(70,30,42)

    S.bestRadius = nil
    S.ballReady = false
    S.lastReadyTime = -math.huge
    S.lastValidTime = -math.huge

    S.visualRadius = S.idleRadius
    S.desiredRadius = S.idleRadius
    S.lastValidRadius = S.idleRadius

    S.ringColor = purple
    S.previousRadius = -1
    S.previousColor = nil

    for _,data in pairs(S.tracked) do
        data.lastPosition = nil
        data.lastTime = nil
        data.velocity = nil
    end

    if not S.enabled then
        S.ring.Visible = false
    end
end)

-- PREDIÇÃO DA TRAJETÓRIA

local lastUI = 0

connect(RunService.Heartbeat,function()
    if not S.enabled then return end
    local now = os.clock()

    updatePing(now)

    local effective = getAnticipation()

    -- Interface atualizada somente a cada 200 ms.

    if now-lastUI >= 0.2 then
        lastUI = now

        pingLabel.Text = S.pingAvailable
            and string.format("Ping: %.0f ms",S.currentPing)
            or "Ping: --"

        effectiveLabel.Text = string.format(
            "Efetivo: %.0f ms",effective*1000
        )

        pingLabel.TextColor3 =
            not S.pingAvailable and muted
            or S.currentPing >= 150 and red
            or S.currentPing >= 90
            and Color3.fromRGB(255,190,70)
            or green
    end

    S.bestRadius = nil
    S.ballReady = false

    if not S.enabled then return end
    if not next(S.tracked) then return end

    if not S.root or not S.root.Parent then
        updateCharacter()

        if not S.root then return end
    end

    local rootPosition = S.root.Position
    local bestEta = math.huge

    for obj,data in pairs(S.tracked) do

        if not data.handle
            or data.handle.Parent ~= obj then

            data.handle = obj:FindFirstChild("Handle")
        end

        if not data.highlight
            or data.highlight.Parent ~= obj then

            data.highlight = obj:FindFirstChild(
                "DodgeballTargetHighlight"
            )
        end

        local handle = data.handle

        if handle and handle:IsA("BasePart") then

            local pos = handle.Position

            if data.lastPosition and data.lastTime then

                local dt = now-data.lastTime

                if dt > 0 then

                    local velocity =
                        (pos-data.lastPosition)/dt

                    if velocity.Magnitude <= 500 then

                        data.velocity = data.velocity
                            and data.velocity:Lerp(
                                velocity,0.65
                            )
                            or velocity

                        if isLocalTarget(data.highlight) then

                            local offset = rootPosition-pos
                            local distance = offset.Magnitude
                            local speed = data.velocity.Magnitude

                            if env.PhantomThrowBack and speed > 5 then
                                local bDir = data.velocity.Unit
                                local melhorP2 = data.thrower
                                local melhorScore = math.huge
                                for _, p in ipairs(Players:GetPlayers()) do
                                    if p ~= player and p.Character then
                                        local r2 = p.Character:FindFirstChild("HumanoidRootPart")
                                        if r2 then
                                            local rel = r2.Position - pos
                                            local atras = rel:Dot(-bDir)
                                            if atras > 0 then
                                                local projetado = pos + (-bDir) * atras
                                                local score2 = (r2.Position - projetado).Magnitude
                                                if score2 < melhorScore then
                                                    melhorScore = score2
                                                    melhorP2 = p
                                                end
                                            end
                                        end
                                    end
                                end
                                if melhorP2 and melhorScore < 6 then
                                    data.thrower = melhorP2
                                end
                            end

                            if distance > 0.01 and speed > 5 then

                                local approach =
                                    data.velocity:Dot(offset.Unit)

                                if approach > 5 then

                                    local eta = distance/approach

                                    local radius =
                                        approach*effective

                                    local inside =
                                        distance <= radius

                                    if eta < bestEta then
                                        bestEta = eta
                                        S.bestRadius = radius
                                        S.desiredRadius = math.max(S.desiredRadius,radius)
                                    end

                                    if inside then
                                        S.ballReady = true
                                        S.lastReadyTime = now
                                    end

                                    if inside
                                        and (not data.triggered or (env.PhantomNoCooldown and not env.PhantomThrowBack and data.successAt and now - data.successAt > 0.35))
                                        and now-S.lastParry >= (env.PhantomNoCooldown and 0 or S.cooldown) then

                                        local success = executeParry()

                                        S.lastParry = now

                                        if success then
                                            data.triggered = true
                                            data.successAt = now
                                        end

                                        if success and env.PhantomThrowBack and data.thrower then
                                            local alvoDevolver = data.thrower
                                            task.spawn(function()
                                                local equipada = false
                                                for _ = 1, 12 do
                                                    task.wait(0.05)
                                                    local charM = player.Character
                                                    if charM and charM:FindFirstChild("Dodgeball", true) then
                                                        equipada = true
                                                        break
                                                    end
                                                end
                                                if not equipada then return end
                                                if not env.PhantomThrowBack then return end
                                                local charAlvo = alvoDevolver.Character
                                                if not charAlvo then return end
                                                local rootAlvo = charAlvo:FindFirstChild("Head") or charAlvo:FindFirstChild("HumanoidRootPart")
                                                if not rootAlvo then return end
                                                local destino = rootAlvo.Position
                                                local rootAlvoFull = charAlvo:FindFirstChild("HumanoidRootPart")
                                                if rootAlvoFull then
                                                    local camPos0 = workspace.CurrentCamera and workspace.CurrentCamera.CFrame.Position or destino
                                                    local distAlvo = (destino - camPos0).Magnitude
                                                    destino = destino + rootAlvoFull.AssemblyLinearVelocity * math.clamp(distAlvo / 120, 0, 0.4)
                                                end
                                                local camA = workspace.CurrentCamera
                                                local salvo = camA and camA.CFrame
                                                if camA then
                                                    camA.CFrame = CFrame.lookAt(camA.CFrame.Position, destino)
                                                end
                                                task.wait(0.03)
                                                if type(mousemove1click) == "function" and camA then
                                                    local vp, onScreen = camA:WorldToViewportPoint(destino)
                                                    if onScreen then
                                                        mousemove1click(vp.X, vp.Y)
                                                    else
                                                        executeParry()
                                                    end
                                                elseif type(mousemove1) == "function" and camA then
                                                    local vp, onScreen = camA:WorldToViewportPoint(destino)
                                                    if onScreen then
                                                        mousemove1(vp.X, vp.Y)
                                                        task.wait(0.03)
                                                    end
                                                    executeParry()
                                                else
                                                    executeParry()
                                                end
                                                if camA and salvo then
                                                    task.wait(0.05)
                                                    camA.CFrame = salvo
                                                end
                                            end)
                                        end
                                    end
                                end
                            end
                        end
                    end
                end
            end

            data.lastPosition = pos
            data.lastTime = now
        end
    end
end)

-- RENDERIZAÇÃO
-- Um único objeto por frame.

connect(RunService.RenderStepped,updateRing)

-- LIMPEZA AUTOMÁTICA

env.YangGrabCleanup = function()
    if destroyed then return end
    destroyed = true
    S.enabled = false
    if activeTween then activeTween:Cancel() end
    if env.PhantomSpreadCleanup then pcall(env.PhantomSpreadCleanup) end
    if env.YangAimCleanup then pcall(env.YangAimCleanup) end
    if env.YangPincelCleanup then pcall(env.YangPincelCleanup) end
    if env.PhantomPoolCleanup then pcall(env.PhantomPoolCleanup) end
    if env.PhantomEasterCleanup then pcall(env.PhantomEasterCleanup) end
    if env.YangBirdCleanup then pcall(env.YangBirdCleanup) end
    if env.YangVelhaCleanup then pcall(env.YangVelhaCleanup) end
    if env.YangSnakeCleanup then pcall(env.YangSnakeCleanup) end

    for _,connection in ipairs(S.connections) do
        connection:Disconnect()
    end

    for _,highlight in pairs(S.highlights) do
        highlight:Destroy()
    end

    table.clear(S.highlights)
    table.clear(S.tracked)
    table.clear(S.connections)

    S.ring:Destroy()
    gui:Destroy()
    env.YangGrabCleanup = nil
    env.YangVelhaCleanup = nil
    env.YangSnakeCleanup = nil
    env.YangBirdCleanup = nil
end

print("[YANG] Auto Grab V1.6 carregado!")
print("[YANG] Performance Edition")
print("[YANG] Single Object Ring")
print("[YANG] Red Ball Highlight")
print("[YANG] Adaptive Ping")
-- SEGUNDA ABA
S.hubPage=create("Frame",frame,{Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,449),BackgroundTransparency=1,Visible=false})
S.velhaTab=button(sidebar,"❌ Jogo da Velha",7,72,128,34)
S.birdPage=create("Frame",frame,{Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,254),BackgroundTransparency=1,Visible=false})
S.birdTab=button(sidebar,"🐤 Flappy Bird",7,152,128,34)
S.birdTab.TextSize=11
S.birdTab.TextXAlignment=Enum.TextXAlignment.Left
create("UIPadding",S.birdTab,{PaddingLeft=UDim.new(0,5),PaddingRight=UDim.new(0,22)})
label(sidebar,"📱",115,152,20,34,12,purple)
S.snakePage=create("Frame",frame,{Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,254),BackgroundTransparency=1,Visible=false})
S.snakeTab=button(sidebar,"🐍 Snake",7,192,128,34)
S.snakeTab.TextXAlignment=Enum.TextXAlignment.Left
create("UIPadding",S.snakeTab,{PaddingLeft=UDim.new(0,5)})
label(sidebar,"📱",115,192,20,34,12,purple)
S.settingsPage=create("Frame",frame,{Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,578),BackgroundTransparency=1,Visible=false})
S.settingsTab=button(sidebar,"⚙ Configurações",7,322,128,34)
S.settingsTab.TextSize=11
S.adminPage=create("Frame",frame,{Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,254),BackgroundTransparency=1,Visible=false})
S.adminTab=button(sidebar,"Admin detection Esp",7,358,128,24)
S.adminTab.TextSize=9
do
    local easterPageRef=create("Frame",frame,{Name="EasterEggsPage",Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,254),BackgroundTransparency=1,Visible=false})
    local easterTabRef=button(sidebar,"🥚 Item Spawn",7,388,128,32)
    easterTabRef.Name="EasterEggsTab"
    easterTabRef.TextSize=11
end
label(S.settingsPage,"Configurações",8,0,302,28,19,white)
label(S.settingsPage,"Tecla para abrir / fechar",8,50,302,25,13,muted)
S.bindButton=button(S.settingsPage,"H",8,82,302,36)
connect(S.bindButton.Activated,function()
 capturing=true
 S.bindButton.Text="Pressione uma tecla..."
end)
connect(UIS.InputBegan,function(input,processed)
 if input.UserInputType~=Enum.UserInputType.Keyboard then return end
 if capturing then
  capturing=false
  if input.KeyCode~=Enum.KeyCode.Unknown and input.KeyCode~=Enum.KeyCode.Escape then S.bindKey=input.KeyCode end
  S.bindButton.Text=S.bindKey.Name
 elseif not processed and not UIS:GetFocusedTextBox() and input.KeyCode==S.bindKey then
  toggleMenu()
 end
end)
label(S.settingsPage,"O botão ☯ também abre o menu.",8,130,302,24,12,muted)
local unload=button(S.settingsPage,"SELF DESTRUCT",8,180,302,34)
unload.BackgroundColor3=Color3.fromRGB(100,35,48)
label(S.settingsPage,"Remove o HUB e desativa todos os módulos.",8,220,302,24,11,muted)
connect(unload.Activated,function() if env.PhantomConfigSave then pcall(env.PhantomConfigSave,"self destruct") end; if env.YangGrabCleanup then env.YangGrabCleanup() end end)
S.aimPage=create("Frame",frame,{Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,509),BackgroundTransparency=1,Visible=false})
do
	local pincelPageRef=create("Frame",frame,{Name="AutoPincelPage",Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,509),BackgroundTransparency=1,Visible=false})
	local pincelTabRef=button(sidebar,"🖌 Auto Pincel - Tool",7,232,128,34)
	pincelTabRef.Name="AutoPincelTab"
	pincelTabRef.TextSize=11
end
do
	local poolPageRef=create("Frame",frame,{Name="PoolPage",Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,509),BackgroundTransparency=1,Visible=false})
	local poolTabRef=button(sidebar,"🎱 Sinuca",7,112,128,34)
	poolTabRef.Name="PoolTab"
	poolTabRef.TextSize=11
end
local aimTab=button(sidebar,"Aim Lock",7,282,128,34)
do
	local escalaOrig = {}
local function registrarOrigens(pg)
	for _, d in ipairs(pg:GetDescendants()) do
		if d:IsA("GuiObject") and not escalaOrig[d] then
			escalaOrig[d] = { pos = d.Position, size = d.Size, textSize = (d:IsA("TextLabel") or d:IsA("TextButton")) and d.TextSize or nil }
		end
	end
end
env.PhantomEscalaHub = function()
	local W = frame.Size.X.Offset
	local H = frame.Size.Y.Offset
	local sidebarW = math.clamp(W * 142 / 490, 110, 260)
	local pageX = sidebarW + 20
	local pageW = math.max(240, W - pageX - 10)
	sidebar.Size = UDim2.fromOffset(sidebarW, math.max(120, H - 96))
	local paginas = { S.page, S.hubPage, S.birdPage, S.snakePage, S.settingsPage, S.aimPage, S.adminPage, frame:FindFirstChild("AutoPincelPage"), frame:FindFirstChild("PoolPage"), frame:FindFirstChild("EasterEggsPage"), frame:FindFirstChild("WelcomePage") }
	for _, pg in ipairs(paginas) do
		if pg then
			if not escalaOrig[pg] then
				escalaOrig[pg] = { pos = pg.Position, size = pg.Size, designH = (pg.Size.Y.Offset >= 400 and pg.Size.Y.Offset + 96 or 390) }
				registrarOrigens(pg)
			end
			local o = escalaOrig[pg]
			local pageH = math.max(160, o.size.Y.Offset * (H / o.designH))
			local fx = math.clamp(pageW / o.size.X.Offset, 0.7, 1.8)
			local fy = math.clamp(pageH / o.size.Y.Offset, 0.7, 1.8)
			pg.Position = UDim2.fromOffset(pageX, 52)
			pg.Size = UDim2.fromOffset(pageW, pageH)
			for _, d in ipairs(pg:GetDescendants()) do
				local od = escalaOrig[d]
				if od and d:IsA("GuiObject") then
					local emLayout = d.Parent and d.Parent:FindFirstChildOfClass("UIListLayout") ~= nil
					if not emLayout then
						d.Position = UDim2.new(od.pos.X.Scale, od.pos.X.Offset * fx, od.pos.Y.Scale, od.pos.Y.Offset * fy)
					end
					d.Size = UDim2.new(od.size.X.Scale, od.size.X.Offset * fx, od.size.Y.Scale, od.size.Y.Offset * fy)
					if od.textSize and (d:IsA("TextLabel") or d:IsA("TextButton")) then
						d.TextSize = math.max(8, math.floor(od.textSize * fx + 0.5))
					end
				end
			end
		end
	end
	hubFooter.Position = UDim2.fromOffset(16, H - 32)
	hubCredit.Position = UDim2.fromOffset(W - 70, H - 32)
end
end

do
    local welcomePageRef=create("Frame",frame,{Name="WelcomePage",Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,254),BackgroundTransparency=1,Visible=false})
    env.PhantomWelcomeIntro = true
end
local function selectTab(which)
    env.PhantomCurrentTab = which
    local pincelPage=frame:FindFirstChild("AutoPincelPage")
    local pincelTab=sidebar:FindFirstChild("AutoPincelTab")
    local poolPage=frame:FindFirstChild("PoolPage")
    local poolTab=sidebar:FindFirstChild("PoolTab")
    local easterPage=frame:FindFirstChild("EasterEggsPage")
    local easterTab=sidebar:FindFirstChild("EasterEggsTab")
    local welcomePage=frame:FindFirstChild("WelcomePage")
    local welcomeTab=sidebar:FindFirstChild("WelcomeTab")
    S.page.Visible=which==1
    S.hubPage.Visible=which==2
    poolPage.Visible=which==3
    S.birdPage.Visible=which==4
    S.snakePage.Visible=which==5
    S.settingsPage.Visible=which==6
    pincelPage.Visible=which==7
    S.aimPage.Visible=which==8
    S.adminPage.Visible=which==9
    easterPage.Visible=which==10
    welcomePage.Visible=which==11
    activeHeight=(which==3 or which==7 or which==8) and 605 or (which==6 and 652 or (which==2 and 545 or (which==1 and 427 or 390)))
    local vpHub = workspace.CurrentCamera and workspace.CurrentCamera.ViewportSize or Vector2.new(1280, 720)
    local ehTouch = UIS.TouchEnabled
    local largHub = math.max(ehTouch and 260 or 300, math.min(frame:GetAttribute("HubWidth") or 490, vpHub.X * (ehTouch and 0.72 or 0.94)))
    local altHub = math.clamp(math.min(activeHeight, vpHub.Y * (ehTouch and 0.72 or 0.92)), ehTouch and 240 or 280, activeHeight)
    local tamAnt = frame.Size
    local estavaCentrada = frame.Position.X.Offset == -tamAnt.X.Offset / 2 and frame.Position.Y.Offset == -tamAnt.Y.Offset / 2
    frame.Size=UDim2.fromOffset(largHub,altHub)
    if estavaCentrada then
        frame.Position = UDim2.new(frame.Position.X.Scale, -largHub / 2, frame.Position.Y.Scale, -altHub / 2)
    end
    sidebar.Size=UDim2.fromOffset(142,activeHeight-96)
    hubFooter.Position=UDim2.fromOffset(16,activeHeight-32)
    hubCredit.Position=UDim2.fromOffset(frame.Size.X.Offset-70,activeHeight-32)
    for i,btn in ipairs({S.tab,S.velhaTab,poolTab,S.birdTab,S.snakeTab,S.settingsTab,pincelTab,aimTab}) do
        btn.BackgroundColor3=which==i and Color3.fromRGB(48,35,68) or Color3.fromRGB(30,30,40)
    end
    S.adminTab.BackgroundColor3=(which==9 and Color3.fromRGB(48,35,68) or Color3.fromRGB(30,30,40))
    if easterTab then easterTab.BackgroundColor3=(which==10 and Color3.fromRGB(48,35,68) or Color3.fromRGB(30,30,40)) end
    if welcomeTab then welcomeTab.BackgroundColor3=(which==11 and Color3.fromRGB(48,35,68) or Color3.fromRGB(30,30,40)) end
    if env.PhantomEscalaHub then env.PhantomEscalaHub() end
    if env.PhantomWelcomeIntro then
        sidebar.Visible = false
        if welcomePage then welcomePage.Position = UDim2.fromOffset(math.floor((frame.Size.X.Offset - 318) / 2), 52) end
    end
end
connect(S.tab.Activated,function() selectTab(1) end)
connect(S.velhaTab.Activated,function() selectTab(2) end)
connect(S.birdTab.Activated,function() selectTab(4) end)
connect(S.snakeTab.Activated,function() selectTab(5) end)
connect(S.settingsTab.Activated,function() selectTab(6) end)
connect(sidebar:FindFirstChild("AutoPincelTab").Activated,function() selectTab(7) end)
connect(aimTab.Activated,function() selectTab(8) end)
connect(S.adminTab.Activated,function() selectTab(9) end)
connect(sidebar:FindFirstChild("PoolTab").Activated,function() selectTab(3) end)
connect(sidebar:FindFirstChild("EasterEggsTab").Activated,function() selectTab(10) end)
selectTab(1)
selectTab(11)
S.gui = gui
S.frame = frame
S.sidebar = sidebar
S.create = create
S.label = label
S.button = button
S.round = round
S.connect = connect
S.white = white
S.purple = purple
S.green = green
S.muted = muted
S.red = red
S.TweenService = TweenService
S.UIS = UIS
S.Players = Players
S.player = player
S.toggle = toggle
S.pingLabel = pingLabel
S.effectiveLabel = effectiveLabel
S.timing = timing
env.PhantomShared = S
env.PhantomSelectTab = selectTab
