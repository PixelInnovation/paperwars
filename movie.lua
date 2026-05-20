local MovmentSystem = {}
local vec3 = require("vec3")
local Physics = require("gayphysics")


local CFG = {
    thrust = 30,
    reverseThrust = 12,
    turnTorque = 30000,


    cameraDistance = 10,
    cameraHeight = 8,
    cameraFollowSpeed = 6,
    cameraAngleYaw    = 45,

    dihYaw = 0
}

local S = {}


local function lerp(a, b, t)
    return a + (b - a) * math.min(1, t)
end

local function clamp(v, low, high)
    return math.max(low, math.min(high, v))
end

local function forwardVector(yaw)
    local r = math.rad(yaw)
    return vec3.new(math.sin(r), 0, math.cos(r))
end

local function ky(k)
    return love.keyboard.isDown(k)
end

local function my(k)
    return love.mouse.isDown(k)
end


local function rebuildCamera(dt)
    local yawRad        = math.rad(CFG.cameraAngleYaw)
    local offset = vec3.new(
        -math.cos(yawRad) * CFG.cameraDistance,
        CFG.cameraHeight,
        -math.sin(yawRad) * CFG.cameraDistance
    )

    local desiredPos    = S.body.position + offset
    local t             = CFG.cameraFollowSpeed * dt

    S.camera.position.x = lerp(S.camera.position.x, desiredPos.x, t)
    S.camera.position.y = lerp(S.camera.position.y, desiredPos.y, t)
    S.camera.position.z = lerp(S.camera.position.z, desiredPos.z, t)

    local dx            = S.body.position.x - S.camera.position.x
    local dy            = S.body.position.y - S.camera.position.y
    local dz            = S.body.position.z - S.camera.position.z
    local horizDist     = math.sqrt(dx * dx + dz * dz)

    local pitch         = math.atan2(-dy, horizDist)
    local yaw           = math.atan2(dx, -dz) + CFG.dihYaw

    S.camera.rotation   = vec3.new(pitch, yaw, 0)
end

function MovmentSystem.init(startPos, startYaw)
    S.body = Physics.new()


    if startPos then
        S.pivot       = vec3.new(startPos.x, 0, startPos.z)
        S.pivotTarget = vec3.new(startPos.x, 0, startPos.z)
    end

    if startYaw then
        S.yaw       = startYaw
        S.yawTarget = startYaw
    end

    S.camera = {
        position = vec3.new(0, 0, 0),
        target = vec3.new(0, 0, 0),
        rotation = vec3.new(0,0,0),
    }

    rebuildCamera(1)
end

function love.mousemoved(x, y, dx, dy)
    if love.mouse.isDown(2) then
        CFG.cameraAngleYaw = CFG.cameraAngleYaw + dx / love.graphics.getWidth() * 100
        CFG.cameraHeight = clamp(CFG.cameraHeight + dy / love.graphics.getHeight() * 45, 1, 15)
    end
end

function love.wheelmoved(x, y)
    if love.mouse.isDown(2) then
        CFG.cameraDistance = clamp(CFG.cameraDistance - y, 5, 15)
    end
end

function MovmentSystem.update(dt)
    if love.mouse.isDown(2) then
        love.mouse.setRelativeMode(true)
    else
        love.mouse.setRelativeMode(false)
    end

    local body = S.body

    local forward = forwardVector(body.rotation)


    if ky("w") then
        Physics.applyForce(body, forward * CFG.thrust, dt)
    end
    if ky("s") then
        Physics.applyForce(body, forward * -CFG.reverseThrust, dt)
    end
    if ky("a") then
        Physics.applyTorque(body, CFG.turnTorque, dt)
    end
    if ky("d") then
        Physics.applyTorque(body, -CFG.turnTorque, dt)
    end

    Physics.update(body, dt)

    body.position.y = 0

    rebuildCamera(dt)

    return {
        boat = {
            position = vec3.new(
                body.position.x,
                body.position.y,
                body.position.z
            ),
            rotation = vec3.new(0, math.rad(body.rotation), 0),
            velocity = vec3.new(
                body.velocity.x,
                body.velocity.y,
                body.velocity.z
            ),
            angularVelocity = body.angularVelocity,
        },

        camera = {
            position = vec3.new(
                S.camera.position.x,
                S.camera.position.y,
                S.camera.position.z
            ),
            target = vec3.new(
                S.camera.target.x,
                S.camera.target.y,
                S.camera.target.z
            ),
            rotation = vec3.new(
                S.camera.rotation.x,
                S.camera.rotation.y,
                S.camera.rotation.z
            ),
        }
    }

end

return MovmentSystem
