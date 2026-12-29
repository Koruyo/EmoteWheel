local _, ns = ...
local wheel = CreateFrame("Frame", "EmoteWheelFrame", UIParent)
wheel:Hide()
-- Limit input capture to the wheel, even when it stays open.
wheel:SetFrameStrata("FULLSCREEN_DIALOG")
wheel:EnableMouse(true)
local radius, margin = 220, 80
local closeDistance
local closeArmed = false

local disk = CreateFrame("Frame", nil, wheel)
disk:SetSize(radius*2,radius*2)
local function texture(layer, file, size)
    local t = disk:CreateTexture(nil,layer)
    if file=="Emotes" then
        ns.emoteTexture(t)
    elseif file then
        ns.onTheme(function() t:SetTexture(ns.art(file)) end)
    end
    t:SetSize(size,size)
    t:SetPoint("CENTER")
    return t
end
local ring=texture("BACKGROUND","Wheel",440)
-- The illustration includes the wings. Keep the circular part centered on the hit zones.
local crestSpace=14
local aura=texture("BACKGROUND",nil,460)
aura:SetTexture(ns.art("Wheel"))
aura:SetBlendMode("ADD")
local sparks={}
for i=1,10 do
    local spark=texture("OVERLAY",nil,5+i%4)
    spark:SetTexture("Interface\\AddOns\\EmoteWheel\\Media\\Onyxia\\Ember.tga")
    spark:SetBlendMode("ADD")
    sparks[i]=spark
end
local clock=0
local function animate(_,elapsed)
    clock=clock+elapsed
    aura:SetAlpha(.09+.07*math.sin(clock*1.6))
    for i,spark in ipairs(sparks) do
        local phase=(clock*(.26+.035*(i%4))+i*.618)%1
        local angle=i*1.94
        local r=202+8*phase
        spark:SetPoint("CENTER",r*math.sin(angle)+3*math.sin(phase*6+i),r*math.cos(angle)+21*phase)
        spark:SetAlpha(math.sin(phase*math.pi))
    end
end
local function effects()
    local active=ns.dragonTheme() and not InCombatLockdown()
    aura:SetShown(active)
    for _,spark in ipairs(sparks) do spark:SetShown(active) end
    disk:SetScript("OnUpdate",active and animate or nil)
    if active then animate(disk,0) end
end
disk:RegisterEvent("PLAYER_REGEN_DISABLED")
disk:RegisterEvent("PLAYER_REGEN_ENABLED")
disk:SetScript("OnEvent",effects)
ns.onTheme(function()
    local size=ns.dragonTheme() and 460 or 440
    ring:SetSize(size,size)
    aura:SetTexture(ns.art("Wheel"))
    effects()
end)
-- The highlight sits on the scaled disk and never intercepts mouse input.
local moveRim=texture("OVERLAY",nil,2*radius)
moveRim:Hide()
ns.onTheme(function(original)
    local dragon=ns.dragonTheme()
    local folder=dragon and "Onyxia\\" or ""
    moveRim:SetTexture("Interface\\AddOns\\EmoteWheel\\Media\\"..folder.."MoveRim.tga")
    if dragon then moveRim:SetVertexColor(.91,.53,1)
    elseif original then moveRim:SetVertexColor(.30,1,.91)
    else moveRim:SetVertexColor(1,.83,.33) end
end)
local logo = texture("ARTWORK","Icon",41)
logo:SetPoint("CENTER",0,10)
local center = disk:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
center:SetPoint("CENTER",0,-20)
ns.themeFont(center,"GameFontNormalSmall",16)
local slots, history = {}, {}
local root, current, hover
local pins, favorites, togglePin, movePin
local shortcuts, targets, speakers = {}, {}, {}
local drag, adjustment
local ghost=texture("OVERLAY","Emotes",34)
ghost:SetAlpha(.85)
ghost:Hide()
local function glyph(t, id)
    local u,v=id%16/16,math.floor(id/16)/16
    t:SetTexCoord(u,u+1/16,v,v+1/16)
end
local function star(size)
    local t=texture("OVERLAY","Emotes",size)
    glyph(t,87) -- glowing star from AWE
    return t
