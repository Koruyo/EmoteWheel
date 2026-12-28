local _, ns = ...
local path = "Interface\\AddOns\\EmoteWheel\\Media\\Sounds\\"
local effects = {}
local function assign(effect,tokens)
    for token in tokens:gmatch("%S+") do
        effects[token]=effect
    end
end

-- WoW Forever 1.60.1.71619, EmotesTextSound and EmotesText.
-- Also leave shared voiced animations (laugh, chicken, cry, roar) to WoW.
assign(false, "SIGH BORED WHISTLE YAWN HELPME INCOMING CHARGE FLEE ATTACKMYTARGET OOM FOLLOW WAIT HEALME CHEER OPENFIRE RASP HELLO BYE NOD NO THANK WELCOME CONGRATULATE FLIRT JOKE TRAIN CHICKEN CRY KISS LAUGH")
assign(false, "CACKLE CHUCKLE GIGGLE GLOAT GUFFAW ROFL TAUNT MOURN VIOLIN ROAR GROWL FAIL MOUNTSPECIAL")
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
    for _,token in ipairs(TextEmoteSpeechList or {}) do effects[token]=false end
    local _,_,race=UnitRace("player")
    if race==6 then effects.MOO=false end
    if race==95 or race==96 then
        for token in pairs(specialVoices) do effects[token]=false end
    end
end

local previous
function ns.playEffect(token)
    local effect=effects[token]
    if previous then
        StopSound(previous,60)
        previous=nil
    end
    if effect and not EmoteWheelDB.muteEffects then
        local ok,handle=PlaySoundFile(path..effect..".ogg","SFX")
        if ok then previous=handle end
    end
end
