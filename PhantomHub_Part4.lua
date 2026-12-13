local env = getgenv and getgenv() or _G
local S = env.PhantomShared
local gui = S.gui
local create = S.create
local label = S.label
local button = S.button
local round = S.round
local connect = S.connect
local white = S.white
local purple = S.purple
local green = S.green
local red = S.red
local muted = S.muted
local TweenService = S.TweenService
local Players = S.Players
local player = S.player
-- PHANTOM | NO SPREAD / NO RECOIL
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

