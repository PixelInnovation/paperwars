local particle = {}
local vMath = require("vecMath")
local vec3 = require("vec3")

particle.particles = {}

local maxLifeTime = 5

local gravity = 9.81
local linearDamp = 0.05

function particle.new(pos, velocity)
    local s = math.random() * 0.1 + 0.1
    local dih = {
        position = pos,
        velocity = velocity,
        rotation = vec3.new(0,0,0),
        time = 0,
        matrix = {},
        scale = vec3.new(s,s,s)
    }
    table.insert(particle.particles, dih)
end

function particle.update(dt)
    for i = #particle.particles, 1, -1 do
        local p = particle.particles[i]

        p.time = p.time + dt

        p.velocity.y = p.velocity.y - gravity * dt
        p.velocity = p.velocity * (1-linearDamp) ^ dt
        p.position = p.position + p.velocity * dt


        local pi,y,r = vMath.vectorToEuler(vMath.normalize(p.position-camera.position))
        p.rotation = vec3.new(-pi, -y, 0)

        p.matrix = vMath.transformMatrix(p)

        if p.time > maxLifeTime then
            table.remove(particle.particles, i)
        end

        if p.position.y < -0.5 then
            table.remove(particle.particles, i)
        end
    end
end

return particle
