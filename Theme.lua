local _,ns=...
local dialog="Interface\\DialogFrame\\UI-DialogBox-"
local media="Interface\\AddOns\\EmoteWheel\\Media\\"
local listeners={}

function ns.originalTheme()
    return EmoteWheelDB and EmoteWheelDB.theme=="original" or false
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

function ns.art(file)
    local folder=ns.originalTheme() and file~="Emotes" and "Original\\" or ""
    return media..folder..file..".png"
end

function ns.styleDialog(frame,title)
    local plate=frame:CreateTexture(nil,"ARTWORK")
    plate:SetTexture(dialog.."Header")
    plate:SetPoint("TOP",0,12)
    plate:SetSize(320,64)
    local text=frame:CreateFontString(nil,"OVERLAY","GameFontNormal")
    text:SetWidth(238)
    text:SetMaxLines(1)
    local close=CreateFrame("Button",nil,frame,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT",-5,-5)
    ns.onTheme(function(original)
        plate:SetShown(not original)
        text:ClearAllPoints()
        text:SetPoint("TOP",0,original and -9 or -2)
        text:SetText(original and title:gsub("EmoteWheel","|cff42e1ccEmote|rWheel") or title)
        if original then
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
        if original then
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
