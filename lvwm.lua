local lvwm = require "lua.classic.classic":extend()

function lvwm:new(x, y, w, h, title, thgt, col, colactive, colbg, scene)
    self.x = x or 0
    self.y = y or 0
    self.w = w or 0
    self.h = h or 0
    self.title = title
    self.thgt = thgt
    self.col = (col) and col or {1, 1, 1, 1}
    self.colactive = (colactive) and colactive or {1, 1, 1, 1}
    self.colbg = (colbg) and colbg or {1, 1, 1, 1}
    self.scene = scene
end

function lvwm:mousepressed(b, x, y)
    
end

function lvwm:mousereleased(b, x, y)
    
end

function lvwm:mousemoved(x, y)
    
end

function lvwm:update(dt)

end

function lvwm:keypressed(k)
    
end

function lvwm:keyreleased(k)
    
end

function lvwm:draw()

end

return lvwm
