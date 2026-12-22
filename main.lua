local tests = require "lua.tests":extend()
local lvwm = require "lvwm":extend()
local window = {}
--TODO: Bundle loops to lib (?)
function love.load()
    for i = 1, 5, 1 do
        table.insert(window,
            lvwm(i, (65 * (i - 1)) + 20, 50, 200, 200, "window #" .. i, 20, { .5, .5, .5 }, { .8, .8, .8 },
                { .3, .3, .3 }, tests()))
    end
end

function love.mousepressed(x, y, b)
    for i = #window, 1, -1 do
        window[i]:mousepressed(x, y, b)
    end
end

function love.mousereleased(x, y, b)
    for i = #window, 1, -1 do
        window[i]:mousereleased(x, y, b)
        if window[i]:getclose() then
            table.remove(window, i)
        end
    end
end

function love.mousemoved(x, y, dx, dy)
    for i = #window, 1, -1 do
        window[i]:mousemoved(x, y, dx, dy)
    end
end

function love.keypressed(k)
    if k == "escape" then
        love.event.quit(0)
    end
    if k == "f11" then
        love.window.setFullscreen(not love.window.getFullscreen() and true or false)
    end
    for i = #window, 1, -1 do
        window[i]:keypressed(k)
    end
end

function love.keyreleased(k)
    for i = #window, 1, -1 do
        window[i]:keyreleased(k)
    end
end

function love.update(dt)
    for i = #window, 1, -1 do
        window[i]:update(dt)
    end
end

function love.draw()
    for i = #window, 1, -1 do
        window[i]:draw()
    end
    love.graphics.setColor(1, 1, 1, 1)
    love.graphics.print(string.format("%g FPS\n%g windows", love.timer.getFPS(), #window), 10, 10)
end
