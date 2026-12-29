-- Run from project root with lua5.1. No WoW installation required.
local lang,ns="deDE",{}
function GetLocale() return lang end
local function load(file) assert(loadfile(file..".lua"))("EmoteWheel",ns) end
load("Catalog")
load("Menu")
local targetName
function UnitName(unit) if unit=="player" then return "Mira" end return targetName end
load("Locales")
load("ChatLocales")
load("Chat")
local seen,count={},0
for _,c in ipairs(ns.catalog) do
    for _,g in ipairs(c.children) do
        for _,item in ipairs(g.children) do
            assert(not seen[item.token],item.token)
            assert(item.icon>=0 and item.icon<256)
            seen[item.token]=true
            count=count+1
        end
    end
end
assert(count==251)
local waves={enUS="waves",deDE="winkt",frFR="fait un signe de la main",itIT="saluta con la mano",
    esES="saluda con la mano",ptBR="acena",ruRU="машет рукой",koKR="손을 흔듭니다",zhCN="挥手",zhTW="揮手"}
local withTarget={}
for _,locale in ipairs({"enUS","enGB","ptPT","deDE","frFR","itIT","esES","esMX","ptBR","ruRU","koKR","zhCN","zhTW"}) do
    lang=locale
    load("Locales")
    load("ChatLocales")
    load("Chat")
    assert(ns.phrases.WAVE[1]==waves[ns.locale],locale)
    assert(ns.fold("ÉCOLE ÜBER ЁЖИК")=="école über ёжик")
    assert(ns.capitalize("ёжик")=="Ёжик")
    assert(#ns.closeText==2 and ns.chatLabel and ns.playerLabel)
    for token in pairs(seen) do
        local phrase=assert(ns.phrases[token],token)
        assert(ns.emoteLabel(token)~="" and not phrase[1]:find("@"))
        if locale=="enUS" then withTarget[token]=phrase[2]~=nil end
        assert(withTarget[token]==(phrase[2]~=nil),locale..token)
        targetName="Thrall"
        local line=ns.chatExample(token)
        assert(not line:find("@") and (not phrase[2] or line:find("Thrall")),token)
        issecretvalue=function(name) return name=="Thrall" end
        assert(not ns.chatExample(token):find("Thrall"))
        issecretvalue=nil
        targetName=nil
        assert(not ns.chatExample(token):find("Thrall"))
    end
    local root=ns.build()
    local names=0
    for _ in pairs(ns.soundNames) do names=names+1 end
    assert(names==52 and #ns.settingsText==5 and #ns.mapText==3 and #ns.positionText==3 and ns.lockText and #ns.themeText==2 and #ns.settingsTabs==3)
    assert(#root==8 and #ns.L==6 and #ns.favText==4)
    assert(root[8].children[6].label~="Habits" or ns.locale=="enUS")
end
lang="deDE"
load("Locales")
load("ChatLocales")
EMOTE61_TOKEN="LAUGH"
EMOTE61_CMD1="/lachen"
EMOTE62_TOKEN="LAUGH"
EMOTE27_TOKEN="UNUSED"
for i=501,527 do _G["EMOTE"..i.."_TOKEN"]="NEW"..i end
local function size(page)
    assert(#page>0 and #page<=8)
    local total=0
    for _,v in ipairs(page) do total=total+(v.token and 1 or size(v.children)) end
    return total
end
assert(size(ns.build())==28)
local laughCommand=ns.build()[1].children[1].children[1]
assert(laughCommand.label=="Lachen" and laughCommand.command=="lachen")
for i=501,527 do _G["EMOTE"..i.."_TOKEN"]=nil end
EMOTE61_TOKEN,EMOTE62_TOKEN=nil,nil
local x,y,performed,loader,disk
local function noop() end
local methods={
    SetNormalTexture=function(self,path) self.normalPath=path end,
    SetTexture=function(self,path) self.texturePath=path end,
    SetBackdropBorderColor=function(self,r,g,b) self.border={r,g,b} end,
    SetBackdrop=function(self,style) self.backdrop=style end,
    SetText=function(self,text) self.text=text end,
    GetStringHeight=function() return 16 end,
    GetStringWidth=function(self) return #self:GetText()*7 end,
    GetText=function(self) return rawget(self,"text") or "" end,
    Enable=function(self) self.enabled=true end,
    Disable=function(self) self.enabled=false end,
    SetEnabled=function(self,on) self.enabled=on end,
    SetChecked=function(self,on) self.checked=on end,
    GetChecked=function(self) return rawget(self,"checked") end,
    SetShown=function(self,on) self.visible=on end,
    GetThumbTexture=function(self) return self end,
    Show=function(self) self.visible=true if rawget(self,"OnShow") then self:OnShow() end end,
    Hide=function(self) self.visible=false if rawget(self,"OnHide") then self:OnHide() end end,
    IsShown=function(self) return self.visible end,
    SetScript=function(self,k,f) self[k]=f end,
    GetEffectiveScale=function() return 1 end,
    GetParent=function(self) return self.parent end,
    GetFrameLevel=function() return 1 end,
    SetAlpha=function(self,value) self.alpha=value end,
    SetParent=function(self,parent) self.parent=parent end,
    SetScale=function(self,s) self.scale=s end,
    GetScale=function(self) return self.scale end,
    SetHeight=function(self,h) self.height=h end,
    SetSize=function(self,w,h) self.width,self.height=w,h end,
    SetPoint=function(self,_,relative,anchor,a,b)
        if type(relative)=="number" then a,b=relative,anchor end
        self.x,self.y=a,b
    end,
    GetCenter=function(self) return self.x,self.y end,
    GetWidth=function() return 1280 end, GetHeight=function() return 720 end,
}
local frames={}
function CreateFrame(kind,name,parent)
    local f=setmetatable({},{__index=function(_,k) if k=="item" then return nil end return methods[k] or noop end})
    f.kind,f.parent=kind,parent
    frames[#frames+1]=f
    if name then _G[name]=f end
    if parent and parent==EmoteWheelFrame then disk=f end
    loader=f
    return f
end
methods.CreateTexture=function() return CreateFrame() end
methods.CreateFontString=methods.CreateTexture
UIParent,Minimap,UISpecialFrames,SlashCmdList=CreateFrame(),CreateFrame(),{},{}
function GetCursorPosition() return x,y end
function DoEmote(token) assert(not performed) performed=token end
local shift,full=false,false
function IsShiftKeyDown() return shift end
GameTooltip=CreateFrame()
UIErrorsFrame={AddMessage=function(_,message) full=message==ns.favText[4] end}
load("Sounds")
local path
local played,stopped,race=nil,nil,1
function UnitRace() return "Human","Human",race end
function PlaySoundFile(file,channel)
    assert(channel=="SFX")
    played=file:match("([a-z]+)%.ogg$")
    path=file:gsub("\\","/"):match("Media/Sounds/.*$")
    local f=assert(io.open(path,"rb"))
    assert(f:read(4)=="OggS")
    f:close()
    return true,42
end
function StopSound(handle) assert(handle==42) stopped=true end
local keys={MOVEFORWARD={"W"}}
local alt,ctrl,combat,saves=false,false,false,0
function IsAltKeyDown() return alt end
function IsControlKeyDown() return ctrl end
function InCombatLockdown() return combat end
function GetCurrentBindingSet() return 2 end
function GetBindingText(key) return key end
function GetBindingKey(action) return unpack(keys[action] or {}) end
function GetBindingAction(key,overrides)
    if overrides and key=="F7" then return "OVERRIDE" end
    for action,list in pairs(keys) do
        for _,k in ipairs(list) do if k==key then return action end end
    end
    return ""
end
function SetBinding(key,action)
    assert(not combat)
    if key=="INVALID" then return nil end
    local old=keys[GetBindingAction(key)]
    if old then
        for i,k in ipairs(old) do if k==key then table.remove(old,i) break end end
    end
    if action then
        keys[action]=keys[action] or {}
        table.insert(keys[action],key)
    end
    return true
end
function SaveBindings(set) assert(set==2) saves=saves+1 end
load("Hotkeys")
load("Theme")
load("Tooltip")
load("Settings")
load("Macro")
load("Wheel")
load("List")
load("Minimap")
local mapLoader=loader
mapLoader:OnEvent("PLAYER_LOGIN")
assert(ns.originalTheme() and not ns.dragonTheme())
EmoteWheelDB.theme="wow"
ns.applyTheme()
SlashCmdList.EMOTEWHEEL("map")
assert(EmoteWheelDB.hide)
local wheel=EmoteWheelFrame
local function point(i,n,r)
    r=r or 136
    local a=2*math.pi*(i-1)/n
    x,y=(disk.x+r*math.sin(a))*disk.scale,(disk.y+r*math.cos(a))*disk.scale
end
local function click(i,n,r)
    point(i,n,r)
    wheel:OnUpdate()
    wheel:OnMouseDown("LeftButton")
    wheel:OnMouseUp("LeftButton")
end
local root=ns.build()
x,y=0,720
EmoteWheel_Toggle()
wheel:OnUpdate()
assert(wheel:IsShown() and disk.x==220 and disk.y==500)
local starters="WAVE THANK NOD NO LAUGH CHEER"
assert(table.concat(EmoteWheelDB.favorites," ")==starters)
shift=true
for i=1,6 do click(i,8,52) end
shift=false
assert(not next(EmoteWheelDB.favorites))
local _,empty=ns.favorites(ns.build(),EmoteWheelDB)
assert(#empty==0)
local upgrade={favorites={"SIT","SLEEP"}}
ns.favorites(ns.build(),upgrade)
assert(table.concat(upgrade.favorites," ")=="SIT SLEEP "..starters)
local custom={favorites={[2]="THANK",[6]="WAVE",[8]="DANCE"}}
local _,customPage=ns.favorites(ns.build(),custom)
assert(#customPage==7 and custom.favorites[2]=="THANK" and custom.favorites[6]=="WAVE" and custom.favorites[8]=="DANCE")
local fullDB={favorites={"SIT","SLEEP","LOVE","BOW","HUG","DANCE","SALUTE","CRY"}}
local original=table.concat(fullDB.favorites)
ns.favorites(ns.build(),fullDB)
assert(table.concat(fullDB.favorites)==original)
print("OK: initial favorites, existing slots, duplicates, full wheel and intentional removal")
for i,c in ipairs(root) do
    click(i,#root)
    for j,g in ipairs(c.children) do
        click(j,#c.children)
        for k,item in ipairs(g.children) do
            performed=nil
            click(k,#g.children)
            assert(performed==item.token and wheel:IsShown(),item.token)
        end
        wheel:OnMouseDown("RightButton")
    end
    click(1,1,0)
end
click(1,1,0)
wheel:OnMouseDown("RightButton")
assert(wheel:IsShown())
click(2,8)
click(1,4)
click(1,1,250)
assert(wheel:IsShown())
wheel:OnMouseDown("RightButton")
assert(wheel:IsShown())
point(1,1,450)
wheel:OnUpdate()
assert(wheel:IsShown() and not EmoteWheelDB.closeOnLeave)
EmoteWheel_Toggle()
assert(not wheel:IsShown())
EmoteWheelDB.closeOnLeave=true
x,y=640,360
EmoteWheel_Toggle()
click(2,8)
point(1,1,299)
wheel:OnUpdate()
assert(wheel:IsShown())
point(1,1,301)
wheel:OnUpdate()
assert(not wheel:IsShown())
print("OK: repeated selections, outside click, close distance, corner opening")
print("OK: 251 emotes, 13 locales, paging, minimap, edge clamping and navigation")

local laughs=root[2].children[1].children
performed=nil
EmoteWheel_Toggle()
click(2,8)
click(1,4)
shift=true
for i=1,8 do
    click(i,8)
    assert(EmoteWheelDB.favorites[i]==laughs[i].token and not performed)
end
wheel:OnMouseDown("RightButton")
click(2,4)
click(1,8)
assert(full and not performed and wheel:IsShown())
shift=false
wheel:OnMouseDown("RightButton")
wheel:OnMouseDown("RightButton")
for i=1,8 do
    performed=nil
    click(i,8,52)
    assert(performed==laughs[i].token and wheel:IsShown())
end
shift=true
click(2,8,52)
local saved=EmoteWheelDB.favorites
assert(not saved[2] and saved[3]==laughs[3].token)
shift=false
performed=nil
local function start(i)
    point(i,8,52)
    wheel:OnMouseDown("LeftButton")
    assert(not performed)
end
local function drop(i,r,fast)
    point(i,8,r or 52)
    if not fast then wheel:OnUpdate() end
    wheel:OnMouseUp("LeftButton")
    assert(wheel:IsShown() and not performed)
end
start(1)
drop(2)
assert(not saved[1] and saved[2]=="LAUGH")
start(2)
drop(3,52,true)
assert(saved[2]==laughs[3].token and saved[3]=="LAUGH")
local moved,ordered=ns.favorites(ns.build(),EmoteWheelDB)
assert(moved[3].pin==3 and ordered[2].token=="LAUGH")
for _,radius in ipairs({0,136,250,350}) do
    start(3)
    drop(1,radius)
    wheel:OnUpdate()
    assert(wheel:IsShown())
    assert(saved[3]=="LAUGH" and saved[1]==nil)
end
start(3)
point(1,8,52)
wheel:OnUpdate()
drop(3)
start(3)
wheel:OnMouseDown("RightButton")
drop(1)
start(3)
wheel:Hide()
EmoteWheel_Toggle()
drop(1)
assert(saved[3]=="LAUGH" and saved[1]==nil)
start(3)
x=x+2
wheel:OnMouseUp("LeftButton")
assert(performed=="LAUGH" and wheel:IsShown())
performed=nil
start(3)
drop(2)
start(2)
drop(1)
assert(saved[1]=="LAUGH" and not saved[2] and saved[3]==laughs[3].token)
print("OK: move, swap, fast release, cancel, jitter, saved order")
local restored,page=ns.favorites(ns.build(),EmoteWheelDB)
assert(#page==7 and not restored[2] and restored[3].pin==3)
shift=false
performed=nil
click(1,1,0)
click(2,7)
assert(performed==laughs[3].token and wheel:IsShown())
performed=nil
click(1,7)
assert(performed=="LAUGH" and wheel:IsShown())
shift=true
for n=7,1,-1 do click(1,n) end
assert(next(saved)==nil and wheel:IsShown())
shift=false
performed=nil
click(2,8)
click(1,4)
click(1,8)
assert(performed=="LAUGH")
print("OK: favorites, 8 shortcuts, full ring, stable positions, restore and last removal")

performed=nil
played=nil
click(2,8)
assert(played=="shine")
played,stopped,performed=nil,nil,nil
click(1,8)
assert(stopped and not played and performed=="LAUGH" and wheel:IsShown())
SlashCmdList.EMOTEWHEEL("sound")
performed=nil
click(2,8)
assert(not played and performed=="SMILE")
SlashCmdList.EMOTEWHEEL("sound")
local files,total={},0
for token in pairs(seen) do
    played=nil
    ns.playEffect(token)
    if played then
        total=total+1
        files[played]=true
    end
end
local fileCount=0
for _ in pairs(files) do fileCount=fileCount+1 end
print("Local effects:",total,"Native:",count-total,"Files:",fileCount)
assert(fileCount==52 and total==209)
for _,token in ipairs({"HELLO","CRY","LAUGH","HELPME","UNKNOWN"}) do
    played=nil
    ns.playEffect(token)
    assert(not played)
end
ns.playEffect("MOO")
assert(played=="moo")
race=6
TextEmoteSpeechList={"SMILE"}
ns.initSounds()
played=nil
ns.playEffect("MOO")
ns.playEffect("SMILE")
assert(not played)
race=95
ns.initSounds()
ns.playEffect("APPLAUD")
ns.playEffect("WHOA")
assert(not played)
print("OK: local SFX, mute, voiced tokens, race-specific sounds")
C_ChatInfo={PerformEmote=function() return true end}
click(4,8)
assert(not played)
do
    local draft,warning="",nil
    local oldErrors=UIErrorsFrame
    UIErrorsFrame={AddMessage=function(_,text) warning=text end}
    ChatFrameUtil={
        ChooseBoxForSend=function() return {GetNumLetters=function() return #draft end} end,
        GetActiveWindow=function() return nil end,
        OpenChat=function(text) assert(draft=="") draft=text end,
    }
    ns.perform(laughCommand)
    assert(draft=="/lachen" and not warning and not played)
    draft="Entwurf"
    ns.perform(laughCommand)
    assert(draft=="Entwurf" and warning=="/lachen" and not played)
    ChatFrameUtil=nil
    UIErrorsFrame=oldErrors
end

-- Exercise the minimap callback and real controls against the frame stubs.
EmoteWheelMinimapButton:OnClick("RightButton")
assert(EmoteWheelSettings:IsShown() and not wheel:IsShown())
local general,design,sounds=EmoteWheelSettingsGeneral,EmoteWheelSettingsDesign,EmoteWheelSettingsSounds
local function tab(title)
    for _,f in ipairs(frames) do
        if f.parent==EmoteWheelSettings and f.kind=="Button" and rawget(f,"text") and f.text:find(title,1,true) then
            f:OnClick()
            assert(f.text:find("|cffffd36b",1,true))
            return
        end
    end
    error(title)
end
assert(general:IsShown() and not design:IsShown() and not sounds:IsShown())
tab("Sounds")
assert(sounds:IsShown() and not general:IsShown() and not design:IsShown())
local function firstRow()
    for _,f in ipairs(frames) do
        if f.parent==sounds and rawget(f,"item") then return f end
    end
end
local search=EmoteWheelSoundSearch
search:SetText("BARK")
search:OnTextChanged()
local row=firstRow()
assert(row.item.id=="bark" and row.item.title=="Bellen")
row.check:SetChecked(false)
row.check:OnClick()
played=nil
ns.playEffect("BARK")
assert(not played and EmoteWheelDB.disabledSounds.bark)
ns.playEffect("MEOW")
assert(played=="meow")
performed=nil
ns.setMuted(true)
EmoteWheelVolume:OnValueChanged(40)
row.preview:OnClick()
assert(path=="Media/Sounds/40/bark.ogg" and not performed and not ns.enabled("bark"))
ns.setMuted(false)
row.check:SetChecked(true)
row.check:OnClick()
assert(ns.enabled("bark"))
for level=0,100,10 do
    EmoteWheelVolume:OnValueChanged(level)
    for id in pairs(files) do
        played=nil
        ns.preview(id)
        if level==0 then assert(not played) else
            local folder=level==100 and "" or level.."/"
            assert(path=="Media/Sounds/"..folder..id..".ogg")
        end
    end
end
EmoteWheelVolume:OnValueChanged(73)
ns.playEffect("BARK")
assert(path=="Media/Sounds/70/bark.ogg")
search:SetText("Bellen")
search:OnTextChanged()
assert(firstRow().item.id=="bark")
firstRow().preview:OnClick()
stopped=false
tab("Design")
assert(stopped and EmoteWheelSettings.height==274)
tab("Sounds")
assert(EmoteWheelSettings.height==472 and search:GetText()=="Bellen" and firstRow().item.id=="bark")
search:SetText("___")
search:OnTextChanged()
assert(not firstRow())
search:SetText("")
search:OnTextChanged()
tab("Design")
assert(design:IsShown() and not general:IsShown() and not sounds:IsShown())
tab("Sounds")
local startId=firstRow().item.id
sounds:OnMouseWheel(-1)
assert(firstRow().item.id~=startId)
local pageTwo=firstRow().item.id
tab("Allgemein")
tab("Sounds")
assert(firstRow().item.id==pageTwo)
tab("Allgemein")
SlashCmdList.EMOTEWHEEL("settings")
assert(not EmoteWheelSettings:IsShown())
SlashCmdList.EMOTEWHEEL("settings")
assert(EmoteWheelSettings:IsShown() and ns.volume()==70)
print("OK: settings, minimap, search, mute, preview, paging, all 520 audio files")

local bindings=assert(io.open("Bindings.xml"))
local actions={}
for name,body in bindings:read("*a"):gmatch('<Binding name="([^"]+)"[^>]*>(.-)</Binding>') do
    assert(_G["BINDING_NAME_"..name])
    actions[name]=assert(loadstring(body))
end
bindings:close()
actions.EMOTEWHEEL_SETTINGS()
assert(not EmoteWheelSettings:IsShown())
actions.EMOTEWHEEL_TOGGLE()
assert(wheel:IsShown())
actions.EMOTEWHEEL_SETTINGS()
assert(EmoteWheelSettings:IsShown() and not wheel:IsShown())
print("OK: wheel and settings key bindings")

local function field(action,slot)
    for _,f in ipairs(frames) do
        if f.action==action and f.slot==slot then return f end
    end
end
local primary=field("EMOTEWHEEL_TOGGLE",1)
local secondary=field("EMOTEWHEEL_TOGGLE",2)
local options=field("EMOTEWHEEL_SETTINGS",1)
local capture=EmoteWheelKeyCapture
primary:OnClick("LeftButton")
alt=true
capture:OnKeyDown("LALT")
assert(capture:IsShown() and saves==0)
capture:OnKeyDown("E")
alt=false
assert(not capture:IsShown() and primary.text=="ALT-E" and saves==1)
for _,key in ipairs({"W","F7","ESCAPE","INVALID"}) do
    primary:OnClick("LeftButton")
    capture:OnKeyDown(key)
    assert(primary.text=="ALT-E" and saves==1 and GetBindingAction("W")=="MOVEFORWARD")
end
secondary:OnClick("LeftButton")
capture:OnMouseDown("Button4")
assert(secondary.text=="BUTTON4" and primary.text=="ALT-E")
options:OnClick("LeftButton")
ctrl,shift=true,true
capture:OnKeyDown("K")
ctrl,shift=false,false
assert(options.text=="CTRL-SHIFT-K" and saves==3)
secondary:OnClick("RightButton")
assert(GetBindingAction("BUTTON4")=="" and primary.text=="ALT-E" and saves==4)
primary:OnClick("LeftButton")
combat=true
general:OnEvent("PLAYER_REGEN_DISABLED")
assert(not capture:IsShown())
primary:OnClick("RightButton")
assert(saves==4 and primary.text=="ALT-E")
combat=false
primary:OnClick("LeftButton")
EmoteWheelSettings:Hide()
assert(not capture:IsShown() and saves==4)
SetBinding("F5","EMOTEWHEEL_TOGGLE")
general:OnEvent("UPDATE_BINDINGS")
assert(secondary.text=="F5")
print("OK: hotkeys, modifiers, mouse, save, conflict, rollback, cancel, combat, external changes")

assert(ns.wheelSize()==100)
C_ChatInfo=nil
for level=60,160,5 do
    EmoteWheelSize:OnValueChanged(level)
    assert(ns.wheelSize()==level and ns.volume()==70)
    x,y,performed=0,720,nil
    EmoteWheel_Toggle()
    local scale=level/100
    assert(math.abs(disk.scale-scale)<.0001)
    assert(disk.x==220 and math.abs((disk.y+220)*scale-720)<.001)
    wheel:OnUpdate()
    assert(wheel:IsShown())
    click(2,8)
    click(1,4)
    shift=true
    click(1,8)
    shift=false
    click(1,1,0)
    click(1,1,0)
    click(1,8,52)
    assert(performed=="LAUGH")
    shift=true
    click(1,8,52)
    shift=false
    point(3,8,220+79/scale)
    wheel:OnUpdate()
    assert(wheel:IsShown())
    point(3,8,220+81/scale)
    wheel:OnUpdate()
    assert(not wheel:IsShown())
end
UIParent.GetHeight=function() return 500 end
EmoteWheel_Toggle()
assert(disk.scale*440<=500 and ns.wheelSize()==160)
print("OK: 21 wheel sizes, scaled favorites, 80px exit margin and small-screen cap")

-- Preview uses the actual disk without activating the interactive wheel.
wheel:Hide()
UIParent.GetHeight=function() return 720 end
local panel,slider=EmoteWheelSettings,EmoteWheelSize
panel.GetWidth=function() return 554 end
panel.x,panel.y=640+ns.settingsOffset(554,160),360
panel:Show()
tab("Design")
performed,played=nil,nil
slider:OnEnter()
local preview=EmoteWheelPreview
assert(preview:IsShown())
tab("Allgemein")
assert(not preview:IsShown() and disk.parent==wheel)
tab("Design")
slider:OnEnter()
print("OK: settings tabs, sound search and page, preview cleanup, compact height")
assert(preview:IsShown() and disk.parent==preview and not wheel:IsShown())
slider:OnMouseDown("LeftButton")
slider:OnLeave()
for level=60,160,5 do
    slider:OnValueChanged(level)
    assert(preview:IsShown() and disk.scale==level/100)
    assert((disk.x-220)*disk.scale>=panel.x+277)
    assert((disk.x+220)*disk.scale<=1280)
    assert(not played and not performed)
end
slider:OnMouseUp("LeftButton")
assert(not preview:IsShown() and disk.parent==wheel)
panel.x,panel.y=990,610
slider:OnEnter()
assert((disk.x+220)*disk.scale<=panel.x-277)
assert((disk.y+220)*disk.scale<=720)
slider:OnLeave()
assert(not preview:IsShown())
slider:OnEnter()
slider:OnMouseDown("LeftButton")
panel:Hide()
assert(not preview:IsShown() and disk.parent==wheel)
panel:Show()
UIParent.GetHeight=function() return 500 end
slider:OnEnter()
local capped=disk.scale
EmoteWheel_Toggle()
assert(not preview:IsShown() and wheel:IsShown() and disk.parent==wheel)
assert(capped==disk.scale and capped*440<=500)
click(2,8)
click(1,4)
click(1,8)
assert(performed=="LAUGH")
print("OK: live preview, both sides, drag outside, panel close, screen cap, hotkey and selection")

wheel:Hide()
UIParent.GetHeight=function() return 720 end
panel:Show()
local opacity=EmoteWheelTransparency
assert(ns.transparency()==0 and disk.alpha==1)
opacity:OnEnter()
assert(preview:IsShown() and not EmoteWheelListButton:IsShown() and not EmoteWheelCloseButton:IsShown() and not EmoteWheelSettingsButton:IsShown() and not EmoteWheelResizeButton:IsShown())
opacity:OnMouseDown("LeftButton")
opacity:OnLeave()
for t=0,90,5 do
    opacity:OnValueChanged(t)
    assert(preview:IsShown() and math.abs(disk.alpha-(1-t/100))<.001)
    assert(ns.volume()==70 and ns.wheelSize()==160)
end
opacity:OnMouseUp("LeftButton")
panel:Hide()
EmoteWheel_Toggle()
assert(math.abs(disk.alpha-.1)<.001 and EmoteWheelListButton:IsShown())
print("OK: transparency preview, limits and matching wheel alpha")

assert(ns.hasVoice("MOO") and ns.hasVoice("WHOA"))
assert(ns.hasVoice("LAUGH") and ns.hasVoice("HELLO"))
assert(not ns.hasVoice("BARK") and not ns.hasVoice("MOUNTSPECIAL"))
EMOTE61_TOKEN,EMOTE61_CMD1,EMOTE61_CMD2="LAUGH","/lachen","/lol"
EmoteWheelListButton:OnClick()
local list=EmoteWheelList
assert(list:IsShown() and not wheel:IsShown())
local function listRow()
    for _,f in ipairs(frames) do
        if f.parent==list and rawget(f,"item") and f:IsShown() then return f end
    end
end
local function findEmote(text)
    EmoteWheelListSearch:SetText(text)
    EmoteWheelListSearch:OnTextChanged()
    return listRow()
end
local first=listRow().item
list:OnMouseWheel(-1)
assert(listRow().item~=first)
local bark=findEmote("/bark")
assert(bark.item.token=="BARK" and not bark.voice:IsShown())
EmoteWheelListVoiced:SetChecked(true)
EmoteWheelListVoiced:OnClick()
assert(not listRow())
assert(findEmote("/lol").item.token=="LAUGH")
local laugh=findEmote("lachen")
assert(laugh and laugh.voice:IsShown())
laugh=findEmote("/laugh")
assert(laugh.item.token=="LAUGH")
performed=nil
laugh:OnClick()
assert(performed=="LAUGH" and list:IsShown())
laugh.pin:OnClick()
assert(EmoteWheelDB.favorites[1]=="LAUGH")
EmoteWheelListPinned:SetChecked(true)
EmoteWheelListPinned:OnClick()
assert(findEmote("").item.token=="LAUGH")
EmoteWheelRadialButton:OnClick()
assert(wheel:IsShown() and not list:IsShown())
performed=nil
click(1,8,52)
assert(performed=="LAUGH")
SlashCmdList.EMOTEWHEEL("list")
listRow().pin:OnClick()
assert(not listRow() and not EmoteWheelDB.favorites[1])
local function byText(prefix)
    for _,f in ipairs(frames) do
        if f.parent==list and rawget(f,"text") and f.text:sub(1,#prefix)==prefix then return f end
    end
end
byText("Zurücksetzen"):OnClick()
byText("Alle Kategorien"):OnClick()
local dropdown
for _,f in ipairs(frames) do
    if f.parent==list and rawget(f,"options") then dropdown=f end
end
dropdown.options[3]:OnClick()
assert(listRow().path.text:find("Spaß"))
byText("Alle Untergruppen"):OnClick()
dropdown.options[2]:OnClick()
assert(listRow().path.text=="Spaß  /  Lachen")
assert(not findEmote("bark"))
assert(findEmote("laugh").item.token=="LAUGH")
print("OK: switching views, search, categories, groups, voices and shared favorites")

-- Only actual view changes should affect the next open, never a preview.
assert(EmoteWheelDB.lastView=="list")
list:Hide()
actions.EMOTEWHEEL_TOGGLE()
assert(list:IsShown() and not wheel:IsShown())
actions.EMOTEWHEEL_SETTINGS()
opacity:OnEnter()
assert(preview:IsShown() and EmoteWheelDB.lastView=="list")
actions.EMOTEWHEEL_TOGGLE()
assert(list:IsShown() and not panel:IsShown() and not preview:IsShown())
EmoteWheelRadialButton:OnClick()
assert(EmoteWheelDB.lastView=="wheel" and wheel:IsShown())
wheel:Hide()
actions.EMOTEWHEEL_TOGGLE()
assert(wheel:IsShown() and not list:IsShown())
SlashCmdList.EMOTEWHEEL("list")
list:Hide()
EmoteWheelMinimapButton:OnClick("LeftButton")
assert(list:IsShown() and not wheel:IsShown())
list:Hide()
SlashCmdList.EMOTEWHEEL("")
assert(list:IsShown())
SlashCmdList.EMOTEWHEEL("wheel")
assert(wheel:IsShown() and not list:IsShown())
wheel:Hide()
EmoteWheelDB.lastView="invalid"
actions.EMOTEWHEEL_TOGGLE()
assert(wheel:IsShown() and EmoteWheelDB.lastView=="wheel")
print("OK: last view, key binding, minimap, slash commands, preview isolation and fallback")

-- Recreate the list from saved scalar values, without relying on the old controls.
local function reloadList()
    list:Hide()
    local copy={}
    for k,v in pairs(EmoteWheelDB.listState) do
        assert(type(v)=="string" or type(v)=="number" or type(v)=="boolean")
        copy[k]=v
    end
    EmoteWheelDB.listState=copy
    load("List")
    ns.openList()
    list=EmoteWheelList
    EmoteWheelListSearch:OnTextChanged()
    return copy
end
ns.openList()
assert(listRow().item.token=="LAUGH")
listRow().pin:OnClick()
EmoteWheelListVoiced:SetChecked(true)
EmoteWheelListVoiced:OnClick()
EmoteWheelListPinned:SetChecked(true)
EmoteWheelListPinned:OnClick()
local state=reloadList()
assert(state.category=="Fun" and state.group=="Laughter")
assert(EmoteWheelListVoiced:GetChecked() and EmoteWheelListPinned:GetChecked())
assert(EmoteWheelListSearch:GetText()=="laugh" and listRow().item.token=="LAUGH")
assert(byText("Spaß") and byText("Lachen"))
byText("Zurücksetzen"):OnClick()
assert(not state.category and not state.group and not state.pinned and not state.voiced)
assert(state.search=="" and state.page==1)
findEmote("a")
list:OnMouseWheel(-1)
list:OnMouseWheel(-1)
assert(state.page==3)
local token=listRow().item.token
state=reloadList()
assert(state.search=="a" and state.page==3 and listRow().item.token==token)
state.page=999
state=reloadList()
assert(state.page>1 and state.page<999)
findEmote("laugh")
assert(state.page==1)
state.category,state.group,state.page="Fun","Missing",4
state=reloadList()
assert(state.category=="Fun" and not state.group and state.page==1)
state.category="Missing"
state=reloadList()
assert(not state.category and state.search=="laugh")
byText("Zurücksetzen"):OnClick()
state=reloadList()
assert(state.page==1 and state.search=="" and not state.pinned and not state.voiced)
print("OK: list filters, search, page, reload, missing groups, page clamping and reset")

-- The minimap checkbox and slash command must stay in sync without a broker.
ns.toggleSettings()
tab("Allgemein")
local auto=EmoteWheelCloseOnLeave
assert(auto:GetChecked())
auto:SetChecked(false)
auto:OnClick()
ns.refreshSettings()
assert(not EmoteWheelDB.closeOnLeave and not auto:GetChecked())
auto:OnEnter()
assert(EmoteWheelTooltip:IsShown())
auto:OnLeave()
assert(not EmoteWheelTooltip:IsShown())
local map=EmoteWheelShowMinimap
assert(not map:GetChecked() and EmoteWheelDB.hide)
map:SetChecked(true)
map:OnClick()
assert(EmoteWheelMinimapButton:IsShown() and not EmoteWheelDB.hide)
SlashCmdList.EMOTEWHEEL("map")
assert(not map:GetChecked() and not EmoteWheelMinimapButton:IsShown())
panel:Hide()

-- A panel can load after login, including while our own icon is hidden.
local registrations=0
local broker,icons={},{}
function broker:NewDataObject(name,obj)
    assert(name=="EmoteWheel")
    self.launcher=obj
    registrations=registrations+1
    return obj
end
function icons:Register(name,obj,db)
    assert(name=="EmoteWheel" and obj==broker.launcher and db==EmoteWheelDB)
    self.visible=not db.hide
end
function icons:Hide(name) assert(name=="EmoteWheel") self.visible=false end
function icons:Show(name) assert(name=="EmoteWheel") self.visible=true end
function LibStub(name)
    if name=="LibDataBroker-1.1" then return broker end
    if name=="LibDBIcon-1.0" then return icons end
end
mapLoader:OnEvent("ADDON_LOADED","Panel")
mapLoader:OnEvent("ADDON_LOADED","Other")
local launcher=broker.launcher
assert(registrations==1 and launcher.type=="launcher" and launcher.text=="EmoteWheel")
assert(launcher.label=="EmoteWheel" and launcher.icon:find("Icon.png",1,true))
launcher.OnClick(nil,"LeftButton")
assert(list:IsShown())
launcher.OnClick(nil,"RightButton")
assert(panel:IsShown() and not list:IsShown())
assert(not EmoteWheelMinimapButton:IsShown())
-- Fresh startup with both libraries present.
load("Minimap")
loader:OnEvent("PLAYER_LOGIN")
assert(registrations==2 and icons.visible==false)
SlashCmdList.EMOTEWHEEL("map")
assert(icons.visible and map:GetChecked())
map:SetChecked(false)
map:OnClick()
assert(not icons.visible and EmoteWheelDB.hide)
broker.launcher.OnClick(nil,"LeftButton")
assert(list:IsShown() and not panel:IsShown())
print("OK: minimap settings, slash sync, late panel, broker clicks and LibDBIcon")

-- Even with a filter popup open, the first click performs the visible emote.
local clicked=findEmote("/bark")
assert(clicked.item.token=="BARK")
byText("Alle Kategorien"):OnClick()
local calls=0
C_ChatInfo={PerformEmote=function(token)
    assert(token=="BARK")
    calls=calls+1
    return false
end}
played=nil
clicked:OnClick("LeftButton")
assert(calls==1 and played=="bark" and list:IsShown())
played=nil
shift=true
clicked:OnClick("LeftButton")
shift=false
clicked.pin:OnClick("LeftButton")
assert(calls==1 and not played)
ns.setEnabled("bark",false)
clicked:OnClick("LeftButton")
assert(calls==2 and not played)
ns.setEnabled("bark",true)
C_ChatInfo=nil
byText("Zurücksetzen"):OnClick()
local playedTokens={}
repeat
    for _,row in ipairs(frames) do
        if row.parent==list and rawget(row,"item") and row:IsShown() then
            performed=nil
            row:OnClick("LeftButton")
            assert(performed==row.item.token and list:IsShown() and not playedTokens[performed])
            playedTokens[performed]=true
        end
    end
    local before=EmoteWheelDB.listState.page
    list:OnMouseWheel(-1)
until before==EmoteWheelDB.listState.page
for token in pairs(seen) do assert(playedTokens[token],token) end
print("OK: 251 list clicks, open dropdown, local sound, muted sound and favorite clicks")

-- All controls fit outside the ring, without triggering distance dismissal.
local gear,grip=EmoteWheelSettingsButton,EmoteWheelResizeButton
assert(gear.x<0 and grip.x>0 and gear.y==grip.y and gear.y<0)
local left,right=EmoteWheelListButton,EmoteWheelCloseButton
assert(left.x<0 and right.x>0 and left.y==right.y and left.y>0)
for level=60,160,5 do
    EmoteWheelDB.wheelSize=level
    x,y=0,720
    ns.openWheel()
    click(2,8)
    click(1,4)
    for _,control in ipairs({left,right,gear,grip}) do
        assert(control:IsShown())
        for _,dx in ipairs({-control.width/2,control.width/2}) do
            for _,dy in ipairs({-control.height/2,control.height/2}) do
                local cx,cy=control.x+dx,control.y+dy
                assert(cx*cx+cy*cy>220*220)
                x,y=(disk.x+cx)*disk.scale,(disk.y+cy)*disk.scale
                assert(x>=0 and x<=1280 and y>=0 and y<=720)
                wheel:OnUpdate()
                assert(wheel:IsShown())
            end
        end
    end
    right:OnClick()
    assert(not wheel:IsShown() and EmoteWheelDB.lastView=="wheel")
end
ns.openWheel()
click(2,8)
left:OnClick()
assert(list:IsShown() and not wheel:IsShown() and EmoteWheelDB.lastView=="list")
print("OK: outside list and close controls, all scales, nested menus and edge placement")

x,y,performed=640,360,nil
EmoteWheelDB.wheelSize=100
ns.openWheel()
click(2,8)
click(1,4)
function EmoteWheelSize:SetValue(value)
    self.value=value
    self:OnValueChanged(value)
end
x,y=814,186
grip:OnMouseDown("LeftButton")
x,y=901,99
wheel:OnUpdate()
assert(ns.wheelSize()==150 and disk.scale==1.5 and slider.value==150)
x,y=1280,0
wheel:OnUpdate()
assert(wheel:IsShown() and ns.wheelSize()==160)
x,y=640,360
grip:OnMouseUp("LeftButton")
assert(ns.wheelSize()==60 and not performed)
point(1,8,210)
wheel:OnUpdate()
wheel:OnMouseDown("LeftButton")
x,y=0,720
wheel:OnUpdate()
assert(wheel:IsShown() and disk.x==220 and disk.y==980)
x,y=420,426
wheel:OnMouseUp("LeftButton")
assert(disk.x==700 and disk.y==500 and not performed)
click(1,8)
assert(performed==laughs[1].token)
right:OnClick()
x,y=1270,710
ns.openWheel()
wheel:OnUpdate()
assert(wheel:IsShown() and disk.x==700 and disk.y==500)
shift=true
click(1,8,210)
shift=false
assert(ns.opensAtCursor() and EmoteWheelDB.wheelX and EmoteWheelDB.wheelY)
gear:OnClick()
assert(panel:IsShown() and not wheel:IsShown() and slider.value==60)
panel:Hide()
x,y=600,360
ns.openWheel()
assert(disk.x==1000 and disk.y==600)
print("OK: live resize, slider sync, edge drag, submenu, saved center, reset and settings")

local function choosePosition(text)
    gear:OnClick()
    tab("Design")
    for _,f in ipairs(frames) do
        if f.parent==design and f.kind=="Button" and rawget(f,"text")==text then
            f:OnClick()
            assert(f.text:find("|cffffd36b",1,true))
            panel:Hide()
            EmoteWheel_Toggle()
            assert(wheel:IsShown())
            return
        end
    end
    error(text)
end
choosePosition("Gespeicherte Position")
assert(disk.x==700 and disk.y==500 and not ns.opensAtCursor())
choosePosition("Am Mauszeiger")
assert(disk.x==1000 and disk.y==600)
point(1,8,210)
wheel:OnMouseDown("LeftButton")
x,y=480,426
wheel:OnMouseUp("LeftButton")
assert(ns.opensAtCursor())
right:OnClick()
x,y=600,360
ns.openWheel()
assert(disk.x==1000 and disk.y==600)
choosePosition("Gespeicherte Position")
assert(disk.x==800 and disk.y==500)
EmoteWheelDB.wheelX,EmoteWheelDB.wheelY=nil,nil
right:OnClick()
ns.openWheel()
assert(math.abs(disk.x*disk.scale-640)<.001 and disk.y==600)
print("OK: cursor and saved position, retained coordinates, explicit preference after drag and center fallback")

local rim
for _,t in ipairs(frames) do
    if (rawget(t,"texturePath") or ""):find("MoveRim.tga",1,true) then rim=t end
end
assert(rim)
local lock=EmoteWheelLock
gear:OnClick()
assert(not lock:GetChecked() and slider.enabled)
lock:SetChecked(true)
lock:OnClick()
assert(EmoteWheelDB.wheelLocked and not slider.enabled)
local choices=0
for _,f in ipairs(frames) do
    if f.parent==design and f.kind=="Button" and rawget(f,"text") and
        (f.text:find("Am Mauszeiger") or f.text:find("Gespeicherte Position")) then
        assert(not f.enabled)
        choices=choices+1
    end
end
assert(choices==2)
panel:Hide()
ns.openWheel()
assert(not grip:IsShown() and gear:IsShown())
local oldX,oldY=disk:GetCenter()
local function tryDrag()
    point(1,8,210)
    wheel:OnUpdate()
    assert(rim:IsShown()==not EmoteWheelDB.wheelLocked)
    wheel:OnMouseDown("LeftButton")
    assert(rim:IsShown()==not EmoteWheelDB.wheelLocked)
    x,y=x-80,y-50
    wheel:OnUpdate()
    wheel:OnMouseUp("LeftButton")
end
tryDrag()
shift=true
click(1,8,210)
shift=false
assert(not ns.opensAtCursor() and not EmoteWheelDB.wheelX)
assert(disk.x==oldX and disk.y==oldY and ns.wheelSize()==60)
click(2,8)
assert(not grip:IsShown())
click(1,4)
performed=nil
click(1,8)
assert(performed==laughs[1].token and wheel:IsShown())
gear:OnClick()
assert(lock:GetChecked() and not slider.enabled)
lock:SetChecked(false)
lock:OnClick()
assert(slider.enabled and not EmoteWheelDB.wheelLocked)
panel:Hide()
ns.openWheel()
assert(grip:IsShown())
tryDrag()
assert(EmoteWheelDB.wheelX and disk.x~=oldX)
point(1,8,199)
wheel:OnUpdate()
assert(not rim:IsShown())
point(2,8,215)
wheel:OnUpdate()
assert(rim:IsShown())
point(2,8,221)
wheel:OnUpdate()
assert(not rim:IsShown())
print("OK: wheel lock, position controls, rim, shift-click, grip, emotes and unlock")

for _,dialog in ipairs({EmoteWheelSettings,EmoteWheelList}) do
    assert(dialog.backdrop.edgeFile=="Interface\\DialogFrame\\UI-DialogBox-Border")
    assert(dialog.backdrop.bgFile=="Interface\\DialogFrame\\UI-DialogBox-Background-Dark")
end
print("OK: settings and list use the client dialog theme")

-- Change the live UI repeatedly, including an already-created list and minimap.
gear:OnClick()
local function switch(text,id)
    for _,f in ipairs(frames) do
        if f.parent==design and f.kind=="Button" and rawget(f,"text")==text then
            f:OnEnter()
            f:OnClick()
            assert(EmoteWheelDB.theme==id and preview:IsShown())
            assert(not rim:IsShown() and (rim.texturePath:find("Onyxia",1,true)~=nil)==(id=="dragon"))
            assert(f.text:find("|cffffd36b",1,true))
            assert(EmoteWheelListButton.normalPath==ns.art("List"))
            assert(EmoteWheelRadialButton.normalPath==ns.art("Radial"))
            assert(EmoteWheelMinimapButton.normalPath==ns.art("Icon"))
            assert(broker.launcher.icon==ns.art("Icon"))
            if id=="dragon" then
                assert(not rawget(panel,"backdrop") and not rawget(EmoteWheelList,"backdrop"))
            else
                assert(panel.backdrop.edgeFile==EmoteWheelList.backdrop.edgeFile)
            end
            local sectors=0
            for _,t in ipairs(frames) do
                if rawget(t,"texturePath")==ns.art("Sector8") then sectors=sectors+1 end
            end
            local atlas=({original="Original/Emotes.tga",dragon="Onyxia/Emotes.tga",wow="Gold.tga"})[id]
            local path=ns.art("Emotes"):gsub("\\","/")
            assert(sectors==8 and path:find("/Media/"..atlas,1,true))
            assert(row.icon.texturePath==ns.art("Emotes"))
            local tip=EmoteWheelTooltip
            assert(tip.border[1]==({original=.18,wow=.9,dragon=.65})[id])
            ns.tip:SetOwner(disk,"ANCHOR_LEFT",0)
            ns.tip:AddLine("Lachen",1,.82,.36)
            ns.chatHint({token="LAUGH"})
            ns.tip:Show()
            assert(tip:IsShown() and tip.height>40 and ns.tip:IsOwned(disk))
            ns.tip:Hide()
            local atlasCount=0
            for _,t in ipairs(frames) do
                if rawget(t,"texturePath")==ns.art("Emotes") then atlasCount=atlasCount+1 end
            end
            assert(atlasCount>=8+8+12+6)
            assert(io.open("Media/"..atlas,"rb")):close()
            f:OnLeave()
            assert(not preview:IsShown())
            return
        end
    end
    error(text)
end
assert(not ns.originalTheme())
lock:SetChecked(true)
lock:OnClick()
for i=1,2 do
    switch("Onyxia","dragon")
    assert(ns.dragonTheme() and ns.art("Wheel"):find("Onyxia",1,true))
    assert(ns.art("Speaker"):find("Onyxia",1,true))
    disk:OnUpdate(.016)
    combat=true
    disk:OnEvent("PLAYER_REGEN_DISABLED")
    assert(not rawget(disk,"OnUpdate"))
    combat=false
    disk:OnEvent("PLAYER_REGEN_ENABLED")
    assert(rawget(disk,"OnUpdate"))
    panel:Hide()
    for level=60,160,5 do
        EmoteWheelDB.wheelSize=level
        x,y=0,720
        ns.openWheel()
        assert((disk.y+234)*disk.scale<=720.001 and disk.y>=220)
        disk:OnUpdate(.016)
        wheel:OnUpdate()
        assert(wheel:IsShown())
        right:OnClick()
    end
    EmoteWheelDB.wheelSize=60
    ns.toggleSettings()
    switch("Original","original")
    assert(not rawget(disk,"OnUpdate"))
    assert(panel.backdrop.edgeFile:find("UI-Tooltip-Border",1,true))
    assert(ns.art("Icon"):find("Original\\Icon.png",1,true))
    panel:Hide()
    ns.openWheel()
    assert(not grip:IsShown() and ns.wheelSize()==60)
    gear:OnClick()
    switch("WoW","wow")
    assert(panel.backdrop.edgeFile:find("UI-DialogBox-Border",1,true))
    assert(not ns.art("Icon"):find("Original"))
end
print("OK: live theme switching, preview sectors, locked wheel, settings, list, minimap and broker")

for _,locale in ipairs({"deDE","enUS"}) do
    lang=locale
    load("Locales")
    load("ChatLocales")
    load("Chat")
    targetName=nil
    assert(ns.chatExample("WAVE")==(locale=="deDE" and "Mira winkt." or "Mira waves."))
    for token in pairs(seen) do
        assert(ns.chatExample(token),token)
        targetName="Thrall"
        assert(not ns.chatExample(token):find("@"),token)
        targetName=nil
    end
    targetName="Thrall"
    assert(ns.chatExample("WAVE")==(locale=="deDE" and "Mira winkt Thrall zu." or "Mira waves at Thrall."))
    function issecretvalue(value) return value=="Thrall" end
    assert(not ns.chatExample("WAVE"):find("Thrall"))
    issecretvalue=nil
end
print("OK: 251 chat examples, German and English, targets and restricted names")

lang="deDE"
load("Locales")
load("ChatLocales")
load("Chat")
local chatLine
function ns.tip:AddLine(line)
    if line:find("Chat ≈ ",1,true) then chatLine=line end
end
performed,played=nil,nil
ns.openWheel()
click(2,8)
click(1,4)
point(1,8)
wheel:OnUpdate()
assert(chatLine=="Chat ≈ Mira lacht über Thrall." and not performed and not played)
local laugh=ns.emoteRoot()[2].children[1].children[1]
if not laugh.pin then assert(ns.toggleFavorite(laugh)) end
right:OnClick()
ns.openWheel()
chatLine=nil
point(laugh.pin,8,52)
wheel:OnUpdate()
assert(chatLine=="Chat ≈ Mira lacht über Thrall." and not performed)
ns.openList()
byText("Zurücksetzen"):OnClick()
chatLine=nil
for _,row in ipairs(frames) do
    if row.parent==list and rawget(row,"item") and row:IsShown() then
        row:OnEnter()
        assert(chatLine=="Chat ≈ "..ns.chatExample(row.item.token))
    end
end
assert(chatLine and not played and not performed)
print("OK: hover previews in wheel, favorites and list without playback")

-- Simulate only the hardware-click boundary. WoW itself runs the secure macro.
do
    local proxies={}
    function RegisterStateDriver(button,key,condition)
        assert(not combat and key=="lock" and condition=="[combat] combat; free")
        proxies[#proxies+1]=button
    end
    function methods:SetAttribute(key,value)
        assert(not combat)
        self[key]=value
    end
    methods.IsVisible=methods.IsShown
    function methods:GetRect() return 0,0,self.width,self.height end
    function methods:IsMouseOver() return true end
    function IsInInstance() return true,"pvp" end
    local function release(button,command)
        if rawget(button,"OnMouseUp") then button:OnMouseUp("LeftButton") end
        button:PreClick("LeftButton")
        if command then
            assert(button["*type1"]=="macro" and button["*macrotext1"]==command)
        else
            assert(not rawget(button,"*type1"))
        end
        button:PostClick("LeftButton")
        assert(not rawget(button,"*type1") and not performed)
    end
    laugh.command=laughCommand.command
    combat=true
    list:OnUpdate()
    assert(#proxies==0)
    combat=false
    assert(findEmote("/lol").item==laugh)
    list:OnUpdate()
    local row=proxies[1]
    assert(row:IsShown() and row.width==542)
    row:OnMouseDown("LeftButton")
    release(row,"/lachen")
    row:OnMouseDown("LeftButton")
    findEmote("bark")
    release(row,nil)
    ns.openWheel()
    local button=proxies[#proxies]
    assert(not row:IsShown() and button:IsShown())
    local function press(i,n,r)
        point(i,n,r)
        wheel:OnUpdate()
        button:OnMouseDown("LeftButton")
    end
    press(laugh.pin,8,52)
    release(button,"/lachen")
    press(laugh.pin,8,52)
    point(1,8,136)
    release(button,nil)
    press(2,8)
    release(button,nil)
    press(1,4)
    release(button,nil)
    press(1,8)
    release(button,"/lachen")
    shift=true
    press(1,8)
    release(button,nil)
    shift=false
    press(1,8)
    combat=true
    button:Hide() -- secure state driver
    wheel:OnUpdate()
    release(button,nil)
    combat=false
    wheel:OnUpdate()
    assert(button:IsShown())
    function IsInInstance() return false,"none" end
    wheel:OnUpdate()
    assert(not button:IsShown())
    print("OK: battleground macros, row changes, wheel, favorites, dragging, shift and combat")
end
