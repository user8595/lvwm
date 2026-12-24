-- well
-- alpha for now

local lg, lk, lm = love.graphics, love.keyboard, love.mouse
local table = table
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
---@param x integer
---@param y integer
---@param w integer
---@param h integer
---@param mw integer
---@param mh integer
---@param title string
---@param thgt integer
---@param col table
---@param colactive table
---@param colbg table
---@param scene table -- should be a class object
---@param resize boolean
function lvwm:new(x, y, w, h, mw, mh, title, thgt, col, colactive, colbg, scene, resize)
    self.x = x or 0
    self.y = y or 0
    self.w = w or 0
    self.h = h or 0
    self.mw = (mw > 1) and mw or 1
    self.mh = (mh > 1) and mh or 1
    self.title = title
    self.thgt = thgt
    self.col = (col) and col or { 1, 1, 1, 1 }
    self.colactive = (colactive) and colactive or { 1, 1, 1, 1 }
    self.colbg = (colbg) and colbg or { 1, 1, 1, 1 }
    self.scene = scene
    self.resize = resize

    -- states
    self.active = false
    self.mini = false
    self.isclose = false
    self.ismove = false
    self.isresize = false
    self.resizemode = 1
end

function lvwm:getpos()
    return self.x, self.y
end

function lvwm:getsize()
    return self.w, self.h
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

-- *** [ loop functions ] *** --

