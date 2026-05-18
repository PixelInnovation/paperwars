local penisfactory = true

local Loader = require("loader")
local vMath = require("vecMath")
local vec3 = require("vec3")

local testypos = vec3.new(0, 0, 0)

local v, t = Loader.loadOBJ("boate.obj")
local shitBoatPeiceOfShitBoat = {
    vertices = v,
    triangles = t,
    positon = vec3.new(0, 0, 0),
    rotation = vec3.new(0, 0, 0),
    scale = vec3.new(0, 0, 0),
    matrix = {}
}

local models = { shitBoatPeiceOfShitBoat }
local meshes = Loader.genMeshes(models)

local mainShader = love.graphics.newShader("shaders/mainShader.fs", "shaders/mainShader.vs")
local projMat =

function love.load()

end

function love.update(dt)

end

function love.draw()

end
