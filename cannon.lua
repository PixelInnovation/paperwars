local Cannon = {}
local vec3 = require("vec3")
local vMath = require("vecMath")
local Loader = require("loader")
local mm = require("mm")

Cannon.cfg = {
    gravity = 9.81,
    launchSpeed = 15,
    ballScale = 0.2,
    dotSpacing = 15,
    thickness = 3,
    redDotRadius = 8,
    launchHeight = 0
}

local state = {
    aiming = false,
    balls = {}
}

Cannon.state = state

local ballModelTemplate = nil

function Cannon.load()
    local v, t = Loader.loadOBJ("models/arrow.obj")
    ballModelTemplate = {
        vertices = v,
        triangles = t,
        scale = vec3.new(Cannon.cfg.ballScale, Cannon.cfg.ballScale, Cannon.cfg.ballScale),
        texture = love.graphics.newImage("textures/image0.jpg"),
        emissiveColor = { 0, 0, 0 },
        rtEnabled = false,
        matrix = {},
    }
    ballModelTemplate.mesh = Loader.genMesh(ballModelTemplate)
end

local function screenToRay(x, y, w, h, camRot)
    local fov = math.rad(60)
    local aspect = w / h
    local ndcX = (x / w) * 2 - 1
    local ndcY = -((y / h) * 2 - 1)

    local nearH = math.tan(fov / 2)
    local nearW = nearH * aspect

    local viewDir = vec3.new(ndcX * nearW, ndcY * nearH, -1)
    local invView = vMath.invViewMatrix(vec3.new(0,0,0), camRot)

    local rayDir = vMath.multiplyMat4Vec3(invView, viewDir)
    return vMath.normalize(rayDir)
end

local drawState = {
    targetPos = nil,
    boatPos = nil,
    viewMat = nil,
    projMat = nil,
    goofy = true
}

local function solveDih(x, g, V)
    if x <= 0 then
        return -1 -- "x must be > 0"
    end
    if V == 0 then
        return -1 -- "V must not be 0"
    end

    local k = (g * x) / (2 * V * V)
    local discriminant = 1 - 4 * k * k

    if discriminant < 0 then
        return -1 -- "no real solution"
    end

    local sqrtD = math.sqrt(discriminant)

    local tan1 = (1 - sqrtD) / (2 * k)
    -- local tan2 = (1 + sqrtD) / (2 * k)

    local alpha1 = math.atan(tan1)
    -- local alpha2 = math.atan(tan2)

    return alpha1
end

local function gayY(x, a, g, v)
    return x * math.tan(a) - (
        (g * x * x) /
        (2 * v * v * (math.cos(a) ^ 2))
    )
end

