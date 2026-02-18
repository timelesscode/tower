-- =============================================================
-- LAST BASTION: Tower Defense
-- "Friendship Over Power"
-- Pre-art / Pre-music build  –  art atlas hooks commented out
-- =============================================================
-- CONTROLS:
--   Keyboard   : drag/click towers, SPACE hold = x3, 1-0 hotkeys
--   PS5        : D-pad = select tower, Cross = place/confirm,
--                Square = sell, Triangle = upgrade, Circle = cancel,
--                R2 = hold for x3, Options = start wave
--   Xbox       : D-pad = select tower, A = place/confirm,
--                X = sell, Y = upgrade, B = cancel,
--                RT = hold for x3, Menu = start wave
-- =============================================================

-- =============================================================
-- VIRTUAL RESOLUTION & SCALING
-- =============================================================
local VW, VH = 1060, 660
local scaleX, scaleY = 1, 1

local function resize()
    local w, h = love.graphics.getDimensions()
    scaleX = w / VW
    scaleY = h / VH
end

local function toVirt(x, y)
    return x / scaleX, y / scaleY
end

-- =============================================================
-- BACKGROUND ERA SYSTEM
-- 5 backgrounds: lv1 (waves 1-4), lv2 (5-8), lv2-2 (9-12),
--                lv3 (13-16), lv4 (17-20)
-- Paths change each era too.
-- =============================================================
local ERAS = {
    {
        name = "Greenwood",   bgKey = "lv1",
        bg   = {0.16, 0.32, 0.13},
        gridC= {0.19, 0.36, 0.15, 0.22},
        pathC= {0.48, 0.40, 0.26},
        pathC2={0.58, 0.50, 0.33},
        enemyMult = {spd=1.00, hp=1.00, sz=1.00},
        waveStart = 1,
        path = {
            {x=0,y=370},{x=200,y=370},{x=200,y=160},
            {x=430,y=160},{x=430,y=480},{x=660,y=480},
            {x=820,y=480},{x=900,y=480}
        }
    },
    {
        name = "Dusklands",   bgKey = "lv2",
        bg   = {0.50, 0.38, 0.15},
        gridC= {0.55, 0.42, 0.18, 0.20},
        pathC= {0.68, 0.58, 0.32},
        pathC2={0.78, 0.68, 0.42},
        enemyMult = {spd=1.22, hp=1.30, sz=1.10},
        waveStart = 5,
        path = {
            {x=0,y=195},{x=140,y=195},{x=140,y=455},
            {x=330,y=455},{x=330,y=195},{x=530,y=195},
            {x=530,y=455},{x=730,y=455},{x=900,y=455}
        }
    },
    {
        name = "Ashfields",  bgKey = "lv2-2",
        bg   = {0.32, 0.20, 0.10},
        gridC= {0.38, 0.24, 0.12, 0.22},
        pathC= {0.55, 0.28, 0.10},
        pathC2={0.65, 0.38, 0.16},
        enemyMult = {spd=1.48, hp=1.70, sz=1.20},
        waveStart = 9,
        path = {
            {x=0,y=310},{x=110,y=310},{x=110,y=140},
            {x=290,y=140},{x=420,y=270},{x=570,y=140},
            {x=700,y=270},{x=810,y=480},{x=900,y=480}
        }
    },
    {
        name = "Cinderpeak", bgKey = "lv3",
        bg   = {0.25, 0.08, 0.04},
        gridC= {0.35, 0.12, 0.06, 0.22},
        pathC= {0.52, 0.20, 0.07},
        pathC2={0.66, 0.30, 0.11},
        enemyMult = {spd=1.72, hp=2.10, sz=1.30},
        waveStart = 13,
        path = {
            {x=0,y=440},{x=150,y=440},{x=150,y=190},
            {x=360,y=190},{x=500,y=360},{x=640,y=190},
            {x=800,y=360},{x=800,y=480},{x=900,y=480}
        }
    },
    {
        name = "The Void",   bgKey = "lv4",
        bg   = {0.04, 0.03, 0.11},
        gridC= {0.16, 0.07, 0.28, 0.20},
        pathC= {0.20, 0.09, 0.36},
        pathC2={0.30, 0.15, 0.50},
        enemyMult = {spd=2.00, hp=2.60, sz=1.42},
        waveStart = 17,
        path = {
            {x=0,y=490},{x=150,y=490},{x=150,y=175},
            {x=330,y=175},{x=490,y=330},{x=650,y=175},
            {x=810,y=330},{x=810,y=490},{x=900,y=490}
        }
    },
}

local function getEra(wave)
    local era = ERAS[1]
    for _, e in ipairs(ERAS) do
        if wave >= e.waveStart then era = e end
    end
    return era
end

local path = ERAS[1].path  -- active path (updated on era change)

-- =============================================================
-- STORY  –  "Friendship Over Power"
-- 6 cutscenes: intro + 1 per era-change + outro
-- =============================================================
local STORY = {
    {
        key = "intro",
        title = "PROLOGUE: Two Friends, One Promise",
        panels = {
            {
                speaker = "NARRATOR",
                lines   = {"Kael and Mira grew up in Greenwood,",
                           "a quiet village at the edge of the known world.",
                           "They had no army. No kingdom. Just each other."},
                bg = {0.06, 0.10, 0.06}, accent = {0.5, 1.0, 0.4},
            },
            {
                speaker = "MIRA",
                lines   = {"They're coming, Kael. I can hear them in the dark.",
                           "Whatever it takes — we hold this place together."},
                bg = {0.08, 0.14, 0.08}, accent = {0.6, 1.0, 0.5},
            },
            {
                speaker = "KAEL",
                lines   = {"I'm not fighting for power. I'm fighting for you.",
                           "For everyone here. That's all the reason I need."},
                bg = {0.06, 0.10, 0.06}, accent = {1.0, 0.9, 0.3},
            },
        }
    },
    {
        key = "dusklands",
        title = "ACT I: Into the Dusklands",
        panels = {
            {
                speaker = "NARRATOR",
                lines   = {"The forest fell. The invaders swept south",
                           "into the dry Dusklands — faster, hungrier, angrier."},
                bg = {0.28, 0.20, 0.08}, accent = {1.0, 0.75, 0.2},
            },
            {
                speaker = "MIRA",
                lines   = {"We could take their power, Kael.",
                           "Use what they carry. Become something greater."},
                bg = {0.30, 0.22, 0.09}, accent = {1.0, 0.6, 0.1},
            },
            {
                speaker = "KAEL",
                lines   = {"Power at what cost? We become what we're fighting.",
                           "We do this our way. Together."},
                bg = {0.28, 0.20, 0.08}, accent = {1.0, 0.8, 0.2},
            },
        }
    },
    {
        key = "ashfields",
        title = "ACT II: The Ashfields",
        panels = {
            {
                speaker = "NARRATOR",
                lines   = {"Smoke. Ruin. The Ashfields stretched endlessly.",
                           "The enemy changed shape here — heavier, more violent."},
                bg = {0.22, 0.10, 0.05}, accent = {1.0, 0.45, 0.1},
            },
            {
                speaker = "MIRA",
                lines   = {"I found something in the ruins. Ancient power.",
                           "It could end all of this. Right now. Just say the word."},
                bg = {0.24, 0.12, 0.06}, accent = {1.0, 0.35, 0.05},
            },
            {
                speaker = "KAEL",
                lines   = {"I know what you found. And I know what it costs.",
                           "Our friendship is worth more than a quick victory.",
                           "We hold the line — the right way."},
                bg = {0.22, 0.10, 0.05}, accent = {1.0, 0.5, 0.1},
            },
        }
    },
    {
        key = "cinderpeak",
        title = "ACT III: Cinderpeak",
        panels = {
            {
                speaker = "NARRATOR",
                lines   = {"The mountain bled fire. The Wreckers came first —",
                           "great machines built to tear apart everything they'd built."},
                bg = {0.18, 0.05, 0.02}, accent = {1.0, 0.25, 0.0},
            },
            {
                speaker = "MIRA",
                lines   = {"Kael — I'm scared. What if friendship isn't enough?"},
                bg = {0.20, 0.06, 0.03}, accent = {1.0, 0.3, 0.05},
            },
            {
                speaker = "KAEL",
                lines   = {"Then we find out together.",
                           "Four waves left. Side by side. That's enough."},
                bg = {0.18, 0.05, 0.02}, accent = {1.0, 0.4, 0.1},
            },
        }
    },
    {
        key = "void",
        title = "FINAL ACT: The Void Gate",
        panels = {
            {
                speaker = "NARRATOR",
                lines   = {"The gate tore open the sky.",
                           "Through it came the source of everything —",
                           "ancient, cold, and utterly alone."},
                bg = {0.03, 0.02, 0.09}, accent = {0.65, 0.25, 1.0},
            },
            {
                speaker = "THE VOID",
                lines   = {"You are small. Your friendship is an illusion.",
                           "All bonds break. All things end. Join the nothing."},
                bg = {0.04, 0.03, 0.12}, accent = {0.5, 0.1, 0.9},
            },
            {
                speaker = "KAEL & MIRA",
                lines   = {"(together) — Then we end it together."},
                bg = {0.03, 0.02, 0.09}, accent = {1.0, 0.85, 0.2},
            },
        }
    },
    {
        key = "outro",
        title = "EPILOGUE: What Remains",
        panels = {
            {
                speaker = "NARRATOR",
                lines   = {"The gate closed.",
                           "Not because of the towers. Not because of power.",
                           "Because two friends refused to let go of each other."},
                bg = {0.05, 0.08, 0.05}, accent = {0.6, 1.0, 0.5},
            },
            {
                speaker = "MIRA",
                lines   = {"You were right, you know.",
                           "About all of it."},
                bg = {0.06, 0.10, 0.06}, accent = {0.5, 0.9, 1.0},
            },
            {
                speaker = "KAEL",
                lines   = {"We always are.",
                           "When we're together."},
                bg = {0.05, 0.08, 0.05}, accent = {1.0, 0.9, 0.3},
            },
        }
    },
}

-- Cutscene runtime state
local cs = {
    active    = false,
    data      = nil,
    panelIdx  = 1,
    charTimer = 0,
    shown     = 0,
    nextFn    = nil,
}

local function startCutscene(key, nextFn)
    for _, s in ipairs(STORY) do
        if s.key == key then
            cs.active   = true
            cs.data     = s
            cs.panelIdx = 1
            cs.charTimer= 0
            cs.shown    = 0
            cs.nextFn   = nextFn
            return
        end
    end
    if nextFn then nextFn() end
end

