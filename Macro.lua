local _,ns=...

-- Keep protected frames independent of movable, hideable addon windows.
-- Only a real mouse release on this button runs the client's macro handler.
local function createButton(owner,resolve)
    local button=CreateFrame("Button",nil,UIParent,"SecureActionButtonTemplate,SecureHandlerStateTemplate")
    button:Hide()
    button:RegisterForClicks("LeftButtonUp")
    button:SetAttribute("useOnKeyDown",false)
    button:SetAttribute("_onstate-lock",[[if newstate == "combat" then self:Hide() end]])
    RegisterStateDriver(button,"lock","[combat] combat; free")

    local armed
    button:SetScript("PreClick",function(self)
        armed=nil
        if InCombatLockdown() then return end
        self:SetAttribute("*type1",nil)
        if not owner:IsVisible() then return end
        local item=resolve()
        if not item then return end
        -- Never build macro text from search input, labels or saved variables.
        if not item.command or not item.command:match("^[^%s/;]+$") then
            ns.perform(item)
            return
        end
        self:SetAttribute("*macrotext1","/"..item.command)
        self:SetAttribute("*type1","macro")
        armed=item
    end)
    button:SetScript("PostClick",function(self)
        if not InCombatLockdown() then self:SetAttribute("*type1",nil) end
        if armed then ns.playEffect(armed.token) end
        armed=nil
    end)

    local lastX,lastY,lastW,lastH,lastLevel
    local function sync(enabled,trim)
        if not enabled or not owner:IsVisible() then
            if button:IsShown() then button:Hide() end
            return
        end
        local x,y,w,h=owner:GetRect()
        if not x then button:Hide() return end
        w=w-(trim or 0)
        local level=owner:GetFrameLevel()+1
        if not button:IsShown() or x~=lastX or y~=lastY or w~=lastW or h~=lastH or level~=lastLevel then
            lastX,lastY,lastW,lastH,lastLevel=x,y,w,h,level
            button:SetFrameStrata(owner:GetFrameStrata())
            button:SetFrameLevel(level)
            button:ClearAllPoints()
            button:SetPoint("BOTTOMLEFT",UIParent,"BOTTOMLEFT",x,y)
            button:SetSize(w,h)
            button:Show()
        end
    end
    return button,sync
end

-- The list may first open in combat. Defer creation until it is safe.
function ns.macroButton(owner,resolve,setup)
    local button,sync
    return function(enabled,trim)
        if InCombatLockdown() then return end
        if enabled and not button then
            button,sync=createButton(owner,resolve)
            setup(button)
        end
        if sync then sync(enabled,trim) end
    end
end

function ns.useMacros()
    if InCombatLockdown() or not IsInInstance then return false end
    local _,kind=IsInInstance()
    return kind=="pvp"
end
