local _,ns=...
local L=ns.listText
local panel
local pageSize=12

-- Rows reference the same items as the wheel, including favorite slots.
local function indexMenu(root)
    local aliases={}
    for i=1,math.max(MAXEMOTEINDEX or 0,1000) do
        local prefix="EMOTE"..i.."_"
        local token=_G[prefix.."TOKEN"]
        if token then
            local j=1
            while _G[prefix.."CMD"..j] do
                aliases[token]=(aliases[token] or "").." ".._G[prefix.."CMD"..j]
                j=j+1
            end
        end
    end
    local entries={}
    local function collect(nodes,category,group)
        for _,item in ipairs(nodes) do
            if item.children then
                collect(item.children,category,group or item)
            else
                local path=category.label.."  /  "..group.label
                entries[#entries+1]={item=item,category=category,group=group,path=path,
                    search=ns.fold(item.label.." "..item.token.." "..path..(aliases[item.token] or ""))}
            end
        end
    end
    for _,category in ipairs(root) do collect(category.children,category) end
    table.sort(entries,function(a,b)
        if a.item.label==b.item.label then return a.item.token<b.item.token end
        return a.item.label<b.item.label
    end)
    return entries
end

local function label(parent,text,x,y,width,font)
    local t=parent:CreateFontString(nil,"OVERLAY",font or "GameFontHighlight")
    t:SetPoint("TOPLEFT",x,-y)
    t:SetWidth(width)
    t:SetJustifyH("LEFT")
    t:SetMaxLines(1)
    ns.themeFont(t,font or "GameFontHighlight",font=="GameFontHighlightSmall" and 13 or 14)
    t:SetText(text)
    return t
end

local function button(parent,text,x,y,width,click)
    local b=CreateFrame("Button",nil,parent,"UIPanelButtonTemplate")
    ns.skinButton(b)
    b:SetPoint("TOPLEFT",x,-y)
    b:SetSize(width,25)
    b:SetText(text)
    b:SetScript("OnClick",click)
    return b
end

local function dropdown(parent)
    local f=CreateFrame("Frame",nil,parent,"BackdropTemplate")
    ns.onTheme(function(original)
        local bg=original and "Interface\\Buttons\\WHITE8X8" or "Interface\\DialogFrame\\UI-DialogBox-Background-Dark"
        f:SetBackdrop({bgFile=bg,edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
            edgeSize=14,insets={left=3,right=3,top=3,bottom=3}})
        if ns.dragonTheme() then
            f:SetBackdropColor(.15,.024,.22,1)
            f:SetBackdropBorderColor(.75,.49,1)
        elseif original then
            f:SetBackdropColor(.045,.065,.105,1)
            f:SetBackdropBorderColor(.93,.73,.4)
        else
            f:SetBackdropColor(1,1,1,1)
            f:SetBackdropBorderColor(.8,.8,.8)
        end
    end)
    f:EnableMouse(true)
    return f
end

-- Client-specific filtering changes positions, and translated labels can change.
local function findByKey(items,key)
    if not key then return end
    for _,item in ipairs(items) do
        if item.key==key then return item end
    end
end

