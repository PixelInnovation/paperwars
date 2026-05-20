local Physics = {}
local vec3 = require("vec3")


local function clamp(v, minv, maxv)
    return math.max(minv, math.min(maxv, v))
end

function Physics.new()
    return {
        position = vec3.new(0, 0, 0),
        velocity = vec3.new(0, 0, 0),

        rotation = 0,
        angularVelocity = 0,

        mass = 1,

        linearDrag = 5,
        angularDrag = 4,

        maxSpeed = 40,
        maxAngularSpeed = 90,
    }
end

function Physics.applyForce(body, force, dt)
    body.velocity = body.velocity + force * (dt / body.mass)
end

function Physics.applyTorque(body, torque, dt)
    body.angularVelocity = body.angularVelocity + torque * (dt / body.mass)
end

function Physics.update(body, dt)
    local speed = body.velocity:length()
    if speed > body.maxSpeed then
        body.velocity = body.velocity * (body.maxSpeed / speed)
    end

    body.angularVelocity = clamp(
        body.angularVelocity,
        -body.maxAngularSpeed,
        body.maxAngularSpeed
    )
    -- local angleChange = math.rad(body.angularVelocity * dt)
    -- local vx = body.velocity.x
    -- local vz = body.velocity.z
    -- body.velocity.x = vx * math.cos(angleChange) - vz * math.sin(angleChange)
    -- body.velocity.z = vx*math.sin(angleChange) + vz*math.cos(angleChange)

    body.position = body.position + body.velocity * dt
    body.rotation = body.rotation + body.angularVelocity * dt

    -- body.rotation = body.rotation % 360

    body.velocity        = body.velocity        * math.exp(-body.linearDrag  * dt)
    body.angularVelocity = body.angularVelocity * math.exp(-body.angularDrag * dt)
end

return Physics
