local lg, lk, lm = love.graphics, love.keyboard, love.mouse
local tests = require "lua.classic.classic":extend()
-- for window contents
function tests:new()
    self.count = 1
end

function tests:mousepressed(x, y, b, presses)
    self.count = self.count + 1
    print(self.count)
end

function tests:mousereleased(x, y, b, presses)

end

function tests:mousemoved(x, y, dx, dy)

end

function tests:keypressed(k)

end

function tests:keyreleased(k)

end

function tests:update(dt)

end

function tests:draw()
    lg.setColor(1, 1, 1)
    lg.rectangle("fill", 20, 20, 100, 100)
    lg.print(":3", love.math.random(150, 153), love.math.random(150, 153))
end

return tests