end
local hub=star(36)
for i=1,8 do
    local label = disk:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    ns.themeFont(label,"GameFontHighlight",15)
    label:SetWidth(102)
    label:SetMaxLines(2)
    slots[i] = {bg=texture("BORDER",nil,440), icon=texture("ARTWORK","Emotes",47), label=label, badge=star(19), voice=texture("OVERLAY","Speaker",21)}
    local a=(i-1)*math.pi/4
    local t=texture("ARTWORK","Emotes",32)
    t:SetPoint("CENTER",52*math.sin(a),52*math.cos(a))
    shortcuts[i]=t
    speakers[i]=texture("OVERLAY","Speaker",14)
    speakers[i]:SetPoint("CENTER",t,"CENTER",-10,10)
    local target=texture("BORDER","Wheel",36)
    target:SetPoint("CENTER",t,"CENTER")
    target:Hide()
    targets[i]=target
end

-- Outer sectors use 1..8, inner shortcuts use 9..16.
local function entry(index)
    if index>8 then return pins[index-8] end
    return current[index]
end

local function hideTip()
    if ns.tip:IsOwned(disk) then ns.tip:Hide() end
end
local function cancelDrag()
    if not drag then return end
    shortcuts[drag.from]:SetAlpha(1)
    ghost:Hide()
    for _,target in ipairs(targets) do target:Hide() end
    drag=nil
    hover=nil
end

local syncMacro
wheel:SetScript("OnHide",function()
    syncMacro(false)
    adjustment=nil
    cancelDrag()
    moveRim:Hide()
    ns.tip:Hide()
end)

