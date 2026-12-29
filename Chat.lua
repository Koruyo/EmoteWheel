local _,ns=...
local function nameOf(unit)
    local name=UnitName(unit)
    if issecretvalue and issecretvalue(name) then return end
    if name and name~="" then return name end
end

function ns.chatExample(token)
    local entry=ns.phrases[token]
    if not entry then return end
    local actor=nameOf("player") or ns.playerLabel
    local phrase,directed=entry[1],entry[2]
    local target=directed and nameOf("target")
    if target then phrase=directed:gsub("@",function() return target end) end
    if ns.locale=="zhCN" or ns.locale=="zhTW" then return actor..phrase.."。" end
    if ns.locale=="koKR" then return actor.." 님이 "..phrase.."." end
    return actor.." "..phrase.."."
end

-- Only offer a command supplied by the client. The player confirms with Enter.
function ns.offerChatCommand(item)
    local command=item.command
    if not command or command=="" then
        UIErrorsFrame:AddMessage(item.label.." – "..(ERR_NOT_AVAILABLE or "EmoteWheel"),1,.45,.2)
        return
    end
    local text="/"..command
    if ChatFrameUtil and ChatFrameUtil.OpenChat and ChatFrameUtil.ChooseBoxForSend
        and not CHAT_FOCUS_OVERRIDE and not ChatFrameUtil.GetActiveWindow() then
        local box=ChatFrameUtil.ChooseBoxForSend()
        if box and box:GetNumLetters()==0 then
            ChatFrameUtil.OpenChat(text)
            return
        end
    end
    UIErrorsFrame:AddMessage(text,1,.45,.2)
end

function ns.chatHint(item)
    local line=ns.chatExample(item.token)
    if line then ns.tip:AddLine(ns.chatLabel.." ≈ "..line,1,.62,.25,true) end
end
