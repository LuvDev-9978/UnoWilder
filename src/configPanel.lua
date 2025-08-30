local ConfigPanel = {}

function ConfigPanel.new(width, height, speed)
    local self = {
        active = false,
        closing = false,
        animX = love.graphics.getWidth(),
        targetX = love.graphics.getWidth() - width,
        width = width,
        height = height,
        speed = speed or 1200,
        bgColor = {0,0,0,0.7},
        sliders = {
            music = {x=50, y=100, w=300, h=20, handleW=20, handleH=40, dragging=false},
            sfx   = {x=50, y=200, w=300, h=20, handleW=20, handleH=40, dragging=false}
        }
    }
    return self
end

function ConfigPanel:update(dt)
    if self.active then
        if not self.closing then
            self.animX = math.max(self.targetX, self.animX - self.speed*dt)
        else
            self.animX = math.min(love.graphics.getWidth(), self.animX + self.speed*dt)
            if self.animX >= love.graphics.getWidth() then
                self.active=false
                self.closing=false
            end
        end
    end
end

function ConfigPanel:draw(menuVolume, sfxVolume)
    if not self.active then return end
    love.graphics.setColor(self.bgColor)
    love.graphics.rectangle("fill", self.animX, 0, self.width, self.height)

    for name, s in pairs(self.sliders) do
        love.graphics.setColor(1,1,1,0.3)
        love.graphics.rectangle("fill", self.animX+s.x, s.y, s.w, s.h)
        local vol = (name=="music") and menuVolume or sfxVolume
        local handleX = self.animX+s.x+vol*s.w-s.handleW/2
        love.graphics.setColor(1,1,1,1)
        love.graphics.rectangle("fill", handleX, s.y-(s.handleH-s.h)/2, s.handleW, s.handleH)
    end
end

return ConfigPanel
