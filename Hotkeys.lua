local _,ns=...
local L=ns.keyText
local modifiers={LSHIFT=true,RSHIFT=true,LALT=true,RALT=true,LCTRL=true,RCTRL=true,LMETA=true,RMETA=true}

local function assign(action,slot,key)
    if InCombatLockdown() then return L[5] end
    local old=select(slot,GetBindingKey(action))
    if old==key then return end
    if key then
        local owner=GetBindingAction(key)
        if not owner or owner=="" then owner=GetBindingAction(key,true) end
        if owner and owner~="" then
            return L[4]:format(_G["BINDING_NAME_"..owner] or owner)
        end
    end
    local set=GetCurrentBindingSet()
    if set~=1 and set~=2 then return L[6] end
    -- Change only the selected binding. Restore it if WoW rejects the new key.
    if old and not SetBinding(old) then return L[6] end
    if key and not SetBinding(key,action) then
        if old then SetBinding(old,action) end
        return L[6]
    end
    SaveBindings(set)
end

function ns.createHotkeys(panel,search,label)
    local fields={}
    local active
    local hint=label(panel,L[2],22,232,"GameFontHighlightSmall")
    hint:SetWidth(510)
    hint:SetMaxLines(1)
    hint:SetJustifyH("LEFT")
    local capture=CreateFrame("Frame","EmoteWheelKeyCapture",panel)
    capture:Hide()
    capture:SetAllPoints(UIParent)
    capture:SetFrameStrata("FULLSCREEN_DIALOG")
    capture:EnableMouse(true)
    capture:EnableKeyboard(true)
    capture:SetPropagateKeyboardInput(false)

    local function refresh(message)
        hint:SetText(message or (active and L[3] or L[2]))
        if message then hint:SetTextColor(1,.48,.32)
        elseif ns.originalTheme() then hint:SetTextColor(.55,.88,.86)
        else hint:SetTextColor(.85,.8,.68) end
        for _,field in ipairs(fields) do
            local key=select(field.slot,GetBindingKey(field.action))
            local text=key and GetBindingText(key,"KEY_",true) or L[1]
            field:SetText(field==active and "|cffffd36b...|r" or text)
        end
    end
    ns.onTheme(function() refresh() end)
    local function cancel(message)
        active=nil
        capture:Hide()
        refresh(message)
    end
    local function input(key)
        if not active or modifiers[key] then return end
        if key=="ESCAPE" then cancel() return end
        local chord=(IsAltKeyDown() and "ALT-" or "")..
            (IsControlKeyDown() and "CTRL-" or "")..
            (IsShiftKeyDown() and "SHIFT-" or "")..key
        local field=active
        cancel(assign(field.action,field.slot,chord))
    end
    capture:SetScript("OnKeyDown",function(_,key) input(key) end)
    capture:SetScript("OnMouseDown",function(_,button)
        local extra=button:match("^Button(%d+)$")
        if extra then input("BUTTON"..extra)
        elseif button=="MiddleButton" then input("BUTTON3")
        else cancel() end
    end)
    panel:RegisterEvent("UPDATE_BINDINGS")
    panel:RegisterEvent("PLAYER_REGEN_DISABLED")
    panel:SetScript("OnEvent",function(_,event)
        if event=="PLAYER_REGEN_DISABLED" and active then cancel(L[5])
        elseif event=="UPDATE_BINDINGS" then refresh() end
    end)

    for i,action in ipairs({"EMOTEWHEEL_TOGGLE","EMOTEWHEEL_SETTINGS"}) do
        local y=157+(i-1)*35
        label(panel,_G["BINDING_NAME_"..action],22,y+6)
        for slot=1,2 do
            local field=CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
            ns.skinButton(field)
            field.action,field.slot=action,slot
            fields[#fields+1]=field
            field:SetSize(151,25)
            field:SetPoint("TOPLEFT",228+(slot-1)*156,-y)
            field:RegisterForClicks("LeftButtonUp","RightButtonUp")
            field:SetScript("OnClick",function(self,button)
                search:ClearFocus()
                if InCombatLockdown() then cancel(L[5])
                elseif button=="RightButton" then cancel(assign(self.action,self.slot,nil))
                else
                    active=self
                    capture:Show()
                    refresh()
                end
            end)
        end
    end
    return cancel
end
