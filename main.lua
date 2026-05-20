local penisfactory = true

local gameplay = require("gameplay")
local Loader = require("loader")
local vMath = require("vecMath")
local vec3 = require("vec3")
local MovmentSystem = require("movie")
local fem = require("fem")
local mm = require("mm")
local Cannon = require("cannon")
local particle = require("particles")

local geometryBuffer = love.graphics.newCanvas(love.graphics.getWidth(), love.graphics.getHeight(), { format = "rgba16f" })
local waterBuffer = love.graphics.newCanvas(love.graphics.getWidth(), love.graphics.getHeight(), { format = "rgba16f" })
local depthBuffer = love.graphics.newCanvas(love.graphics.getWidth(), love.graphics.getHeight(), { format = "r32f" })
local normalBuffer = love.graphics.newCanvas(love.graphics.getWidth(), love.graphics.getHeight(), { format = "rgba16f" })
depthBuffer:setFilter("nearest", "nearest")
local drawBuffer = love.graphics.newCanvas(love.graphics.getWidth(), love.graphics.getHeight(), { format = "rgba16f" })

local fov = 60
local near = 0.5
local far = 100

local canvas0 = love.graphics.newCanvas(1, 1)

camera = {
    position = vec3.new(0, 0, 3),
    rotation = vec3.new(0, 0, 0),
    matrix = { 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 },
    invMatrix = {}
}


local v, t = Loader.loadOBJ("models/boate.obj")
local shitBoatPeiceOfShitBoat = {
    vertices = v,
    triangles = t,
    position = vec3.new(0, 0, 0),
    rotation = vec3.new(0, 0, 0),
    scale = vec3.new(2, 2, 2),
    mesh = {},
    matrix = {},
    texture = love.graphics.newImage("textures/paper.png"),
    emissiveColor = { 0, 0, 0 },
    rtEnabled = true
}

v, t = Loader.loadOBJ("models/plane.obj")
local water = {
    vertices = v,
    triangles = t,
    position = vec3.new(0, 0, 0),
    rotation = vec3.new(0, 0, 0),
    scale = vec3.new(1000, 1, 1000),
    mesh = {},
    matrix = {},
    texture = nil,
    emissiveColor = { 0, 0, 0 },
    rtEnabled = false
}
water.mesh = Loader.genMesh(water)

local models = { shitBoatPeiceOfShitBoat }
for i, m in ipairs(models) do
    models[i].mesh = Loader.genMesh(m)
end

function mm.addmodel(model, isFemboy)
    table.insert(models, model)
    if isFemboy then
        model.modelI = #models
    end
end

local waterTrail = {}
for i = 1, 16 do
	table.insert(waterTrail, {0,0})
end

local mainShader = love.graphics.newShader("shaders/mainShader.fs", "shaders/mainShader.vs")
local depthShader = love.graphics.newShader("shaders/depth.fs", "shaders/depth.vs")
local normalShader = love.graphics.newShader("shaders/normal.fs", "shaders/mainShader.vs")
local waterShader = love.graphics.newShader("shaders/water.fs", "shaders/water.vs")
local skyShader = love.graphics.newShader("shaders/sky.fs")
local skyTex = love.graphics.newImage("textures/sky.hdr")
local toneMapShader = love.graphics.newShader("shaders/pp.fs")
local projMat = vMath.setProjectionMatrix(fov, near, far)
local invProjMat = vMath.setInverseProjectionMatrix(fov, near, far)
local ballShader = love.graphics.newShader("shaders/balls.fs", "shaders/mainShader.vs") -- buller
local particleShader = love.graphics.newShader("shaders/particle.fs", "shaders/mainShader.vs")
local particleDepthShader = love.graphics.newShader("shaders/particleDepth.fs", "shaders/depth.vs")

local normalMapShader = love.graphics.newShader("shaders/normalMap.fs")
local noiseTexture = love.graphics.newImage("textures/noiseTexture.png")
local noiseNormal = love.graphics.newCanvas(noiseTexture:getWidth(), noiseTexture:getHeight(), { format = "rgba16f" })
noiseNormal:setWrap("repeat", "repeat")
noiseTexture:setWrap("repeat", "repeat")

function love.load()
    love.window.setMode(love.graphics.getWidth(), love.graphics.getHeight(), { resizable = true })
    MovmentSystem.init()
    fem.load()
    gameplay.load()
    Cannon.load()
end

