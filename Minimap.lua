local name, ns = ...
local icon = "Interface\\AddOns\\EmoteWheel\\Media\\Icon.png"
local loader = CreateFrame("Frame")
local db, button, library

local function tooltip(t)
    t:AddLine("EmoteWheel",1,.82,.3)
    t:AddLine(ns.L[5],1,1,1)
    t:AddLine(ns.L[6],.75,.85,.85)
end

function ns.toggleMap()
    db.hide=not db.hide
    if library then
        if db.hide then library:Hide(name) else library:Show(name) end
    else
        button:SetShown(not db.hide)
    end
end

local function click(_,key)
    GameTooltip:Hide()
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

local function init()
    EmoteWheelDB=EmoteWheelDB or {}
    db=EmoteWheelDB
    db.minimapPos=db.minimapPos or 152
    local broker=LibStub and LibStub("LibDataBroker-1.1",true)
    if broker then
        local launcher=broker:NewDataObject(name,{
            type="launcher",label=name,icon=icon,OnClick=click,OnTooltipShow=tooltip,
        })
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
        GameTooltip:SetOwner(self,"ANCHOR_LEFT")
        tooltip(GameTooltip)
        GameTooltip:Show()
    end)
    button:SetScript("OnLeave",function() GameTooltip:Hide() end)
    button:SetScript("OnDragStart",function(self)
        GameTooltip:Hide()
        self:SetScript("OnUpdate",drag)
    end)
    button:SetScript("OnDragStop",function(self) self:SetScript("OnUpdate",nil) end)
    place()
    button:SetShown(not db.hide)
end
loader:RegisterEvent("PLAYER_LOGIN")
loader:SetScript("OnEvent",init)
