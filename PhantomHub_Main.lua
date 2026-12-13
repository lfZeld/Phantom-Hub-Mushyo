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
label(frame,"V1.0",165,8,190,28,11,muted) -- versao testes: bumpar a cada patch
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
local sidebar=create("ScrollingFrame",frame,{Position=UDim2.fromOffset(10,52),Size=UDim2.fromOffset(142,254),BackgroundColor3=Color3.fromRGB(22,22,30),BorderSizePixel=0,CanvasSize=UDim2.fromOffset(0,470),ScrollBarThickness=4,ScrollingEnabled=true,ElasticBehavior=Enum.ElasticBehavior.WhenScrollable})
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
local ultimoErroGrab = -999 -- v39 diag

connect(RunService.Heartbeat,function()
    local okG, errG = pcall(function() -- v39 diag: captura erro do loop com linha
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
    if not okG and os.clock() - ultimoErroGrab > 5 then
        ultimoErroGrab = os.clock()
        warn("[Grab] erro loop: " .. tostring(errG))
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
S.settingsPage=create("Frame",frame,{Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,614),BackgroundTransparency=1,Visible=false}) -- v111: altura p/ caber o switch AFK
S.settingsTab=button(sidebar,"⚙ Configurações",7,424,128,34) -- v97: ultimo da sidebar
S.settingsTab.TextSize=11
S.adminPage=create("Frame",frame,{Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,254),BackgroundTransparency=1,Visible=false})
S.adminTab=button(sidebar,"Admin detection Esp",7,392,128,24) -- v97: logo acima das Configuracoes
S.adminTab.TextSize=9
do
    local easterPageRef=create("Frame",frame,{Name="EasterEggsPage",Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,254),BackgroundTransparency=1,Visible=false})
    local easterTabRef=button(sidebar,"🥚 Item Spawn",7,272,128,32) -- v97: sobe p/ nao ficar entre Admin e Configuracoes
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
label(S.settingsPage,"Remove o HUB e desativa todos os módulos.",8,246,302,24,11,muted) -- v113: desceu p/ caber AFK
connect(unload.Activated,function() if env.PhantomConfigSave then pcall(env.PhantomConfigSave,"self destruct") end; if env.YangGrabCleanup then env.YangGrabCleanup() end end)
local afkBtn = button(S.settingsPage,"AFK CLICK (6 MIN): OFF",8,216,302,24) -- v113 (Testes): embaixo do SELF DESTRUCT (pedido do usuario)
afkBtn.BackgroundColor3=Color3.fromRGB(155,45,55)
create("UIStroke",afkBtn,{Color=purple,Thickness=1})
local function afkRefresh()
	local on = env.PhantomAfkOn == true
	afkBtn.Text = on and "AFK CLICK (6 MIN): ON" or "AFK CLICK (6 MIN): OFF"
	afkBtn.BackgroundColor3 = on and Color3.fromRGB(35,150,95) or Color3.fromRGB(155,45,55)
end
env.PhantomAfkSwitch = function(state) env.PhantomAfkOn = state == true; afkRefresh() end -- v112: aplicar(cfg) usa isto
connect(afkBtn.Activated, function() env.PhantomAfkSwitch(not (env.PhantomAfkOn == true)) end)
task.spawn(function() -- v112: 1 click no centro da tela a cada 6 minutos enquanto ligado
	while true do
		task.wait(360)
		if env.PhantomAfkOn then
			pcall(function()
				local vu = game:GetService("VirtualUser")
				local cam = workspace.CurrentCamera
				local vp = cam and cam.ViewportSize
				local cx = vp and vp.X / 2 or 0
				local cy = vp and vp.Y / 2 or 0
				vu:SendMouseButtonEvent(cx, cy, 0, true, game, 0)
				task.wait(0.08)
				vu:SendMouseButtonEvent(cx, cy, 0, false, game, 0)
			end)
		end
	end
end)
afkRefresh()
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
do
	local okFarmTab, errFarmTab = pcall(function() -- v40 resiliente: se falhar, o hub carrega o resto e o warn mostra a linha
		local farmPageRef=create("Frame",frame,{Name="FarmPage",Position=UDim2.fromOffset(162,52),Size=UDim2.fromOffset(318,254),BackgroundTransparency=1,Visible=false})
		local farmTabRef=button(sidebar,"Farms",7,312,128,32) -- v97: aba renomeada e reposicionada (acima do Aim Lock)
		farmTabRef.Name="FarmTab"
		farmTabRef.TextSize=11
	end)
	if not okFarmTab then warn("[FarmOvo] erro criando aba farm: " .. tostring(errFarmTab)) end
end
local aimTab=button(sidebar,"Aim Lock",7,352,128,34) -- v97: abaixo do Farms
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
	local paginas = { S.page, S.hubPage, S.birdPage, S.snakePage, S.settingsPage, S.aimPage, S.adminPage, frame:FindFirstChild("AutoPincelPage"), frame:FindFirstChild("PoolPage"), frame:FindFirstChild("EasterEggsPage"), frame:FindFirstChild("WelcomePage"), frame:FindFirstChild("FarmPage") }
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
    local farmPage=frame:FindFirstChild("FarmPage")
    local farmTab=sidebar:FindFirstChild("FarmTab")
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
    if farmPage then farmPage.Visible=which==12 end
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
    if farmTab then farmTab.BackgroundColor3=(which==12 and Color3.fromRGB(48,35,68) or Color3.fromRGB(30,30,40)) end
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
do local farmTabBtn = sidebar:FindFirstChild("FarmTab"); if farmTabBtn then connect(farmTabBtn.Activated,function() selectTab(12) end) end end -- v40 resiliente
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
do
-- YANG | JOGO DA VELHA V1.3 PRO
print("[load] Velha") -- v38 diag
-- Advanced Strategy Engine
-- Minimax + Transposition Cache + Offensive Analysis

local Players = game:GetService("Players")
local UIS = game:GetService("UserInputService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")
local ENV = getgenv and getgenv() or _G
local RNG = Random.new()

if ENV.YangVelhaCleanup then
    pcall(ENV.YangVelhaCleanup)
end

local function findStructures()
    local map = workspace:FindFirstChild("Map")
    local island = map and map:FindFirstChild("Isle Construct 2")
    return island and island:FindFirstChild("Structures")
end

local enabled = false
local running = true
local minimized = false
local moveDelay = 2

local wins, draws, losses = 0, 0, 0

local currentTable
local currentSymbol
local lastAction
local lastResult
local lastBoard
local pending

local positions = {
    "11", "12", "13",
    "21", "22", "23",
    "31", "32", "33"
}

local winningLines = {
    {1, 2, 3},
    {4, 5, 6},
    {7, 8, 9},
    {1, 4, 7},
    {2, 5, 8},
    {3, 6, 9},
    {1, 5, 9},
    {3, 5, 7}
}

local priority = {
    1, 3, 7, 9, 5, 2, 4, 6, 8
}

local corners = {
    [1] = true,
    [3] = true,
    [7] = true,
    [9] = true
}

local oppositeCorners = {
    [1] = 9,
    [3] = 7,
    [7] = 3,
    [9] = 1
}

local minimaxCache = {}
local offensiveCache = {}

local function opponent(symbol)
    return symbol == "X" and "O" or "X"
end

local function boardKey(board)
    return table.concat(board, "|")
end

local function countPieces(board)
    local count = 0

    for i = 1, 9 do
        if board[i] ~= "" then
            count += 1
        end
    end

    return count
end

local function getWinner(board)
    for _, line in ipairs(winningLines) do
        local a, b, c = line[1], line[2], line[3]

        if board[a] ~= ""
            and board[a] == board[b]
            and board[a] == board[c]
        then
            return board[a]
        end
    end

    for i = 1, 9 do
        if board[i] == "" then
            return nil
        end
    end

    return "Draw"
end

-- =========================================
-- MINIMAX COM CACHE EXATO
-- =========================================

local function minimax(board, turn, me)
    local result = getWinner(board)

    if result then
        local empty = 9 - countPieces(board)

        if result == me then
            return 10 + empty
        elseif result == opponent(me) then
            return -10 - empty
        else
            return 0
        end
    end

    local key =
        boardKey(board) .. ":" .. turn .. ":" .. me

    local cached = minimaxCache[key]

    if cached ~= nil then
        return cached
    end

    local maximizing = turn == me
    local best = maximizing and -math.huge or math.huge

    for _, i in ipairs(priority) do
        if board[i] == "" then
            board[i] = turn

            local score = minimax(
                board,
                opponent(turn),
                me
            )

            board[i] = ""

            if maximizing then
                best = math.max(best, score)
            else
                best = math.min(best, score)
            end
        end
    end

    minimaxCache[key] = best

    return best
end

-- =========================================
-- DETECÇÃO DE AMEAÇAS
-- =========================================

local function countThreats(board, symbol)
    if getWinner(board) then
        return 0
    end

    local threats = 0

    for i = 1, 9 do
        if board[i] == "" then
            board[i] = symbol

            if getWinner(board) == symbol then
                threats += 1
            end

            board[i] = ""
        end
    end

    return threats
end

local function countForks(board, symbol)
    if getWinner(board) then
        return 0
    end

    local forks = 0

    for i = 1, 9 do
        if board[i] == "" then
            board[i] = symbol

            if not getWinner(board)
                and countThreats(board, symbol) >= 2
            then
                forks += 1
            end

            board[i] = ""
        end
    end

    return forks
end

local function countOpenLines(board, symbol)
    local enemy = opponent(symbol)
    local score = 0

    for _, line in ipairs(winningLines) do
        local blocked = false
        local pieces = 0

        for _, i in ipairs(line) do
            if board[i] == enemy then
                blocked = true
                break
            elseif board[i] == symbol then
                pieces += 1
            end
        end

        if not blocked then
            score += pieces * pieces
        end
    end

    return score
end
-- =========================================
-- SIMULAÇÃO OFENSIVA COMPLETA
-- =========================================

local function offensiveSearch(board, turn, me)
    local result = getWinner(board)

    if result == me then
        return 1
    elseif result == opponent(me) then
        return -1
    elseif result == "Draw" then
        return 0
    end

    local key =
        boardKey(board) .. ":" .. turn .. ":" .. me

    local cached = offensiveCache[key]

    if cached ~= nil then
        return cached
    end

    local moves = {}
    local bestSafety = -math.huge

    for _, i in ipairs(priority) do
        if board[i] == "" then
            board[i] = turn

            local safety = minimax(
                board,
                opponent(turn),
                turn
            )

            board[i] = ""

            bestSafety = math.max(
                bestSafety,
                safety
            )

            moves[#moves + 1] = {
                index = i,
                safety = safety
            }
        end
    end

    local value

    if turn == me then
        value = -math.huge

        for _, move in ipairs(moves) do
            if move.safety == bestSafety then
                board[move.index] = turn

                local outcome = offensiveSearch(
                    board,
                    opponent(turn),
                    me
                )

                board[move.index] = ""

                value = math.max(value, outcome)
            end
        end
    else
        local total = 0
        local totalWeight = 0

        for _, move in ipairs(moves) do
            -- Modelo de adversário:
            -- favorece boas jogadas, mas admite erros.

            local weight

            if move.safety == bestSafety then
                weight = 6
            elseif move.safety >= 0 then
                weight = 3
            else
                weight = 1
            end

            board[move.index] = turn

            local outcome = offensiveSearch(
                board,
                opponent(turn),
                me
            )

            board[move.index] = ""

            total += outcome * weight
            totalWeight += weight
        end

        value = total / totalWeight
    end

    offensiveCache[key] = value

    return value
end

-- =========================================
-- ANÁLISE DAS RESPOSTAS ADVERSÁRIAS
-- =========================================

local function analyzeReplies(board, symbol)
    if getWinner(board) then
        return 0, 0, 0
    end

    local enemy = opponent(symbol)

    local replies = 0
    local winningReplies = 0
    local dangerousReplies = 0

    for i = 1, 9 do
        if board[i] == "" then
            board[i] = enemy
            replies += 1

            local score = minimax(
                board,
                symbol,
                symbol
            )

            if score > 0 then
                winningReplies += 1
            elseif score < 0 then
                dangerousReplies += 1
            end

            board[i] = ""
        end
    end

    local chance = replies > 0
        and winningReplies / replies
        or 0

    return chance, winningReplies, dangerousReplies
end

-- =========================================
-- MOTOR ESTRATÉGICO V1.3
-- =========================================

local function bestMove(board, symbol)
    if getWinner(board) then
        return nil
    end

    local enemy = opponent(symbol)
    local pieces = countPieces(board)

    local enemyThreatsBefore =
        countThreats(board, enemy)

    local enemyForksBefore =
        countForks(board, enemy)

    local bestSafety = -math.huge
    local candidates = {}

    -- CAMADA 1: SEGURANÇA MATEMÁTICA

    for _, i in ipairs(priority) do
        if board[i] == "" then
            board[i] = symbol

            local safety = minimax(
                board,
                enemy,
                symbol
            )

            board[i] = ""

            if safety > bestSafety then
                bestSafety = safety
                candidates = {i}
            elseif safety == bestSafety then
                candidates[#candidates + 1] = i
            end
        end
    end

    if #candidates == 0 then
        return nil
    end

    -- CAMADA 2: INTELIGÊNCIA OFENSIVA

    local evaluated = {}
    local bestStrategy = -math.huge

    for _, i in ipairs(candidates) do
        local opposite = oppositeCorners[i]

        local ownsOpposite =
            opposite and board[opposite] == symbol

        board[i] = symbol

        local result = getWinner(board)

        local threats =
            countThreats(board, symbol)

        local enemyThreats =
            countThreats(board, enemy)

        local forks =
            countForks(board, symbol)

        local enemyForks =
            countForks(board, enemy)

        local chance, winningReplies, dangerous =
            analyzeReplies(board, symbol)

        local expected = offensiveSearch(
            board,
            enemy,
            symbol
        )

        local score = 0
        local strategy = "Pressão estratégica"

        -- Probabilidade ofensiva estimada

        score += expected * 120
        score += chance * 40
        score += winningReplies * 2

        -- Pressão e armadilhas

        score += threats * 12
        score += forks * 7

        score -= enemyThreats * 50
        score -= enemyForks * 8
        score -= dangerous * 20

        score += countOpenLines(board, symbol) * 2
        score -= countOpenLines(board, enemy)

        -- Aberturas pelos cantos

        if pieces == 0 then
            if corners[i] then
                score += 200
                strategy = "Abertura pelo canto"
            elseif i == 5 then
                score += 5
                strategy = "Controle central"
            end

        elseif corners[i] then
            score += 5
            strategy = "Controle dos cantos"

            if ownsOpposite then
                score += 10
                strategy = "Cantos opostos"
            end

        elseif i == 5 then
            score += 6
            strategy = "Controle central"

        else
            strategy = "Ataque lateral"
        end

        -- Classificação estratégica

        if result == symbol then
            score += 100000
            strategy = "Vitória imediata"

        elseif threats >= 2
            and enemyThreats == 0
        then
            score += 1000
            strategy = "Dupla ameaça"

        elseif enemyThreatsBefore > 0
            and enemyThreats == 0
        then
            score += 30

            if threats > 0 then
                strategy = "Contra-ataque"
            else
                strategy = "Bloqueio imediato"
            end

        elseif enemyForksBefore > enemyForks then
            score += 15
            strategy = "Defesa contra armadilha"

        elseif threats == 1 then
            score += 15
            strategy = "Jogada forçada"

        elseif forks > 0 then
            score += 10
            strategy = "Preparando dupla ameaça"

        elseif chance > 0 and pieces > 0 then
            strategy = "Induzindo erro"

        elseif bestSafety == 0 and pieces >= 6 then
            strategy = "Garantindo empate"
        end

        board[i] = ""

        evaluated[i] = {
            score = score,
            strategy = strategy,
            expected = expected
        }

        bestStrategy = math.max(
            bestStrategy,
            score
        )
    end

    -- CAMADA 3: VARIAÇÃO SEGURA

    local finalMoves = {}

    for _, i in ipairs(candidates) do
        if evaluated[i].score >= bestStrategy - 2 then
            finalMoves[#finalMoves + 1] = i
        end
    end

    local selected = finalMoves[
        RNG:NextInteger(1, #finalMoves)
    ]

    return selected,
        bestSafety,
        evaluated[selected].strategy
end

-- =========================================
-- DETECÇÃO DAS MESAS
-- =========================================

local function detectTable()
    local character = LP.Character

    local humanoid = character
        and character:FindFirstChildOfClass("Humanoid")

    local seat = humanoid and humanoid.SeatPart

    if not seat then
        return nil
    end

    local Structures = findStructures()
    if not Structures then return nil end
    for _, name in ipairs({
        "TicTacToe1",
        "TicTacToe2"
    }) do
        local model = Structures:FindFirstChild(name)

        if model and seat:IsDescendantOf(model) then
            return model, seat
        end
    end

    return nil
end

local function detectSymbol(model, seat)
    local tableModel = model:FindFirstChild("Table")

    if not tableModel then
        return nil
    end

    local left = tableModel:FindFirstChild("ArrowLeft")
    local right = tableModel:FindFirstChild("ArrowRight")

    if not left or not right then
        return nil
    end

    local leftDistance =
        (seat.Position - left.Position).Magnitude

    local rightDistance =
        (seat.Position - right.Position).Magnitude

    return leftDistance < rightDistance
        and "O"
        or "X"
end

local function readBoard(model)
    local tableModel = model:FindFirstChild("Table")

    local boardModel = tableModel
        and tableModel:FindFirstChild("TicTacToeBoard")

    if not boardModel then
        return nil
    end

    local board = table.create(9, "")
    local cells = {}

    for i, name in ipairs(positions) do
        local cell = boardModel:FindFirstChild(name)

        if not cell then
            return nil
        end

        cells[i] = cell

        local x = cell:FindFirstChild("X")
        local o = cell:FindFirstChild("O")

        if x and o then
            return nil
        elseif x then
            board[i] = "X"
        elseif o then
            board[i] = "O"
        end
    end

    return board, cells
end

local function getTurn(model)
    local tableModel = model:FindFirstChild("Table")

    if not tableModel then
        return nil
    end

    local left = tableModel:FindFirstChild("ArrowLeft")
    local right = tableModel:FindFirstChild("ArrowRight")

    if not left or not right then
        return nil
    end

    local leftVisible = left.Transparency < 0.5
    local rightVisible = right.Transparency < 0.5

    if leftVisible and not rightVisible then
        return "O"
    elseif rightVisible and not leftVisible then
        return "X"
    end

    return nil
end

-- =========================================
-- INTERFACE
-- =========================================

local function create(class, properties, parent)
    local object = Instance.new(class)

    for key, value in pairs(properties) do
        object[key] = value
    end

    object.Parent = parent

    return object
end

local function round(object, radius)
    create("UICorner", {
        CornerRadius = UDim.new(0, radius)
    }, object)
end

local colors = {
    Background = Color3.fromRGB(16, 17, 22),
    Panel = Color3.fromRGB(25, 27, 35),
    Cell = Color3.fromRGB(37, 40, 51),
    White = Color3.fromRGB(240, 240, 245),
    Gray = Color3.fromRGB(145, 149, 165),
    Purple = Color3.fromRGB(139, 105, 240),
    Green = Color3.fromRGB(85, 220, 160),
    Red = Color3.fromRGB(255, 69, 81),
    Blue = Color3.fromRGB(102, 187, 188),
    Yellow = Color3.fromRGB(234, 193, 107)
}

local frame = S.hubPage
local function label(text, x, y, w, h, size, color, parent)
    return create("TextLabel", {
        Position = UDim2.fromOffset(x, y),
        Size = UDim2.fromOffset(w, h),
        BackgroundTransparency = 1,
        Text = text,
        TextSize = size,
        TextColor3 = color,
        Font = Enum.Font.GothamMedium,
        TextXAlignment = Enum.TextXAlignment.Left
    }, parent or frame)
end

local content = create("Frame", {
    Position = UDim2.fromOffset(19, 32),
    Size = UDim2.fromOffset(280, 417),
    BackgroundTransparency = 1
}, frame)
label("Jogo da Velha",8,0,302,28,16,colors.White,frame)

local function contentLabel(text, x, y, w, h, size, color)
    return label(
        text, x, y, w, h,
        size, color, content
    )
end

local tableLabel = contentLabel(
    "Mesa: Nenhuma",
    15, 2, 250, 20, 12, colors.Gray
)

local symbolLabel = contentLabel(
    "Seu símbolo: --",
    15, 24, 250, 20, 12, colors.White
)

-- TABULEIRO VISUAL

local boardPanel = create("Frame", {
    Position = UDim2.fromOffset(64, 52),
    Size = UDim2.fromOffset(152, 152),
    BackgroundColor3 = colors.Panel,
    BorderSizePixel = 0
}, content)

round(boardPanel, 10)

local visualCells = {}

for i = 1, 9 do
    local x = (i - 1) % 3
    local y = math.floor((i - 1) / 3)

    local cell = create("TextLabel", {
        Position = UDim2.fromOffset(
            7 + x * 47,
            7 + y * 47
        ),
        Size = UDim2.fromOffset(44, 44),
        BackgroundColor3 = colors.Cell,
        BorderSizePixel = 0,
        Text = "",
        TextSize = 28,
        Font = Enum.Font.GothamBold,
        TextColor3 = colors.White
    }, boardPanel)

    round(cell, 6)

    visualCells[i] = cell
end

local status = contentLabel(
    "Desativado",
    15, 208, 250, 22, 12, colors.Gray
)

status.TextXAlignment = Enum.TextXAlignment.Center

local strategyLabel = contentLabel(
    "Estratégia: --",
    15, 230, 250, 20, 11, colors.Purple
)

strategyLabel.TextXAlignment =
    Enum.TextXAlignment.Center

-- CONTADORES

local function stat(name, x, color)
    local panel = create("Frame", {
        Position = UDim2.fromOffset(x, 260),
        Size = UDim2.fromOffset(80, 42),
        BackgroundColor3 = colors.Panel,
        BorderSizePixel = 0
    }, content)

    round(panel, 7)

    local value = label(
        "0", 0, 1, 80, 23, 17, color, panel
    )

    value.TextXAlignment =
        Enum.TextXAlignment.Center

    local nameLabel = label(
        name, 0, 23, 80, 16, 10, colors.Gray, panel
    )

    nameLabel.TextXAlignment =
        Enum.TextXAlignment.Center

    return value
end

local winLabel = stat("Vitórias", 15, colors.Green)
local drawLabel = stat("Empates", 100, colors.Yellow)
local lossLabel = stat("Derrotas", 185, colors.Red)

-- DELAY

local delayPanel = create("Frame", {
    Position = UDim2.fromOffset(15, 312),
    Size = UDim2.fromOffset(250, 48),
    BackgroundColor3 = colors.Panel,
    BorderSizePixel = 0
}, content)

round(delayPanel, 8)

label(
    "Delay por jogada",
    10, 3, 170, 18, 11,
    colors.Gray,
    delayPanel
)

local delayValue = label(
    "2.0s",
    180, 3, 60, 18, 12,
    colors.Purple,
    delayPanel
)

delayValue.TextXAlignment =
    Enum.TextXAlignment.Right

local slider = create("Frame", {
    Position = UDim2.fromOffset(12, 31),
    Size = UDim2.fromOffset(226, 5),
    BackgroundColor3 = colors.Cell,
    BorderSizePixel = 0,
    Active = true
}, delayPanel)

round(slider, 5)

local sliderFill = create("Frame", {
    Size = UDim2.fromScale(
        (moveDelay - 0.5) / 4.5, 1
    ),
    BackgroundColor3 = colors.Purple,
    BorderSizePixel = 0
}, slider)

round(sliderFill, 5)

local sliderKnob = create("Frame", {
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(
        (moveDelay - 0.5) / 4.5, 0.5
    ),
    Size = UDim2.fromOffset(13, 13),
    BackgroundColor3 = colors.White,
    BorderSizePixel = 0
}, slider)

round(sliderKnob, 20)

local sliderHitbox = create("TextButton", {
    Position = UDim2.fromOffset(0, -10),
    Size = UDim2.new(1, 0, 0, 25),
    BackgroundTransparency = 1,
    Text = "",
    AutoButtonColor = false,
    ZIndex = 5
}, slider)

local function updateDelay(x)
    local ratio = math.clamp(
        (x - slider.AbsolutePosition.X)
        / slider.AbsoluteSize.X,
        0,
        1
    )

    moveDelay = math.clamp(
        math.round((0.5 + ratio * 4.5) * 2) / 2,
        0.5,
        5
    )

    ratio = (moveDelay - 0.5) / 4.5

    sliderFill.Size =
        UDim2.fromScale(ratio, 1)

    sliderKnob.Position =
        UDim2.fromScale(ratio, 0.5)

    delayValue.Text =
        string.format("%.1fs", moveDelay)
end

-- AUTO PLAY

local toggle = create("TextButton", {
    Position = UDim2.fromOffset(15, 370),
    Size = UDim2.fromOffset(250, 36),
    BackgroundColor3 = colors.Cell,
    Text = "AUTO PLAY PRO  •  OFF",
    TextColor3 = colors.White,
    Font = Enum.Font.GothamBold,
    TextSize = 12,
    AutoButtonColor = false
}, content)

round(toggle, 8)

local function setStatus(text, color)
    status.Text = text
    status.TextColor3 = color or colors.Gray
end

local function setStrategy(text)
    strategyLabel.Text = "Estratégia: " .. text
end

local function updateVisual(board)
    for i = 1, 9 do
        local symbol = board[i]

        visualCells[i].Text = symbol

        visualCells[i].TextColor3 =
            symbol == "X" and colors.Red
            or symbol == "O" and colors.Blue
            or colors.White

        visualCells[i].BackgroundColor3 =
            colors.Cell
    end
end

local function updateStats()
    winLabel.Text = tostring(wins)
    drawLabel.Text = tostring(draws)
    lossLabel.Text = tostring(losses)
end

local function cancelPending()
    if pending then
        if visualCells[pending.move] then
            visualCells[pending.move].BackgroundColor3 =
                colors.Cell
        end

        pending = nil
    end
end

-- =========================================
-- GUI MÓVEL
-- =========================================

local dragging = false
local sliding = false
local dragStart
local startPosition

local connections = {}

local function connect(signal, callback)
    local connection = signal:Connect(callback)

    connections[#connections + 1] = connection

    return connection
end

connect(sliderHitbox.InputBegan, function(input)
    if input.UserInputType ==
        Enum.UserInputType.MouseButton1
        or input.UserInputType ==
        Enum.UserInputType.Touch
    then
        sliding = true

        updateDelay(input.Position.X)
    end
end)

connect(UIS.InputChanged, function(input)
    if input.UserInputType ~=
        Enum.UserInputType.MouseMovement
        and input.UserInputType ~=
        Enum.UserInputType.Touch
    then
        return
    end

    if sliding then
        updateDelay(input.Position.X)

    end
end)

connect(UIS.InputEnded, function(input)
    if input.UserInputType ==
        Enum.UserInputType.MouseButton1
        or input.UserInputType ==
        Enum.UserInputType.Touch
    then
        dragging = false
        sliding = false
    end
end)

-- CONTROLES

connect(toggle.Activated, function()
    enabled = not enabled

    cancelPending()

    toggle.Text = enabled
        and "AUTO PLAY PRO  •  ON"
        or "AUTO PLAY PRO  •  OFF"

    toggle.BackgroundColor3 = enabled
        and colors.Purple
        or colors.Cell

    setStatus(
        enabled
            and "Procurando mesa..."
            or "Desativado"
    )

    setStrategy("--")
end)

local function cleanup()
    enabled = false
    running = false
    pending = nil

    for _, connection in ipairs(connections) do
        connection:Disconnect()
    end

    table.clear(minimaxCache)
    table.clear(offensiveCache)

    content:Destroy()
end

ENV.YangVelhaCleanup = cleanup
ENV.YangVelhaConfig = {
	get = function() return { Delay = moveDelay } end,
	set = function(cfg)
		if type(cfg) == "table" and type(cfg.Delay) == "number" then
			local ratio = math.clamp((cfg.Delay - 0.5) / 4.5, 0, 1)
			updateDelay(slider.AbsolutePosition.X + ratio * slider.AbsoluteSize.X)
		end
	end
}



-- =========================================
-- LOOP PRINCIPAL
-- =========================================

local function update()
    if not enabled then
        return
    end

    local model, seat = detectTable()

    if not model then
        cancelPending()

        currentTable = nil
        currentSymbol = nil
        lastAction = nil
        lastResult = nil

        if lastBoard ~= nil then
            updateVisual(table.create(9, ""))
            lastBoard = nil
        end

        tableLabel.Text = "Mesa: Nenhuma"
        symbolLabel.Text = "Seu símbolo: --"
        symbolLabel.TextColor3 = colors.White

        setStatus("Sente-se em uma mesa")
        setStrategy("--")

        return
    end

    if model ~= currentTable then
        cancelPending()

        currentTable = model
        currentSymbol = nil
        lastAction = nil
        lastResult = nil
        lastBoard = nil
    end

    local symbol = detectSymbol(model, seat)

    if not symbol then
        cancelPending()

        setStatus("Identificando símbolo...")

        return
    end

    if symbol ~= currentSymbol then
        cancelPending()

        lastAction = nil
        lastResult = nil
    end

    currentSymbol = symbol

    tableLabel.Text = "Mesa: " .. model.Name
    symbolLabel.Text = "Seu símbolo: " .. symbol

    symbolLabel.TextColor3 = symbol == "X"
        and colors.Red
        or colors.Blue

    local board, cells = readBoard(model)

    if not board then
        cancelPending()

        setStatus("Lendo tabuleiro...")

        return
    end

    local key = boardKey(board)

    if key ~= lastBoard then
        cancelPending()

        lastBoard = key
        lastAction = nil

        updateVisual(board)
    end

    -- RESULTADO

    local result = getWinner(board)

    if result then
        cancelPending()

        if lastResult ~= key then
            lastResult = key

            if result == symbol then
                wins += 1
            elseif result == "Draw" then
                draws += 1
            else
                losses += 1
            end

            updateStats()
        end

        if result == symbol then
            setStatus("Vitória!", colors.Green)

        elseif result == "Draw" then
            setStatus("Empate!", colors.Yellow)

        else
            setStatus("Derrota", colors.Red)
        end

        return
    end

    lastResult = nil

    -- DETECÇÃO DO TURNO

    local turn = getTurn(model)

    if not turn then
        cancelPending()

        setStatus("Aguardando partida...")
        setStrategy("--")

        return
    end

    if turn ~= symbol then
        cancelPending()

        setStatus("Vez do adversário")

        return
    end

    local actionKey = key .. ":" .. turn

    if lastAction == actionKey then
        setStatus("Aguardando confirmação...")

        return
    end

    -- MOTOR PRO

    if not pending then
        setStatus(
            "Analisando estratégias...",
            colors.Purple
        )

        local startedAt = os.clock()

        local move, score, strategy = bestMove(
            table.clone(board),
            symbol
        )

        if not move then
            setStatus("Nenhuma jogada disponível")

            return
        end

        pending = {
            move = move,
            score = score,
            strategy = strategy,
            key = actionKey,
            model = model,
            seat = seat,
            symbol = symbol,
            deadline = startedAt + moveDelay
        }

        setStrategy(strategy)

        visualCells[move].BackgroundColor3 =
            Color3.fromRGB(75, 55, 125)
    end

    -- VALIDAÇÃO

    if pending.key ~= actionKey
        or pending.model ~= model
        or pending.seat ~= seat
        or pending.symbol ~= symbol
        or board[pending.move] ~= ""
    then
        cancelPending()

        return
    end

    local remaining =
        pending.deadline - os.clock()

    if remaining > 0 then
        setStatus(
            string.format(
                "Pensando... %.1fs",
                remaining
            ),
            colors.Purple
        )

        return
    end

    -- VERIFICAÇÃO FINAL

    local checkModel, checkSeat = detectTable()

    if checkModel ~= model
        or checkSeat ~= seat
        or getTurn(model) ~= symbol
    then
        cancelPending()

        return
    end

    local checkBoard, checkCells = readBoard(model)

    if not checkBoard
        or boardKey(checkBoard) ~= key
        or checkBoard[pending.move] ~= ""
        or getWinner(checkBoard)
    then
        cancelPending()

        return
    end

    local move = pending.move
    local score = pending.score
    local strategy = pending.strategy

    local detector =
        checkCells[move]:FindFirstChildWhichIsA(
            "ClickDetector",
            true
        )

    if not detector then
        cancelPending()

        setStatus(
            "ClickDetector não encontrado",
            colors.Red
        )

        return
    end

    if type(fireclickdetector) ~= "function" then
        cancelPending()

        setStatus(
            "Executor incompatível",
            colors.Red
        )

        return
    end

    pending = nil
    lastAction = actionKey

    fireclickdetector(detector)

    setStrategy(strategy)

    if score > 0 then
        setStatus("Buscando vitória", colors.Green)

    elseif score == 0 then
        setStatus("Jogada segura", colors.Purple)

    else
        setStatus(
            "Melhor defesa possível",
            colors.Yellow
        )
    end
end

-- =========================================
-- MONITORAMENTO OTIMIZADO
-- =========================================

task.spawn(function()
    while running do
        if enabled then
            local ok, err = pcall(update)

            if not ok then
                cancelPending()

                warn(
                    "[YANG JOGO DA VELHA V1.3]",
                    err
                )

                setStatus(
                    "Erro de detecção",
                    colors.Red
                )
            end
        end

        task.wait(enabled and 0.1 or 0.5)
    end
end)

print("[YANG] Jogo da Velha V1.3 PRO carregado!")
end
-- TERCEIRO MODULO
 do
-- YANG | AUTO PLAY 2.9.5
print("[load] Bird") -- v38 diag
-- Real Physics / Enhanced Safety

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

for _, gui in ipairs(PG:GetChildren()) do
    if gui.Name:match("^YangAutoPlay") then
        gui:Destroy()
    end
end

-- FISICA ORIGINAL

local FP = 256
local GRAVITY = 47
local IMPULSE = -470
local MAX_FALL = 1024

local GROUND = 23552
local BIRD_H = 2304

local BIRD_LEFT = 5376
local BIRD_RIGHT = 6912

local PIPE_HALF = 1280
local GAP_HALF = 3584

-- CONFIGURACOES

local HORIZON = 48
local BEAM_WIDTH = 40 -- tuning v5 validado em simulador: beam maior mantem rotas de subida

local MARGIN = 220 -- tuning v5: constantes originais restauradas
local SAFE_CLEARANCE = 1200

local UPPER_CLEARANCE = 1450
local UPPER_PENALTY = 1.5

local MIN_FLAP_INTERVAL = 3
local FLAP_PENALTY = 2 -- tuning v5: flap original

local SEARCH_INTERVAL = 1

local enabled = false
local runner
local lastTick = -1
local lastSearch = -math.huge
local connection

-- Interface compartilhada
label(S.birdPage,"Flappy Bird",8,0,302,25,19,purple).TextXAlignment=Enum.TextXAlignment.Center
label(S.birdPage,"📱 Minigame do telefone",8,27,302,20,11,purple).TextXAlignment=Enum.TextXAlignment.Center
create("UIGradient", create("Frame", S.birdPage, {Position = UDim2.fromOffset(48, 52), Size = UDim2.fromOffset(222, 2), BackgroundColor3 = white, BorderSizePixel = 0}), {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 180)), ColorSequenceKeypoint.new(0.5, purple), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))})})
local version=label(S.birdPage,"Pronto para jogar",8,60,302,24,12,muted)
version.TextXAlignment=Enum.TextXAlignment.Center
version.Font=Enum.Font.GothamBold
local toggle=button(S.birdPage,"AUTO PLAY: OFF",8,94,302,36)
toggle.BackgroundColor3=Color3.fromRGB(155,45,55)
create("UIStroke",toggle,{Color=purple,Thickness=1})
label(S.birdPage,"Inicie a partida no telefone do jogo.",8,144,302,24,12,muted).TextXAlignment=Enum.TextXAlignment.Center

-- VALIDAR ESTADO

local function validState(state)
    return type(state) == "table"
        and type(state.Y) == "number"
        and type(state.Velocity) == "number"
        and type(state.Tick) == "number"
        and type(state.Speed) == "number"
        and type(state.PipeX) == "table"
        and type(state.PipeGap) == "table"
        and type(state.PipeLive) == "table"
end

-- LOCALIZAR RUNNER

local function findRunner()
    if type(getgc) ~= "function" then
        return nil
    end

    local success, objects = pcall(getgc, true)

    if not success or type(objects) ~= "table" then
        return nil
    end

    local candidate

    for _, obj in ipairs(objects) do
        if type(obj) == "table" then
            local peek = rawget(obj, "Peek")
            local push = rawget(obj, "Push")

            if type(peek) == "function"
                and type(push) == "function"
                and type(rawget(obj, "Attach")) == "function"
                and type(rawget(obj, "Detach")) == "function" then

                local ok, state = pcall(peek)

                if ok and validState(state) then
                    if state.Started and not state.Over then
                        return obj
                    end

                    if not state.Over then
                        candidate = obj
                    end
                end
            end
        end
    end

    return candidate
end

-- PRE-CALCULAR LIMITES DOS CANOS

local targets = table.create(HORIZON)
local minimums = table.create(HORIZON)
local maximums = table.create(HORIZON)
local activePipe = table.create(HORIZON)

local function buildPrediction(state)
    local pipes = {}

    for i = 1, 4 do
        if state.PipeLive[i] == 1 then
            pipes[#pipes + 1] = {
                x = state.PipeX[i],
                gap = state.PipeGap[i],
                passed = state.PipePassed
                    and state.PipePassed[i] == 1
            }
        end
    end

    table.sort(pipes, function(a, b)
        return a.x < b.x
    end)

    local speed = state.Speed
    local score = state.Score or 0

    for tick = 1, HORIZON do
        local minY = 0
        local maxY = GROUND - BIRD_H - 1

        local first
        local second
        local inside = false

        for _, pipe in ipairs(pipes) do
            pipe.x -= speed

            local x = pipe.x

            if x + PIPE_HALF > BIRD_LEFT - MARGIN then
                if not first then
                    first = pipe
                elseif not second then
                    second = pipe
                end
            end

            if x - PIPE_HALF < BIRD_RIGHT + MARGIN
                and x + PIPE_HALF > BIRD_LEFT - MARGIN then

                inside = true

                minY = math.max(
                    minY,
                    pipe.gap - GAP_HALF - FP + MARGIN
                )

                maxY = math.min(
                    maxY,
                    pipe.gap + GAP_HALF
                        - BIRD_H + FP - MARGIN
                )
            end

            if not pipe.passed and x < 6144 then
                pipe.passed = true
                score += 1

                if score % 5 == 0 then
                    speed = math.min(336, speed + 8)
                end
            end
        end

        local target = 46 * FP

        if first then
            target = first.gap - BIRD_H * 0.5

            -- tuning v5: sem blend pro proximo cano (evita pulo antecipado pra ponta)
        end

        if minY <= maxY then
            local center = (minY + maxY) * 0.5

            if inside then
                target = math.clamp(
                    target,
                    math.min(minY + SAFE_CLEARANCE, center),
                    math.max(maxY - SAFE_CLEARANCE, center)
                )
            else
                target = math.clamp(
                    target,
                    minY,
                    maxY
                )
            end
        end

        targets[tick] = target
        minimums[tick] = minY
        maximums[tick] = maxY
        activePipe[tick] = inside
    end
end

-- BUSCA DE TRAJETORIAS

local function predict(state)
    buildPrediction(state)

    local beam = {
        {
            y = state.Y,
            v = state.Velocity,
            flap = state.FlapTick or -100,
            cost = 0,
            first = 0
        }
    }

    local bestAction = 0

    for depth = 1, HORIZON do
        local candidates = {}
        local visited = {}

        local tick = state.Tick + depth

        local target = targets[depth]
        local minY = minimums[depth]
        local maxY = maximums[depth]

        for _, node in ipairs(beam) do
            for action = 0, 1 do

                local allowed = action == 0
                    or tick - node.flap >= MIN_FLAP_INTERVAL

                if allowed then
                    local v = node.v
                    local flap = node.flap
                    local cost = node.cost

                    if action == 1 then
                        v = IMPULSE
                        flap = tick
                        cost += FLAP_PENALTY
                    end

                    v = math.min(
                        v + GRAVITY,
                        MAX_FALL
                    )

                    local y = node.y + v

                    if y < 0 then
                        y = 0
                        v = 0
                    end

                    if y >= minY and y <= maxY then
                        local deviation =
                            math.abs(y - target) / FP

                        cost += deviation * 0.35
                        cost += math.abs(v) / FP * 0.05

                        if activePipe[depth] then

                            local upperDistance = y - minY
                            local lowerDistance = maxY - y

                            local clearance = math.min(
                                upperDistance,
                                lowerDistance
                            )

                            local danger = math.max(
                                0,
                                SAFE_CLEARANCE - clearance
                            ) / FP

                            cost += danger * danger * 3

                            -- PROTECAO DA QUINA SUPERIOR
                            -- Penaliza subir muito perto
                            -- da parte superior do cano.

                            if v < 0 then
                                local upperDanger = math.max(
                                    0,
                                    UPPER_CLEARANCE
                                        - upperDistance
                                ) / FP

                                local upwardSpeed =
                                    math.abs(v) / FP

                                cost += upperDanger
                                    * upperDanger
                                    * UPPER_PENALTY
                                    * (1 + upwardSpeed)
                            end
                        end

                        local first = node.first

                        if depth == 1 then
                            first = action
                        end

                        local cooldown = math.max(
                            0,
                            MIN_FLAP_INTERVAL - (tick - flap)
                        )

                        local key =
                            math.floor(y / 96)
                            .. ":"
                            .. math.floor(v / 47)
                            .. ":"
                            .. cooldown
                            .. ":"
                            .. first

                        local old = visited[key]

                        if not old or cost < old.cost then
                            visited[key] = {
                                y = y,
                                v = v,
                                flap = flap,
                                cost = cost,
                                first = first
                            }
                        end
                    end
                end
            end
        end

        for _, candidate in pairs(visited) do
            candidates[#candidates + 1] = candidate
        end

        if #candidates == 0 then
            break
        end

        table.sort(candidates, function(a, b)
            return a.cost < b.cost
        end)

        bestAction = candidates[1].first

        beam = {}

        for i = 1, math.min(
            BEAM_WIDTH,
            #candidates
        ) do
            beam[i] = candidates[i]
        end
    end

    return bestAction
end

-- STATUS DA INTERFACE

local currentStatus

local function setStatus(status)
    if currentStatus == status then
        return
    end

    currentStatus = status

    if status == "OFF" then

        toggle.Text = "AUTO PLAY: OFF"

        toggle.BackgroundColor3 =
            Color3.fromRGB(155, 45, 55)

        version.Text = "Pronto para jogar"

    elseif status == "WAITING" then

        toggle.Text = "AGUARDANDO..."

        toggle.BackgroundColor3 =
            Color3.fromRGB(170, 115, 35)

        version.Text = "INICIE A PARTIDA"

    elseif status == "ACTIVE" then

        toggle.Text = "AUTO PLAY: ON"

        toggle.BackgroundColor3 =
            Color3.fromRGB(35, 150, 95)

        version.Text = "Pronto para jogar"

    elseif status == "ERROR" then

        toggle.Text = "AUTO PLAY: OFF"

        toggle.BackgroundColor3 =
            Color3.fromRGB(155, 45, 55)

        version.Text = "GETGC INDISPONIVEL"
    end
end

-- ATIVAR / DESATIVAR

toggle.MouseButton1Click:Connect(function()
    if enabled then
        enabled = false
        runner = nil
        lastTick = -1

        setStatus("OFF")
        return
    end

    if type(getgc) ~= "function" then
        setStatus("ERROR")
        return
    end

    enabled = true
    runner = nil
    lastTick = -1
    lastSearch = -math.huge

    setStatus("WAITING")
end)

-- LOOP PRINCIPAL

connection = RunService.Heartbeat:Connect(function()
    if not enabled then
        return
    end

    -- BUSCA AUTOMATICA
    -- Procura apenas quando necessario.

    if not runner then
        local now = os.clock()

        if now - lastSearch < SEARCH_INTERVAL then
            return
        end

        lastSearch = now
        runner = findRunner()

        if not runner then
            setStatus("WAITING")
            return
        end

        lastTick = -1
    end

    local success, state = pcall(runner.Peek)

    if not success or not validState(state) then
        runner = nil
        lastTick = -1

        setStatus("WAITING")
        return
    end

    -- AGUARDAR PRIMEIRO PULO

    if not state.Started or state.Over then
        lastTick = -1

        setStatus("WAITING")

        -- Verifica se existe um novo Runner
        -- apos reiniciar a partida.

        local now = os.clock()

        if now - lastSearch >= SEARCH_INTERVAL then
            lastSearch = now

            local newRunner = findRunner()

            if newRunner then
                runner = newRunner
            end
        end

        return
    end

    setStatus("ACTIVE")

    -- UMA DECISAO POR TICK REAL

    if state.Tick == lastTick then
        return
    end

    lastTick = state.Tick

    local action = predict(state)

    if action == 1 then
        pcall(runner.Push, 1)
    end
end)

-- LIMPEZA

local function cleanupBird()
    enabled = false
    runner = nil

    if connection then
        connection:Disconnect()
        connection = nil
    end

    table.clear(targets)
    table.clear(minimums)
    table.clear(maximums)
    table.clear(activePipe)
end
env.YangBirdCleanup = cleanupBird
env.YangBirdConfig = {
	get = function() return { Enabled = enabled } end,
	set = function(cfg)
		if type(cfg) == "table" then
			enabled = cfg.Enabled == true
			setStatus(enabled and "WAITING" or "OFF")
		end
	end
}
S.birdPage.Destroying:Connect(cleanupBird)
end
 do
-- YANG AUTO SNAKE V1.0
print("[load] Snake") -- v38 diag
-- Smart Pathfinding

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local RS = game:GetService("ReplicatedStorage")

local LP = Players.LocalPlayer
local PG = LP:WaitForChild("PlayerGui")

local W, H = 18, 25
local TOTAL = W * H

local ENV = getgenv and getgenv() or _G

if ENV.YangSnakeCleanup then
    pcall(ENV.YangSnakeCleanup)
end

local enabled = false
local runner
local lastHead
local lastState
local lastRestart = 0
local lastSearch = 0

-- Vizinhos pré-calculados

local neighbors = table.create(TOTAL)

for i = 1, TOTAL do
    local x = (i - 1) % W
    local y = math.floor((i - 1) / W)

    neighbors[i] = {
        y > 0 and i - W or 0,
        x < W - 1 and i + 1 or 0,
        y < H - 1 and i + W or 0,
        x > 0 and i - 1 or 0
    }
end

local function opposite(d)
    return (d + 1) % 4 + 1
end

local function getBody(s)
    local body = table.create(s.Length)

    for i = 1, s.Length do
        body[i] = s.Ring[
            (s.Start + i - 1) % TOTAL + 1
        ]
    end

    return body
end

local function occupied(body)
    local blocked = {}

    for _, cell in ipairs(body) do
        blocked[cell] = true
    end

    return blocked
end

-- Busca BFS

local function BFS(start, goal, blocked, dir)
    if start == goal then
        return {}
    end

    local queue = {start}
    local visited = {[start] = true}
    local previous = {}
    local directions = {}

    local first, last = 1, 1

    while first <= last do
        local cell = queue[first]
        first += 1

        for d = 1, 4 do
            local n = neighbors[cell][d]

            if n ~= 0
                and not visited[n]
                and not blocked[n]
                and not (
                    cell == start
                    and dir
                    and d == opposite(dir)
                )
            then
                visited[n] = true
                previous[n] = cell
                directions[n] = d

                if n == goal then
                    local path = {}
                    local current = goal

                    while current ~= start do
                        path[#path + 1] =
                            directions[current]

                        current = previous[current]
                    end

                    local result = table.create(#path)

                    for i = 1, #path do
                        result[i] = path[#path - i + 1]
                    end

                    return result
                end

                last += 1
                queue[last] = n
            end
        end
    end
end

-- Simulação de movimentos

local function simulate(body, path, food, dir)
    local copy = table.clone(body)
    local blocked = occupied(copy)

    for _, d in ipairs(path) do
        if d == opposite(dir) then
            return nil
        end

        local head = copy[#copy]
        local target = neighbors[head][d]
        local tail = copy[1]

        if target == 0 then
            return nil
        end

        local eating = target == food

        if blocked[target]
            and (target ~= tail or eating)
        then
            return nil
        end

        if not eating then
            blocked[tail] = nil
            table.remove(copy, 1)
        else
            food = 0
        end

        copy[#copy + 1] = target
        blocked[target] = true
        dir = d
    end

    return copy, dir
end

-- Verificação de rota de fuga

local function canEscape(body, dir)
    if #body >= TOTAL then
        return true
    end

    local blocked = occupied(body)
    blocked[body[1]] = nil

    return BFS(
        body[#body],
        body[1],
        blocked,
        dir
    ) ~= nil
end

-- Calcula espaço disponível

local function freeSpace(body)
    local blocked = occupied(body)
    blocked[body[1]] = nil

    local head = body[#body]
    local queue = {head}
    local visited = {[head] = true}

    local first, last = 1, 1

    while first <= last do
        local cell = queue[first]
        first += 1

        for d = 1, 4 do
            local n = neighbors[cell][d]

            if n ~= 0
                and not blocked[n]
                and not visited[n]
            then
                visited[n] = true
                last += 1
                queue[last] = n
            end
        end
    end

    return last
end

-- Inteligência principal

local function chooseDirection(s)
    local body = getBody(s)
    local head = body[#body]
    local tail = body[1]
    local blocked = occupied(body)

    -- Prioridade 1: comida

    if s.Food > 0 then
        local path = BFS(
            head,
            s.Food,
            blocked,
            s.Dir
        )

        if path and #path > 0 then
            local future, dir = simulate(
                body,
                path,
                s.Food,
                s.Dir
            )

            if future and canEscape(future, dir) then
                return path[1], "Buscando comida"
            end
        end
    end

    -- Prioridade 2: seguir cauda

    blocked[tail] = nil

    local path = BFS(
        head,
        tail,
        blocked,
        s.Dir
    )

    if path and #path > 0 then
        local future, dir = simulate(
            body,
            {path[1]},
            s.Food,
            s.Dir
        )

        if future and canEscape(future, dir) then
            return path[1], "Seguindo cauda"
        end
    end

    -- Prioridade 3: maior área livre

    local best
    local bestValue = -math.huge

    for d = 1, 4 do
        if d ~= opposite(s.Dir) then
            local future, dir = simulate(
                body,
                {d},
                s.Food,
                s.Dir
            )

            if future then
                local value = freeSpace(future)

                if canEscape(future, dir) then
                    value += TOTAL
                end

                if value > bestValue then
                    bestValue = value
                    best = d
                end
            end
        end
    end

    return best, "Evitando colisao"
end

-- Localização do Runner

local function validRunner(obj)
    if type(obj) ~= "table" then
        return false
    end

    if type(rawget(obj, "Peek")) ~= "function"
        or type(rawget(obj, "Push")) ~= "function"
        or type(rawget(obj, "Phase")) ~= "function"
        or type(rawget(obj, "Toggle")) ~= "function"
    then
        return false
    end

    local ok, state = pcall(obj.Peek)

    return ok
        and type(state) == "table"
        and type(state.Ring) == "table"
        and type(state.Cells) == "table"
        and #state.Cells == TOTAL
        and type(state.Food) == "number"
        and type(state.Length) == "number"
end

local function findRunner()
    if type(getgc) ~= "function" then
        return nil
    end

    for _, obj in ipairs(getgc(true)) do
        if validRunner(obj) then
            return obj
        end
    end

    return nil
end

-- Interface integrada
local gray=muted
local scoreLabel=label(S.snakePage,"Score: 0 / 447",8,65,302,25,16,white)
scoreLabel.TextXAlignment=Enum.TextXAlignment.Center
scoreLabel.Font=Enum.Font.GothamBold
local sizeLabel=label(S.snakePage,"Tamanho: 3",8,100,302,22,12,gray)
sizeLabel.TextXAlignment=Enum.TextXAlignment.Center
local status=label(S.snakePage,"Desativado",8,130,302,22,12,gray)
status.TextXAlignment=Enum.TextXAlignment.Center
local button=button(S.snakePage,"AUTO SNAKE  •  OFF",8,170,302,38)
create("UIStroke",button,{Color=purple,Thickness=1})
label(S.snakePage,"Snake",8,0,302,25,19,purple).TextXAlignment=Enum.TextXAlignment.Center
label(S.snakePage,"📱 Minigame do telefone",8,27,302,20,11,purple).TextXAlignment=Enum.TextXAlignment.Center
create("UIGradient", create("Frame", S.snakePage, {Position = UDim2.fromOffset(48, 52), Size = UDim2.fromOffset(222, 2), BackgroundColor3 = white, BorderSizePixel = 0}), {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 180)), ColorSequenceKeypoint.new(0.5, purple), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))})})
local function setStatus(text, color)
    if status.Text ~= text then
        status.Text = text
    end

    status.TextColor3 = color or green
end

button.Activated:Connect(function()
    enabled = not enabled
    lastHead = nil

    button.Text = enabled
        and "AUTO SNAKE  •  ON"
        or "AUTO SNAKE  •  OFF"

    button.BackgroundColor3 = enabled
        and Color3.fromRGB(30, 115, 75)
        or Color3.fromRGB(40, 42, 52)

    if enabled then
        runner = nil
        lastSearch = 0
        setStatus("Localizando Snake...", gray)
    else
        setStatus("Desativado", gray)
    end
end)

-- Execução automática

local function update()
    if not enabled then
        return
    end

    if not runner then
        if os.clock() - lastSearch >= 2 then
            lastSearch = os.clock()
            runner = findRunner()

            if runner then
                setStatus("Snake conectado!")
            else
                setStatus("Abra o Snake no celular", red)
            end
        end

        return
    end

    local phase = runner.Phase()

    if phase == "ready" or phase == "over" then
        if os.clock() - lastRestart >= 2 then
            lastRestart = os.clock()
            lastHead = nil

            setStatus("Iniciando partida...")
            runner.Toggle()
        end

        return
    end

    if phase == "paused" then
        setStatus("Partida pausada", gray)
        return
    end

    if phase ~= "playing" then
        setStatus("Aguardando partida...", gray)
        return
    end

    local s = runner.Peek()

    if not s or s.Over then
        return
    end

    if s ~= lastState then
        lastState = s
        lastHead = nil
    end

    local head = s.Ring[
        (s.Start + s.Length - 1) % TOTAL + 1
    ]

    -- Evita recalcular a cada frame

    if head == lastHead then
        return
    end

    if s.Queued > 0 then
        return
    end

    lastHead = head

    local direction, strategy = chooseDirection(s)

    scoreLabel.Text =
        "Score: " .. s.Score .. " / 447"

    sizeLabel.Text =
        "Tamanho: " .. s.Length

    setStatus(strategy or "Sem rota")

    if direction and direction ~= s.Dir then
        runner.Push(direction)
    end
end

local connection

connection = RunService.Heartbeat:Connect(function()
    if not enabled then
        return
    end

    local ok, err = pcall(update)

    if not ok then
        warn("[YANG SNAKE]", err)
        runner = nil
        lastSearch = os.clock()

        setStatus("Reconectando...", red)
    end
end)

local function cleanup()
    enabled = false

    if connection then
        connection:Disconnect()
        connection = nil
    end

    S.snakePage:Destroy()
end

ENV.YangSnakeCleanup = cleanup
ENV.YangSnakeConfig = {
	get = function() return { Enabled = enabled } end,
	set = function(cfg)
		if type(cfg) == "table" then
			enabled = cfg.Enabled == true
			button.Text = enabled and "AUTO SNAKE  —  ON" or "AUTO SNAKE  —  OFF"
			button.BackgroundColor3 = enabled and Color3.fromRGB(30, 115, 75) or Color3.fromRGB(40, 42, 52)
			if enabled then
				runner = nil
				lastSearch = 0
				setStatus("Localizando Snake...", gray)
			else
				setStatus("Desativado", gray)
			end
		end
	end
}

S.snakePage.Destroying:Connect(function()
    enabled=false
    if connection then connection:Disconnect() connection=nil end
end)

print("[YANG] Auto Snake V1.0 carregado!")
end

do
print("[load] Aim") -- v38 diag
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local PlayerGui = LocalPlayer:WaitForChild("PlayerGui")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local a = S.aimPage
local overlay = Instance.new("Frame", gui)
overlay.Name = "AimLockOverlay"
overlay.Size = UDim2.fromScale(1,1)
overlay.BackgroundTransparency = 1
local b = Instance.new("Frame")
local c = Instance.new("TextButton")
local d = Instance.new("UICorner")
local e = Instance.new("UIStroke")



b.Name = "B"
b.Parent = a
b.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
b.Position = UDim2.fromOffset(8,40)
b.Size = UDim2.fromOffset(302,45)
b.Size = UDim2.fromOffset(302,45)
b.Active = true

d.CornerRadius = UDim.new(0, 8)
d.Parent = b

e.Color = Color3.fromRGB(138, 43, 226)
e.Thickness = 2
e.Parent = b

c.Name = "C"
c.Parent = b
c.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
c.BackgroundTransparency = 1
c.Size = UDim2.new(1, 0, 1, 0)
c.Font = Enum.Font.SourceSansBold
c.Text = "Aim: 0"
c.TextColor3 = Color3.fromRGB(255, 65, 65)
c.TextSize = 16

local holdProgressBg = Instance.new("Frame", b)
holdProgressBg.Size = UDim2.new(1, -10, 0, 4)
holdProgressBg.Position = UDim2.new(0, 5, 1, -8)
holdProgressBg.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
holdProgressBg.BorderSizePixel = 0
holdProgressBg.ZIndex = 10
Instance.new("UICorner", holdProgressBg).CornerRadius = UDim.new(1, 0)

local holdProgressBar = Instance.new("Frame", holdProgressBg)
holdProgressBar.Size = UDim2.new(0, 0, 1, 0)
holdProgressBar.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
holdProgressBar.BorderSizePixel = 0
holdProgressBar.ZIndex = 11
Instance.new("UICorner", holdProgressBar).CornerRadius = UDim.new(1, 0)

local g, h, i, j
local k = 0
local dragStartPos = Vector2.new(0, 0)

local function l(m)
    local n = m.Position - i
    -- Embedded control stays fixed.
end

local function o(m)
    if m.UserInputType == Enum.UserInputType.MouseButton1 or m.UserInputType == Enum.UserInputType.Touch then
        g = true
        i = m.Position
        j = b.Position
        dragStartPos = Vector2.new(m.Position.X, m.Position.Y)
        k = 0

        m.Changed:Connect(function()
            if m.UserInputState == Enum.UserInputState.End then
                g = false
            end
        end)
    end
end

b.InputBegan:Connect(o)
c.InputBegan:Connect(o)

local function p(m)
    if m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch then
        h = m

        if g then
            k = k + (m.Position - i).Magnitude
        end
    end
end

b.InputChanged:Connect(p)
c.InputChanged:Connect(p)

connect(UserInputService.InputChanged,function(m)
    if m == h and g then
        l(m)
    end
end)

local r = Players.LocalPlayer
local s = workspace.CurrentCamera

local u = false
local v = nil

local y = 24
local smoothness = 0
local infJumpEnabled = false
local currentPresetName = "Medium Safety"

local notificationsEnabled = false
local ultWarnEnabled = false

--========================================================--
-- BIND CONFIGURATION
--========================================================--

local aimBindType = Enum.UserInputType.Keyboard
local aimBindKeyCode = Enum.KeyCode.V
local aimBindName = "V"

local bindMode = "Toggle"
local waitingForBind = false
local bindHoldActive = false

--========================================================--
-- ADDONS
--========================================================--

local addonPrediction = false
local predictionStrength = 0.12 -- Prediction ajustável pela GUI
local addonTeamCheck = false
local addonTargetLine = false
local addonShake = false
local addonLowHealthSafe = false
local addonTargetStats = false

--========================================================--
-- NOTIFICATIONS
--========================================================--

local notifContainer = Instance.new("Frame", overlay)
notifContainer.Name = "NotifContainer"
notifContainer.Position = UDim2.new(0.78, 0, 0.65, 0)
notifContainer.Size = UDim2.new(0, 220, 0, 200)
notifContainer.BackgroundTransparency = 1

local UIListLayout = Instance.new("UIListLayout", notifContainer)
UIListLayout.SortOrder = Enum.SortOrder.LayoutOrder
UIListLayout.Padding = UDim.new(0, 5)

local function sendNotification(text, color)
    if not notificationsEnabled then
        return
    end

    local notif = Instance.new("Frame", notifContainer)
    notif.Size = UDim2.new(1, 0, 0, 30)
    notif.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    notif.BackgroundTransparency = 0.2

    Instance.new("UICorner", notif).CornerRadius = UDim.new(0, 6)

    local stroke = Instance.new("UIStroke", notif)
    stroke.Color = color or Color3.fromRGB(138, 43, 226)
    stroke.Thickness = 1

    local label = Instance.new("TextLabel", notif)
    label.Size = UDim2.new(1, -10, 1, 0)
    label.Position = UDim2.new(0, 5, 0, 0)
    label.BackgroundTransparency = 1
    label.Font = Enum.Font.SourceSansBold
    label.Text = text
    label.TextColor3 = color or Color3.fromRGB(255, 255, 255)
    label.TextSize = 13
    label.TextXAlignment = Enum.TextXAlignment.Left

    task.delay(2.5, function()
        TweenService:Create(notif, TweenInfo.new(0.5), {
            BackgroundTransparency = 1
        }):Play()

        TweenService:Create(label, TweenInfo.new(0.5), {
            TextTransparency = 1
        }):Play()

        task.wait(0.5)

        if notif then
            notif:Destroy()
        end
    end)
end

--========================================================--
-- TARGET STATS
--========================================================--

local statsFrame = Instance.new("Frame", overlay)
statsFrame.Name = "StatsFrame"
statsFrame.Size = UDim2.new(0, 180, 0, 65)
statsFrame.Position = UDim2.new(0.02, 0, 0.75, 0)
statsFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
statsFrame.Visible = false

Instance.new("UICorner", statsFrame).CornerRadius = UDim.new(0, 8)

local statsStroke = Instance.new("UIStroke", statsFrame)
statsStroke.Color = Color3.fromRGB(138, 43, 226)
statsStroke.Thickness = 1.5

local statsName = Instance.new("TextLabel", statsFrame)
statsName.Size = UDim2.new(1, -10, 0, 20)
statsName.Position = UDim2.new(0, 5, 0, 4)
statsName.BackgroundTransparency = 1
statsName.Font = Enum.Font.SourceSansBold
statsName.Text = "Target: None"
statsName.TextColor3 = Color3.fromRGB(255, 255, 255)
statsName.TextSize = 13
statsName.TextXAlignment = Enum.TextXAlignment.Left

local statsHealth = Instance.new("TextLabel", statsFrame)
statsHealth.Size = UDim2.new(1, -10, 0, 18)
statsHealth.Position = UDim2.new(0, 5, 0, 22)
statsHealth.BackgroundTransparency = 1
statsHealth.Font = Enum.Font.SourceSansBold
statsHealth.Text = "HP: 100/100"
statsHealth.TextColor3 = Color3.fromRGB(65, 255, 65)
statsHealth.TextSize = 12
statsHealth.TextXAlignment = Enum.TextXAlignment.Left

local statsDist = Instance.new("TextLabel", statsFrame)
statsDist.Size = UDim2.new(1, -10, 0, 18)
statsDist.Position = UDim2.new(0, 5, 0, 40)
statsDist.BackgroundTransparency = 1
statsDist.Font = Enum.Font.SourceSansBold
statsDist.Text = "Distance: 0m"
statsDist.TextColor3 = Color3.fromRGB(200, 200, 255)
statsDist.TextSize = 12
statsDist.TextXAlignment = Enum.TextXAlignment.Left

--========================================================--
-- TARGET LINE
--========================================================--

local targetLine
do
    local okDl, objDl = pcall(function() return Drawing.new("Line") end)
    targetLine = (okDl and objDl) or {Visible = false, Remove = function() end}
end
targetLine.Visible = false
targetLine.Thickness = 1.5
targetLine.Color = Color3.fromRGB(255, 0, 128)

--========================================================--
-- PRESETS
--========================================================--

local defaultPresets = {
    High = {
        Speed = 18,
        Smooth = 0.15,
        InfJump = false,
        Title = "High Safety"
    },

    Medium = {
        Speed = 24,
        Smooth = 0,
        InfJump = false,
        Title = "Medium Safety"
    },

    Low = {
        Speed = 32,
        Smooth = 0,
        InfJump = true,
        Title = "Low Safety (Rage)"
    }
}

local activePresets = {
    High = {
        Speed = 18,
        Smooth = 0.15,
        InfJump = false,
        Title = "High Safety"
    },

    Medium = {
        Speed = 24,
        Smooth = 0,
        InfJump = false,
        Title = "Medium Safety"
    },

    Low = {
        Speed = 32,
        Smooth = 0,
        InfJump = true,
        Title = "Low Safety (Rage)"
    }
}

--========================================================--
-- INFINITE JUMP
--========================================================--

connect(UserInputService.JumpRequest,function()
    if infJumpEnabled and u then
        if r.Character and r.Character:FindFirstChildOfClass("Humanoid") then
            r.Character:FindFirstChildOfClass("Humanoid"):ChangeState("Jumping")
        end
    end
end)

--========================================================--
-- AIM VISUAL
--========================================================--

local aimVisualFrame = Instance.new("Frame", overlay)
aimVisualFrame.Name = "AimVisual"
aimVisualFrame.AnchorPoint = Vector2.new(0.5, 0.5)
aimVisualFrame.Position = UDim2.new(0.5, 0, 0.5, 0)
aimVisualFrame.BackgroundTransparency = 1
aimVisualFrame.Visible = false

local aimStroke = Instance.new("UIStroke", aimVisualFrame)
aimStroke.Thickness = 2
aimStroke.Color = Color3.fromRGB(255, 0, 128)

local aimCorner = Instance.new("UICorner", aimVisualFrame)

local aimShapes = {
    "Circle",
    "Square",
    "Rectangle",
    "Dot"
}

local currentShapeIndex = 1
local visualEnabled = false

local hlModes = {
    "Static",
    "Smooth RGB",
    "Distance",
    "Health"
}

local currentHlModeIdx = 1

local availableColors = {
    {
        Name = "Pink",
        Color = Color3.fromRGB(255, 0, 128)
    },

    {
        Name = "Red",
        Color = Color3.fromRGB(255, 0, 0)
    },

    {
        Name = "Green",
        Color = Color3.fromRGB(0, 255, 0)
    },

    {
        Name = "Blue",
        Color = Color3.fromRGB(0, 150, 255)
    },

    {
        Name = "Yellow",
        Color = Color3.fromRGB(255, 255, 0)
    },

    {
        Name = "White",
        Color = Color3.fromRGB(255, 255, 255)
    }
}

local currentAimColorIdx = 1
local currentHighlightColorIdx = 1
local aimSize = 100

local espHighlight = Instance.new("Highlight")
espHighlight.Name = "TargetESP"
espHighlight.FillColor = availableColors[1].Color
espHighlight.OutlineColor = Color3.fromRGB(255, 255, 255)
espHighlight.FillTransparency = 0.5
espHighlight.OutlineTransparency = 0

local function updateAimVisual()
    aimStroke.Color = availableColors[currentAimColorIdx].Color

    if not visualEnabled or not u then
        aimVisualFrame.Visible = false
        return
    end

    local shape = aimShapes[currentShapeIndex]

    aimVisualFrame.Visible = true

    if shape == "Circle" then
        aimVisualFrame.Size = UDim2.new(0, aimSize, 0, aimSize)
        aimCorner.CornerRadius = UDim.new(1, 0)
        aimVisualFrame.BackgroundTransparency = 1

    elseif shape == "Square" then
        aimVisualFrame.Size = UDim2.new(0, aimSize, 0, aimSize)
        aimCorner.CornerRadius = UDim.new(0, 0)
        aimVisualFrame.BackgroundTransparency = 1

    elseif shape == "Rectangle" then
        aimVisualFrame.Size = UDim2.new(0, aimSize * 1.4, 0, aimSize * 0.8)
        aimCorner.CornerRadius = UDim.new(0, 0)
        aimVisualFrame.BackgroundTransparency = 1

    elseif shape == "Dot" then
        aimVisualFrame.Size = UDim2.new(0, 8, 0, 8)
        aimCorner.CornerRadius = UDim.new(1, 0)
        aimVisualFrame.BackgroundColor3 = availableColors[currentAimColorIdx].Color
        aimVisualFrame.BackgroundTransparency = 0
    end
end
--========================================================--
-- TARGET FINDER
--========================================================--

local function z()
    local A = nil
    local B = math.huge

    local function checkModel(model)
        if model
            and model ~= r.Character
            and model:FindFirstChild("HumanoidRootPart")
            and model:FindFirstChild("Humanoid")
            and model.Humanoid.Health > 0 then

            if addonTeamCheck then
                local player = Players:GetPlayerFromCharacter(model)

                if player and player.Team and r.Team and player.Team == r.Team then
                    return
                end
            end

            local D, E = s:WorldToViewportPoint(
                model.HumanoidRootPart.Position
            )

            if E then
                local F = (
                    Vector2.new(D.X, D.Y)
                    - Vector2.new(
                        s.ViewportSize.X / 2,
                        s.ViewportSize.Y / 2
                    )
                ).Magnitude

                if F < B then
                    A = model
                    B = F
                end
            end
        end
    end

    for _, player in pairs(Players:GetPlayers()) do
        if player.Character then
            checkModel(player.Character)
        end
    end

    for _, obj in pairs(workspace:GetChildren()) do
        if obj:IsA("Model")
            and not Players:GetPlayerFromCharacter(obj) then
            checkModel(obj)
        end
    end

    return A
end

--========================================================--
-- AIM STATE FUNCTIONS
--========================================================--

local function enableAim()
    if u then
        return
    end

    u = true

    c.Text = "Aim: 1"
    c.TextColor3 = Color3.fromRGB(65, 255, 65)

    v = z()

    if v then
        sendNotification(
            "Locked on: " .. v.Name,
            Color3.fromRGB(65, 255, 65)
        )
    else
        sendNotification(
            "Aim Enabled (No Target)",
            Color3.fromRGB(255, 255, 0)
        )
    end

    updateAimVisual()
end

local function disableAim()
    if not u then
        return
    end

    u = false
    v = nil

    c.Text = "Aim: 0"
    c.TextColor3 = Color3.fromRGB(255, 65, 65)

    espHighlight.Parent = nil
    aimVisualFrame.Visible = false
    targetLine.Visible = false
    statsFrame.Visible = false

    sendNotification(
        "Aim Disabled",
        Color3.fromRGB(255, 65, 65)
    )

    if r.Character and r.Character:FindFirstChild("Humanoid") then
        r.Character.Humanoid.WalkSpeed = 16
        r.Character.Humanoid.CameraOffset = Vector3.new(0, 0, 0)
    end
end

local function toggleAim()
    if u then
        disableAim()
    else
        enableAim()
    end
end

--========================================================--
-- BIND DISPLAY
--========================================================--

local function getInputName(input)
    if input.UserInputType == Enum.UserInputType.Keyboard then
        return input.KeyCode.Name
    end

    if input.UserInputType == Enum.UserInputType.MouseButton1 then
        return "MouseButton1"
    end

    if input.UserInputType == Enum.UserInputType.MouseButton2 then
        return "MouseButton2"
    end

    if input.UserInputType == Enum.UserInputType.MouseButton3 then
        return "MouseButton3"
    end

    if input.UserInputType == Enum.UserInputType.Gamepad1 then
        return input.KeyCode.Name
    end

    return input.UserInputType.Name
end

local function inputMatchesBind(input)
    if aimBindType == Enum.UserInputType.Keyboard then
        return input.UserInputType == Enum.UserInputType.Keyboard
            and input.KeyCode == aimBindKeyCode
    end

    return input.UserInputType == aimBindType
end

--========================================================--
-- SECOND GUI - BIND SETTINGS
--========================================================--

local bindGui = a

local bindFrame = Instance.new("Frame")
bindFrame.Name = "BindFrame"
bindFrame.Parent = bindGui
bindFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
bindFrame.Position = UDim2.fromOffset(8,95)
bindFrame.Size = UDim2.fromOffset(302,220)
bindFrame.Active = true

local bindCorner = Instance.new("UICorner")
bindCorner.CornerRadius = UDim.new(0, 10)
bindCorner.Parent = bindFrame

local bindStroke = Instance.new("UIStroke")
bindStroke.Color = Color3.fromRGB(138, 43, 226)
bindStroke.Thickness = 2
bindStroke.Parent = bindFrame

local bindTitle = Instance.new("TextLabel")
bindTitle.Parent = bindFrame
bindTitle.BackgroundTransparency = 1
bindTitle.Position = UDim2.new(0, 0, 0, 5)
bindTitle.Size = UDim2.new(1, 0, 0, 25)
bindTitle.Font = Enum.Font.SourceSansBold
bindTitle.Text = "Aim Bind Settings"
bindTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
bindTitle.TextSize = 15

local bindButton = Instance.new("TextButton")
bindButton.Name = "BindButton"
bindButton.Parent = bindFrame
bindButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
bindButton.Position = UDim2.new(0.08, 0, 0.25, 0)
bindButton.Size = UDim2.new(0.84, 0, 0, 30)
bindButton.Font = Enum.Font.SourceSansBold
bindButton.Text = "Bind: V"
bindButton.TextColor3 = Color3.fromRGB(255, 255, 255)
bindButton.TextSize = 12

Instance.new("UICorner", bindButton).CornerRadius = UDim.new(0, 6)

local modeButton = Instance.new("TextButton")
modeButton.Name = "ModeButton"
modeButton.Parent = bindFrame
modeButton.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
modeButton.Position = UDim2.new(0.08, 0, 0.49, 0)
modeButton.Size = UDim2.new(0.84, 0, 0, 30)
modeButton.Font = Enum.Font.SourceSansBold
modeButton.Text = "Mode: Toggle"
modeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
modeButton.TextSize = 12

Instance.new("UICorner", modeButton).CornerRadius = UDim.new(0, 6)

local bindStatus = Instance.new("TextLabel")
bindStatus.Parent = bindFrame
bindStatus.BackgroundTransparency = 1
bindStatus.Position = UDim2.new(0, 5, 0.91, 0)
bindStatus.Size = UDim2.new(1, -10, 0, 25)
bindStatus.Font = Enum.Font.SourceSans
bindStatus.Text = "Click Bind to change"
bindStatus.TextColor3 = Color3.fromRGB(180, 180, 180)
bindStatus.TextSize = 11
bindStatus.TextXAlignment = Enum.TextXAlignment.Center


--========================================================--
-- PREDICTION CONTROL (DIRECTLY IN AIM BIND SETTINGS)
--========================================================--

local predictionToggle = Instance.new("TextButton")
predictionToggle.Name = "PredictionToggle"
predictionToggle.Parent = bindFrame
predictionToggle.Position = UDim2.new(0.08, 0, 0.68, 0)
predictionToggle.Size = UDim2.new(0.84, 0, 0, 25)
predictionToggle.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
predictionToggle.Font = Enum.Font.SourceSansBold
predictionToggle.TextColor3 = Color3.fromRGB(255, 255, 255)
predictionToggle.TextSize = 11
predictionToggle.ZIndex = 5
Instance.new("UICorner", predictionToggle).CornerRadius = UDim.new(0, 6)

local function updatePredictionToggle()
    predictionToggle.Text = "Prediction: " .. (addonPrediction and "ON" or "OFF")
    predictionToggle.BackgroundColor3 = addonPrediction
        and Color3.fromRGB(95, 45, 145)
        or Color3.fromRGB(50, 50, 50)
end

predictionToggle.MouseButton1Click:Connect(function()
    addonPrediction = not addonPrediction
    updatePredictionToggle()
end)

local bindPredictionLabel = Instance.new("TextLabel")
bindPredictionLabel.Name = "PredictionValue"
bindPredictionLabel.Parent = bindFrame
bindPredictionLabel.BackgroundTransparency = 1
bindPredictionLabel.Position = UDim2.new(0.08, 0, 0.80, 0)
bindPredictionLabel.Size = UDim2.new(0.84, 0, 0, 17)
bindPredictionLabel.Font = Enum.Font.SourceSansBold
bindPredictionLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
bindPredictionLabel.TextSize = 11
bindPredictionLabel.Text = string.format("Prediction: %.2f", predictionStrength)
bindPredictionLabel.TextXAlignment = Enum.TextXAlignment.Left
bindPredictionLabel.ZIndex = 5

local bindPredictionTrack = Instance.new("TextButton")
bindPredictionTrack.Name = "PredictionSlider"
bindPredictionTrack.Parent = bindFrame
bindPredictionTrack.Position = UDim2.new(0.08, 0, 0.88, 0)
bindPredictionTrack.Size = UDim2.new(0.84, 0, 0, 8)
bindPredictionTrack.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
bindPredictionTrack.BorderSizePixel = 0
bindPredictionTrack.Text = ""
bindPredictionTrack.AutoButtonColor = false
bindPredictionTrack.ZIndex = 6
Instance.new("UICorner", bindPredictionTrack).CornerRadius = UDim.new(1, 0)

local bindPredictionFill = Instance.new("Frame")
bindPredictionFill.Name = "Fill"
bindPredictionFill.Parent = bindPredictionTrack
bindPredictionFill.Size = UDim2.new(predictionStrength / 0.5, 0, 1, 0)
bindPredictionFill.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
bindPredictionFill.BorderSizePixel = 0
bindPredictionFill.ZIndex = 7
Instance.new("UICorner", bindPredictionFill).CornerRadius = UDim.new(1, 0)

local bindPredictionKnob = Instance.new("Frame")
bindPredictionKnob.Name = "Knob"
bindPredictionKnob.Parent = bindPredictionTrack
bindPredictionKnob.AnchorPoint = Vector2.new(0.5, 0.5)
bindPredictionKnob.Position = UDim2.new(predictionStrength / 0.5, 0, 0.5, 0)
bindPredictionKnob.Size = UDim2.new(0, 14, 0, 14)
bindPredictionKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
bindPredictionKnob.BorderSizePixel = 0
bindPredictionKnob.ZIndex = 8
Instance.new("UICorner", bindPredictionKnob).CornerRadius = UDim.new(1, 0)

local bindPredictionDragging = false

local function updateBindPredictionSlider(screenX)
    local width = bindPredictionTrack.AbsoluteSize.X
    if width <= 0 then return end

    local alpha = math.clamp(
        (screenX - bindPredictionTrack.AbsolutePosition.X) / width,
        0,
        1
    )

    predictionStrength = math.floor((alpha * 0.5) * 100 + 0.5) / 100
    local value = predictionStrength / 0.5

    bindPredictionFill.Size = UDim2.new(value, 0, 1, 0)
    bindPredictionKnob.Position = UDim2.new(value, 0, 0.5, 0)
    bindPredictionLabel.Text = string.format("Prediction: %.2f", predictionStrength)
end

local function beginBindPredictionDrag(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        bindPredictionDragging = true
        updateBindPredictionSlider(input.Position.X)
    end
end

bindPredictionTrack.InputBegan:Connect(beginBindPredictionDrag)
bindPredictionFill.InputBegan:Connect(beginBindPredictionDrag)
bindPredictionKnob.InputBegan:Connect(beginBindPredictionDrag)

connect(UserInputService.InputChanged,function(input)
    if bindPredictionDragging
        and (input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch) then
        updateBindPredictionSlider(input.Position.X)
    end
end)

connect(UserInputService.InputEnded,function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        bindPredictionDragging = false
    end
end)

updatePredictionToggle()

--========================================================--
-- DRAG SECOND GUI
--========================================================--

local bindDragging = false
local bindDragStart = nil
local bindStartPosition = nil
local bindDragInput = nil

bindFrame.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then

        bindDragging = true
        bindDragStart = input.Position
        bindStartPosition = bindFrame.Position

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                bindDragging = false
            end
        end)
    end
end)

bindFrame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then

        bindDragInput = input
    end
end)

connect(UserInputService.InputChanged,function(input)
    if input == bindDragInput and bindDragging then
        local delta = input.Position - bindDragStart

        bindFrame.Position = UDim2.new(
            bindStartPosition.X.Scale,
            bindStartPosition.X.Offset + delta.X,
            bindStartPosition.Y.Scale,
            bindStartPosition.Y.Offset + delta.Y
        )
    end
end)

--========================================================--
-- UPDATE BIND GUI
--========================================================--

local function updateBindGui()
    bindButton.Text = "Bind: " .. aimBindName
    modeButton.Text = "Mode: " .. bindMode

    if waitingForBind then
        bindButton.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
        bindButton.Text = "Press any button..."
        bindStatus.Text = "Waiting for input..."
        bindStatus.TextColor3 = Color3.fromRGB(200, 150, 255)
    else
        bindButton.BackgroundColor3 = Color3.fromRGB(40, 40, 40)
        bindStatus.Text = "Click Bind to change"
        bindStatus.TextColor3 = Color3.fromRGB(180, 180, 180)
    end
end

--========================================================--
-- CHANGE BIND
--========================================================--

bindButton.MouseButton1Click:Connect(function()
    if waitingForBind then
        waitingForBind = false
    else
        waitingForBind = true
    end

    updateBindGui()
end)

--========================================================--
-- CHANGE MODE
--========================================================--

modeButton.MouseButton1Click:Connect(function()
    if bindMode == "Toggle" then
        bindMode = "Hold"
    else
        bindMode = "Toggle"

        if bindHoldActive then
            bindHoldActive = false
        end
    end

    updateBindGui()
end)

--========================================================--
-- BIND INPUT HANDLING
--========================================================--

connect(UserInputService.InputBegan,function(input, gameProcessed)
    if waitingForBind then
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            return
        end

        if input.UserInputType == Enum.UserInputType.Keyboard then
            if input.KeyCode == Enum.KeyCode.Unknown then
                return
            end

            aimBindType = Enum.UserInputType.Keyboard
            aimBindKeyCode = input.KeyCode
            aimBindName = input.KeyCode.Name

        elseif input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.MouseButton2
            or input.UserInputType == Enum.UserInputType.MouseButton3 then

            aimBindType = input.UserInputType
            aimBindKeyCode = Enum.KeyCode.Unknown
            aimBindName = getInputName(input)

        elseif input.UserInputType == Enum.UserInputType.Gamepad1 then
            aimBindType = Enum.UserInputType.Gamepad1
            aimBindKeyCode = input.KeyCode
            aimBindName = input.KeyCode.Name

        else
            return
        end

        waitingForBind = false
        bindHoldActive = false

        updateBindGui()

        sendNotification(
            "Bind changed to: " .. aimBindName,
            Color3.fromRGB(138, 43, 226)
        )

        return
    end

    if gameProcessed then
        return
    end

    if not inputMatchesBind(input) then
        return
    end

    if bindMode == "Toggle" then
        toggleAim()

    elseif bindMode == "Hold" then
        if not bindHoldActive then
            bindHoldActive = true
            enableAim()
        end
    end
end)

connect(UserInputService.InputEnded,function(input)
    if not inputMatchesBind(input) then
        return
    end

    if bindMode == "Hold" then
        if bindHoldActive then
            bindHoldActive = false
            disableAim()
        end
    end
end)

updateBindGui()
--========================================================--
-- ADDONS MENU
--========================================================--

local openAimAppearanceMenu

local function openAddonsMenu()
    if a:FindFirstChild("AddonsFrame") then
        a.AddonsFrame:Destroy()
    end

    local addonsFrame = Instance.new("Frame", a)
    addonsFrame.ZIndex = 20
    addonsFrame.Name = "AddonsFrame"
    addonsFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    addonsFrame.Position = UDim2.new(0.5, -120, 0.5, -160)
    addonsFrame.Size = UDim2.new(0, 240, 0, 390)
    addonsFrame.ZIndex = 30

    Instance.new("UICorner", addonsFrame).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", addonsFrame)
    stroke.Color = Color3.fromRGB(138, 43, 226)
    stroke.Thickness = 2

    local title = Instance.new("TextLabel", addonsFrame)
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(1, 0, 0, 28)
    title.Text = "Extra Addons 🧩"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.SourceSansBold
    title.TextSize = 15
    title.ZIndex = 31

    local function createAddonToggle(posY, text, currentVal, onClick)
        local btn = Instance.new("TextButton", addonsFrame)
        btn.Position = UDim2.new(0.1, 0, posY, 0)
        btn.Size = UDim2.new(0.8, 0, 0, 25)
        btn.BackgroundColor3 = currentVal
            and Color3.fromRGB(40, 160, 60)
            or Color3.fromRGB(180, 40, 40)

        btn.Text = text .. ": " .. (currentVal and "ON" or "OFF")
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.SourceSansBold
        btn.TextSize = 11
        btn.ZIndex = 31

        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        btn.MouseButton1Click:Connect(function()
            local newVal = onClick()

            btn.Text = text .. ": " .. (newVal and "ON" or "OFF")

            btn.BackgroundColor3 = newVal
                and Color3.fromRGB(40, 160, 60)
                or Color3.fromRGB(180, 40, 40)
        end)
    end

    local autoBestBtn = Instance.new("TextButton", addonsFrame)
    autoBestBtn.Position = UDim2.new(0.1, 0, 0.1, 0)
    autoBestBtn.Size = UDim2.new(0.8, 0, 0, 25)
    autoBestBtn.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
    autoBestBtn.Text = "⚡ Auto Best Settings"
    autoBestBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    autoBestBtn.Font = Enum.Font.SourceSansBold
    autoBestBtn.TextSize = 11
    autoBestBtn.ZIndex = 31

    Instance.new("UICorner", autoBestBtn).CornerRadius = UDim.new(0, 6)

    autoBestBtn.MouseButton1Click:Connect(function()
        addonPrediction = true
        addonTeamCheck = true
        addonShake = true
        addonLowHealthSafe = true
        addonTargetLine = false
        addonTargetStats = true

        sendNotification(
            "Applied Best Stealth Addons! ⚡",
            Color3.fromRGB(65, 255, 65)
        )

        addonsFrame:Destroy()
        openAddonsMenu()
    end)

    createAddonToggle(
        0.16,
        "Prediction (توقع)",
        addonPrediction,
        function()
            addonPrediction = not addonPrediction
            return addonPrediction
        end
    )

    -- Prediction slider (0.00 a 0.50)
    local predictionLabel = Instance.new("TextLabel", addonsFrame)
    predictionLabel.BackgroundTransparency = 1
    predictionLabel.Position = UDim2.new(0.1, 0, 0.235, 0)
    predictionLabel.Size = UDim2.new(0.8, 0, 0, 20)
    predictionLabel.Font = Enum.Font.SourceSansBold
    predictionLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    predictionLabel.TextSize = 12
    predictionLabel.Text = string.format("Prediction: %.2f", predictionStrength)
    predictionLabel.TextXAlignment = Enum.TextXAlignment.Left
    predictionLabel.ZIndex = 31

    local predictionTrack = Instance.new("TextButton", addonsFrame)
    predictionTrack.Name = "PredictionSlider"
    predictionTrack.Position = UDim2.new(0.1, 0, 0.30, 0)
    predictionTrack.Size = UDim2.new(0.8, 0, 0, 10)
    predictionTrack.BackgroundColor3 = Color3.fromRGB(55, 55, 55)
    predictionTrack.BorderSizePixel = 0
    predictionTrack.Text = ""
    predictionTrack.AutoButtonColor = false
    predictionTrack.ZIndex = 31
    Instance.new("UICorner", predictionTrack).CornerRadius = UDim.new(1, 0)

    local predictionFill = Instance.new("Frame", predictionTrack)
    predictionFill.Name = "Fill"
    predictionFill.Size = UDim2.new(predictionStrength / 0.5, 0, 1, 0)
    predictionFill.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
    predictionFill.BorderSizePixel = 0
    predictionFill.ZIndex = 32
    Instance.new("UICorner", predictionFill).CornerRadius = UDim.new(1, 0)

    local predictionKnob = Instance.new("Frame", predictionTrack)
    predictionKnob.Name = "Knob"
    predictionKnob.AnchorPoint = Vector2.new(0.5, 0.5)
    predictionKnob.Position = UDim2.new(predictionStrength / 0.5, 0, 0.5, 0)
    predictionKnob.Size = UDim2.new(0, 14, 0, 14)
    predictionKnob.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
    predictionKnob.BorderSizePixel = 0
    predictionKnob.ZIndex = 33
    Instance.new("UICorner", predictionKnob).CornerRadius = UDim.new(1, 0)

    local predictionDragging = false

    local function updatePredictionSlider(inputX)
        local trackWidth = predictionTrack.AbsoluteSize.X
        if trackWidth <= 0 then
            return
        end

        local alpha = math.clamp(
            (inputX - predictionTrack.AbsolutePosition.X) / trackWidth,
            0,
            1
        )

        predictionStrength = math.floor((alpha * 0.5) * 100 + 0.5) / 100
        local sliderValue = predictionStrength / 0.5

        predictionFill.Size = UDim2.new(sliderValue, 0, 1, 0)
        predictionKnob.Position = UDim2.new(sliderValue, 0, 0.5, 0)
        predictionLabel.Text = string.format("Prediction: %.2f", predictionStrength)
    end

    local function beginPredictionDrag(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            predictionDragging = true
            updatePredictionSlider(input.Position.X)
        end
    end

    predictionTrack.InputBegan:Connect(beginPredictionDrag)
    predictionFill.InputBegan:Connect(beginPredictionDrag)
    predictionKnob.InputBegan:Connect(beginPredictionDrag)

    connect(UserInputService.InputChanged,function(input)
        if predictionDragging
            and (input.UserInputType == Enum.UserInputType.MouseMovement
                or input.UserInputType == Enum.UserInputType.Touch) then
            updatePredictionSlider(input.Position.X)
        end
    end)

    connect(UserInputService.InputEnded,function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            predictionDragging = false
        end
    end)

    createAddonToggle(
        0.39,
        "Team Check (تجاهل التيم)",
        addonTeamCheck,
        function()
            addonTeamCheck = not addonTeamCheck
            return addonTeamCheck
        end
    )

    createAddonToggle(
        0.48,
        "Target Line (خط الليزر)",
        addonTargetLine,
        function()
            addonTargetLine = not addonTargetLine

            if not addonTargetLine then
                targetLine.Visible = false
            end

            return addonTargetLine
        end
    )

    createAddonToggle(
        0.57,
        "Realistic Shake (اهتزاز)",
        addonShake,
        function()
            addonShake = not addonShake
            return addonShake
        end
    )

    createAddonToggle(
        0.66,
        "Low Health Safe (هروب)",
        addonLowHealthSafe,
        function()
            addonLowHealthSafe = not addonLowHealthSafe
            return addonLowHealthSafe
        end
    )

    createAddonToggle(
        0.75,
        "Target Stats (معلومات الخصم)",
        addonTargetStats,
        function()
            addonTargetStats = not addonTargetStats
            statsFrame.Visible = addonTargetStats and u and v ~= nil
            return addonTargetStats
        end
    )

    local backBtn = Instance.new("TextButton", addonsFrame)
    backBtn.Position = UDim2.new(0.1, 0, 0.88, 0)
    backBtn.Size = UDim2.new(0.8, 0, 0, 25)
    backBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    backBtn.Text = "◀ Back to Visuals"
    backBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    backBtn.Font = Enum.Font.SourceSansBold
    backBtn.TextSize = 12
    backBtn.ZIndex = 31

    Instance.new("UICorner", backBtn).CornerRadius = UDim.new(0, 6)

    backBtn.MouseButton1Click:Connect(function()
        addonsFrame:Destroy()
        openAimAppearanceMenu()
    end)
end
--========================================================--
-- NOTIFICATION MENU
--========================================================--

local function openNotificationMenu()
    if a:FindFirstChild("SubSettingsFrame") then
        a.SubSettingsFrame:Destroy()
    end

    if a:FindFirstChild("NotifSettingsFrame") then
        a.NotifSettingsFrame:Destroy()
    end

    local notifFrame = Instance.new("Frame", a)
    notifFrame.ZIndex = 20
    notifFrame.Name = "NotifSettingsFrame"
    notifFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    notifFrame.Position = UDim2.new(0.5, -120, 0.5, -90)
    notifFrame.Size = UDim2.new(0, 240, 0, 180)
    notifFrame.ZIndex = 30

    Instance.new("UICorner", notifFrame).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", notifFrame)
    stroke.Color = Color3.fromRGB(138, 43, 226)
    stroke.Thickness = 2

    local title = Instance.new("TextLabel", notifFrame)
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Text = "Notification Settings 🔔"
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.SourceSansBold
    title.TextSize = 15
    title.ZIndex = 31

    local notifToggleBtn = Instance.new("TextButton", notifFrame)
    notifToggleBtn.Position = UDim2.new(0.1, 0, 0.25, 0)
    notifToggleBtn.Size = UDim2.new(0.8, 0, 0, 30)
    notifToggleBtn.BackgroundColor3 = notificationsEnabled
        and Color3.fromRGB(40, 160, 60)
        or Color3.fromRGB(180, 40, 40)

    notifToggleBtn.Text = "Notifications: "
        .. (notificationsEnabled and "ON" or "OFF")

    notifToggleBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    notifToggleBtn.Font = Enum.Font.SourceSansBold
    notifToggleBtn.TextSize = 13
    notifToggleBtn.ZIndex = 31

    Instance.new("UICorner", notifToggleBtn).CornerRadius = UDim.new(0, 6)

    notifToggleBtn.MouseButton1Click:Connect(function()
        notificationsEnabled = not notificationsEnabled

        notifToggleBtn.Text = "Notifications: "
            .. (notificationsEnabled and "ON" or "OFF")

        notifToggleBtn.BackgroundColor3 = notificationsEnabled
            and Color3.fromRGB(40, 160, 60)
            or Color3.fromRGB(180, 40, 40)
    end)

    local ultWarnBtn = Instance.new("TextButton", notifFrame)
    ultWarnBtn.Position = UDim2.new(0.1, 0, 0.48, 0)
    ultWarnBtn.Size = UDim2.new(0.8, 0, 0, 30)
    ultWarnBtn.BackgroundColor3 = ultWarnEnabled
        and Color3.fromRGB(40, 160, 60)
        or Color3.fromRGB(180, 40, 40)

    ultWarnBtn.Text = "Ult Warning: "
        .. (ultWarnEnabled and "ON" or "OFF")

    ultWarnBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    ultWarnBtn.Font = Enum.Font.SourceSansBold
    ultWarnBtn.TextSize = 13
    ultWarnBtn.ZIndex = 31

    Instance.new("UICorner", ultWarnBtn).CornerRadius = UDim.new(0, 6)

    ultWarnBtn.MouseButton1Click:Connect(function()
        ultWarnEnabled = not ultWarnEnabled

        ultWarnBtn.Text = "Ult Warning: "
            .. (ultWarnEnabled and "ON" or "OFF")

        ultWarnBtn.BackgroundColor3 = ultWarnEnabled
            and Color3.fromRGB(40, 160, 60)
            or Color3.fromRGB(180, 40, 40)
    end)

    local backBtn = Instance.new("TextButton", notifFrame)
    backBtn.Position = UDim2.new(0.1, 0, 0.72, 0)
    backBtn.Size = UDim2.new(0.8, 0, 0, 30)
    backBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    backBtn.Text = "◀ Back to Visuals"
    backBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    backBtn.Font = Enum.Font.SourceSansBold
    backBtn.TextSize = 13
    backBtn.ZIndex = 31

    Instance.new("UICorner", backBtn).CornerRadius = UDim.new(0, 6)

    backBtn.MouseButton1Click:Connect(function()
        notifFrame:Destroy()
        openAimAppearanceMenu()
    end)
end
--========================================================--
-- VISUAL SETTINGS
--========================================================--

openAimAppearanceMenu = function()
    if a:FindFirstChild("SubSettingsFrame") then
        a.SubSettingsFrame:Destroy()
    end

    if a:FindFirstChild("NotifSettingsFrame") then
        a.NotifSettingsFrame:Destroy()
    end

    if a:FindFirstChild("AddonsFrame") then
        a.AddonsFrame:Destroy()
    end

    local subFrame = Instance.new("Frame", a)
    subFrame.ZIndex = 20
    subFrame.Name = "SubSettingsFrame"
    subFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    subFrame.Position = UDim2.new(0.5, -120, 0.5, -150)
    subFrame.Size = UDim2.new(0, 240, 0, 310)
    subFrame.ZIndex = 30

    Instance.new("UICorner", subFrame).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", subFrame)
    stroke.Color = Color3.fromRGB(138, 43, 226)
    stroke.Thickness = 2

    local subTitle = Instance.new("TextLabel", subFrame)
    subTitle.BackgroundTransparency = 1
    subTitle.Size = UDim2.new(1, 0, 0, 28)
    subTitle.Text = "Visual Settings"
    subTitle.TextColor3 = Color3.fromRGB(255, 255, 255)
    subTitle.Font = Enum.Font.SourceSansBold
    subTitle.TextSize = 15
    subTitle.ZIndex = 31

    local toggleVisualBtn = Instance.new("TextButton", subFrame)
    toggleVisualBtn.Position = UDim2.new(0.1, 0, 0.1, 0)
    toggleVisualBtn.Size = UDim2.new(0.8, 0, 0, 25)
    toggleVisualBtn.BackgroundColor3 = visualEnabled
        and Color3.fromRGB(40, 160, 60)
        or Color3.fromRGB(180, 40, 40)

    toggleVisualBtn.Text = "Visual Shapes: "
        .. (visualEnabled and "ON" or "OFF")

    toggleVisualBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    toggleVisualBtn.Font = Enum.Font.SourceSansBold
    toggleVisualBtn.TextSize = 12
    toggleVisualBtn.ZIndex = 31

    Instance.new("UICorner", toggleVisualBtn).CornerRadius = UDim.new(0, 6)

    toggleVisualBtn.MouseButton1Click:Connect(function()
        visualEnabled = not visualEnabled

        toggleVisualBtn.Text = "Visual Shapes: "
            .. (visualEnabled and "ON" or "OFF")

        toggleVisualBtn.BackgroundColor3 = visualEnabled
            and Color3.fromRGB(40, 160, 60)
            or Color3.fromRGB(180, 40, 40)

        updateAimVisual()
    end)

    local shapeLabel = Instance.new("TextLabel", subFrame)
    shapeLabel.Position = UDim2.new(0.25, 0, 0.21, 0)
    shapeLabel.Size = UDim2.new(0.5, 0, 0, 25)
    shapeLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    shapeLabel.Text = "Shape: " .. aimShapes[currentShapeIndex]
    shapeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    shapeLabel.Font = Enum.Font.SourceSansBold
    shapeLabel.TextSize = 12
    shapeLabel.ZIndex = 31

    Instance.new("UICorner", shapeLabel).CornerRadius = UDim.new(0, 6)

    local shapeLeft = Instance.new("TextButton", subFrame)
    shapeLeft.Position = UDim2.new(0.08, 0, 0.21, 0)
    shapeLeft.Size = UDim2.new(0, 25, 0, 25)
    shapeLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    shapeLeft.Text = "◀"
    shapeLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    shapeLeft.ZIndex = 31

    Instance.new("UICorner", shapeLeft).CornerRadius = UDim.new(0, 6)

    local shapeRight = Instance.new("TextButton", subFrame)
    shapeRight.Position = UDim2.new(0.8, 0, 0.21, 0)
    shapeRight.Size = UDim2.new(0, 25, 0, 25)
    shapeRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    shapeRight.Text = "▶"
    shapeRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    shapeRight.ZIndex = 31

    Instance.new("UICorner", shapeRight).CornerRadius = UDim.new(0, 6)

    shapeLeft.MouseButton1Click:Connect(function()
        currentShapeIndex = currentShapeIndex - 1

        if currentShapeIndex < 1 then
            currentShapeIndex = #aimShapes
        end

        shapeLabel.Text = "Shape: " .. aimShapes[currentShapeIndex]
        updateAimVisual()
    end)

    shapeRight.MouseButton1Click:Connect(function()
        currentShapeIndex = currentShapeIndex + 1

        if currentShapeIndex > #aimShapes then
            currentShapeIndex = 1
        end

        shapeLabel.Text = "Shape: " .. aimShapes[currentShapeIndex]
        updateAimVisual()
    end)

    local sizeLabel = Instance.new("TextLabel", subFrame)
    sizeLabel.Position = UDim2.new(0.25, 0, 0.32, 0)
    sizeLabel.Size = UDim2.new(0.5, 0, 0, 25)
    sizeLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    sizeLabel.Text = "Size: " .. aimSize
    sizeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    sizeLabel.Font = Enum.Font.SourceSansBold
    sizeLabel.TextSize = 12
    sizeLabel.ZIndex = 31

    Instance.new("UICorner", sizeLabel).CornerRadius = UDim.new(0, 6)

    local sizeLeft = Instance.new("TextButton", subFrame)
    sizeLeft.Position = UDim2.new(0.08, 0, 0.32, 0)
    sizeLeft.Size = UDim2.new(0, 25, 0, 25)
    sizeLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    sizeLeft.Text = "◀"
    sizeLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    sizeLeft.ZIndex = 31

    Instance.new("UICorner", sizeLeft).CornerRadius = UDim.new(0, 6)

    local sizeRight = Instance.new("TextButton", subFrame)
    sizeRight.Position = UDim2.new(0.8, 0, 0.32, 0)
    sizeRight.Size = UDim2.new(0, 25, 0, 25)
    sizeRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    sizeRight.Text = "▶"
    sizeRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    sizeRight.ZIndex = 31

    Instance.new("UICorner", sizeRight).CornerRadius = UDim.new(0, 6)

    sizeLeft.MouseButton1Click:Connect(function()
        aimSize = math.max(20, aimSize - 10)
        sizeLabel.Text = "Size: " .. aimSize
        updateAimVisual()
    end)

    sizeRight.MouseButton1Click:Connect(function()
        aimSize = math.min(300, aimSize + 10)
        sizeLabel.Text = "Size: " .. aimSize
        updateAimVisual()
    end)
    local colorLabel = Instance.new("TextLabel", subFrame)
    colorLabel.Position = UDim2.new(0.25, 0, 0.43, 0)
    colorLabel.Size = UDim2.new(0.5, 0, 0, 25)
    colorLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    colorLabel.Text = "Aim: " .. availableColors[currentAimColorIdx].Name
    colorLabel.TextColor3 = availableColors[currentAimColorIdx].Color
    colorLabel.Font = Enum.Font.SourceSansBold
    colorLabel.TextSize = 12
    colorLabel.ZIndex = 31

    Instance.new("UICorner", colorLabel).CornerRadius = UDim.new(0, 6)

    local colorLeft = Instance.new("TextButton", subFrame)
    colorLeft.Position = UDim2.new(0.08, 0, 0.43, 0)
    colorLeft.Size = UDim2.new(0, 25, 0, 25)
    colorLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    colorLeft.Text = "◀"
    colorLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    colorLeft.ZIndex = 31

    Instance.new("UICorner", colorLeft).CornerRadius = UDim.new(0, 6)

    local colorRight = Instance.new("TextButton", subFrame)
    colorRight.Position = UDim2.new(0.8, 0, 0.43, 0)
    colorRight.Size = UDim2.new(0, 25, 0, 25)
    colorRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    colorRight.Text = "▶"
    colorRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    colorRight.ZIndex = 31

    Instance.new("UICorner", colorRight).CornerRadius = UDim.new(0, 6)

    colorLeft.MouseButton1Click:Connect(function()
        currentAimColorIdx = currentAimColorIdx - 1

        if currentAimColorIdx < 1 then
            currentAimColorIdx = #availableColors
        end

        colorLabel.Text = "Aim: " .. availableColors[currentAimColorIdx].Name
        colorLabel.TextColor3 = availableColors[currentAimColorIdx].Color

        updateAimVisual()
    end)

    colorRight.MouseButton1Click:Connect(function()
        currentAimColorIdx = currentAimColorIdx + 1

        if currentAimColorIdx > #availableColors then
            currentAimColorIdx = 1
        end

        colorLabel.Text = "Aim: " .. availableColors[currentAimColorIdx].Name
        colorLabel.TextColor3 = availableColors[currentAimColorIdx].Color

        updateAimVisual()
    end)

    local hlLabel = Instance.new("TextLabel", subFrame)
    hlLabel.Position = UDim2.new(0.25, 0, 0.54, 0)
    hlLabel.Size = UDim2.new(0.5, 0, 0, 25)
    hlLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    hlLabel.Text = "HL Color: " .. availableColors[currentHighlightColorIdx].Name
    hlLabel.TextColor3 = availableColors[currentHighlightColorIdx].Color
    hlLabel.Font = Enum.Font.SourceSansBold
    hlLabel.TextSize = 12
    hlLabel.ZIndex = 31

    Instance.new("UICorner", hlLabel).CornerRadius = UDim.new(0, 6)

    local hlLeft = Instance.new("TextButton", subFrame)
    hlLeft.Position = UDim2.new(0.08, 0, 0.54, 0)
    hlLeft.Size = UDim2.new(0, 25, 0, 25)
    hlLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    hlLeft.Text = "◀"
    hlLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    hlLeft.ZIndex = 31

    Instance.new("UICorner", hlLeft).CornerRadius = UDim.new(0, 6)

    local hlRight = Instance.new("TextButton", subFrame)
    hlRight.Position = UDim2.new(0.8, 0, 0.54, 0)
    hlRight.Size = UDim2.new(0, 25, 0, 25)
    hlRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    hlRight.Text = "▶"
    hlRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    hlRight.ZIndex = 31

    Instance.new("UICorner", hlRight).CornerRadius = UDim.new(0, 6)

    hlLeft.MouseButton1Click:Connect(function()
        currentHighlightColorIdx = currentHighlightColorIdx - 1

        if currentHighlightColorIdx < 1 then
            currentHighlightColorIdx = #availableColors
        end

        hlLabel.Text = "HL Color: "
            .. availableColors[currentHighlightColorIdx].Name

        hlLabel.TextColor3 =
            availableColors[currentHighlightColorIdx].Color
    end)

    hlRight.MouseButton1Click:Connect(function()
        currentHighlightColorIdx = currentHighlightColorIdx + 1

        if currentHighlightColorIdx > #availableColors then
            currentHighlightColorIdx = 1
        end

        hlLabel.Text = "HL Color: "
            .. availableColors[currentHighlightColorIdx].Name

        hlLabel.TextColor3 =
            availableColors[currentHighlightColorIdx].Color
    end)

    local modeLabel = Instance.new("TextLabel", subFrame)
    modeLabel.Position = UDim2.new(0.25, 0, 0.65, 0)
    modeLabel.Size = UDim2.new(0.5, 0, 0, 25)
    modeLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    modeLabel.Text = "HL Mode: " .. hlModes[currentHlModeIdx]
    modeLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    modeLabel.Font = Enum.Font.SourceSansBold
    modeLabel.TextSize = 11
    modeLabel.ZIndex = 31

    Instance.new("UICorner", modeLabel).CornerRadius = UDim.new(0, 6)

    local modeLeft = Instance.new("TextButton", subFrame)
    modeLeft.Position = UDim2.new(0.08, 0, 0.65, 0)
    modeLeft.Size = UDim2.new(0, 25, 0, 25)
    modeLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    modeLeft.Text = "◀"
    modeLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    modeLeft.ZIndex = 31

    Instance.new("UICorner", modeLeft).CornerRadius = UDim.new(0, 6)

    local modeRight = Instance.new("TextButton", subFrame)
    modeRight.Position = UDim2.new(0.8, 0, 0.65, 0)
    modeRight.Size = UDim2.new(0, 25, 0, 25)
    modeRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    modeRight.Text = "▶"
    modeRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    modeRight.ZIndex = 31

    Instance.new("UICorner", modeRight).CornerRadius = UDim.new(0, 6)

    modeLeft.MouseButton1Click:Connect(function()
        currentHlModeIdx = currentHlModeIdx - 1

        if currentHlModeIdx < 1 then
            currentHlModeIdx = #hlModes
        end

        modeLabel.Text = "HL Mode: " .. hlModes[currentHlModeIdx]
    end)

    modeRight.MouseButton1Click:Connect(function()
        currentHlModeIdx = currentHlModeIdx + 1

        if currentHlModeIdx > #hlModes then
            currentHlModeIdx = 1
        end

        modeLabel.Text = "HL Mode: " .. hlModes[currentHlModeIdx]
    end)

    local addonsBtn = Instance.new("TextButton", subFrame)
    addonsBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    addonsBtn.Position = UDim2.new(0.08, 0, 0.84, 0)
    addonsBtn.Size = UDim2.new(0, 28, 0, 28)
    addonsBtn.Text = "🧩"
    addonsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    addonsBtn.Font = Enum.Font.SourceSansBold
    addonsBtn.TextSize = 14
    addonsBtn.ZIndex = 31

    Instance.new("UICorner", addonsBtn).CornerRadius = UDim.new(0, 6)

    addonsBtn.MouseButton1Click:Connect(function()
        subFrame:Destroy()
        openAddonsMenu()
    end)

    local applyBtn = Instance.new("TextButton", subFrame)
    applyBtn.BackgroundColor3 = Color3.fromRGB(138, 43, 226)
    applyBtn.Position = UDim2.new(0.23, 0, 0.84, 0)
    applyBtn.Size = UDim2.new(0.52, 0, 0, 28)
    applyBtn.Text = "Apply & Save"
    applyBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    applyBtn.Font = Enum.Font.SourceSansBold
    applyBtn.TextSize = 12
    applyBtn.ZIndex = 31

    Instance.new("UICorner", applyBtn).CornerRadius = UDim.new(0, 6)

    local notifMenuBtn = Instance.new("TextButton", subFrame)
    notifMenuBtn.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    notifMenuBtn.Position = UDim2.new(0.78, 0, 0.84, 0)
    notifMenuBtn.Size = UDim2.new(0, 28, 0, 28)
    notifMenuBtn.Text = "🔔"
    notifMenuBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    notifMenuBtn.Font = Enum.Font.SourceSansBold
    notifMenuBtn.TextSize = 14
    notifMenuBtn.ZIndex = 31

    Instance.new("UICorner", notifMenuBtn).CornerRadius = UDim.new(0, 6)

    notifMenuBtn.MouseButton1Click:Connect(function()
        subFrame:Destroy()
        openNotificationMenu()
    end)

    applyBtn.MouseButton1Click:Connect(function()
        espHighlight.FillColor =
            availableColors[currentHighlightColorIdx].Color

        updateAimVisual()

        subFrame:Destroy()

        if a:FindFirstChild("SafetyFrame") then
            a.SafetyFrame:Destroy()
        end
    end)
end
--========================================================--
-- PRESET EDIT MENU
--========================================================--

local function openPresetEditMenu(presetKey)
    if a:FindFirstChild("PresetEditFrame") then
        a.PresetEditFrame:Destroy()
    end

    local editFrame = Instance.new("Frame", a)
    editFrame.ZIndex = 20
    editFrame.Name = "PresetEditFrame"
    editFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
    editFrame.Position = UDim2.new(0.5, -120, 0.5, -110)
    editFrame.Size = UDim2.new(0, 240, 0, 220)
    editFrame.ZIndex = 30

    Instance.new("UICorner", editFrame).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", editFrame)
    stroke.Color = Color3.fromRGB(138, 43, 226)
    stroke.Thickness = 2

    local presetData = activePresets[presetKey]

    local title = Instance.new("TextLabel", editFrame)
    title.BackgroundTransparency = 1
    title.Size = UDim2.new(1, 0, 0, 30)
    title.Text = "Edit: " .. presetData.Title
    title.TextColor3 = Color3.fromRGB(255, 255, 255)
    title.Font = Enum.Font.SourceSansBold
    title.TextSize = 14
    title.ZIndex = 31

    local spdLabel = Instance.new("TextLabel", editFrame)
    spdLabel.Position = UDim2.new(0.25, 0, 0.18, 0)
    spdLabel.Size = UDim2.new(0.5, 0, 0, 26)
    spdLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    spdLabel.Text = "Speed: " .. presetData.Speed
    spdLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    spdLabel.Font = Enum.Font.SourceSansBold
    spdLabel.TextSize = 12
    spdLabel.ZIndex = 31

    Instance.new("UICorner", spdLabel).CornerRadius = UDim.new(0, 6)

    local spdLeft = Instance.new("TextButton", editFrame)
    spdLeft.Position = UDim2.new(0.08, 0, 0.18, 0)
    spdLeft.Size = UDim2.new(0, 26, 0, 26)
    spdLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    spdLeft.Text = "◀"
    spdLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    spdLeft.ZIndex = 31

    Instance.new("UICorner", spdLeft).CornerRadius = UDim.new(0, 6)

    local spdRight = Instance.new("TextButton", editFrame)
    spdRight.Position = UDim2.new(0.8, 0, 0.18, 0)
    spdRight.Size = UDim2.new(0, 26, 0, 26)
    spdRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    spdRight.Text = "▶"
    spdRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    spdRight.ZIndex = 31

    Instance.new("UICorner", spdRight).CornerRadius = UDim.new(0, 6)

    spdLeft.MouseButton1Click:Connect(function()
        presetData.Speed = math.max(16, presetData.Speed - 2)
        spdLabel.Text = "Speed: " .. presetData.Speed
    end)

    spdRight.MouseButton1Click:Connect(function()
        presetData.Speed = math.min(100, presetData.Speed + 2)
        spdLabel.Text = "Speed: " .. presetData.Speed
    end)

    local smtLabel = Instance.new("TextLabel", editFrame)
    smtLabel.Position = UDim2.new(0.25, 0, 0.36, 0)
    smtLabel.Size = UDim2.new(0.5, 0, 0, 26)
    smtLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    smtLabel.Text = "Smooth: " .. tostring(presetData.Smooth)
    smtLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    smtLabel.Font = Enum.Font.SourceSansBold
    smtLabel.TextSize = 12
    smtLabel.ZIndex = 31

    Instance.new("UICorner", smtLabel).CornerRadius = UDim.new(0, 6)

    local smtLeft = Instance.new("TextButton", editFrame)
    smtLeft.Position = UDim2.new(0.08, 0, 0.36, 0)
    smtLeft.Size = UDim2.new(0, 26, 0, 26)
    smtLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    smtLeft.Text = "◀"
    smtLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    smtLeft.ZIndex = 31

    Instance.new("UICorner", smtLeft).CornerRadius = UDim.new(0, 6)

    local smtRight = Instance.new("TextButton", editFrame)
    smtRight.Position = UDim2.new(0.8, 0, 0.36, 0)
    smtRight.Size = UDim2.new(0, 26, 0, 26)
    smtRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    smtRight.Text = "▶"
    smtRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    smtRight.ZIndex = 31

    Instance.new("UICorner", smtRight).CornerRadius = UDim.new(0, 6)

    smtLeft.MouseButton1Click:Connect(function()
        presetData.Smooth = math.max(
            0,
            math.floor(
                (presetData.Smooth - 0.05) * 100 + 0.5
            ) / 100
        )

        smtLabel.Text = "Smooth: " .. tostring(presetData.Smooth)
    end)

    smtRight.MouseButton1Click:Connect(function()
        presetData.Smooth = math.min(
            1,
            math.floor(
                (presetData.Smooth + 0.05) * 100 + 0.5
            ) / 100
        )

        smtLabel.Text = "Smooth: " .. tostring(presetData.Smooth)
    end)

    local jmpLabel = Instance.new("TextLabel", editFrame)
    jmpLabel.Position = UDim2.new(0.25, 0, 0.54, 0)
    jmpLabel.Size = UDim2.new(0.5, 0, 0, 26)
    jmpLabel.BackgroundColor3 = Color3.fromRGB(35, 35, 35)
    jmpLabel.Text = "Inf Jump: "
        .. (presetData.InfJump and "ON" or "OFF")

    jmpLabel.TextColor3 = presetData.InfJump
        and Color3.fromRGB(65, 255, 65)
        or Color3.fromRGB(255, 65, 65)

    jmpLabel.Font = Enum.Font.SourceSansBold
    jmpLabel.TextSize = 12
    jmpLabel.ZIndex = 31

    Instance.new("UICorner", jmpLabel).CornerRadius = UDim.new(0, 6)

    local jmpBtnLeft = Instance.new("TextButton", editFrame)
    jmpBtnLeft.Position = UDim2.new(0.08, 0, 0.54, 0)
    jmpBtnLeft.Size = UDim2.new(0, 26, 0, 26)
    jmpBtnLeft.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    jmpBtnLeft.Text = "◀"
    jmpBtnLeft.TextColor3 = Color3.fromRGB(255, 255, 255)
    jmpBtnLeft.ZIndex = 31

    Instance.new("UICorner", jmpBtnLeft).CornerRadius = UDim.new(0, 6)

    local jmpBtnRight = Instance.new("TextButton", editFrame)
    jmpBtnRight.Position = UDim2.new(0.8, 0, 0.54, 0)
    jmpBtnRight.Size = UDim2.new(0, 26, 0, 26)
    jmpBtnRight.BackgroundColor3 = Color3.fromRGB(50, 50, 50)
    jmpBtnRight.Text = "▶"
    jmpBtnRight.TextColor3 = Color3.fromRGB(255, 255, 255)
    jmpBtnRight.ZIndex = 31

    Instance.new("UICorner", jmpBtnRight).CornerRadius = UDim.new(0, 6)

    local function toggleJump()
        presetData.InfJump = not presetData.InfJump

        jmpLabel.Text = "Inf Jump: "
            .. (presetData.InfJump and "ON" or "OFF")

        jmpLabel.TextColor3 = presetData.InfJump
            and Color3.fromRGB(65, 255, 65)
            or Color3.fromRGB(255, 65, 65)
    end

    jmpBtnLeft.MouseButton1Click:Connect(toggleJump)
    jmpBtnRight.MouseButton1Click:Connect(toggleJump)

    local saveBtn = Instance.new("TextButton", editFrame)
    saveBtn.BackgroundColor3 = Color3.fromRGB(40, 160, 60)
    saveBtn.Position = UDim2.new(0.1, 0, 0.76, 0)
    saveBtn.Size = UDim2.new(0.8, 0, 0, 28)
    saveBtn.Text = "Select & Apply"
    saveBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    saveBtn.Font = Enum.Font.SourceSansBold
    saveBtn.TextSize = 13
    saveBtn.ZIndex = 31

    Instance.new("UICorner", saveBtn).CornerRadius = UDim.new(0, 6)

    saveBtn.MouseButton1Click:Connect(function()
        currentPresetName = presetKey
        y = presetData.Speed
        smoothness = presetData.Smooth
        infJumpEnabled = presetData.InfJump

        editFrame:Destroy()

        if a:FindFirstChild("SafetyFrame") then
            a.SafetyFrame:Destroy()
        end
    end)
end
--========================================================--
-- RESET CONFIRMATION
--========================================================--

local function showResetConfirmation()
    if a:FindFirstChild("ResetConfirmFrame") then
        a.ResetConfirmFrame:Destroy()
    end

    local confirmBox = Instance.new("Frame", a)
    confirmBox.ZIndex = 20
    confirmBox.Name = "ResetConfirmFrame"
    confirmBox.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    confirmBox.Position = UDim2.new(0.5, -110, 0.5, -50)
    confirmBox.Size = UDim2.new(0, 220, 0, 100)
    confirmBox.ZIndex = 50

    Instance.new("UICorner", confirmBox).CornerRadius = UDim.new(0, 10)

    local stroke = Instance.new("UIStroke", confirmBox)
    stroke.Color = Color3.fromRGB(220, 50, 50)
    stroke.Thickness = 2

    local text = Instance.new("TextLabel", confirmBox)
    text.BackgroundTransparency = 1
    text.Position = UDim2.new(0, 10, 0, 10)
    text.Size = UDim2.new(1, -20, 0, 40)
    text.Font = Enum.Font.SourceSansBold
    text.Text = "Reset all settings\nto defaults?"
    text.TextColor3 = Color3.fromRGB(255, 255, 255)
    text.TextSize = 14
    text.ZIndex = 51

    local yes = Instance.new("TextButton", confirmBox)
    yes.BackgroundColor3 = Color3.fromRGB(40, 160, 60)
    yes.Position = UDim2.new(0.1, 0, 0.6, 0)
    yes.Size = UDim2.new(0, 80, 0, 26)
    yes.Font = Enum.Font.SourceSansBold
    yes.Text = "Yes"
    yes.TextColor3 = Color3.fromRGB(255, 255, 255)
    yes.TextSize = 13
    yes.ZIndex = 51

    Instance.new("UICorner", yes).CornerRadius = UDim.new(0, 6)

    local no = Instance.new("TextButton", confirmBox)
    no.BackgroundColor3 = Color3.fromRGB(180, 40, 40)
    no.Position = UDim2.new(0.52, 0, 0.6, 0)
    no.Size = UDim2.new(0, 80, 0, 26)
    no.Font = Enum.Font.SourceSansBold
    no.Text = "No"
    no.TextColor3 = Color3.fromRGB(255, 255, 255)
    no.TextSize = 13
    no.ZIndex = 51

    Instance.new("UICorner", no).CornerRadius = UDim.new(0, 6)

    no.MouseButton1Click:Connect(function()
        confirmBox:Destroy()
    end)

    yes.MouseButton1Click:Connect(function()
        for key, value in pairs(defaultPresets) do
            activePresets[key].Speed = value.Speed
            activePresets[key].Smooth = value.Smooth
            activePresets[key].InfJump = value.InfJump
        end

        currentPresetName = "Medium"
        y = activePresets.Medium.Speed
        smoothness = activePresets.Medium.Smooth
        infJumpEnabled = activePresets.Medium.InfJump

        visualEnabled = false
        notificationsEnabled = false
        ultWarnEnabled = false
        currentHlModeIdx = 1

        addonPrediction = false
        predictionStrength = 0.12
        if bindPredictionLabel then
            bindPredictionLabel.Text = string.format("Prediction: %.2f", predictionStrength)
            bindPredictionFill.Size = UDim2.new(predictionStrength / 0.5, 0, 1, 0)
            bindPredictionKnob.Position = UDim2.new(predictionStrength / 0.5, 0, 0.5, 0)
        end
        if predictionToggle then updatePredictionToggle() end
        addonTeamCheck = false
        addonTargetLine = false
        addonShake = false
        addonLowHealthSafe = false
        addonTargetStats = false

        statsFrame.Visible = false
        targetLine.Visible = false

        updateAimVisual()

        confirmBox:Destroy()
    end)
end

--========================================================--
-- SAFETY MENU
--========================================================--

local function showSafetyMenu()
    if a:FindFirstChild("SafetyFrame") then
        a.SafetyFrame:Destroy()
        return
    end

    local menuFrame = Instance.new("Frame", a)
    menuFrame.ZIndex = 20
    menuFrame.Name = "SafetyFrame"
    menuFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
    menuFrame.Position = UDim2.new(0.5, -125, 0.5, -110)
    menuFrame.Size = UDim2.new(0, 250, 0, 220)
    menuFrame.ZIndex = 20

    Instance.new("UICorner", menuFrame).CornerRadius = UDim.new(0, 12)

    local stroke = Instance.new("UIStroke", menuFrame)
    stroke.Color = Color3.fromRGB(138, 43, 226)
    stroke.Thickness = 2

    local titleLabel = Instance.new("TextLabel", menuFrame)
    titleLabel.BackgroundTransparency = 1
    titleLabel.Position = UDim2.new(0, 12, 0, 6)
    titleLabel.Size = UDim2.new(0, 180, 0, 25)
    titleLabel.Text = "Safety Settings"
    titleLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
    titleLabel.TextSize = 15
    titleLabel.Font = Enum.Font.SourceSansBold
    titleLabel.TextXAlignment = Enum.TextXAlignment.Left
    titleLabel.ZIndex = 21

    local resetBtn = Instance.new("TextButton", menuFrame)
    resetBtn.Name = "ResetBtn"
    resetBtn.Position = UDim2.new(0.85, 0, 0.05, 0)
    resetBtn.Size = UDim2.new(0, 20, 0, 20)
    resetBtn.BackgroundColor3 = Color3.fromRGB(200, 40, 40)
    resetBtn.Text = "R"
    resetBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    resetBtn.Font = Enum.Font.SourceSansBold
    resetBtn.TextSize = 11
    resetBtn.ZIndex = 22

    Instance.new("UICorner", resetBtn).CornerRadius = UDim.new(0, 4)

    resetBtn.MouseButton1Click:Connect(function()
        showResetConfirmation()
    end)

    local btnConfigs = {
        {
            Key = "High",
            Text = "High Safety (Legit)",
            Color = Color3.fromRGB(40, 180, 80)
        },

        {
            Key = "Medium",
            Text = "Medium Safety (Normal)",
            Color = Color3.fromRGB(230, 140, 30)
        },

        {
            Key = "Low",
            Text = "Low Safety (Rage)",
            Color = Color3.fromRGB(220, 50, 50)
        }
    }

    for idx, cfg in ipairs(btnConfigs) do
        local btn = Instance.new("TextButton", menuFrame)
        btn.BackgroundColor3 = cfg.Color
        btn.Position = UDim2.new(
            0.08,
            0,
            0.18 + (idx - 1) * 0.18,
            0
        )

        btn.Size = UDim2.new(0.84, 0, 0, 30)
        btn.Text = cfg.Text
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Font = Enum.Font.SourceSansBold
        btn.TextSize = 13
        btn.ZIndex = 21

        Instance.new("UICorner", btn).CornerRadius = UDim.new(0, 6)

        btn.MouseButton1Click:Connect(function()
            openPresetEditMenu(cfg.Key)
        end)
    end

    local visualSettingsBtn = Instance.new("TextButton", menuFrame)
    visualSettingsBtn.BackgroundColor3 = Color3.fromRGB(70, 30, 120)
    visualSettingsBtn.Position = UDim2.new(0.08, 0, 0.76, 0)
    visualSettingsBtn.Size = UDim2.new(0.84, 0, 0, 30)
    visualSettingsBtn.Text = "⚙ Aim & Visual Settings"
    visualSettingsBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    visualSettingsBtn.Font = Enum.Font.SourceSansBold
    visualSettingsBtn.TextSize = 12
    visualSettingsBtn.ZIndex = 21

    Instance.new("UICorner", visualSettingsBtn).CornerRadius = UDim.new(0, 6)

    visualSettingsBtn.MouseButton1Click:Connect(function()
        openAimAppearanceMenu()
    end)
end
--========================================================--
-- MAIN BUTTON HOLD / CLICK
--========================================================--

local isHolding = false
local holdTween = nil
local safeZoneRadius = 40

c.InputBegan:Connect(function(m)
    if m.UserInputType == Enum.UserInputType.MouseButton1
        or m.UserInputType == Enum.UserInputType.Touch then

        isHolding = true

        holdProgressBar.Size = UDim2.new(0, 0, 1, 0)

        holdTween = TweenService:Create(
            holdProgressBar,
            TweenInfo.new(1.5, Enum.EasingStyle.Linear),
            {
                Size = UDim2.new(1, 0, 1, 0)
            }
        )

        holdTween:Play()
    end
end)

c.InputEnded:Connect(function(m)
    if m.UserInputType == Enum.UserInputType.MouseButton1
        or m.UserInputType == Enum.UserInputType.Touch then

        local holdTimeElapsed = false

        if holdTween then
            if holdProgressBar.Size.X.Scale >= 0.95 then
                holdTimeElapsed = true
            end

            holdTween:Cancel()
        end

        holdProgressBar.Size = UDim2.new(0, 0, 1, 0)

        local endPos = Vector2.new(
            m.Position.X,
            m.Position.Y
        )

        local dragDistance = (
            endPos - dragStartPos
        ).Magnitude

        if dragDistance > safeZoneRadius then
            isHolding = false
            return
        end

        if holdTimeElapsed then
            showSafetyMenu()
        else
            toggleAim()
        end

        isHolding = false
    end
end)

--========================================================--
-- MAIN LOOP
--========================================================--

local lastUltState = false
local CAMERA_OFFSET_AIM = Vector3.new(0, 4, 0) -- v32 FPS: sem alloc por frame
local ultimoErroAim = -999 -- v39 diag

connect(RunService.RenderStepped,function()
    local okA, errA = pcall(function() -- v39 diag: captura erro do loop com linha
    -- Low Health Safe
    if u
        and addonLowHealthSafe
        and r.Character
        and r.Character:FindFirstChild("Humanoid") then

        local myHum = r.Character.Humanoid

        if (myHum.Health / myHum.MaxHealth) <= 0.2 then
            disableAim()

            sendNotification(
                "🚨 Low Health! Aim Disabled Safely",
                Color3.fromRGB(255, 40, 40)
            )

            return
        end
    end

    if u then
        if r.Character
            and r.Character:FindFirstChild("Humanoid") then

            if r.Character.Humanoid.WalkSpeed ~= y then
                r.Character.Humanoid.WalkSpeed = y
            end

            if r.Character.Humanoid.CameraOffset ~= CAMERA_OFFSET_AIM then r.Character.Humanoid.CameraOffset = CAMERA_OFFSET_AIM end
        end

        local targetModel = v

        if targetModel
            and targetModel:FindFirstChild("HumanoidRootPart")
            and targetModel:FindFirstChild("Humanoid")
            and targetModel.Humanoid.Health > 0 then

            local targetPart =
                targetModel:FindFirstChild("Head")
                or targetModel.HumanoidRootPart

            local targetPos = targetPart.Position

            -- Prediction
            if addonPrediction then
                local targetVel =
                    targetModel.HumanoidRootPart.Velocity

                targetPos = targetPos + (targetVel * predictionStrength)
            end

            -- Realistic Shake
            if addonShake then
                local shakeOffset = Vector3.new(
                    (math.random() - 0.5) * 0.25,
                    (math.random() - 0.5) * 0.25,
                    (math.random() - 0.5) * 0.25
                )

                targetPos = targetPos + shakeOffset
            end

            if smoothness > 0 then
                s.CFrame = s.CFrame:Lerp(
                    CFrame.new(
                        s.CFrame.Position,
                        targetPos
                    ),
                    smoothness
                )
            else
                s.CFrame = CFrame.new(
                    s.CFrame.Position,
                    targetPos
                )
            end

            if espHighlight.Parent ~= targetModel then
                espHighlight.Parent = targetModel
            end

            -- Target Line
            if addonTargetLine
                and r.Character
                and r.Character:FindFirstChild("HumanoidRootPart") then

                local myPos2D, onScreen1 =
                    s:WorldToViewportPoint(
                        r.Character.HumanoidRootPart.Position
                    )

                local targetPos2D, onScreen2 =
                    s:WorldToViewportPoint(
                        targetModel.HumanoidRootPart.Position
                    )

                if onScreen1 and onScreen2 then
                    targetLine.From =
                        Vector2.new(myPos2D.X, myPos2D.Y)

                    targetLine.To =
                        Vector2.new(targetPos2D.X, targetPos2D.Y)

                    targetLine.Visible = true
                else
                    targetLine.Visible = false
                end
            else
                targetLine.Visible = false
            end

            -- Target Stats
            if addonTargetStats then
                statsFrame.Visible = true

                statsName.Text =
                    "Target: " .. targetModel.Name

                local hum = targetModel.Humanoid

                statsHealth.Text =
                    "HP: "
                    .. math.floor(hum.Health)
                    .. "/"
                    .. math.floor(hum.MaxHealth)

                if r.Character
                    and r.Character:FindFirstChild("HumanoidRootPart") then

                    local dist =
                        math.floor(
                            (
                                r.Character.HumanoidRootPart.Position
                                - targetModel.HumanoidRootPart.Position
                            ).Magnitude
                        )

                    statsDist.Text =
                        "Distance: " .. dist .. "m"
                end
            else
                statsFrame.Visible = false
            end

            -- Highlight Modes
            local mode = hlModes[currentHlModeIdx]

            if mode == "Static" then

                espHighlight.FillColor =
                    availableColors[currentHighlightColorIdx].Color

            elseif mode == "Smooth RGB" then

                local hue = (tick() % 3) / 3

                espHighlight.FillColor =
                    Color3.fromHSV(hue, 0.9, 1)

            elseif mode == "Distance" then

                local myChar = r.Character

                if myChar
                    and myChar:FindFirstChild("HumanoidRootPart") then

                    local dist =
                        (
                            myChar.HumanoidRootPart.Position
                            - targetModel.HumanoidRootPart.Position
                        ).Magnitude

                    if dist <= 25 then
                        espHighlight.FillColor =
                            Color3.fromRGB(0, 255, 100)

                    elseif dist <= 60 then
                        espHighlight.FillColor =
                            Color3.fromRGB(255, 220, 0)

                    else
                        espHighlight.FillColor =
                            Color3.fromRGB(255, 40, 40)
                    end
                end

            elseif mode == "Health" then

                local hum = targetModel.Humanoid

                local hpPercent =
                    math.clamp(
                        hum.Health / hum.MaxHealth,
                        0,
                        1
                    )

                espHighlight.FillColor =
                    Color3.fromRGB(
                        255 * (1 - hpPercent),
                        255 * hpPercent,
                        0
                    )
            end

            -- Ult Warning
            if ultWarnEnabled then
                local hasUlt =
                    targetModel:FindFirstChild("Ultimate")
                    or targetModel:FindFirstChild("Awakening")
                    or targetModel:FindFirstChild("UltBar")

                if hasUlt and not lastUltState then
                    lastUltState = true

                    sendNotification(
                        "⚠️ WARNING: Target Used Ult!",
                        Color3.fromRGB(255, 40, 40)
                    )

                elseif not hasUlt then
                    lastUltState = false
                end
            end

        elseif u then

            if os.clock() - (env.PhantomAimUltimaBusca or 0) > 0.2 then
                env.PhantomAimUltimaBusca = os.clock()
                v = z()
            end
            lastUltState = false
            targetLine.Visible = false
            statsFrame.Visible = false

            if not v then
                espHighlight.Parent = nil

                c.Text = "Aim: X"
                c.TextColor3 = Color3.fromRGB(255, 165, 0)

            else
                c.Text = "Aim: 1"
                c.TextColor3 = Color3.fromRGB(65, 255, 65)

                sendNotification(
                    "Switched Target: " .. v.Name,
                    Color3.fromRGB(138, 43, 226)
                )
            end
        end
    end
    end)
    if not okA and os.clock() - ultimoErroAim > 5 then
        ultimoErroAim = os.clock()
        warn("[Aim] erro loop: " .. tostring(errA))
    end
end)
env.YangAimCleanup = function()
    disableAim()
    espHighlight:Destroy()
    targetLine:Remove()
    env.YangAimCleanup = nil
end

env.YangAimConfig = {
	get = function()
		return {
			BindKey = aimBindKeyCode.Name, BindMode = bindMode,
			Prediction = addonPrediction, PredictionStrength = predictionStrength,
			TeamCheck = addonTeamCheck, TargetLine = addonTargetLine, Shake = addonShake,
			LowHealthSafe = addonLowHealthSafe, TargetStats = addonTargetStats,
			Visual = visualEnabled, ShapeIndex = currentShapeIndex, HlModeIndex = currentHlModeIdx,
			AimColorIndex = currentAimColorIdx, HighlightColorIndex = currentHighlightColorIdx,
			AimSize = aimSize, Notifications = notificationsEnabled, UltWarn = ultWarnEnabled,
			Preset = currentPresetName, Speed = y, Smooth = smoothness, InfJump = infJumpEnabled,
			Presets = activePresets
		}
	end,
	set = function(cfg)
		if type(cfg) ~= "table" then return end
		if type(cfg.BindKey) == "string" then
			local kc = Enum.KeyCode[cfg.BindKey]
			if kc then aimBindKeyCode = kc; aimBindType = Enum.UserInputType.Keyboard end
		end
		if cfg.BindMode == "Hold" or cfg.BindMode == "Toggle" then bindMode = cfg.BindMode end
		aimBindName = aimBindKeyCode.Name
		if type(cfg.Prediction) == "boolean" then addonPrediction = cfg.Prediction end
		if type(cfg.PredictionStrength) == "number" then predictionStrength = math.clamp(cfg.PredictionStrength, 0, 0.5) end
		if type(cfg.TeamCheck) == "boolean" then addonTeamCheck = cfg.TeamCheck end
		if type(cfg.TargetLine) == "boolean" then addonTargetLine = cfg.TargetLine; if not addonTargetLine then targetLine.Visible = false end end
		if type(cfg.Shake) == "boolean" then addonShake = cfg.Shake end
		if type(cfg.LowHealthSafe) == "boolean" then addonLowHealthSafe = cfg.LowHealthSafe end
		if type(cfg.TargetStats) == "boolean" then addonTargetStats = cfg.TargetStats end
		if type(cfg.Visual) == "boolean" then visualEnabled = cfg.Visual end
		if type(cfg.ShapeIndex) == "number" then currentShapeIndex = math.clamp(math.floor(cfg.ShapeIndex), 1, #aimShapes) end
		if type(cfg.HlModeIndex) == "number" then currentHlModeIdx = math.clamp(math.floor(cfg.HlModeIndex), 1, #hlModes) end
		if type(cfg.AimColorIndex) == "number" then currentAimColorIdx = math.clamp(math.floor(cfg.AimColorIndex), 1, #availableColors) end
		if type(cfg.HighlightColorIndex) == "number" then currentHighlightColorIdx = math.clamp(math.floor(cfg.HighlightColorIndex), 1, #availableColors) end
		if type(cfg.AimSize) == "number" then aimSize = math.clamp(cfg.AimSize, 20, 300) end
		if type(cfg.Notifications) == "boolean" then notificationsEnabled = cfg.Notifications end
		if type(cfg.UltWarn) == "boolean" then ultWarnEnabled = cfg.UltWarn end
		if type(cfg.Preset) == "string" and activePresets[cfg.Preset] then currentPresetName = cfg.Preset end
		if type(cfg.Speed) == "number" then y = cfg.Speed end
		if type(cfg.Smooth) == "number" then smoothness = cfg.Smooth end
		if type(cfg.InfJump) == "boolean" then infJumpEnabled = cfg.InfJump end
		if type(cfg.Presets) == "table" then
			for k, v in pairs(cfg.Presets) do
				if type(activePresets[k]) == "table" and type(v) == "table" then
					for kk, vv in pairs(v) do activePresets[k][kk] = vv end
				end
			end
		end
		updateBindGui()
		updatePredictionToggle()
		updateAimVisual()
		if not u then c.Text = "Aim: 0"; c.TextColor3 = Color3.fromRGB(255, 65, 65) end
	end
}
label(S.aimPage,"Aim Lock",8,0,302,28,19,white)
local aimSettingsButton=button(S.aimPage,"Aim Lock Settings",8,330,302,34)
connect(aimSettingsButton.Activated,showSafetyMenu)

env.PhantomAimToggle = toggleAim
env.PhantomAimButton = c
env.PhantomAimIsOn = function() return u == true end



end

do
    local mobileOption=button(S.aimPage,"Botão flutuante — OFF",8,372,302,34)
    local mobile=create("TextButton",gui,{
        Name="AimMobileButton",Size=UDim2.fromOffset(82,64),
        Position=UDim2.new(1,-100,0.55,0),BackgroundColor3=Color3.fromRGB(28,23,40),
        BorderSizePixel=0,Text="",AutoButtonColor=false,Visible=false,ZIndex=30
    })
    round(mobile,16)
    local stroke=create("UIStroke",mobile,{Color=purple,Thickness=2})
    local title=create("TextLabel",mobile,{Size=UDim2.new(1,0,0,34),BackgroundTransparency=1,Text="◎ AIM",Font=Enum.Font.GothamBold,TextSize=17,TextColor3=white,ZIndex=31})
    local status=create("TextLabel",mobile,{Position=UDim2.fromOffset(0,34),Size=UDim2.new(1,0,0,23),BackgroundTransparency=1,Font=Enum.Font.GothamBold,TextSize=12,ZIndex=31})
    local function refreshMobile()
        status.Text=env.PhantomAimIsOn() and "ON" or "OFF"
        status.TextColor3=env.PhantomAimIsOn() and green or Color3.fromRGB(255,100,115)
        stroke.Color=env.PhantomAimIsOn() and green or purple
    end
    refreshMobile()
    connect(env.PhantomAimButton:GetPropertyChangedSignal("Text"),refreshMobile)
    local drag,origin,start,moved
    connect(mobileOption.Activated,function()
        mobile.Visible=not mobile.Visible
        mobileOption.Text=mobile.Visible and "Botão flutuante — ON" or "Botão flutuante — OFF"
        mobileOption.BackgroundColor3=mobile.Visible and Color3.fromRGB(48,35,68) or Color3.fromRGB(30,30,40)
        drag=nil
        refreshMobile()
    end)
    connect(mobile.InputBegan,function(input)
        if drag or (input.UserInputType~=Enum.UserInputType.Touch and input.UserInputType~=Enum.UserInputType.MouseButton1) then return end
        drag=input
        origin=Vector2.new(input.Position.X,input.Position.Y)
        start=mobile.AbsolutePosition
        moved=false
    end)
    connect(UIS.InputChanged,function(input)
        if not drag then return end
        if drag.UserInputType==Enum.UserInputType.Touch then
            if input~=drag then return end
        elseif input.UserInputType~=Enum.UserInputType.MouseMovement then return end
        local delta=Vector2.new(input.Position.X,input.Position.Y)-origin
        if delta.Magnitude>=7 then moved=true end
        if not moved then return end
        local camera=workspace.CurrentCamera
        if not camera then return end
        local inset=game:GetService("GuiService"):GetGuiInset()
        local limit=camera.ViewportSize-(gui.IgnoreGuiInset and Vector2.zero or inset)
        local pos=start+delta
        mobile.Position=UDim2.fromOffset(math.clamp(pos.X,0,math.max(0,limit.X-mobile.AbsoluteSize.X)),math.clamp(pos.Y,0,math.max(0,limit.Y-mobile.AbsoluteSize.Y)))
    end)
    connect(UIS.InputEnded,function(input)
        if input~=drag then return end
        drag=nil
        if not moved and mobile.Visible then env.PhantomAimToggle(); refreshMobile() end
    end)
    connect(UIS.WindowFocusReleased,function() drag=nil end)
end

-- PHANTOM | NO SPREAD / NO RECOIL
print("[load] NoSpread") -- v38 diag
do
    if env.PhantomSpreadCleanup then pcall(env.PhantomSpreadCleanup) end
    local features = {
        {Name="No Spread", Enabled=false, Values={}},
        {Name="No Recoil", Enabled=false, Values={}}
    }
    local initialized = false
    local function register(feature,tbl,key)
        feature.Values[#feature.Values+1] = {
            Table=tbl, Key=key, Original=tbl[key]
        }
    end
    local function initialize()
        if initialized then return end
        local rs=game:GetService("ReplicatedStorage")
        local folder=rs:FindFirstChild("Configuration")
        local module=folder and folder:FindFirstChild("Guns")
        assert(module,"Configuration.Guns indisponivel")
        local config=require(module)
        for _,feature in ipairs(features) do table.clear(feature.Values) end
        for _,gun in pairs(config.GUNS) do
            if gun.Spread then
                for _,key in ipairs({"Base","Move","Air","Shot","Max","Recover"}) do
                    register(features[1],gun.Spread,key)
                end
            end
            if gun.Shake then register(features[2],gun.Shake,"Magnitude") end
        end
        if config.GUNS.Shotgun then
            register(features[1],config.GUNS.Shotgun,"Pattern")
        end
        initialized=true
    end
    local function apply(feature,state)
        for _,entry in ipairs(feature.Values) do
            setreadonly(entry.Table,false)
            local ok,err=pcall(function()
                entry.Table[entry.Key]=state and 0 or entry.Original
            end)
            setreadonly(entry.Table,true)
            if not ok then error(err) end
        end
    end
    for i,feature in ipairs(features) do
        local row=create("Frame",S.aimPage,{
            Position=UDim2.fromOffset(8,414+(i-1)*40),
            Size=UDim2.fromOffset(302,34),
            BackgroundColor3=Color3.fromRGB(28,28,37),
            BorderSizePixel=0
        })
        round(row,7)
        label(row,feature.Name,10,0,230,34,12,white)
        local btn=button(row,"",248,6,44,22)
        round(btn,11)
        local knob=create("Frame",btn,{
            Size=UDim2.fromOffset(16,16),
            BackgroundColor3=white,
            BorderSizePixel=0
        })
        round(knob,8)
        local function refresh()
            btn.BackgroundColor3=feature.Enabled and purple or Color3.fromRGB(55,55,65)
            knob.Position=UDim2.fromOffset(feature.Enabled and 25 or 3,3)
        end
        refresh()
        connect(btn.Activated,function()
            local state=not feature.Enabled
            local ok,err=pcall(function()
                initialize()
                apply(feature,state)
            end)
            if ok then
                feature.Enabled=state
                if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  "..feature.Name..(state and ": ON" or ": OFF"), green) end
            else
                if initialized then pcall(apply,feature,false) end
                feature.Enabled=false
                if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  Erro: "..feature.Name, Color3.fromRGB(255,80,80)) end
                warn("[PHANTOM]",err)
            end
            refresh()
        end)
    end
    env.YangSpreadConfig = {
        get = function() return { NoSpread = features[1].Enabled, NoRecoil = features[2].Enabled } end,
        set = function(cfg)
            if type(cfg) == "table" then
                local ok1 = pcall(apply, features[1], cfg.NoSpread == true)
                if ok1 then features[1].Enabled = cfg.NoSpread == true end
                local ok2 = pcall(apply, features[2], cfg.NoRecoil == true)
                if ok2 then features[2].Enabled = cfg.NoRecoil == true end
            end
        end
    }
    env.PhantomSpreadCleanup=function()
        if initialized then
            for _,feature in ipairs(features) do
                local ok,err=pcall(apply,feature,false)
                if not ok then warn("[PHANTOM] Restauracao:",err) end
                feature.Enabled=false
            end
        end
        env.PhantomSpreadCleanup=nil
    end
end
-- ============================================================
-- ADMIN DETECTION ESP (Mush Studio - Group Role ESP)
print("[load] Admin") -- v38 diag
-- Grupo: 34157675
-- Adicionar no FINAL do Phantom Hub (depois do ultimo "end").
-- Requer apenas insercoes no hub (nada e alterado/removido):
-- S.adminPage/S.adminTab apos o S.settingsTab, 2 linhas dentro de
-- selectTab e 1 connect apos o do aimTab.
-- ============================================================
do
    if env.YangAdminCleanup then pcall(env.YangAdminCleanup) end

    local GROUP_ID = 34157675

    local Settings = {
        ESPEnabled = false,
        MaxDistance = 1000,

        -- Chams
        ChamsFillTransparency = 0.75,
        ChamsOutlineTransparency = 0,

        NameTextSize = 13,
        RoleTextSize = 12,

        GUIKey = Enum.KeyCode.RightShift,

        Notifications = true,
        NotificationDuration = 5,

        UpdateInterval = 0.15,
    }

    -- =========================================================
    -- ROLE COLORS
    -- =========================================================

    local RoleColors = {
        ["Tester"] = Color3.fromRGB(235, 235, 235),
        ["Influencer"] = Color3.fromRGB(247, 173, 207),
        ["Social Mod"] = Color3.fromRGB(100, 143, 227),
        ["Marketing"] = Color3.fromRGB(219, 166, 31),
        ["Celebrity"] = Color3.fromRGB(182, 130, 247),
        ["Helper"] = Color3.fromRGB(57, 197, 130),
        ["Supervisor"] = Color3.fromRGB(130, 46, 231),
        ["Manager"] = Color3.fromRGB(192, 10, 232),
        ["Contributor"] = Color3.fromRGB(220, 100, 35),
        ["Developer"] = Color3.fromRGB(0, 53, 245),
        ["Backup"] = Color3.fromRGB(235, 235, 235),
        ["Owner"] = Color3.fromRGB(255, 35, 30),
    }

    local AllowedRoles = {
        ["Tester"] = true,
        ["Influencer"] = true,
        ["Social Mod"] = true,
        ["Marketing"] = true,
        ["Celebrity"] = true,
        ["Helper"] = true,
        ["Supervisor"] = true,
        ["Manager"] = true,
        ["Contributor"] = true,
        ["Developer"] = true,
        ["Backup"] = true,
        ["Owner"] = true,
    }

    local ESPObjects = {}
    local RoleCache = {}
    local NotifiedPlayers = {}
    local adminConnections = {}
    local adminRunning = true

    local function adminConnect(signal, callback)
        local connection = signal:Connect(callback)
        adminConnections[#adminConnections + 1] = connection
        return connection
    end

    -- =========================================================
    -- NOTIFICATIONS (dentro da ScreenGui do Phantom Hub)
    -- =========================================================

    local NotificationContainer = create("Frame", gui, {
        Name = "AdminESPNotifications",
        Size = UDim2.fromOffset(330, 500),
        Position = UDim2.new(1, -350, 0, 20),
        BackgroundTransparency = 1,
    })
    local NotificationLayout = create("UIListLayout", NotificationContainer, {
        SortOrder = Enum.SortOrder.LayoutOrder,
        Padding = UDim.new(0, 8),
        HorizontalAlignment = Enum.HorizontalAlignment.Right,
        VerticalAlignment = Enum.VerticalAlignment.Top,
    })

    -- =========================================================
    -- INTERFACE DA ABA (apenas a opcao do ESP)
    -- =========================================================

    label(S.adminPage, "Admin Detection Esp", 8, 0, 302, 25, 19, white)
    label(S.adminPage, "Mush Studio • Grupo 34157675", 8, 27, 302, 20, 11, purple)

    local adminToggleBtn = button(S.adminPage, "Esp Admin — OFF", 8, 56, 302, 38)
    adminToggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 36)

    local adminStatusLabel = label(S.adminPage, "Procurando staff...", 8, 104, 302, 22, 12, muted)
    local adminInfoLabel = label(S.adminPage, "Chams + nome + cargo com a cor de cada função. Member e Guest ficam de fora.", 8, 132, 302, 40, 11, muted)
    adminInfoLabel.TextWrapped = true

    -- =========================================================
    -- ROLE
    -- =========================================================

    local function GetPlayerRole(plr)
        if RoleCache[plr] ~= nil then
            return RoleCache[plr]
        end

        local success, roleName = pcall(function()
            return plr:GetRoleInGroupAsync(GROUP_ID)
        end)

        if not success or not roleName then
            return nil
        end

        RoleCache[plr] = roleName
        return roleName
    end

    local function IsAllowedRole(roleName)
        if not roleName then
            return false
        end
        if roleName == "Member" or roleName == "Guest" then
            return false
        end
        return AllowedRoles[roleName] == true
    end

    -- =========================================================
    -- ESP STATE
    -- =========================================================

    local function ApplyESPState(data)
        if not data then
            return
        end

        local enabled = Settings.ESPEnabled
            and data.Allowed
            and data.VisibleByDistance

        if data.Highlight then
            data.Highlight.Enabled = enabled
        end
        if data.Billboard then
            data.Billboard.Enabled = enabled
        end
    end

    local function refreshAllESPState()
        for _, data in pairs(ESPObjects) do
            ApplyESPState(data)
        end
    end

    -- =========================================================
    -- NOTIFICATION
    -- =========================================================

    local function CreateNotification(plr, roleName)
        if not Settings.Notifications or not Settings.ESPEnabled then
            return
        end

        local roleColor = RoleColors[roleName] or Color3.fromRGB(235, 235, 235)

        local Notification = Instance.new("Frame")
        Notification.Name = "RoleNotification"
        Notification.Size = UDim2.fromOffset(310, 78)
        Notification.BackgroundColor3 = Color3.fromRGB(22, 22, 27)
        Notification.BackgroundTransparency = 1
        Notification.BorderSizePixel = 0
        Notification.ClipsDescendants = true
        Notification.LayoutOrder = math.floor(os.clock() * 1000)
        Notification.Parent = NotificationContainer

        local Corner = Instance.new("UICorner")
        Corner.CornerRadius = UDim.new(0, 9)
        Corner.Parent = Notification

        local Stroke = Instance.new("UIStroke")
        Stroke.Color = roleColor
        Stroke.Thickness = 1
        Stroke.Transparency = 1
        Stroke.Parent = Notification

        local ColorBar = Instance.new("Frame")
        ColorBar.Size = UDim2.fromOffset(3, 78)
        ColorBar.BackgroundColor3 = roleColor
        ColorBar.BackgroundTransparency = 1
        ColorBar.BorderSizePixel = 0
        ColorBar.Parent = Notification

        local Avatar = Instance.new("ImageLabel")
        Avatar.Size = UDim2.fromOffset(58, 58)
        Avatar.Position = UDim2.fromOffset(10, 10)
        Avatar.BackgroundColor3 = Color3.fromRGB(35, 35, 42)
        Avatar.BackgroundTransparency = 1
        Avatar.BorderSizePixel = 0
        Avatar.ImageTransparency = 1
        Avatar.Parent = Notification

        local AvatarCorner = Instance.new("UICorner")
        AvatarCorner.CornerRadius = UDim.new(0, 8)
        AvatarCorner.Parent = Avatar

        task.spawn(function()
            local success, image = pcall(function()
                return Players:GetUserThumbnailAsync(
                    plr.UserId,
                    Enum.ThumbnailType.AvatarBust,
                    Enum.ThumbnailSize.Size150x150
                )
            end)
            if success and image and Avatar.Parent then
                Avatar.Image = image
            end
        end)

        local NameLabel = Instance.new("TextLabel")
        NameLabel.Size = UDim2.new(1, -85, 0, 28)
        NameLabel.Position = UDim2.fromOffset(78, 8)
        NameLabel.BackgroundTransparency = 1
        NameLabel.Text = plr.DisplayName
        NameLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
        NameLabel.TextSize = 15
        NameLabel.Font = Enum.Font.GothamBold
        NameLabel.TextXAlignment = Enum.TextXAlignment.Left
        NameLabel.TextTransparency = 1
        NameLabel.TextTruncate = Enum.TextTruncate.AtEnd
        NameLabel.Parent = Notification

        local UsernameLabel = Instance.new("TextLabel")
        UsernameLabel.Size = UDim2.new(1, -85, 0, 17)
        UsernameLabel.Position = UDim2.fromOffset(78, 32)
        UsernameLabel.BackgroundTransparency = 1
        UsernameLabel.Text = "@" .. plr.Name
        UsernameLabel.TextColor3 = Color3.fromRGB(140, 140, 150)
        UsernameLabel.TextSize = 10
        UsernameLabel.Font = Enum.Font.Gotham
        UsernameLabel.TextXAlignment = Enum.TextXAlignment.Left
        UsernameLabel.TextTransparency = 1
        UsernameLabel.TextTruncate = Enum.TextTruncate.AtEnd
        UsernameLabel.Parent = Notification

        local RoleLabel = Instance.new("TextLabel")
        RoleLabel.Size = UDim2.new(1, -85, 0, 20)
        RoleLabel.Position = UDim2.fromOffset(78, 51)
        RoleLabel.BackgroundTransparency = 1
        RoleLabel.Text = roleName
        RoleLabel.TextColor3 = roleColor
        RoleLabel.TextSize = 11
        RoleLabel.Font = Enum.Font.GothamBold
        RoleLabel.TextXAlignment = Enum.TextXAlignment.Left
        RoleLabel.TextTransparency = 1
        RoleLabel.Parent = Notification

        local FadeIn = TweenInfo.new(0.25, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
        TweenService:Create(Notification, FadeIn, {BackgroundTransparency = 0}):Play()
        TweenService:Create(Stroke, FadeIn, {Transparency = 0.15}):Play()
        TweenService:Create(ColorBar, FadeIn, {BackgroundTransparency = 0}):Play()
        TweenService:Create(Avatar, FadeIn, {ImageTransparency = 0}):Play()
        TweenService:Create(NameLabel, FadeIn, {TextTransparency = 0}):Play()
        TweenService:Create(UsernameLabel, FadeIn, {TextTransparency = 0}):Play()
        TweenService:Create(RoleLabel, FadeIn, {TextTransparency = 0}):Play()

        task.delay(Settings.NotificationDuration, function()
            if not Notification or not Notification.Parent then
                return
            end
            local FadeOut = TweenInfo.new(0.3, Enum.EasingStyle.Quart, Enum.EasingDirection.In)
            TweenService:Create(Notification, FadeOut, {BackgroundTransparency = 1}):Play()
            TweenService:Create(Stroke, FadeOut, {Transparency = 1}):Play()
            TweenService:Create(ColorBar, FadeOut, {BackgroundTransparency = 1}):Play()
            TweenService:Create(Avatar, FadeOut, {ImageTransparency = 1}):Play()
            TweenService:Create(NameLabel, FadeOut, {TextTransparency = 1}):Play()
            TweenService:Create(UsernameLabel, FadeOut, {TextTransparency = 1}):Play()
            TweenService:Create(RoleLabel, FadeOut, {TextTransparency = 1}):Play()
            task.wait(0.35)
            if Notification then
                Notification:Destroy()
            end
        end)
    end

    label(S.adminPage, "Staff no servidor:", 8, 174, 302, 18, 11, muted)
    create("ScrollingFrame", S.adminPage, {
        Name = "StaffList",
        Position = UDim2.fromOffset(8, 194),
        Size = UDim2.fromOffset(302, 52),
        BackgroundColor3 = Color3.fromRGB(22, 22, 30),
        BorderSizePixel = 0,
        ScrollBarThickness = 4,
        CanvasSize = UDim2.fromOffset(0, 0),
        AutomaticCanvasSize = Enum.AutomaticSize.Y
    })
    do
        local sl = S.adminPage:FindFirstChild("StaffList")
        if sl then
            round(sl, 7)
            create("UIListLayout", sl, {SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 2)})
            create("UIPadding", sl, {PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 6), PaddingBottom = UDim.new(0, 4)})
        end
    end

    local function atualizarListaStaff()
        local lista = S.adminPage:FindFirstChild("StaffList")
        if not lista then return end
        for _, filho in ipairs(lista:GetChildren()) do
            if filho:IsA("GuiObject") then filho:Destroy() end
        end
        local nomes = {}
        for plr, data in pairs(ESPObjects) do
            if data.Allowed then
                table.insert(nomes, { plr = plr, cargo = data.RoleName or "?" })
            end
        end
        table.sort(nomes, function(a, b) return a.plr.Name < b.plr.Name end)
        if #nomes == 0 then
            local vazio = label(lista, "Nenhum staff detectado", 4, 0, 290, 24, 11, muted)
            vazio.LayoutOrder = 1
            return
        end
        local ordem = 1
        for _, item in ipairs(nomes) do
            local lblStaff = label(lista, "◆ " .. item.plr.Name .. " — " .. item.cargo, 4, 0, 290, 24, 12, RoleColors[item.cargo] or white)
            lblStaff.LayoutOrder = ordem
            ordem = ordem + 1
        end
    end

    local function updateAdminStatus()
        local count = 0
        for _, data in pairs(ESPObjects) do
            if data.Allowed then
                count = count + 1
            end
        end
        if count == 0 then
            if Settings.ESPEnabled then
                adminStatusLabel.Text = "Nenhum staff no servidor"
                adminStatusLabel.TextColor3 = green
            else
                adminStatusLabel.Text = "ESP desativado"
                adminStatusLabel.TextColor3 = muted
            end
        else
            adminStatusLabel.Text = "! " .. count .. " staff no servidor!"
            adminStatusLabel.TextColor3 = red
        end
        atualizarListaStaff()
    end

    -- =========================================================
    -- ENABLE / DISABLE
    -- =========================================================

    local function UpdateButton()
        if Settings.ESPEnabled then
            adminToggleBtn.Text = "Esp Admin — ON"
            adminToggleBtn.BackgroundColor3 = Color3.fromRGB(38, 45, 41)
        else
            adminToggleBtn.Text = "Esp Admin — OFF"
            adminToggleBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 36)
        end
    end

    local function SetESPEnabled(enabled)
        Settings.ESPEnabled = enabled
        UpdateButton()
        refreshAllESPState()
        if enabled then
            for plr, data in pairs(ESPObjects) do
                if data.Allowed and data.RoleName and not NotifiedPlayers[plr] then
                    NotifiedPlayers[plr] = true
                    local roleName = data.RoleName
                    task.spawn(function()
                        CreateNotification(plr, roleName)
                    end)
                end
            end
        end
        updateAdminStatus()
    end

    -- =========================================================
    -- CHARACTER SETUP
    -- =========================================================

    local function SetupCharacter(plr, character)
        local data = ESPObjects[plr]
        if not data then
            return
        end

        if data.Highlight then
            data.Highlight:Destroy()
            data.Highlight = nil
        end
        if data.Billboard then
            data.Billboard:Destroy()
            data.Billboard = nil
        end

        data.Character = character
        data.Allowed = false
        data.VisibleByDistance = false

        local root = character:FindFirstChild("HumanoidRootPart")
            or character:WaitForChild("HumanoidRootPart", 5)
        local head = character:FindFirstChild("Head")
            or character:WaitForChild("Head", 5)

        if not ESPObjects[plr] then
            return
        end
        if not root or not head then
            return
        end

        local roleName = GetPlayerRole(plr)

        if not IsAllowedRole(roleName) then
            updateAdminStatus()
            return
        end

        data.Allowed = true
        data.RoleName = roleName
        data.Root = root
        data.Head = head

        if not NotifiedPlayers[plr] then
            NotifiedPlayers[plr] = true
            task.spawn(function()
                CreateNotification(plr, roleName)
            end)
        end

        local roleColor = RoleColors[roleName] or Color3.fromRGB(235, 235, 235)

        local Highlight = Instance.new("Highlight")
        Highlight.Name = "RoleESP_Chams"
        Highlight.Adornee = character
        Highlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        Highlight.FillColor = roleColor
        Highlight.OutlineColor = roleColor
        Highlight.FillTransparency = Settings.ChamsFillTransparency
        Highlight.OutlineTransparency = Settings.ChamsOutlineTransparency
        Highlight.Enabled = false
        Highlight.Parent = character
        data.Highlight = Highlight

        local Billboard = Instance.new("BillboardGui")
        Billboard.Name = "RoleESP_Info"
        Billboard.Adornee = head
        Billboard.Size = UDim2.fromOffset(300, 55)
        Billboard.StudsOffset = Vector3.new(0, 3.25, 0)
        Billboard.AlwaysOnTop = true
        Billboard.MaxDistance = Settings.MaxDistance
        Billboard.Enabled = false
        Billboard.Parent = head
        data.Billboard = Billboard

        local NameLabel = Instance.new("TextLabel")
        NameLabel.Name = "DisplayName"
        NameLabel.Size = UDim2.new(1, 0, 0, 27)
        NameLabel.Position = UDim2.fromOffset(0, 0)
        NameLabel.BackgroundTransparency = 1
        NameLabel.Text = plr.DisplayName
        NameLabel.TextColor3 = Color3.fromRGB(245, 245, 245)
        NameLabel.TextStrokeTransparency = 0.25
        NameLabel.TextSize = Settings.NameTextSize
        NameLabel.Font = Enum.Font.GothamBold
        NameLabel.TextXAlignment = Enum.TextXAlignment.Center
        NameLabel.Parent = Billboard
        data.NameLabel = NameLabel

        local RoleLabel = Instance.new("TextLabel")
        RoleLabel.Name = "Role"
        RoleLabel.Size = UDim2.new(1, 0, 0, 25)
        RoleLabel.Position = UDim2.fromOffset(0, 27)
        RoleLabel.BackgroundTransparency = 1
        RoleLabel.Text = roleName
        RoleLabel.TextColor3 = roleColor
        RoleLabel.TextStrokeTransparency = 0.25
        RoleLabel.TextSize = Settings.RoleTextSize
        RoleLabel.Font = Enum.Font.GothamBold
        RoleLabel.TextXAlignment = Enum.TextXAlignment.Center
        RoleLabel.Parent = Billboard
        data.RoleLabel = RoleLabel

        ApplyESPState(data)
        updateAdminStatus()
    end

    -- =========================================================
    -- CREATE / REMOVE ESP
    -- =========================================================

    local function CreateESP(plr)
        if plr == player then
            return
        end
        if ESPObjects[plr] then
            return
        end

        local data = {
            Character = nil,
            Root = nil,
            Head = nil,
            Highlight = nil,
            Billboard = nil,
            NameLabel = nil,
            RoleLabel = nil,
            CharacterConnection = nil,
            Allowed = false,
            VisibleByDistance = false,
            RoleName = nil,
        }
        ESPObjects[plr] = data

        if plr.Character then
            task.spawn(function()
                SetupCharacter(plr, plr.Character)
            end)
        end

        data.CharacterConnection = plr.CharacterAdded:Connect(function(character)
            task.wait(0.15)
            if ESPObjects[plr] then
                SetupCharacter(plr, character)
            end
        end)
    end

    local function RemoveESP(plr)
        local data = ESPObjects[plr]
        if not data then
            return
        end
        if data.Highlight then
            data.Highlight:Destroy()
        end
        if data.Billboard then
            data.Billboard:Destroy()
        end
        if data.CharacterConnection then
            data.CharacterConnection:Disconnect()
        end
        ESPObjects[plr] = nil
        RoleCache[plr] = nil
        NotifiedPlayers[plr] = nil
        updateAdminStatus()
    end

    adminConnect(adminToggleBtn.Activated, function()
        SetESPEnabled(not Settings.ESPEnabled)
    end)
    UpdateButton()

    -- =========================================================
    -- PLAYERS
    -- =========================================================

    for _, plr in ipairs(Players:GetPlayers()) do
        CreateESP(plr)
    end

    adminConnect(Players.PlayerAdded, function(plr)
        CreateESP(plr)
    end)

    adminConnect(Players.PlayerRemoving, function(plr)
        RemoveESP(plr)
    end)

    updateAdminStatus()

    -- =========================================================
    -- UPDATE LOOP
    -- =========================================================

    task.spawn(function()
        while adminRunning do
            if Settings.ESPEnabled then
            local camera = workspace.CurrentCamera
            if camera then
                local cameraPosition = camera.CFrame.Position
                local maxDistanceSquared = Settings.MaxDistance * Settings.MaxDistance
                for _, data in pairs(ESPObjects) do
                    if data.Allowed and data.Character and data.Character.Parent and data.Root and data.Root.Parent then
                        local difference = cameraPosition - data.Root.Position
                        data.VisibleByDistance = difference:Dot(difference) <= maxDistanceSquared
                    else
                        data.VisibleByDistance = false
                    end
                    ApplyESPState(data)
                end
            end
            end
            task.wait(Settings.UpdateInterval)
        end
    end)

    -- =========================================================
    -- LIMPEZA (quando o hub e destruido, sem mexer no cleanup dele)
    -- =========================================================

    local function cleanupAdminESP()
        adminRunning = false
        Settings.ESPEnabled = false
        for _, connection in ipairs(adminConnections) do
            pcall(function() connection:Disconnect() end)
        end
        table.clear(adminConnections)
        local currentPlayers = {}
        for plr in pairs(ESPObjects) do
            currentPlayers[#currentPlayers + 1] = plr
        end
        for _, plr in ipairs(currentPlayers) do
            RemoveESP(plr)
        end
        table.clear(ESPObjects)
        table.clear(RoleCache)
        table.clear(NotifiedPlayers)
        if NotificationContainer then
            NotificationContainer:Destroy()
        end
        env.YangAdminESP = nil
        env.YangAdminCleanup = nil
    end
    env.YangAdminCleanup = cleanupAdminESP
    env.YangAdminESP = {
        IsAdmin = function(plr)
            local data = ESPObjects[plr]
            return data ~= nil and data.Allowed == true
        end,
        GetRole = function(plr)
            return RoleCache[plr]
        end,
        SetEnabled = SetESPEnabled,
    }
    env.YangAdminConfig = {
        get = function()
            local out = {}
            for k, v in pairs(Settings) do
                if k ~= "GUIKey" then out[k] = v end
            end
            return out
        end,
        set = function(cfg)
            if type(cfg) == "table" then
                for k, v in pairs(cfg) do Settings[k] = v end
                UpdateButton()
                refreshAllESPState()
                updateAdminStatus()
            end
        end
    }
    adminConnect(gui.Destroying, cleanupAdminESP)

    print("[PHANTOM] Admin Detection ESP carregado! (Mush Studio Grupo 34157675)")
end

-- AUTO PINCEL - TOOL (aba nova, acima do Aim Lock) - v27 busca rapida de local valido
print("[load] Pincel") -- v38 diag
;(function()
local pincelPage = frame:FindFirstChild("AutoPincelPage")
if env.YangPincelCleanup then pcall(env.YangPincelCleanup) end
    if env.PhantomPoolCleanup then pcall(env.PhantomPoolCleanup) end
-- Auto Brush v26 (Executor) - bind configuravel (padrao V) + Hold/Toggle
-- Auto-detect: aprende a menor distancia que o servidor aceita
-- (sucesso abaixa o teto, falha levanta o piso) e pinta no limite.
-- Seu boneco nao mexe: fica onde voce deixou.
--  - circulo roxo = range de deteccao ao redor de voce
--  - circulo verde = ponto previsto de pouso do alvo
--  - previsao recalculada TODO frame: se mudar de direcao no ar,
--    o marcador acompanha e o buraco vai para onde ele vai cair
--  - pinta sozinho quando o alvo pula dentro do range, sem clique
--  - so pinta se o ponto estiver perto de voce (alcance do pincel)

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer

local DefnetFunction = nil
do
	local rsMod = game:GetService("ReplicatedStorage"):WaitForChild("Modules", 10)
	local defnetMod = rsMod and rsMod:WaitForChild("Defnet", 10)
	DefnetFunction = defnetMod and defnetMod:WaitForChild("DefnetFunction", 10)
	if not DefnetFunction then
		DefnetFunction = game:GetService("ReplicatedStorage"):FindFirstChild("DefnetFunction", true)
	end
end

local autoLigado = false
local pincelEscondido = false
local friendDetectLigado = false -- comeca DESLIGADO, liga no botao
local mostrarRange = true
local mostrarMarker = true
local predicaoLigada = true
local rangeValue = 25
local heightValue = 4 -- v28 (Testes): fixo em 4 sem slider (altura aprovada)
local ALCANCE_MAX = 22 -- maximo voce->ponto que a ferramenta alcanca (testado por voce)
local DIST_MIN_VOCE = 6 -- v14 (Testes): distancia minima do ponto ate voce (pintor)
local HOLE_RADIUS = 3 -- raio do buraco em studs (diametro 6) - ajusta aqui se o buraco for maior

-- AUTO-DETECT do limite (distancia XZ ponto->alvo que o servidor aceita)
local limiteMin = 0 -- maior distancia que FALHOU (limite fica acima)
local limiteMax = 999 -- menor distancia que PASSOU
local predictExtra = 0 -- studs extras apos recusa na distancia padrao (+0.1 por falha, teto +6; acertou/trocou de alvo, volta a 0)
local predictRetryDist = 0 -- distancia XZ da ultima tentativa recusada; proxima forcada parte dai
local predictStep = 1.5 -- v13 (Testes): escalonada crescente apos recusa (1,5; 2,0; 2,5... de 0,5 em 0,5; extra teto 12)
local predictFirstFailDist = 0 -- v13: primeira distancia recusada da sequencia (p/ log do limite)
local function distanciaParaTentar()
	-- auto-detect v11 (Testes): o limite se descobre so com ACERTOS.
	-- Sem recusa de distancia, sonda 0,5 abaixo do menor acerto (piso 6);
	-- a primeira recusa de verdade marca o limite e a sondagem para:
	-- dali em diante pinta no menor acerto conhecido, sem aviso.
	-- Falha de espaco/cooldown nao entra aqui (ver pintarPosicao).
	if limiteMax < 999 then
		if limiteMin > 0 then
			return limiteMax
		end
		return math.max(6, limiteMax - 0.5)
	end
	return 10 -- sem nenhum acerto ainda: padrao seguro 10, nao em 6
end

-- Predict manual (slider): distancia na frente do alvo, 4 a 30 studs
local predictManualMode = true
local predictManual = 10
local function distanciaEscolhida()
	if predictManualMode then return predictManual end
	return distanciaParaTentar()
end

-- Nunca usa distancia abaixo da maior que ja falhou: se o slider estiver
-- em 10 mas 10 ja foi recusado, sobe para limiteMin+1 (ou o meio entre
-- a maior falha e o menor acerto) ate o servidor aceitar.
local function distanciaEfetiva()
	local base = distanciaEscolhida()
	-- auto-detect v11 (Testes): no automatico quem garante o piso e o menor acerto;
	-- no manual, nunca abaixo do menor acerto conhecido apos recusa registrada.
	if predictManualMode and limiteMin > 0 and limiteMax < 999 then
		base = math.max(base, limiteMax)
	end
	return math.clamp(base + predictExtra, 4, 30) -- recalcula um pouco mais a frente se a padrao foi recusada
end

local cooldowns = { 0.5, 1, 1.5, 2, 3 }
local cooldownIdx = 1 -- 0.5s (padrao rapido; botao Cooldown alterna)

local ultimoPaint = -999
local ultimoPaintPos = nil
local jaPintou = false
local jaPintouVoo = false
local ultimoFitCheck = -999
local fitCache = true
local fitTroca = 0 -- v10: histerese p/ marcador nao piscar
local markerPlaced = false
local ultimoErroPincel = -999 -- v15 diag: throttle do log de erro -- v10: snap so na primeira vez, depois so lerp
local ultimoFitPos = nil
local ultimoBuscaTempo = -999
local ultimoScanTempo = -999 -- v31 (Testes): scan de alvos a cada 0,1s (FPS)
local alvoCachePincel = nil -- v31: alvo reusado entre scans
local ultimoCentroAnel = nil -- v31: anel so reposiciona se o centro moveu
local ultimoRangeAnel = 0
local ultimaPosAnelMarcador = nil -- v31: anel do marcador idem
local ultimoGpTempo = -999 -- v32 (Testes): cache do chao do anel do range (FPS)
local ultimoGpCell = nil
local ultimoGpY = 0
local ultimoVisivelAnel = nil -- v32: so repinta anel quando a visibilidade muda
local ultimaCorMarcador = nil -- v32: so repinta marcador quando o estado muda
local ultimoAlvoNome = ""
local tempoArInicio = nil
local VELOCIDADE_MIN_BURACO = 3 -- v35 (Testes): lento tambem funciona (so acima de 3 sustentado; ponto ideal gateia a aplicacao)
local tempoAndandoInicio = nil -- v12: exige andar continuo por 0,15s
local tempoAndandoAlvo = nil

local function str(v)
	if type(v) ~= "table" then return tostring(v) end
	local partes = {}
	for k, val in pairs(v) do
		table.insert(partes, tostring(k) .. "=" .. tostring(val))
	end
	return "{" .. table.concat(partes, ", ") .. "}"
end

local function getRoot(char)
	return char and char:FindFirstChild("HumanoidRootPart")
end

local queryPartPincel = nil
local function getGroundAt(excluirChar, origem)
	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	local filtro = {}
	if excluirChar then table.insert(filtro, excluirChar) end
	local meuChar = player.Character
	if meuChar and meuChar ~= excluirChar then table.insert(filtro, meuChar) end
	params.FilterDescendantsInstances = filtro
	local origemBusca = origem
	local hit = nil
	for _ = 1, 6 do
		hit = workspace:Raycast(origemBusca, Vector3.new(0, -100, 0), params)
		if not hit then break end
		if hit.Instance == workspace.Terrain or (hit.Instance:IsA("BasePart") and hit.Instance.CanCollide) then
			return hit.Position, hit.Normal, hit.Instance
		end
		origemBusca = hit.Position - Vector3.new(0, 0.1, 0)
	end
	-- Fallback p/ estruturas CanQuery=false (raycast nao enxerga): overlap query nas colidiveis
	local okOverlap, partes = pcall(function()
		if not queryPartPincel then
			queryPartPincel = Instance.new("Part")
			queryPartPincel.Name = "PincelQueryPart"
			queryPartPincel.Size = Vector3.new(1, 100, 1)
			queryPartPincel.Anchored = true
			queryPartPincel.CanCollide = false
			queryPartPincel.CanQuery = false
			queryPartPincel.CanTouch = false
			queryPartPincel.CastShadow = false
			queryPartPincel.Transparency = 1
			queryPartPincel.Parent = workspace
		end
		queryPartPincel.CFrame = CFrame.new(origem.X, origem.Y - 50, origem.Z)
		local op = OverlapParams.new()
		op.FilterType = Enum.RaycastFilterType.Exclude
		op.FilterDescendantsInstances = filtro
		op.RespectCanCollide = true
		op.MaxParts = 64
		return workspace:GetPartsInPart(queryPartPincel, op)
	end)
	if okOverlap and partes then
		local melhorY, melhorNormal, melhorInst = nil, nil, nil
		for _, part in ipairs(partes) do
			if part ~= queryPartPincel and part ~= workspace.Terrain then
				local up = part.CFrame.UpVector
				if math.abs(up.Y) > 0.55 then
					local topo = part.Position.Y + part.Size.Y / 2
					if topo <= origem.Y + 0.1 and (not melhorY or topo > melhorY) then
						local n = up
						if n.Y < 0 then n = -n end
						melhorY, melhorNormal, melhorInst = topo, n, part
					end
				end
			end
		end
		if melhorY then
			return Vector3.new(origem.X, melhorY, origem.Z), melhorNormal, melhorInst
		end
	end
	return origem - Vector3.new(0, 3, 0), Vector3.new(0, 1, 0), nil
end

local function podeColocarBuraco(pos, normal, inst, yRef, modo)
	if not pos or not normal then return false, "sem chao" end
	if normal.Y < 0.55 then return false, "superficie inclinada" end
	if inst and inst ~= workspace.Terrain then
		if inst:IsA("BasePart") then
			if not inst.CanCollide then return false, "estrutura sem colisao" end
			if inst.Transparency > 0.9 then return false, "estrutura invisivel" end
			if inst.Material == Enum.Material.Water then return false, "agua" end
		else
			return false, "superficie invalida"
		end
	end
	if yRef then
		local dy = pos.Y - yRef
		local maxAlta = (modo == "pulo") and 9 or 2.5
		local maxBaixa = (modo == "pulo") and -30 or -8
		if dy > maxAlta then return false, "estrutura alta" end
		if dy < maxBaixa then return false, "chao muito abaixo" end
	end
	return true, "ok"
end

-- O buraco inteiro cabe no local? Amostra as bordas do circulo do buraco:
-- se alguma borda cair em parede, buraco/cliff, inclinada ou altura diferente, nao cabe.
local function cabeBuracoBase(char, pos, normal, inst, yRef, modo)
	local okC, motivoC = podeColocarBuraco(pos, normal, inst, yRef, modo)
	if not okC then return false, motivoC end
	-- deteccao v7 (Testes): bordas a partir do chao esperado (yRef);
	-- se o centro caiu num vao (fresta da ponte), as bordas vem do deck
	-- e a diferenca de altura reprova o ponto em vez de pintar embaixo.
	local origemBordaY = math.max(pos.Y, yRef or pos.Y) + 5
	-- deteccao v8 (Testes): 8 amostras (a ponte e diagonal; 4 cardinais perdiam a borda)
	for i = 1, 8 do
		local a = (i - 1) * math.pi / 4
		local sx = pos.X + math.cos(a) * HOLE_RADIUS
		local sz = pos.Z + math.sin(a) * HOLE_RADIUS
		local sPos, sNormal, sInst = getGroundAt(char, Vector3.new(sx, origemBordaY, sz))
		if not sPos then return false, "buraco nao cabe (borda)" end
		if inst and sInst ~= inst then return false, "buraco nao cabe (mesma parte)" end
		if math.abs(sPos.Y - pos.Y) > 1.5 then return false, "buraco nao cabe (borda)" end
		local okS = podeColocarBuraco(sPos, sNormal, sInst, pos.Y, modo)
		if not okS then return false, "buraco nao cabe (borda)" end
	end
	-- deteccao v8 (Testes): servidor recusa buraco perto de outro personagem
	for _, plr in ipairs(Players:GetPlayers()) do
		local ch = plr.Character
		if ch and ch ~= char then -- v14: inclui voce (pintor) na deteccao de perto
			local r = getRoot(ch)
			if r and math.abs(r.Position.Y - pos.Y) < 6 and Vector3.new(pos.X - r.Position.X, 0, pos.Z - r.Position.Z).Magnitude < 5.5 then -- v14: alinhado ao guarda de 6 do pintor
				return false, "perto de outro personagem"
			end
		end
	end
	return true, "ok"
end

local cabeCache = {}
local cabeCacheQtd = 0
local function cabeBuraco(char, pos, normal, inst, yRef, modo)
	local chave = math.floor(pos.X) .. "," .. math.floor(pos.Z) .. "," .. math.floor(pos.Y) .. "," .. tostring(modo)
	local c = cabeCache[chave]
	if c and os.clock() - c.tempo < 0.3 then return c.ok, c.motivo end
	local ok, motivo = cabeBuracoBase(char, pos, normal, inst, yRef, modo)
	cabeCacheQtd = cabeCacheQtd + 1
	if cabeCacheQtd > 400 then
		table.clear(cabeCache)
		cabeCacheQtd = 0
	end
	cabeCache[chave] = { tempo = os.clock(), ok = ok, motivo = motivo }
	return ok, motivo
end

local function distXZ(a, b)
	local d = a - b
	return Vector3.new(d.X, 0, d.Z).Magnitude
end

local function ajustarNaParte(char, pos, normal, inst, yTopo)
	-- deteccao v9 (Testes): clampa o centro na parte do chao ja descontando
	-- o raio do buraco; se o circulo sair da parte o servidor recusa
	-- ("nao ha espaco suficiente"). Nas pontes os validos sao os miolos
	-- das tabuas, na linha central da ponte.
	if not pos or not inst or inst == workspace.Terrain or not inst:IsA("BasePart") then
		return pos, normal, inst
	end
	local meiaFolgaX = inst.Size.X / 2 - HOLE_RADIUS
	local meiaFolgaZ = inst.Size.Z / 2 - HOLE_RADIUS
	if meiaFolgaX < 0 or meiaFolgaZ < 0 then
		return pos, normal, inst
	end
	local localPos = inst.CFrame:PointToObjectSpace(pos)
	local clX = math.clamp(localPos.X, -meiaFolgaX, meiaFolgaX)
	local clZ = math.clamp(localPos.Z, -meiaFolgaZ, meiaFolgaZ)
	if clX == localPos.X and clZ == localPos.Z then
		return pos, normal, inst
	end
	local mundo = inst.CFrame:PointToWorldSpace(Vector3.new(clX, localPos.Y, clZ))
	local snapPos, snapNormal, snapInst = getGroundAt(char, Vector3.new(mundo.X, math.max(mundo.Y, yTopo or mundo.Y) + 5, mundo.Z))
	return snapPos or mundo, snapNormal or normal, snapInst or inst
end
-- Procura um ponto proximo ao pretendido onde o buraco pode ser colocado:
-- testa em volta (frente, atras, lados) ate achar chao valido, longe o
-- bastante do alvo e dentro do seu alcance. Retorna nil se nao achar.
local function buscarLocalValido(char, root, basePos, dirPref, distMinAlvo, yRef, modo)
	if not basePos or not root then return nil end
	local dir = dirPref
	if not dir or dir.Magnitude < 0.01 then
		local look = root.CFrame.LookVector
		dir = Vector3.new(look.X, 0, look.Z)
	end
	if dir.Magnitude < 0.01 then dir = Vector3.new(0, 0, -1) end
	dir = dir.Unit
	local perp = Vector3.new(-dir.Z, 0, dir.X)
	local candidatos = {
		Vector3.new(0, 0, 0),
		dir * 2, dir * 4, dir * -2, dir * -4,
		perp * 3, perp * -3,
		dir * 2 + perp * 3, dir * 2 - perp * 3, dir * -2 + perp * 3, dir * -2 - perp * 3,
		perp * 6, perp * -6,
		dir * 4 + perp * 6, dir * 4 - perp * 6, dir * -4 + perp * 6, dir * -4 - perp * 6,
		dir * 6, dir * -6, dir * 8, dir * -8, perp * 9, perp * -9, dir * 8 + perp * 6, dir * 8 - perp * 6,
	}
	local meuRoot = getRoot(player.Character)
	for _, off in ipairs(candidatos) do
		local origem = Vector3.new(basePos.X + off.X, math.max(basePos.Y, root.Position.Y) + 5, basePos.Z + off.Z)
		local candPos, candNormal, candInst = getGroundAt(char, origem)
		if candPos then
			candPos, candNormal, candInst = ajustarNaParte(char, candPos, candNormal, candInst, root.Position.Y)
			local ok = cabeBuraco(char, candPos, candNormal, candInst, yRef, modo)
			local dAlvo = distXZ(candPos, root.Position)
			local dVoce = meuRoot and (candPos - meuRoot.Position).Magnitude or 9999
			if ok and dAlvo >= distMinAlvo and dVoce <= ALCANCE_MAX then
				return candPos, candNormal, candInst
			end
		end
	end
	return nil
end

local function pintarPosicaoImpl(pos, normal, rotulo, alvoRoot, modo)
	if normal.Y < 0.3 then
		return false
	end
	local meuRoot = getRoot(player.Character)
	local distVoce = nil
	if meuRoot then
		distVoce = (pos - meuRoot.Position).Magnitude
	end
	-- deteccao v14 (Testes): muito perto de mim nao aplica (alvo correndo na minha direcao fazia o ponto cair no meu pe)
	if distVoce and distVoce < DIST_MIN_VOCE then
		return false
	end
	if alvoRoot then
		local dif = pos - alvoRoot.Position
		local difXZ = Vector3.new(dif.X, 0, dif.Z)
	end
	-- Equipa o pincel so p/ pintar e DESEQUIPA logo depois (ninguem ve na mao).
	-- Se voce ja estava com ele (ou outra tool) na mao, restaura exatamente isso.
	local charEq = player.Character
	local humEq = charEq and charEq:FindFirstChildOfClass("Humanoid")
	local brushTool = nil
	local toolAnterior = nil
	local equipouPorNos = false
	if humEq and charEq then
		for _, t in ipairs(charEq:GetChildren()) do
			if t:IsA("Tool") then toolAnterior = t end
		end
		local backpack = player:FindFirstChildOfClass("Backpack")
		local procurando = { backpack, charEq }
		for _, pasta in ipairs(procurando) do
			if pasta and not brushTool then
				for _, t in ipairs(pasta:GetChildren()) do
					if t:IsA("Tool") then
						local nomeT = string.lower(t.Name)
						if string.find(nomeT, "brush") or string.find(nomeT, "paint") or string.find(nomeT, "pincel") then
							brushTool = t
							break
						end
					end
				end
			end
		end
		if brushTool and backpack and brushTool.Parent == backpack then
			humEq:EquipTool(brushTool)
			equipouPorNos = true
		end
	end
	local ok, resultado = pcall(function()
		return DefnetFunction:InvokeServer("Brush.PaintHole", {
			Position = pos,
			Normal = normal,
		})
	end)
	if equipouPorNos and humEq then
		if toolAnterior and toolAnterior.Parent == charEq then
			humEq:EquipTool(toolAnterior)
		else
			humEq:UnequipTools()
		end
	end
	-- deteccao v18 (Testes): o servidor aplica mas nem sempre retorna true;
	-- retorno nao-false (nil/tabela/etc.) conta como aplicado. Recusa mesmo e' so false/erro.
	local deuCerto = ok and resultado ~= false
	if deuCerto and resultado ~= true and os.clock() - ultimoErroPincel > 2 then
		ultimoErroPincel = os.clock()
		print("[Pincel] retorno nao-booleano tratado como aplicado: tipo=" .. type(resultado) .. " valor=" .. tostring(resultado))
	end
	-- Aprende o limite so com pintadas no chao (modo andar), com voce perto do ponto
	if alvoRoot and distVoce and distVoce <= ALCANCE_MAX then
		local difL = pos - alvoRoot.Position
		local dXZ = Vector3.new(difL.X, 0, difL.Z).Magnitude
		-- auto-detect v11 (Testes): aprende com acertos em qualquer modo; falha so vira limiteMin se foi mais perto que todo acerto (sondagem real). Falha de espaco/cooldown longe nao polui o limite.
		if deuCerto then
			if dXZ <= 200 and dXZ < limiteMax then limiteMax = dXZ end -- v33: >200 e' glitch, nao aprende
			if limiteMin > 0 and dXZ <= limiteMin then limiteMin = 0 end
		elseif not deuCerto then
			if dXZ <= 200 and limiteMax < 999 and dXZ < limiteMax and dXZ > limiteMin then limiteMin = dXZ end -- v33
		end
	end
	-- Nao deu na distancia padrao: proxima predicao recalcula um pouco mais
	-- a frente (+0.1 stud por recusa, teto +6). Acertou: volta ao padrao.
	if deuCerto then
		local logouLimite = false -- v34 (Testes): log so quando coloca
		-- auto-detect v13 (Testes): depois de recusas, o acerto vira o limite descoberto (e loga)
		if alvoRoot and predictRetryDist > 0 and predictFirstFailDist > 0 and predictFirstFailDist < limiteMax then
			local dDescoberto = distXZ(pos, alvoRoot.Position)
			if dDescoberto <= 200 then -- v33: glitch nao vira limite
				limiteMax = dDescoberto
				if predictRetryDist < dDescoberto then
					limiteMin = math.max(limiteMin, predictRetryDist)
				end
				print("[Pincel] limite descoberto: " .. string.format("%.1f", dDescoberto) .. " studs (primeira recusa em " .. string.format("%.1f", predictFirstFailDist) .. ", ultima em " .. string.format("%.1f", predictRetryDist) .. ")")
				logouLimite = true
			end
		end
		if not logouLimite then -- v34: log so quando coloca o buraco
			print("[Pincel] colocou (" .. tostring(rotulo) .. ") distAlvo=" .. string.format("%.1f", alvoRoot and distXZ(pos, alvoRoot.Position) or 0) .. " distVoce=" .. string.format("%.1f", distVoce or 0) .. " resultado=" .. tostring(resultado))
		end
		predictExtra = 0
		predictRetryDist = 0
		predictFirstFailDist = 0
		predictStep = 1.5
	elseif alvoRoot and distVoce and distVoce <= ALCANCE_MAX then
		local dFalha = distXZ(pos, alvoRoot.Position)
		if dFalha <= 200 then -- v33: distancia absurda = glitch (mola/teleporte), nao escala nem aprende
			if predictRetryDist == 0 then
				predictFirstFailDist = dFalha
				predictStep = 1.5
			end
			predictExtra = math.min(predictExtra + predictStep, 12)
			predictStep = predictStep + 0.5 -- v25 (Testes): 1,5; 2,0; 2,5... de 0,5 em 0,5 (extra teto 12)
			predictRetryDist = dFalha
		end
		-- v34: sem log de recusa (so loga quando coloca)
	end
	return deuCerto
end

local function pintarPosicao(pos, normal, rotulo, alvoRoot, modo)
	-- v15 diag: captura erro do pintar com linha (remover apos identificar o nil)
	local okP, resP = pcall(pintarPosicaoImpl, pos, normal, rotulo, alvoRoot, modo)
	if not okP then
		if os.clock() - ultimoErroPincel > 2 then
			ultimoErroPincel = os.clock()
			warn("[Pincel] erro pintar: " .. tostring(resP))
		end
		return false
	end
	return resP
end

local function preverAterrissagem(char, root, velUsada, offsetPe)
	local vel = velUsada or root.AssemblyLinearVelocity
	local destinoOffset = offsetPe or 3
	local posChao, normalChao, instChao = getGroundAt(char, root.Position)
	local alturaRoot = root.Position.Y - posChao.Y
	if not predicaoLigada then
		return posChao, normalChao, 0, alturaRoot, instChao
	end
	local g = workspace.Gravity
	local function tempoAte(yDestino)
		local dy = root.Position.Y - yDestino
		local disc = vel.Y * vel.Y + 2 * g * math.max(dy, 0)
		return (vel.Y + math.sqrt(disc)) / g
	end
	local t = tempoAte(posChao.Y + destinoOffset)
	local predXZ = Vector3.new(root.Position.X + vel.X * t, root.Position.Y, root.Position.Z + vel.Z * t)
	local pos2 = getGroundAt(char, predXZ + Vector3.new(0, 3, 0))
	local t2 = tempoAte(pos2.Y + destinoOffset)
	local predXZ2 = Vector3.new(root.Position.X + vel.X * t2, root.Position.Y, root.Position.Z + vel.Z * t2)
	local posFinal, normalFinal, instFinal = getGroundAt(char, predXZ2 + Vector3.new(0, 3, 0))
	return posFinal, normalFinal, t2, alturaRoot, instFinal
end

local function criarDisco(nome, cor, transparencia, diametro)
	local p = Instance.new("Part")
	p.Name = nome
	p.Shape = Enum.PartType.Cylinder
	p.Material = Enum.Material.Neon
	p.Color = cor
	p.Transparency = transparencia
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Size = Vector3.new(0.2, diametro, diametro)
	p.CFrame = CFrame.Angles(0, 0, math.pi / 2)
	p.Parent = workspace
	return p
end

local antigoRange = workspace:FindFirstChild("RangeCircle")
if antigoRange then antigoRange:Destroy() end
local antigoMarker = workspace:FindFirstChild("LandingMarker")
if antigoMarker then antigoMarker:Destroy() end

local markerPart = criarDisco("LandingMarker", Color3.fromRGB(0, 255, 140), 1, HOLE_RADIUS * 2)
markerPart.Material = Enum.Material.Neon -- v19 (Testes): cores fortes do marcador

-- v20 (Testes): anel forte na borda do buraco (centro fraco, tipo fill)
	for i = 1, 24 do
		local antigoSeg2 = workspace:FindFirstChild("LandingRing_" .. i)
		if antigoSeg2 then antigoSeg2:Destroy() end
	end
	local markerRingSegs = {}
	for i = 1, 24 do
		local seg = Instance.new("Part")
		seg.Name = "LandingRing_" .. i
		seg.Material = Enum.Material.Neon
		seg.Color = Color3.fromRGB(0, 255, 120)
		seg.Transparency = 1
		seg.Anchored = true
		seg.CanCollide = false
		seg.CanTouch = false
		seg.CanQuery = false
		seg.CastShadow = false
		seg.Size = Vector3.new(0.62, 0.2, 0.3) -- v21 (Testes): borda mais fina
		seg.Parent = workspace
		table.insert(markerRingSegs, seg)
	end

-- v28 (Testes): sem quadrado visivel (altura fixa em 4); so destroi restos de versoes anteriores
for i = 1, 4 do
	local antigoE = workspace:FindFirstChild("HeightSquareEdge" .. i)
	if antigoE then antigoE:Destroy() end
	local antigoP = workspace:FindFirstChild("HeightSquarePost" .. i)
	if antigoP then antigoP:Destroy() end
end
local antigoHq = workspace:FindFirstChild("HeightSquareTop")
if antigoHq then antigoHq:Destroy() end

-- Anel vazado do range (so a borda, nao tampa o chao)
for i = 1, 32 do
	local antigoSeg = workspace:FindFirstChild("RangeRing_" .. i)
	if antigoSeg then antigoSeg:Destroy() end
end
local rangeSegs = {}
for i = 1, 32 do
	local seg = Instance.new("Part")
	seg.Name = "RangeRing_" .. i
	seg.Material = Enum.Material.Neon
	seg.Color = Color3.fromRGB(150, 100, 255)
	seg.Transparency = 0.25
	seg.Anchored = true
	seg.CanCollide = false
	seg.CanTouch = false
	seg.CanQuery = false
	seg.CastShadow = false
	seg.Size = Vector3.new(2, 0.2, 0.5)
	seg.Parent = workspace
	table.insert(rangeSegs, seg)
end
-- Sem circulo no topo: a altura so limita a deteccao, nao e mostrada.
for i = 1, 32 do
	local antigoTopo = workspace:FindFirstChild("RangeTopRing_" .. i)
	if antigoTopo then antigoTopo:Destroy() end
end
local topSegs = {}

local function atualizarTamanhoAnel()
	local comp = math.max(1, (2 * math.pi * rangeValue) / 32 * 0.65)
	for _, seg in ipairs(rangeSegs) do
		seg.Size = Vector3.new(comp, 0.2, 0.5)
	end
	for _, seg in ipairs(topSegs) do
		seg.Size = Vector3.new(comp, 0.2, 0.5)
	end
end
atualizarTamanhoAnel()


-- INTERFACE DENTRO DA ABA
label(pincelPage, "Auto Pincel - Tool", 8, 0, 302, 25, 19, purple).TextXAlignment=Enum.TextXAlignment.Center
label(pincelPage, "Auto Brush predicao de pouso", 8, 26, 302, 20, 11, muted).TextXAlignment=Enum.TextXAlignment.Center
create("UIGradient", create("Frame", pincelPage, {Position = UDim2.fromOffset(48, 46), Size = UDim2.fromOffset(222, 2), BackgroundColor3 = white, BorderSizePixel = 0}), {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 180)), ColorSequenceKeypoint.new(0.5, purple), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))})})

local statusAtual = ""
local function setStatus(txt)
	if txt ~= statusAtual then
		statusAtual = txt
	end
end

local autoBrushBotao
local function atualizarTextoAutoBrush()
	if autoBrushBotao then
		autoBrushBotao.Text = autoLigado and "AUTO PINCEL - ON" or "AUTO PINCEL - OFF"
		autoBrushBotao.BackgroundColor3 = autoLigado and Color3.fromRGB(25, 100, 65) or Color3.fromRGB(70, 30, 42)
	end
end

local function setAutoBrush(estado)
	if autoLigado == estado then return end
	autoLigado = estado
	if autoLigado then
		jaPintou = false
		jaPintouVoo = false
		pincelEscondido = false
	end
	atualizarTextoAutoBrush()
	if not autoLigado then
		for _, seg in ipairs(rangeSegs) do seg.Transparency = 1 end
		if markerPart then markerPart.Transparency = 1 end
		for _, seg in ipairs(markerRingSegs) do seg.Transparency = 1 end -- v24: anel nao fica pra tras ao desligar
		ultimaCorMarcador = nil -- v32: forca repintar ao religar
		pincelEscondido = true
	end
end

local cardControle = create("Frame", pincelPage, {Position = UDim2.fromOffset(8, 48), Size = UDim2.fromOffset(302, 80), BackgroundColor3 = Color3.fromRGB(22, 22, 30), BorderSizePixel = 0})
round(cardControle, 8)
create("UIStroke", cardControle, {Color = purple, Thickness = 1})
autoBrushBotao = button(pincelPage, "AUTO PINCEL - OFF", 8, 52, 302, 32)
autoBrushBotao.BackgroundColor3 = Color3.fromRGB(70, 30, 42)
create("UIStroke", autoBrushBotao, {Color = purple, Thickness = 1})
connect(autoBrushBotao.Activated, function()
	setAutoBrush(not autoLigado)
end)

local bindKey = Enum.KeyCode.V
local bindModeToggle = true
local ouvindoBind = false

local bindBotao = button(pincelPage, "Bind: V", 8, 92, 148, 32)
create("UIStroke", bindBotao, {Color = purple, Thickness = 1})
connect(bindBotao.Activated, function()
	ouvindoBind = true
	bindBotao.Text = "Press a key..."
end)

local bindModeBotao = button(pincelPage, "Bind Mode: Toggle", 162, 92, 148, 32)
create("UIStroke", bindModeBotao, {Color = purple, Thickness = 1})
connect(bindModeBotao.Activated, function()
	bindModeToggle = not bindModeToggle
	bindModeBotao.Text = bindModeToggle and "Bind Mode: Toggle" or "Bind Mode: Hold"
	if not bindModeToggle then
		setAutoBrush(false)
	end
end)

connect(UIS.InputBegan, function(input, processado)
	if ouvindoBind then
		if input.KeyCode == Enum.KeyCode.Escape then
			ouvindoBind = false
			bindBotao.Text = "Bind: " .. bindKey.Name
			return
		end
		if input.UserInputType == Enum.UserInputType.Keyboard then
			bindKey = input.KeyCode
			ouvindoBind = false
			bindBotao.Text = "Bind: " .. bindKey.Name
		end
		return
	end
	if processado then return end
	if input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == bindKey then
		if bindModeToggle then
			setAutoBrush(not autoLigado)
		else
			setAutoBrush(true)
		end
	end
end)

connect(UIS.InputEnded, function(input)
	if ouvindoBind then return end
	if not bindModeToggle and input.UserInputType == Enum.UserInputType.Keyboard and input.KeyCode == bindKey then
		setAutoBrush(false)
	end
end)

local function switchPincel(texto, y, inicial, callback)
	local row = create("Frame", pincelPage, {
		Position = UDim2.fromOffset(8, y),
		Size = UDim2.fromOffset(302, 32),
		BackgroundColor3 = Color3.fromRGB(28, 28, 37),
		BorderSizePixel = 0
	})
	round(row, 7)
	create("UIStroke", row, {Color = Color3.fromRGB(55, 55, 65), Thickness = 1})
	label(row, texto, 10, 0, 230, 32, 12, white)
	local btn = button(row, "", 248, 5, 44, 22)
	round(btn, 11)
	local knob = create("Frame", btn, {
		Size = UDim2.fromOffset(16, 16),
		BackgroundColor3 = white,
		BorderSizePixel = 0
	})
	round(knob, 8)
	local estado = inicial
	local function refresh()
		btn.BackgroundColor3 = estado and purple or Color3.fromRGB(55, 55, 65)
		knob.Position = UDim2.fromOffset(estado and 25 or 3, 3)
	end
	connect(btn.Activated, function()
		estado = not estado
		refresh()
		callback(estado)
	end)
	refresh()
end

local cardVisual = create("Frame", pincelPage, {Position = UDim2.fromOffset(8, 128), Size = UDim2.fromOffset(302, 140), BackgroundColor3 = Color3.fromRGB(22, 22, 30), BorderSizePixel = 0})
round(cardVisual, 8)
create("UIStroke", cardVisual, {Color = purple, Thickness = 1})
switchPincel("Show Range", 132, true, function(state) mostrarRange = state end)
switchPincel("Marker", 166, true, function(state) mostrarMarker = state end)
switchPincel("Landing Prediction", 200, true, function(state) predicaoLigada = state end)
switchPincel("Friend Detect", 234, false, function(state) friendDetectLigado = state end)

local cardPredict = create("Frame", pincelPage, {Position = UDim2.fromOffset(8, 268), Size = UDim2.fromOffset(302, 142), BackgroundColor3 = Color3.fromRGB(22, 22, 30), BorderSizePixel = 0})
round(cardPredict, 8)
create("UIStroke", cardPredict, {Color = purple, Thickness = 1})
local predictModeBotao = button(pincelPage, "Predict Mode: Manual", 8, 272, 302, 32)
create("UIStroke", predictModeBotao, {Color = purple, Thickness = 1})
connect(predictModeBotao.Activated, function()
	predictManualMode = not predictManualMode
	predictModeBotao.Text = predictManualMode and "Predict Mode: Manual" or "Predict Mode: Auto-detect"
end)

local function criarSliderPincel(texto, y, minV, maxV, inicial, sufixo, cor, callback)
	local lbl = label(pincelPage, texto .. ": " .. inicial .. sufixo, 8, y, 302, 20, 12, muted)
	local fr = create("Frame", pincelPage, {
		Position = UDim2.fromOffset(8, y + 24),
		Size = UDim2.fromOffset(302, 18),
		BackgroundColor3 = Color3.fromRGB(60, 60, 60),
		BorderSizePixel = 0,
		Active = true
	})
	round(fr, 5)
	create("UIStroke", fr, {Color = purple, Thickness = 1})
	local escalaIni = (inicial - minV) / (maxV - minV)
	local fill = create("Frame", fr, {
		Size = UDim2.fromScale(escalaIni, 1),
		BackgroundColor3 = cor,
		BorderSizePixel = 0
	})
	round(fill, 5)
	local knob = create("Frame", fr, {
		AnchorPoint = Vector2.new(0.5, 0.5),
		Position = UDim2.fromScale(escalaIni, 0.5),
		Size = UDim2.fromOffset(13, 13),
		BackgroundColor3 = white,
		BorderSizePixel = 0,
		ZIndex = 5
	})
	round(knob, 20)
	local hitbox = create("TextButton", fr, {
		Position = UDim2.fromOffset(0, -6),
		Size = UDim2.new(1, 0, 0, 30),
		BackgroundTransparency = 1,
		Text = "",
		AutoButtonColor = false,
		ZIndex = 6
	})
	local arrastando = false
	local ultimoPointerX = nil
	local pointerTouch = false
	local function atualizar(mouseX)
		local escala = math.clamp((mouseX - fr.AbsolutePosition.X) / fr.AbsoluteSize.X, 0, 1)
		local valor = math.floor(minV + escala * (maxV - minV) + 0.5)
		fill.Size = UDim2.fromScale(escala, 1)
		knob.Position = UDim2.fromScale(escala, 0.5)
		lbl.Text = texto .. ": " .. valor .. sufixo
		callback(valor)
	end
	connect(hitbox.InputBegan, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			arrastando = true
			pointerTouch = input.UserInputType == Enum.UserInputType.Touch
			ultimoPointerX = input.Position.X
			atualizar(input.Position.X)
		end
	end)
	connect(UIS.InputChanged, function(input)
		if arrastando and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
			if input.UserInputType == Enum.UserInputType.MouseMovement and not UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
				arrastando = false
				return
			end
			ultimoPointerX = input.Position.X
			atualizar(input.Position.X)
		end
	end)
	connect(RunService.RenderStepped, function()
		if not arrastando then return end
		local mx = pointerTouch and ultimoPointerX or UIS:GetMouseLocation().X
		if mx then atualizar(mx) end
	end)
	connect(UIS.InputEnded, function(input)
		if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
			if arrastando then atualizar(input.Position.X) end
			arrastando = false
		end
	end)
	callback(inicial)
	return function(valor)
		local escalaU = math.clamp((valor - minV) / (maxV - minV), 0, 1)
		fill.Size = UDim2.fromScale(escalaU, 1)
		knob.Position = UDim2.fromScale(escalaU, 0.5)
		lbl.Text = texto .. ": " .. valor .. sufixo
	end
end

local atualizarSliderRange = criarSliderPincel("Range", 312, 10, 50, 25, "", purple, function(v)
	rangeValue = v
	atualizarTamanhoAnel()
end)
local atualizarSliderPredict = criarSliderPincel("Predict", 364, 4, 30, 10, " studs", green, function(v)
	predictManual = v
	if not predictManualMode then
		predictManualMode = true
		predictModeBotao.Text = "Predict Mode: Manual"
	end
end)
-- v28 (Testes): sem slide de altura (fixo em 4)

local cardCooldown = create("Frame", pincelPage, {Position = UDim2.fromOffset(8, 412), Size = UDim2.fromOffset(302, 40), BackgroundColor3 = Color3.fromRGB(22, 22, 30), BorderSizePixel = 0})
round(cardCooldown, 8)
create("UIStroke", cardCooldown, {Color = purple, Thickness = 1})
local cooldownBtn = button(pincelPage, "Cooldown: 0.5s", 49, 416, 220, 28)
create("UIStroke", cooldownBtn, {Color = purple, Thickness = 1})
label(pincelPage, "Dica: o Marker mostra onde o buraco vai sair.", 8, 460, 302, 20, 11, muted).TextXAlignment=Enum.TextXAlignment.Center
local function ciclarCooldown(passo)
	cooldownIdx = cooldownIdx + passo
	if cooldownIdx > #cooldowns then cooldownIdx = 1 end
	if cooldownIdx < 1 then cooldownIdx = #cooldowns end
	cooldownBtn.Text = "Cooldown: " .. tostring(cooldowns[cooldownIdx]) .. "s"
end
connect(button(pincelPage, "-", 8, 416, 35, 28).Activated, function() ciclarCooldown(-1) end)
connect(cooldownBtn.Activated, function() ciclarCooldown(1) end)
connect(button(pincelPage, "+", 275, 416, 35, 28).Activated, function() ciclarCooldown(1) end)

local amigoCache = {}
local function ehAmigo(p)
	if not friendDetectLigado then return false end
	if amigoCache[p.UserId] ~= nil then return amigoCache[p.UserId] end
	local ok, amigo = pcall(function() return player:IsFriendsWith(p.UserId) end)
	if ok then amigoCache[p.UserId] = (amigo == true) end
	return amigoCache[p.UserId] == true
end

local MOVIMENTO_MINIMO = 3
local alvoAtual = nil

-- Velocidade REAL pelo deslocamento da posicao (funciona andando de lado,
-- independente da direcao que ela esta olhando ou da AssemblyLinearVelocity)
local registroMovimento = {}
local function velocidadeReal(p, root)
	local agora = os.clock()
	local reg = registroMovimento[p.UserId]
	if not reg then
		registroMovimento[p.UserId] = { pos = root.Position, tempo = agora, vel = root.AssemblyLinearVelocity }
		return root.AssemblyLinearVelocity
	end
	local dt = agora - reg.tempo
	if dt >= 0.03 then
		local v = (root.Position - reg.pos) / dt
		if v.Magnitude > 200 then v = root.AssemblyLinearVelocity end
		if reg.vel then reg.vel = reg.vel:Lerp(v, 0.65) else reg.vel = v end
		reg.pos = root.Position
		reg.tempo = agora
	end
	return reg.vel
end

-- Altura do root em pe conforme a skin (HipHeight + RigType), igual ao ring do Auto Grab.
-- Sem isso, skin grande (root alto) sempre parece estar no ar e o predict fica embaixo do boneco.
local offsetCache = {}
local function alturaEmPe(p, char, root)
	local c = offsetCache[p.UserId]
	if c and c.char == char then return c.offset end
	local h = 3
	local hum = char and char:FindFirstChildOfClass("Humanoid")
	if hum and root then
		h = hum.HipHeight + root.Size.Y / 2
		if hum.RigType == Enum.HumanoidRigType.R6 then
			local leg = char:FindFirstChild("Left Leg")
			if leg then h = h + leg.Size.Y end
		end
	end
	offsetCache[p.UserId] = { char = char, offset = h }
	return h
end

local function estaSeMovendo(p, char, root, dy, alturaChao)
	local velReal = velocidadeReal(p, root)
	local velAsm = root.AssemblyLinearVelocity
	local velXZReal = Vector3.new(velReal.X, 0, velReal.Z).Magnitude
	local velXZA = Vector3.new(velAsm.X, 0, velAsm.Z).Magnitude
	local hum = char:FindFirstChildOfClass("Humanoid")
	local paradoAr = alturaChao ~= nil and alturaChao > 0.6 and velXZReal <= 4 and velXZA <= 4 and math.abs(velReal.Y) <= 4 and math.abs(velAsm.Y) <= 4
	-- Em veiculo/skate: sentado com o conjunto se movendo ja conta
	if hum and hum.SeatPart and (velXZReal > 2 or velXZA > 2) then
		return true, paradoAr
	end
	if velXZReal > MOVIMENTO_MINIMO or velXZA > MOVIMENTO_MINIMO or math.abs(velReal.Y) > MOVIMENTO_MINIMO or math.abs(velAsm.Y) > MOVIMENTO_MINIMO then
		return true, paradoAr
	end
	-- Voando parado tambem conta: pes acima do chao abaixo dele (qualquer
	-- estado/velocidade - voando parado pode nao estar em Jumping/Freefall)
	if alturaChao and alturaChao > 0.6 then
		return true, paradoAr
	end
	if dy and dy > 3 then
		return true, paradoAr
	end
	if hum then
		local st = hum:GetState()
		if st == Enum.HumanoidStateType.Jumping or st == Enum.HumanoidStateType.Freefall then
			return true, paradoAr
		end
	end
	return false, paradoAr
end

-- So foca quem esta se movimentando: parado e ignorado, mesmo se for o mais perto.
-- Mantem o foco atual enquanto ele se mexer (so troca se outro que se move
-- estiver pelo menos 30% mais perto).
local function alvoEmMovimento()
	local meuRoot = getRoot(player.Character)
	if not meuRoot then
		alvoAtual = nil
		return nil
	end
	local melhorEntry = nil
	local atualEntry = nil
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= player and p.Character and not ehAmigo(p) then
			local r = getRoot(p.Character)
			if r then
				local d = distXZ(meuRoot.Position, r.Position)
				local alturaChao = 0
				if d <= rangeValue then
					local chaoPos = getGroundAt(p.Character, r.Position)
					alturaChao = (r.Position.Y - alturaEmPe(p, p.Character, r)) - chaoPos.Y
				end
				local dy = (r.Position.Y - alturaEmPe(p, p.Character, r)) - (meuRoot.Position.Y - alturaEmPe(player, player.Character, meuRoot))
				local movendo, paradoAr = estaSeMovendo(p, p.Character, r, dy, alturaChao)
				local alturaOk = dy >= -10 and (dy <= heightValue or not paradoAr) -- teto +6 so vale p/ parado no ar; pulando/movendo passa
				if movendo and d <= rangeValue and alturaOk then
					local entry = { p = p, char = p.Character, root = r, dist = d }
					if p == alvoAtual then atualEntry = entry end
					if not melhorEntry or d < melhorEntry.dist then melhorEntry = entry end
				end
			end
		end
	end
	if not melhorEntry then
		alvoAtual = nil
		return nil
	end
	local escolhido = melhorEntry
	if atualEntry and melhorEntry.p ~= alvoAtual and melhorEntry.dist > atualEntry.dist * 0.7 then
		escolhido = atualEntry
	end
	alvoAtual = escolhido.p
	return escolhido.p, escolhido.char, escolhido.root, escolhido.dist
end

connect(RunService.RenderStepped, function()
	-- v15 diag: captura erro do loop com linha (remover apos identificar o nil)
	local okLoop, errLoop = pcall(function()
	local meuChar = player.Character
	local meuRoot = getRoot(meuChar)
	if not autoLigado then
		if not pincelEscondido then
			if markerPart then markerPart.Transparency = 1 end
			for _, seg in ipairs(rangeSegs) do seg.Transparency = 1 end
			for _, seg in ipairs(markerRingSegs) do seg.Transparency = 1 end
			ultimaCorMarcador = nil -- v32: forca repintar ao religar
			pincelEscondido = true
		end
		return
	end
	if meuRoot and #rangeSegs > 0 then
		local chaveCell = math.floor(meuRoot.Position.X) .. "," .. math.floor(meuRoot.Position.Z)
		if chaveCell ~= ultimoGpCell or os.clock() - ultimoGpTempo >= 0.5 then -- v32: chao do anel em cache por celula (era raycast todo frame)
			local gp = getGroundAt(meuChar, meuRoot.Position)
			ultimoGpCell = chaveCell
			ultimoGpY = gp.Y
			ultimoGpTempo = os.clock()
		end
		local centro = Vector3.new(meuRoot.Position.X, ultimoGpY + 0.2, meuRoot.Position.Z)
		local visivelAnel = mostrarRange and autoLigado -- v32
		local moverAnel = not ultimoCentroAnel or visivelAnel ~= ultimoVisivelAnel or (centro - ultimoCentroAnel).Magnitude > 0.25 or rangeValue ~= ultimoRangeAnel -- v32: visibilidade mudou tambem reposiciona/repinta
		for i, seg in ipairs(rangeSegs) do
			local a = 2 * math.pi * (i - 1) / 32
			local posSeg = centro + Vector3.new(math.cos(a) * rangeValue, 0, math.sin(a) * rangeValue)
			if moverAnel then seg.CFrame = CFrame.new(posSeg) * CFrame.Angles(0, -(a + math.pi / 2), 0) end
			if moverAnel then seg.Transparency = visivelAnel and 0.25 or 1 end
		end
		local centroTopo = centro + Vector3.new(0, heightValue, 0)
		for i, seg in ipairs(topSegs) do
			local a = 2 * math.pi * (i - 1) / 32
			local posSeg = centroTopo + Vector3.new(math.cos(a) * rangeValue, 0, math.sin(a) * rangeValue)
			if moverAnel then seg.CFrame = CFrame.new(posSeg) * CFrame.Angles(0, -(a + math.pi / 2), 0) end
			if moverAnel then seg.Transparency = 1 end -- v26: quadrado de altura substitui o circulo do topo; v32 so quando mover
		end
		-- v28: quadrado removido (invisivel); altura fixa em 4 aplicada no gate
		if moverAnel then
			ultimoCentroAnel = centro
			ultimoRangeAnel = rangeValue
			ultimoVisivelAnel = visivelAnel
		end
	end

	-- v31 (Testes): scan completo (raycast por jogador) a cada 0,1s; entre scans reusa o alvo (posicao/velocidade seguem frescas)
	if not alvoCachePincel or os.clock() - ultimoScanTempo >= 0.1 then
		local aScan, cScan, rScan = alvoEmMovimento()
		ultimoScanTempo = os.clock()
		if aScan then alvoCachePincel = {alvo = aScan, char = cScan, root = rScan} else alvoCachePincel = nil end
	end
	local alvo, char, root
	if alvoCachePincel and alvoCachePincel.char == alvoCachePincel.alvo.Character and alvoCachePincel.root.Parent then
		alvo, char, root = alvoCachePincel.alvo, alvoCachePincel.char, alvoCachePincel.root
	end
	if not root then
		if markerPart then markerPart.Transparency = 1 end
		for _, seg in ipairs(markerRingSegs) do seg.Transparency = 1 end
		ultimaCorMarcador = nil -- v32: forca repintar ao voltar alvo
		setStatus("Sem alvo se movendo | limite ~" .. string.format("%.1f", distanciaEfetiva()) .. " studs")
		jaPintou = false
		predictExtra = 0
		predictRetryDist = 0
		ultimoAlvoNome = ""
		return
	end

	if alvo.Name ~= ultimoAlvoNome then
		ultimoAlvoNome = alvo.Name
		jaPintou = false
		jaPintouVoo = false
		predictExtra = 0
		predictRetryDist = 0
	end

	local velAsm = root.AssemblyLinearVelocity
	local vel = velocidadeReal(alvo, root)
	local velXZ = Vector3.new(vel.X, 0, vel.Z)
	if velXZ.Magnitude < 1 then
		local velXZA = Vector3.new(velAsm.X, 0, velAsm.Z)
		if velXZA.Magnitude >= 1 then
			vel = velAsm
			velXZ = velXZA
		end
	end
	local velocidadeXZ = velXZ.Magnitude
	local hum = char:FindFirstChildOfClass("Humanoid")
	local estado = hum and hum:GetState()
	local emVeiculo = hum ~= nil and hum.SeatPart ~= nil
	local offsetAlvo = alturaEmPe(alvo, char, root)
	local offsetPouso = offsetAlvo + (emVeiculo and 1 or 0)
	local predPos, predNormal, tempo, alturaRoot, predInst = preverAterrissagem(char, root, vel, offsetPouso)
	-- No skate/veiculo o root fica mais alto sem estar no ar: so e "no ar"
	-- pulando/caindo de verdade, ou subindo alto com velocidade vertical.
	local noAr = estado == Enum.HumanoidStateType.Jumping or estado == Enum.HumanoidStateType.Freefall or (not emVeiculo and alturaRoot > offsetAlvo + 1.0) -- parado no ar tambem conta, pela geometria
	if noAr then
		if not tempoArInicio then tempoArInicio = os.clock() end
	else
		jaPintou = false
		tempoArInicio = nil
	end
	local tempoNoAr = tempoArInicio and (os.clock() - tempoArInicio) or 0
	local velBaixaVoo = velocidadeXZ <= 4 and math.abs(vel.Y) <= 4
	local voando = (noAr and tempoNoAr > 1.0 and alturaRoot > offsetAlvo + 3) or (noAr and velBaixaVoo and tempoNoAr > 0.4 and alturaRoot > offsetAlvo + 0.6) -- v29 (Testes): apice de pulo normal (velY~0 instantes) nao vira voo
	if not voando then
		jaPintouVoo = false
	end

	-- v12 (Testes): passinho/tap curto nao coloca buraco andando; so velocidade >= VELOCIDADE_MIN_BURACO sustentada por 0,15s no mesmo alvo.
	if (not noAr) and velocidadeXZ >= VELOCIDADE_MIN_BURACO then
		if not tempoAndandoInicio or tempoAndandoAlvo ~= alvo.Name then
			tempoAndandoInicio = os.clock()
			tempoAndandoAlvo = alvo.Name
		end
	else
		tempoAndandoInicio = nil
		tempoAndandoAlvo = nil
	end
	local andando = (not noAr) and velocidadeXZ >= VELOCIDADE_MIN_BURACO and tempoAndandoInicio ~= nil and (os.clock() - tempoAndandoInicio) >= 0.15
	local aheadPos, aheadNormal, aheadInst = nil, nil, nil
	if andando then
		local lead = math.clamp(math.max(distanciaEfetiva(), predictRetryDist + 0.1), 4, 30) -- padrao; recusou: parte da distancia que falhou +0.1
		aheadPos, aheadNormal, aheadInst = getGroundAt(char, root.Position + velXZ.Unit * lead + Vector3.new(0, offsetAlvo + 2, 0))
	end

	local flyPos, flyNormal, flyInst = nil, nil, nil
	if voando then
		local dirFly = velXZ
		if dirFly.Magnitude < 1 then
			local look = root.CFrame.LookVector
			dirFly = Vector3.new(look.X, 0, look.Z)
		end
		if dirFly.Magnitude < 0.01 then dirFly = Vector3.new(0, 0, -1) end
		local offsetFly = velocidadeXZ > 4 and math.max(distanciaEfetiva(), predictRetryDist + 0.1) or predictExtra -- parado: so anda pra frente se o ponto anterior foi recusado
		flyPos, flyNormal, flyInst = getGroundAt(char, root.Position + dirFly.Unit * offsetFly + Vector3.new(0, offsetAlvo + 2, 0))
	end

	local predForcedPos, predForcedNormal, predForcedInst = nil, nil, nil
	if noAr and not voando and predicaoLigada and predictRetryDist > 0 then
		local dirD = velXZ
		if dirD.Magnitude < 1 then
			local lookD = root.CFrame.LookVector
			dirD = Vector3.new(lookD.X, 0, lookD.Z)
		end
		if dirD.Magnitude < 0.01 then dirD = Vector3.new(0, 0, -1) end
		predForcedPos, predForcedNormal, predForcedInst = getGroundAt(char, root.Position + dirD.Unit * math.max(distanciaEfetiva(), predictRetryDist + 0.1) + Vector3.new(0, offsetAlvo + 2, 0))
	end
	local pontoMostrar = flyPos or predForcedPos or (noAr and predPos or (aheadPos or predPos))
	local pontoNormal = flyPos and flyNormal or predForcedNormal or (noAr and predNormal or (aheadNormal or predNormal))
	local pontoInst = flyPos and flyInst or predForcedInst or (noAr and predInst or (aheadInst or predInst))
	if markerPart then
		local destinoMarker = pontoMostrar + Vector3.new(0, 0.2, 0)
		-- v10: segue o ponto previsto em tempo real, com suavizacao (sem teleporte)
		if not markerPlaced then
			markerPart.Position = destinoMarker
			markerPlaced = true
		else
			markerPart.Position = markerPart.Position:Lerp(destinoMarker, 0.35)
		end
		-- v20: anel da borda segue o marcador
		if not ultimaPosAnelMarcador or (markerPart.Position - ultimaPosAnelMarcador).Magnitude > 0.05 then -- v31: anel so reposiciona se o marcador moveu
			ultimaPosAnelMarcador = markerPart.Position
			for i, seg in ipairs(markerRingSegs) do
				local ang = 2 * math.pi * (i - 1) / 24
				local posSeg = markerPart.Position + Vector3.new(math.cos(ang) * HOLE_RADIUS, 0, math.sin(ang) * HOLE_RADIUS)
				seg.CFrame = CFrame.new(posSeg) * CFrame.Angles(0, -(ang + math.pi / 2), 0)
			end
		end
		local precisaChecar = autoLigado and (os.clock() - ultimoFitCheck >= 0.12 or not ultimoFitPos or (pontoMostrar - ultimoFitPos).Magnitude > 1)
		if precisaChecar then
			local novaFit = cabeBuraco(char, pontoMostrar, pontoNormal, pontoInst, root.Position.Y - alturaRoot, noAr and "pulo" or "andar")
			-- v10 histerese: verde entra na hora; amarelo so apos 3 checagens (nao pisca na borda)
			if novaFit == fitCache then
				fitTroca = 0
			elseif novaFit then
				fitCache = true
				fitTroca = 0
			else
				fitTroca = fitTroca + 1
				if fitTroca >= 3 then
					fitCache = false
					fitTroca = 0
				end
			end
			ultimoFitPos = pontoMostrar
			ultimoFitCheck = os.clock()
		end
		-- cores v21 (Testes): borda fina + centro mais fraco; vermelho perto de mim
		local pertoDeMim = meuRoot and (pontoMostrar - meuRoot.Position).Magnitude < DIST_MIN_VOCE
		local corEstado, transpCentro, transpAnel
		if pertoDeMim then
			corEstado, transpCentro, transpAnel = Color3.fromRGB(255, 30, 30), 0.72, 0.25
		elseif fitCache then
			corEstado, transpCentro, transpAnel = Color3.fromRGB(0, 255, 120), 0.82, 0.35
		else
			corEstado, transpCentro, transpAnel = Color3.fromRGB(255, 180, 0), 0.82, 0.35
		end
		local visivelMarcador = mostrarMarker and autoLigado -- v32
		local chaveVisivel = (pertoDeMim and "R" or (fitCache and "G" or "Y")) .. (visivelMarcador and "1" or "0")
		if chaveVisivel ~= ultimaCorMarcador then -- v32: so repinta quando o estado muda (FPS)
			ultimaCorMarcador = chaveVisivel
			markerPart.Color = corEstado
			markerPart.Transparency = visivelMarcador and transpCentro or 1
			for _, seg in ipairs(markerRingSegs) do
				seg.Color = corEstado
				seg.Transparency = visivelMarcador and transpAnel or 1
			end
		end
	end

	if autoLigado and voando and flyPos and not jaPintouVoo then
		local distVoceFly = (flyPos - meuRoot.Position).Magnitude
		local okFly, motivoFly = cabeBuraco(char, flyPos, flyNormal, flyInst, root.Position.Y - alturaRoot, "pulo")
		if distVoceFly > ALCANCE_MAX then
			setStatus("Voo longe de voce (" .. math.floor(distVoceFly) .. " studs)")
		elseif os.clock() - ultimoPaint < (env.PhantomNoCooldown and 0.1 or cooldowns[cooldownIdx]) and not (predictRetryDist > 0 and os.clock() - ultimoPaint >= 0.2) then -- v30 (Testes): escalonando tenta a cada 0,2s (alvo rapido/mola)
			setStatus("Cooldown... (" .. alvo.Name .. " voando)")
		elseif not okFly then
			local fPosF, fNormalF = nil, nil
			if os.clock() - ultimoBuscaTempo >= 0.3 then
				ultimoBuscaTempo = os.clock()
				fPosF, fNormalF = buscarLocalValido(char, root, flyPos, velXZ, 0, root.Position.Y - alturaRoot, "pulo")
			end
			if fPosF then
				ultimoPaint = os.clock()
				-- v10: sem teleporte do marcador aqui (segue pelo loop visual)
				setStatus("Voo ajustado p/ local valido!")
				task.spawn(function()
					if pintarPosicao(fPosF, fNormalF, "Voo ajustado de " .. alvo.Name, root, "pulo") then jaPintouVoo = true end
				end)
			else
				-- v7 fallback: sem encaixe, espama no previsto ate o servidor aceitar
				ultimoPaint = os.clock()
				setStatus("Voo sem encaixe - espamando no previsto!")
				task.spawn(function()
					if pintarPosicao(flyPos, flyNormal, "Voo fallback de " .. alvo.Name, root, "pulo") then jaPintouVoo = true end
				end)
			end
		else
			ultimoPaint = os.clock()
			setStatus("Pintando embaixo do voo de " .. alvo.Name .. "!")
			task.spawn(function()
				if pintarPosicao(flyPos, flyNormal, "Embaixo do voo de " .. alvo.Name, root, "pulo") then jaPintouVoo = true end
				end)
		end
	elseif autoLigado and noAr and not voando and not jaPintou then
		local distPontoAlvo = distXZ(predPos, root.Position)
		local dist3DPonto = (predPos - root.Position).Magnitude
		local distVocePonto = meuRoot and (predPos - meuRoot.Position).Magnitude or 9999
		local okPred, motivoPred = cabeBuraco(char, predPos, predNormal, predInst, root.Position.Y - alturaRoot, "pulo")
		if distVocePonto > ALCANCE_MAX then
			setStatus("Pouso longe de voce (" .. math.floor(distVocePonto) .. " studs)")
		elseif os.clock() - ultimoPaint < (env.PhantomNoCooldown and 0.1 or cooldowns[cooldownIdx]) and not (vel.Y < -4 and tempo <= 0.35) and not (predictRetryDist > 0 and os.clock() - ultimoPaint >= 0.2) then -- v29 queda final + v30 escalonada a cada 0,2s
			setStatus("Cooldown... (" .. alvo.Name .. " no ar)")
		elseif not okPred then
			local fPosP, fNormalP = nil, nil
			if os.clock() - ultimoBuscaTempo >= 0.3 then
				ultimoBuscaTempo = os.clock()
				fPosP, fNormalP = buscarLocalValido(char, root, predPos, velXZ, (predictRetryDist > 0) and math.max(distPontoAlvo, distanciaEfetiva(), predictRetryDist + 0.1) or math.min(distPontoAlvo, distanciaEfetiva()), root.Position.Y - alturaRoot, "pulo")
			end
			if fPosP then
				ultimoPaint = os.clock()
				-- v10: sem teleporte do marcador aqui (segue pelo loop visual)
				setStatus("Pouso ajustado p/ local valido!")
				task.spawn(function()
					if pintarPosicao(fPosP, fNormalP, "Pouso ajustado de " .. alvo.Name, root, "pulo") then jaPintou = true end
				end)
			else
				-- v7 fallback: sem encaixe, espama no pouso previsto ate o servidor aceitar
				ultimoPaint = os.clock()
				setStatus("Pouso sem encaixe - espamando no previsto!")
				task.spawn(function()
					if pintarPosicao(predPos, predNormal, "Pouso fallback de " .. alvo.Name, root, "pulo") then jaPintou = true end
				end)
			end
		elseif predicaoLigada and (predictRetryDist > 0 or (distPontoAlvo < distanciaEfetiva() and dist3DPonto < 12)) then
			-- Recusa anterior ou pouso perto: recalcula a partir da distancia que
			-- falhou, +0.1 a cada recusa, ate o servidor aceitar.
			local dirVel = velXZ
			if dirVel.Magnitude < 1 then
				local look = root.CFrame.LookVector
				dirVel = Vector3.new(look.X, 0, look.Z)
			end
			if dirVel.Magnitude < 0.01 then dirVel = Vector3.new(0, 0, -1) end
			dirVel = dirVel.Unit
			local distLimite = math.max(distanciaEfetiva(), predictRetryDist + 0.1)
			local limitePos, limiteNormal, limiteInst = getGroundAt(char, root.Position + dirVel * distLimite + Vector3.new(0, offsetAlvo + 2, 0))
			local distVoceLimite = meuRoot and (limitePos - meuRoot.Position).Magnitude or 9999
			local okLim, motivoLim = cabeBuraco(char, limitePos, limiteNormal, limiteInst, root.Position.Y - alturaRoot, "pulo")
			if distVoceLimite <= ALCANCE_MAX and okLim then
				ultimoPaint = os.clock()
				setStatus("Pintando no limite de " .. alvo.Name .. "!")
				task.spawn(function()
					if pintarPosicao(limitePos, limiteNormal, "No limite de " .. alvo.Name, root, "andar") then jaPintou = true end
				end)
			else
				local fPosL, fNormalL = buscarLocalValido(char, root, limitePos, dirVel, (predictRetryDist > 0) and distLimite or math.max(4, distanciaEfetiva() - 2), root.Position.Y - alturaRoot, "pulo")
				if fPosL then
					ultimoPaint = os.clock()
					-- v10: sem teleporte do marcador aqui (segue pelo loop visual)
					setStatus("Limite ajustado p/ local valido!")
					task.spawn(function()
						if pintarPosicao(fPosL, fNormalL, "Limite ajustado de " .. alvo.Name, root, "andar") then jaPintou = true end
					end)
				else
					-- v7 fallback: sem encaixe, espama no limite previsto se dentro do alcance
					if distVoceLimite <= ALCANCE_MAX then
						ultimoPaint = os.clock()
						setStatus("Limite sem encaixe - espamando no previsto!")
						task.spawn(function()
							if pintarPosicao(limitePos, limiteNormal, "Limite fallback de " .. alvo.Name, root, "andar") then jaPintou = true end
						end)
					else
						setStatus("Limite invalido: " .. tostring(motivoLim))
					end
				end
			end
		else
			ultimoPaint = os.clock()
			setStatus("Pintando no pouso de " .. alvo.Name .. "!")
			task.spawn(function()
				if pintarPosicao(predPos, predNormal, "Pouso previsto de " .. alvo.Name, root, "pulo") then jaPintou = true end
				end)
		end
	elseif autoLigado and andando and aheadPos then
		local okAhead, motivoAhead = cabeBuraco(char, aheadPos, aheadNormal, aheadInst, root.Position.Y - alturaRoot, "andar")
		local paintPos, paintNormal = aheadPos, aheadNormal
		if not okAhead and os.clock() - ultimoBuscaTempo >= 0.2 then -- v31: busca mais espaçada (FPS)
			ultimoBuscaTempo = os.clock()
			local fPosW, fNormalW = buscarLocalValido(char, root, aheadPos, velXZ.Unit, (predictRetryDist > 0) and lead or math.max(4, distanciaEfetiva() - 2), root.Position.Y - alturaRoot, "andar")
			if fPosW then
				paintPos, paintNormal = fPosW, fNormalW
				okAhead = true
				-- v10: sem teleporte do marcador aqui (segue pelo loop visual)
			end
		end
		local distVocePonto = (paintPos - meuRoot.Position).Magnitude
		if distVocePonto > ALCANCE_MAX then
			setStatus("Frente longe de voce (" .. math.floor(distVocePonto) .. " studs)")
		elseif os.clock() - ultimoPaint < (env.PhantomNoCooldown and 0.1 or cooldowns[cooldownIdx]) and not (predictRetryDist > 0 and os.clock() - ultimoPaint >= 0.2) then -- v30 (Testes): escalonando tenta a cada 0,2s (alvo rapido/mola)
			setStatus("Cooldown... (" .. alvo.Name .. " andando)")
		-- v7: sem encaixe (okAhead falso e busca vizinha falhou), fallback espama em aheadPos
		elseif ultimoPaintPos and (paintPos - ultimoPaintPos).Magnitude <= 6 then
			setStatus(alvo.Name .. " andando - buraco ja na frente")
		else
			ultimoPaint = os.clock()
			setStatus("Pintando na frente de " .. alvo.Name .. "!")
			task.spawn(function()
				local sucesso = pintarPosicao(paintPos, paintNormal, "Na frente de " .. alvo.Name, root, "andar")
				if sucesso then
					ultimoPaintPos = paintPos
				end
			end)
		end
	elseif noAr then
		setStatus(alvo.Name .. " no ar - pouso em " .. string.format("%.2f", tempo) .. "s")
	elseif andando then
		setStatus(alvo.Name .. " andando pra frente")
	else
		setStatus(alvo.Name .. " no chao - aguardando pulo")
	end
	end)
	if not okLoop and os.clock() - ultimoErroPincel > 2 then
		ultimoErroPincel = os.clock()
		warn("[Pincel] erro loop: " .. tostring(errLoop))
	end
end)




env.YangPincelConfig = {
	get = function()
		return {
			Friend = friendDetectLigado, ShowRange = mostrarRange, Marker = mostrarMarker,
			Landing = predicaoLigada, Range = rangeValue, Height = heightValue,
			CooldownIdx = cooldownIdx, PredictManualMode = predictManualMode,
			PredictManual = predictManual, BindKey = bindKey.Name, BindToggle = bindModeToggle,
			LimiteMin = limiteMin, LimiteMax = limiteMax
		}
	end,
	set = function(cfg)
		if type(cfg) ~= "table" then return end
		if type(cfg.Friend) == "boolean" then friendDetectLigado = cfg.Friend end
		if type(cfg.ShowRange) == "boolean" then mostrarRange = cfg.ShowRange end
		if type(cfg.Marker) == "boolean" then mostrarMarker = cfg.Marker end
		if type(cfg.Landing) == "boolean" then predicaoLigada = cfg.Landing end
		if type(cfg.Range) == "number" then rangeValue = math.clamp(cfg.Range, 10, 50); if atualizarSliderRange then atualizarSliderRange(rangeValue) end; atualizarTamanhoAnel() end
		if type(cfg.Height) == "number" then heightValue = math.clamp(cfg.Height, 0, 40) end
		if type(cfg.CooldownIdx) == "number" then
			cooldownIdx = math.clamp(math.floor(cfg.CooldownIdx), 1, #cooldowns)
			cooldownBtn.Text = "Cooldown: " .. tostring(cooldowns[cooldownIdx]) .. "s"
		end
		if type(cfg.PredictManualMode) == "boolean" then
			predictManualMode = cfg.PredictManualMode
			predictModeBotao.Text = predictManualMode and "Predict Mode: Manual" or "Predict Mode: Auto-detect"
		end
		if type(cfg.PredictManual) == "number" then predictManual = math.clamp(cfg.PredictManual, 4, 30); if atualizarSliderPredict then atualizarSliderPredict(predictManual) end end
		if type(cfg.BindToggle) == "boolean" then
			bindModeToggle = cfg.BindToggle
			bindModeBotao.Text = bindModeToggle and "Bind Mode: Toggle" or "Bind Mode: Hold"
		end
		if type(cfg.BindKey) == "string" then
			local kc = Enum.KeyCode[cfg.BindKey]
			if kc then bindKey = kc; bindBotao.Text = "Bind: " .. bindKey.Name end
		end
		if type(cfg.LimiteMin) == "number" then limiteMin = cfg.LimiteMin end
		if type(cfg.LimiteMax) == "number" then limiteMax = cfg.LimiteMax end
		autoLigado = false
		atualizarTextoAutoBrush()
	end
}
env.YangPincelCleanup = function()
	autoLigado = false
	for _, seg in ipairs(rangeSegs) do
		if seg then seg:Destroy() end
	end
	table.clear(rangeSegs)
	for _, seg in ipairs(markerRingSegs) do
		if seg then seg:Destroy() end
	end
	table.clear(markerRingSegs)

	if markerPart then markerPart:Destroy() end
	table.clear(registroMovimento)
	table.clear(amigoCache)
	env.YangPincelCleanup = nil
end
end)()


-- POOL TRAJECTORY (aba nova, indice 9) - guia real do jogo estendido, so na mira
print("[load] Pool") -- v38 diag
;(function()
-- Pool Trajectory v2 (do zero, so objetos identificados no Dex/dump)
-- Branca: model Balls.White (PrimaryPart Color). Feltro: Model.Table.Cube.295.
-- Mira: workspace.SnookerGuide.Part (LookVector == cue->guia, verificado em dump).
-- Vez: atributo ShooterId do Snooker == meu UserId (fallback texto Timer.Turn).
-- Cores: AMARELO = minha bola. BRANCO = bola atingida.
-- Linha unica: a do jogo (SnookerGuide) estendida ate a cacapa. So na mira; rolando esconde tudo.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local player = Players.LocalPlayer
local poolPage = frame:FindFirstChild("PoolPage")
if env.PhantomPoolCleanup then pcall(env.PhantomPoolCleanup) end

local CONFIG = {
	Enabled = true,
	ShowObject = true,
	PocketExtra = 0.32,
	CueStubLen = 1.2, -- pedaco curto da branca apos o contato (tamanho do desenho)
	CueStubLen = 1.2, -- pedaco curto da branca apos o contato (tamanho do desenho)
	MaxBounces = 4,
}

local BALL_R = 0.18
local XMIN, XMAX, ZMIN, ZMAX = 0, 0, 0, 0
local bolasLocais = {}
local pocketsLocais = {}
local limitesCache = {}

-- SEGMENTOS (pool reutilizavel, sem criar/destruir parts por frame)
if workspace:FindFirstChild("PoolTrajectoryParts") then
	workspace.PoolTrajectoryParts:Destroy()
end
local pastaSeg = Instance.new("Folder")
pastaSeg.Name = "PoolTrajectoryParts"
pastaSeg.Parent = workspace
local segmentos = {}
for i = 1, 96 do
	local p = Instance.new("Part")
	p.Name = "Seg" .. i
	p.Size = Vector3.new(0.09, 0.09, 1)
	p.Anchored = true
	p.CanCollide = false
	p.CanTouch = false
	p.CanQuery = false
	p.CastShadow = false
	p.Material = Enum.Material.Neon
	p.Color = Color3.fromRGB(255, 255, 255)
	p.Transparency = 1
	p.Parent = pastaSeg
	table.insert(segmentos, p)
end
local cursorSeg = 1
local tudoEscondido = true
local function esconderTudo()
	if tudoEscondido then return end
	for _, s in ipairs(segmentos) do s.Transparency = 1 end
	cursorSeg = 1
	tudoEscondido = true
end
local function desenhar(pontos, cor)
	for i = 1, #pontos - 1 do
		local seg = segmentos[cursorSeg]
		cursorSeg = cursorSeg + 1
		if not seg then return end
		local a, b = pontos[i], pontos[i + 1]
		local tam = (b - a).Magnitude
		if tam < 0.05 then
			seg.Transparency = 1
		else
			seg.Size = Vector3.new(0.09, 0.09, tam)
			seg.CFrame = CFrame.new((a + b) / 2, b)
			seg.Color = cor
			seg.Transparency = 0.25
			tudoEscondido = false
		end
	end
end
local function flatten(v) return Vector3.new(v.X, 0, v.Z) end

-- MESAS: Snookers > Snooker x2. Feltro = Model.Table.Cube.295 (verde).
local mesasCache = {}
local mesaAtual = nil
local guiaPart = nil
local ultimaColeta = -999

local function montarEntrada(snooker)
	local ballsF = snooker:FindFirstChild("Balls")
	local felt = nil
	local model = snooker:FindFirstChild("Model")
	local tableF = model and model:FindFirstChild("Table")
	if tableF then felt = tableF:FindFirstChild("Cube.295") end
	if not felt then felt = snooker:FindFirstChild("Cube.295", true) end
	return { snooker = snooker, ballsF = ballsF, felt = felt, mushh = snooker:FindFirstChild("Mushh"), bolas = {} }
end

local function coletarMesas()
	local mesas = {}
	local pasta = workspace:FindFirstChild("Snookers", true)
	if pasta then
		for _, filho in ipairs(pasta:GetChildren()) do
			if filho:IsA("Model") then table.insert(mesas, montarEntrada(filho)) end
		end
	end
	return mesas
end

local function souParticipante(entry)
	local parts = entry.snooker:GetAttribute("SnookerParticipants")
	if type(parts) == "string" then
		return parts:find(tostring(player.UserId), 1, true) ~= nil
	end
	return entry.snooker:GetAttribute("ShooterId") == player.UserId
end

local function selecionarMesa()
	local root = player.Character and player.Character:FindFirstChild("HumanoidRootPart")
	if mesaAtual and souParticipante(mesaAtual) then return mesaAtual end
	for i, m in ipairs(mesasCache) do
		m.indice = i
		if souParticipante(m) then mesaAtual = m; return mesaAtual end
	end
	local melhor, melhorDist = nil, math.huge
	for i, m in ipairs(mesasCache) do
		m.indice = i
		local ref = m.mushh or m.felt
		if root and ref then
			local d = (ref.Position - root.Position).Magnitude
			if d < melhorDist then melhorDist = d; melhor = m end
		end
	end
	mesaAtual = melhor or mesasCache[1]
	return mesaAtual
end

-- BOLAS da mesa selecionada. Branca = model chamado White (filho "White" das
-- listradas NAO conta: olhamos o NOME DO MODEL, nunca descendentes).
local function coletarBolas(entry)
	local bolas = {}
	if not entry.ballsF then return bolas end
	for _, modelo in ipairs(entry.ballsF:GetChildren()) do
		if modelo:IsA("Model") then
			local pp = modelo.PrimaryPart or modelo:FindFirstChild("Color", true)
			if pp and pp:IsA("BasePart") then
				table.insert(bolas, {
					model = modelo,
					part = pp,
					ehBranca = (string.lower(modelo.Name):find("white") ~= nil),
				})
			end
		end
	end
	return bolas
end

local function encontrarGuia()
	local m = workspace:FindFirstChild("SnookerGuide")
	if not m then return nil end
	return m:FindFirstChild("Part", true) or m:FindFirstChildWhichIsA("BasePart", true)
end

-- VEZ: atributo ShooterId (identificado no dump). Fallback: texto Timer.Turn.
local ultimaVezCheck = -999
local minhaVezCache = false
local function detectarMinhaVez(entry)
	local agora = os.clock()
	if agora - ultimaVezCheck < 0.25 then return minhaVezCache end
	ultimaVezCheck = agora
	local sid = entry.snooker:GetAttribute("ShooterId")
	if sid ~= nil then
		minhaVezCache = (sid == player.UserId)
		return minhaVezCache
	end
	local sname = entry.snooker:GetAttribute("ShooterName")
	if sname ~= nil then
		minhaVezCache = (sname == player.Name)
		return minhaVezCache
	end
	local gui = player:FindFirstChildOfClass("PlayerGui")
	local sg = gui and gui:FindFirstChild("Snooker")
	local timer = sg and sg:FindFirstChild("Turn", true)
	if timer and timer:IsA("TextLabel") then
		local txt = timer.Text or ""
		if txt ~= "" then
			minhaVezCache = (txt:find(player.Name, 1, true) ~= nil)
			return minhaVezCache
		end
	end
	minhaVezCache = false
	return minhaVezCache
end

-- LIMITES: raios do centro do Cube.295 ate as tabelas (Cube.297/298), na altura
-- da bola. Nunca usa Mushh (logo) nem Barrier (caixa gigante).
-- FASE DE COLOCAR A BOLA (ball-in-hand apos encaçapar a branca): nao desenha.
local ultimaColocScan = -999
local colocScanCache = false
local function detectandoColocacao(entry, cuePart)
	local agora = os.clock()
	if agora - ultimaColocScan >= 0.25 then
		ultimaColocScan = agora
		colocScanCache = false
		if entry.snooker:GetAttribute("SnookerBusy") == true then
			colocScanCache = true
		else
			for k, v in pairs(entry.snooker:GetAttributes()) do
				local lk = string.lower(tostring(k))
				if lk:find("place") or lk:find("ballin") or lk:find("hand") or lk:find("scratch") or lk:find("respot") then
					if v == true or (type(v) == "string" and v ~= "") or (type(v) == "number" and v ~= 0) then
						colocScanCache = true
						break
					end
				end
			end
			if not colocScanCache then
				local gui = player:FindFirstChildOfClass("PlayerGui")
				local sg = gui and gui:FindFirstChild("Snooker")
				if sg then
					for _, d in ipairs(sg:GetDescendants()) do
						if d:IsA("TextLabel") then
							local t = string.lower(d.Text or "")
							if t:find("place") or t:find("ball in hand") or t:find("coloque") or t:find("posicion") then
								colocScanCache = true
								break
							end
						end
					end
				end
			end
		end
	end
	if colocScanCache then return true end
	local felt = entry.felt
	local topY = felt.Position.Y + math.abs(felt.CFrame.UpVector.Y) * felt.Size.Y / 2
	if cuePart.Position.Y - (topY + BALL_R) > 0.55 then return true end
	local okM, mouse = pcall(function() return player:GetMouse() end)
	if okM and mouse and mouse.Hit then
		if (mouse.Hit.Position - cuePart.Position).Magnitude < 0.7 then return true end
	end
	return false
end

local function calcularLimites(entry)
	local felt = entry.felt
	local cf = felt.CFrame
	-- Sem raycast: objetos invisiveis sobre a mesa (Camera/Barrier) encolhiam o limite.
	-- Limite = borda do feltro (Cube.295) menos a faixa da tabela e o raio da bola.
	local CUSHION = 0.5
	local ix = felt.Size.X / 2 - CUSHION - BALL_R
	local iz = felt.Size.Z / 2 - CUSHION - BALL_R
	local lim = { xmin = -ix, xmax = ix, zmin = -iz, zmax = iz }
	for _, b in ipairs(entry.bolas) do
		if b.part.Parent then
			local lp = cf:PointToObjectSpace(b.part.Position)
			lim.xmin = math.min(lim.xmin, lp.X)
			lim.xmax = math.max(lim.xmax, lp.X)
			lim.zmin = math.min(lim.zmin, lp.Z)
			lim.zmax = math.max(lim.zmax, lp.Z)
		end
	end
	lim.xmax = math.min(lim.xmax, felt.Size.X / 2 - BALL_R)
	lim.xmin = math.max(lim.xmin, -(felt.Size.X / 2 - BALL_R))
	lim.zmax = math.min(lim.zmax, felt.Size.Z / 2 - BALL_R)
	lim.zmin = math.max(lim.zmin, -(felt.Size.Z / 2 - BALL_R))
		return lim
end

-- MIRA: SnookerGuide.Part. No dump, guiaLook == vetor cue->guia em todas as
-- amostras, e ele fica a 1.7-4.6 studs da branca SO quando mirando.
local ultimaDirecao = nil
local function direcaoDaMira(cuePart)
	-- Direcao do mouse (input real): desempate se o guia estiver espelhado nesta mesa.
	local mouseDir = nil
	local okM, mouse = pcall(function() return player:GetMouse() end)
	if okM and mouse and mouse.Hit then
		local md = flatten(mouse.Hit.Position - cuePart.Position)
		if md.Magnitude > 2 then mouseDir = md.Unit end
	end
	if guiaPart and guiaPart.Parent then
		local paraGuia = flatten(guiaPart.Position - cuePart.Position)
		local look = flatten(guiaPart.CFrame.LookVector)
		if paraGuia.Magnitude < 8 and look.Magnitude > 0.1 then
			local lookU = look.Unit
			local paraU = lookU
			if paraGuia.Magnitude > 0.1 then paraU = paraGuia.Unit end
			if lookU:Dot(paraU) > 0.90 then
				ultimaDirecao = lookU -- guia integro: direcao exata dele, sem desvio do mouse
			elseif mouseDir then
				if lookU:Dot(mouseDir) >= paraU:Dot(mouseDir) then
					ultimaDirecao = lookU
				else
					ultimaDirecao = paraU
				end
			elseif lookU:Dot(paraU) > 0.85 then
				ultimaDirecao = lookU
			else
				ultimaDirecao = paraU
			end
			return ultimaDirecao
		end
		return nil -- guia longe/parado: nao esta mirando
	end
	if mouseDir then
		ultimaDirecao = mouseDir
		return ultimaDirecao
	end
	if ultimaDirecao then return ultimaDirecao end
	return nil
end

-- Primeiro evento geometrico (parede/bola/cacapa) a partir de pos+direcao.
-- Cacapa so ganha se o CENTRO dela estiver antes do contato com bola e a ate
-- 1 stud alem da parede; senao a linha segue a mira ate tabela/bola (sem snap).
local function primeiroEvento(inicio, d, ignorarInst)
	local pos = Vector3.new(math.clamp(inicio.X, XMIN, XMAX), 0, math.clamp(inicio.Z, ZMIN, ZMAX))
	local tWall = math.huge
	if d.X > 0.001 then
		local t = (XMAX - pos.X) / d.X
		if t > 0 and t < tWall then tWall = t end
	elseif d.X < -0.001 then
		local t = (XMIN - pos.X) / d.X
		if t > 0 and t < tWall then tWall = t end
	end
	if d.Z > 0.001 then
		local t = (ZMAX - pos.Z) / d.Z
		if t > 0 and t < tWall then tWall = t end
	elseif d.Z < -0.001 then
		local t = (ZMIN - pos.Z) / d.Z
		if t > 0 and t < tWall then tWall = t end
	end
	local tBall = math.huge
	local hitBall = nil
	for _, b in ipairs(bolasLocais) do
		if b.inst ~= ignorarInst then
			local oc = pos - b.pos
			local proj = d:Dot(oc)
			if proj < 0 then
				local disc = proj * proj - (oc:Dot(oc) - (BALL_R * 2) ^ 2)
				if disc >= 0 then
					local t = -proj - math.sqrt(disc)
					if t > 0.02 and t < tBall then tBall = t; hitBall = b end
				end
			end
		end
	end
	local CAP = 1.15
	local pocketHit = nil
	local pocketProj = math.huge
	for _, pk in ipairs(pocketsLocais) do
		local oc = pk - pos
		local proj = d:Dot(oc)
		if proj > 0 then
			local perpSq = oc:Dot(oc) - proj * proj
			if perpSq >= 0 and perpSq <= CAP * CAP and proj < pocketProj then
				pocketProj = proj
				pocketHit = pk
			end
		end
	end
	if pocketHit and (not hitBall or pocketProj <= tBall) and pocketProj <= tWall + 2.2 then
		-- Fim no ponto mais proximo do centro NO proprio raio: desliza junto com a mira
		-- (sem snap pro centro, que prendia a linha na cacapa ao mover pouco o taco).
		return pos + d * pocketProj, nil, "cacapa"
	end
	if hitBall and tBall <= tWall then
		return pos + d * tBall, hitBall, "bola"
	end
	if tWall < math.huge then
		return pos + d * tWall, nil, "parede"
	end
	return pos, nil, "parede"
end

-- Estende a linha REAL do jogo (direcao do SnookerGuide) ate cacapa/tabela,
-- rebatendo so nas paredes. Nao inventa desvio: se pegar bola, segue reto (como o guia).
local function estender(inicio, d0, ignorarInst)
	local pos = Vector3.new(math.clamp(inicio.X, XMIN, XMAX), 0, math.clamp(inicio.Z, ZMIN, ZMAX))
	local pontos = { pos }
	local d = d0
	local hitBall = nil
	local contato = nil
	local fimTipo = "parede"
	local bouncesWall = 0
	for _ = 1, 8 do
		local tWall = math.huge
		local eixo = nil
		if d.X > 0.001 then
			local t = (XMAX - pos.X) / d.X
			if t > 0 and t < tWall then tWall = t; eixo = "x" end
		elseif d.X < -0.001 then
			local t = (XMIN - pos.X) / d.X
			if t > 0 and t < tWall then tWall = t; eixo = "x" end
		end
		if d.Z > 0.001 then
			local t = (ZMAX - pos.Z) / d.Z
			if t > 0 and t < tWall then tWall = t; eixo = "z" end
		elseif d.Z < -0.001 then
			local t = (ZMIN - pos.Z) / d.Z
			if t > 0 and t < tWall then tWall = t; eixo = "z" end
		end
		local CAP = 1.15
		local pocketHit = nil
		local pocketProj = math.huge
		for _, pk in ipairs(pocketsLocais) do
			local oc = pk - pos
			local proj = d:Dot(oc)
			if proj > 0 then
				local perpSq = oc:Dot(oc) - proj * proj
				if perpSq >= 0 and perpSq <= CAP * CAP and proj < pocketProj then
					pocketProj = proj
					pocketHit = pk
				end
			end
		end
		local tBall = math.huge
		local ballHit = nil
		if not hitBall then
			for _, b in ipairs(bolasLocais) do
				if b.inst ~= ignorarInst then
					local oc = pos - b.pos
					local proj = d:Dot(oc)
					if proj < 0 then
						local disc = proj * proj - (oc:Dot(oc) - (BALL_R * 2) ^ 2)
						if disc >= 0 then
							local t = -proj - math.sqrt(disc)
							if t > 0.02 and t < tBall then tBall = t; ballHit = b end
						end
					end
				end
			end
		end
		if pocketHit and (not ballHit or pocketProj <= tBall) and pocketProj <= tWall + 2.2 then
			table.insert(pontos, pos + d * pocketProj)
			fimTipo = "cacapa"
			break
		end
		if ballHit and tBall <= tWall then
			local c = pos + d * tBall
			table.insert(pontos, c)
			hitBall = ballHit
			contato = c
			fimTipo = "bola"
			pos = c + d * 0.05
		elseif tWall < math.huge then
			local w = pos + d * tWall
			table.insert(pontos, w)
			fimTipo = "parede"
			bouncesWall = bouncesWall + 1
			if bouncesWall >= CONFIG.MaxBounces then break end
			if eixo == "x" then d = Vector3.new(-d.X, 0, d.Z) else d = Vector3.new(d.X, 0, -d.Z) end
			pos = w + d * 0.05
		else
			break
		end
	end
	return pontos, hitBall, contato, fimTipo
end

local function paraMundo(entry, pontosLocais, alturaY)
	local out = {}
	local cf = entry.felt.CFrame
	for _, p in ipairs(pontosLocais) do
		local w = cf:PointToWorldSpace(Vector3.new(p.X, 0, p.Z))
		table.insert(out, Vector3.new(w.X, alturaY, w.Z))
	end
	return out
end

-- TEMPO REAL: trilha observada + velocidade observada (sem prever fisica)
local trilhas = {}
local ultimoAimTempo = -999
local lastAlvoPrint = nil
local lastAlvoPrintT = 0
local function limparTrilhas()
	for _, tr in pairs(trilhas) do tr.pontos = {} end
end
local function desenharTrilha(part, cor)
	local tr = trilhas[part]
	if not tr or #tr.pontos < 2 then return end
	desenhar(tr.pontos, cor)
end
local function registrarMovimento(entry, agora)
	local algum = false
	for _, b in ipairs(entry.bolas) do
		local part = b.part
		if part.Parent then
			local tr = trilhas[part]
			if not tr then
				tr = { pontos = {}, posAnt = part.Position, tAnt = agora, dir = nil, moving = false, paradoDesde = agora, inicioMov = 0 }
				trilhas[part] = tr
			end
			local dt = agora - tr.tAnt
			if dt > 0.001 then
				local delta = part.Position - tr.posAnt
				local vel = delta.Magnitude / dt
				if vel > 1.5 then
					if not tr.moving then tr.inicioMov = agora end
					tr.moving = true
					tr.paradoDesde = nil
					algum = true
					if delta.Magnitude > 0.02 then
						local f = flatten(delta)
						if f.Magnitude > 0.001 then tr.dir = f.Unit end
					end
					local ult = tr.pontos[#tr.pontos]
					if not ult or (part.Position - ult).Magnitude > 0.15 then
						table.insert(tr.pontos, Vector3.new(part.Position.X, part.Position.Y + 0.03, part.Position.Z))
						if #tr.pontos > 42 then table.remove(tr.pontos, 1) end
					end
				else
					tr.moving = false
					if not tr.paradoDesde then tr.paradoDesde = agora end
				end
				tr.posAnt = part.Position
				tr.tAnt = agora
			end
		end
	end
	return algum
end
local function projetar(entry, part, dirWorld, cor, alturaY, maxLen)
	if not dirWorld then return end
	local lp = entry.felt.CFrame:PointToObjectSpace(part.Position)
	local inicio = Vector3.new(lp.X, 0, lp.Z)
	local dl3 = entry.felt.CFrame:VectorToObjectSpace(dirWorld)
	local dl = Vector3.new(dl3.X, 0, dl3.Z)
	if dl.Magnitude < 0.01 then return end
	local fim = primeiroEvento(inicio, dl.Unit, part)
	if maxLen and (fim - inicio).Magnitude > maxLen then
		fim = inicio + dl.Unit * maxLen
	end
	desenhar(paraMundo(entry, { inicio, fim }, alturaY), cor)
end

-- Controles na aba Pool do hub
local tituloPool = label(poolPage, "Sinuca", 8, 0, 302, 25, 19, purple)
tituloPool.TextXAlignment = Enum.TextXAlignment.Center
local divPool = create("Frame", poolPage, {Position = UDim2.fromOffset(48, 27), Size = UDim2.fromOffset(222, 2), BackgroundColor3 = white, BorderSizePixel = 0})
create("UIGradient", divPool, {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 180)), ColorSequenceKeypoint.new(0.5, purple), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))})})
local statusCard = create("Frame", poolPage, {Position = UDim2.fromOffset(8, 34), Size = UDim2.fromOffset(302, 38), BackgroundColor3 = Color3.fromRGB(22, 22, 30), BorderSizePixel = 0})
round(statusCard, 8)
create("UIStroke", statusCard, {Color = purple, Thickness = 1})
local statusLabel = label(statusCard, "Mesa: -", 10, 9, 282, 20, 13, white)
statusLabel.TextXAlignment = Enum.TextXAlignment.Center
local btnEnabled = button(poolPage, "Sinuca: ON", 8, 80, 302, 38)
btnEnabled.BackgroundColor3 = Color3.fromRGB(25, 100, 65)
create("UIStroke", btnEnabled, {Color = purple, Thickness = 1})
connect(btnEnabled.Activated, function()
	CONFIG.Enabled = not CONFIG.Enabled
	btnEnabled.Text = CONFIG.Enabled and "Sinuca: ON" or "Sinuca: OFF"
	btnEnabled.BackgroundColor3 = CONFIG.Enabled and Color3.fromRGB(25, 100, 65) or Color3.fromRGB(70, 30, 42)
	if not CONFIG.Enabled then esconderTudo() end
end)
local btnObjeto = button(poolPage, "Object Ball: ON", 8, 124, 302, 38)
btnObjeto.BackgroundColor3 = Color3.fromRGB(25, 100, 65)
create("UIStroke", btnObjeto, {Color = purple, Thickness = 1})
connect(btnObjeto.Activated, function()
	CONFIG.ShowObject = not CONFIG.ShowObject
	btnObjeto.Text = CONFIG.ShowObject and "Object Ball: ON" or "Object Ball: OFF"
	btnObjeto.BackgroundColor3 = CONFIG.ShowObject and Color3.fromRGB(25, 100, 65) or Color3.fromRGB(70, 30, 42)
end)
local hintPool1 = label(poolPage, "Linha so na mira (guia real do jogo estendida ate a cacapa).", 8, 170, 302, 34, 11, muted)
hintPool1.TextXAlignment = Enum.TextXAlignment.Center
hintPool1.TextWrapped = true
local hintPool2 = label(poolPage, "Branca: sua bola. Branco: bola atingida ate a cacapa.", 8, 206, 302, 34, 11, muted)
hintPool2.TextXAlignment = Enum.TextXAlignment.Center
hintPool2.TextWrapped = true

-- LOOP
local loopConn = RunService.RenderStepped:Connect(function()
	if not CONFIG.Enabled then return end
	local agora = os.clock()
	if agora - ultimaColeta >= 1 then
		ultimaColeta = agora
		mesasCache = coletarMesas()
		selecionarMesa()
		if mesaAtual then mesaAtual.bolas = coletarBolas(mesaAtual) end
		guiaPart = encontrarGuia()
	end
	if not mesaAtual or not mesaAtual.felt then esconderTudo(); return end
	local entry = mesaAtual
	local cuePart = nil
	for _, b in ipairs(entry.bolas) do
		if b.ehBranca and b.part.Parent then cuePart = b.part; break end
	end
	if not cuePart then esconderTudo(); return end
	if not poolPage.Parent then
		if loopConn then loopConn:Disconnect() end
		if pastaSeg.Parent then pastaSeg:Destroy() end
		return
	end
	if not poolPage.Visible then esconderTudo(); return end
	BALL_R = math.clamp(cuePart.Size.Y / 2, 0.1, 0.4)
	local limites = limitesCache[entry.felt]
	if not limites then
		limites = calcularLimites(entry)
		limitesCache[entry.felt] = limites
	end
	XMIN, XMAX, ZMIN, ZMAX = limites.xmin, limites.xmax, limites.zmin, limites.zmax
	bolasLocais = {}
	for _, b in ipairs(entry.bolas) do
		if b.part.Parent then
			local lp = entry.felt.CFrame:PointToObjectSpace(b.part.Position)
			table.insert(bolasLocais, { inst = b.part, pos = Vector3.new(lp.X, 0, lp.Z), model = b.model })
		end
	end
	local hx = entry.felt.Size.X / 2
	local hz = entry.felt.Size.Z / 2
	pocketsLocais = {
		Vector3.new(-hx, 0, -hz),
		Vector3.new(hx, 0, -hz),
		Vector3.new(-hx, 0, hz),
		Vector3.new(hx, 0, hz),
		Vector3.new(0, 0, -hz),
		Vector3.new(0, 0, hz),
	}
	local alturaY = cuePart.Position.Y + 0.02
	local algumMovendo = registrarMovimento(entry, agora)
	local meuTurno = detectarMinhaVez(entry)
	local statusTxt = "Mesa: " .. tostring(entry.indice or "?") .. "/" .. tostring(#mesasCache) .. (meuTurno and " - sua vez" or " - aguardando vez")
	if statusLabel.Text ~= statusTxt then statusLabel.Text = statusTxt end
	if algumMovendo then
		-- Rolando: nao desenha nada. Linha so na mira, antes da tacada.
		esconderTudo()
		return
	end

	if not meuTurno then
		local trCue0 = trilhas[cuePart]
		if trCue0 and trCue0.paradoDesde and agora - trCue0.paradoDesde > 1.5 then limparTrilhas() end
		esconderTudo()
		return
	end
	if detectandoColocacao(entry, cuePart) then esconderTudo(); return end
	local aimWorld = direcaoDaMira(cuePart)
	if not aimWorld then
		local trCue0 = trilhas[cuePart]
		if trCue0 and trCue0.paradoDesde and agora - trCue0.paradoDesde > 1.5 then limparTrilhas() end
		esconderTudo()
		return
	end
	-- MIRANDO: so geometria ate o primeiro contato (fato, nao desvio chutado)
	limparTrilhas()
	ultimoAimTempo = agora
	esconderTudo()
	local dirLocal3 = entry.felt.CFrame:VectorToObjectSpace(aimWorld)
	local dirLocal = Vector3.new(dirLocal3.X, 0, dirLocal3.Z)
	if dirLocal.Magnitude < 0.01 then return end
	dirLocal = dirLocal.Unit
	local cueLocal3 = entry.felt.CFrame:PointToObjectSpace(cuePart.Position)
	local cuePos = Vector3.new(cueLocal3.X, 0, cueLocal3.Z)
	local fimCue, hitBall = primeiroEvento(cuePos, dirLocal, cuePart)
	if hitBall then
		desenhar(paraMundo(entry, { cuePos, fimCue }, alturaY), Color3.fromRGB(255, 255, 255))
		local segGhost = segmentos[cursorSeg]
		cursorSeg = cursorSeg + 1
		if segGhost then
			local gw = entry.felt.CFrame:PointToWorldSpace(Vector3.new(fimCue.X, 0, fimCue.Z))
			segGhost.Size = Vector3.new(0.34, 0.34, 0.34)
			segGhost.CFrame = CFrame.new(Vector3.new(gw.X, alturaY, gw.Z))
			segGhost.Color = Color3.fromRGB(255, 255, 255)
			segGhost.Transparency = 0.3
				tudoEscondido = false
		end
		local nGhost = hitBall.pos - fimCue
		if nGhost.Magnitude > 0.001 then
			nGhost = nGhost.Unit
			local tang = dirLocal - nGhost * dirLocal:Dot(nGhost)
			if tang.Magnitude >= 0.08 then
				local stubDir = tang.Unit
				local fimStub = primeiroEvento(fimCue, stubDir, hitBall.inst)
				if (fimStub - fimCue).Magnitude > CONFIG.CueStubLen then
					fimStub = fimCue + stubDir * CONFIG.CueStubLen
				end
				desenhar(paraMundo(entry, { fimCue, fimStub }, alturaY), Color3.fromRGB(255, 255, 255))
			end
		end
		if CONFIG.ShowObject then
			local n = hitBall.pos - fimCue
			if n.Magnitude > 0.001 then
				local fimAlvo, _h, tipoAlvo = primeiroEvento(hitBall.pos, n.Unit, hitBall.inst)
				desenhar(paraMundo(entry, { hitBall.pos, fimAlvo }, alturaY), Color3.fromRGB(255, 255, 255))
			end
		end
	else
		-- Sem bola na mira: trajetoria completa da branca com rebotes (como na referencia)
		local pontosCue = estender(cuePos, dirLocal, cuePart)
		desenhar(paraMundo(entry, pontosCue, alturaY), Color3.fromRGB(255, 255, 255))
	end

end)



env.PhantomPoolConfig = {
	get = function()
		return { Enabled = CONFIG.Enabled, ShowObject = CONFIG.ShowObject }
	end,
	set = function(cfg)
		if type(cfg) ~= "table" then return end
		if type(cfg.Enabled) == "boolean" then
			CONFIG.Enabled = cfg.Enabled
			btnEnabled.Text = CONFIG.Enabled and "Sinuca: ON" or "Sinuca: OFF"
			btnEnabled.BackgroundColor3 = CONFIG.Enabled and Color3.fromRGB(25, 100, 65) or Color3.fromRGB(70, 30, 42)
			if not CONFIG.Enabled then esconderTudo() end
		end
		if type(cfg.ShowObject) == "boolean" then
			CONFIG.ShowObject = cfg.ShowObject
			btnObjeto.Text = CONFIG.ShowObject and "Object Ball: ON" or "Object Ball: OFF"
			btnObjeto.BackgroundColor3 = CONFIG.ShowObject and Color3.fromRGB(25, 100, 65) or Color3.fromRGB(70, 30, 42)
		end
	end,
}
env.PhantomPoolCleanup = function()
	if loopConn then loopConn:Disconnect() end
	if pastaSeg.Parent then pastaSeg:Destroy() end
	env.PhantomPoolCleanup = nil
end
end)()

;(function()
print("[load] Easter") -- v38 diag
local easterPage = frame:FindFirstChild("EasterEggsPage")
if not easterPage then return end
if env.PhantomEasterCleanup then pcall(env.PhantomEasterCleanup) end
-- Easter Eggs ESP: contorno + nome sobre o item (comeca desligado)
local ligado = false
local ligadoImpostor = false
local ligadoBaterias = false
local destruido = false
local objetos = {}
local notifLigado = false
local vistos = { death = {}, impostor = {}, baterias = {} }
local jaViu = {}
local function removerItem(inst)
    local hl = inst:FindFirstChild("EasterESP_Highlight")
    if hl then hl:Destroy() end
    local bb = inst:FindFirstChild("EasterESP_Billboard")
    if bb then bb:Destroy() end
end
local function removerTudo()
    for inst in pairs(objetos) do
        removerItem(inst)
        objetos[inst] = nil
    end
end
local function removerChave(chave)
    local lista = {}
    for inst, k in pairs(objetos) do
        if k == chave then table.insert(lista, inst) end
    end
    for _, inst in ipairs(lista) do
        removerItem(inst)
        objetos[inst] = nil
    end
end
local function itemVisivel(inst)
    if inst:IsA("BasePart") then
        return inst.Transparency < 0.9
    end
    for _, d in ipairs(inst:GetDescendants()) do
        if d:IsA("BasePart") and d.Transparency < 0.9 then
            return true
        end
    end
    return false
end
local function filtrarVisiveis(lista)
    local filtrados = {}
    for _, inst in ipairs(lista) do
        if itemVisivel(inst) then table.insert(filtrados, inst) end
    end
    return filtrados
end
local function procurar()
    local achados = {}
    local mapa = workspace:FindFirstChild("Map")
    local casa = mapa and mapa:FindFirstChild("House")
    local casa2 = casa and casa:FindFirstChild("House")
    local subsolo = casa2 and casa2:FindFirstChild("Basement 1")
    local estante = subsolo and subsolo:FindFirstChild("Bookshelf")
    local interativo = estante and estante:FindFirstChild("INTERACTIVE")
    local livro = interativo and interativo:FindFirstChild("Death Book")
    if livro then
        table.insert(achados, livro)
        return achados
    end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d.Name == "Death Book" then table.insert(achados, d) end
    end
    return achados
end
local function procurarImpostor()
    local achados = {}
    local vistosImp = {}
    local function adicionar(inst)
        if inst and not vistosImp[inst] then
            vistosImp[inst] = true
            table.insert(achados, inst)
        end
    end
    local mapa = workspace:FindFirstChild("Map")
    local casa = mapa and mapa:FindFirstChild("House")
    local casa2 = casa and casa:FindFirstChild("House")
    local subsolo = casa2 and casa2:FindFirstChild("Basement 2")
    local nostalgic = subsolo and subsolo:FindFirstChild("Nostalgic Things 1")
    local interativo = nostalgic and nostalgic:FindFirstChild("INTERACTIVE")
    adicionar(interativo and interativo:FindFirstChild("Impostor Mask"))
    local pastaEggs = mapa and mapa:FindFirstChild("Easter Eggs")
    if pastaEggs then
        for _, d in ipairs(pastaEggs:GetDescendants()) do
            if d.Name == "Impostor Mask" then adicionar(d) end
        end
    end
    if #achados == 0 then
        for _, d in ipairs(workspace:GetDescendants()) do
            if d.Name == "Impostor Mask" then adicionar(d) end
        end
    end
    return achados
end
local function procurarBaterias()
    local achados = {}
    local mapa = workspace:FindFirstChild("Map")
    local casa = mapa and mapa:FindFirstChild("House")
    local casa2 = casa and casa:FindFirstChild("House")
    local subsolo = casa2 and casa2:FindFirstChild("Basement 2")
    local nostalgic = subsolo and subsolo:FindFirstChild("Nostalgic Things 1")
    local interativo = nostalgic and nostalgic:FindFirstChild("INTERACTIVE")
    local baterias = interativo and interativo:FindFirstChild("Batteries")
    if baterias then
        for _, filho in ipairs(baterias:GetChildren()) do
            if filho.Name == "Battery" then table.insert(achados, filho) end
        end
        if #achados > 0 then return achados end
    end
    for _, d in ipairs(workspace:GetDescendants()) do
        if d.Name == "Battery" then
            local no = d.Parent
            local nivel = 0
            while no and nivel < 5 do
                if no.Name == "Batteries" then table.insert(achados, d) break end
                no = no.Parent
                nivel = nivel + 1
            end
        end
    end
    return achados
end
local function aplicarItem(inst, nomeExibido, chave)
    if not itemVisivel(inst) then
        if objetos[inst] then
            removerItem(inst)
            objetos[inst] = nil
        end
        return
    end
    if objetos[inst] then
        local hlEx = inst:FindFirstChild("EasterESP_Highlight")
        local bbEx = inst:FindFirstChild("EasterESP_Billboard")
        if hlEx and (not nomeExibido or bbEx) then
            return
        end
        removerItem(inst)
        objetos[inst] = nil
    end
    local hl = Instance.new("Highlight")
    hl.Name = "EasterESP_Highlight"
    hl.Adornee = inst
    hl.FillColor = Color3.fromRGB(255, 105, 180)
    hl.OutlineColor = Color3.fromRGB(255, 105, 180)
    hl.FillTransparency = 0.5
    hl.OutlineTransparency = 0
    hl.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    hl.Enabled = true
    hl.Parent = inst
    if nomeExibido then
    local bb = Instance.new("BillboardGui")
    bb.Name = "EasterESP_Billboard"
    bb.Adornee = inst
    bb.Size = UDim2.fromOffset(180, 44)
    bb.StudsOffset = Vector3.new(0, 2, 0)
    bb.AlwaysOnTop = true
    bb.MaxDistance = 1000
    bb.Parent = inst
    local txt = Instance.new("TextLabel")
    txt.Name = "Nome"
    txt.Size = UDim2.new(1, 0, 1, 0)
    txt.BackgroundTransparency = 1
    txt.Text = nomeExibido
    txt.TextSize = 16
    txt.Font = Enum.Font.GothamBold
    txt.TextColor3 = Color3.fromRGB(255, 105, 180)
    txt.TextStrokeTransparency = 0
    txt.TextXAlignment = Enum.TextXAlignment.Center
    txt.Parent = bb
    end
    objetos[inst] = chave
end
local notifContainer = Instance.new("Frame")
notifContainer.Name = "EasterSpawnNotifs"
notifContainer.Size = UDim2.fromOffset(260, 240)
notifContainer.Position = UDim2.new(0, 12, 0, 90)
notifContainer.BackgroundTransparency = 1
notifContainer.Parent = gui
local layoutNotif = Instance.new("UIListLayout")
layoutNotif.SortOrder = Enum.SortOrder.LayoutOrder
layoutNotif.Padding = UDim.new(0, 6)
layoutNotif.HorizontalAlignment = Enum.HorizontalAlignment.Left
layoutNotif.Parent = notifContainer
local function notificar(nome)
    if not notifContainer.Parent then return end
    local frameN = Instance.new("Frame")
    frameN.Name = "SpawnNotif"
    frameN.Size = UDim2.fromOffset(250, 38)
    frameN.BackgroundTransparency = 0.25
    frameN.BorderSizePixel = 0
    frameN.LayoutOrder = math.floor(os.clock() * 1000) % 1000000
    frameN.Parent = notifContainer
    Instance.new("UICorner", frameN).CornerRadius = UDim.new(0, 8)
    local strokeN = Instance.new("UIStroke")
    strokeN.Thickness = 2
    strokeN.Parent = frameN
    local txtN = Instance.new("TextLabel")
    txtN.Size = UDim2.new(1, -16, 1, 0)
    txtN.Position = UDim2.fromOffset(8, 0)
    txtN.BackgroundTransparency = 1
    txtN.Text = "🟢 Spawnou: " .. nome
    txtN.Font = Enum.Font.GothamBold
    txtN.TextSize = 16
    txtN.TextXAlignment = Enum.TextXAlignment.Left
    txtN.Parent = frameN
    task.spawn(function()
        local t0 = os.clock()
        while frameN.Parent and os.clock() - t0 < 4.5 do
            local hue = (os.clock() * 0.6) % 1
            local cor = Color3.fromHSV(hue, 1, 1)
            txtN.TextColor3 = cor
            strokeN.Color = cor
            task.wait(0.03)
        end
        if frameN.Parent then
            pcall(function()
                TweenService:Create(frameN, TweenInfo.new(0.4), {BackgroundTransparency = 1}):Play()
                TweenService:Create(txtN, TweenInfo.new(0.4), {TextTransparency = 1}):Play()
                TweenService:Create(strokeN, TweenInfo.new(0.4), {Transparency = 1}):Play()
            end)
            task.wait(0.45)
            if frameN.Parent then frameN:Destroy() end
        end
    end)
end
local function verificarSpawn(chave, achados, nome)
    local atuais = {}
    for _, inst in ipairs(achados) do atuais[inst] = true end
    if notifLigado and jaViu[chave] then
        for inst in pairs(atuais) do
            if not vistos[chave][inst] then
                notificar(nome)
                break
            end
        end
    end
    vistos[chave] = atuais
    jaViu[chave] = true
end
label(easterPage, "Item Spawn", 8, 0, 302, 25, 19, white)
label(easterPage, "Itens escondidos pelo mapa", 8, 26, 302, 20, 11, purple)
local setSwitchDeathNote = nil
local function criarSwitchEaster(texto, y, callback, destinoTp)
    local row = create("Frame", easterPage, {Position = UDim2.fromOffset(8, y), Size = UDim2.fromOffset(302, 32), BackgroundColor3 = Color3.fromRGB(28, 28, 37), BorderSizePixel = 0})
    round(row, 7)
    label(row, texto, 10, 0, destinoTp and 185 or 230, 32, 12, white)
    local btn = button(row, "", 248, 5, 44, 22)
    round(btn, 11)
    local knob = create("Frame", btn, {Size = UDim2.fromOffset(16, 16), BackgroundColor3 = white, BorderSizePixel = 0})
    round(knob, 8)
    if destinoTp then
        local btnTp = button(row, "tp", 196, 4, 34, 24)
        btnTp.TextSize = 12
        btnTp.BackgroundColor3 = purple
        btnTp.TextColor3 = white
        round(btnTp, 6)
        create("UIStroke", btnTp, {Color = Color3.fromRGB(255, 160, 220), Thickness = 1})
        connect(btnTp.MouseEnter, function()
            btnTp.BackgroundColor3 = Color3.fromRGB(175, 120, 255)
        end)
        connect(btnTp.MouseLeave, function()
            btnTp.BackgroundColor3 = purple
        end)
        local tpIndice = 0
        connect(btnTp.Activated, function()
            local charTp = player.Character
            local rootTp = charTp and charTp:FindFirstChild("HumanoidRootPart")
            if rootTp then
                local destinoFinal = destinoTp
                if type(destinoTp) == "table" then
                    tpIndice = (tpIndice % #destinoTp) + 1
                    destinoFinal = destinoTp[tpIndice]
                end
                rootTp.CFrame = CFrame.new(destinoFinal)
                rootTp.AssemblyLinearVelocity = Vector3.zero
            end
        end)
    end
    local estado = false
    local function refresh()
        btn.BackgroundColor3 = estado and purple or Color3.fromRGB(55, 55, 65)
        knob.Position = UDim2.fromOffset(estado and 25 or 3, 3)
    end
    connect(btn.Activated, function()
        estado = not estado
        refresh()
        callback(estado)
    end)
    refresh()
    return function(novoEstado)
        estado = novoEstado == true
        refresh()
    end
end
setSwitchDeathNote = criarSwitchEaster("Death Note", 52, function(state)
    ligado = state
    if ligado then
        for _, inst in ipairs(procurar()) do aplicarItem(inst, "Death Note", "death") end
    else
        removerChave("death")
    end
end, Vector3.new(5360, 237, -331))
local setSwitchImpostor = criarSwitchEaster("Impostor Mask", 92, function(state)
    ligadoImpostor = state
    if ligadoImpostor then
        for _, inst in ipairs(procurarImpostor()) do aplicarItem(inst, "Impostor Mask", "impostor") end
    else
        removerChave("impostor")
    end
end, {Vector3.new(5365, 237, -296), Vector3.new(5292, 186, 67), Vector3.new(4785, -12, -109)})
local setSwitchBaterias = criarSwitchEaster("Baterias", 132, function(state)
    ligadoBaterias = state
    if ligadoBaterias then
        for iBat, inst in ipairs(procurarBaterias()) do aplicarItem(inst, iBat == 1 and "Baterias" or nil, "baterias") end
    else
        removerChave("baterias")
    end
end, Vector3.new(5368, 237, -298))
local setSwitchNotifSpawn = criarSwitchEaster("Notificação Spawn", 172, function(state)
    notifLigado = state
end)
local hintEaster = label(easterPage, "Death Note: Basement 1. Impostor Mask e Baterias: Basement 2, Nostalgic Things 1.", 8, 212, 302, 40, 11, muted)
hintEaster.TextWrapped = true
task.spawn(function()
    local ultimoScanEaster = 0
    while not destruido do
        task.wait(1)
        if destruido then break end
        if ligado or ligadoImpostor or ligadoBaterias or notifLigado then
            pcall(function()
                if os.clock() - ultimoScanEaster > 2.5 then
                    jaViu = {}
                end
                ultimoScanEaster = os.clock()
                local vivos = {}
                local achadosDeath = filtrarVisiveis(procurar())
                verificarSpawn("death", achadosDeath, "Death Note")
                if ligado then
                    for _, inst in ipairs(achadosDeath) do
                        vivos[inst] = true
                        aplicarItem(inst, "Death Note", "death")
                    end
                end
                local achadosImp = filtrarVisiveis(procurarImpostor())
                verificarSpawn("impostor", achadosImp, "Impostor Mask")
                if ligadoImpostor then
                    for _, inst in ipairs(achadosImp) do
                        vivos[inst] = true
                        aplicarItem(inst, "Impostor Mask", "impostor")
                    end
                end
                local achadosBat = filtrarVisiveis(procurarBaterias())
                verificarSpawn("baterias", achadosBat, "Baterias")
                if ligadoBaterias then
                    for iBat, inst in ipairs(achadosBat) do
                        vivos[inst] = true
                        aplicarItem(inst, iBat == 1 and "Baterias" or nil, "baterias")
                    end
                end
                for inst in pairs(objetos) do
                    if not vivos[inst] then
                        removerItem(inst)
                        objetos[inst] = nil
                    end
                end
            end)
        end
    end
end)
env.PhantomEasterCleanup = function()
    destruido = true
    ligado = false
    ligadoImpostor = false
    ligadoBaterias = false
    notifLigado = false
    removerTudo()
    if notifContainer.Parent then notifContainer:Destroy() end
    env.PhantomEasterCleanup = nil
end
env.EasterConfig = {
    get = function() return { DeathNote = ligado, ImpostorMask = ligadoImpostor, Baterias = ligadoBaterias, NotifSpawn = notifLigado } end,
    set = function(cfg)
        if type(cfg) ~= "table" then return end
        if type(cfg.DeathNote) == "boolean" then
            ligado = cfg.DeathNote
            if setSwitchDeathNote then setSwitchDeathNote(ligado) end
            if ligado then
                for _, inst in ipairs(procurar()) do aplicarItem(inst, "Death Note", "death") end
            else
                removerChave("death")
            end
        end
        if type(cfg.ImpostorMask) == "boolean" then
            ligadoImpostor = cfg.ImpostorMask
            if setSwitchImpostor then setSwitchImpostor(ligadoImpostor) end
            if ligadoImpostor then
                for _, inst in ipairs(procurarImpostor()) do aplicarItem(inst, "Impostor Mask", "impostor") end
            else
                removerChave("impostor")
            end
        end
        if type(cfg.Baterias) == "boolean" then
            ligadoBaterias = cfg.Baterias
            if setSwitchBaterias then setSwitchBaterias(ligadoBaterias) end
            if ligadoBaterias then
                for iBat, inst in ipairs(procurarBaterias()) do aplicarItem(inst, iBat == 1 and "Baterias" or nil, "baterias") end
            else
                removerChave("baterias")
            end
        end
        if type(cfg.NotifSpawn) == "boolean" then
            notifLigado = cfg.NotifSpawn
            if setSwitchNotifSpawn then setSwitchNotifSpawn(notifLigado) end
        end
    end,
}
end)()

;(function()
local welcomePage = frame:FindFirstChild("WelcomePage")
print("[load] Welcome") -- v38 diag
if not welcomePage then return end
-- Boas-vindas: mensagem centralizada, gradiente e caixa de features
local tituloW = label(welcomePage, "👋 Bem-vindo ao Phantom Hub", 8, 0, 302, 28, 20, purple)
tituloW.TextXAlignment = Enum.TextXAlignment.Center
local subW = label(welcomePage, "Phantom Hub • PERFORMANCE EDITION", 8, 30, 302, 18, 11, muted)
subW.TextXAlignment = Enum.TextXAlignment.Center
local divisoria = create("Frame", welcomePage, {Position = UDim2.fromOffset(48, 52), Size = UDim2.fromOffset(222, 3), BackgroundColor3 = white, BorderSizePixel = 0})
round(divisoria, 2)
create("UIGradient", divisoria, {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 180)), ColorSequenceKeypoint.new(0.5, purple), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))})})
local msg1 = label(welcomePage, "Obrigado por usar o Phantom Hub! 💜", 8, 62, 302, 22, 14, white)
msg1.TextXAlignment = Enum.TextXAlignment.Center
local msg2 = label(welcomePage, "Use com moderação.", 8, 86, 302, 24, 17, purple)
msg2.TextXAlignment = Enum.TextXAlignment.Center
msg2.Font = Enum.Font.GothamBold
local msg3 = label(welcomePage, "Não me responsabilizo por mal uso do script pelo usuário.", 16, 112, 286, 32, 12, muted)
msg3.TextXAlignment = Enum.TextXAlignment.Center
msg3.TextWrapped = true
local msg4 = label(welcomePage, "Use por sua conta e risco.", 8, 146, 302, 20, 12, Color3.fromRGB(255, 120, 120))
msg4.TextXAlignment = Enum.TextXAlignment.Center
local caixaW = create("Frame", welcomePage, {Position = UDim2.fromOffset(8, 172), Size = UDim2.fromOffset(302, 40), BackgroundColor3 = Color3.fromRGB(25, 25, 35), BorderSizePixel = 0})
round(caixaW, 8)
create("UIStroke", caixaW, {Color = purple, Thickness = 1})
local featW = label(caixaW, "🏀 Auto Grab • 🖌 Auto Pincel • 🎱 Item Spawn\n❌ Jogo da Velha • 🐍 Snake • 🐤 Flappy Bird\n🎯 Aim Lock • 🛡 Esp Admin", 4, 2, 294, 36, 11, white)
featW.TextXAlignment = Enum.TextXAlignment.Center
featW.TextWrapped = true
local btnComecar = button(welcomePage, "▶ Começar a usar", 8, 218, 302, 30)
btnComecar.BackgroundColor3 = purple
btnComecar.TextSize = 14
connect(btnComecar.Activated, function()
    local estavaEscondida = not sidebar.Visible
    env.PhantomWelcomeIntro = false
    if estavaEscondida then
        sidebar.Visible = true
        sidebar.Position = UDim2.fromOffset(-142, 52)
        TweenService:Create(sidebar, TweenInfo.new(0.35, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {Position = UDim2.fromOffset(10, 52)}):Play()
    end
    env.PhantomSelectTab(1)
end)
end)()

-- CONFIG (criar/salvar/auto load/auto safe) - aba Configuracoes
do
	local HS = game:GetService("HttpService")
	local CONFIG_PATH = "PhantomHub_Config.json"
local PASTA_CFG = "PhantomHub_Configs"
local ULTIMA_CFG_PATH = "PhantomHub_LastConfig.txt"
local function sanitizarNome(nome)
	nome = tostring(nome or ""):gsub("[^%w%-_ ]", ""):gsub("^%s+", ""):gsub("%s+$", ""):gsub(" ", "_")
	if nome == "" then nome = "padrao" end
	return nome
end
local function garantirPasta()
	if type(makefolder) == "function" then
		pcall(makefolder, PASTA_CFG)
	end
	if type(foldercreate) == "function" then
		pcall(foldercreate, PASTA_CFG)
	end
end
local function caminhoConfig(nome)
	return PASTA_CFG .. "/" .. sanitizarNome(nome) .. ".json"
end
local function salvarUltima(nome)
	if type(writefile) == "function" then
		pcall(writefile, ULTIMA_CFG_PATH, sanitizarNome(nome))
	end
end
local function lerUltima()
	if type(readfile) == "function" then
		local ok, txt = pcall(readfile, ULTIMA_CFG_PATH)
		if ok and txt and txt ~= "" then
			return sanitizarNome(txt)
		end
	end
	return "padrao"
end
local nomeAtualCfg = lerUltima()
local cfgBox
	local cfgState = { AutoSafe = false, AutoLoad = false }
	local autoLoadNome = ""
	local atualizarListaConfigs

	local function escreverArquivo(dados, nome)
		if type(writefile) ~= "function" then
			print("[CFG] writefile indisponivel neste executor")
			return false
		end
		garantirPasta()
		local okE, encoded = pcall(function() return HS:JSONEncode(dados) end)
		if not okE then
			print("[CFG] JSONEncode falhou: " .. tostring(encoded))
			return false
		end
		local ok = pcall(writefile, caminhoConfig(nome), encoded)
		if not ok then print("[CFG] writefile falhou em " .. caminhoConfig(nome)) end
		return ok
	end

	local function lerArquivo(nome)
		if type(readfile) ~= "function" then return nil end
		local ok, txt = pcall(readfile, caminhoConfig(nome))
		if not ok or not txt then return nil end
		local ok2, dados = pcall(function() return HS:JSONDecode(txt) end)
		if ok2 then return dados end
		return nil
	end

	local function arquivoExiste(nome)
		if type(isfile) == "function" then
			local ok, v = pcall(isfile, caminhoConfig(nome))
			if ok then return v == true end
		end
		return lerArquivo(nome) ~= nil
	end

	local refreshAutoLoad, refreshAutoSafe, refreshAfkClick -- v111: refresh do switch AFK

	local function refreshCfgButtons()
		if refreshAutoLoad then refreshAutoLoad(cfgState.AutoLoad) end
		if refreshAutoSafe then refreshAutoSafe(cfgState.AutoSafe) end
	end

	local function coletar()
		local cfg = { AutoSafe = cfgState.AutoSafe, AutoLoad = cfgState.AutoLoad, Name = nomeAtualCfg, Values = {} }
		cfg.Values.HubBindKey = S.bindKey.Name
		cfg.Values.AfkClick = env.PhantomAfkOn == true -- v111: persiste nas configs
		cfg.Values.AutoGrab = {
			Enabled = S.enabled, ShowCircle = S.showCircle, ShowHighlight = S.showHighlight,
			AdaptivePing = S.adaptivePing, Anticipation = S.anticipation, NoCooldown = env.PhantomNoCooldown == true, ThrowBack = env.PhantomThrowBack == true
		}
		if env.YangVelhaConfig then cfg.Values.Velha = env.YangVelhaConfig.get() end
		if env.YangBirdConfig then cfg.Values.Bird = env.YangBirdConfig.get() end
		if env.YangSnakeConfig then cfg.Values.Snake = env.YangSnakeConfig.get() end
		if env.YangAimConfig then cfg.Values.Aim = env.YangAimConfig.get() end
		if env.YangSpreadConfig then cfg.Values.Spread = env.YangSpreadConfig.get() end
		if env.YangAdminConfig then cfg.Values.Admin = env.YangAdminConfig.get() end
		if env.YangPincelConfig then cfg.Values.Pincel = env.YangPincelConfig.get() end
		if env.PhantomPoolConfig then cfg.Values.Pool = env.PhantomPoolConfig.get() end
		if env.EasterConfig then cfg.Values.Easter = env.EasterConfig.get() end
		return cfg
	end

	local function aplicar(cfg)
		if type(cfg) ~= "table" then return end
		cfgState.AutoSafe = cfg.AutoSafe == true
		cfgState.AutoLoad = cfg.AutoLoad == true
		local _an = (type(cfg.Name) == "string" and cfg.Name ~= "") and sanitizarNome(cfg.Name) or nomeAtualCfg
		autoLoadNome = (cfg.AutoLoad == true) and _an or ""
		if type(cfg.Name) == "string" and cfg.Name ~= "" then
			nomeAtualCfg = sanitizarNome(cfg.Name)
			if cfgBox then cfgBox.Text = nomeAtualCfg end
		end
		local v = cfg.Values
		if type(v) == "table" then
			if type(v.HubBindKey) == "string" then
				local kc = Enum.KeyCode[v.HubBindKey]
				if kc then S.bindKey = kc; if S.bindButton then S.bindButton.Text = S.bindKey.Name end end
			end
			if type(v.AfkClick) == "boolean" then -- v111
				env.PhantomAfkOn = v.AfkClick
				if env.PhantomAfkSwitch then env.PhantomAfkSwitch(v.AfkClick) end -- v112: atualiza o botao AFK
			end
			if type(v.AutoGrab) == "table" then
				local ag = v.AutoGrab
				if type(ag.Anticipation) == "number" then
					S.anticipation = math.clamp(ag.Anticipation, 0.1, 0.8)
					S.timing.Text = string.format("%d ms", math.round(S.anticipation * 1000))
				end
				S.showCircle = ag.ShowCircle == true
				S.showHighlight = ag.ShowHighlight == true
				S.adaptivePing = ag.AdaptivePing == true
				if type(ag.NoCooldown) == "boolean" then
					env.PhantomNoCooldown = ag.NoCooldown
					if env.PhantomNoCooldownSwitch then env.PhantomNoCooldownSwitch(env.PhantomNoCooldown) end
				end
				if type(ag.ThrowBack) == "boolean" then
					env.PhantomThrowBack = ag.ThrowBack
					if env.PhantomThrowBackSwitch then env.PhantomThrowBackSwitch(env.PhantomThrowBack) end
				end
				for objH, hl in pairs(S.highlights) do if hl.Parent then hl.Enabled = S.showHighlight else S.highlights[objH] = nil end end
				if type(ag.Enabled) == "boolean" and ag.Enabled ~= S.enabled then
					S.enabled = ag.Enabled
					S.toggle.Text = S.enabled and "AUTO GRAB — ON" or "AUTO GRAB — OFF"
					S.toggle.BackgroundColor3 = S.enabled and Color3.fromRGB(25, 100, 65) or Color3.fromRGB(70, 30, 42)
					S.pingLabel.Visible = S.enabled
					S.effectiveLabel.Visible = S.enabled
				end
			end
			if env.YangVelhaConfig and v.Velha then pcall(env.YangVelhaConfig.set, v.Velha) end
			if env.YangBirdConfig and v.Bird then pcall(env.YangBirdConfig.set, v.Bird) end
			if env.YangSnakeConfig and v.Snake then pcall(env.YangSnakeConfig.set, v.Snake) end
			if env.YangAimConfig and v.Aim then pcall(env.YangAimConfig.set, v.Aim) end
			if env.YangSpreadConfig and v.Spread then pcall(env.YangSpreadConfig.set, v.Spread) end
			if env.YangAdminConfig and v.Admin then pcall(env.YangAdminConfig.set, v.Admin) end
			if env.YangPincelConfig and v.Pincel then pcall(env.YangPincelConfig.set, v.Pincel) end
			if env.PhantomPoolConfig and v.Pool then pcall(env.PhantomPoolConfig.set, v.Pool) end
			if env.EasterConfig and v.Easter then pcall(env.EasterConfig.set, v.Easter) end
		end
		refreshCfgButtons()
	end

	local function salvar(motivo)
		local ok = escreverArquivo(coletar(), nomeAtualCfg)
		if ok then
			salvarUltima(nomeAtualCfg)
			print("[CFG] salva: " .. nomeAtualCfg .. " (" .. tostring(motivo) .. ")")
			if atualizarListaConfigs then atualizarListaConfigs() end
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG salva: " .. nomeAtualCfg .. " (" .. tostring(motivo) .. ")", green) end
		else
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG: nao foi possivel salvar", red) end
		end
		return ok
	end

	local function salvarFlags()
		local dados = lerArquivo(nomeAtualCfg)
		if type(dados) ~= "table" then dados = coletar() end
		dados.AutoSafe = cfgState.AutoSafe
		dados.AutoLoad = cfgState.AutoLoad
		dados.Name = nomeAtualCfg
		escreverArquivo(dados, nomeAtualCfg)
		salvarUltima(nomeAtualCfg)
			if atualizarListaConfigs then atualizarListaConfigs() end
	end

	env.PhantomConfigSave = function(motivo)
		if cfgState.AutoSafe then return salvar(motivo) end
		return false
	end

	label(S.settingsPage, "Configuração (CFG)", 8, 282, 302, 22, 13, white) -- v113
	label(S.settingsPage, "Nome, criar, salvar e carregar", 8, 304, 302, 18, 11, muted) -- v113

	cfgBox = create("TextBox", S.settingsPage, {
		Position = UDim2.fromOffset(8, 326), -- v113
		Size = UDim2.fromOffset(302, 34),
		BackgroundColor3 = Color3.fromRGB(28, 28, 37),
		BorderSizePixel = 0,
		Text = nomeAtualCfg,
		PlaceholderText = "Digite o nome da config...",
		Font = Enum.Font.GothamMedium,
		TextSize = 13,
		TextColor3 = white,
		PlaceholderColor3 = muted,
		TextXAlignment = Enum.TextXAlignment.Left,
		ClearTextOnFocus = false
	})
	round(cfgBox, 8)
	create("UIStroke", cfgBox, { Color = purple, Thickness = 1 })
	create("UIPadding", cfgBox, { PaddingLeft = UDim.new(0, 10) })

	local function nomePeloTextbox()
		local digitado = cfgBox.Text:gsub("^%s+", ""):gsub("%s+$", "")
		if digitado ~= "" then
			nomeAtualCfg = sanitizarNome(digitado)
			cfgBox.Text = nomeAtualCfg
		end
		return nomeAtualCfg
	end

	local btnCriar = button(S.settingsPage, "Criar", 8, 368, 71, 32) -- v113
	btnCriar.TextSize = 12
	connect(btnCriar.Activated, function()
		local nome = nomePeloTextbox()
		if arquivoExiste(nome) then
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG ja existe: " .. nome .. " (use Salvar)", Color3.fromRGB(255, 190, 70)) end
			return
		end
		cfgState.AutoLoad = true
		refreshCfgButtons()
		if escreverArquivo(coletar(), nome) then
			autoLoadNome = nome
			salvarUltima(nome)
			if atualizarListaConfigs then atualizarListaConfigs() end
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG criada: " .. nome, green) end
		else
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG: erro ao criar (executor sem writefile?)", red) end
		end
	end)

	local btnSalvar = button(S.settingsPage, "Salvar", 85, 368, 71, 32) -- v113
	btnSalvar.TextSize = 12
	connect(btnSalvar.Activated, function()
		nomePeloTextbox()
		cfgState.AutoLoad = true
		autoLoadNome = nomeAtualCfg
		refreshCfgButtons()
		salvar("manual")
	end)

	local btnCarregar = button(S.settingsPage, "Carregar", 162, 368, 71, 32) -- v113
	btnCarregar.TextSize = 12
	connect(btnCarregar.Activated, function()
		local nome = nomePeloTextbox()
		local dados = lerArquivo(nome)
		if dados then
			aplicar(dados)
			salvarUltima(nome)
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG carregada: " .. nome, green) end
		else
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG nao encontrada: " .. nome, red) end
		end
	end)

local btnApagar = button(S.settingsPage, "Apagar", 239, 368, 71, 32) -- v113
	btnApagar.TextSize = 12
	connect(btnApagar.Activated, function()
		local nome = nomePeloTextbox()
		if not arquivoExiste(nome) then
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG nao encontrada: " .. nome, red) end
			return
		end
		local ok = false
		if type(delfile) == "function" then ok = pcall(delfile, caminhoConfig(nome)) end
		if ok then
			if atualizarListaConfigs then atualizarListaConfigs() end
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG apagada: " .. nome, green) end
			print("[CFG] apagada: " .. nome)
		else
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG: erro ao apagar (executor sem delfile?)", red) end
			print("[CFG] delfile falhou em " .. caminhoConfig(nome))
		end
	end)

	label(S.settingsPage, "Configs salvas:", 8, 408, 302, 18, 11, muted) -- v113
	local listFrame = create("ScrollingFrame", S.settingsPage, {
		Position = UDim2.fromOffset(8, 432), -- v113
		Size = UDim2.fromOffset(302, 90),
		BackgroundColor3 = Color3.fromRGB(22, 22, 30),
		BorderSizePixel = 0,
		ScrollBarThickness = 4,
		CanvasSize = UDim2.fromOffset(0, 0),
		AutomaticCanvasSize = Enum.AutomaticSize.Y
	})
	round(listFrame, 7)
	create("UIListLayout", listFrame, { SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0, 4) })
	create("UIPadding", listFrame, { PaddingTop = UDim.new(0, 4), PaddingLeft = UDim.new(0, 4), PaddingRight = UDim.new(0, 4), PaddingBottom = UDim.new(0, 4) })

	atualizarListaConfigs = function()
		for _, filho in ipairs(listFrame:GetChildren()) do
			if filho:IsA("GuiObject") then filho:Destroy() end
		end
		local nomes = {}
		if type(listfiles) == "function" then
			garantirPasta()
			local ok, arquivos = pcall(listfiles, PASTA_CFG)
			if ok and type(arquivos) == "table" then
				for _, arq in ipairs(arquivos) do
					local nome = tostring(arq):match("([^/\\]+)%.json$")
					if nome then table.insert(nomes, sanitizarNome(nome)) end
				end
			end
		end
		table.sort(nomes)
		if #nomes == 0 then
			local vazio = label(listFrame, "Nenhuma config salva ainda", 4, 0, 290, 28, 11, muted)
			vazio.LayoutOrder = 1
		else
			for i, nomeCfg in ipairs(nomes) do
				local item = button(listFrame, nomeCfg, 0, 0, 290, 28)
				item.LayoutOrder = i
				item.BackgroundColor3 = (nomeCfg == autoLoadNome) and purple or Color3.fromRGB(30, 30, 40)
				item.TextXAlignment = Enum.TextXAlignment.Left
				connect(item.Activated, function()
					nomeAtualCfg = nomeCfg
					cfgBox.Text = nomeAtualCfg
					local dados = lerArquivo(nomeAtualCfg)
					if dados then
						aplicar(dados)
						salvarUltima(nomeAtualCfg)
						if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG carregada: " .. nomeAtualCfg, green) end
					else
						if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG nao encontrada: " .. nomeAtualCfg, red) end
					end
				end)
			end
		end
	end
	atualizarListaConfigs()

	local function criarSwitchCfg(texto, y, inicial, callback)
		local row = create("Frame", S.settingsPage, {
			Position = UDim2.fromOffset(8, y),
			Size = UDim2.fromOffset(302, 32),
			BackgroundColor3 = Color3.fromRGB(28, 28, 37),
			BorderSizePixel = 0
		})
		round(row, 7)
		label(row, texto, 10, 0, 230, 32, 12, white)
		local btn = button(row, "", 248, 5, 44, 22)
		round(btn, 11)
		local knob = create("Frame", btn, {
			Size = UDim2.fromOffset(16, 16),
			BackgroundColor3 = white,
			BorderSizePixel = 0
		})
		round(knob, 8)
		local estado = inicial
		local function refresh()
			btn.BackgroundColor3 = estado and purple or Color3.fromRGB(55, 55, 65)
			knob.Position = UDim2.fromOffset(estado and 25 or 3, 3)
		end
		connect(btn.Activated, function()
			estado = not estado
			refresh()
			callback(estado)
		end)
		refresh()
		return function(novoEstado)
			estado = novoEstado == true
			refresh()
		end
	end

	local btnSetAutoLoad = button(S.settingsPage, "Set Auto Load", 8, 530, 302, 32) -- v113
	connect(btnSetAutoLoad.Activated, function()
		local nome = nomePeloTextbox()
		local dados = lerArquivo(nome)
		if not dados then
			if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG nao encontrada: " .. nome .. " (salve antes de setar)", red) end
			return
		end
		if type(listfiles) == "function" then
			local okL, arquivos = pcall(listfiles, PASTA_CFG)
			if okL and type(arquivos) == "table" then
				for _, arq in ipairs(arquivos) do
					local outro = tostring(arq):match("([^/\\]+)%.json$")
					if outro and sanitizarNome(outro) ~= nome then
						local d2 = lerArquivo(sanitizarNome(outro))
						if type(d2) == "table" and d2.AutoLoad == true then
							d2.AutoLoad = false
							escreverArquivo(d2, sanitizarNome(outro))
						end
					end
				end
			end
		end
		cfgState.AutoLoad = true
		autoLoadNome = nome
		dados.AutoLoad = true
		escreverArquivo(dados, nome)
		salvarUltima(nome)
		if atualizarListaConfigs then atualizarListaConfigs() end
		if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  Auto Load setado: " .. nome, green) end
		print("[CFG] Auto Load setado: " .. nome)
	end)

	refreshAutoSafe = criarSwitchCfg("Auto Save", 568, false, function(state) -- v115: corrigido (comentario do v113 quebrava a chamada)
		cfgState.AutoSafe = state
		refreshCfgButtons()
		salvarFlags()
	end)

	refreshCfgButtons()

	connect(Players.PlayerRemoving, function(p)
		if p == player and cfgState.AutoSafe then
			salvar("saiu do jogo")
		end
	end)

	connect(gui.Destroying, function()
		if cfgState.AutoSafe then
			salvar("hub fechado")
		end
	end)

	task.defer(function()
		task.wait(1)
		local dados = lerArquivo(nomeAtualCfg)
		if dados then
			cfgState.AutoSafe = dados.AutoSafe == true
			cfgState.AutoLoad = dados.AutoLoad == true
			autoLoadNome = (dados.AutoLoad == true) and nomeAtualCfg or ""
			refreshCfgButtons()
			if cfgState.AutoLoad then
				aplicar(dados)
				if env.PhantomNotifyLeft then env.PhantomNotifyLeft("●  CFG carregada (Auto Load): " .. nomeAtualCfg, green) end
			end
		end
	end)
end


-- FARM OVOS (aba nova, indice 12) - geladeira -> panela -> coletar (remotes do spy)
;(function()
warn("[FarmOvo] carregando modulo...") -- v37 diag
local farmPage = frame:FindFirstChild("FarmPage")
if not farmPage then return end
if env.YangFarmCleanup then pcall(env.YangFarmCleanup) end

local Players = game:GetService("Players")
local player = Players.LocalPlayer
local BlinkRemote = game:GetService("ReplicatedStorage"):WaitForChild("BLINK_RELIABLE_REMOTE", 10)
local FOGAO_POS = Vector3.new(5327, 253, -313) -- v43 (Testes): posicao do root em frente ao fogao/panela (dada pelo usuario)
local DESLIGAR_POS = Vector3.new(5329, 253, -313) -- v46 (Testes): ponto parado ao desligar o farm (dado pelo usuario)
local VENDEDOR_POS = Vector3.new(5237, 192, -101) -- v46 (Testes): ponto exato do root em frente ao comerciante (dado pelo usuario)
local GELADEIRA_POS = Vector3.new(5323, 253, -324) -- v87 (Testes): ponto exato do root p/ pegar ovo/milho (dado pelo usuario)
local PRATELEIRA_POS = Vector3.new(5329, 253, -326) -- v87 (Testes): ponto exato do root em frente a popcorn (dado pelo usuario)
local MILHO_POS = Vector3.new(5324, 253, -322) -- v92 (Testes): TP inicial do farm pipoca p/ pegar o milho (dado pelo usuario)
local BOLO_POS = Vector3.new(5328, 253, -321) -- v119 (Testes): ponto EXATO/fixo do farm bolo (dado pelo usuario)
local LIXO_POS = Vector3.new(5340, 253, -311) -- v98 (Testes): TP do lixo p/ comida queimada (dado pelo usuario)

local farmOn = false
local farmRodando = false
local farmPipocaOn = false -- v81 (Testes)
local farmPipocaRodando = false -- v81 (Testes)
local farmBoloOn = false -- v104 (Testes)
local farmBoloRodando = false -- v104 (Testes)
local boloFeitos = {} -- v104 (Testes): ingredientes ja colocados na mesa (memoria entre ciclos)
local boloProcessando = false -- v106 (Testes): processar ja disparado
local boloProcessandoDesde = 0 -- v106 (Testes)
local pipocaMilhoNaPanela = false -- v83 (Testes): etapa milho concluida (memoria entre ciclos)
local pipocaCaixaNaPanela = false -- v83 (Testes): etapa caixa concluida

label(farmPage,"Auto Farm",8,0,302,25,19,purple).TextXAlignment=Enum.TextXAlignment.Center
label(farmPage,"Geladeira -> Panela -> Coletar (automatico)",8,27,302,20,11,muted).TextXAlignment=Enum.TextXAlignment.Center
create("UIGradient", create("Frame", farmPage, {Position = UDim2.fromOffset(48, 52), Size = UDim2.fromOffset(222, 2), BackgroundColor3 = white, BorderSizePixel = 0}), {Color = ColorSequence.new({ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 105, 180)), ColorSequenceKeypoint.new(0.5, purple), ColorSequenceKeypoint.new(1, Color3.fromRGB(0, 200, 255))})})
local farmToggle = button(farmPage,"FARM OVO: OFF",8,62,302,36)
farmToggle.BackgroundColor3=Color3.fromRGB(155,45,55)
create("UIStroke",farmToggle,{Color=purple,Thickness=1})
local farmPipocaToggle = button(farmPage,"FARM PIPOCA: OFF",8,102,302,36) -- v81 (Testes)
farmPipocaToggle.BackgroundColor3=Color3.fromRGB(155,45,55)
create("UIStroke",farmPipocaToggle,{Color=purple,Thickness=1})
local farmBoloToggle = button(farmPage,"FARM BOLO: OFF",8,142,302,36) -- v104 (Testes)
farmBoloToggle.BackgroundColor3=Color3.fromRGB(155,45,55)
create("UIStroke",farmBoloToggle,{Color=purple,Thickness=1})
local farmStatus = label(farmPage,"Parado",8,184,302,40,12,white) -- v104: desceu p/ caber o toggle do bolo
farmStatus.TextWrapped = true
label(farmPage,"O farm da TP curto entre geladeira e panela (prompts por distancia).",8,226,302,28,11,muted).TextXAlignment=Enum.TextXAlignment.Center

local function setFarmStatus(txt)
	if farmStatus.Text ~= txt then farmStatus.Text = txt end
end

local function resolverRefs()
	local map = workspace:FindFirstChild("Map")
	local house1 = map and map:FindFirstChild("House")
	local house2 = house1 and house1:FindFirstChild("House")
	local chicken = house2 and house2:FindFirstChild("Chicken")
	local fridge = chicken and chicken:FindFirstChild("Refrigerator")
	local intoFridge = fridge and fridge:FindFirstChild("Into Refrigerator")
	local mesa = chicken and chicken:FindFirstChild("Chicken Table")
	local cookware = mesa and mesa:FindFirstChild("Cookware")
	local pan = cookware and cookware:FindFirstChild("Pan")
	local medPan = cookware and cookware:FindFirstChild("Med Pan") -- v81 (Testes)
	local popcornCase = nil -- v91 (Testes): caminho EXATO do Cobalt (Chicken.Cabine.INTERACTIVE:GetChildren()[20]); nada de varrer descendentes
	local cabineRefs = chicken and chicken:FindFirstChild("Cabine")
	local interativoRefs = cabineRefs and cabineRefs:FindFirstChild("INTERACTIVE")
	if interativoRefs then
		local cand20 = interativoRefs:GetChildren()[20] -- v91: mesmo indice do clique manual que pegou na hora
		if cand20 and cand20.Name == "Popcorn Case" then popcornCase = cand20 else popcornCase = interativoRefs:FindFirstChild("Popcorn Case") end -- v91: fallback SO dentro deste INTERACTIVE
	end
	local mesaBolo = chicken and chicken:FindFirstChild("Table 2") -- v104 (Testes)
	local mixTable = mesaBolo and mesaBolo:FindFirstChild("Combine Edit Table")
	local cabineBolo = chicken and chicken:FindFirstChild("Cabine")
	local interBolo = cabineBolo and cabineBolo:FindFirstChild("INTERACTIVE")
	local flourInst = interBolo and interBolo:FindFirstChild("Flour")
	local sugarInst = interBolo and interBolo:FindFirstChild("Sugar Bag")
	if not flourInst and chicken then for _, d in ipairs(chicken:GetDescendants()) do if d.Name == "Flour" then flourInst = d; break end end end -- v104 fallback
	if not sugarInst and chicken then for _, d in ipairs(chicken:GetDescendants()) do if d.Name == "Sugar Bag" then sugarInst = d; break end end end -- v104 fallback
	return fridge, intoFridge, pan, medPan, popcornCase, mixTable, flourInst, sugarInst
end

local function irParaEstacao(modelo)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root or not modelo then return end
	local piv = modelo:GetPivot().Position
	local destino = Vector3.new(piv.X, piv.Y + 2, piv.Z + 6)
	local dxz = Vector3.new(root.Position.X - destino.X, 0, root.Position.Z - destino.Z).Magnitude
	if dxz > 4 then
		root.CFrame = CFrame.new(destino, Vector3.new(piv.X, destino.Y, piv.Z))
	end
end

local function irParaFogao(pan)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local dxz = Vector3.new(root.Position.X - FOGAO_POS.X, 0, root.Position.Z - FOGAO_POS.Z).Magnitude
	if dxz > 4 then
		local alvoLook = FOGAO_POS
		if pan then
			local piv = pan:GetPivot().Position
			alvoLook = Vector3.new(piv.X, FOGAO_POS.Y, piv.Z)
		end
		root.CFrame = CFrame.new(FOGAO_POS, alvoLook)
	end
end

local function irParaPonto(pos, alvo)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local lookPos = alvo
	if not lookPos then
		local look = root.CFrame.LookVector
		lookPos = pos + Vector3.new(look.X, 0, look.Z)
		if (lookPos - pos).Magnitude < 0.01 then lookPos = pos + Vector3.new(0, 0, -1) end
	end
	root.CFrame = CFrame.new(pos, lookPos)
end

local function irParaVendedor(merchant)
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local alvoLook = VENDEDOR_POS
	local hrp = merchant and merchant:FindFirstChild("HumanoidRootPart", true)
	if hrp then alvoLook = Vector3.new(hrp.Position.X, VENDEDOR_POS.Y, hrp.Position.Z) end
	local dxz = Vector3.new(root.Position.X - VENDEDOR_POS.X, 0, root.Position.Z - VENDEDOR_POS.Z).Magnitude
	if dxz > 2 then
		root.CFrame = CFrame.new(VENDEDOR_POS, alvoLook)
	end
end

local function temPratoNaMao() -- v103 (Testes): prato pronto na mao/mochila? (ingrediente cru nao conta)
	local char = player.Character
	local bp = player:FindFirstChildOfClass("Backpack")
	for _, lugar in ipairs({char, bp}) do
		if lugar then
			for _, obj in ipairs(lugar:GetChildren()) do
				if obj:IsA("Tool") then
					local n = string.lower(obj.Name)
					if n ~= "egg" and n ~= "corn" and n ~= "popcorn case" and (string.find(n, "egg", 1, true) or string.find(n, "ovo", 1, true) or string.find(n, "dish", 1, true) or string.find(n, "prato", 1, true) or string.find(n, "fried", 1, true) or string.find(n, "frito", 1, true) or string.find(n, "popcorn", 1, true) or string.find(n, "pipoca", 1, true) or string.find(n, "cake", 1, true) or string.find(n, "bolo", 1, true)) then return true end -- v104: bolo tambem e prato vendavel
				end
			end
		end
	end
	return false
end

local function equiparPrato()
	local char = player.Character
	if not char then return end
	local function ehItemPrato(obj)
		local n = string.lower(obj.Name)
		return string.find(n, "egg", 1, true) or string.find(n, "ovo", 1, true) or string.find(n, "dish", 1, true) or string.find(n, "prato", 1, true) or string.find(n, "fried", 1, true) or string.find(n, "frito", 1, true) or string.find(n, "popcorn", 1, true) or string.find(n, "pipoca", 1, true) or string.find(n, "cake", 1, true) or string.find(n, "bolo", 1, true) -- v81/v104: pipoca/bolo tambem equipam p/ vender
	end
	for _, obj in ipairs(char:GetChildren()) do
		if obj:IsA("Tool") and ehItemPrato(obj) then return end
	end
	local hum = char:FindFirstChildOfClass("Humanoid")
	local bp = player:FindFirstChildOfClass("Backpack")
	if bp and hum then
		for _, obj in ipairs(bp:GetChildren()) do
			if obj:IsA("Tool") and ehItemPrato(obj) then
				pcall(function() hum:EquipTool(obj) end)
				break
			end
		end
	end
end

local function temBurnedDishNaMao() -- v101 (Testes): Burned Dish na mao/mochila AGORA (sem espera)
	local char = player.Character
	local bp = player:FindFirstChildOfClass("Backpack")
	for _, lugar in ipairs({char, bp}) do
		if lugar then
			if lugar:FindFirstChild("Burned Dish") then return true end
			for _, obj in ipairs(lugar:GetChildren()) do
				if obj:IsA("Tool") and obj:GetAttribute("BurnedResult") == true then return true end
			end
		end
	end
	return false
end

local function jogarNoLixo() -- v100 (Testes): TP+remote SO com o Burned Dish na mao (print do usuario: Tool "Burned Dish" no character, atributo BurnedResult)
	local burnedDish = nil
	local tScan = os.clock()
	while os.clock() - tScan < 6 do -- v100: scan ate o Burned Dish aparecer na mao/mochila
		local charB = player.Character
		local bpB = player:FindFirstChildOfClass("Backpack")
		for _, lugar in ipairs({charB, bpB}) do
			if lugar and not burnedDish then
				burnedDish = lugar:FindFirstChild("Burned Dish")
				if not burnedDish then
					for _, obj in ipairs(lugar:GetChildren()) do
						if obj:IsA("Tool") and obj:GetAttribute("BurnedResult") == true then burnedDish = obj; break end -- v100: atributo do print
					end
				end
			end
		end
		if burnedDish then break end
		task.wait(0.15)
	end
	if not burnedDish then setFarmStatus("Comida queimada nao esta na mao (nada jogado)..."); return false end -- v100: sem o item na mao, sem TP e sem remote
	local map = workspace:FindFirstChild("Map")
	local house1 = map and map:FindFirstChild("House")
	local house2 = house1 and house1:FindFirstChild("House")
	local chicken = house2 and house2:FindFirstChild("Chicken")
	local trash = chicken and chicken:FindFirstChild("Trash")
	if not trash and chicken then for _, d in ipairs(chicken:GetDescendants()) do if d.Name == "Trash" then trash = d; break end end end -- v102: fallback recursivo
	local alvoLixo = nil
	if trash then local okT, pivT = pcall(function() return trash:GetPivot().Position end); if okT then alvoLixo = pivT end end
	irParaPonto(LIXO_POS, alvoLixo) -- v99: PRIMEIRO o TP pro lixo
	local tLixo = os.clock()
	while os.clock() - tLixo < 2 do -- v99: so joga fora depois que chegou no ponto
		local charL = player.Character
		local rootL = charL and charL:FindFirstChild("HumanoidRootPart")
		if rootL and (rootL.Position - LIXO_POS).Magnitude < 3 then break end
		task.wait(0.1)
	end
	setFarmStatus("Jogando comida queimada no lixo...")
	task.wait(0.8) -- v102: deixa a posicao do TP replicar pro servidor antes do remote
	if trash then
		for tentativaLixo = 1, 3 do -- v102: dispara e confere a mao ate jogar de verdade
			BlinkRemote:FireServer(buffer.fromstring(string.char(34)), {trash}) -- v102: remote do lixo do usuario, assim que chegou no ponto
			task.wait(0.6)
			if not temBurnedDishNaMao() then break end -- v102: saiu da mao = jogou fora
		end
	end
	task.wait(0.3)
end

local function venderOvo(rotuloItem) -- v103 (Testes): fica no vendedor ate vender de verdade; vendeu -> volta pro fogao
	local npcs = workspace:FindFirstChild("NPCS")
	local merchant = npcs and npcs:FindFirstChild("Merchant")
	if not merchant then merchant = workspace:FindFirstChild("Merchant", true) end
	equiparPrato()
	task.wait(0.3)
	if merchant then irParaVendedor(merchant) else irParaPonto(VENDEDOR_POS) end
	task.wait(0.4)
	if not merchant then setFarmStatus("Comerciante nao encontrado..."); return false end
	local tentativas = 0
	while farmOn or farmPipocaOn or farmBoloOn do -- v103/v108: fica aqui ate vender (ou desligarem o farm); sem o farmBoloOn o loop nunca entrava e nao vendia
		tentativas = tentativas + 1
		equiparPrato()
		if merchant then irParaVendedor(merchant) end -- v103: mantem no ponto do vendedor
		local prompt = nil
		for _, dd in ipairs(merchant:GetDescendants()) do
			if dd:IsA("ProximityPrompt") then prompt = dd; break end
		end
		if prompt then
			local okTrig = false
			if type(fireproximityprompt) == "function" then okTrig = pcall(fireproximityprompt, prompt) end
			if not okTrig then pcall(function() prompt:InputHoldBegin(); task.wait(0.15); prompt:InputHoldEnd() end) end
		end
		task.wait(0.7)
		setFarmStatus("Vendendo " .. (rotuloItem or "ovo") .. "... (tentativa " .. tentativas .. ")") -- v103
		BlinkRemote:FireServer(buffer.fromstring(string.char(33, 2, 0, 0, 0)), {}) -- v103: remote exato de vender (capturado)
		task.wait(0.8)
		if not temPratoNaMao() then break end -- v103: vendeu (saiu da mao)
	end
	if farmOn or farmPipocaOn or farmBoloOn then if rotuloItem == "bolo" then irParaPonto(BOLO_POS) else irParaPonto(FOGAO_POS) end end -- v109: bolo volta pro ponto parado dele; panelas pro fogao
	return true
end
local function coletarPanela(pan)
	-- v64 (Testes): desligar PRIMEIRO (30,23 testado isolado: desliga sem menu); depois 24,32/30,7 e coleta 31,8
	BlinkRemote:FireServer(buffer.fromstring(string.char(30, 23)), {pan})
	task.wait(0.25)
	BlinkRemote:FireServer(buffer.fromstring(string.char(24, 32)), {pan})
	task.wait(0.15)
	BlinkRemote:FireServer(buffer.fromstring(string.char(30, 7)), {pan})
	local tCab = os.clock()
	while farmOn and os.clock() - tCab < 3 do
		if pan:GetAttribute("CanBeCollected") then break end
		task.wait(0.1)
	end
	BlinkRemote:FireServer(buffer.fromstring(string.char(31, 8)), {pan})
end
local function guiVisivelNaTela(obj) -- v63 (Testes): destruido/sem pai nao conta como visivel
	if not obj or not obj.Parent then return false end
	local o = obj
	while o and o:IsA("GuiObject") do
		if o.Visible == false then return false end
		o = o.Parent
	end
	return true
end

local function acharLabelStatusUtensilios()
	local pg = player:FindFirstChild("PlayerGui")
	if not pg then return nil end
	local achouProcessando = nil
	for _, dd in ipairs(pg:GetDescendants()) do
		if dd:IsA("TextLabel") then
			local t = dd.Text or ""
			if guiVisivelNaTela(dd) and string.find(t, "Pronto para desligar", 1, true) then return dd end -- v58: so label visivel conta
			if not achouProcessando and guiVisivelNaTela(dd) and string.find(t, "Processando", 1, true) then achouProcessando = dd end -- v58
		end
	end
	return achouProcessando
end

local function cicloFarm()
	local fridge, intoFridge, pan = resolverRefs()
	if not pan or not intoFridge then
		setFarmStatus("Aguardando cozinha (geladeira/panela)...")
		return true
	end
	if temBurnedDishNaMao() then jogarNoLixo() end -- v101: ativou segurando Burned Dish -> lixo primeiro, depois retoma o farm
	if temPratoNaMao() then venderOvo() end -- v103: comecou segurando prato pronto -> vende primeiro, depois farma
	if pan:GetAttribute("CanBeCollected") then
		local queimouTopo = pan:GetAttribute("BurnedResult") == true -- v98: queimou?
		irParaFogao(pan)
		task.wait(0.35)
		setFarmStatus(queimouTopo and "Comida queimou..." or "Coletando ovo pronto...") -- v98
		coletarPanela(pan)
		task.wait(0.5)
		if queimouTopo then jogarNoLixo() elseif farmOn then venderOvo() end -- v98: queimou -> lixo e tenta de novo; senao vende
		return true
	end
	if pan:GetAttribute("Busy") or pan:GetAttribute("Processing") then
		setFarmStatus("Panela ocupada/processando...")
		return true
	end
	local eggInst = intoFridge:FindFirstChild("Egg")
	if not eggInst then
		setFarmStatus("Aguardando ovo na geladeira...")
		return true
	end
	irParaPonto(GELADEIRA_POS, fridge and fridge:GetPivot().Position) -- v87: TP exato do ovo (5323,253,-324)
	task.wait(0.35)
	-- v80 (Testes): volta ao comportamento da v78 (aprovado pelo usuario): abre e dispara o remote no mesmo instante, sem cooldown; clique so de fallback
	local function esperarEgg(seg)
		local t0 = os.clock()
		while farmOn and os.clock() - t0 < seg do
			local char = player.Character
			local e = char and char:FindFirstChild("Egg")
			if e then return e end
			task.wait(0.1)
		end
		return nil
	end
	local function tentarPegarOvo()
		local eggFresco = intoFridge:FindFirstChild("Egg") or eggInst -- v78: resolvido na hora
		BlinkRemote:FireServer(buffer.fromstring("x"), {eggFresco})
	end
	local function janelaGeladeira() -- v78: so identifica a janela p/ o clique fallback (nao digita nada)
		local pg = player:FindFirstChild("PlayerGui")
		if not pg then return nil end
		local alvo = nil
		for _, dd in ipairs(pg:GetDescendants()) do
			if dd:IsA("TextBox") and (dd.PlaceholderText or "") == "Pesquisar" and guiVisivelNaTela(dd) then alvo = dd; break end
		end
		if not alvo then
			for _, dd in ipairs(pg:GetDescendants()) do
				if (dd:IsA("TextLabel") or dd:IsA("TextButton")) and guiVisivelNaTela(dd) and string.find(dd.Text or "", "Geladeira", 1, true) then alvo = dd; break end
			end
		end
		if not alvo then return nil end
		local raiz = alvo
		while raiz.Parent and not raiz.Parent:IsA("ScreenGui") and raiz.Parent ~= pg do raiz = raiz.Parent end
		return raiz
	end
	local function clicarOvo() -- v78: fallback - espera a linha, rola e clica so no Ovo (VIM -> firesignal -> mouse)
		local janela = janelaGeladeira()
		local tJ = os.clock()
		while farmOn and not janela and os.clock() - tJ < 2 do
			janela = janelaGeladeira()
			if not janela then task.wait(0.2) end
		end
		if not janela then return false end
		local labelOvo = nil
		local tBusca = os.clock()
		while farmOn and not labelOvo and os.clock() - tBusca < 2.5 do
			for _, dd in ipairs(janela:GetDescendants()) do
				if (dd:IsA("TextLabel") or dd:IsA("TextButton")) and (dd.Text or ""):match("^%s*Ovo%s*$") then labelOvo = dd; break end
			end
			if not labelOvo then task.wait(0.25) end
		end
		if not labelOvo then return false end
		local scroll = labelOvo.Parent
		while scroll and not scroll:IsA("ScrollingFrame") do scroll = scroll.Parent end
		if scroll then
			local rel = labelOvo.AbsolutePosition.Y - scroll.AbsolutePosition.Y
			local novoY = math.max(0, scroll.CanvasPosition.Y + rel - scroll.AbsoluteSize.Y * 0.4)
			pcall(function() scroll.CanvasPosition = Vector2.new(0, novoY) end)
			task.wait(0.45)
		end
		local function ovoNaMao()
			local char = player.Character
			return char and char:FindFirstChild("Egg") ~= nil
		end
		local function centroOvo()
			return labelOvo.AbsolutePosition + labelOvo.AbsoluteSize / 2
		end
		local centro = centroOvo()
		pcall(function()
			local vim = game:GetService("VirtualInputManager")
			vim:SendMouseButtonEvent(centro.X, centro.Y, 0, true, game, 0)
			task.wait(0.08)
			vim:SendMouseButtonEvent(centro.X, centro.Y, 0, false, game, 0)
		end)
		task.wait(0.6)
		if ovoNaMao() then return true end
		local botaoOvo = labelOvo
		while botaoOvo and not botaoOvo:IsA("GuiButton") and botaoOvo ~= janela do botaoOvo = botaoOvo.Parent end
		if botaoOvo and botaoOvo:IsA("GuiButton") and type(firesignal) == "function" then
			pcall(firesignal, botaoOvo.MouseButton1Click)
			task.wait(0.6)
			if ovoNaMao() then return true end
			pcall(firesignal, botaoOvo.Activated)
			task.wait(0.6)
			if ovoNaMao() then return true end
		end
		if type(mousemoveabs) == "function" then
			local c2 = centroOvo()
			pcall(mousemoveabs, c2.X, c2.Y)
			task.wait(0.15)
			if type(mouse1press) == "function" and type(mouse1release) == "function" then pcall(function() mouse1press(); task.wait(0.08); mouse1release() end)
			elseif type(mouse1click) == "function" then pcall(mouse1click) end
			task.wait(0.6)
		end
		return ovoNaMao()
	end
	local evRemote = nil
	do
		local mods = game:GetService("ReplicatedStorage"):FindFirstChild("Modules")
		local evts = mods and mods:FindFirstChild("Events")
		evRemote = evts and evts:FindFirstChild("RemoteEvent")
	end
	if evRemote then pcall(function() evRemote:FireServer("Door", "RefrigeratorDoor", "Open") end) end -- v80: abre a geladeira (sem cooldown nenhum)
	local eggFresco = intoFridge:FindFirstChild("Egg") or eggInst -- v80: resolve fresco NA MESMA HORA
	setFarmStatus("Pegando ovo na geladeira...")
	BlinkRemote:FireServer(buffer.fromstring("x"), {eggFresco}) -- v80: remote de pegar imediatamente (comportamento da v78 aprovada)
	local charEgg = esperarEgg(1)
	if not charEgg and farmOn then -- v80: fallback 1 - clique no Ovo
		clicarOvo()
		charEgg = esperarEgg(1.5)
	end
	if not charEgg and farmOn then -- v80: fallback 2 - remote direto de novo
		tentarPegarOvo()
		charEgg = esperarEgg(1.2)
	end
	if not farmOn then return false end
	if not charEgg then
		setFarmStatus("Nao pegou o ovo (tenta de novo)...")
		return true
	end
	irParaFogao(pan)
	task.wait(0.35)
	local char2 = player.Character
	charEgg = (char2 and char2:FindFirstChild("Egg")) or charEgg
	setFarmStatus("Colocando na panela...")
	BlinkRemote:FireServer(buffer.fromstring(string.char(28, 5)), {pan, charEgg})
	task.wait(0.4)
	if not farmOn then return false end
	setFarmStatus("Ligando processamento...")
	BlinkRemote:FireServer(buffer.fromstring(string.char(29, 6)), {pan})
	-- v47: abre o painel Utensilios p/ ler o status "Pronto para desligar" no momento exato
	local prontoLabel = acharLabelStatusUtensilios() -- v59 (Testes): so le se o menu ja estiver aberto; nao abre menu de proposito (desligar por remote)
	local t1 = os.clock()
	local pronto = false
	local tentouReligar = false
	local tentouReabrir = false -- v48: reabre Utensilios se o label nao apareceu
	local ultimaReabertura = 0 -- v58: throttle da reabertura do painel
	local viuProcessing = false -- v42: pronto tambem quando o Processing cai apos ter ligado
	while farmOn do
		if pan:GetAttribute("CanBeCollected") or pan:GetAttribute("BurnedResult") then
			pronto = true
			break
		end
		if prontoLabel and string.find(prontoLabel.Text or "", "Pronto para desligar", 1, true) then
			pronto = true -- v47: botao Desligar apareceu -> desligar agora, antes de queimar
			print("[FarmOvo] BOTAO DESLIGAR APARECEU (GUI) apos " .. string.format("%.1f", os.clock() - t1) .. "s") -- v61 log
			break
		end
		if prontoLabel and not guiVisivelNaTela(prontoLabel) then -- v59: menu fechou -> so recacheia se reabriu manual; deteccao segue por atributo/tempo
			prontoLabel = acharLabelStatusUtensilios()
		end
		-- v59: sem reabrir menu por prompt (desligar por remote no tempo/atributo certo)
		if pan:GetAttribute("Processing") then
			if not viuProcessing then print("[FarmOvo] Processing ON apos " .. string.format("%.1f", os.clock() - t1) .. "s") end -- v61 log
			viuProcessing = true
		elseif viuProcessing then -- v44: Processing caiu = pronto (independente do Busy)
			pronto = true -- desligou/pronto: sai pro desligar+coletar agora, antes de queimar
			break
		end
		if viuProcessing and os.clock() - t1 > 9.5 then -- v62: cozimento medido no log (Processing ON -> CanBeCollected em 9.2s) -> desliga por tempo se o sinal falhar
			pronto = true
			break
		end
		if not tentouReligar and not viuProcessing and not pan:GetAttribute("Busy") and os.clock() - t1 > 1.5 then
			tentouReligar = true
			BlinkRemote:FireServer(buffer.fromstring(string.char(29, 6)), {pan})
		end
		setFarmStatus("Fritando...")
		if os.clock() - t1 > 90 then break end
		task.wait(0.1) -- v44: poll mais rapido pro desligar sair em cima do pronto
	end
	if not farmOn then return false end
	if pronto then
		print("[FarmOvo] PRONTO apos " .. string.format("%.1f", os.clock() - t1) .. "s | CanBeCollected=" .. tostring(pan:GetAttribute("CanBeCollected")) .. " Processing=" .. tostring(pan:GetAttribute("Processing")) .. " Busy=" .. tostring(pan:GetAttribute("Busy")) .. " GUI=" .. tostring(prontoLabel and prontoLabel.Text or "sem-menu")) -- v61 log: qual sinal disparou
		local queimou = pan:GetAttribute("BurnedResult") == true -- v98: queimou?
		setFarmStatus(queimou and "Comida queimou..." or "Coletando...") -- v98
		coletarPanela(pan)
		task.wait(0.5)
		if queimou then jogarNoLixo() elseif farmOn then venderOvo() end -- v98: queimou -> lixo e tenta de novo; senao vende
	else
		setFarmStatus("Cozimento nao concluiu (tenta de novo)...")
	end
	return true
end

-- v81 (Testes): FARM PIPOCA - milho (geladeira) + caixa (prateleira) 1 por 1 na Med Pan; remotes capturados pelo usuario
local function coletarMedPan(medPan)
	BlinkRemote:FireServer(buffer.fromstring(string.char(30, 8)), {medPan}) -- v93: DESLIGAR a Med Pan (remote do usuario)
	task.wait(0.25)
	BlinkRemote:FireServer(buffer.fromstring(string.char(30, 33)), {medPan}) -- v93: passo pos-desligar (capturado antes)
	task.wait(0.25)
	local tCab = os.clock()
	while farmPipocaOn and os.clock() - tCab < 3 do
		if medPan:GetAttribute("CanBeCollected") then break end
		task.wait(0.1)
	end
	BlinkRemote:FireServer(buffer.fromstring(string.char(31, 34)), {medPan}) -- v81: coletar (capturado)
end

local function buscarItemMao(nome, permitirNil) -- v86: scan de getnilinstances so quando permitido (ping/client)
	local char = player.Character
	local item = char and char:FindFirstChild(nome)
	if item then return item end
	local bp = player:FindFirstChildOfClass("Backpack")
	item = bp and bp:FindFirstChild(nome)
	if item then return item end
	if permitirNil and type(getnilinstances) == "function" then
		local okNil, lista = pcall(getnilinstances)
		if okNil and lista then
			for _, o in ipairs(lista) do if o.Name == nome then return o end end
		end
	end
	return nil
end

local function esperarItemMao(nome, seg)
	local t0 = os.clock()
	local nPoll = 0
	while farmPipocaOn and os.clock() - t0 < seg do
		nPoll = nPoll + 1
		local item = buscarItemMao(nome, nPoll % 5 == 1) -- v86: nil-scan so a cada ~0.5s
		if item then return item end
		task.wait(0.1)
	end
	return nil
end

local function instanciaColocavel(nome, original) -- v86: a propria instancia pega no take (Parent nil/mao/mochila); senao busca na mao
	if original then
		local p = original.Parent
		local char = player.Character
		local bp = player:FindFirstChildOfClass("Backpack")
		if p == nil or (char and p == char) or (bp and p == bp) then return original end
	end
	return buscarItemMao(nome, true)
end



local function irParaPrateleira(caseInst) -- v87: TP exato ate a popcorn (ponto ditado pelo usuario); depois o remote pega
	local char = player.Character
	local root = char and char:FindFirstChild("HumanoidRootPart")
	if not root then return end
	local alvoLook = PRATELEIRA_POS
	if caseInst then
		local okP, piv = pcall(function() return caseInst:GetPivot().Position end)
		if okP and piv then alvoLook = Vector3.new(piv.X, PRATELEIRA_POS.Y, piv.Z) end
	end
	local dxz = Vector3.new(root.Position.X - PRATELEIRA_POS.X, 0, root.Position.Z - PRATELEIRA_POS.Z).Magnitude
	if dxz > 2 then root.CFrame = CFrame.new(PRATELEIRA_POS, alvoLook) end -- v87: TP nesse local, sem calculo de pivot
end

local function cicloPipoca() -- v86 (Testes): sequencia estrita 1 evento por vez (geladeira/milho -> panela -> popcorn -> panela -> processar)
	local fridge, intoFridge, pan, medPan = resolverRefs()
	if not medPan then
		setFarmStatus("Aguardando panela media...")
		return true
	end
	if temBurnedDishNaMao() then jogarNoLixo() end -- v101: ativou segurando Burned Dish -> lixo primeiro, depois retoma o farm
	if temPratoNaMao() then venderOvo("pipoca") end -- v103: comecou segurando prato pronto -> vende primeiro, depois farma
	if medPan:GetAttribute("CanBeCollected") then
		local queimouMedTopo = medPan:GetAttribute("BurnedResult") == true -- v98: queimou?
		irParaFogao(medPan)
		task.wait(0.35)
		setFarmStatus(queimouMedTopo and "Pipoca queimou..." or "Coletando pipoca pronta...") -- v98
		coletarMedPan(medPan)
		pipocaMilhoNaPanela = false; pipocaCaixaNaPanela = false -- v83: coletou, proximo ciclo recomeca do milho
		task.wait(0.5)
		if queimouMedTopo then jogarNoLixo() elseif farmPipocaOn then venderOvo("pipoca") end -- v98: queimou -> lixo e tenta de novo; senao vende
		return true
	end
	if medPan:GetAttribute("Processing") then -- v81: Busy sem Processing = ingrediente esperando na panela; continua colocando o proximo
		setFarmStatus("Panela media processando...")
		return true
	end
	local milhoNaPanela = pipocaMilhoNaPanela -- v89: SO memoria entre ciclos (procurar filho "Corn" na Med Pan dava falso-positivo e pulava a etapa do milho)
	local caixaNaPanela = pipocaCaixaNaPanela -- v89: idem p/ caixa
	if not milhoNaPanela then
	-- ingrediente 1: MILHO (geladeira), 1 por vez
	local cornInst = intoFridge and intoFridge:FindFirstChild("Corn")
	if not cornInst then
		setFarmStatus("Aguardando milho na geladeira...")
		return true
	end
	irParaPonto(MILHO_POS, fridge and fridge:GetPivot().Position) -- v92: TP inicial do milho assim que ativa (sua sequencia)
	cornInst = intoFridge:FindFirstChild("Corn") or cornInst -- v87: fresco, SEM abrir a geladeira
	setFarmStatus("Pegando milho na geladeira...")
	local milhoMao = nil
	local tMilho = os.clock()
	while farmPipocaOn and not milhoMao and os.clock() - tMilho < 12 do -- v94: scan ate pegar DE VERDADE (fica aqui redisparando o remote)
		cornInst = intoFridge:FindFirstChild("Corn") or cornInst
		if cornInst then
			local paiAntes = cornInst.Parent
			BlinkRemote:FireServer(buffer.fromstring("x"), {cornInst}) -- v94: remote do milho (usuario), sem abrir
			local tW = os.clock()
			while farmPipocaOn and os.clock() - tW < 1.2 do
				local charM = player.Character
				local bpM = player:FindFirstChildOfClass("Backpack")
				local heldM = (charM and charM:FindFirstChild("Corn")) or (bpM and bpM:FindFirstChild("Corn")) -- v95: clone na mao/mochila (o estoque fica na geladeira; sem isso redisparava o take com o item ja na mao)
				if heldM then milhoMao = heldM; break end
				if cornInst.Parent ~= paiAntes and (cornInst.Parent == nil or cornInst.Parent == charM or cornInst.Parent == bpM) then milhoMao = cornInst; break end -- v94: essa instancia saiu da geladeira = pegou
				task.wait(0.1)
			end
		end
		if not milhoMao then task.wait(0.5) end -- v94: nao pegou -> redispara daqui mesmo, nao vai pra panela
	end
	if not farmPipocaOn then return false end
	if not milhoMao then setFarmStatus("Nao pegou o milho (tenta de novo)..."); task.wait(1); return true end -- v86: backoff anti-spam de remote (ping)
	task.wait(0.5) -- v92: delay depois de pegar o milho (sequencia rapida demais)
	irParaFogao(medPan)
	task.wait(0.35)
	milhoMao = instanciaColocavel("Corn", cornInst) or milhoMao -- v86: mesma instancia do take (remote do usuario)
	setFarmStatus("Colocando milho na panela media...")
	BlinkRemote:FireServer(buffer.fromstring(string.char(28, 31)), {medPan, milhoMao}) -- v81: milho na Med Pan (capturado)
	task.wait(0.4)
	if not farmPipocaOn then return false end
	pipocaMilhoNaPanela = true -- v84: remote de colocar disparado = etapa feita; proximos ciclos NAO voltam pra geladeira
	end
	if not caixaNaPanela then
	-- ingrediente 2: CAIXA DE PIPOCA (prateleira), 1 por vez
	local _, _, _, _, caseInst = resolverRefs() -- v88: 5o retorno direto (antes indexava o Model da geladeira e dava erro todo ciclo)
	if not caseInst then
		setFarmStatus("Aguardando caixa de pipoca na prateleira...")
		return true
	end
	irParaPrateleira(caseInst)
	task.wait(0.35)
	local _, _, _, _, caseNovo = resolverRefs() -- v88
	caseInst = caseNovo or caseInst
	if caseInst.Name ~= "Popcorn Case" then setFarmStatus("Caixa nao localizada na prateleira (tenta de novo)..."); task.wait(1); return true end -- v91: nunca dispara o take com outro item
	setFarmStatus("Pegando caixa de pipoca...")
	local caixaMao = nil
	local tCaixa = os.clock()
	while farmPipocaOn and not caixaMao and os.clock() - tCaixa < 12 do -- v94: scan ate pegar DE VERDADE (fica aqui redisparando o remote)
		local _, _, _, _, caseNovo2 = resolverRefs()
		caseInst = caseNovo2 or caseInst
		if caseInst and caseInst.Name == "Popcorn Case" then
			local paiAntes = caseInst.Parent
			BlinkRemote:FireServer(buffer.fromstring("x"), {caseInst}) -- v94: remote da popcorn (usuario, GetChildren()[20])
			local tW = os.clock()
			while farmPipocaOn and os.clock() - tW < 1.2 do
				local charC = player.Character
				local bpC = player:FindFirstChildOfClass("Backpack")
				local heldC = (charC and charC:FindFirstChild("Popcorn Case")) or (bpC and bpC:FindFirstChild("Popcorn Case")) -- v95: clone na mao/mochila
				if heldC then caixaMao = heldC; break end
				if caseInst.Parent ~= paiAntes and (caseInst.Parent == nil or caseInst.Parent == charC or caseInst.Parent == bpC) then caixaMao = caseInst; break end -- v94: essa instancia saiu da prateleira = pegou
				task.wait(0.1)
			end
		end
		if not caixaMao then task.wait(0.5) end -- v94: nao pegou -> redispara daqui mesmo, nao vai pra panela
	end
	if not farmPipocaOn then return false end
	if not caixaMao then setFarmStatus("Nao pegou a caixa (tenta de novo)..."); task.wait(1); return true end -- v86: backoff anti-spam de remote (ping)
	task.wait(0.5) -- v92: delay depois de pegar a popcorn
	irParaFogao(medPan)
	task.wait(0.35)
	caixaMao = instanciaColocavel("Popcorn Case", caseInst) or caixaMao -- v86: mesma instancia do take (GetChildren()[20])
	setFarmStatus("Colocando caixa na panela media...")
	BlinkRemote:FireServer(buffer.fromstring(string.char(28, 30)), {medPan, caixaMao}) -- v81: caixa na Med Pan (capturado)
	task.wait(0.4)
	if not farmPipocaOn then return false end
	pipocaCaixaNaPanela = true -- v84: remote de colocar disparado = etapa feita
	end
	-- processar
	setFarmStatus("Ligando processamento (pipoca)...")
	BlinkRemote:FireServer(buffer.fromstring(string.char(29, 32)), {medPan}) -- v81: processar (capturado)
	local prontoLabel = acharLabelStatusUtensilios() -- v96: mesmo sinal de GUI do ovo (so le se o painel ja estiver aberto)
	local tP = os.clock()
	local viuProcessing = false
	local pronto = false
	local tentouReligar = false -- v96: igual ovo
	while farmPipocaOn do
		if medPan:GetAttribute("CanBeCollected") or medPan:GetAttribute("BurnedResult") then pronto = true; break end
		if prontoLabel and string.find(prontoLabel.Text or "", "Pronto para desligar", 1, true) then pronto = true; break end -- v96: botao Desligar apareceu = desliga agora, antes de queimar (igual ovo)
		if prontoLabel and not guiVisivelNaTela(prontoLabel) then prontoLabel = acharLabelStatusUtensilios() end -- v96: idem ovo
		if medPan:GetAttribute("Processing") then viuProcessing = true elseif viuProcessing then pronto = true; break end -- v96: Processing caiu = pronto (igual ovo)
		if viuProcessing and os.clock() - tP > 9.5 then pronto = true; break end -- v96: fallback de tempo do ovo (9.5s)
		if not tentouReligar and not viuProcessing and not medPan:GetAttribute("Busy") and os.clock() - tP > 1.5 then tentouReligar = true; BlinkRemote:FireServer(buffer.fromstring(string.char(29, 32)), {medPan}) end -- v96: religar uma vez igual ovo
		setFarmStatus("Estourando pipoca...")
		if os.clock() - tP > 90 then break end
		task.wait(0.1) -- v96: poll rapido igual ovo
	end
	if not farmPipocaOn then return false end
	if pronto then
		local queimouMed = medPan:GetAttribute("BurnedResult") == true -- v98: queimou?
		setFarmStatus(queimouMed and "Pipoca queimou..." or "Coletando pipoca...") -- v98
		coletarMedPan(medPan)
		pipocaMilhoNaPanela = false; pipocaCaixaNaPanela = false -- v83: coletou, recomeca do milho
		task.wait(0.5)
		if queimouMed then jogarNoLixo() elseif farmPipocaOn then venderOvo("pipoca") end -- v98: queimou -> lixo e tenta de novo; senao vende
	else
		setFarmStatus("Pipoca nao concluiu (tenta de novo)...") -- v86: NAO reseta as etapas; proximo ciclo continua de onde parou (sem voltar pra geladeira)
	end
	return true
end

local function loopPipoca() -- v81 (Testes)
	farmPipocaRodando = true
	while farmPipocaOn do
		local ok, err = pcall(cicloPipoca)
		if not ok then
			setFarmStatus("Erro no farm pipoca (vendo log)...")
			warn("[FarmPipoca] erro ciclo: " .. tostring(err))
		end
		task.wait(1) -- v86: intervalo maior entre ciclos (ping)
	end
	farmPipocaRodando = false
end
-- v104 (Testes): FARM BOLO - parado no ponto entre mesa/geladeira/prateleira; ingredientes 1 por 1 na Combine Edit Table (remotes do usuario)
local function cicloBolo()
	local fridgeB, intoFridgeB, panB, medPanB, caseB, mixTable, flourInst, sugarInst = resolverRefs()
	if not mixTable or not intoFridgeB then
		setFarmStatus("Aguardando mesa (Combine Edit Table)...")
		return true
	end
	if temBurnedDishNaMao() then jogarNoLixo() end -- v104: mesmo padrao dos outros farms
	if temPratoNaMao() then venderOvo("bolo"); for k in pairs(boloFeitos) do boloFeitos[k] = nil end end -- v104/v105: comecou segurando prato -> vende primeiro e reseta as etapas
	local charP = player.Character -- v116: TP 1x ao voltar pro ponto; parado nao repete todo ciclo
	local rootP = charP and charP:FindFirstChild("HumanoidRootPart")
	if rootP and Vector3.new(rootP.Position.X - BOLO_POS.X, 0, rootP.Position.Z - BOLO_POS.Z).Magnitude > 2 then irParaPonto(BOLO_POS, mixTable:GetPivot().Position) end -- v116: so TP se estiver longe do ponto parado
	if mixTable:GetAttribute("CanBeCollected") then -- v118/v119: bolo pronto -> coleta PRIMEIRO, com scan ate o bolo vir pra mao
		setFarmStatus("Coletando bolo...")
		local tCol = os.clock()
		while farmBoloOn and not temPratoNaMao() and os.clock() - tCol < 12 do -- v119: redispara coletar ate pegar (nao segue pra ingrediente sem o bolo)
			BlinkRemote:FireServer(buffer.fromstring(string.char(31, 131)), {mixTable}) -- v119: coletar (usuario)
			task.wait(1)
		end
		if not farmBoloOn then return false end
		if not temPratoNaMao() then setFarmStatus("Bolo nao veio pra mao (tenta de novo)..."); return true end -- v119: mantem etapas; proximo ciclo coleta de novo
		boloProcessando = false
		venderOvo("bolo") -- v119: vendedor ate vender e voltar
		for k in pairs(boloFeitos) do boloFeitos[k] = nil end -- v119: recomeca do ovo
		return true
	end
	local function pegarAtePegar(inst, nome) -- v104: scan ate pegar de verdade (companion do farm pipoca)
		local t0 = os.clock()
		while farmBoloOn and os.clock() - t0 < 12 do
			if inst then
				local paiAntes = inst.Parent
				BlinkRemote:FireServer(buffer.fromstring("x"), {inst}) -- v104: remote {120} de pegar (usuario)
				local tW = os.clock()
				while farmBoloOn and os.clock() - tW < 1.2 do
					local charB = player.Character
					local bpB = player:FindFirstChildOfClass("Backpack")
					local held = (charB and charB:FindFirstChild(nome)) or (bpB and bpB:FindFirstChild(nome))
					if held then return held end
					if inst.Parent ~= paiAntes and (inst.Parent == nil or inst.Parent == charB or inst.Parent == bpB) then return inst end
					task.wait(0.1)
				end
			end
			if farmBoloOn then task.wait(0.5) end
		end
		return nil
	end
	local ingredientesBolo = { -- v104: ordem ditada pelo usuario
		{nome = "Egg", rotulo = "ovo", colocar = 117, buscar = function() return intoFridgeB:FindFirstChild("Egg") end},
		{nome = "Flour", rotulo = "farinha", colocar = 123, buscar = function() return flourInst end},
		{nome = "Water Bottle", rotulo = "garrafa de agua", colocar = 124, buscar = function() return intoFridgeB:FindFirstChild("Water Bottle") end},
		{nome = "Sugar Bag", rotulo = "saco de acucar", colocar = 125, buscar = function() return sugarInst end},
		{nome = "Milk", rotulo = "leite", colocar = 121, buscar = function() return intoFridgeB:FindFirstChild("Milk") end},
		{nome = "Chocolate", rotulo = "chocolate", colocar = 126, buscar = function() return intoFridgeB:FindFirstChild("Chocolate") end},
	}
	local dispIng = mixTable:FindFirstChild("DisplayedIngredients", true) or mixTable -- v117: ressincroniza pelas pecas exibidas na mesa (flags nao dessincronizam da mesa real)
	if not (mixTable:GetAttribute("Processing") or mixTable:GetAttribute("Busy") or mixTable:GetAttribute("CanBeCollected")) then -- v118: processando/pronto NAO ressincroniza (ingredientes somem da mesa ao virar bolo)
		for _, ing in ipairs(ingredientesBolo) do boloFeitos[ing.nome] = dispIng:FindFirstChild(ing.nome) ~= nil or dispIng:FindFirstChild(ing.nome, true) ~= nil end -- v117/v118: so conta como colocado o que esta exibido
	end
	for _, ing in ipairs(ingredientesBolo) do
		if not boloFeitos[ing.nome] then
			if not farmBoloOn then return false end
			local inst = ing.buscar()
			if not inst then setFarmStatus("Aguardando " .. ing.rotulo .. "..."); return true end
			setFarmStatus("Pegando " .. ing.rotulo .. "...")
			local held = pegarAtePegar(inst, ing.nome)
			if not farmBoloOn then return false end
			if not held then setFarmStatus("Nao pegou " .. ing.rotulo .. " (tenta de novo)..."); task.wait(1); return true end
			task.wait(0.5) -- v104: delay pos-pegar (sequencia ditada, 1 por vez)
			setFarmStatus("Colocando " .. ing.rotulo .. " na mesa...")
			BlinkRemote:FireServer(buffer.fromstring(string.char(28, ing.colocar)), {mixTable, instanciaColocavel(ing.nome, held)}) -- v104: colocar na mesa (remotes do usuario)
			task.wait(0.4)
			if not farmBoloOn then return false end
			boloFeitos[ing.nome] = true -- v104: etapa feita; ciclos seguintes NAO recolocam
		end
	end
	-- todos colocados: processar (2 remotes do usuario) -> coletar -> vendedor; vendeu -> reseta e repete
	if temPratoNaMao() then -- v106: bolo pronto em maos
		venderOvo("bolo") -- v106: TP vendedor, fica ate vender, volta pro fogao
		for k in pairs(boloFeitos) do boloFeitos[k] = nil end -- v106: proximo ciclo recoloca tudo
		boloProcessando = false
		return true
	end
	if not boloProcessando then -- v106: dispara os 2 remotes de processar, na ordem capturada
		setFarmStatus("Processando bolo...")
		BlinkRemote:FireServer(buffer.fromstring(string.char(29, 130)), {mixTable}) -- v106: log 1 do processar (usuario)
		task.wait(0.8) -- v116: gap maior entre os 2 logs (abrir -> confirmar processar)
		BlinkRemote:FireServer(buffer.fromstring(string.char(35)), {mixTable}) -- v106: log 2 do processar (usuario)
		boloProcessando = true
		boloProcessandoDesde = os.clock()
		return true
	end
	-- v118: coleta do bolo pronto fica no topo do ciclo (antes dos ingredientes)
	if os.clock() - boloProcessandoDesde > 12 then boloProcessando = false end -- v116: travou (Busy preso/processo nao andou) -> redispara no proximo ciclo; antes este reset nunca era alcancado
	if mixTable:GetAttribute("Processing") or mixTable:GetAttribute("Busy") then
		setFarmStatus("Misturando bolo...")
		return true
	end
	setFarmStatus("Bolo montado - aguardando processar...")
	return true
end

local function loopBolo() -- v104 (Testes)
	farmBoloRodando = true
	while farmBoloOn do
		local ok, err = pcall(cicloBolo)
		if not ok then
			setFarmStatus("Erro no farm bolo (vendo log)...")
			warn("[FarmBolo] erro ciclo: " .. tostring(err))
		end
		task.wait(1)
	end
	farmBoloRodando = false
end
local function loopFarm()
	farmRodando = true
	while farmOn do
		local ok, err = pcall(cicloFarm)
		if not ok then
			setFarmStatus("Erro no farm (vendo log)...")
			warn("[FarmOvo] erro ciclo: " .. tostring(err)) -- v37 diag
		end
		task.wait(0.5)
	end
	farmRodando = false
end

connect(farmToggle.Activated, function()
	local okT, errT = pcall(function() -- v37 diag: captura erro do toggle com linha
		farmOn = not farmOn
		farmToggle.Text = farmOn and "FARM OVO: ON" or "FARM OVO: OFF"
		farmToggle.BackgroundColor3 = farmOn and Color3.fromRGB(35,150,95) or Color3.fromRGB(155,45,55)
		if farmOn then farmPipocaOn = false; farmPipocaToggle.Text = "FARM PIPOCA: OFF"; farmPipocaToggle.BackgroundColor3 = Color3.fromRGB(155,45,55); farmBoloOn = false; farmBoloToggle.Text = "FARM BOLO: OFF"; farmBoloToggle.BackgroundColor3 = Color3.fromRGB(155,45,55) end -- v81/v104: um farm por vez
		if farmOn and not farmRodando then
			task.spawn(loopFarm)
		elseif not farmOn then
			setFarmStatus("Parado")
			irParaPonto(DESLIGAR_POS) -- v46: desligar fica parado nesse ponto
		end
	end)
	if not okT then warn("[FarmOvo] erro toggle: " .. tostring(errT)) end
end)

connect(farmPipocaToggle.Activated, function() -- v81 (Testes)
	local okT, errT = pcall(function()
		farmPipocaOn = not farmPipocaOn
		if farmPipocaOn then farmOn = false; farmToggle.Text = "FARM OVO: OFF"; farmToggle.BackgroundColor3 = Color3.fromRGB(155,45,55); farmBoloOn = false; farmBoloToggle.Text = "FARM BOLO: OFF"; farmBoloToggle.BackgroundColor3 = Color3.fromRGB(155,45,55) end -- v81/v104: um farm por vez
		farmPipocaToggle.Text = farmPipocaOn and "FARM PIPOCA: ON" or "FARM PIPOCA: OFF"
		farmPipocaToggle.BackgroundColor3 = farmPipocaOn and Color3.fromRGB(35,150,95) or Color3.fromRGB(155,45,55)
		if farmPipocaOn and not farmPipocaRodando then
			task.spawn(loopPipoca)
		elseif not farmPipocaOn then
			pipocaMilhoNaPanela = false; pipocaCaixaNaPanela = false -- v83
			setFarmStatus("Parado")
			irParaPonto(DESLIGAR_POS)
		end
	end)
	if not okT then warn("[FarmPipoca] erro toggle: " .. tostring(errT)) end
end)

connect(farmBoloToggle.Activated, function() -- v104 (Testes)
	local okT, errT = pcall(function()
		farmBoloOn = not farmBoloOn
		if farmBoloOn then farmOn = false; farmToggle.Text = "FARM OVO: OFF"; farmToggle.BackgroundColor3 = Color3.fromRGB(155,45,55); farmPipocaOn = false; farmPipocaToggle.Text = "FARM PIPOCA: OFF"; farmPipocaToggle.BackgroundColor3 = Color3.fromRGB(155,45,55) end -- v104: um farm por vez
		farmBoloToggle.Text = farmBoloOn and "FARM BOLO: ON" or "FARM BOLO: OFF"
		farmBoloToggle.BackgroundColor3 = farmBoloOn and Color3.fromRGB(35,150,95) or Color3.fromRGB(155,45,55)
		if farmBoloOn and not farmBoloRodando then
			task.spawn(loopBolo)
		elseif not farmBoloOn then
			for k in pairs(boloFeitos) do boloFeitos[k] = nil end -- v104: reset das etapas
			boloProcessando = false -- v106
			setFarmStatus("Parado")
			irParaPonto(DESLIGAR_POS)
		end
	end)
	if not okT then warn("[FarmBolo] erro toggle: " .. tostring(errT)) end
end)

env.YangFarmCleanup = function()
	farmOn = false
	farmPipocaOn = false -- v81
	farmBoloOn = false -- v104
end
warn("[FarmOvo] modulo carregado") -- v37 diag
end)()

