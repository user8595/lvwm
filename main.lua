local pairs = pairs
local tests = require "lua.tests"
local lvwm = require "lvwm"

local tclear = require("table.clear")
local whdlr = lvwm:vars()
local window = {}

-- that works
local function concatpairs(tab, sep)
    local t = {}
    for k, v in pairs(tab) do
        t[#t + 1] = k .. " = " .. v
    end
    return table.concat(t, sep)
end

function love.load()
    for i = 1, 8, 1 do
        table.insert(window,
            lvwm((160 * (i - 1)) + 50, 50, 140, 120, 140, 120, "window #" .. i, nil, 20, { .5, .5, .5 }, { .8, .8, .8 },
                { .3, .3, .3 }, { 1, .5, .5 }, tests(140, 120), (i % 2 ~= 0) and true or false))
    end
end

function love.mousepressed(x, y, b, presses)
    lvwm.mousepressed(window, whdlr, x, y, b, presses)
end

function love.mousereleased(x, y, b, presses)
    lvwm.mousereleased(window, whdlr, x, y, b, presses)
end

function love.mousemoved(x, y, dx, dy)
    lvwm.mousemoved(window, whdlr, x, y, dx, dy)
end

function love.keypressed(k)
    lvwm.keypressed(window, whdlr, k)
    if k == "escape" then
        love.event.quit(0)
    end
    if k == "f11" then
        love.window.setFullscreen(not love.window.getFullscreen() and true or false)
    end
    if k == "z" then
        table.insert(window,
            lvwm((160 * (#window % 8)) + 50, 50 + (160 * (math.ceil((#window + 1) / 8) - 1)), 140, 120, 140,
                120,
                "window #" .. #window + 1, nil, 20, { .5, .5, .5 }, { .8, .8, .8 },
                { .3, .3, .3 }, { 1, .5, .5 }, tests(140, 120), false))
    end
    if k == "x" then
        table.insert(window,
            lvwm((160 * (#window % 8)) + 50, 50 + (160 * (math.ceil((#window + 1) / 8) - 1)), 140, 120, 140,
                120,
                "window #" .. #window + 1, nil, 20, { .5, .5, .5 }, { .8, .8, .8 },
                { .3, .3, .3 }, { 1, .5, .5 }, tests(140, 120), true))
    end
    if k == "c" then
        tclear(window)
    end
end

function love.keyreleased(k)
    lvwm.keyreleased(window, whdlr, k)
end

function love.textinput(t)
    lvwm.textinput(window, whdlr, t)
end

function love.update(dt)
    lvwm.update(window, whdlr, dt)
end

function love.draw()
    lvwm.draw(window, whdlr)
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print(string.format("%g FPS\n%g windows", love.timer.getFPS(), #window), 10, 10)
    love.graphics.printf(concatpairs(whdlr, "\n"), 0, 10, love.graphics.getWidth() - 10, "right")
end
