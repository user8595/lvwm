local lg, lk, lm, lmth = love.graphics, love.keyboard, love.mouse, love.math
local tests = require "lua.classic.classic":extend()
local function aabb(x1, y1, w1, h1, x2, y2, w2, h2)
    return x1 < x2 + w2 and x1 + w1 > x2 and y1 < y2 + h2 and y1 + h1 > y2
end

-- for window contents
function tests:new(wm_w, wm_h)
    self.count = 1
    self.col_slider = 0
    self.states = {
        cslider = false
    }
    self.boxrand = { 1, 0 }
    self.bridx = { math.floor(lmth.random(1, 2)), math.floor(lmth.random(1, 2)), math.floor(lmth.random(1, 2)) }
    self.wm_w = wm_w
    self.wm_h = wm_h
    self.bx, self.by = wm_w - 10, wm_h - 10
end

function tests:getwmsize()
    return self.wm_w, self.wm_h
end

function tests:onwmresize(w, h)
    self.wm_w, self.wm_h = w, h
    self.bx, self.by = w - 10, h - 10
end

function tests:update(dt)
end

function tests:fgupdate(dt, wx, wy)
end

function tests:mousepressed(x, y, b, presses)
    self.count = self.count + 1
    if b == 1 then
        if aabb(x, y, 1, 1, self.col_slider + 10, 95, 70 / 10, 10) then
            self.states.cslider = true
        end
    end
end

function tests:mousereleased(x, y, b, presses)
    for k, _ in pairs(self.states) do
        self.states[k] = false
    end
end

function tests:mousemoved(x, y, dx, dy)
    if lm.isDown(1) then
        if self.states.cslider then
            if self.col_slider > 70 - 70 / 10 then
                self.col_slider = 70 - 70 / 10
            elseif self.col_slider < 0 then
                self.col_slider = 0
            else
                self.col_slider = self.col_slider + dx
            end
            self.boxrand[2] = self.col_slider / (70 - 70 / 10)
        end
    end
end

function tests:keypressed(k)

end

function tests:keyreleased(k)

end

function tests:textinput(t)

end

function tests:draw()
    lg.setColor(self.boxrand[self.bridx[1]], self.boxrand[self.bridx[2]], self.boxrand[self.bridx[3]])
    lg.rectangle("fill", 10, 20, 70, 70)
    lg.print(
        string.format("%.2f\n%.2f\n%.2f", self.boxrand[self.bridx[1]] * 255, self.boxrand[self.bridx[2]] * 255,
            self.boxrand[self.bridx[3]] * 255), 85, 20)
    lg.print(":3", love.math.random(150, 153), love.math.random(150, 153))
    lg.setColor(1, 1, 1, 0.25)
    lg.rectangle("fill", 10, 95, 70, 10)
    lg.setColor(1, 1, 1, 0.5)
    lg.rectangle("fill", 10 + self.col_slider, 95, 70 / 10, 10)
    lg.rectangle("fill", self.bx, self.by, 10, 10)
    lg.setColor(1, 1, 1, 1)
end

return tests