local function createList()
    local root=ns.emoteRoot()
    local all=indexMenu(root)
    local frame=CreateFrame("Frame","EmoteWheelList",UIParent,"BackdropTemplate")
    frame:EnableMouse(true)
    frame:Hide()
    frame:SetSize(612,570)
    frame:SetPoint("CENTER")
    frame:SetFrameStrata("DIALOG")
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:RegisterForDrag("LeftButton")
    frame:SetScript("OnDragStart",frame.StartMoving)
    frame:SetScript("OnDragStop",frame.StopMovingOrSizing)
    table.insert(UISpecialFrames,"EmoteWheelList")
    ns.styleDialog(frame,"EmoteWheel  -  "..L[1])
    local back=ns.viewButton(frame,"EmoteWheelRadialButton","Radial",L[2],ns.openWheel)
    back:SetPoint("TOPLEFT",18,-13)
    local count=label(frame,"",425,21,130,"GameFontNormal")
    count:SetJustifyH("RIGHT")
    local search=CreateFrame("EditBox","EmoteWheelListSearch",frame,"InputBoxTemplate")
    search:SetPoint("TOPLEFT",26,-47)
    search:SetSize(211,28)
    search:SetAutoFocus(false)
    local hint=label(search,L[3],2,8,206,"GameFontDisable")
    search:SetScript("OnEscapePressed",function(self) self:SetText("") self:ClearFocus() end)
    search:SetScript("OnEnterPressed",function(self) self:ClearFocus() end)

    local rows,filtered={},{}
    local state=EmoteWheelDB.listState or {}
    EmoteWheelDB.listState=state
    local category=findByKey(root,state.category)
    local group=category and findByKey(category.children,state.group)
    local page,pages=math.max(1,math.floor(tonumber(state.page) or 1)),1
    if (state.category and not category) or (state.group and not group) then page=1 end
    search:SetText(state.search or "")
    local refresh
    local menu=dropdown(frame)
    menu.options={}
    menu:Hide()
    menu:SetFrameLevel(frame:GetFrameLevel()+15)
    local function choose(items,anchor,title,selectItem)
        if menu:IsShown() and menu.anchor==anchor then menu:Hide() return end
        menu.anchor=anchor
        menu:ClearAllPoints()
        menu:SetPoint("TOPLEFT",anchor,"BOTTOMLEFT",0,0)
        menu:SetSize(174,14+26*(#items+1))
        for i=1,math.max(#menu.options,#items+1) do
            local option=menu.options[i]
            if not option then
                option=button(menu,"",6,6+26*(i-1),162,function(self)
                    menu:Hide()
                    menu.selectItem(self.item)
                    refresh(true)
                end)
                menu.options[i]=option
            end
            option.item=items[i-1]
            option:SetText(option.item and option.item.label or title)
            option:SetShown(i<=#items+1)
        end
        menu.selectItem=selectItem
        menu:Show()
    end
    local cats=button(frame,L[4],248,49,169,function(self)
        choose(root,self,L[4],function(item) category,group=item,nil end)
    end)
    local groups=button(frame,L[5],424,49,169,function(self)
        if category then choose(category.children,self,L[5],function(item) group=item end) end
    end)
    local function check(name,text,x)
        local c=CreateFrame("CheckButton",name,frame,"UICheckButtonTemplate")
        c:SetPoint("TOPLEFT",x,-79)
        c:SetSize(27,27)
        label(frame,text,x+29,86,149)
        c:SetScript("OnClick",function() refresh(true) end)
        return c
    end
    local pinned=check("EmoteWheelListPinned",ns.favText[1],16)
    local voiced=check("EmoteWheelListVoiced",L[6],200)
    pinned:SetChecked(state.pinned==true)
    voiced:SetChecked(state.voiced==true)
    voiced:SetScript("OnEnter",function(self)
        ns.tip:SetOwner(self,"ANCHOR_RIGHT")
        ns.tip:AddLine(ns.nativeHint,.55,1,.45)
        ns.tip:Show()
    end)
    voiced:SetScript("OnLeave",function() ns.tip:Hide() end)
    button(frame,L[7],450,80,143,function()
        category,group=nil,nil
        pinned:SetChecked(false)
        voiced:SetChecked(false)
        search:SetText("")
        refresh(true)
    end)
    local function turn(delta)
        page=math.max(1,math.min(pages,page+delta))
        refresh(false)
    end
    local prev=button(frame,"<",18,528,58,function() turn(-1) end)
    local nextPage=button(frame,">",536,528,58,function() turn(1) end)
    local status=label(frame,"",206,534,200,"GameFontNormal")
    status:SetJustifyH("CENTER")
    local empty=label(frame,ns.settingsText[5],25,135,500)
    frame:EnableMouseWheel(true)
    frame:SetScript("OnMouseWheel",function(_,d) turn(d>0 and -1 or 1) end)

    local syncRows={}
    for i=1,pageSize do
        local row=CreateFrame("Button",nil,frame)
        rows[i]=row
        row:EnableMouse(true)
        row:RegisterForClicks("LeftButtonUp")
        row:SetSize(576,33)
        row:SetPoint("TOPLEFT",18,-113-(i-1)*34)
        ns.styleRow(row,i)
        row.icon=row:CreateTexture(nil,"ARTWORK")
        ns.emoteTexture(row.icon)
        row.icon:SetSize(28,28)
        row.icon:SetPoint("LEFT",6,0)
        row.title=label(row,"",42,10,174,"GameFontNormal")
        row.path=label(row,"",222,10,278,"GameFontHighlightSmall")
        row.voice=row:CreateTexture(nil,"ARTWORK")
        ns.onTheme(function() row.voice:SetTexture(ns.art("Speaker")) end)
        row.voice:SetPoint("LEFT",505,0)
        row.voice:SetSize(21,21)
        local pin=CreateFrame("Button",nil,row)
        row.pin=pin
        pin:RegisterForClicks("LeftButtonUp")
        pin:SetSize(28,28)
        pin:SetPoint("RIGHT",-6,0)
        local star=pin:CreateTexture(nil,"ARTWORK")
        ns.emoteTexture(star)
        star:SetTexCoord(7/16,8/16,5/16,6/16)
        star:SetAllPoints()
        local function toggle()
            if ns.toggleFavorite(row.item) then refresh(false) end
        end
        pin:SetScript("OnClick",toggle)
        pin:SetScript("OnEnter",function(self)
            ns.tip:SetOwner(self,"ANCHOR_RIGHT")
            ns.tip:AddLine(ns.favText[1],1,.82,.36)
            ns.tip:Show()
        end)
        pin:SetScript("OnLeave",function() ns.tip:Hide() end)
        local function choose(self,macro)
            local item=self.item
            if not item then return end
            menu:Hide()
            search:ClearFocus()
            if IsShiftKeyDown() then
                toggle()
            elseif macro then
                return item
            else
                ns.perform(item)
            end
        end
        row:SetScript("OnClick",function(self) choose(self,false) end)
        local pressed
        syncRows[i]=ns.macroButton(row,function()
            if pressed and pressed==row.item and row:IsMouseOver() then
                return choose(row,true)
            end
        end,function(proxy)
            proxy:SetScript("OnMouseDown",function() pressed=row.item end)
            proxy:SetPropagateMouseMotion(true)
            proxy:EnableMouseWheel(true)
            proxy:SetScript("OnMouseWheel",function(_,d) turn(d>0 and -1 or 1) end)
        end)
        row:SetScript("OnEnter",function(self)
            ns.tip:SetOwner(self,"ANCHOR_RIGHT",self.item.icon)
            ns.tip:AddLine(self.item.label,1,.82,.36)
            ns.chatHint(self.item)
            ns.tip:AddLine(ns.playEmoteHint,1,1,1,true)
            if ns.hasVoice(self.item.token) then ns.tip:AddLine(ns.nativeHint,.55,1,.45,true) end
            ns.tip:AddLine(ns.favText[self.item.pin and 3 or 2],1,1,1,true)
            ns.tip:Show()
        end)
        row:SetScript("OnLeave",function() ns.tip:Hide() end)
    end

    refresh=function(reset)
        menu:Hide()
        state.search=search:GetText()
        state.category=category and category.key
        state.group=group and group.key
        state.pinned=not not pinned:GetChecked()
        state.voiced=not not voiced:GetChecked()
        local query=ns.fold(state.search):gsub("^/","")
        hint:SetShown(state.search=="")
        filtered={}
        for _,entry in ipairs(all) do
            if (not category or entry.category==category) and (not group or entry.group==group)
                and (not state.pinned or entry.item.pin)
                and (not state.voiced or ns.hasVoice(entry.item.token))
                and entry.search:find(query,1,true) then
                filtered[#filtered+1]=entry
            end
        end
        pages=math.max(1,math.ceil(#filtered/pageSize))
        page=reset and 1 or math.min(page,pages)
        state.page=page
        cats:SetText((category and category.label or L[4]).."  +")
        groups:SetText((group and group.label or L[5]).."  +")
        groups:SetEnabled(category~=nil)
        count:SetText(#filtered.." / "..#all)
        status:SetText(page.." / "..pages)
        empty:SetShown(#filtered==0)
        prev:SetEnabled(page>1)
        nextPage:SetEnabled(page<pages)
        for i,row in ipairs(rows) do
            local entry=filtered[(page-1)*pageSize+i]
            row:SetShown(entry~=nil)
            row.item=entry and entry.item
            if entry then
                local item=entry.item
                row.title:SetText(item.label)
                row.path:SetText(entry.path)
                row.voice:SetShown(ns.hasVoice(item.token))
                row.pin:SetAlpha(item.pin and 1 or .32)
                local u,v=item.icon%16/16,math.floor(item.icon/16)/16
                row.icon:SetTexCoord(u,u+1/16,v,v+1/16)
            end
        end
    end
    search:SetScript("OnTextChanged",function()
        if search:GetText()~=state.search then refresh(true) end
    end)
    local function syncButtons(enabled)
        -- Leave the favorite star and its margins uncovered.
        for _,sync in ipairs(syncRows) do sync(enabled,34) end
    end
    frame:SetScript("OnUpdate",function() syncButtons(ns.useMacros()) end)
    frame:SetScript("OnHide",function()
        syncButtons(false)
        search:ClearFocus()
        menu:Hide()
        ns.tip:Hide()
    end)
    frame:SetScript("OnShow",function() refresh(false) syncButtons(ns.useMacros()) end)
    return frame
end

function ns.openList()
    if not panel then panel=createList() end
    if panel:IsShown() then return end
    EmoteWheelFrame:Hide()
    if EmoteWheelSettings then EmoteWheelSettings:Hide() end
    panel:Show()
    EmoteWheelDB.lastView="list"
end

function ns.toggleList()
    if panel and panel:IsShown() then panel:Hide() else ns.openList() end
end
