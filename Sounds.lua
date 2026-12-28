local _, ns = ...
local path = "Interface\\AddOns\\EmoteWheel\\Media\\Sounds\\"
local effects, catalog = {}, {}
local function assign(effect,tokens)
    if effect then catalog[effect]=tokens end
    for token in tokens:gmatch("%S+") do
        effects[token]=effect
    end
end

-- WoW Forever 1.60.1.71619, EmotesTextSound and EmotesText.
-- Also leave shared voiced animations (laugh, chicken, cry, roar) to WoW.
local native={}
local function markVoiced(token)
    native[token]=true
    effects[token]=false
end
local voiced="SIGH BORED WHISTLE YAWN HELPME INCOMING CHARGE FLEE ATTACKMYTARGET OOM FOLLOW WAIT HEALME CHEER OPENFIRE RASP HELLO BYE NOD NO THANK WELCOME CONGRATULATE FLIRT JOKE TRAIN CHICKEN CRY KISS LAUGH"
local animations="CACKLE CHUCKLE GIGGLE GLOAT GUFFAW ROFL TAUNT MOURN VIOLIN ROAR FAIL"
for token in (voiced.." "..animations):gmatch("%S+") do markVoiced(token) end
-- No local effect does not by itself imply an audible WoW sound.
assign(false,"GROWL MOUNTSPECIAL")
function ns.hasVoice(token)
    return native[token]==true
end
local specialVoices = {}
for token in ("WHOA THREATEN APOLOGIZE APPLAUD BEG YW OOPS"):gmatch("%S+") do
    specialVoices[token]=true
end

-- Short local cues shared by related gestures.
assign("cloth", "WAVE BOW CURTSEY SHIMMY HUG CUDDLE RUFFLE SHRUG SURRENDER KNEEL LAYDOWN STAND CROSSARMS COVEREARS")
assign("shine", "GREET LUCK GOODLUCK PRAISE SMILE CHARM HAPPY AMAZE IDEA")
assign("horn", "HAIL VICTORY SHOUT WARN SIGNAL")
assign("page", "INTRODUCE MAP SEARCH")
assign("steel", "SALUTE THREATEN BRANDISH CHALLENGE ARM")
assign("anvil", "WORK")
assign("steps", "BRB ABSENT GOING GO HURRY SNEAK DANCE")
assign("magic", "YW OFFER SING SOOTHE AWE GAZE PRAY TRUCE")
assign("sigh", "APOLOGIZE PITY SAD REGRET GROAN TIRED")
assign("ding", "PROMISE ENCOURAGE PROUD DING AGREE READY")
assign("clap", "COMMEND CLAP APPLAUD GOLFCLAP")
assign("hands", "HIGHFIVE FACEPALM")
assign("boing", "BOUNCE JK BOGGLE POUNCE SHAKE FIDGET")
assign("slide", "MOON SEXY WHINE ROLLEYES LOST FAINT")
assign("moo", "MOO")
assign("bark", "BARK")
assign("meow", "MEOW")
assign("purr", "PURR")
assign("swish", "HISS SHOO DUCK RAISE")
assign("snort", "SNORT SCOFF SNUB")
assign("chirp", "SQUEAL")
assign("heart", "LOVE HOLDHAND NERVOUS BADFEELING PULSE")
assign("snap", "WINK POINT BECKON SNAP PINCH BLINK")
assign("pat", "MASSAGE PAT PET COMFORT")
assign("tickle", "TICKLE SNICKER MOCK TEASE")
assign("boop", "BOOP POKE")
assign("breeze", "CALM SILENCE BREATH COLD STINK")
assign("breath", "BLUSH SHY BASHFUL EMBARRASS PLEAD BEG MOAN")
assign("bird", "GRIN")
assign("pop", "SMIRK TALK TALKEX OOPS")
assign("gasp", "SURPRISED GASP WHOA SCARED COWER CRINGE")
assign("gloom", "FROWN POUT JEALOUS VETO DISAGREE SUSPICIOUS HEADACHE")
assign("shock", "PANIC OBJECT ENEMY STOPATTACK")
assign("crack", "SHUDDER CRACK SHIVER BITE EAT")
assign("rumble", "ANGRY REVENGE GLARE GLOWER SERIOUS HUNGRY")
assign("growl", "SNARL INSULT RUDE SCOWL SCOLD")
assign("question", "TALKQ CURIOUS CONFUSED PUZZLE DOUBT EYEBROW")
assign("tap", "THINK PONDER LISTEN LOOK STARE SHAKEFIST TAP TWIDDLE")
assign("squeak", "MUTTER EYE PEER BLANK SHIFTY")
assign("thud", "GROVEL MERCY BONK SIT FLOP")
assign("pack", "BACKPACK")
assign("drop", "SPIT THIRSTY DROOL BLEED SWEAT")
assign("slap", "SLAP SMACK")
assign("punch", "PUNCH BLAME FLEX")
assign("snore", "SLEEP")
assign("gulp", "DRINK CHUG LICK BURP TOAST")
assign("cough", "COUGH")
assign("sneeze", "SNEEZE")
assign("hiccup", "HICCUP")
assign("sniff", "SNIFF NOSEPICK")
assign("fart", "FART")
assign("scratch", "SCRATCH")

function ns.initSounds()
    -- Respect additional voiced commands registered by the running client.
    for _,token in ipairs(TextEmoteSpeechList or {}) do markVoiced(token) end
    local _,_,race=UnitRace("player")
    if race==6 then markVoiced("MOO") end
    if race==95 or race==96 then
        for token in pairs(specialVoices) do markVoiced(token) end
    end
end

-- Keep a complete preview list even for effects replaced by racial voices.
function ns.soundList()
    local items={}
    local function collect(page)
        for _,item in ipairs(page) do
            if item.children then collect(item.children) else items[item.token]=item end
        end
    end
    collect(ns.build())
    local list={}
    for id,tokens in pairs(catalog) do
        local names,icon={}
        for token in tokens:gmatch("%S+") do
            local item=items[token]
            if item then
                names[#names+1]=item.label
                icon=icon or item.icon
            end
        end
        local title=ns.soundNames[id]
        local text=table.concat(names,", ")
        list[#list+1]={id=id,title=title,icon=icon,description=text,
            search=(title.." "..text.." "..tokens.." "..id):lower()}
    end
    table.sort(list,function(a,b) return a.title<b.title end)
    return list
end

local previous, playing
function ns.stopEffect()
    if previous then StopSound(previous,60) end
    previous,playing=nil,nil
end

function ns.setMuted(muted)
    EmoteWheelDB.muteEffects=muted
    if muted then ns.stopEffect() end
    if ns.refreshSettings then ns.refreshSettings() end
end

function ns.enabled(id)
    local disabled=EmoteWheelDB.disabledSounds
    return not (disabled and disabled[id])
end

function ns.setEnabled(id,enabled)
    local db=EmoteWheelDB
    db.disabledSounds=db.disabledSounds or {}
    db.disabledSounds[id]=not enabled or nil
    if not enabled and playing==id then ns.stopEffect() end
end

function ns.volume()
    return EmoteWheelDB.volume or 100
end

local function play(id,preview)
    ns.stopEffect()
    local volume=ns.volume()
    if not id or volume==0 then return end
    if not preview and (EmoteWheelDB.muteEffects or not ns.enabled(id)) then return end
    local folder=volume==100 and "" or volume.."\\"
    local ok,handle=PlaySoundFile(path..folder..id..".ogg","SFX")
    if ok then previous,playing=handle,id end
end

function ns.preview(id)
    play(id,true)
end

function ns.playEffect(token)
    play(effects[token],false)
end
