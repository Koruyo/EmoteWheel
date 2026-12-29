local _, ns = ...

local function commands()
    local found = {}
    -- Indices have gaps and some tokens have multiple ids.
    for i=1, math.max(MAXEMOTEINDEX or 0, 1000) do
        local prefix = "EMOTE"..i.."_"
        local token = _G[prefix.."TOKEN"]
        if token and token ~= "UNUSED" and token ~= "" then
            local cmd = _G[prefix.."CMD1"]
            found[token] = cmd and cmd:gsub("^/", "") or found[token] or ""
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
                    items[#items+1] = {label=ns.emoteLabel(token,known[token]), icon=item.icon, token=token, command=known[token]}
                    known[token] = nil
                end
            end
            if #items > 0 then
                groups[#groups+1] = {key=group.en, label=ns.title(group), icon=group.icon, children=items}
            end
        end
        if category == ns.catalog[#ns.catalog] and next(known) then
            local extras = {}
            for token,label in pairs(known) do
                extras[#extras+1] = {token=token, command=label, label=label~="" and label or token:lower(), icon=category.icon}
            end
            table.sort(extras, function(a,b) return a.token < b.token end)
            local page = groups
            for i,item in ipairs(extras) do
                if i==1 or #page==7 and i<#extras then
                    local more = {}
                    page[#page+1] = {key="More", label=ns.L[4], icon=category.icon, children=more}
                    page = more
                end
                page[#page+1] = item
            end
        end
        if #groups > 0 then
            root[#root+1] = {key=category.en, label=ns.title(category), icon=category.icon, children=groups}
        end
    end
    return root
end

local starters={"WAVE","THANK","NOD","NO","LAUGH","CHEER"}

-- Keep absolute slot numbers so removing a favorite never moves the others.
function ns.favorites(root, db)
    db.favorites=db.favorites or {}
    local saved=db.favorites
    local byToken, slots, page = {}, {}, {}
    local function collect(items)
        for _,item in ipairs(items) do
            if item.children then collect(item.children) else byToken[item.token]=item end
        end
    end
    collect(root)
    for i=1,8 do
        local item=byToken[saved[i]]
        if item and not item.pin then
            slots[i]=item
            item.pin=i
        else
            saved[i]=nil
        end
    end

    local function refresh()
        for i=#page,1,-1 do page[i]=nil end
        for i=1,8 do
            if slots[i] then page[#page+1]=slots[i] end
        end
    end
    refresh()

    local function toggle(item)
        if item.pin then
            slots[item.pin],saved[item.pin]=nil,nil
            item.pin=nil
        else
            if #page==8 then return false end
            local i=1
            while slots[i] do i=i+1 end
            slots[i],saved[i],item.pin=item,item.token,i
        end
        refresh()
        return true
    end

    -- Seed once, including upgrades with existing pins. Never refill cleared slots.
    if not db.starterFavoritesApplied then
        for _,token in ipairs(starters) do
            if #page==8 then break end
            local item=byToken[token]
            if item and not item.pin then toggle(item) end
        end
        db.starterFavoritesApplied=true
    end

    local function move(from,to)
        if from==to then return end
        slots[from],slots[to]=slots[to],slots[from]
        saved[from],saved[to]=saved[to],saved[from]
        slots[to].pin=to
        if slots[from] then slots[from].pin=from end
        refresh()
    end
    return slots,page,toggle,move
end
