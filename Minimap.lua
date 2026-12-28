local name, ns = ...
local icon=ns.art("Icon")
local loader = CreateFrame("Frame")
local db, button, library, launcher

ns.onTheme(function()
    icon=ns.art("Icon")
    if launcher then launcher.icon=icon end
    if button then button:SetNormalTexture(icon) end
end)

local function tooltip(t, onMap)
    if ns.originalTheme() then t:AddLine("EmoteWheel",.38,1,.90)
    elseif ns.dragonTheme() then t:AddLine("EmoteWheel",.85,.68,1)
    else t:AddLine("EmoteWheel",1,.82,.3) end
    t:AddLine(onMap and ns.L[5] or ns.mapText[2],1,1,1)
    t:AddLine(ns.L[6],.85,.8,.68)
end

function ns.setMapShown(show)
    db.hide=not show
    if library then
        if db.hide then library:Hide(name) else library:Show(name) end
    else
        button:SetShown(not db.hide)
    end
    if ns.refreshSettings then ns.refreshSettings() end
end

function ns.toggleMap()
    ns.setMapShown(db.hide==true)
end

local function click(_,key)
    ns.tip:Hide()
    if key=="RightButton" then ns.toggleSettings() else EmoteWheel_Toggle() end
end

local function place()
    local a=math.rad(db.minimapPos)
    local x,y=math.cos(a),math.sin(a)
    if GetMinimapShape and GetMinimapShape()=="SQUARE" then
        local factor=math.max(math.abs(x),math.abs(y))
        x,y=x/factor,y/factor
    end
    button:ClearAllPoints()
    button:SetPoint("CENTER",Minimap,"CENTER",x*(Minimap:GetWidth()/2+4),y*(Minimap:GetHeight()/2+4))
end

local function drag()
    local x,y=GetCursorPosition()
    local cx,cy=Minimap:GetCenter()
    local scale=Minimap:GetEffectiveScale()
    if cx then
        db.minimapPos=math.deg(math.atan2(y/scale-cy,x/scale-cx))%360
        place()
    end
end

-- Panels discover this launcher independently of the minimap visibility flag.
local function registerLauncher()
    if launcher then return end
    local broker=LibStub and LibStub("LibDataBroker-1.1",true)
    if not broker then return end
    launcher=broker:NewDataObject(name,{
        type="launcher",label=name,text=name,icon=icon,OnClick=click,
        OnTooltipShow=function(t)
            tooltip(t,library and t==_G.LibDBIconTooltip)
        end,
    })
    loader:UnregisterEvent("ADDON_LOADED")
end

local function init()
    EmoteWheelDB=EmoteWheelDB or {}
    db=EmoteWheelDB
    ns.applyTheme()
    db.minimapPos=db.minimapPos or 152
    if launcher then
        library=LibStub("LibDBIcon-1.0",true)
        if library then
            library:Register(name,launcher,db)
            return
        end
    end
    button=CreateFrame("Button","EmoteWheelMinimapButton",Minimap)
    button:SetSize(32,32)
    button:SetFrameLevel(9)
    button:SetNormalTexture(icon)
    button:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
    button:RegisterForClicks("LeftButtonUp","RightButtonUp")
    button:RegisterForDrag("LeftButton")
    button:SetScript("OnClick",click)
    button:SetScript("OnEnter",function(self)
        ns.tip:SetOwner(self,"ANCHOR_LEFT")
        tooltip(ns.tip,true)
        ns.tip:Show()
    end)
    button:SetScript("OnLeave",function() ns.tip:Hide() end)
    button:SetScript("OnDragStart",function(self)
        ns.tip:Hide()
        self:SetScript("OnUpdate",drag)
    end)
    button:SetScript("OnDragStop",function(self) self:SetScript("OnUpdate",nil) end)
    place()
    button:SetShown(not db.hide)
end
loader:RegisterEvent("PLAYER_LOGIN")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent",function(self,event)
    registerLauncher()
    if event=="PLAYER_LOGIN" then
        self:UnregisterEvent("PLAYER_LOGIN")
        init()
    end
end)
registerLauncher()