function Cannon.update(dt, boatPos, camPos, camRot, viewMat, projMat, particle)
    local w, h = love.graphics.getWidth(), love.graphics.getHeight()
    local mx, my = love.mouse.getPosition()

    local pressing = love.mouse.isDown(1)

    if pressing then
        state.aiming = true

        local rayDir = screenToRay(mx, my, w, h, camRot)
        if rayDir.y < 0 then
            local t = -camPos.y / rayDir.y
            drawState.targetPos = vec3.new(camPos.x + t * rayDir.x, 0, camPos.z + t * rayDir.z)
        else
            drawState.targetPos = nil
        end

        drawState.boatPos = vec3.new(boatPos.x, boatPos.y, boatPos.z)
        drawState.viewMat = viewMat
        drawState.projMat = projMat
    else
        if state.aiming then
            if drawState.targetPos then
                -- print(drawState.targetPos.x, drawState.targetPos.y, drawState.targetPos.z)
                local position = vec3.new(boatPos.x, boatPos.y + Cannon.cfg.launchHeight, boatPos.z)
                local target = vec3.new(drawState.targetPos.x, drawState.targetPos.y, drawState.targetPos.z)

                local dir = target - boatPos
                local dist = (vec3.new(dir.x, 0, dir.z)):length()

                local angle = solveDih(dist, Cannon.cfg.gravity, Cannon.cfg.launchSpeed)

                if angle > -1 then
                    local nDir = vMath.normalize(dir)
                    local angleh = math.atan2(nDir.z, nDir.x)

                    local epicVelocityDih = vec3.new(
                        math.cos(angleh) * math.cos(angle),
                        math.sin(angle),
                        math.sin(angleh) * math.cos(angle)
                    ) * Cannon.cfg.launchSpeed

                    local b = {
                        position = position,
                        velocity = epicVelocityDih,
                        time = 0,
                        duration = (drawState.targetPos - boatPos):length() / (Cannon.cfg.launchSpeed),--*((target-position):length())),
                        model = vMath.cloneModel(ballModelTemplate)
                    }
                    b.model.position = vec3.new(b.position.x, b.position.y, b.position.z)
                    b.model.rotation = vec3.new(0,0,0)
                    b.model.mesh = Loader.genMesh(b.model)
                    table.insert(state.balls, b)
                    -- mm.addmodel(b.model, false)
                end
            end
            state.aiming = false
        end
        drawState.targetPos = nil
    end

    for i = #state.balls, 1, -1 do
        local b = state.balls[i]
        b.position = b.position + b.velocity * dt
        b.velocity.y = b.velocity.y - Cannon.cfg.gravity * dt
        b.model.position = b.position

        local p, y, r = vMath.vectorToEuler(vMath.normalize(b.velocity))
        b.model.rotation = vec3.new(-p - math.pi*0.5, -y, 0)

        b.model.matrix = vMath.transformMatrix(b.model)

        if b.position.y < 0 then
            table.remove(state.balls, i)
            for pah = 1, 50 do
                particle.new(b.position, vec3.new(math.random() * 2.0 - 1.0, math.random() * 3.0 + 2.0, math.random() * 2.0 - 1.0))
            end
        end

        -- local b = state.balls[i]
        -- b.time = b.time + dt
        -- if b.time >= b.duration then
        --     b.model.position.y = -100
        --     table.remove(state.balls, i)
        -- else
        --     local t = b.time / b.duration

        --     local p = b.position + (b.target - b.position) * t
        --     local height = 4 * Cannon.cfg.gravity * t * (1 - t)
        --     p.y = p.y + height

        --     b.model.position = p
        -- end
    end
end

function Cannon.draw()
    if state.aiming then
        local mx, my = love.mouse.getPosition()

        love.graphics.setColor(1, 1, 1, 1)

        if drawState.targetPos and drawState.boatPos then
            love.graphics.setLineWidth(Cannon.cfg.thickness)

            local w, h = love.graphics.getWidth(), love.graphics.getHeight()

            local dir = drawState.targetPos - drawState.boatPos
            local dist = (vec3.new(dir.x, 0, dir.z)):length()

            local angle = solveDih(dist, Cannon.cfg.gravity, Cannon.cfg.launchSpeed)

            drawState.goofy = angle > -1

            if angle > -1 then
                local segments = 40
                local drawDot = true

                for i = 0, segments - 1 do
                    local t1 = i / segments
                    local t2 = (i + 1) / segments

                    local p1 = drawState.boatPos + (drawState.targetPos - drawState.boatPos) * t1
                    p1.y = gayY(t1 * dist, angle, Cannon.cfg.gravity, Cannon.cfg.launchSpeed)
                    -- p1.y = p1.y + 1 * Cannon.cfg.gravity * t1 * (1 - t1)

                    local p2 = drawState.boatPos + (drawState.targetPos - drawState.boatPos) * t2
                    -- p2.y = p2.y + 1 * Cannon.cfg.gravity * t2 * (1 - t2)
                    p2.y = gayY(t2 * dist, angle, Cannon.cfg.gravity, Cannon.cfg.launchSpeed)


                    local sx1, sy1, sz1 = vMath.project(p1, drawState.viewMat, drawState.projMat, w, h)
                    local sx2, sy2, sz2 = vMath.project(p2, drawState.viewMat, drawState.projMat, w, h)

                    if sz1 > 0 and sz2 > 0 and drawDot then
                        love.graphics.line(sx1, sy1, sx2, sy2)
                    end

                    drawDot = not drawDot
                end
            end
        end

        if drawState.goofy then
            love.graphics.setColor(1, 1, 1, 1)
        else
            love.graphics.setColor(1, 0, 0, 1)
        end
        love.graphics.circle("fill", mx, my, Cannon.cfg.redDotRadius)


        love.graphics.setColor(1, 1, 1, 1)
    end
end

return Cannon