local function hint(index)
    hideTip()
    if index==-2 then
        ns.tip:SetOwner(disk,"ANCHOR_CURSOR")
        ns.tip:AddLine(ns.moveHint,1,.85,.45)
        ns.tip:Show()
        return
    end
    local item=entry(index)
    local title,info
    if item and item.token then
        title=item.label
        info=ns.favText[item.pin and 3 or 2]
    elseif current==root and index==0 then
        title=ns.favText[1].." ("..#favorites.."/8)"
        info=ns.favText[#favorites==8 and 4 or 2]
    else
        return
    end
    local x=disk:GetCenter()
    ns.tip:SetOwner(disk,x*disk:GetScale()>UIParent:GetWidth()/2 and "ANCHOR_LEFT" or "ANCHOR_RIGHT",item and item.icon)
    ns.tip:AddLine(title,1,.82,.36)
    if item and item.token then ns.chatHint(item) end
    if item and ns.hasVoice(item.token) then ns.tip:AddLine(ns.nativeHint,.55,1,.45,true) end
    if index>8 then ns.tip:AddLine(ns.dragHint,1,.82,.34,true) end
    ns.tip:AddLine(info,1,1,1,true)
    ns.tip:Show()
end

local function selectSlot(index)
    if hover==index then return end
    hover=index
    moveRim:SetShown(index==-2)
    hint(index)
    if current==root then
        for i,t in ipairs(shortcuts) do
            local size=index==8+i and 38 or 32
            t:SetSize(size,size)
        end
    end
    local original,dragon=ns.originalTheme(),ns.dragonTheme()
    for i=1,#current do
        local s=slots[i]
        if i==index then
            if dragon then
                s.bg:SetVertexColor(.85,.13,1,.91)
                s.label:SetTextColor(1,.87,.61)
            elseif original then
                s.bg:SetVertexColor(.49,1,.89)
                s.label:SetTextColor(1,.93,.58)
            else
                s.bg:SetVertexColor(1,.74,.28)
                s.label:SetTextColor(1,1,1)
            end
            s.icon:SetSize(53,53)
        else
            if dragon then
                s.bg:SetVertexColor(.59,.31,.74,.53)
                s.label:SetTextColor(.96,.90,.83)
            elseif original then
                s.bg:SetVertexColor(.29,.38,.48)
                s.label:SetTextColor(.96,.97,1)
            else
                s.bg:SetVertexColor(.46,.44,.4)
                s.label:SetTextColor(1,.82,.18)
            end
            s.icon:SetSize(47,47)
        end
    end
    if dragon and index~=0 then center:SetTextColor(.95,.81,.61)
    else center:SetTextColor(1,index==0 and 1 or .82,index==0 and 1 or .36) end
end

function ns.viewButton(parent,name,icon,title,action)
    local button=CreateFrame("Button",name,parent)
    button:SetSize(30,30)
    ns.onTheme(function()
        button:SetNormalTexture(ns.art(icon))
        button:SetHighlightTexture(ns.art(icon),"ADD")
    end)
    button:SetScript("OnEnter",function(self)
        ns.tip:SetOwner(self,"ANCHOR_RIGHT")
        ns.tip:AddLine(title,1,.85,.45)
        ns.tip:Show()
    end)
    button:SetScript("OnLeave",function() ns.tip:Hide() end)
    button:SetScript("OnClick",function()
        ns.tip:Hide()
        if action then action() end
    end)
    return button
end

local listButton=ns.viewButton(disk,"EmoteWheelListButton","List",ns.listText[1],function() ns.toggleList() end)
local closeButton=ns.viewButton(disk,"EmoteWheelCloseButton","Close",ns.L[3],function() wheel:Hide() end)
local settingsButton=ns.viewButton(disk,"EmoteWheelSettingsButton","Settings",BINDING_NAME_EMOTEWHEEL_SETTINGS,ns.toggleSettings)
local resizeButton=ns.viewButton(disk,"EmoteWheelResizeButton","Resize",ns.wheelSizeLabel)
settingsButton:SetPoint("CENTER",-174,-174)
resizeButton:SetPoint("CENTER",174,-174)
-- All corners stay inside the 80 UI-pixel exit margin even at 160%.
listButton:SetSize(32,32)
closeButton:SetSize(32,32)
listButton:SetPoint("CENTER",-174,174)
closeButton:SetPoint("CENTER",174,174)

local function showPage(page)
    current=page
    local home=page==root
    local interactive=disk:GetParent()==wheel
    listButton:SetShown(interactive)
    closeButton:SetShown(interactive)
    settingsButton:SetShown(interactive)
    resizeButton:SetShown(interactive and not EmoteWheelDB.wheelLocked)
    hub:SetShown(home and #favorites>0)
    center:SetShown(not home)
    logo:SetShown(not home or #favorites==0)
    for i,t in ipairs(shortcuts) do
        t:SetShown(home and pins[i]~=nil)
        speakers[i]:SetShown(home and pins[i]~=nil and ns.hasVoice(pins[i].token))
        if pins[i] then glyph(t,pins[i].icon) end
    end
    if ns.dragonTheme() then
        logo:SetTexture(ns.art("Hub"))
        logo:SetSize(109,45)
    else
        logo:SetTexture(ns.art("Icon"))
        logo:SetSize(41,41)
    end
    logo:SetPoint("CENTER",0,home and 0 or 10)
    center:SetText(ns.L[2])
    for i,s in ipairs(slots) do
        local item=page[i]
        s.bg:SetShown(item~=nil)
        s.icon:SetShown(item~=nil)
        s.label:SetShown(item~=nil)
        s.voice:SetShown(item~=nil and ns.hasVoice(item.token))
        s.badge:SetShown(item~=nil and item.pin~=nil and page~=favorites)
        if item then
            local angle = (i-1)*2*math.pi/#page
            local distance=ns.dragonTheme() and (i==1 and 116 or 128) or 136
            local x,y = distance*math.sin(angle),distance*math.cos(angle)
            local diameter=ns.dragonTheme() and 387 or 440
            s.bg:SetSize(diameter,diameter)
            s.bg:SetTexture(ns.art("Sector"..math.max(2,#page)))
            s.bg:SetRotation(-angle)
            glyph(s.icon,item.icon)
            s.voice:SetPoint("CENTER",x-21,y+26)
            s.badge:SetPoint("CENTER",x+21,y+26)
            s.icon:ClearAllPoints()
            s.icon:SetPoint("CENTER",x,y+10)
            s.label:ClearAllPoints()
            s.label:SetPoint("TOP",disk,"CENTER",x,y-18)
            s.label:SetText(item.label)
        end
    end
    hover=nil
    selectSlot(-1)
end

local function cursor()
    local x,y=GetCursorPosition()
    local scale=UIParent:GetEffectiveScale()
    return x/scale,y/scale
end

local function pointer()
    local x,y=cursor()
    local cx,cy=disk:GetCenter()
    if cx then return x/disk:GetScale()-cx,y/disk:GetScale()-cy end
end

local function hit(x,y)
    if not x then return -1 end
    local r=x*x+y*y
    if r<75*75 then
        if current==root and r>=32*32 and r<=71*71 then
            local slot=math.floor(math.atan2(x,y)*4/math.pi+.5)%8+1
            if pins[slot] or drag then return 8+slot end
            if #favorites>0 then return -1 end
        end
        return 0
    end
    local edge=ns.dragonTheme() and 178 or 200
    if r>edge*edge then return not EmoteWheelDB.wheelLocked and r<=radius*radius and -2 or -1 end
    local angle=math.atan2(x,y)
    if #current==1 and math.abs(angle)>math.pi/2 then return -1 end
    return math.floor(angle*#current/(2*math.pi)+.5)%#current+1
end

function ns.perform(item)
    local send=C_ChatInfo and C_ChatInfo.PerformEmote or DoEmote
    -- Match ChatFrameEditBoxBaseMixin: a true result means restricted.
    if send(item.token) then
        ns.offerChatCommand(item)
    else
        ns.playEffect(item.token)
    end
end

-- Check again on release so a fast drag between two frames is never a click.
local function updateDrag(x,y)
    if not x then return end
    if not drag.active then
        local dx,dy=x-drag.x,y-drag.y
        if dx*dx+dy*dy<6*6 then return end
        drag.active=true
        closeArmed=false
        selectSlot(-1)
        shortcuts[drag.from]:SetAlpha(.3)
        glyph(ghost,pins[drag.from].icon)
        ghost:Show()
    end
    ghost:SetPoint("CENTER",disk,"CENTER",x,y)
    local slot=hit(x,y)-8
    if drag.target==slot then return end
    drag.target=slot
    for i,target in ipairs(targets) do
        target:SetShown(true)
        target:SetAlpha(i==slot and 1 or .5)
        local size=i==slot and 40 or 34
        target:SetSize(size,size)
    end
end

function ns.wheelSize()
    return EmoteWheelDB.wheelSize or 100
end

function ns.transparency()
    return EmoteWheelDB.transparency or 0
end

local function extraHeight()
    return ns.dragonTheme() and crestSpace or 0
end

local function wheelScale(percent)
    local diameter=radius*2+8
    return math.min(percent/100,UIParent:GetWidth()/diameter,UIParent:GetHeight()/(diameter+extraHeight()))
end

local function applyAppearance()
    disk:SetAlpha(1-ns.transparency()/100)
    disk:SetScale(wheelScale(ns.wheelSize()))
    return disk:GetScale()
end

-- Keep the center in UIParent units while the scaled disk changes size.
local function place(x,y)
    local scale=disk:GetScale()
    local function clamp(pos,max)
        return math.max(radius,math.min(pos/scale,max/scale-radius))
    end
    local cx=clamp(x,UIParent:GetWidth())
    local cy=clamp(y,UIParent:GetHeight()-scale*extraHeight())
    disk:ClearAllPoints()
    disk:SetPoint("CENTER",UIParent,"BOTTOMLEFT",cx,cy)
    wheel:ClearAllPoints()
    wheel:SetPoint("CENTER",UIParent,"BOTTOMLEFT",cx*scale,cy*scale)
    wheel:SetSize(radius*2*scale,radius*2*scale)
    closeDistance=radius+margin/scale
    local xMouse,yMouse=cursor()
    local dx,dy=xMouse/scale-cx,yMouse/scale-cy
    closeArmed=dx and dx*dx+dy*dy<=closeDistance*closeDistance
    return cx*scale,cy*scale
end

local function beginAdjustment(resize)
    local x,y=cursor()
    local cx,cy=disk:GetCenter()
    local scale=disk:GetScale()
    adjustment={x=x,y=y,cx=cx*scale,cy=cy*scale,size=ns.wheelSize(),resize=resize}
    selectSlot(-1)
    moveRim:SetShown(not resize)
    hideTip()
end

local function adjust()
    local a=adjustment
    local x,y=cursor()
    local dx,dy=x-a.x,y-a.y
    if a.resize then
        -- The handle sits 174 disk units from the center on each axis.
        local size=a.size+(dx-dy)*100/(2*174)
        size=math.max(ns.minSize,math.min(ns.maxSize,math.floor(size/5+.5)*5))
        if size==ns.wheelSize() then return end
        EmoteWheelDB.wheelSize=size
        if EmoteWheelSize then EmoteWheelSize:SetValue(size) end
        applyAppearance()
        place(a.cx,a.cy)
    else
        if not a.moved and dx*dx+dy*dy<9 then return end
        a.moved=true
        local cx,cy=place(a.cx+dx,a.cy+dy)
        EmoteWheelDB.wheelX=cx/UIParent:GetWidth()
        EmoteWheelDB.wheelY=cy/UIParent:GetHeight()
    end
end

local function finishAdjustment(_,button)
    if button=="LeftButton" and adjustment then
        adjust()
        adjustment=nil
        moveRim:Hide()
        selectSlot(hit(pointer()))
    end
end

resizeButton:SetScript("OnMouseDown",function(_,button)
    if button=="LeftButton" and not EmoteWheelDB.wheelLocked then beginAdjustment(true) end
end)
resizeButton:SetScript("OnMouseUp",finishAdjustment)

local pressed
wheel:SetScript("OnUpdate",function()
    syncMacro(ns.useMacros())
    if adjustment then adjust() return end
    local x,y=pointer()
    if drag then
        updateDrag(x,y)
        return
    end
    if not x then return end
    -- Clamping the wheel in a screen corner can put the cursor outside at open.
    if x*x+y*y <= closeDistance*closeDistance then
        closeArmed=true
    elseif closeArmed and EmoteWheelDB.closeOnLeave then
        wheel:Hide()
        return
    end
    selectSlot(hit(x,y))
end)

local function mouseUp(_,button,macro)
    if adjustment then finishAdjustment(nil,button) return end
    if button~="LeftButton" or not drag then return end
    local x,y=pointer()
    updateDrag(x,y)
    local to=hit(x,y)-8
    local from,active=drag.from,drag.active
    cancelDrag()
    if active and to>0 then
        movePin(from,to)
        showPage(root)
    elseif not macro and not active and from==to then
        ns.perform(pins[from])
    end
end

local function mouseDown(_,button,macro)
    if adjustment then return end
    if drag then cancelDrag() return end
    local x,y=pointer()
    local index=hit(x,y)
    if button=="RightButton" and x and x*x+y*y>radius*radius then
        return
    elseif button=="LeftButton" and index==-2 then
        if IsShiftKeyDown() then
            EmoteWheelDB.openAtCursor=true
            place(cursor())
        else
            beginAdjustment(false)
        end
    elseif button=="LeftButton" and index==0 and current==root and #favorites>0 then
        history[1]=root
        showPage(favorites)
    elseif button=="RightButton" or (button=="LeftButton" and index==0) then
        if #history>0 then showPage(table.remove(history)) end
    elseif button=="LeftButton" and index>0 then
        local item=entry(index)
        if item.token and IsShiftKeyDown() then
            if not ns.toggleFavorite(item) then return end
            if current==favorites and #favorites==0 then
                showPage(table.remove(history))
            else
                showPage(current)
            end
        elseif index>8 then
            if macro then pressed=item end
            drag={from=index-8,x=x,y=y}
        elseif item.children then
            history[#history+1]=current
            showPage(item.children)
        elseif macro then
            pressed=item
        else
            ns.perform(item)
        end
    end
end
wheel:SetScript("OnMouseDown",mouseDown)
wheel:SetScript("OnMouseUp",mouseUp)

syncMacro=ns.macroButton(wheel,function()
    local item=pressed
    pressed=nil
    if not item or IsShiftKeyDown() then return end
    local x,y=pointer()
    if drag then updateDrag(x,y) end
    if drag and drag.active then return end
    if entry(hit(x,y))==item then return item end
end,function(macro)
    macro:SetScript("OnHide",function()
        pressed=nil
        adjustment=nil
        cancelDrag()
        moveRim:Hide()
    end)
    macro:SetScript("OnMouseDown",function(self,button)
        pressed=nil
        mouseDown(self,button,true)
    end)
    macro:SetScript("OnMouseUp",function(self,button)
        if drag then
            updateDrag(pointer())
            if drag.active then pressed=nil end
        end
        mouseUp(self,button,true)
    end)
end)

function ns.emoteRoot()
    if not root then
        root=ns.build()
        ns.initSounds()
        pins,favorites,togglePin,movePin=ns.favorites(root,EmoteWheelDB)
    end
    return root
end

function ns.toggleFavorite(item)
    if togglePin(item) then return true end
    UIErrorsFrame:AddMessage(ns.favText[4],1,.45,.2)
    return false
end

local function prepareWheel()
    ns.emoteRoot()
    history={}
    showPage(root)
end

local preview
local gap=16

function ns.settingsOffset(width,maxPercent)
    -- Reserve space before a drag starts, so the slider never moves under the mouse.
    local free=(UIParent:GetWidth()-width)/2
    local needed=2*radius*wheelScale(maxPercent)+gap+4
    return math.min(0,math.max(8-free,free-needed))
end

function ns.hideWheelPreview()
    if not preview or not preview:IsShown() then return end
    preview:Hide()
    disk:ClearAllPoints()
    disk:SetParent(wheel)
end

function ns.showWheelPreview(panel)
    if wheel:IsShown() or not panel:IsShown() then return end
    local px,py=panel:GetCenter()
    if not px then return end
    if not preview then
        -- Only the artwork changes parent. The input frame stays hidden.
        preview=CreateFrame("Frame","EmoteWheelPreview",UIParent)
        preview:Hide()
        preview:SetAllPoints(UIParent)
        preview:SetFrameStrata("HIGH")
    end
    if not preview:IsShown() then
        disk:ClearAllPoints()
        disk:SetParent(preview)
        prepareWheel()
    end
    local scale=applyAppearance()
    local w,h=UIParent:GetWidth(),UIParent:GetHeight()
    local r=radius*scale
    local side=px<=w/2 and 1 or -1
    local cx=px+side*(panel:GetWidth()/2+gap+r)
    cx=math.max(r,math.min(w-r,cx))
    local cy=math.max(r,math.min(h-r-scale*extraHeight(),py))
    disk:ClearAllPoints()
    disk:SetPoint("CENTER",UIParent,"BOTTOMLEFT",cx/scale,cy/scale)
    preview:Show()
end

function ns.opensAtCursor()
    -- Older profiles used the presence of a saved center as their preference.
    if EmoteWheelDB.openAtCursor~=nil then return EmoteWheelDB.openAtCursor end
    return not (EmoteWheelDB.wheelX and EmoteWheelDB.wheelY)
end

function ns.openWheel()
    if wheel:IsShown() then return end
    ns.hideWheelPreview()
    if EmoteWheelList then EmoteWheelList:Hide() end
    prepareWheel()
    local x,y=cursor()
    local w,h=UIParent:GetWidth(),UIParent:GetHeight()
    if not ns.opensAtCursor() then
        x,y=(EmoteWheelDB.wheelX or .5)*w,(EmoteWheelDB.wheelY or .5)*h
    end
    applyAppearance()
    place(x,y)
    wheel:Show()
    syncMacro(ns.useMacros())
    EmoteWheelDB.lastView="wheel"
end

-- Keep the existing binding ID and share the preference with the minimap.
function EmoteWheel_Toggle()
    if wheel:IsShown() then
        wheel:Hide()
    elseif EmoteWheelDB.lastView=="list" then
        ns.openList()
    else
        ns.openWheel()
    end
end

SLASH_EMOTEWHEEL1="/ew"
SLASH_EMOTEWHEEL2="/emotewheel"
SlashCmdList.EMOTEWHEEL=function(msg)
    local cmd=msg:lower()
    if cmd=="list" then
        ns.toggleList()
    elseif cmd=="wheel" then
        ns.openWheel()
    elseif cmd=="settings" then
        ns.toggleSettings()
    elseif cmd=="map" then
        ns.toggleMap()
    elseif cmd=="sound" then
        ns.setMuted(not EmoteWheelDB.muteEffects)
        print("EmoteWheel • "..(SOUND_EFFECTS or "SFX").." • "..(EmoteWheelDB.muteEffects and (OFF or "Off") or (ON or "On")))
    else
        EmoteWheel_Toggle()
    end
end
