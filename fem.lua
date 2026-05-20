local fem    = {}

local mm = require('mm')
local Loader = require("loader")
local vec3   = require("vec3")
local vMath  = require("vecMath")

local v, t = Loader.loadOBJ("models/boate.obj")
local fems = {}

local function forwardVector(yaw)
    local r = yaw
    return vec3.new(math.sin(r), 0, math.cos(r))
end

local boaty = vec3.new(0,0,0)

local spawnDist = 50

local spawnTime = 1
local dieTime = 1
local maxLife = 20

local maxSpeed = 4
local targetDist = 10
local turnSpeed = 1

local function spawnfem()
    local f = math.random() * 2 * math.pi
    local femy = {
        vertices = v,
        triangles = t,
        position = vec3.new(camera.position.x + math.sin(f) * spawnDist, 0, camera.position.z + math.cos(f) * spawnDist),
        rotation = vec3.new(0, 0, 0),
        scale = vec3.new(2, 2, 2),
        mesh = {},
        matrix = {},
        emissiveColor = { 0, 0, 0 },
        texture = love.graphics.newImage("textures/paper.png"),
        rtEnabled = true,
        lifeTime = 0,
        modelI = 0,
        health = 100,
        yaw = 0
    }
    femy.mesh = Loader.genMesh(femy)

    table.insert(fems, femy)
    mm.addmodel(femy, true)
end

function fem.load()
    for i = 0, 5 do
        spawnfem()
    end
end

local function clamp(x, min, max)
    if x > max then
        return max
    end
    if x < min then
        return min
    end
    return x
end

local minDist = 2

local superCoolTimer = 0
function fem.update(dt, boatpos)
    for x, i in pairs(fems) do
        -- i.lifeTime = i.lifeTime + dt
        i.lifeTime = spawnTime + 1

        -- local angle = math.atan2(boatpos.x - i.position.x, boatpos.z - i.position.z)
        -- local distance = math.sqrt((boaty.x - i.position.x) ^ 2 + (boaty.y - i.position.y) ^ 2 +
        --     (boaty.z - i.position.z) ^
        --     2)

        -- i.rotation = vec3.new(0, angle, 0)

        -- i.position = i.position + (forwardVector(math.deg(angle)) * 4.8) * dt
        -- i.position = i.position + 0.8 * dt * vMath.normalize(boatpos - i.position)


        local targetPos = vMath.normalize(i.position + forwardVector(i.yaw) * maxSpeed * 0 - boatpos) * targetDist + boatpos
        local targetMoveDir = math.atan2(targetPos.x - i.position.x, targetPos.z - i.position.z)
        local rawDiff = targetMoveDir - i.yaw
        local wrappedDiff = (rawDiff + math.pi) % (2 * math.pi) - math.pi
        local dirChange = clamp(wrappedDiff, -turnSpeed, turnSpeed) * dt

        i.yaw = i.yaw + dirChange

        i.position = i.position + forwardVector(i.yaw) * dt * maxSpeed
        i.rotation = vec3.new(0, i.yaw, 0)

        for _, z in pairs(fems) do
            if z ~= i then
                local they = z.position
                local me = i.position

                local diff = they - me;
                local dist = diff:length()

                if dist < minDist then
                    local dir = vMath.normalize(diff)
                    i.position = i.position - dir * (minDist - dist) * 0.5
                    z.position = z.position + dir * (minDist - dist) * 0.5
                end
            end
        end

        -- i.position.y = 0
        -- if i.lifeTime < spawnTime then
        --     local te = ((spawnTime - i.lifeTime) / spawnTime) ^ 3
        --     i.position.y = -te * 4
        -- end
        -- if i.lifeTime > (maxLife - dieTime) then
        --     local te = ((i.lifeTime - (maxLife - dieTime)) / dieTime) ^ 3
        --     i.position.y = -te * 4
        -- end

        -- local pdist = (i.position - boatpos):length()
        -- if pdist < 1 then
        --     lolImagineDyingSoDumahh()
        -- end
    end

    -- superCoolTimer = superCoolTimer + dt
    -- local spawnRate = 2
    -- if superCoolTimer > spawnRate then
    --     spawnfem()
    --     superCoolTimer = 0
    -- end
end

function fem.updateDeleteFems(models)
    for i = #fems, 1, -1 do
        if fems[i].health <= 0 then
            local modelIdx = fems[i].modelI
            for j = 1, #fems do
                if fems[j].modelI ~= nil and fems[j].modelI > modelIdx then
                    fems[j].modelI = fems[j].modelI - 1
                end
            end
            table.remove(models, modelIdx)
            table.remove(fems, i)
        end
    end
end

return fem
