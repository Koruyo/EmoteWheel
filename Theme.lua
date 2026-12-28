local _,ns=...
local dialog="Interface\\DialogFrame\\UI-DialogBox-"
local media="Interface\\AddOns\\EmoteWheel\\Media\\"
local listeners={}

function ns.originalTheme()
    local choice=EmoteWheelDB and EmoteWheelDB.theme
    return choice~="wow" and choice~="dragon"
end

function ns.dragonTheme()
    local choice=EmoteWheelDB and EmoteWheelDB.theme
    return choice=="dragon"
end

-- Some textures exist before saved variables load, others are built on first use.
function ns.onTheme(apply)
    listeners[#listeners+1]=apply
    apply(ns.originalTheme())
end

function ns.applyTheme()
    local original=ns.originalTheme()
    for _,apply in ipairs(listeners) do apply(original) end
end

local dragonArt={Speaker=true,Wheel=true,Icon=true,List=true,Close=true,Settings=true,Resize=true,Radial=true,Emotes=true,Hub=true,Ember=true}
function ns.art(file)
    if ns.dragonTheme() and dragonArt[file] then return media.."Onyxia\\"..file..".tga" end
    if file=="Emotes" then
        return media..(ns.originalTheme() and "Original\\Emotes.tga" or "Gold.tga")
    end
    return media..(ns.originalTheme() and "Original\\" or "")..file..".png"
end

function ns.emoteTexture(t)
    ns.onTheme(function() t:SetTexture(ns.art("Emotes")) end)
end

-- Preserve the client's glyph coverage for East Asian locales.
local locale=GetLocale()
local clientFont=locale=="koKR" or locale=="zhCN" or locale=="zhTW"
function ns.themeFont(text,default,size,title)
    local face=title and (locale=="ruRU" and "CormorantSC" or "Cinzel") or "AlegreyaSans"
    ns.onTheme(function()
        if ns.dragonTheme() and not clientFont then
            text:SetFont(media.."Fonts\\"..face.."-Bold.ttf",size,"")
            text:SetShadowOffset(1,-1)
            text:SetShadowColor(0,0,0,1)
        else
            text:SetFontObject(default)
        end
    end)
end

-- Use a separate skin so switching themes restores the client's button art.
function ns.skinButton(button)
    local art=button:CreateTexture(nil,"BACKGROUND")
    art:SetAllPoints()
    local glow=button:CreateTexture(nil,"BORDER")
    glow:SetAllPoints()
    glow:SetTexture(media.."Onyxia\\Glow.tga")
    glow:SetBlendMode("ADD")
    local stock={button:GetNormalTexture(),button:GetPushedTexture(),button:GetHighlightTexture(),button:GetDisabledTexture()}
    local function fade(self,dt)
        local amount=math.min(1,glow:GetAlpha()/.42+dt/.18)
        if InCombatLockdown() or not ns.dragonTheme() then amount=0 end
        glow:SetAlpha(amount*.42)
        if amount==0 or amount==1 then self:SetScript("OnUpdate",nil) end
    end
    local function clearGlow()
        button:SetScript("OnUpdate",nil)
        glow:SetAlpha(0)
    end
    local function paint()
        if not ns.dragonTheme() then return end
        local state=button:GetButtonState()
        local variant=state=="PUSHED" and "Selected" or "Button"
        art:SetTexture(media.."Onyxia\\"..variant..".tga")
        art:SetAlpha(state=="DISABLED" and .42 or 1)

    end
    ns.onTheme(function()
        local active=ns.dragonTheme()
        clearGlow()
        art:SetShown(active)
        glow:SetShown(active)
        for _,t in pairs(stock) do t:SetAlpha(active and 0 or 1) end
        paint()
    end)
    button:HookScript("OnMouseDown",paint)
    button:HookScript("OnMouseUp",paint)
    button:HookScript("OnEnter",function(self)
        if ns.dragonTheme() and not InCombatLockdown() and self:IsEnabled() then
            self:SetScript("OnUpdate",fade)
        end
    end)
    button:HookScript("OnLeave",clearGlow)
    button:HookScript("OnHide",clearGlow)
    button:HookScript("OnEnable",paint)
    button:HookScript("OnDisable",paint)
    button.refreshSkin=paint
end

-- The crest is decoration only. It never intercepts clicks or drags.
function ns.crest(parent,width,y)
    local crest=parent:CreateTexture(nil,"OVERLAY")
    crest:SetTexture(media.."Onyxia\\Crest.tga")
    crest:SetSize(width,width/3.8)
    crest:SetPoint("TOP",parent,"TOP",0,y)
    ns.onTheme(function() crest:SetShown(ns.dragonTheme()) end)
end

function ns.styleDialog(frame,title)
    local leather=frame:CreateTexture(nil,"BACKGROUND")
    leather:SetAllPoints()
    leather:SetTexture(media.."Onyxia\\Panel.jpg")
    ns.crest(frame,224,56)
    local plate=frame:CreateTexture(nil,"ARTWORK")
    plate:SetTexture(dialog.."Header")
    plate:SetPoint("TOP",0,12)
    plate:SetSize(320,64)
    local text=frame:CreateFontString(nil,"OVERLAY","GameFontNormal")
    ns.themeFont(text,"GameFontNormal",14,true)
    text:SetWidth(262)
    text:SetMaxLines(1)
    local close=CreateFrame("Button",nil,frame,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT",-5,-5)
    ns.onTheme(function(original)
        local dragon=ns.dragonTheme()
        leather:SetShown(dragon)
        frame:SetClampRectInsets(0,0,dragon and 60 or 0,0)
        plate:SetShown(not original and not dragon)
        text:ClearAllPoints()
        text:SetPoint("TOP",0,dragon and -12 or original and -9 or -2)
        text:SetText(original and title:gsub("EmoteWheel","|cff42e1ccEmote|rWheel") or title)
        if dragon then
            frame:SetBackdrop(nil)
            text:SetText("|cfff3cf9c"..title.."|r")
        elseif original then
            frame:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
                edgeSize=14,insets={left=3,right=3,top=3,bottom=3}})
            frame:SetBackdropColor(.045,.065,.105,1)
            frame:SetBackdropBorderColor(.93,.73,.4)
        else
            frame:SetBackdrop({bgFile=dialog.."Background-Dark",tile=true,tileSize=32,
                edgeFile=dialog.."Border",edgeSize=32,insets={left=11,right=11,top=11,bottom=11}})
            frame:SetBackdropColor(1,1,1,1)
            frame:SetBackdropBorderColor(1,1,1)
        end
    end)
end

function ns.styleRow(row,index)
    local bg=row:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints()
    local highlight=row:CreateTexture(nil,"HIGHLIGHT")
    highlight:SetAllPoints()
    ns.onTheme(function(original)
        if ns.dragonTheme() then
            bg:SetColorTexture(.51,.12,.76,index%2==1 and .18 or .075)
            highlight:SetColorTexture(.72,.3,1,.26)
            highlight:SetBlendMode("ADD")
            highlight:SetVertexColor(1,1,1,1)
        elseif original then
            bg:SetColorTexture(.12,.21,.3,index%2==1 and .57 or .28)
            highlight:SetColorTexture(.16,.8,.71,.18)
            highlight:SetBlendMode("BLEND")
            highlight:SetVertexColor(1,1,1,1)
        else
            bg:SetColorTexture(.7,.57,.37,index%2==1 and .13 or .045)
            highlight:SetTexture("Interface\\Buttons\\UI-Listbox-Highlight2")
            highlight:SetBlendMode("ADD")
            highlight:SetVertexColor(1,.8,.36,.48)
        end
    end)
end
