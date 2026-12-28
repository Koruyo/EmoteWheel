local _, ns = ...

local function commands()
    local found = {}
    -- Indices have gaps and some tokens have multiple ids.
    for i=1, math.max(MAXEMOTEINDEX or 0, 1000) do
        local prefix = "EMOTE"..i.."_"
        local token = _G[prefix.."TOKEN"]
        if token and token ~= "UNUSED" and token ~= "" then
            local cmd = _G[prefix.."CMD1"]
            found[token] = cmd and cmd:gsub("^/", "") or found[token] or token:lower()
        end
    end
    return found
end

function ns.build()
    local known = commands()
    local filter = next(known) ~= nil
    local root = {}
    for _,category in ipairs(ns.catalog) do
        local groups = {}
        for _,group in ipairs(category.children) do
            local items = {}
            for _,item in ipairs(group.children) do
                local token = item.token
                if not filter or known[token] then
                    items[#items+1] = {label=ns.emoteLabel(token,known[token]), icon=item.icon, token=token}
                    known[token] = nil
                end
            end
            if #items > 0 then
                groups[#groups+1] = {label=ns.title(group), icon=group.icon, children=items}
            end
        end
        if category == ns.catalog[#ns.catalog] and next(known) then
            local extras = {}
            for token,label in pairs(known) do
                extras[#extras+1] = {token=token, label=label, icon=category.icon}
            end
            table.sort(extras, function(a,b) return a.token < b.token end)
            local page = groups
            for i,item in ipairs(extras) do
                if i==1 or #page==7 and i<#extras then
                    local more = {}
                    page[#page+1] = {label=ns.L[4], icon=category.icon, children=more}
                    page = more
                end
                page[#page+1] = item
            end
        end
        if #groups > 0 then
            root[#root+1] = {label=ns.title(category), icon=category.icon, children=groups}
        end
    end
    return root
end
