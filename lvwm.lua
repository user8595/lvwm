local lg, lk, lm = love.graphics, love.keyboard, love.mouse
local lvwm = require "lua.classic.classic":extend()

-- https://stackoverflow.com/a/1855903
local function ctr(col)
    local lum = (.299 * col[1] + .587 * col[2] + .114 * col[3]) / 1
    return (lum > .5) and 0 or 1
end

local function aabb(x1, y1, w1, h1, x2, y2, w2, h2)
    return x1 < x2 + w2 and x1 + w1 > x2 and y1 < y2 + h2 and y1 + h1 > y2
end

---creates new window object
---@param id integer
---@param x integer
---@param y integer
---@param w integer
---@param h integer
---@param title string
---@param thgt integer
---@param col table
---@param colactive table
---@param colbg table
---@param scene table -- should be a OOP object
function lvwm:new(id, x, y, w, h, title, thgt, col, colactive, colbg, scene)
    if not id then
        error("window object does not have id number (id: " .. id .. ")", 0)
    end
    self.id = id
    self.x = x or 0
    self.y = y or 0
    self.ismove = false
    self.w = w or 0
    self.h = h or 0
    self.title = title
    self.thgt = thgt
    self.col = (col) and col or { 1, 1, 1, 1 }
    self.colactive = (colactive) and colactive or { 1, 1, 1, 1 }
    self.colbg = (colbg) and colbg or { 1, 1, 1, 1 }
    self.scene = scene

    self.active = false
    self.mini = false
    --TODO: Implement window resizing
    self.resize = false
    self.isclose = false
    --TODO: Implement window ordering
    self.zidx = 0
end

function lvwm:getareaid(title)
    local mx, my = lm.getPosition()
    if aabb(mx, my, 1, 1, self.x, self.y, self.w, (title) and self.thgt or self.h + self.thgt) then
        return self.id
    end
end

function lvwm:getclose()
    return self.isclose
end

function lvwm:setpos(x, y)
    self.x, self.y = x, y
end

function lvwm:setsize(w, h)
    self.w, self.h = w, h
end

function lvwm:mousepressed(x, y, b)
    if b == 1 then
        if aabb(x, y, 1, 1, self.x, self.y, self.w - self.thgt, self.thgt) then
            self.ismove = true
        end
        if aabb(x, y, 1, 1, self.x, self.y, self.w, self.h + self.thgt) then
            self.active = true
            self.zidx = self.zidx + 1
        else
            self.active = false
        end
    end
end

function lvwm:mousereleased(x, y, b)
    if b == 1 then
        if self.active then
            if aabb(x, y, 1, 1, self.x + (self.w - self.thgt), self.y, self.thgt, self.thgt) then
                self.isclose = true
            end
        end
    end
    self.ismove = false
end

function lvwm:mousemoved(x, y, dx, dy)
    if self.active then
        if lm.isDown(1) then
            if self.ismove then
                self:setpos(self.x + dx, self.y + dy)
            end
        end
    end
end

function lvwm:keypressed(k)

end

function lvwm:keyreleased(k)
end

function lvwm:update(dt)
end

function lvwm:draw(font)
    local ft = (font) and font or lg.getFont()
    lg.push()
    lg.translate(self.x, self.y)
    local tcol = (self.active) and self.colactive or self.col
    lg.setColor(.25, .25, .25)
    lg.rectangle("fill", 3, 3, self.w, self.h + self.thgt)
    lg.setColor(tcol)
    lg.rectangle("fill", 0, 0, self.w, self.thgt)
    lg.setColor(1, 0, 0)
    lg.rectangle("fill", self.w - self.thgt, 0, self.thgt, self.thgt)
    lg.setColor(self.colbg)
    lg.rectangle("fill", 0, 0 + self.thgt, self.w, self.h)
    --TODO: Truncate text on overflow
    lg.setColor(ctr(tcol), ctr(tcol), ctr(tcol), (#tcol >= 4) and tcol[4] or 1)
    lg.print(self.title, ft, 4, 0 + ((self.thgt / 2) - ft:getHeight() / 2))
    lg.pop()
end

return lvwm