function lvwm.mousepressed(tab, vars, x, y, b, presses)
    local prev_focused_window_idx = vars.curr_idx
    for i = #tab, 1, -1 do
        local wm = tab[i]
        if aabb(x, y, 1, 1, wm.x, wm.y, wm.w, wm.h + wm.thgt) then
            if prev_focused_window_idx > 1 and prev_focused_window_idx < #tab then
                local last_wm = tab[prev_focused_window_idx]
                if prev_focused_window_idx ~= 0 then
                    last_wm.active = false
                end
            end
            vars.curr_idx = i
        else
            wm.active = false
        end
    end

    -- window handling
    local wm = tab[vars.curr_idx]
    if arg[# arg] == "--lvwm-debug" then
        
    end
    print("prev idx: " .. prev_focused_window_idx .. ", curr. idx: " .. vars.curr_idx .. "tab. length: " .. #tab)
    if vars.curr_idx > 0 and vars.curr_idx <= #tab or prev_focused_window_idx > 0 and prev_focused_window_idx <= #tab then
        if next(tab) ~= nil then
            if b == 1 then
                if aabb(x, y, 1, 1, wm.x, wm.y, wm.w - wm.thgt, wm.thgt) then
                    wm.ismove = true
                end
                -- might improve later
                if wm.resize then
                    if aabb(x, y, 1, 1, wm.x, wm.y + wm.h + wm.thgt - 10, 10, 10) then
                        wm.isresize = true
                        wm.resizemode = 1
                    end
                    if aabb(x, y, 1, 1, wm.x + wm.w - 10, wm.y + wm.h + wm.thgt - 10, 10, 10) then
                        wm.isresize = true
                        wm.resizemode = 2
                    end
                end
                if aabb(x, y, 1, 1, wm.x, wm.y, wm.w, wm.h + wm.thgt) then
                    -- messy algorithm but good for now
                    if prev_focused_window_idx > 0 and #tab > 1 then
                        tab[vars.curr_idx], tab[1] = tab[1], tab[vars.curr_idx]
                    end
                    wm.active = true
                end
            end
            if wm.active then
                if wm.scene then
                    wm.scene:mousepressed(x - wm.x, y - wm.y, b, presses)
                end
            end
        end
    end
end

function lvwm.mousereleased(tab, vars, x, y, b, presses)
    for i = #tab, 1, -1 do
        local wm = tab[i]
        if b == 1 then
            if wm.active then
                if aabb(x, y, 1, 1, wm.x + (wm.w - wm.thgt), wm.y, wm.thgt, wm.thgt) then
                    wm.isclose = true
                end
            end
        end
        wm.ismove = false
        wm.isresize = false
        if wm:getclose() then
            table.remove(tab, i)
        end
    end
    if vars.curr_idx > 0 and vars.curr_idx <= #tab then
        local wm = tab[vars.curr_idx]
        if wm.active then
            if wm.scene then
                wm.scene:mousereleased(x - wm.x, y - wm.y, b, presses)
            end
        end
    end
end

function lvwm.mousemoved(tab, vars, x, y, dx, dy)
    for i = #tab, 1, -1 do
        local wm = tab[i]
        if wm.active then
            if lm.isDown(1) then
                if wm.ismove then
                    wm:setpos(wm.x + dx, wm.y + dy)
                end
                if wm.isresize and wm.resize then
                    if wm.resizemode == 1 then
                        if wm.w > wm.mw then
                            wm.x = wm.x + dx
                        end
                        wm:setsize((wm.w >= wm.mw) and wm.w - dx or wm.mw,
                            (wm.h >= wm.mh) and wm.h + dy or wm.mh)
                    elseif wm.resizemode == 2 then
                        wm:setsize((wm.w >= wm.mw) and wm.w + dx or wm.mw,
                            (wm.h >= wm.mh) and wm.h + dy or wm.mh)
                    elseif wm.resizemode == 3 then
                    elseif wm.resizemode == 4 then
                    end
                end
            end
        end
    end
    if vars.curr_idx > 0 and vars.curr_idx <= #tab then
        local wm = tab[vars.curr_idx]
        if wm.active then
            if wm.scene then
                wm.scene:mousemoved(x - wm.x, y - wm.y, dx, dy)
            end
        end
    end
end

function lvwm.keypressed(tab, vars, k)
    if vars.curr_idx > 0 and vars.curr_idx <= #tab then
        local wm = tab[vars.curr_idx]
        if wm.active then
            if wm.scene then
                wm.scene:keypressed(k)
            end
        end
    end
end

function lvwm.keyreleased(tab, vars, k)
    if vars.curr_idx > 0 and vars.curr_idx <= #tab then
        local wm = tab[vars.curr_idx]
        if wm.active then
            if wm.scene then
                wm.scene:keyreleased(k)
            end
        end
    end
end

function lvwm.update(tab, vars, dt)
    for i = #tab, 1, -1 do
        local mx, my = lm.getPosition()
        local wm = tab[i]
        if wm.resize then
            if aabb(mx, my, 1, 1, wm.x, wm.y + wm.h + wm.thgt - 10, 10, 10) then
                lm.setCursor(lm.getSystemCursor("sizenesw"))
                break
            elseif aabb(mx, my, 1, 1, wm.x + wm.w - 10, wm.y + wm.h + wm.thgt - 10, 10, 10) then
                lm.setCursor(lm.getSystemCursor("sizenwse"))
                break
            else
                lm.setCursor(lm.getSystemCursor("arrow"))
            end
        end
        if wm.scene then
            wm.scene:update(dt)
        end
    end
end

function lvwm.draw(tab, vars, font)
    local mx, my = lm.getPosition()
    ---@type love.Font
    local ft = (font) and font or lg.getFont()
    lg.setColor(1, 1, 1, 1)
    for i = #tab, 1, -1 do
        local wm = tab[i]
        local tcol = (wm.active) and wm.colactive or wm.col
        local tstr = (arg[#arg] == "--lvwm-debug") and "#" .. i .. wm.title or wm.title
        lg.push()
        lg.translate(wm.x, wm.y)
        lg.setColor(tcol)
        lg.setLineWidth(1)
        lg.setLineWidth(2.85)
        lg.rectangle("line", 0, 0, wm.w, wm.thgt + wm.h)
        lg.setLineWidth(1)
        lg.setColor(tcol)
        lg.rectangle("fill", 0, 0, wm.w, wm.thgt)
        lg.setColor(wm.colbg)
        lg.rectangle("fill", 0, 0 + wm.thgt, wm.w, wm.h)
        lg.push()
        lg.translate(0, wm.thgt)
        if wm.scene then
            lg.setColor(1, 1, 1, 1)
            lg.stencil(function()
                lg.rectangle("fill", 0, 0, wm.w, wm.h)
            end, "replace", 1)
            lg.setStencilTest("greater", 0)
            wm.scene:draw()
            lg.setStencilTest()
        end
        lg.pop()
        lg.setColor(ctr(tcol), ctr(tcol), ctr(tcol), (#tcol >= 4) and tcol[4] or 1)
        lg.stencil(function()
            lg.rectangle("fill", 0, 0, wm.w - wm.thgt, wm.thgt)
        end, "replace", 1)
        lg.setStencilTest("greater", 0)
        lg.print(tstr, ft, 4, 0 + ((wm.thgt / 2) - ft:getHeight() / 2))
        lg.setStencilTest()

        if ft:getWidth(tstr) >= wm.w - wm.thgt - 4 then
            local frac = (ctr(tcol) == 0) and 6 or 4
            lg.setColor(ctr(tcol), ctr(tcol), ctr(tcol), (#tcol >= 4) and tcol[4] / frac or 1 / frac)
            lg.rectangle("fill", (wm.w - wm.thgt - 4 > 0) and wm.w - wm.thgt - 4 or 0, -0,
                (wm.w - wm.thgt - 4 > 0) and 4 or wm.w, wm.thgt)
        end
        lg.setColor(
            (aabb(mx, my, 1, 1, wm.x + ((wm.w > wm.thgt) and wm.w - wm.thgt or 0), wm.y, (wm.w > wm.thgt) and wm.thgt or wm.w, wm.thgt) and (lm.isDown(1) and .65 or .75) or 1),
            0, 0)
        lg.rectangle("fill", (wm.w > wm.thgt) and wm.w - wm.thgt or 0, 0, (wm.w > wm.thgt) and wm.thgt or wm.w,
            wm.thgt)

        lg.pop()
    end
end

function lvwm:vars()
    return {
        curr_idx = 0,
    }
end

return lvwm
