-- main.lua
_G.love = require("love")

-- VARIABLES GLOBALES
local state = "intro"
local timer = 0
local fade = 0
local introBg, logo, bgMenu
local skipIntro = false
local music, hoverSound, clickSound, btnSlideSound
local menuLogoScale = 0.05
local menuLogoAlpha = 0
local logoTargetScale = 0.25
local logoFadeSpeed = 3
local logoScaleSpeed = 2
local menuVolume = 0.1 -- volumen por defecto de música
local sfxVolume = 0.1  -- volumen por defecto de efectos
-- BOTONES
local buttons = {
    {
        name = "Play",
        images = {
            normal = love.graphics.newImage("assets/misc/buttons/start_b.png"),
            hover  = love.graphics.newImage("assets/misc/buttons/Hover-start_b.png"),
            click  = love.graphics.newImage("assets/misc/buttons/Pressed-start_b.png"),
        },
        state = "normal",
        anchor = "center",
        offsetX = 0,
        offsetY = 40,
        scale = 1.75,
        animDelay = 0.0,
        animSpeed = 600,
        animX = -2000,
        animY = 0,
        animStarted = false,
    },
    {
        name = "Config",
        images = {
            normal = love.graphics.newImage("assets/misc/buttons/config_b.png"),
            hover  = love.graphics.newImage("assets/misc/buttons/Hover-config_b.png"),
            click  = love.graphics.newImage("assets/misc/buttons/Pressed-config_b.png"),
        },
        state = "normal",
        anchor = "bottom-right",
        offsetX = -20,
        offsetY = -20,
        scale = 1.25,
        animDelay = 0.7,
        animSpeed = 600,
        animX = 2000,
        animY = 0,
        animStarted = false,
    },
    {
        name = "Exit",
        images = {
            normal = love.graphics.newImage("assets/misc/buttons/exit_b.png"),
            hover  = love.graphics.newImage("assets/misc/buttons/Hover-exit_b.png"),
            click  = love.graphics.newImage("assets/misc/buttons/Pressed-exit_b.png"),
        },
        state = "normal",
        anchor = "center",
        offsetX = 0,
        offsetY = 140,
        scale = 1.6,
        animDelay = 0.5,
        animSpeed = 600,
        animX = -2000,
        animY = 0,
        animStarted = false,
    },
}

-- PANEL DE CONFIGURACION
local configPanel = {
    active = false,
    closing = false,
    animX = love.graphics.getWidth(),
    targetX = love.graphics.getWidth() - 400,
    width = 400,
    height = love.graphics.getHeight(),
    speed = 1200,
    bgColor = {0,0,0,0.7},
    sliders = {
        music = {x=50, y=100, w=300, h=20, handleW=20, handleH=40, dragging=false},
        sfx   = {x=50, y=200, w=300, h=20, handleW=20, handleH=40, dragging=false}
    }
}

-- LOVE.LOAD
function love.load()
    love.graphics.setDefaultFilter("nearest", "nearest")
    love.graphics.setFont(love.graphics.newFont(32))
    introBg = love.graphics.newImage("assets/luvmark.png")
    logo = love.graphics.newImage("assets/LOGO.png")
    bgMenu = love.graphics.newImage("assets/bg/bg_menu.png")

    music = love.audio.newSource("assets/music/jazzy intro.mp3", "stream")
    music:setLooping(true)
    music:setVolume(menuVolume)
    music:play()

    hoverSound = love.audio.newSource("assets/music/sndEffects/button-hov1.mp3", "static")
    clickSound = love.audio.newSource("assets/music/sndEffects/button-menu-start1.mp3", "static")
    btnSlideSound = love.audio.newSource("assets/music/sndEffects/slide1.mp3", "static")
end

-- LOVE.UPDATE
function love.update(dt)
    timer = timer + dt

    -- INTRO
    if state == "intro" then
        if skipIntro then
            fade = math.max(0, fade - dt*3)
            if fade <= 0 then state = "menu"; timer = 0; skipIntro=false end
        elseif timer < 2 then fade = math.min(1, timer / 1.5)
        elseif timer < 4 then fade = 1
        elseif timer < 5 then fade = 1-(timer-4)
        else state="menu"; timer=0 end

    -- MENU
    elseif state == "menu" then
        menuLogoAlpha = math.min(1, menuLogoAlpha + dt * logoFadeSpeed)
        menuLogoScale = math.min(logoTargetScale, menuLogoScale + dt * logoScaleSpeed)

        if menuLogoAlpha >= 1 and menuLogoScale >= logoTargetScale then
            for _, b in ipairs(buttons) do
                local uiScale = love.graphics.getHeight() / 1080
                local img = b.images[b.state]
                local bw = img:getWidth() * b.scale * uiScale
                local bh = img:getHeight() * b.scale * uiScale
                local bx, by
                if b.anchor=="center" then bx=love.graphics.getWidth()/2-bw/2+b.offsetX; by=love.graphics.getHeight()/2-bh/2+b.offsetY
                elseif b.anchor=="top-left" then bx=b.offsetX; by=b.offsetY
                elseif b.anchor=="top-right" then bx=love.graphics.getWidth()-bw+b.offsetX; by=b.offsetY
                elseif b.anchor=="bottom-left" then bx=b.offsetX; by=love.graphics.getHeight()-bh+b.offsetY
                elseif b.anchor=="bottom-right" then bx=love.graphics.getWidth()-bw+b.offsetX; by=love.graphics.getHeight()-bh+b.offsetY end

                if b.animY==0 then b.animY=by end
                if timer>=b.animDelay then
                    if not b.animStarted then local s=btnSlideSound:clone(); s:play(); b.animStarted=true end
                    local diff = bx - b.animX
                    if math.abs(diff)>1 then b.animX=b.animX+diff*math.min(1,dt*10) else b.animX=bx end
                end
            end
        end

        -- hover de botones
        local mx,my = love.mouse.getPosition()
        for _, b in ipairs(buttons) do
            local wasHovered = (b.state=="hover")
            local hovered = mx>b.x and mx<b.x+b.w and my>b.y and my<b.y+b.h
            if hovered then b.state = love.mouse.isDown(1) and "click" or "hover" else b.state="normal" end
            if b.state=="hover" and not wasHovered then hoverSound:stop(); hoverSound:play() end
        end
    end

    -- ANIMAR PANEL DE CONFIG
    if configPanel.active then
        if not configPanel.closing then
            configPanel.animX = math.max(configPanel.targetX, configPanel.animX - configPanel.speed*dt)
        else
            configPanel.animX = math.min(love.graphics.getWidth(), configPanel.animX + configPanel.speed*dt)
            if configPanel.animX >= love.graphics.getWidth() then configPanel.active=false; configPanel.closing=false end
        end
    end
