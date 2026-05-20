local gp = {}
health = 100

local mm = require('mm')
local Loader = require("loader")
local vec3   = require("vec3")

local v, t = Loader.loadOBJ("models/arrow.obj")
local arrow = {
    vertices = v,
    triangles = t,
    position = vec3.new(25,2,0),
    rotation = vec3.new(0, 0, 0),
    scale = vec3.new(1,1,1),
    mesh = {},
    matrix = {},
    emissiveColor = { 2, 0, 0 },
    texture = love.graphics.newImage("textures/red.png"),
    rtEnabled = false
}
arrow.mesh = Loader.genMesh(arrow)

local gunSight = false
local sightImage = love.graphics.newImage("textures/sight.png")

function gp.load()
    mm.loadModel(arrow, false)
end

function gp.update(dt, boatpos)
    -- local distance = math.sqrt((boatpos.x - arrow.position.x) ^ 2 + (boatpos.y - arrow.position.y) ^ 2 +
    -- (boatpos.z - arrow.position.z) ^ 2)
    local distance = (boatpos - arrow.position):length()

    if distance < 6 then
        arrow.position = vec3.new(math.random(-100, 100), 4, math.random(-100, 100))
    end
end

function love.keypressed(key, scancode, isrepeat)
   if key == "lshift" then
       gunSight = not gunSight
   end
end

local largeFont = love.graphics.newFont(60)
love.graphics.setFont(largeFont)

local smallFont = love.graphics.newFont(20)
love.graphics.setFont(largeFont)
function gp.draw()

    local s = love.graphics.getHeight() / sightImage:getHeight()
    if gunSight then
        love.graphics.draw(sightImage, -sightImage:getWidth() * s * 0.5 + love.graphics.getWidth() * 0.5,
            -sightImage:getHeight() * s * 0.5 + love.graphics.getHeight() * 0.5, 0,
        s
        )
    end

    love.graphics.setColor(1, 1, 0)
    local winWidth = love.graphics.getWidth()
    local winHeight = love.graphics.getHeight()

    -- local myText = "Points: "..tostring(points)

    -- local textWidth = largeFont:getWidth(myText)
    local xPos = 0
    local yPos = (40) - (largeFont:getHeight() / 2)
    -- love.graphics.printf(myText, xPos, yPos, winWidth, "center")
    love.graphics.setColor(1, 1, 1)
end
return gp
