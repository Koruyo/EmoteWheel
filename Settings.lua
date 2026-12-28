local _,ns=...
local L=ns.settingsText
local panel
local rowsPerPage=6
ns.minSize,ns.maxSize=60,160

local function label(parent,text,x,y,font)
    local t=parent:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
    t:SetPoint("TOPLEFT",x,-y)
    ns.themeFont(t,font or "GameFontHighlight",font=="GameFontHighlightSmall" and 13 or 14)
    t:SetText(text)
    return t
end

local function button(parent,text,x,y,width,action)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    ns.skinButton(b)
    b:SetSize(width,25)
    b:SetPoint("TOPLEFT",x,-y)
    b:SetText(text)
    b:SetScript("OnClick",action)
    return b
end

local function check(parent,x,y,action,name)
    local c=CreateFrame("CheckButton",name,parent,"UICheckButtonTemplate")
    c:SetSize(28,28)
    c:SetPoint("TOPLEFT",x,-y)
    c:SetScript("OnClick",function(self) action(self:GetChecked()) end)
    return c
end

local function percentSlider(frame,name,title,y,minimum,maximum,step,initial,save)
    label(frame,title,22,y,"GameFontNormal")
    local percent=label(frame,initial.."%",482,y)
    local slider=CreateFrame("Slider",name,frame)
    slider:SetSize(302,22)
    slider:SetPoint("TOPLEFT",158,5-y)
    slider:SetOrientation("HORIZONTAL")
    slider:SetMinMaxValues(minimum,maximum)
    slider:SetValueStep(step)
    slider:SetObeyStepOnDrag(true)
    local rail=slider:CreateTexture(nil,"BACKGROUND")
    rail:SetPoint("CENTER")
    rail:SetSize(302,5)
    ns.onTheme(function(original)
        if ns.dragonTheme() then rail:SetColorTexture(.56,.15,.93,1)
        elseif original then rail:SetColorTexture(.16,.3,.38,1)
        else rail:SetColorTexture(.37,.32,.23,1) end
    end)
    slider:SetThumbTexture("Interface\\Buttons\\UI-SliderBar-Button-Horizontal")
    slider:GetThumbTexture():SetSize(30,30)
    slider:SetValue(initial)
    slider:SetScript("OnValueChanged",function(_,value)
        local rounded=math.floor(value/step+.5)*step
        percent:SetText(rounded.."%")
        save(rounded)
    end)
    return slider
end