function love.resize()
    geometryBuffer = love.graphics.newCanvas(love.graphics.getWidth(), love.graphics.getHeight(), { format = "rgba16f" })
    waterBuffer = love.graphics.newCanvas(love.graphics.getWidth(), love.graphics.getHeight(), { format = "rgba16f" })
    depthBuffer = love.graphics.newCanvas(love.graphics.getWidth(), love.graphics.getHeight(), {format = "r32f"})
    drawBuffer = love.graphics.newCanvas(love.graphics.getWidth(), love.graphics.getHeight(), { format = "rgba16f" })
    normalBuffer = love.graphics.newCanvas(love.graphics.getWidth(), love.graphics.getHeight(), { format = "rgba16f" })
    projMat = vMath.setProjectionMatrix(fov, near, far)
    invProjMat = vMath.setInverseProjectionMatrix(fov, near, far)
end

local trailTime = 0
local trailRate = 0.1

function love.update(dt)
    Cannon.update(dt, shitBoatPeiceOfShitBoat.position, camera.position, camera.rotation, camera.matrix, projMat,
        particle)
    gameplay.update(dt,shitBoatPeiceOfShitBoat.position)
    local movmentUpdate = MovmentSystem.update(dt)
    shitBoatPeiceOfShitBoat.position = movmentUpdate.boat.position
    shitBoatPeiceOfShitBoat.rotation = movmentUpdate.boat.rotation
    fem.update(dt, shitBoatPeiceOfShitBoat.position)
    fem.updateDeleteFems(models)
    camera.position = movmentUpdate.camera.position
    camera.rotation = movmentUpdate.camera.rotation

    camera.matrix = vMath.viewMatrix(camera.position, camera.rotation)
    camera.invMatrix = vMath.invViewMatrix(camera.position, camera.rotation)

    -- generate the transform matrix for each model
    for i, model in ipairs(models) do
        model.matrix = vMath.transformMatrix(model)
    end

    water.position = vec3.new(camera.position.x, 0, camera.position.z)
    water.matrix = vMath.transformMatrix(water)

    trailTime = trailTime + dt
    if trailTime > trailRate then
        trailTime = 0
        table.remove(waterTrail, 1)
        table.insert(waterTrail, { shitBoatPeiceOfShitBoat.position.x, shitBoatPeiceOfShitBoat.position.z })
    else
        waterTrail[#waterTrail] = { shitBoatPeiceOfShitBoat.position.x, shitBoatPeiceOfShitBoat.position.z }
    end

    -- particle.new(vec3.new(0, 0, 0), vec3.new(0, 10, 0))

    particle.update(dt)
end

local f = 1

function love.draw()
    local w, h = love.graphics.getWidth(), love.graphics.getHeight()

    if f == 1 then
        love.graphics.setCanvas(noiseNormal)
        love.graphics.setShader(normalMapShader)
        normalMapShader:send("res", { noiseTexture:getWidth(), noiseTexture:getHeight() })
        love.graphics.draw(noiseTexture)
    end


    -- draw boat with path tracing
    love.graphics.setCanvas({ geometryBuffer, depthstencil = true })
    love.graphics.clear(0,0,0,0, true)
    love.graphics.setShader(mainShader)
    love.graphics.setMeshCullMode("none")
    love.graphics.setDepthMode("less", true)

    mainShader:send("skyTex", skyTex)

    mainShader:send("proj", projMat)
    mainShader:send("view", camera.matrix)
    for i, model in ipairs(models) do
        mainShader:send("model", model.matrix)

        if (model.rtEnabled) then
            local verts = {}
            for a, v in ipairs(model.vertices) do
                table.insert(verts, { v[1], v[2], v[3] })
            end
            mainShader:send("verts", unpack(verts))

            local tris = {}
            for a = 1, #model.triangles, 3 do
                table.insert(tris, { model.triangles[a], model.triangles[a + 1], model.triangles[a + 2] })
            end

            mainShader:send("tris", unpack(tris))

            mainShader:send("numTris", #tris)
        else
            mainShader:send("numTris", 0)
        end

        mainShader:send("colorTex", model.texture)
        mainShader:send("emissiveColor", model.emissiveColor)

        love.graphics.draw(model.mesh)
    end

    --draw balls
    love.graphics.setShader(ballShader)
    ballShader:send("proj", projMat)
    ballShader:send("view", camera.matrix)
    for i, model in ipairs(Cannon.state.balls) do
        ballShader:send("model", model.model.matrix)
        love.graphics.draw(model.model.mesh)
    end
    -- draw particles
    love.graphics.setShader(particleShader)
    particleShader:send("proj", projMat)
    particleShader:send("view", camera.matrix)
    for i, model in ipairs(particle.particles) do
        particleShader:send("model", model.matrix)
        love.graphics.draw(canvas0)
    end

    -- draw boat depth map
    love.graphics.setCanvas({ depthBuffer, depthstencil = true })
    love.graphics.clear(1000, 1,1,1)
    love.graphics.setShader(depthShader)
    love.graphics.setMeshCullMode("none")
    love.graphics.setDepthMode("less", true)

    depthShader:send("proj", projMat)
    depthShader:send("view", camera.matrix)
    for i, model in ipairs(models) do
        depthShader:send("model", model.matrix)
        love.graphics.draw(model.mesh)
    end
    --balls with depth map
    love.graphics.setShader(depthShader)
    depthShader:send("proj", projMat)
    depthShader:send("view", camera.matrix)
    for i, model in ipairs(Cannon.state.balls) do
        depthShader:send("model", model.model.matrix)
        love.graphics.draw(model.model.mesh)
    end
    --particles with depth map
    love.graphics.setShader(particleDepthShader)
    particleDepthShader:send("proj", projMat)
    particleDepthShader:send("view", camera.matrix)
    for i, model in ipairs(particle.particles) do
        particleDepthShader:send("model", model.matrix)
        love.graphics.draw(canvas0)
    end

    -- draw boat normal map
    love.graphics.setCanvas({ normalBuffer, depthstencil = true })
    love.graphics.clear(0,0,0,1)
    love.graphics.setShader(normalShader)
    love.graphics.setMeshCullMode("none")
    love.graphics.setDepthMode("less", true)

    normalShader:send("proj", projMat)
    normalShader:send("view", camera.matrix)
    for i, model in ipairs(models) do
        normalShader:send("model", model.matrix)
        love.graphics.draw(model.mesh)
    end
    -- BALLS ARE NORMAL TO TOUCH WITH GLOVES ONLY
    love.graphics.setShader(normalShader)
    normalShader:send("proj", projMat)
    normalShader:send("view", camera.matrix)
    for i, model in ipairs(Cannon.state.balls) do
        normalShader:send("model", model.model.matrix)
        love.graphics.draw(model.model.mesh)
    end

    -- draw water
    love.graphics.setCanvas(waterBuffer)
    love.graphics.clear(0,0,0,0)
    love.graphics.setShader(waterShader)
    waterShader:send("proj", projMat)
    waterShader:send("view", camera.matrix)
    waterShader:send("camPos", {camera.position.x, camera.position.y, camera.position.z})
    waterShader:send("skyTex", skyTex)
    waterShader:send("model", water.matrix)
    waterShader:send("normalMap", noiseNormal)
    waterShader:send("noise", noiseTexture)
    waterShader:send("depthBuffer", depthBuffer)
    waterShader:send("screenSize", { w, h })
    waterShader:send("colorBuffer", geometryBuffer)
    waterShader:send("normalBuffer", normalBuffer)
    waterShader:send("trail", unpack(waterTrail))
    love.graphics.draw(water.mesh)

    love.graphics.setCanvas(drawBuffer)
    love.graphics.clear(0, 0, 0, 0)

    -- draw sky
    love.graphics.setDepthMode()
    love.graphics.setShader(skyShader)
    skyShader:send("skyTex", skyTex)
    skyShader:send("invProjection", invProjMat)
    skyShader:send("invView", camera.invMatrix)
    skyShader:send("camPos", camera.position:flat())
    love.graphics.draw(canvas0, 0, 0, 0, w, h)

    love.graphics.setCanvas()

    -- post process
    love.graphics.setShader(toneMapShader)
    toneMapShader:send("exposure", 0.7)
    love.graphics.clear(0,0,0,1)
    love.graphics.setDepthMode()
    love.graphics.draw(drawBuffer, 0, h, 0, 1, -1)

    love.graphics.draw(geometryBuffer, 0, h, 0, 1, -1)
    love.graphics.draw(waterBuffer, 0, h, 0, 1, -1)

    f = f + 1
    love.graphics.setShader()
    love.graphics.print(love.timer.getFPS())
    gameplay.draw()
    Cannon.draw()
end