end

-- LOVE.DRAW
function love.draw()
    local screenW, screenH = love.graphics.getWidth(), love.graphics.getHeight()

    -- INTRO
    if state=="intro" then
        local scaleX = screenW/introBg:getWidth()
        local scaleY = screenH/introBg:getHeight()
        love.graphics.setColor(1,1,1,fade)
        love.graphics.draw(introBg,0,0,0,scaleX,scaleY)
        love.graphics.setColor(1,1,1,1)

    elseif state=="menu" then
        local scaleX, scaleY = screenW/bgMenu:getWidth(), screenH/bgMenu:getHeight()
        love.graphics.setColor(1,1,1,1)
        love.graphics.draw(bgMenu,0,0,0,scaleX,scaleY)

        local logoW,logoH = logo:getWidth(), logo:getHeight()
        local logoX,logoY = screenW/2-(logoW*menuLogoScale)/2, screenH*0.1
        love.graphics.setColor(1,1,1,menuLogoAlpha)
        love.graphics.draw(logo,logoX,logoY,0,menuLogoScale,menuLogoScale)
        love.graphics.setColor(1,1,1,1)

        local uiScale = screenH/1080
        for _,b in ipairs(buttons) do
            local img=b.images[b.state]
            local bw,bh=img:getWidth()*b.scale*uiScale, img:getHeight()*b.scale*uiScale
            love.graphics.setColor(1,1,1,1)
            love.graphics.draw(img,b.animX,b.animY,0,b.scale*uiScale,b.scale*uiScale)
            b.x,b.y,b.w,b.h=b.animX,b.animY,bw,bh
        end
    end

    -- PANEL DE CONFIG
    if configPanel.active then
        love.graphics.setColor(configPanel.bgColor)
        love.graphics.rectangle("fill",configPanel.animX,0,configPanel.width,configPanel.height)

        -- sliders
        for name, s in pairs(configPanel.sliders) do
            love.graphics.setColor(1,1,1,0.3)
            love.graphics.rectangle("fill",configPanel.animX+s.x, s.y, s.w, s.h)

            local vol = (name=="music") and menuVolume or sfxVolume
            local handleX = configPanel.animX+s.x+vol*s.w-s.handleW/2
            love.graphics.setColor(1,1,1,1)
            love.graphics.rectangle("fill", handleX, s.y-(s.handleH-s.h)/2, s.handleW, s.handleH)
        end
    end
end

-- INPUTS
function love.mousepressed(x,y,button)
    if button==1 then
        if state=="intro" then skipIntro=true
        elseif state=="menu" then
            for _,b in ipairs(buttons) do
                local hovered = x>b.x and x<b.x+b.w and y>b.y and y<b.y+b.h
                if hovered then
                    b.state="click"
                    if b.name=="Config" then
                        if configPanel.active and not configPanel.closing then
                            configPanel.closing=true
                        else
                            configPanel.active=true
                        end
                    elseif b.name=="Exit" then love.event.quit()
                    elseif b.name=="Play" then print("Play pressed!") end
                end
            end
        end

        -- sliders dragging
        if configPanel.active then
            for _, s in pairs(configPanel.sliders) do
                local handleX = configPanel.animX+s.x + ((s==configPanel.sliders.music) and menuVolume or sfxVolume)*s.w - s.handleW/2
                if x>handleX and x<handleX+s.handleW and y>s.y-(s.handleH-s.h)/2 and y<s.y+s.handleH then
                    s.dragging = true
                end
            end
        end
    end
end

function love.mousereleased(x,y,button)
    if button==1 then
        for _, s in pairs(configPanel.sliders) do s.dragging=false end
    end
end

function love.mousemoved(x,y,dx,dy,istouch)
    if configPanel.active then
        for name,s in pairs(configPanel.sliders) do
            if s.dragging then
                local relX = x - configPanel.animX - s.x
                local vol = math.max(0, math.min(1, relX / s.w))
                if name=="music" then menuVolume=vol; music:setVolume(menuVolume)
                else sfxVolume=vol; hoverSound:setVolume(sfxVolume); clickSound:setVolume(sfxVolume) end
            end
        end
    end
end

function love.keypressed(key)
    if key=="escape" and configPanel.active then
        configPanel.closing=true
    end
end