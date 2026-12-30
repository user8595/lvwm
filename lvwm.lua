-- well
-- alpha for now
local lg, lk, lm = love.graphics, love.keyboard, love.mouse
local table = table
local lvwm = require "lua.classic.classic":extend()
local owd = 2.85

-- https://stackoverflow.com/a/1855903
local function ctr(col)
    local lum = (.299 * col[1] + .587 * col[2] + .114 * col[3]) / 1
    return (lum > .5) and 0 or 1
end

local function aabb(x1, y1, w1, h1, x2, y2, w2, h2)
    return x1 < x2 + w2 and x1 + w1 > x2 and y1 < y2 + h2 and y1 + h1 > y2
end

local function clamp(min, x, max)
    if x >= min then
        if x <= max then return x end
        return max
    end
    return min
end

---creates new window object
---@param x integer
---@param y integer
---@param w integer
---@param h integer
---@param mw integer
---@param mh integer
---@param title string
---@param font love.Font
---@param thgt integer
---@param col table
---@param colactive table
---@param colbg table
---@param colclose table | nil
---@param scene table -- should be a class object
---@param resize boolean
function lvwm:new(x, y, w, h, mw, mh, title, font, thgt, col, colactive, colbg, colclose, scene, resize)
    self.x = x or 0
    self.y = y or 0
    self.w = w or 0
    self.h = h or 0
    self.mw = (mw > 1) and mw or 1
    self.mh = (mh > 1) and mh or 1
    self.title = title
    self.font = font or lg.getFont()
    self.thgt = thgt
    self.col = (col) and col or { 1, 1, 1, 1 }
    self.colactive = (colactive) and colactive or { 1, 1, 1, 1 }
    self.colbg = (colbg) and colbg or { 1, 1, 1, 1 }
    self.colclose = (colclose) and colclose or { 1, 1, 1, 1 }
    self.scene = scene
    self.resize = resize

    -- states
    self.xinvoff = self.x
    self.yinvoff = self.y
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
    local prevzr = vars.curr_idx == 0
    local prev_focused_window_idx = (vars.curr_idx > 0) and vars.curr_idx or 1
    local hitbox = 10 + (owd * 1.25)
    for i = #tab, 1, -1 do
        local wm = tab[i]
        if aabb(x, y, 1, 1, wm.x - hitbox / 2, wm.y - hitbox / 2, wm.w + hitbox, wm.h + wm.thgt + hitbox) then
            if prev_focused_window_idx > 1 and prev_focused_window_idx < #tab then
                local last_wm = tab[prev_focused_window_idx]
                if prev_focused_window_idx ~= 0 then
                    last_wm.ismove = false
                    last_wm.isresize = false
                    last_wm.active = false
                end
            end
            vars.curr_idx = i
        else
            wm.ismove = false
            wm.isresize = false
            wm.active = false
        end
    end

    -- window handling
    local wm = tab[vars.curr_idx]
    if arg[#arg] == "--lvwm-debug" then
        local zrstr = (prevzr) and "[0] " or ""
        print(zrstr ..
            "prev idx: " .. prev_focused_window_idx .. ", curr. idx: " .. vars.curr_idx .. ", tab. length: " .. #tab)
    end
    if vars.curr_idx > 0 and vars.curr_idx <= #tab and prev_focused_window_idx > 0 and prev_focused_window_idx <= #tab then
        if next(tab) ~= nil then
            if b == 1 then
                if aabb(x, y, 1, 1, wm.x, wm.y, wm.w - wm.thgt, wm.thgt) then
                    wm.ismove = true
                end
                -- might improve later
                if wm.resize and not aabb(x, y, 1, 1, wm.x + ((wm.w > wm.thgt) and wm.w - wm.thgt or 0), wm.y,
                        (wm.w > wm.thgt) and wm.thgt or wm.w, wm.thgt) and not aabb(x, y, 1, 1, wm.x, wm.y + wm.thgt, wm.w, wm.h) then
                    if aabb(x, y, 1, 1, wm.x - (10 + owd) / 2, wm.y + wm.h + wm.thgt - ((10 - owd) / 2), 10, 10) then
                        wm.isresize = true
                        wm.resizemode = 1
                    elseif aabb(x, y, 1, 1, wm.x + wm.w - (10 - owd) / 2, wm.y + wm.h + wm.thgt - ((10 - owd) / 2), 10, 10) then
                        wm.isresize = true
                        wm.resizemode = 2
                    elseif aabb(x, y, 1, 1, wm.x - (10 + owd) / 2, wm.y - (10 + owd) / 2, 10, 10) then
                        wm.isresize = true
                        wm.resizemode = 3
                    elseif aabb(x, y, 1, 1, wm.x + wm.w - ((10 + owd) / 2), wm.y - (10 + owd) / 2, 10, 10) then
                        wm.isresize = true
                        wm.resizemode = 4
                    end
                end
                if aabb(x, y, 1, 1, wm.x - hitbox / 2, wm.y - hitbox / 2, wm.w + hitbox, wm.h + wm.thgt + hitbox) then
                    if prev_focused_window_idx > 0 and #tab > 1 then
                        -- tab[vars.curr_idx], tab[1] = tab[1], tab[vars.curr_idx]
                        local temp = table.remove(tab, vars.curr_idx)
                        table.insert(tab, 1, temp)
                        vars.curr_idx = 1
                    end
                    wm.active = true
                end
            end
            if wm.active then
                if wm.scene.mousepressed then
                    wm.scene:mousepressed(x - wm.x, y - (wm.y + wm.thgt), b, presses)
                end
            end
        end
    end
end

function lvwm.mousereleased(tab, vars, x, y, b, presses)
    for i = #tab, 1, -1 do
        local wm = tab[i]
    end

    if vars.curr_idx > 0 and vars.curr_idx <= #tab then
        local wm = tab[vars.curr_idx]
        if b == 1 then
            if wm.active then
                if not wm.ismove and not wm.isresize then
                    if aabb(x, y, 1, 1, wm.x + (wm.w - wm.thgt), wm.y, wm.thgt, wm.thgt) then
                        wm.isclose = true
                    end
                end
            end
        end
        wm.ismove = false
        wm.isresize = false
        if wm:getclose() then
            table.remove(tab, vars.curr_idx)
        end
        if wm.active then
            if wm.scene.mousereleased then
                wm.scene:mousereleased(x - wm.x, y - (wm.y + wm.thgt), b, presses)
            end
        end
    end
end

function lvwm.mousemoved(tab, vars, x, y, dx, dy)
    for i = #tab, 1, -1 do
        local wm = tab[i]
    end
    if vars.curr_idx > 0 and vars.curr_idx <= #tab then
        local wm = tab[vars.curr_idx]
        if wm.active then
            if lm.isDown(1) then
                if wm.ismove then
                    if not wm.isresize then
                        wm:setpos(wm.x + dx, wm.y + dy)
                        wm.xinvoff = wm.xinvoff + dx
                        wm.yinvoff = wm.yinvoff + dy
                    end
                end
                if wm.isresize and wm.resize then
                    local wm_w, wm_h
                    if wm.scene.getwmsize then
                        wm_w, wm_h = wm.scene:getwmsize()
                    else
                        wm_w, wm_h = 1, 1
                    end
                    if wm.resizemode == 1 then
                        wm:setsize(clamp(wm.mw, wm.w - dx, math.huge), clamp(wm.mh, wm.h + dy, math.huge))
                        if wm.scene.onwmresize then
                            wm.scene:onwmresize(clamp(wm.mw, wm_w - dx, math.huge), clamp(wm.mh, wm_h + dy, math.huge))
                        end
                        if wm.x + dx <= wm.xinvoff then
                            wm.x = clamp(-math.huge, wm.x + dx, wm.xinvoff)
                        end

                        if wm.w <= wm.mw then
                            wm.x = wm.xinvoff
                        end

                        if wm.yinvoff + dy >= wm.y then
                            wm.yinvoff = wm.yinvoff + dy
                        else
                            wm.yinvoff = wm.y
                        end

                        if wm.h <= wm.mh then
                            wm.y = wm.yinvoff
                        end
                    elseif wm.resizemode == 2 then
                        wm:setsize(clamp(wm.mw, wm.w + dx, math.huge), clamp(wm.mh, wm.h + dy, math.huge))
                        if wm.scene.onwmresize then
                            wm.scene:onwmresize(clamp(wm.mw, wm_w + dx, math.huge), clamp(wm.mh, wm_h + dy, math.huge))
                        end
                        if wm.xinvoff + dx >= wm.x then
                            wm.xinvoff = wm.xinvoff + dx
                        else
                            wm.xinvoff = wm.x
                        end
                        if wm.yinvoff + dy >= wm.y then
                            wm.yinvoff = wm.yinvoff + dy
                        else
                            wm.yinvoff = wm.y
                        end
                    elseif wm.resizemode == 3 then
                        wm:setsize(clamp(wm.mw, wm.w - dx, math.huge), clamp(wm.mh, wm.h - dy, math.huge))
                        if wm.scene.onwmresize then
                            wm.scene:onwmresize(clamp(wm.mw, wm_w - dx, math.huge), clamp(wm.mh, wm_h - dy, math.huge))
                        end
                        if wm.x + dx <= wm.xinvoff then
                            wm.x = clamp(-math.huge, wm.x + dx, wm.xinvoff)
                        end
                        if wm.w <= wm.mw then
                            wm.x = wm.xinvoff
                        end

                        if wm.y + dy <= wm.yinvoff then
                            wm.y = clamp(-math.huge, wm.y + dy, wm.yinvoff)
                        end
                        if wm.h <= wm.mh then
                            wm.y = wm.yinvoff
                        end
                    elseif wm.resizemode == 4 then
                        wm:setsize(clamp(wm.mw, wm.w + dx, math.huge), clamp(wm.mh, wm.h - dy, math.huge))
                        if wm.scene.onwmresize then
                            wm.scene:onwmresize(clamp(wm.mw, wm_w + dx, math.huge), clamp(wm.mh, wm_h - dy, math.huge))
                        end

                        if wm.xinvoff + dx >= wm.x then
                            wm.xinvoff = wm.xinvoff + dx
                        else
                            wm.xinvoff = wm.x
                        end

                        if wm.y + dy <= wm.yinvoff then
                            wm.y = clamp(-math.huge, wm.y + dy, wm.yinvoff)
                        end

                        if wm.h <= wm.mh then
                            wm.y = wm.yinvoff
                        end
                    end
                end
            end

            if wm.scene.mousemoved then
                wm.scene:mousemoved(x - wm.x, y - (wm.y + wm.thgt), dx, dy)
            end
        end
    end
end

function lvwm.keypressed(tab, vars, k)
    if vars.curr_idx > 0 and vars.curr_idx <= #tab then
        local wm = tab[vars.curr_idx]
        if wm.active then
            if wm.scene.keypressed then
                wm.scene:keypressed(k)
            end
        end
    end
end

function lvwm.keyreleased(tab, vars, k)
    if vars.curr_idx > 0 and vars.curr_idx <= #tab then
        local wm = tab[vars.curr_idx]
        if wm.active then
            if wm.scene.keyreleased then
                wm.scene:keyreleased(k)
            end
        end
    end
end

function lvwm.textinput(tab, vars, t)
    if vars.curr_idx > 0 and vars.curr_idx <= #tab then
        local wm = tab[vars.curr_idx]
        if wm.active then
            if wm.scene.textinput then
                wm.scene:textinput(t)
            end
        end
    end
end

function lvwm.update(tab, vars, dt)
    for i = #tab, 1, -1 do
        local mx, my = lm.getPosition()
        local wm = tab[i]
        if wm.resize and not aabb(mx, my, 1, 1, wm.x + ((wm.w > wm.thgt) and wm.w - wm.thgt or 0), wm.y,
                (wm.w > wm.thgt) and wm.thgt or wm.w, wm.thgt) and not aabb(mx, my, 1, 1, wm.x, wm.y + wm.thgt, wm.w, wm.h) then
            -- 1 & 4
            if aabb(mx, my, 1, 1, wm.x - (10 + owd) / 2, wm.y + wm.h + wm.thgt - ((10 - owd) / 2), 10, 10) or aabb(mx, my, 1, 1, wm.x + wm.w - ((10 + owd) / 2), wm.y - (10 + owd) / 2, 10, 10) then
                lm.setCursor(lm.getSystemCursor("sizenesw"))
                break
                -- 2 & 3
            elseif aabb(mx, my, 1, 1, wm.x + wm.w - (10 - owd) / 2, wm.y + wm.h + wm.thgt - ((10 - owd) / 2), 10, 10) or aabb(mx, my, 1, 1, wm.x - (10 + owd) / 2, wm.y - (10 + owd) / 2, 10, 10) then
                lm.setCursor(lm.getSystemCursor("sizenwse"))
                break
            else
                lm.setCursor(lm.getSystemCursor("arrow"))
            end
        end
        if wm.scene.update then
            wm.scene:update(dt)
        end
    end
    if vars.curr_idx > 0 and vars.curr_idx <= #tab then
        local wm = tab[vars.curr_idx]
        if wm.active then
            if wm.scene.fgupdate then
                wm.scene:fgupdate(dt, wm.x, wm.y + wm.thgt)
            end
        end
    end
end

function lvwm.draw(tab, vars)
    local mx, my = lm.getPosition()
    ---@type love.Font
    lg.setColor(1, 1, 1, 1)
    for i = #tab, 1, -1 do
        local wm = tab[i]
        local ft = wm.font
        local tcol = (wm.active) and wm.colactive or wm.col
        local tstr = (arg[#arg] == "--lvwm-debug") and
            wm.resizemode ..
            ", " .. wm.x .. ", " .. wm.xinvoff .. ", " .. wm.y .. ", " .. wm.yinvoff .. "#" .. i .. wm.title or
            wm.title
        lg.push()
        lg.translate(wm.x, wm.y)
        lg.setColor(tcol)
        lg.setLineWidth(1)
        lg.setLineWidth(owd)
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
            lg.setScissor(wm.x, wm.y + wm.thgt, (wm.w > 0) and wm.w or 0, (wm.h > 0) and wm.h or 0)
            wm.scene:draw()
            lg.setScissor()
        end
        lg.pop()
        lg.setColor(ctr(tcol), ctr(tcol), ctr(tcol), (#tcol >= 4) and tcol[4] or 1)
        lg.setScissor(wm.x, wm.y, (wm.w - wm.thgt > 0) and wm.w - wm.thgt or 0, (wm.thgt > 0) and wm.thgt or 0)
        lg.print(tstr, ft, 4, 0 + ((wm.thgt / 2) - ft:getHeight() / 2))
        lg.setScissor()

        if ft:getWidth(tstr) >= wm.w - wm.thgt - 4 then
            local frac = (ctr(tcol) == 0) and 6 or 4
            lg.setColor(ctr(tcol), ctr(tcol), ctr(tcol), (#tcol >= 4) and tcol[4] / frac or 1 / frac)
            lg.rectangle("fill", (wm.w - wm.thgt - 4 > 0) and wm.w - wm.thgt - 4 or 0, -0,
                (wm.w - wm.thgt - 4 > 0) and 4 or wm.w, wm.thgt)
        end
        local tc = aabb(mx, my, 1, 1, wm.x + ((wm.w > wm.thgt) and wm.w - wm.thgt or 0), wm.y,
                (wm.w > wm.thgt) and wm.thgt or wm.w, wm.thgt) and not wm.ismove and not wm.isresize and
            (lm.isDown(1) and 1.25 or 1.15) or 1
        lg.setColor(wm.colclose[1] / tc, wm.colclose[2] / tc, wm.colclose[3] / tc, wm.colclose[4])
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
