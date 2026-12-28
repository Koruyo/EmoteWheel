local _, ns = ...
local media = "Interface\\AddOns\\EmoteWheel\\Media\\"
local wheel = CreateFrame("Frame", "EmoteWheelFrame", UIParent)
wheel:Hide()
wheel:SetAllPoints(UIParent)
wheel:SetFrameStrata("FULLSCREEN_DIALOG")
wheel:EnableMouse(true)
table.insert(UISpecialFrames, "EmoteWheelFrame")

local disk = CreateFrame("Frame", nil, wheel)
disk:SetSize(440,440)
local function texture(layer, file, size)
    local t = disk:CreateTexture(nil,layer)
    if file then t:SetTexture(media..file..".png") end
    t:SetSize(size,size)
    t:SetPoint("CENTER")
    return t
end
texture("BACKGROUND","Wheel",440)
local logo = texture("ARTWORK","Icon",41)
logo:SetPoint("CENTER",0,10)
local center = disk:CreateFontString(nil,"OVERLAY","GameFontNormalSmall")
center:SetPoint("CENTER",0,-20)
local slots, history = {}, {}
local root, current, hover
for i=1,8 do
    local label = disk:CreateFontString(nil,"OVERLAY","GameFontHighlight")
    label:SetWidth(102)
    label:SetMaxLines(2)
    slots[i] = {bg=texture("BORDER",nil,440), icon=texture("ARTWORK","Emotes",47), label=label}
end

local function selectSlot(index)
    if hover==index then return end
    hover=index
    for i=1,#current do
        local s=slots[i]
        if i==index then
            s.bg:SetVertexColor(.49,1,.89)
            s.label:SetTextColor(1,.93,.58)
            s.icon:SetSize(53,53)
        else
            s.bg:SetVertexColor(.29,.38,.48)
            s.label:SetTextColor(.96,.97,1)
            s.icon:SetSize(47,47)
        end
    end
    center:SetTextColor(1,index==0 and 1 or .82,index==0 and 1 or .36)
end

local function showPage(page)
    current=page
    center:SetText(#history>0 and ns.L[2] or ns.L[3])
    for i,s in ipairs(slots) do
        local item=page[i]
        s.bg:SetShown(item~=nil)
        s.icon:SetShown(item~=nil)
        s.label:SetShown(item~=nil)
        if item then
            local angle = (i-1)*2*math.pi/#page
            local x,y = 136*math.sin(angle),136*math.cos(angle)
            s.bg:SetTexture(media.."Sector"..math.max(2,#page)..".png")
            s.bg:SetRotation(-angle)
            local u,v = item.icon%16/16,math.floor(item.icon/16)/16
            s.icon:SetTexCoord(u,u+1/16,v,v+1/16)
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

local function hit()
    local x,y=cursor()
    local cx,cy=disk:GetCenter()
    if not cx then return -1 end
    x,y=x/disk:GetScale()-cx,y/disk:GetScale()-cy
    local r=x*x+y*y
    if r<75*75 then return 0 end
    if r>200*200 then return -1 end
    local angle=math.atan2(x,y)
    if #current==1 and math.abs(angle)>math.pi/2 then return -1 end
    return math.floor(angle*#current/(2*math.pi)+.5)%#current+1
end

wheel:SetScript("OnUpdate",function() selectSlot(hit()) end)
wheel:SetScript("OnMouseDown",function(_,button)
    local index=hit()
    if button=="RightButton" or index==0 then
        if #history==0 then wheel:Hide() else showPage(table.remove(history)) end
    elseif index<0 then
        wheel:Hide()
    elseif button=="LeftButton" then
        local item=current[index]
        if item.children then
            history[#history+1]=current
            showPage(item.children)
        else
            wheel:Hide()
            local perform=C_ChatInfo and C_ChatInfo.PerformEmote or DoEmote
            perform(item.token)
        end
    end
end)

function EmoteWheel_Toggle()
    if wheel:IsShown() then wheel:Hide() return end
    root=root or ns.build()
    history={}
    local x,y=cursor()
    local w,h=UIParent:GetWidth(),UIParent:GetHeight()
    disk:SetScale(math.min(1,w/448,h/448))
    local scale=disk:GetScale()
    local function clamp(pos,max)
        return math.max(220,math.min(pos/scale,max/scale-220))
    end
    disk:ClearAllPoints()
    disk:SetPoint("CENTER",UIParent,"BOTTOMLEFT",clamp(x,w),clamp(y,h))
    showPage(root)
    wheel:Show()
end
SLASH_EMOTEWHEEL1="/ew"
SLASH_EMOTEWHEEL2="/emotewheel"
SlashCmdList.EMOTEWHEEL=function(msg)
    if msg:lower()=="map" then ns.toggleMap() else EmoteWheel_Toggle() end
end
