local _,ns=...
-- Private, mouse-transparent frame. Never reskin the shared Blizzard tooltip.
local frame=CreateFrame("Frame","EmoteWheelTooltip",UIParent,"BackdropTemplate")
frame:SetFrameStrata("TOOLTIP")
frame:SetClampedToScreen(true)
frame:EnableMouse(false)
frame:Hide()
local badge=frame:CreateTexture(nil,"ARTWORK")
badge:SetSize(22,22)
badge:SetPoint("TOPLEFT",11,-9)
local rule=frame:CreateTexture(nil,"ARTWORK")
rule:SetHeight(1)
local styles={
    original={bg={.025,.066,.11},edge={.18,.74,.72},title={.38,1,.9},chat={.56,.86,1}},
    wow={bg={.065,.047,.025},edge={.9,.68,.36},title={1,.84,.35},chat={1,.7,.39}},
    dragon={bg={.075,.012,.12},edge={.65,.32,.88},title={1,.84,.63},chat={.85,.68,1}},
}
local owner,style
local tip={}
ns.tip=tip
local lines={}
local height,width,count
ns.onTheme(function(original)
    frame:Hide()
    style=ns.dragonTheme() and styles.dragon or original and styles.original or styles.wow
    frame:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
        edgeSize=14,insets={left=3,right=3,top=3,bottom=3}})
    frame:SetBackdropColor(style.bg[1],style.bg[2],style.bg[3],.98)
    frame:SetBackdropBorderColor(unpack(style.edge))
    rule:SetColorTexture(style.edge[1],style.edge[2],style.edge[3],.65)
end)
function tip:IsOwned(widget) return owner==widget end
function tip:Hide()
    frame:Hide()
    owner=nil
end
function tip:SetOwner(widget,anchor,icon)
    self:Hide()
    owner=widget
    frame:ClearAllPoints()
    if anchor=="ANCHOR_CURSOR" then
        local x,y=GetCursorPosition()
        local scale=UIParent:GetEffectiveScale()
        frame:SetPoint("BOTTOMLEFT",UIParent,"BOTTOMLEFT",x/scale+16,y/scale+16)
    elseif anchor=="ANCHOR_LEFT" then
        frame:SetPoint("RIGHT",widget,"LEFT",-8,0)
    else
        frame:SetPoint("LEFT",widget,"RIGHT",8,0)
    end
    badge:SetTexture(ns.art(icon and "Emotes" or "Icon"))
    if icon then
        local u,v=icon%16/16,math.floor(icon/16)/16
        badge:SetTexCoord(u,u+1/16,v,v+1/16)
    else
        badge:SetTexCoord(0,1,0,1)
    end
    for _,line in ipairs(lines) do line:Hide() end
    height,width,count=12,96,0
    rule:Hide()
end
function tip:AddLine(text,r,g,b)
    count=count+1
    local first=count==1
    local line=lines[count]
    if not line then
        line=frame:CreateFontString(nil,"OVERLAY")
        local font=first and "GameFontNormal" or "GameFontHighlight"
        ns.themeFont(line,font,first and 16 or 14)
        line:SetJustifyH("LEFT")
        line:SetWordWrap(true)
        lines[count]=line
    end
    if first then r,g,b=unpack(style.title)
    elseif g==.62 or g==.82 then r,g,b=unpack(style.chat) end
    local left=first and 40 or 13
    line:SetTextColor(r,g,b)
    line:SetWidth(0)
    line:SetText(text)
    local w=math.min(320,line:GetStringWidth()+2)
    width=math.max(width,left+w+13)
    line:SetWidth(w)
    line:ClearAllPoints()
    line:SetPoint("TOPLEFT",left,-height)
    line:Show()
    height=height+math.max(first and 18 or 14,line:GetStringHeight())+5
    if first then
        rule:ClearAllPoints()
        rule:SetPoint("TOPLEFT",12,-height)
        rule:SetPoint("TOPRIGHT",-12,-height)
        height=height+8
    else
        rule:Show()
    end
end
function tip:Show()
    frame:SetSize(width,height+(count==1 and 1 or 7))
    frame:Show()
end