local function csAdvance()
    local panel = cs.data.panels[cs.panelIdx]
    local full  = table.concat(panel.lines, "\n")
    if cs.shown < #full then cs.shown = #full; return end
    cs.panelIdx = cs.panelIdx + 1
    if cs.panelIdx > #cs.data.panels then
        cs.active = false; cs.data = nil
        if cs.nextFn then cs.nextFn() end
    else
        cs.shown = 0; cs.charTimer = 0
    end
end

-- =============================================================
-- SOUND (synthesized – replaced by assets when available)
-- =============================================================
local sounds  = {}
local bgMusic = nil

local function genSound(fn, dur, rate)
    rate = rate or 22050
    local n = math.floor(dur * rate)
    local d = love.sound.newSoundData(n, rate, 16, 1)
    for i = 0, n-1 do
        local t = i/rate
        d:setSample(i, math.max(-1, math.min(1, fn(t, dur))))
    end
    return love.audio.newSource(d, "static")
end

local function initSounds()
    sounds.shoot    = genSound(function(t,d) return math.sin(2*math.pi*(800-t*2000)*t)*(1-t/d)*0.3 end, 0.08)
    sounds.splash   = genSound(function(t,d) return (math.random()*2-1)*(1-t/d)*0.5 end, 0.15)
    sounds.laser    = genSound(function(t,d) return (math.sin(2*math.pi*1200*t)*0.3+math.sin(2*math.pi*600*t)*0.2)*(1-t/d) end, 0.1)
    sounds.place    = genSound(function(t,d) return math.sin(2*math.pi*600*t)*math.sin(math.pi*t/d)*0.4 end, 0.15)
    sounds.melee    = genSound(function(t,d) return (math.sin(2*math.pi*80*t)+math.sin(2*math.pi*120*t)*0.5)*(1-t/d)*0.5 end, 0.12)
    sounds.upgrade  = genSound(function(t,d) return math.sin(2*math.pi*(500+t*800)*t)*(1-t/d)*0.5 end, 0.3)
    sounds.badge    = genSound(function(t,d)
        local ns={880,1100,1320}; local ni=math.min(3,math.floor(t/(d/3))+1)
        return math.sin(2*math.pi*ns[ni]*t)*(1-t/d)*0.5
    end, 0.45)
    sounds.dead     = genSound(function(t,d) return math.sin(2*math.pi*(400-t*1000)*t)*(1-t/d)*0.4 end, 0.12)
    sounds.destroyed= genSound(function(t,d) return ((math.random()*2-1)*0.4+math.sin(2*math.pi*(150-t*100)*t)*0.3)*(1-t/d) end, 0.5)
    sounds.wave     = genSound(function(t,d) return math.sin(2*math.pi*(300+t*400)*t)*(1-t/d)*0.4 end, 0.4)
    sounds.era      = genSound(function(t,d) local f=200+t*600; return (math.sin(2*math.pi*f*t)+math.sin(2*math.pi*f*1.5*t)*0.5)*(1-t/d)*0.4 end, 0.8)
    sounds.life     = genSound(function(t,d) return (math.sin(2*math.pi*200*t)+math.sin(2*math.pi*150*t))*(1-t/d)*0.5 end, 0.3)
    sounds.victory  = genSound(function(t,d)
        local ns={523,659,784,1047}; local ni=math.min(4,math.floor(t/(d/4))+1)
        return math.sin(2*math.pi*ns[ni]*t)*(1-t/d)*0.5
    end, 0.8)
    sounds.defeat   = genSound(function(t,d) return math.sin(2*math.pi*(300-t*200)*t)*(1-t/d)*0.5 end, 0.8)
    sounds.cutscene = genSound(function(t,d) local f=220+t*80; return (math.sin(2*math.pi*f*t)*0.5+math.sin(2*math.pi*f*2*t)*0.2)*(1-t/d)*0.35 end, 1.0)

    local mDur=4.0; local mRate=22050
    local mData=love.sound.newSoundData(math.floor(mDur*mRate),mRate,16,1)
    local arp={261,329,392,329,523,392,329,261}
    for i=0,math.floor(mDur*mRate)-1 do
        local t=i/mRate; local ni=math.floor(t/(mDur/#arp))%#arp+1; local f=arp[ni]
        mData:setSample(i, math.sin(2*math.pi*f*t)*0.12+math.sin(2*math.pi*f*0.5*t)*0.06)
    end
    bgMusic=love.audio.newSource(mData,"static"); bgMusic:setLooping(true); bgMusic:setVolume(0.32); bgMusic:play()
end

local function snd(name) if sounds[name] then sounds[name]:clone():play() end end

-- =============================================================
-- ART / ATLAS HOOKS  (all commented out – uncomment when ready)
-- =============================================================
--[[
==================================================================
  ART SYSTEM  –  HOW TO USE
==================================================================
  Place all art in an "art/" folder next to main.lua.

  FILE STRUCTURE:
    art/
      backgrounds/
        lv1.jpg          ← Greenwood (waves 1-4)
        lv2.jpg          ← Dusklands (waves 5-8)
        lv2-2.jpg        ← Ashfields (waves 9-12)
        lv3.jpg          ← Cinderpeak (waves 13-16)
        lv4.jpg          ← The Void (waves 17-20)
      atlases/
        enemies.jpg      ← Enemy sprite sheet
        towers.jpg       ← Tower sprite sheet (all towers all levels)
        characters.jpg   ← Kael & Mira for cutscenes
        powerups.jpg     ← Powerup icons
        houses.jpg       ← Buyable structure sheet
        ui.jpg           ← UI elements (hearts, coins, badges)
      cutscenes/
        intro.jpg
        dusklands.jpg
        ashfields.jpg
        cinderpeak.jpg
        void.jpg
        outro.jpg
      music/
        menu.ogg
        greenwood.ogg
        dusklands.ogg
        ashfields.ogg
        cinderpeak.ogg
        void.ogg
        cutscene.ogg
        victory.ogg
        defeat.ogg

==================================================================
  ATLAS QUAD SYSTEM
==================================================================
  An atlas is a single image with all sprites packed into a grid.
  Define each sprite as {x, y, w, h} in atlas pixel coordinates.

  Example – enemies atlas (8 enemies × 1 row, each 128×128):
    local ENEMY_QUADS = {
        grunt   = love.graphics.newQuad(0,   0, 128, 128, atlas_w, atlas_h),
        runner  = love.graphics.newQuad(128, 0, 128, 128, atlas_w, atlas_h),
        tank    = love.graphics.newQuad(256, 0, 128, 128, atlas_w, atlas_h),
        boss    = love.graphics.newQuad(384, 0, 128, 128, atlas_w, atlas_h),
        wrecker = love.graphics.newQuad(512, 0, 128, 128, atlas_w, atlas_h),
    }
  Draw with:
    love.graphics.draw(assets.atlases.enemies, ENEMY_QUADS[e.etype],
        e.x - e.radius, e.y - e.radius, 0,
        (e.radius*2)/128, (e.radius*2)/128)

  Same pattern for towers — rows = tower type, cols = level (1,2,3):
    local TOWER_QUADS = {}
    for row, name in ipairs({"basic","sniper","rapid","melee","splash",
                              "freeze","laser","poison","fire","lightning"}) do
        TOWER_QUADS[name] = {}
        for lv = 1, 3 do
            TOWER_QUADS[name][lv] = love.graphics.newQuad(
                (lv-1)*128, (row-1)*128, 128, 128, atlas_w, atlas_h)
        end
    end

==================================================================
  LOADING CODE (paste into love.load, after initSounds):
==================================================================

    assets = { atlases = {}, backgrounds = {}, cutscenes = {}, music = {} }

    -- Backgrounds
    local bgKeys = {"lv1","lv2","lv2-2","lv3","lv4"}
    for _, k in ipairs(bgKeys) do
        local p = "art/backgrounds/"..k..".jpg"
        if love.filesystem.getInfo(p) then
            assets.backgrounds[k] = love.graphics.newImage(p)
        end
    end

    -- Atlases
    local atlasNames = {"enemies","towers","characters","powerups","houses","ui"}
    for _, k in ipairs(atlasNames) do
        local p = "art/atlases/"..k..".jpg"
        if love.filesystem.getInfo(p) then
            assets.atlases[k] = love.graphics.newImage(p)
        end
    end
    -- Build quads after atlas load
    -- (define ENEMY_QUADS and TOWER_QUADS here using atlas dimensions)

    -- Cutscene panels
    local csKeys = {"intro","dusklands","ashfields","cinderpeak","void","outro"}
    for _, k in ipairs(csKeys) do
        local p = "art/cutscenes/"..k..".jpg"
        if love.filesystem.getInfo(p) then
            assets.cutscenes[k] = love.graphics.newImage(p)
        end
    end

    -- Music
    local musicKeys = {"menu","greenwood","dusklands","ashfields","cinderpeak","void","cutscene","victory","defeat"}
    for _, k in ipairs(musicKeys) do
        local p = "art/music/"..k..".ogg"
        if love.filesystem.getInfo(p) then
            assets.music[k] = love.audio.newSource(p, "stream")
            assets.music[k]:setLooping(true)
        end
    end

==================================================================
  SWITCHING MUSIC (call this when era changes):
==================================================================

    local function playMusic(key)
        if bgMusic then bgMusic:stop() end
        bgMusic = assets.music[key]
        if bgMusic then bgMusic:play() end
    end
    -- Usage: playMusic("greenwood"), playMusic("dusklands"), etc.

==================================================================
  DRAWING A BACKGROUND (in love.draw, replace solid color rect):
==================================================================

    local bgImg = assets.backgrounds[era.bgKey]
    if bgImg then
        love.graphics.setColor(1,1,1)
        love.graphics.draw(bgImg, 0, SHOP_H, 0,
            GAME_W / bgImg:getWidth(),
            (VH - SHOP_H) / bgImg:getHeight())
    end

==================================================================
  DRAWING A CUTSCENE PANEL (in drawCutscene, replace solid rect):
==================================================================

    if assets.cutscenes[cs.data.key] then
        love.graphics.setColor(1,1,1)
        local img = assets.cutscenes[cs.data.key]
        love.graphics.draw(img, 0, 0, 0,
            VW/img:getWidth(), VH/img:getHeight())
        love.graphics.setColor(0,0,0,0.5)
        love.graphics.rectangle("fill",0,0,VW,VH)
    end

    -- Character portrait (from characters atlas) beside speaker box:
    if assets.atlases.characters then
        local charRow = (cs.data.panels[cs.panelIdx].speaker == "MIRA") and 0 or 1
        local q = love.graphics.newQuad(charRow*256, 0, 256, 512,
                    assets.atlases.characters:getDimensions())
        love.graphics.setColor(1,1,1)
        love.graphics.draw(assets.atlases.characters, q, 50, VH-560, 0, 0.5, 0.5)
    end

==================================================================
  PS5 / XBOX BUTTON LABELS (swap when you know exact asset coords):
==================================================================

    -- From ui.jpg atlas, extract button icons (Cross, Square, Triangle etc.)
    -- and draw them next to button text in the HUD.

--]]  -- end asset comment block

-- =============================================================
-- LAYOUT CONSTANTS
-- =============================================================
local GAME_W  = 900    -- playfield width
local UI_X    = 908    -- right panel x
local UI_W    = 152    -- right panel width
local SHOP_H  = 112    -- top HUD bar height

-- 10 tower buttons in one row
-- Available: GAME_W - 143(stat area) = 757. 10*(68)+9*(3)=707 ✓
local SBW = 68; local SBH = 108; local SGAP = 3; local SX0 = 143; local SY0 = 2

local function shopRect(i) return SX0+(i-1)*(SBW+SGAP), SY0, SBW, SBH end

-- Tower visual radius per level (grows noticeably each level)
local T_RADIUS = {15, 21, 28}
local function tR(t) return T_RADIUS[t.level or 1] end

-- =============================================================
-- BADGE SYSTEM
-- =============================================================
local BADGES = {
    {kills=10, name="Bronze", icon="🥉", col={0.82,0.52,0.20}, autoLv=2},
    {kills=25, name="Silver", icon="🥈", col={0.82,0.82,0.92}, autoLv=nil},
    {kills=50, name="Gold",   icon="🥇", col={1.00,0.85,0.10}, autoLv=3},
}

local function checkBadge(tower)
    for _, bd in ipairs(BADGES) do
        if (tower.kills or 0) >= bd.kills and not tower["bdg_"..bd.name] then
            tower["bdg_"..bd.name] = true
            tower.badge = bd
            addFloatingText(bd.icon.." "..tower.name.." – "..bd.name.."!", tower.x, tower.y-32, bd.col)
            addBattleLog(bd.icon.." "..tower.name.." earned "..bd.name.." badge!", bd.col)
            createParticles(tower.x, tower.y, bd.col, 28)
            snd("badge")
            if bd.autoLv and (tower.level or 1) < bd.autoLv then
                for _ = (tower.level or 1)+1, bd.autoLv do
                    tower.damage   = math.floor(tower.damage * 1.5)
                    tower.range    = math.floor(tower.range  * 1.1)
                    tower.fireRate = tower.fireRate * 0.75
                    tower.health   = 3
                end
                tower.level = bd.autoLv
                addBattleLog(tower.name.." auto-upgraded to Lv"..tower.level.."!", bd.col)
            end
        end
    end
end

-- =============================================================
-- TOWER TYPES  (10 total)
-- =============================================================
local TOWERS = {
    {name="Basic",     cost=30,  range=100, dmg=10,  rate=1.00, col={0.50,0.60,1.00}, on=true,  desc="Balanced"},
    {name="Sniper",    cost=90,  range=200, dmg=35,  rate=2.00, col={1.00,0.50,0.50}, on=true,  desc="Long range"},
    {name="Rapid",     cost=65,  range=80,  dmg=5,   rate=0.25, col={0.50,1.00,0.50}, on=true,  desc="Fast fire"},
    {name="Melee",     cost=80,  range=46,  dmg=60,  rate=0.55, col={0.92,0.62,0.20}, on=true,  desc="AoE slam"},
    {name="Splash",    cost=200, range=90,  dmg=15,  rate=1.50, col={1.00,0.70,0.20}, on=false, wave=5,  desc="Area dmg"},
    {name="Freeze",    cost=300, range=110, dmg=3,   rate=0.80, col={0.30,0.80,1.00}, on=false, wave=8,  desc="Slows"},
    {name="Laser",     cost=500, range=150, dmg=2,   rate=0.05, col={1.00,0.30,1.00}, on=false, wave=12, desc="Beam"},
    {name="Poison",    cost=150, range=105, dmg=4,   rate=0.90, col={0.40,0.90,0.20}, on=false, wave=6,  desc="DoT"},
    {name="Fire",      cost=180, range=95,  dmg=8,   rate=0.70, col={1.00,0.40,0.10}, on=false, wave=7,  desc="Burns"},
    {name="Lightning", cost=350, range=130, dmg=20,  rate=1.80, col={1.00,1.00,0.20}, on=false, wave=10, desc="Chain"},
}

-- =============================================================
-- GAME STATE
-- =============================================================
local game = {}
local towers = {}; local enemies = {}; local projectiles = {}
local battleLog = {}; local MAX_LOG = 32

-- Controller state
local ctrl = {
    shopIdx     = 1,      -- which tower is highlighted by controller
    held        = {},     -- button held states
    cursorX     = GAME_W/2,
    cursorY     = VH/2,
    cursorSpd   = 320,
}

local drag = {active=false, tt=nil}
local selTower = nil

-- =============================================================
-- FORWARD DECLARATIONS
-- =============================================================
function addFloatingText(text, x, y, col)
    table.insert(game.floatingText,{text=text,x=x,y=y,life=2,maxLife=2,col={col[1],col[2],col[3],1}})
end
function addBattleLog(text, col)
    table.insert(battleLog,{text=text,col=col or {0.9,0.9,0.9}})
    if #battleLog>MAX_LOG then table.remove(battleLog,1) end
end
function createParticles(x, y, col, n)
    for i=1,n do
        table.insert(game.particles,{
            x=x,y=y,vx=(math.random()-0.5)*130,vy=(math.random()-0.5)*130-50,
            life=0.5,maxLife=0.5,sz=math.random(2,5),
            col={col[1] or 1,col[2] or 0.5,col[3] or 0.2,1}
        })
    end
end

-- =============================================================
-- LOVE.LOAD
-- =============================================================
function love.load()
    love.window.setTitle("Last Bastion")
    love.window.setMode(1280, 720, {resizable=true, fullscreen=false})
    resize()
    math.randomseed(os.time())
    initSounds()
    resetGame()
    game.state = "menu"
end

function love.resize() resize() end

-- =============================================================
-- UPDATE
-- =============================================================
function love.update(dt)
    updateController(dt)

    -- Cutscene typewriter
    if cs.active then
        local panel = cs.data.panels[cs.panelIdx]
        local full  = table.concat(panel.lines,"\n")
        cs.charTimer = cs.charTimer + dt
        if cs.charTimer > 0.025 then
            cs.charTimer = 0
            cs.shown = math.min(cs.shown + 2, #full)
        end
        return
    end

    if game.state == "menu" then return end
    if game.state ~= "playing" then return end

    -- Hold spacebar or RT/R2 = x3 speed
    local holding = love.keyboard.isDown("space") or ctrl.held["r2"] or ctrl.held["rt"]
    local rdt = dt * (holding and 3 or 1)

    -- Shake
    if game.shake > 0 then
        game.shake  = math.max(0, game.shake - dt*5)
        game.shakeX = (math.random()-0.5)*game.shake*10
        game.shakeY = (math.random()-0.5)*game.shake*10
    else game.shakeX,game.shakeY=0,0 end

    game.waveFlash  = math.max(0, game.waveFlash  - dt*2)
    game.moneyFlash = math.max(0, game.moneyFlash - dt*3)
    game.eraFlash   = math.max(0, game.eraFlash   - dt*0.65)

    -- Unlock towers
    for _, tt in ipairs(TOWERS) do
        if tt.wave and game.wave >= tt.wave and not tt.on then
            tt.on = true
            addFloatingText("UNLOCKED: "..tt.name, 400, 300, {1,1,0})
        end
    end

    -- Wave spawning
    if not game.waveActive then
        game.waveTimer = game.waveTimer + rdt
        if game.waveTimer >= 5 then startWave() end
    else
        game.spawnTimer = game.spawnTimer + rdt
        local ec = math.min(8+game.wave*3, 55)
        if game.spawnCount < ec and game.spawnTimer >= 0.8 then
            spawnEnemy(); game.spawnTimer=0; game.spawnCount=game.spawnCount+1
        end
    end

    -- Update enemies
    for i=#enemies,1,-1 do
        local e=enemies[i]
        updateEnemy(e,rdt)
        if e.poisoned and e.poisoned>0 then e.poisoned=e.poisoned-rdt; e.health=e.health-3*rdt end
        if e.burning  and e.burning >0 then e.burning =e.burning -rdt; e.health=e.health-5*rdt end
        if e.frozen   and e.frozen  >0 then
            e.frozen=e.frozen-rdt
            if e.frozen<=0 then e.speed=e.baseSpeed; e.frozen=0 end
        end

        -- Wrecker smashes towers
        if e.etype=="wrecker" and e.wreckerCD then
            e.wreckerCD=e.wreckerCD-rdt
            if e.wreckerCD<=0 then
                e.wreckerCD=2.5
                local bD,bT=68,nil
                for _,t in ipairs(towers) do
                    local d=math.sqrt((t.x-e.x)^2+(t.y-e.y)^2)
                    if d<bD then bD=d; bT=t end
                end
                if bT then
                    bT.health=(bT.health or 3)-1
                    createParticles(bT.x,bT.y,{0.7,0,0.9},14)
                    addFloatingText("SMASH!",bT.x,bT.y-22,{1,0.2,1})
                    addBattleLog("Wrecker smashes "..bT.name.."! HP:"..(bT.health),{0.9,0.3,1})
                    if bT.health<=0 then
                        addBattleLog("!!! "..bT.name.." DESTROYED !!!",{1,0.1,0.5})
                        createParticles(bT.x,bT.y,{1,0.3,1},30)
                        if selTower==bT then selTower=nil end
                        for j=#towers,1,-1 do if towers[j]==bT then table.remove(towers,j); break end end
                        snd("destroyed"); game.shake=1.5
                    end
                end
            end
        end

        if e.x>GAME_W+20 then
            game.lives=game.lives-e.dmg
            addFloatingText("-"..e.dmg.." LIFE",GAME_W-60,e.y,{1,0.3,0.3})
            createParticles(GAME_W-20,e.y,{1,0,0},15); game.shake=1
            addBattleLog(e.name.." escaped! -"..e.dmg.." life",{1,0.4,0.4})
            snd("life"); table.remove(enemies,i)
            if game.lives<=0 then game.state="lost"; snd("defeat") end
        elseif e.health<=0 then
            if e.killer then
                e.killer.kills=(e.killer.kills or 0)+1
                checkBadge(e.killer)
            end
            game.money=game.money+e.reward; game.moneyFlash=1
            addFloatingText("+$"..e.reward,e.x,e.y,{0.3,1,0.3})
            createParticles(e.x,e.y,e.col or {1,0.2,0.2},12)
            addBattleLog(e.name.." destroyed! +$"..e.reward,{0.4,1,0.4})
            snd("dead"); table.remove(enemies,i)
        end
    end

    -- Wave completion
    local expected=math.min(8+game.wave*3,55)
    if game.waveActive and #enemies==0 and game.spawnCount>=expected then
        game.waveActive=false; game.waveTimer=0; game.spawnCount=0
        game.money=game.money+30; game.moneyFlash=1
        addFloatingText("WAVE "..game.wave.." COMPLETE! +$30",400,250,{1,1,0})
        addBattleLog("=== Wave "..game.wave.." complete! +$30 ===",{1,1,0})

        local prevEra=getEra(game.wave)
        game.wave=game.wave+1
        local newEra=getEra(game.wave)

        if game.wave>game.maxWave then
            startCutscene("outro", function() game.state="won"; snd("victory") end)
        elseif newEra.name ~= prevEra.name then
            -- Era change: cutscene then update path
            startCutscene(newEra.key, function()
                game.state="playing"
                path=newEra.path
                game.eraFlash=3.5
                addBattleLog("=== ERA: "..newEra.name.." ===",{1,0.8,0.3})
                snd("era")
                -- demolish towers on new path
                for j=#towers,1,-1 do
                    if onPathCheck(towers[j].x,towers[j].y,newEra.path) then
                        addBattleLog(towers[j].name.." demolished by path change!",{1,0.5,0})
                        createParticles(towers[j].x,towers[j].y,{1,0.6,0.2},20)
                        if selTower==towers[j] then selTower=nil end
                        table.remove(towers,j)
                    end
                end
            end)
        end
    end

    -- Tower firing
    for _,t in ipairs(towers) do
        t.cooldown=t.cooldown-rdt
        if t.cooldown<=0 then
            local tgt=findTarget(t)
            if tgt then fireShot(t,tgt); t.cooldown=t.fireRate end
        end
    end

    -- Projectiles
    for i=#projectiles,1,-1 do
        local p=projectiles[i]
        if p.type=="laser" then
            if p.tgt.health and p.tgt.health>0 then
                p.tgt.health=p.tgt.health-p.dmg*rdt/0.05; p.tgt.killer=p.tower
                p.life=p.life-rdt; if p.life<=0 then table.remove(projectiles,i) end
            else table.remove(projectiles,i) end
        elseif p.type=="lightning" then
            if p.tgt.health and p.tgt.health>0 then
                p.tgt.health=p.tgt.health-p.dmg; p.tgt.killer=p.tower
                local ch=0
                for _,e in ipairs(enemies) do
                    if e~=p.tgt and ch<2 then
                        local d=math.sqrt((e.x-p.tgt.x)^2+(e.y-p.tgt.y)^2)
                        if d<80 then e.health=e.health-p.dmg*0.5; e.killer=p.tower; ch=ch+1 end
                    end
                end
                createParticles(p.tgt.x,p.tgt.y,{1,1,0.3},10)
            end
            table.remove(projectiles,i)
        elseif p.type=="melee" then
            for _,e in ipairs(enemies) do
                local d=math.sqrt((e.x-p.ox)^2+(e.y-p.oy)^2)
                if d<=p.range then e.health=e.health-p.dmg*rdt; e.killer=p.tower end
            end
            p.life=p.life-rdt; if p.life<=0 then table.remove(projectiles,i) end
        else
            local dx=p.tgt.x-p.x; local dy=p.tgt.y-p.y
            local dist=math.sqrt(dx*dx+dy*dy)
            if dist<8 or not p.tgt.health or p.tgt.health<=0 then
                if p.tgt.health and p.tgt.health>0 then
                    p.tgt.health=p.tgt.health-p.dmg; p.tgt.killer=p.tower
                    if p.splash then
                        for _,e in ipairs(enemies) do
                            if e~=p.tgt then
                                local d=math.sqrt((e.x-p.tgt.x)^2+(e.y-p.tgt.y)^2)
                                if d<50 then e.health=e.health-p.dmg*0.5; e.killer=p.tower end
                            end
                        end
                        createParticles(p.tgt.x,p.tgt.y,{1,0.5,0},20); snd("splash")
                    end
                    if p.freeze then p.tgt.frozen=1.5; p.tgt.speed=p.tgt.baseSpeed*0.3 end
                    if p.poison then p.tgt.poisoned=3.0 end
                    if p.fire   then p.tgt.burning=2.5 end
                end
                table.remove(projectiles,i)
            else
                p.x=p.x+(dx/dist)*420*rdt; p.y=p.y+(dy/dist)*420*rdt
            end
        end
    end

    -- Particles
    for i=#game.particles,1,-1 do
        local p=game.particles[i]
        p.life=p.life-rdt; p.x=p.x+p.vx*rdt; p.y=p.y+p.vy*rdt; p.vy=p.vy+120*rdt
        p.col[4]=p.life/p.maxLife
        if p.life<=0 then table.remove(game.particles,i) end
    end

    -- Floating text
    for i=#game.floatingText,1,-1 do
        local t=game.floatingText[i]
        t.life=t.life-rdt; t.y=t.y-30*rdt; t.col[4]=t.life/t.maxLife
        if t.life<=0 then table.remove(game.floatingText,i) end
    end
end

-- =============================================================
-- CONTROLLER INPUT
-- =============================================================
function updateController(dt)
    local joy = love.joystick and love.joystick.getJoysticks()[1]
    if not joy then return end

    -- Detect PS5 (DualSense) vs Xbox by name
    local name = joy:getName():lower()
    local isPS  = name:find("dualsense") or name:find("ps5") or name:find("wireless controller")
    -- Button mappings (LÖVE2D indices, 0-based internally but 1-based in API)
    -- PS5:  Cross=1, Circle=2, Square=3, Triangle=4, Options=10
    -- Xbox: A=1,    B=2,      X=3,      Y=4,         Menu=10
    local BTN_CONFIRM  = 1   -- Cross / A
    local BTN_CANCEL   = 2   -- Circle / B
    local BTN_SELL     = 3   -- Square / X
    local BTN_UPGRADE  = 4   -- Triangle / Y
    local BTN_WAVE     = 10  -- Options / Menu

    -- Axes: Left stick move cursor, Right trigger = hold x3
    local lx = joy:getAxis(1) or 0
    local ly = joy:getAxis(2) or 0
    local rt = joy:getAxis(6) or 0   -- R2/RT axis (-1 released, 1 fully pressed)
    ctrl.held["r2"] = rt > 0.5
    ctrl.held["rt"] = rt > 0.5

    -- Move controller cursor with left stick
    local dead = 0.18
    if math.abs(lx) > dead then ctrl.cursorX = math.max(0, math.min(GAME_W, ctrl.cursorX + lx * ctrl.cursorSpd * dt)) end
    if math.abs(ly) > dead then ctrl.cursorY = math.max(SHOP_H, math.min(VH, ctrl.cursorY + ly * ctrl.cursorSpd * dt)) end

    -- D-pad scrolls shop selection
    local dpadR = joy:isDown(12) -- right
    local dpadL = joy:isDown(11) -- left

    if not ctrl._dpadHeld then
        if dpadR then ctrl.shopIdx = math.min(#TOWERS, ctrl.shopIdx + 1); ctrl._dpadHeld=true end
        if dpadL then ctrl.shopIdx = math.max(1, ctrl.shopIdx - 1); ctrl._dpadHeld=true end
    end
    if not dpadR and not dpadL then ctrl._dpadHeld = false end

    -- Confirm (place tower / select)
    if joy:isDown(BTN_CONFIRM) and not ctrl._confirmHeld then
        ctrl._confirmHeld = true
        local tt = TOWERS[ctrl.shopIdx]
        if game.state == "playing" and tt and tt.on then
            if drag.active then
                placeTower(ctrl.cursorX, ctrl.cursorY, drag.tt)
                drag.active = false; drag.tt = nil
            else
                drag.active = true; drag.tt = tt; selTower = nil
            end
        end
        if cs.active then csAdvance() end
    end
    if not joy:isDown(BTN_CONFIRM) then ctrl._confirmHeld = false end

    -- Cancel
    if joy:isDown(BTN_CANCEL) and not ctrl._cancelHeld then
        ctrl._cancelHeld = true
        drag.active = false; drag.tt = nil; selTower = nil
    end
    if not joy:isDown(BTN_CANCEL) then ctrl._cancelHeld = false end

    -- Upgrade
    if joy:isDown(BTN_UPGRADE) and not ctrl._upgradeHeld and selTower then
        ctrl._upgradeHeld = true
        doUpgrade(selTower)
    end
    if not joy:isDown(BTN_UPGRADE) then ctrl._upgradeHeld = false end

    -- Sell
    if joy:isDown(BTN_SELL) and not ctrl._sellHeld and selTower then
        ctrl._sellHeld = true
        doSell(selTower)
    end
    if not joy:isDown(BTN_SELL) then ctrl._sellHeld = false end

    -- Start wave
    if joy:isDown(BTN_WAVE) and not ctrl._waveHeld then
        ctrl._waveHeld = true
        if game.state == "playing" and not game.waveActive then startWave() end
    end
    if not joy:isDown(BTN_WAVE) then ctrl._waveHeld = false end
end

-- =============================================================
-- DRAW HELPERS
-- =============================================================
local function drawTower(t)
    local x,y = t.x,t.y
    local r   = tR(t)
    local lv  = t.level or 1
    local c   = t.col
    local hp  = t.health or 3
    local sc  = r / 15   -- scale all art relative to Lv1 radius

    -- Damage glow
    if hp<3 then
        love.graphics.setColor(1,0.1,0.1,0.28); love.graphics.circle("fill",x,y,r+7)
    end
    -- Badge aura (pulses)
    if t.badge then
        local bc=t.badge.col
        love.graphics.setColor(bc[1],bc[2],bc[3],0.22+math.sin(love.timer.getTime()*3)*0.10)
        love.graphics.circle("fill",x,y,r+10)
    end

    -- Body
    love.graphics.setColor(c[1],c[2],c[3]); love.graphics.circle("fill",x,y,r)
    love.graphics.setColor(1,1,1,0.18);     love.graphics.circle("line",x,y,r)

    -- Level ring
    if lv==2 then
        love.graphics.setColor(0.9,0.9,0.2,0.55); love.graphics.setLineWidth(2)
        love.graphics.circle("line",x,y,r+3); love.graphics.setLineWidth(1)
    elseif lv==3 then
        love.graphics.setColor(1,0.55,0,0.70); love.graphics.setLineWidth(3)
        love.graphics.circle("line",x,y,r+5); love.graphics.setLineWidth(1)
    end

    -- Procedural icon art (scaled with tower)
    love.graphics.setColor(1,1,1,0.9)
    local n=t.name
    if n=="Basic" then
        love.graphics.rectangle("fill",x-3*sc,y-10*sc,6*sc,12*sc)
        love.graphics.rectangle("fill",x-7*sc,y-4*sc,14*sc,4*sc)
    elseif n=="Sniper" then
        love.graphics.setLineWidth(2*sc)
        love.graphics.line(x-14*sc,y,x+14*sc,y)
        love.graphics.line(x+8*sc,y,x+8*sc,y-8*sc); love.graphics.setLineWidth(1)
    elseif n=="Rapid" then
        for i=0,2 do
            local a=(i/3)*math.pi*2-math.pi/2
            love.graphics.rectangle("fill",x+math.cos(a)*5*sc-2*sc,y+math.sin(a)*5*sc-6*sc,4*sc,6*sc)
        end
    elseif n=="Melee" then
        love.graphics.setColor(c[1]+0.2,c[2]+0.1,c[3]); love.graphics.circle("fill",x,y,r*0.42)
        love.graphics.setColor(1,1,1,0.9); love.graphics.setLineWidth(2*sc)
        love.graphics.line(x,y-r*0.82,x,y+r*0.82)
        love.graphics.line(x-r*0.38,y-r*0.22,x+r*0.38,y-r*0.22); love.graphics.setLineWidth(1)
    elseif n=="Splash" then
        love.graphics.setColor(1,0.5,0)
        for i=0,5 do local a=(i/6)*math.pi*2; love.graphics.line(x,y,x+math.cos(a)*12*sc,y+math.sin(a)*12*sc) end
        love.graphics.setColor(1,1,1,0.9); love.graphics.circle("fill",x,y,4*sc)
    elseif n=="Freeze" then
        for i=0,5 do
            local a=(i/6)*math.pi*2
            love.graphics.line(x,y,x+math.cos(a)*11*sc,y+math.sin(a)*11*sc)
            local mx,my=x+math.cos(a)*7*sc,y+math.sin(a)*7*sc
            love.graphics.line(mx,my,mx+math.cos(a+math.pi/6)*4*sc,my+math.sin(a+math.pi/6)*4*sc)
            love.graphics.line(mx,my,mx+math.cos(a-math.pi/6)*4*sc,my+math.sin(a-math.pi/6)*4*sc)
        end
    elseif n=="Laser" then
        love.graphics.setColor(1,0.3,1,0.9); love.graphics.circle("fill",x,y,5*sc)
        for i=0,3 do
            local a=(i/4)*math.pi*2+love.timer.getTime()*3
            love.graphics.setColor(1,0.3,1,0.6); love.graphics.line(x,y,x+math.cos(a)*13*sc,y+math.sin(a)*13*sc)
        end
    elseif n=="Poison" then
        love.graphics.setColor(0.3,0.8,0.1); love.graphics.circle("fill",x,y,7*sc)
        love.graphics.setColor(1,1,1,0.7); love.graphics.print("☠",x-6*sc,y-8*sc,0,0.7*sc,0.7*sc)
    elseif n=="Fire" then
        love.graphics.setColor(1,0.8,0.1); love.graphics.circle("fill",x,y-2*sc,5*sc)
        love.graphics.setColor(1,0.3,0)
        for i=0,2 do local a=-math.pi/2+(i-1)*0.5; love.graphics.line(x,y+4*sc,x+math.cos(a)*9*sc,y+math.sin(a)*9*sc-4*sc) end
    elseif n=="Lightning" then
        love.graphics.setColor(1,1,0.2); love.graphics.setLineWidth(2*sc)
        love.graphics.line(x-3*sc,y-12*sc,x+2*sc,y-3*sc,x-4*sc,y,x+4*sc,y+11*sc); love.graphics.setLineWidth(1)
    end

    -- HP pips
    if hp<3 then
        for pip=1,3 do
            love.graphics.setColor(pip<=hp and {0.2,0.9,0.2} or {0.75,0.1,0.1})
            love.graphics.circle("fill",x-9+(pip-1)*9,y-r-9,3)
        end
    end
    -- Badge icon
    if t.badge then
        love.graphics.setColor(1,1,1); love.graphics.print(t.badge.icon,x-8,y+r+2,0,0.72,0.72)
    end
    -- Kill count small label
    if (t.kills or 0)>0 then
        love.graphics.setColor(1,1,1,0.6)
        love.graphics.print(t.kills,x-8,y-r-18,0,0.65,0.65)
    end

    -- Selection ring
    if selTower==t then
        love.graphics.setColor(1,1,0,0.8); love.graphics.circle("line",x,y,r+6)
    end
end

local function drawEnemy(e)
    local x,y=e.x,e.y; local r=e.radius or 10; local et=e.etype

    if e.frozen   and e.frozen>0   then love.graphics.setColor(0.4,0.7,1,0.3);  love.graphics.circle("fill",x,y,r+5); love.graphics.setColor(0.4,0.7,1)
    elseif e.burning and e.burning>0 then love.graphics.setColor(1,0.4,0.1,0.28); love.graphics.circle("fill",x,y,r+5); love.graphics.setColor(1,0.5,0.1)
    elseif e.poisoned and e.poisoned>0 then love.graphics.setColor(0.3,0.9,0.2,0.28); love.graphics.circle("fill",x,y,r+4); love.graphics.setColor(0.5,1,0.3)
    else love.graphics.setColor(unpack(e.col or {1,0.2,0.2})) end
    love.graphics.circle("fill",x,y,r)

    love.graphics.setColor(1,1,1,0.85)
    if et=="basic" then
        love.graphics.circle("fill",x,y-2,r*0.50)
        love.graphics.rectangle("fill",x-r*0.5,y+r*0.1,r,r*0.5)
        love.graphics.setColor(0.1,0.1,0.1)
        love.graphics.circle("fill",x-2,y-2,1.5); love.graphics.circle("fill",x+2,y-2,1.5)
    elseif et=="fast" then
        local s=r*0.75; love.graphics.polygon("fill",x+s+3,y,x-s,y-s*0.7,x-s*0.3,y,x-s,y+s*0.7)
    elseif et=="tank" then
        local s=r*0.75; love.graphics.setColor(0.8,0.6,0.2)
        love.graphics.rectangle("fill",x-s,y-s*0.7,s*2,s*1.4,2,2)
        love.graphics.setColor(0.4,0.3,0.1); love.graphics.rectangle("fill",x-s*0.4,y-s*0.4,s*1.6,s*0.6)
    elseif et=="boss" then
        love.graphics.setColor(0.9,0,0)
        for i=0,5 do local a=(i/6)*math.pi*2-math.pi/2; love.graphics.line(x,y,x+math.cos(a)*r*1.1,y+math.sin(a)*r*1.1) end
        love.graphics.setColor(1,1,1,0.9); love.graphics.circle("fill",x,y,r*0.42)
    elseif et=="wrecker" then
        love.graphics.setColor(0.9,0.25,1,0.9); love.graphics.setLineWidth(2)
        for i=0,3 do
            local a=(i/4)*math.pi*2+love.timer.getTime()*1.5
            love.graphics.line(x,y,x+math.cos(a)*r,y+math.sin(a)*r)
            love.graphics.circle("fill",x+math.cos(a)*r,y+math.sin(a)*r,3)
        end
        love.graphics.setLineWidth(1); love.graphics.setColor(1,0.5,1,0.9); love.graphics.circle("fill",x,y,r*0.44)
        love.graphics.setColor(0.1,0,0.15); love.graphics.circle("fill",x-2,y-1,1.5); love.graphics.circle("fill",x+2,y-1,1.5)
    end

    local bw=(r+4)*2
    love.graphics.setColor(0.1,0.1,0.1,0.85); love.graphics.rectangle("fill",x-r-4,y-r-10,bw,6)
    local hp=math.max(0,e.health/e.maxHealth)
    love.graphics.setColor(hp>0.5 and {0.2,0.9,0.2} or hp>0.25 and {1,0.8,0} or {1,0.2,0.2})
    love.graphics.rectangle("fill",x-r-4,y-r-10,bw*hp,6)
end

local function drawCutscene()
    local panel = cs.data.panels[cs.panelIdx]
    local acc   = panel.accent
    -- Background (solid tint – replace with atlas art when ready)
    love.graphics.setColor(panel.bg); love.graphics.rectangle("fill",0,0,VW,VH)
    -- Vertical accent bars
    love.graphics.setColor(acc[1],acc[2],acc[3],0.14)
    love.graphics.rectangle("fill",0,0,10,VH); love.graphics.rectangle("fill",VW-10,0,10,VH)
    -- Panel dots
    for i=1,#cs.data.panels do
        love.graphics.setColor(i==cs.panelIdx and acc or {0.38,0.38,0.38})
        love.graphics.circle("fill",VW/2+(i-1-#cs.data.panels/2)*20+10,VH-22,5)
    end
    -- Chapter title
    love.graphics.setColor(acc[1],acc[2],acc[3],0.88)
    love.graphics.printf(cs.data.title,0,28,VW,"center",0,1.05,1.05,VW/2.1,0)
    -- Speaker box
    love.graphics.setColor(acc[1]*0.22,acc[2]*0.22,acc[3]*0.22,0.92)
    love.graphics.rectangle("fill",58,VH-188,230,34,4,4)
    love.graphics.setColor(acc); love.graphics.rectangle("line",58,VH-188,230,34,4,4)
    love.graphics.setColor(1,1,1); love.graphics.printf(panel.speaker,58,VH-180,230,"center",0,0.9,0.9)
    -- Dialogue box
    love.graphics.setColor(0,0,0,0.80); love.graphics.rectangle("fill",48,VH-150,VW-96,132,6,6)
    love.graphics.setColor(acc[1],acc[2],acc[3],0.45); love.graphics.rectangle("line",48,VH-150,VW-96,132,6,6)
    -- Typewriter text
    local full=table.concat(panel.lines,"\n")
    love.graphics.setColor(0.95,0.95,1)
    love.graphics.printf(full:sub(1,cs.shown),68,VH-140,VW-136,"left",0,0.90,0.90)
    -- Continue hint
    if cs.shown>=#full then
        love.graphics.setColor(acc[1],acc[2],acc[3],0.7+math.sin(love.timer.getTime()*3)*0.28)
        local last=cs.panelIdx==#cs.data.panels
        love.graphics.printf(last and "[ ENTER / Cross / A  –  CONTINUE ]" or "[ ENTER / Cross / A  –  NEXT ]",
            0,VH-24,VW,"center",0,0.80,0.80)
    end
end

local function drawLifeMeter(x,y,w,h,cur,max)
    love.graphics.setColor(0.10,0.04,0.04,0.92); love.graphics.rectangle("fill",x,y,w,h,3,3)
    local f=math.max(0,cur/max)
    love.graphics.setColor(f>0.60 and {0.20,0.90,0.20} or f>0.30 and {1,0.75,0.10} or {1,0.15,0.15})
    love.graphics.rectangle("fill",x+1,y+1,(w-2)*f,h-2,2,2)
    love.graphics.setColor(0,0,0,0.30)
    for seg=1,max-1 do love.graphics.rectangle("fill",x+1+(w-2)*(seg/max)-1,y,2,h) end
    love.graphics.setColor(f>0.30 and {0.35,0.9,0.35} or {1,0.3,0.3}); love.graphics.rectangle("line",x,y,w,h,3,3)
    love.graphics.setColor(1,1,1,0.88); love.graphics.printf("♥ "..cur.."/"..max,x,y+1,w,"center",0,0.76,0.76)
end

-- =============================================================
-- MAIN DRAW
-- =============================================================
function love.draw()
    love.graphics.push()
    love.graphics.scale(scaleX,scaleY)

    if cs.active then drawCutscene(); love.graphics.pop(); return end
    if game.state=="menu" then drawMenu(); love.graphics.pop(); return end

    local era=getEra(game.wave)

    love.graphics.push()
    love.graphics.translate(game.shakeX,game.shakeY)

    -- Background
    love.graphics.setColor(era.bg); love.graphics.rectangle("fill",0,SHOP_H,GAME_W,VH-SHOP_H)
    love.graphics.setColor(era.gridC)
    for gx=0,GAME_W,40 do love.graphics.line(gx,SHOP_H,gx,VH) end
    for gy=SHOP_H,VH,40 do love.graphics.line(0,gy,GAME_W,gy) end

    -- Era flash
    if game.eraFlash>0 then
        local a=math.min(1,game.eraFlash)*0.40
        love.graphics.setColor(era.bg[1]+0.28,era.bg[2]+0.18,era.bg[3]+0.14,a)
        love.graphics.rectangle("fill",0,SHOP_H,GAME_W,VH-SHOP_H)
    end

    -- Path
    love.graphics.setLineWidth(34); love.graphics.setColor(era.pathC)
    for i=1,#path-1 do love.graphics.line(path[i].x,path[i].y,path[i+1].x,path[i+1].y) end
    love.graphics.setLineWidth(30); love.graphics.setColor(era.pathC2)
    for i=1,#path-1 do love.graphics.line(path[i].x,path[i].y,path[i+1].x,path[i+1].y) end
    love.graphics.setColor(era.pathC[1]*0.6,era.pathC[2]*0.6,era.pathC[3]*0.6,0.5)
    love.graphics.setLineWidth(2)
    for i=1,#path-1 do love.graphics.line(path[i].x,path[i].y,path[i+1].x,path[i+1].y) end
    love.graphics.setLineWidth(1)

    -- Tower ranges
    for _,t in ipairs(towers) do
        local c=t.col; local r=tR(t)
        love.graphics.setColor(c[1],c[2],c[3],0.07); love.graphics.circle("fill",t.x,t.y,t.range)
        love.graphics.setColor(c[1],c[2],c[3],0.15); love.graphics.circle("line",t.x,t.y,t.range)
    end

    for _,t  in ipairs(towers)  do drawTower(t) end
    for _,e  in ipairs(enemies) do drawEnemy(e) end

    -- Projectiles
    for _,p in ipairs(projectiles) do
        if p.type=="laser" then
            love.graphics.setColor(p.col[1],p.col[2],p.col[3],0.9); love.graphics.setLineWidth(3)
            love.graphics.line(p.x,p.y,p.tgt.x,p.tgt.y)
            love.graphics.setColor(1,1,1,0.35); love.graphics.setLineWidth(1)
            love.graphics.line(p.x,p.y,p.tgt.x,p.tgt.y); love.graphics.setLineWidth(1)
        elseif p.type=="melee" then
            love.graphics.setColor(0.95,0.65,0.2,0.35*p.life/0.3); love.graphics.circle("fill",p.ox,p.oy,p.range)
            love.graphics.setColor(1,0.8,0.3,0.65*p.life/0.3);     love.graphics.circle("line",p.ox,p.oy,p.range)
        elseif p.type~="lightning" then
            love.graphics.setColor(p.col); love.graphics.circle("fill",p.x,p.y,p.splash and 5 or 3)
            if p.freeze  then love.graphics.setColor(0.5,0.8,1,0.6);   love.graphics.circle("fill",p.x,p.y,7)
            elseif p.poison then love.graphics.setColor(0.3,0.9,0.2,0.6); love.graphics.circle("fill",p.x,p.y,5)
            elseif p.fire   then love.graphics.setColor(1,0.5,0.1,0.7);   love.graphics.circle("fill",p.x,p.y,6) end
        end
    end

    for _,p in ipairs(game.particles)   do love.graphics.setColor(p.col); love.graphics.circle("fill",p.x,p.y,p.sz) end
    for _,t in ipairs(game.floatingText) do love.graphics.setColor(t.col); love.graphics.print(t.text,t.x-30,t.y) end

    if game.waveFlash>0 then
        love.graphics.setColor(1,1,0,game.waveFlash*0.85)
        love.graphics.printf("WAVE "..game.wave,0,256,GAME_W,"center",0,2,2,GAME_W/4,0)
    end
    if game.eraFlash>2.7 then
        local a=math.min(1,(game.eraFlash-2.7)*2.5)
        love.graphics.setColor(1,0.7,0.2,a)
        love.graphics.printf("ERA: "..era.name:upper(),0,308,GAME_W,"center",0,1.5,1.5,GAME_W/3,0)
    end

    -- Ghost tower
    if drag.active and drag.tt then
        local mx,my=toVirt(love.mouse.getPosition())
        -- Use controller cursor if joystick active
        if love.joystick and #love.joystick.getJoysticks()>0 then mx,my=ctrl.cursorX,ctrl.cursorY end
        local ok=not onPath(mx,my) and not tooClose(mx,my) and game.money>=drag.tt.cost
        local c=drag.tt.col
        love.graphics.setColor(c[1],c[2],c[3],0.14); love.graphics.circle("fill",mx,my,drag.tt.range)
        love.graphics.setColor(c[1],c[2],c[3],ok and 0.65 or 0.30); love.graphics.circle("fill",mx,my,17)
        love.graphics.setColor(ok and {0,1,0,0.8} or {1,0,0,0.8}); love.graphics.circle("line",mx,my,20)
    end

    -- Controller cursor
    if love.joystick and #love.joystick.getJoysticks()>0 then
        love.graphics.setColor(1,1,1,0.75)
        love.graphics.circle("line",ctrl.cursorX,ctrl.cursorY,10)
        love.graphics.line(ctrl.cursorX-13,ctrl.cursorY,ctrl.cursorX+13,ctrl.cursorY)
        love.graphics.line(ctrl.cursorX,ctrl.cursorY-13,ctrl.cursorX,ctrl.cursorY+13)
    end

    love.graphics.pop()  -- shake

    -- ── RIGHT PANEL ──────────────────────────────────────────
    love.graphics.setColor(0.07,0.07,0.11); love.graphics.rectangle("fill",UI_X,0,UI_W,VH)
    love.graphics.setColor(0.20,0.20,0.30); love.graphics.rectangle("line",UI_X,0,UI_W,VH)
    love.graphics.setColor(era.bg[1]*1.4,era.bg[2]*1.4,era.bg[3]*1.4,0.45)
    love.graphics.rectangle("fill",UI_X+2,0,UI_W-4,20)
    love.graphics.setColor(1,0.80,0.4); love.graphics.printf(era.name,UI_X,3,UI_W,"center",0,0.80,0.80)
    love.graphics.setColor(0.60,0.85,1); love.graphics.printf("BATTLE LOG",UI_X+4,23,UI_W-8,"center",0,0.76,0.76)
    love.graphics.setColor(0.22,0.22,0.32); love.graphics.line(UI_X,38,UI_X+UI_W,38)

    local logMaxY=VH-(selTower and 152 or 10); local logY=40
    for i=#battleLog,math.max(1,#battleLog-30),-1 do
        local entry=battleLog[i]; if logY+13>logMaxY then break end
        love.graphics.setColor(entry.col[1],entry.col[2],entry.col[3],0.92)
        love.graphics.printf(entry.text,UI_X+4,logY,UI_W-8,"left",0,0.65,0.65); logY=logY+13
    end

    -- Selected tower card
    if selTower then
        local t=selTower; local px=UI_X+5; local py=VH-150
        love.graphics.setColor(0.10,0.10,0.16); love.graphics.rectangle("fill",px-5,py-5,UI_W-2,148,4,4)
        love.graphics.setColor(t.col); love.graphics.rectangle("line",px-5,py-5,UI_W-2,148,4,4)
        love.graphics.setColor(1,1,1); love.graphics.printf(t.name.." Lv"..(t.level or 1),px,py,UI_W-12,"center",0,0.85,0.85)
        if t.badge then love.graphics.setColor(t.badge.col); love.graphics.printf(t.badge.icon.." "..t.badge.name.." ("..t.kills.." kills)",px,py+14,UI_W-12,"center",0,0.70,0.70)
        else love.graphics.setColor(0.55,0.55,0.65); love.graphics.printf("Kills: "..(t.kills or 0),px,py+14,UI_W-12,"center",0,0.70,0.70) end
        love.graphics.setColor(0.8,0.8,1)
        love.graphics.printf("DMG:"..t.damage.."  RNG:"..t.range,px,py+28,UI_W-12,"left",0,0.75,0.75)
        love.graphics.printf("SPD:"..string.format("%.2f",t.fireRate),px,py+40,UI_W-12,"left",0,0.75,0.75)
        local thp=t.health or 3
        love.graphics.setColor(thp==3 and {0.3,1,0.3} or thp==2 and {1,0.8,0} or {1,0.2,0.2})
        love.graphics.printf("HP: "..thp.."/3",px,py+52,UI_W-12,"left",0,0.75,0.75)
        if (t.level or 1)<3 then
            local uc=upgradeCost(t); local can=game.money>=uc
            love.graphics.setColor(can and {0.2,0.8,0.3} or {0.35,0.35,0.35})
            love.graphics.rectangle("fill",px,py+68,UI_W-12,24,4,4)
            love.graphics.setColor(1,1,1); love.graphics.printf("Upgrade $"..uc,px,py+74,UI_W-12,"center",0,0.76,0.76)
        else love.graphics.setColor(1,0.8,0); love.graphics.printf("MAX LEVEL",px,py+74,UI_W-12,"center",0,0.80,0.80) end
        love.graphics.setColor(0.75,0.20,0.20); love.graphics.rectangle("fill",px,py+100,UI_W-12,22,4,4)
        love.graphics.setColor(1,1,1); love.graphics.printf("Sell $"..math.floor(sellVal(t)),px,py+106,UI_W-12,"center",0,0.76,0.76)
        -- Controller hints
        love.graphics.setColor(0.55,0.55,0.70); love.graphics.printf("Y/△ Upgrade · X/□ Sell",px,py+128,UI_W-12,"center",0,0.62,0.62)
    end

    -- ── TOP HUD ──────────────────────────────────────────────
    love.graphics.setColor(0.05,0.05,0.09); love.graphics.rectangle("fill",0,0,GAME_W,SHOP_H)
    love.graphics.setColor(0.18,0.18,0.28); love.graphics.rectangle("line",0,0,GAME_W,SHOP_H)

    love.graphics.setColor(1,1,0); love.graphics.print("$"..game.money,6,8,0,1.05,1.05)
    love.graphics.setColor(0.3,0.8,1); love.graphics.print("Wv "..game.wave.."/"..game.maxWave,6,30)
    if not game.waveActive then
        love.graphics.setColor(0.7,1,0.4); love.graphics.print("Next:"..math.ceil(5-game.waveTimer).."s",6,50)
        love.graphics.setColor(0.5,0.5,0.6); love.graphics.print("[SPC/Options/Menu]",6,64)
    else
        love.graphics.setColor(1,0.6,0.2); love.graphics.print("Enemies: "..#enemies,6,50)
        -- Speed indicator
        local holding=love.keyboard.isDown("space") or ctrl.held["r2"] or ctrl.held["rt"]
        if holding then
            love.graphics.setColor(1,0.4,0.1); love.graphics.print("⏩ x3",6,64)
        else
            love.graphics.setColor(0.45,0.45,0.55); love.graphics.print("Hold SPC/R2/RT = x3",6,64)
        end
    end

    -- Life meter
    drawLifeMeter(6,78,128,24,game.lives,15)

    -- Speed button (visual only, actual is hold-based)
    local holding2=love.keyboard.isDown("space") or ctrl.held["r2"] or ctrl.held["rt"]
    local spx=GAME_W-90
    love.graphics.setColor(holding2 and {0.75,0.20,0.08} or {0.18,0.32,0.58})
    love.graphics.rectangle("fill",spx,6,84,28,4,4)
    love.graphics.setColor(1,1,1); love.graphics.printf(holding2 and "⏩ x3 ACTIVE" or "⏩ HOLD x3",spx,14,84,"center",0,0.82,0.82)

    -- Tower shop
    love.graphics.setColor(0.62,0.62,0.86); love.graphics.printf("TOWERS",6,54,130,"right",0,0.72,0.72)

    -- Detect controller
    local hasCtrl = love.joystick and #love.joystick.getJoysticks()>0
    local joy2    = hasCtrl and love.joystick.getJoysticks()[1]
    local jName   = joy2 and joy2:getName():lower() or ""
    local isPS    = jName:find("dualsense") or jName:find("ps5") or jName:find("wireless controller")

    for i,tt in ipairs(TOWERS) do
        local bx,by,bw,bh=shopRect(i)
        local isCtrlSel = hasCtrl and ctrl.shopIdx==i
        if tt.on then
            local afford=game.money>=tt.cost
            love.graphics.setColor(tt.col[1]*0.50,tt.col[2]*0.50,tt.col[3]*0.50,afford and 1 or 0.52)
            love.graphics.rectangle("fill",bx,by,bw,bh,3,3)
            -- Controller selection highlight
            if isCtrlSel then
                love.graphics.setColor(1,1,0,0.9); love.graphics.setLineWidth(2)
                love.graphics.rectangle("line",bx-1,by-1,bw+2,bh+2,3,3); love.graphics.setLineWidth(1)
            else
                love.graphics.setColor(afford and {0.80,0.80,1} or {0.38,0.38,0.38})
                love.graphics.rectangle("line",bx,by,bw,bh,3,3)
            end
            love.graphics.setColor(0,0,0,0.6); love.graphics.print(i<10 and i or "0",bx+3,by+3,0,0.66,0.66)
            love.graphics.setColor(tt.col); love.graphics.circle("fill",bx+bw/2,by+28,9)
            love.graphics.setColor(1,1,1); love.graphics.printf(tt.name,bx,by+40,bw,"center",0,0.60,0.60)
            love.graphics.setColor(afford and {0.3,1,0.5} or {1,0.35,0.35})
            love.graphics.printf("$"..tt.cost,bx,by+54,bw,"center",0,0.64,0.64)
            love.graphics.setColor(0.60,0.60,0.80); love.graphics.printf(tt.desc,bx,by+68,bw,"center",0,0.55,0.55)
        else
            love.graphics.setColor(0.11,0.11,0.15); love.graphics.rectangle("fill",bx,by,bw,bh,3,3)
            love.graphics.setColor(0.22,0.22,0.28); love.graphics.rectangle("line",bx,by,bw,bh,3,3)
            love.graphics.setColor(0.38,0.38,0.44)
            love.graphics.printf("🔒",bx,by+16,bw,"center",0,0.70,0.70)
            love.graphics.printf("W"..tt.wave,bx,by+52,bw,"center",0,0.65,0.65)
        end
    end

    -- End states
    if game.state=="lost" then
        love.graphics.setColor(0,0,0,0.80); love.graphics.rectangle("fill",0,0,VW,VH)
        love.graphics.setColor(1,0.15,0.15); love.graphics.printf("DEFEAT!",0,188,VW,"center",0,2,2,VW/4,0)
        love.graphics.setColor(1,1,1); love.graphics.printf("Survived "..(math.max(1,game.wave-1)).." waves",0,265,VW,"center")
        love.graphics.setColor(0.8,1,0.5); love.graphics.printf("[R] Restart    [M] Menu",0,313,VW,"center")
    elseif game.state=="won" then
        love.graphics.setColor(0,0,0,0.80); love.graphics.rectangle("fill",0,0,VW,VH)
        love.graphics.setColor(0.3,1,0.3); love.graphics.printf("VICTORY!",0,188,VW,"center",0,2,2,VW/4,0)
        love.graphics.setColor(1,1,1)
        love.graphics.printf("The line held. Friendship triumphed.",0,265,VW,"center")
        love.graphics.printf("Final Money: $"..game.money,0,293,VW,"center")
        love.graphics.setColor(0.8,1,0.5); love.graphics.printf("[R] Restart    [M] Menu",0,338,VW,"center")
    end

    love.graphics.pop()
end

-- =============================================================
-- MENU
-- =============================================================
function drawMenu()
    love.graphics.setColor(0.07,0.12,0.07); love.graphics.rectangle("fill",0,0,VW,VH)
    love.graphics.setColor(0.45,0.38,0.25,0.30); love.graphics.setLineWidth(16)
    local mp=ERAS[1].path
    for i=1,#mp-1 do love.graphics.line(mp[i].x,mp[i].y,mp[i+1].x,mp[i+1].y) end
    love.graphics.setLineWidth(1)

    love.graphics.setColor(1,0.90,0.20); love.graphics.printf("LAST BASTION",0,55,VW,"center",0,2.4,2.4,VW/4.8,0)
    love.graphics.setColor(0.65,0.90,1); love.graphics.printf('"Friendship Over Power"',0,162,VW,"center",0,1.0,1.0,VW/2.0,0)
    love.graphics.setColor(0.55,0.70,0.85); love.graphics.printf("Tower Defense · 20 Waves · 5 Eras",0,186,VW,"center",0,0.9,0.9,VW/2,0)

    local bx=VW/2-100
    love.graphics.setColor(0.18,0.55,0.18); love.graphics.rectangle("fill",bx,220,200,48,8,8)
    love.graphics.setColor(0.45,1,0.45); love.graphics.rectangle("line",bx,220,200,48,8,8)
    love.graphics.setColor(1,1,1); love.graphics.printf("▶  PLAY",bx,238,200,"center",0,1.1,1.1)

    love.graphics.setColor(0.18,0.18,0.50); love.graphics.rectangle("fill",bx,282,200,34,8,8)
    love.graphics.setColor(0.40,0.40,1);    love.graphics.rectangle("line",bx,282,200,34,8,8)
    love.graphics.setColor(1,1,1); love.graphics.printf("⛶  Fullscreen",bx,293,200,"center",0,0.88,0.88)

    -- Era cards
    local cw=172
    for i,e in ipairs(ERAS) do
        local ex=28+(i-1)*(cw+10); local ey=346
        love.graphics.setColor(e.bg[1]*1.3+0.07,e.bg[2]*1.3+0.07,e.bg[3]*1.3+0.07,0.88)
        love.graphics.rectangle("fill",ex,ey,cw,118,6,6)
        love.graphics.setColor(e.pathC2); love.graphics.rectangle("line",ex,ey,cw,118,6,6)
        love.graphics.setColor(1,0.85,0.4); love.graphics.printf(e.name,ex,ey+7,cw,"center",0,0.95,0.95)
        love.graphics.setColor(0.72,0.72,0.84); love.graphics.printf("Waves "..e.waveStart.."-"..(e.waveStart+3),ex,ey+27,cw,"center",0,0.78,0.78)
        local m=e.enemyMult; love.graphics.setColor(1,0.52,0.52)
        love.graphics.printf("×"..m.hp.." HP · ×"..m.spd.." Spd",ex,ey+46,cw,"center",0,0.72,0.72)
        love.graphics.setColor(e.pathC2); love.graphics.setLineWidth(2)
        local sc=0.14
        for j=1,#e.path-1 do
            love.graphics.line(ex+6+e.path[j].x*sc,ey+72+e.path[j].y*sc*0.28,
                               ex+6+e.path[j+1].x*sc,ey+72+e.path[j+1].y*sc*0.28)
        end; love.graphics.setLineWidth(1)
    end

    love.graphics.setColor(0.65,0.65,0.75)
    love.graphics.printf("Drag towers · Click/Cross/A to place · Hold SPACE/R2/RT = ×3 speed",0,488,VW,"center",0,0.83,0.83)
    love.graphics.setColor(0.65,0.40,0.90)
    love.graphics.printf("🏅 Earn kills → badges → auto-upgrades  ·  ⚠ Wreckers destroy towers (Wave 10+)",0,510,VW,"center",0,0.82,0.82)
    love.graphics.setColor(0.50,0.50,0.60)
    love.graphics.printf("PS5: Cross=Place · △=Upgrade · □=Sell · R2=Speed · Options=Wave   Xbox: A · Y · X · RT · Menu",
        0,532,VW,"center",0,0.75,0.75)
end

-- =============================================================
-- INPUT (keyboard / mouse)
-- =============================================================
function love.keypressed(key)
    if key=="f11" or (key=="return" and love.keyboard.isDown("lalt")) then
        love.window.setFullscreen(not love.window.getFullscreen()); resize(); return
    end
    if cs.active and (key=="return" or key=="escape") then csAdvance(); return end
    if game.state=="menu" then
        if key=="return" then startGame() end; return
    end
    if key=="r" and (game.state=="lost" or game.state=="won") then startGame(); return end
    if key=="m" and (game.state=="lost" or game.state=="won") then game.state="menu"; return end
    if key=="escape" then
        if drag.active then drag.active=false; drag.tt=nil
        elseif selTower then selTower=nil end; return
    end
    -- Space: start wave if not active (during wave it's held for x3)
    if key=="space" and not game.waveActive and game.state=="playing" then startWave(); return end
    -- Hotkeys 1-9, 0=10
    local num=tonumber(key); if num==0 then num=10 end
    if num and num>=1 and num<=#TOWERS and TOWERS[num].on then
        drag.active=true; drag.tt=TOWERS[num]; selTower=nil
    end
end

function love.mousepressed(x, y, button)
    if cs.active then if button==1 then csAdvance() end; return end
    local vx,vy=toVirt(x,y)
    if game.state=="menu" then
        if vx>=VW/2-100 and vx<=VW/2+100 then
            if vy>=220 and vy<=268 then startGame() end
            if vy>=282 and vy<=316 then love.window.setFullscreen(not love.window.getFullscreen()); resize() end
        end; return
    end
    if game.state~="playing" then return end

    -- Speed button click
    local spx=GAME_W-90
    if vx>=spx and vx<=spx+84 and vy>=6 and vy<=34 then return end  -- visual only, hold=speed

    -- Shop click
    if button==1 and vy>=SY0 and vy<=SY0+SBH then
        for i,tt in ipairs(TOWERS) do
            local bx,by,bw,bh=shopRect(i)
            if vx>=bx and vx<=bx+bw and vy>=by and vy<=by+bh then
                if tt.on then drag.active=true; drag.tt=tt; selTower=nil end; return
            end
        end
    end

    -- Right panel
    if selTower and vx>=UI_X then
        local t=selTower; local px=UI_X+5; local py=VH-150
        if vx>=px and vx<=px+UI_W-12 and vy>=py+68 and vy<=py+92 then doUpgrade(t); return end
        if vx>=px and vx<=px+UI_W-12 and vy>=py+100 and vy<=py+122 then doSell(t); return end
    end

    -- Place
    if button==1 and drag.active and drag.tt then
        if vx>=0 and vx<GAME_W and vy>=SHOP_H then placeTower(vx,vy,drag.tt); drag.active=false; drag.tt=nil end; return
    end

    -- Select tower
    if button==1 and not drag.active and vx<GAME_W and vy>=SHOP_H then
        selTower=nil
        for _,t in ipairs(towers) do
            if math.sqrt((t.x-vx)^2+(t.y-vy)^2)<tR(t)+5 then selTower=t; return end
        end
    end

    if button==2 then drag.active=false; drag.tt=nil; selTower=nil end
end

function love.mousereleased(x, y, button)
    local vx,vy=toVirt(x,y)
    if button==1 and drag.active and drag.tt then
        if vx>=0 and vx<GAME_W and vy>=SHOP_H then placeTower(vx,vy,drag.tt) end
        drag.active=false; drag.tt=nil
    end
end

-- =============================================================
-- GAME FUNCTIONS
-- =============================================================
function placeTower(x, y, tt)
    if game.money>=tt.cost and not onPath(x,y) and not tooClose(x,y) then
        table.insert(towers,{
            x=x,y=y,range=tt.range,damage=tt.dmg,fireRate=tt.rate,
            cooldown=0,col=tt.col,name=tt.name,baseCost=tt.cost,level=1,health=3,kills=0,badge=nil,
            isSplash=tt.name=="Splash",isFreeze=tt.name=="Freeze",isLaser=tt.name=="Laser",
            isPoison=tt.name=="Poison",isFire=tt.name=="Fire",isLightning=tt.name=="Lightning",
            isMelee=tt.name=="Melee",
        })
        game.money=game.money-tt.cost; game.moneyFlash=1
        createParticles(x,y,tt.col,15); addBattleLog("Placed "..tt.name,{0.7,1,0.7}); snd("place")
        return true
    end
    return false
end

function upgradeCost(t) return math.floor((t.baseCost or 30)*((t.level or 1)*1.5)) end
function sellVal(t)
    local bc=t.baseCost or 30; local lv=t.level or 1; local inv=bc
    for l=1,lv-1 do inv=inv+math.floor(bc*(l*1.5)) end; return inv*0.6
end

function doUpgrade(t)
    if (t.level or 1)>=3 then return end
    local uc=upgradeCost(t)
    if game.money>=uc then
        game.money=game.money-uc; t.level=(t.level or 1)+1
        t.damage=math.floor(t.damage*1.5); t.range=math.floor(t.range*1.1)
        t.fireRate=t.fireRate*0.75; t.health=3
        createParticles(t.x,t.y,{1,1,0},22)
        addFloatingText("UPGRADED!",t.x,t.y-32,{1,1,0})
        addBattleLog(t.name.." upgraded to Lv"..t.level,{1,1,0}); snd("upgrade")
    end
end

function doSell(t)
    local sv=math.floor(sellVal(t)); game.money=game.money+sv
    for j,tw in ipairs(towers) do if tw==t then table.remove(towers,j); break end end
    if selTower==t then selTower=nil end
    addBattleLog("Sold "..t.name.." for $"..sv,{1,0.7,0.3})
end

function resetGame()
    game={state="playing",money=200,lives=15,wave=1,maxWave=20,
          waveActive=false,waveTimer=0,spawnTimer=0,spawnCount=0,
          shake=0,shakeX=0,shakeY=0,particles={},floatingText={},
          waveFlash=0,moneyFlash=0,eraFlash=0}
    towers,enemies,projectiles,battleLog={},{},{},{}
    cs.active=false; cs.data=nil; selTower=nil
    drag.active=false; drag.tt=nil
    path=ERAS[1].path
    for _,tt in ipairs(TOWERS) do if tt.wave then tt.on=false end end
end

function startGame()
    resetGame(); game.state="cutscene"
    startCutscene("intro", function()
        game.state="playing"
    end)
end

function startWave()
    game.waveActive=true; game.spawnTimer=0; game.spawnCount=0; game.waveFlash=1
    addBattleLog("=== Wave "..game.wave.." started! ===",{1,0.8,0.2}); snd("wave")
end

-- =============================================================
-- ENEMIES
-- =============================================================
local ETYPES={
    {et="basic",   col={1,0.20,0.20},     rb=10, sm=1.00, hm=1.00, dm=1, rm=1.0, nm="Grunt"},
    {et="fast",    col={1,0.65,0.10},     rb=8,  sm=1.75, hm=0.60, dm=1, rm=1.2, nm="Runner"},
    {et="tank",    col={0.60,0.50,0.20},  rb=13, sm=0.55, hm=2.60, dm=2, rm=2.0, nm="Tank"},
    {et="boss",    col={0.85,0.05,0.05},  rb=16, sm=0.45, hm=5.20, dm=3, rm=5.0, nm="Boss"},
    {et="wrecker", col={0.55,0.05,0.80},  rb=12, sm=0.85, hm=1.80, dm=1, rm=3.0, nm="Wrecker"},
}

function spawnEnemy()
    local era=getEra(game.wave); local em=era.enemyMult
    local bH=(40+game.wave*12)*em.hp; local bS=(45+game.wave*3)*em.spd
    local roll=math.random(); local et
    if game.wave>=10 and roll<0.12 then et=ETYPES[5]
    elseif game.wave>=15 and roll<0.27 then et=ETYPES[4]
    elseif game.wave>=8  and roll<0.45 then et=ETYPES[3]
    elseif game.wave>=4  and roll<0.65 then et=ETYPES[2]
    else et=ETYPES[1] end
    table.insert(enemies,{
        x=path[1].x,y=path[1].y,pathIndex=2,
        speed=bS*et.sm,baseSpeed=bS*et.sm,
        health=bH*et.hm,maxHealth=bH*et.hm,
        reward=math.floor((8+game.wave*1.5)*et.rm),
        dmg=math.ceil(et.dm),col=et.col,radius=et.rb*em.sz,
        etype=et.et,name=et.nm,
        wreckerCD=et.et=="wrecker" and 2.0 or nil,killer=nil,
    })
end

function updateEnemy(e, dt)
    if e.pathIndex>#path then e.x=e.x+e.speed*dt; return end
    local tgt=path[e.pathIndex]; local dx=tgt.x-e.x; local dy=tgt.y-e.y
    local dist=math.sqrt(dx*dx+dy*dy)
    if dist<8 then e.pathIndex=e.pathIndex+1
    else e.x=e.x+(dx/dist)*e.speed*dt; e.y=e.y+(dy/dist)*e.speed*dt end
end

function findTarget(tower)
    local best,bp=nil,-1
    for _,e in ipairs(enemies) do
        local d=math.sqrt((e.x-tower.x)^2+(e.y-tower.y)^2)
        if d<=tower.range then
            local prog=e.pathIndex*1000+(e.x+e.y)
            if prog>bp then bp=prog; best=e end
        end
    end
    return best
end

function fireShot(tower, tgt)
    if tower.isMelee then
        table.insert(projectiles,{type="melee",ox=tower.x,oy=tower.y,range=tower.range,
            dmg=tower.damage,tower=tower,col=tower.col,life=0.28})
        snd("melee"); return
    end
    local p={x=tower.x,y=tower.y,tgt=tgt,dmg=tower.damage,col=tower.col,tower=tower}
    if tower.isLaser then p.type="laser"; p.life=0.15; snd("laser")
    elseif tower.isLightning then p.type="lightning"; createParticles(tower.x,tower.y,{1,1,0.3},6); snd("shoot")
    else
        if tower.isSplash  then p.splash=true end
        if tower.isFreeze  then p.freeze=true end
        if tower.isPoison  then p.poison=true end
        if tower.isFire    then p.fire=true   end
        snd("shoot")
    end
    table.insert(projectiles,p)
end

-- =============================================================
-- UTILITY
-- =============================================================
function onPathCheck(x, y, pt)
    for i=1,#pt-1 do
        if ptLineDist(x,y,pt[i].x,pt[i].y,pt[i+1].x,pt[i+1].y)<35 then return true end
    end
    return false
end
function onPath(x,y) return onPathCheck(x,y,path) end
function tooClose(x,y)
    for _,t in ipairs(towers) do if math.sqrt((t.x-x)^2+(t.y-y)^2)<32 then return true end end
    return false
end
function ptLineDist(px,py,x1,y1,x2,y2)
    local dx,dy=x2-x1,y2-y1; local len=math.sqrt(dx*dx+dy*dy)
    if len==0 then return math.sqrt((px-x1)^2+(py-y1)^2) end
    local t=math.max(0,math.min(1,((px-x1)*dx+(py-y1)*dy)/(len*len)))
    return math.sqrt((px-(x1+t*dx))^2+(py-(y1+t*dy))^2)
end
