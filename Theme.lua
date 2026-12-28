local _,ns=...
local dialog="Interface\\DialogFrame\\UI-DialogBox-"

-- Use the client's dialog textures, including its stock title plate.
function ns.styleDialog(frame,title)
    frame:SetBackdrop({
        bgFile=dialog.."Background-Dark",tile=true,tileSize=32,
        edgeFile=dialog.."Border",edgeSize=32,
        insets={left=11,right=11,top=11,bottom=11},
    })
    local plate=frame:CreateTexture(nil,"ARTWORK")
    plate:SetTexture(dialog.."Header")
    plate:SetPoint("TOP",0,12)
    plate:SetSize(320,64)
    local text=frame:CreateFontString(nil,"OVERLAY","GameFontNormal")
    text:SetPoint("TOP",0,-2)
    text:SetWidth(238)
    text:SetMaxLines(1)
    text:SetText(title)
    local close=CreateFrame("Button",nil,frame,"UIPanelCloseButton")
    close:SetPoint("TOPRIGHT",-5,-5)
end

function ns.styleRow(row,index)
    local bg=row:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(.7,.57,.37,index%2==1 and .13 or .045)
    local highlight=row:CreateTexture(nil,"HIGHLIGHT")
    highlight:SetAllPoints()
    highlight:SetTexture("Interface\\Buttons\\UI-Listbox-Highlight2")
    highlight:SetBlendMode("ADD")
    highlight:SetVertexColor(1,.8,.36,.48)
end