local function createPanel()
    local frame=CreateFrame("Frame","EmoteWheelSettings",UIParent,"BackdropTemplate")
    frame:Hide()
    local compactHeight,soundHeight=274,472
    frame:SetSize(554,compactHeight)
    frame:SetPoint("TOP",UIParent,"CENTER",ns.settingsOffset(554,ns.maxSize),soundHeight/2)
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:EnableMouse(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart",frame.StartMoving)
    frame:SetScript("OnDragStop",function(self)
        self:StopMovingOrSizing()
        -- Keep the tab bar in place when the sound list expands downwards.
        local x=self:GetCenter()
        local y=self:GetTop()
        self:ClearAllPoints()
        self:SetPoint("TOP",UIParent,"BOTTOMLEFT",x,y)
    end)
    ns.styleDialog(frame,"EmoteWheel")
    table.insert(UISpecialFrames,"EmoteWheelSettings")
    local pagesByTab,tabs={},{}
    local function section(name)
        local page=CreateFrame("Frame","EmoteWheelSettings"..name,frame)
        page:SetAllPoints(frame)
        page:Hide()
        pagesByTab[#pagesByTab+1]=page
        return page
    end
    local general=section("General")
    local design=section("Design")
    local sounds=section("Sounds")
    local activeTab
    local rule=frame:CreateTexture(nil,"ARTWORK")
    rule:SetPoint("TOP",0,-64)
    rule:SetSize(514,1)
    local jewel=frame:CreateTexture(nil,"OVERLAY")
    jewel:SetPoint("CENTER",rule,"CENTER")
    jewel:SetSize(44,17)
    jewel:SetTexture("Interface\\AddOns\\EmoteWheel\\Media\\Onyxia\\Hub.tga")
    ns.onTheme(function(original)
        jewel:SetShown(ns.dragonTheme())
        if ns.dragonTheme() then rule:SetColorTexture(.76,.54,1,.8)
        elseif original then rule:SetColorTexture(.26,.88,.8,.55)
        else rule:SetColorTexture(1,.82,.36,.5) end
    end)

    local map=check(general,18,73,function(on) ns.setMapShown(on) end,"EmoteWheelShowMinimap")
    label(general,ns.mapText[1],48,81,"GameFontNormal")
    local explanation=label(general,ns.mapText[3],48,103,"GameFontHighlightSmall")
    explanation:SetWidth(480)
    explanation:SetJustifyH("LEFT")
    explanation:SetMaxLines(3)
    map:SetScript("OnEnter",function(self)
        ns.tip:SetOwner(self,"ANCHOR_RIGHT")
        ns.tip:AddLine(ns.mapText[1],1,.82,.36)
        ns.tip:AddLine(ns.mapText[3],1,1,1,true)
        ns.tip:Show()
    end)
    map:SetScript("OnLeave",function() ns.tip:Hide() end)
    local autoClose=check(general,18,251,function(on)
        EmoteWheelDB.closeOnLeave=on or false
    end,"EmoteWheelCloseOnLeave")
    local autoLabel=label(general,ns.closeText[1],48,259)
    autoLabel:SetWidth(480)
    autoLabel:SetJustifyH("LEFT")
    autoClose:SetScript("OnEnter",function(self)
        ns.tip:SetOwner(self,"ANCHOR_RIGHT")
        ns.tip:AddLine(ns.closeText[1],1,.82,.36,true)
        ns.tip:AddLine(ns.closeText[2],1,1,1,true)
        ns.tip:Show()
    end)
    autoClose:SetScript("OnLeave",function() ns.tip:Hide() end)
    local lock=check(design,18,218,function(on)
        EmoteWheelDB.wheelLocked=on
        ns.refreshSettings()
    end,"EmoteWheelLock")
    label(design,ns.lockText,48,226)
    label(design,ns.themeText[1],22,84,"GameFontNormal")
    local function themeOption(x,width,text,id)
        local b=button(design,text,x,77,width,function()
            EmoteWheelDB.theme=id
            ns.hideWheelPreview()
            ns.applyTheme()
            ns.refreshSettings()
            ns.showWheelPreview(frame)
        end)
        b:SetScript("OnEnter",function() ns.showWheelPreview(frame) end)
        b:SetScript("OnLeave",ns.hideWheelPreview)
        return b
    end
    local dragon=themeOption(158,144,ns.dragonName,"dragon")
    local wow=themeOption(308,88,"WoW","wow")
    local original=themeOption(402,132,ns.themeText[2],"original")
    local position=ns.positionText
    label(design,position[1],22,120,"GameFontNormal")
    local function option(x,width,text,atCursor)
        return button(design,text,x,113,width,function()
            EmoteWheelDB.openAtCursor=atCursor
            ns.refreshSettings()
        end)
    end
    local atCursor=option(158,161,position[2],true)
    local atSaved=option(325,209,position[3],false)
    local function mark(b,text,selected,locked)
        b:SetText(selected and "|cffffd36b"..text.."|r" or text)
        if not locked then
            b:SetButtonState(selected and "PUSHED" or "NORMAL",selected)
            b.refreshSkin()
        end
    end
    local hovering,dragging=false,false
    local function wheelSlider(name,title,y,min,max,initial,field)
        local slider=percentSlider(design,name,title,y,min,max,5,initial,function(value)
            EmoteWheelDB[field]=value
            if hovering or dragging then ns.showWheelPreview(frame) end
        end)
        slider:SetScript("OnEnter",function()
            hovering=true
            ns.showWheelPreview(frame)
        end)
        slider:SetScript("OnLeave",function()
            hovering=false
            if not dragging then ns.hideWheelPreview() end
        end)
        slider:SetScript("OnMouseDown",function(_,key)
            if key=="LeftButton" then
                dragging=true
                ns.showWheelPreview(frame)
            end
        end)
        slider:SetScript("OnMouseUp",function(_,key)
            if key=="LeftButton" then
                dragging=false
                if not hovering then ns.hideWheelPreview() end
            end
        end)
    end
    wheelSlider("EmoteWheelSize",ns.wheelSizeLabel,157,ns.minSize,ns.maxSize,ns.wheelSize(),"wheelSize")
    wheelSlider("EmoteWheelTransparency",ns.transparencyLabel,193,0,90,ns.transparency(),"transparency")

    local master=check(sounds,18,71,function(on) ns.setMuted(not on) end)
    label(sounds,L[1],48,79)
    percentSlider(sounds,"EmoteWheelVolume",L[2],111,0,100,10,ns.volume(),function(level)
        if level==ns.volume() then return end
        ns.stopEffect()
        EmoteWheelDB.volume=level
        ns.refreshSettings()
    end)
    local search=CreateFrame("EditBox","EmoteWheelSoundSearch",sounds,"InputBoxTemplate")
    search:SetSize(496,28)
    search:SetPoint("TOPLEFT",30,-139)
    search:SetAutoFocus(false)
    local hint=label(search,L[3],2,8,"GameFontDisable")
    search:SetScript("OnEscapePressed",function(self) self:SetText("") self:ClearFocus() end)
    search:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)

    local resetHotkeys=ns.createHotkeys(general,search,label)
    frame:SetScript("OnShow",function() resetHotkeys() end)
    local all,filtered,rows=ns.soundList(),{},{}
    local page,pages=1,1
    local status=label(sounds,"",0,0,"GameFontNormal")
    status:ClearAllPoints()
    status:SetPoint("BOTTOM",0,23)
    local empty=label(sounds,L[5],26,197)
    local function turn(delta)
        page=math.max(1,math.min(pages,page+delta))
        ns.refreshSettings()
    end
    local prev=button(sounds,"<",18,429,58,function() turn(-1) end)
    local nextPage=button(sounds,">",478,429,58,function() turn(1) end)
    sounds:EnableMouseWheel(true)
    sounds:SetScript("OnMouseWheel",function(_,delta) turn(delta>0 and -1 or 1) end)

    for i=1,rowsPerPage do
        local row=CreateFrame("Frame",nil,sounds)
        rows[i]=row
        row:SetSize(518,39)
        row:SetPoint("TOPLEFT",18,-174-(i-1)*41)
        ns.styleRow(row,i)
        row.check=check(row,3,5,function(on)
            ns.setEnabled(row.item.id,on)
            ns.refreshSettings()
        end)
        row.icon=row:CreateTexture(nil,"ARTWORK")
        row.icon:SetSize(29,29)
        row.icon:SetPoint("LEFT",35,0)
        ns.emoteTexture(row.icon)
        row.title=label(row,"",76,4)
        row.desc=label(row,"",76,23,"GameFontHighlightSmall")
        for _,field in ipairs({row.title,row.desc}) do
            field:SetWidth(310)
            field:SetJustifyH("LEFT")
            field:SetMaxLines(1)
        end
        ns.onTheme(function(original)
            if original then row.desc:SetTextColor(.65,.76,.82)
            else row.desc:SetTextColor(.8,.76,.69) end
        end)
        row.preview=button(row,L[4],393,7,119,function() ns.preview(row.item.id) end)
        row:EnableMouse(true)
        row:SetScript("OnEnter",function(self)
            ns.tip:SetOwner(self,"ANCHOR_RIGHT",self.item.icon)
            ns.tip:AddLine(self.item.title,1,.82,.36)
            ns.tip:AddLine(self.item.description,1,1,1,true)
            ns.tip:Show()
        end)
        row:SetScript("OnLeave",function() ns.tip:Hide() end)
    end

    function ns.refreshSettings()
        local locked=EmoteWheelDB.wheelLocked or false
        autoClose:SetChecked(EmoteWheelDB.closeOnLeave or false)
        lock:SetChecked(locked)
        atCursor:SetEnabled(not locked)
        atSaved:SetEnabled(not locked)
        if locked then EmoteWheelSize:Disable() else EmoteWheelSize:Enable() end
        EmoteWheelSize:SetAlpha(locked and .45 or 1)
        mark(dragon,ns.dragonName,ns.dragonTheme())
        mark(wow,"WoW",not ns.originalTheme() and not ns.dragonTheme())
        mark(original,ns.themeText[2],ns.originalTheme())
        mark(atCursor,position[2],ns.opensAtCursor(),locked)
        mark(atSaved,position[3],not ns.opensAtCursor(),locked)
        master:SetChecked(not EmoteWheelDB.muteEffects)
        map:SetChecked(not EmoteWheelDB.hide)
        status:SetText(page.." / "..pages)
        empty:SetShown(#filtered==0)
        prev:SetEnabled(page>1)
        nextPage:SetEnabled(page<pages)
        for i,row in ipairs(rows) do
            local item=filtered[(page-1)*rowsPerPage+i]
            row.item=item
            row:SetShown(item~=nil)
            if item then
                local enabled=ns.enabled(item.id)
                row.check:SetChecked(enabled)
                row.title:SetText(item.title)
                row.desc:SetText(item.description)
                row.title:SetTextColor(enabled and 1 or .52,enabled and .88 or .52,enabled and .58 or .52)
                row.preview:SetEnabled(ns.volume()>0)
                row.icon:SetShown(item.icon~=nil)
                if item.icon then
                    local u,v=item.icon%16/16,math.floor(item.icon/16)/16
                    row.icon:SetTexCoord(u,u+1/16,v,v+1/16)
                end
            end
        end
    end
    local function filter()
        local query=ns.fold(search:GetText())
        hint:SetShown(query=="")
        filtered={}
        for _,item in ipairs(all) do
            if item.search:find(query,1,true) then filtered[#filtered+1]=item end
        end
        page,pages=1,math.max(1,math.ceil(#filtered/rowsPerPage))
        ns.refreshSettings()
    end
    search:SetScript("OnTextChanged",filter)
    local function clearInteraction()
        hovering,dragging=false,false
        ns.hideWheelPreview()
        resetHotkeys()
        ns.stopEffect()
        search:ClearFocus()
        ns.tip:Hide()
    end
    frame:SetScript("OnHide",clearInteraction)
    local function selectTab(index)
        if activeTab==index then return end
        if activeTab then clearInteraction() end
        activeTab=index
        frame:SetHeight(index==1 and 306 or pagesByTab[index]==sounds and soundHeight or compactHeight)
        for i,sectionFrame in ipairs(pagesByTab) do
            sectionFrame:SetShown(i==index)
            mark(tabs[i],ns.settingsTabs[i],i==index)
        end
    end
    for i,title in ipairs(ns.settingsTabs) do
        tabs[i]=button(frame,title,18+(i-1)*175,30,168,function() selectTab(i) end)
    end
    filter()
    selectTab(1)
    return frame
end

function ns.toggleSettings()
    if not panel then panel=createPanel() end
    if panel:IsShown() then panel:Hide() return end
    EmoteWheelFrame:Hide()
    if EmoteWheelList then EmoteWheelList:Hide() end
    ns.refreshSettings()
    panel:Show()
end

-- Bindings.xml runs outside the private addon namespace.
function EmoteWheel_ToggleSettings()
    ns.toggleSettings()
end
