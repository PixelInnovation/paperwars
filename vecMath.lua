local vecMath = {}
vecMath.__index = vecMath

local vec3 = require("vec3")

function vecMath:multiplyMat4(a, b)
    local result = {}
    for row = 0, 3 do
        for col = 0, 3 do
            local sum = 0
            for k = 0, 3 do
                sum = sum + a[row * 4 + k + 1] * b[k * 4 + col + 1]
            end
            result[row * 4 + col + 1] = sum
        end
    end
    return result
end

function vecMath.cloneModel(model)
    local copy = {}
    for k, v in pairs(model) do
        copy[k] = v
    end
    return copy
end

function vecMath.cross(a, b)
    return {
        a.y*b.z - a.z*b.y,
        a.z*b.x - a.x*b.z,
        a.x*b.y - a.y*b.x
    }
end

function vecMath.normalize(v)
    local len = v:length()
    if len == 0 then return vec3.new(0,0,0) end
    return v / len
end

function vecMath.triNormal(tri)
    local v1, v2, v3 = tri[1], tri[2], tri[3]
    local edge1 = v2 - v1
    local edge2 = v3 - v1
    local n = vecMath.cross(edge1, edge2)
    return vecMath.normalize(n)
end

function vecMath.setInverseProjectionMatrix(fov, near, far)
    local aspect = love.graphics.getWidth() / love.graphics.getHeight()
    local scale = 1.0 / math.tan(math.rad(fov) * 0.5)

    local M = {
        0,0,0,0,
        0,0,0,0,
        0,0,0,0,
        0,0,0,0
    }

    M[1] = aspect / scale
    M[6] = 1.0 / scale

    M[11] = 0
    M[12] = -(far - near) / (2 * far * near)

    M[15] = -1
    M[16] = (far + near) / (2 * far * near)

    return M
end

function vecMath.setProjectionMatrix(fov, near, far)
    local M = {
        0,0,0,0,
        0,0,0,0,
        0,0,0,0,
        0,0,0,0
    }
    local aspect = love.graphics.getWidth() / love.graphics.getHeight()
    local scale = 1.0 / math.tan(math.rad(fov) * 0.5)

    M[1] = scale / aspect
    M[2] = 0
    M[3] = 0
    M[4] = 0

    M[5] = 0
    M[6] = scale
    M[7] = 0
    M[8] = 0

    M[9]  = 0
    M[10] = 0
    M[11] = -(far + near) / (far - near)
    M[12] = -1

    M[13] = 0
    M[14] = 0
    M[15] = -(2 * far * near) / (far - near)
    M[16] = 0
    return M
end

function vecMath.transformMatrix(model)
    local roX, roY, roZ = model.rotation.x, model.rotation.y, model.rotation.z
    local tX, tY, tZ = model.position.x, model.position.y, model.position.z
    local sX, sY, sZ = model.scale.x, model.scale.y, model.scale.z

    local rotX = {
        1, 0, 0, 0,
        0, math.cos(-roX), math.sin(-roX), 0,
        0, -math.sin(-roX), math.cos(-roX), 0,
        0, 0, 0, 1
    }

    local rotY = {
        math.cos(-roY), 0, -math.sin(-roY), 0,
        0, 1, 0, 0,
        math.sin(-roY), 0, math.cos(-roY), 0,
        0, 0, 0, 1
    }

    local rotZ = {
        math.cos(-roZ), math.sin(-roZ), 0, 0,
        -math.sin(-roZ), math.cos(-roZ), 0, 0,
        0, 0, 1, 0,
        0, 0, 0, 1
    }

    local move = {
        1, 0, 0, tX,
        0, 1, 0, tY,
        0, 0, 1, tZ,
        0, 0, 0, 1
    }

    local scale = {
        sX, 0, 0, 0,
        0, sY, 0, 0,
        0, 0, sZ, 0,
        0, 0, 0, 1
    }

    --transform = multiplyMat4(rotZ, multiplyMat4(rotX, multiplyMat4(rotY, multiplyMat4(move, scale))))
    local transform = vecMath:multiplyMat4(
        move,
        vecMath:multiplyMat4(
            rotY,
            vecMath:multiplyMat4(
                rotX,
                vecMath:multiplyMat4(rotZ, scale)
            )
        )
    )


    return transform
end

function vecMath.viewMatrix(p, r)
    local pos = {p.x, p.y, p.z}
    local rot = {r.x, r.y, r.z}
    local invX = {
        1, 0, 0, 0,
        0, math.cos(-rot[1]), math.sin(-rot[1]), 0,
        0, -math.sin(-rot[1]), math.cos(-rot[1]), 0,
        0, 0, 0, 1
    }

    local invY = {
        math.cos(-rot[2]), 0, -math.sin(-rot[2]), 0,
        0, 1, 0, 0,
        math.sin(-rot[2]), 0, math.cos(-rot[2]), 0,
        0, 0, 0, 1
    }

    local invZ = {
        math.cos(-rot[3]), math.sin(-rot[3]), 0, 0,
        -math.sin(-rot[3]), math.cos(-rot[3]), 0, 0,
        0, 0, 1, 0,
        0, 0, 0, 1
    }

    local translate = {
        1, 0, 0, -pos[1],
        0, 1, 0, -pos[2],
        0, 0, 1, -pos[3],
        0, 0, 0, 1
    }

    return vecMath:multiplyMat4(invZ, vecMath:multiplyMat4(invX, vecMath:multiplyMat4(invY, translate)))
end

function vecMath.invViewMatrix(p, r)
    local pos = {-p.x, -p.y, -p.z}
    local rot = {-r.x, -r.y, -r.z}
    local invX = {
        1, 0, 0, 0,
        0, math.cos(-rot[1]), math.sin(-rot[1]), 0,
        0, -math.sin(-rot[1]), math.cos(-rot[1]), 0,
        0, 0, 0, 1
    }

    local invY = {
        math.cos(-rot[2]), 0, -math.sin(-rot[2]), 0,
        0, 1, 0, 0,
        math.sin(-rot[2]), 0, math.cos(-rot[2]), 0,
        0, 0, 0, 1
    }

    local invZ = {
        math.cos(-rot[3]), math.sin(-rot[3]), 0, 0,
        -math.sin(-rot[3]), math.cos(-rot[3]), 0, 0,
        0, 0, 1, 0,
        0, 0, 0, 1
    }

    local translate = {
        1, 0, 0, -pos[1],
        0, 1, 0, -pos[2],
        0, 0, 1, -pos[3],
        0, 0, 0, 1
    }

    return vecMath:multiplyMat4(translate, vecMath:multiplyMat4(invY, vecMath:multiplyMat4(invX, invZ)))
end

function vecMath.multiplyMat4Vec3(mat, v)
    local vec = {v.x, v.y, v.z, 1}
    local x = vec[1] * mat[1]  + vec[2] * mat[2]  + vec[3] * mat[3]  + vec[4] * mat[4]
    local y = vec[1] * mat[5]  + vec[2] * mat[6]  + vec[3] * mat[7]  + vec[4] * mat[8]
    local z = vec[1] * mat[9]  + vec[2] * mat[10] + vec[3] * mat[11] + vec[4] * mat[12]
    local w = vec[1] * mat[13] + vec[2] * mat[14] + vec[3] * mat[15] + vec[4] * mat[16]
    return vec3.new(x,y,z), w
end

function vecMath.project(pos, viewMat, projMat, w, h)
    local vPos, vw = vecMath.multiplyMat4Vec3(viewMat, pos)

    local vec = {vPos.x, vPos.y, vPos.z, vw}
    local px = vec[1] * projMat[1]  + vec[2] * projMat[2]  + vec[3] * projMat[3]  + vec[4] * projMat[4]
    local py = vec[1] * projMat[5]  + vec[2] * projMat[6]  + vec[3] * projMat[7]  + vec[4] * projMat[8]
    local pz = vec[1] * projMat[9]  + vec[2] * projMat[10] + vec[3] * projMat[11] + vec[4] * projMat[12]
    local pw = vec[1] * projMat[13] + vec[2] * projMat[14] + vec[3] * projMat[15] + vec[4] * projMat[16]

    if pw ~= 0 then
        px = px / pw
        py = py / pw
        pz = pz / pw
    end

    local sx = (px + 1) * 0.5 * w
    local sy = (-py + 1) * 0.5 * h
    return sx, sy, pz
end

function vecMath.makeOrthoMatrix(left, right, bottom, top, near, far)
    local rl = right - left
    local tb = top - bottom
    local fn = far - near

    return {
        2/rl, 0,    0,    0,
        0,    2/tb, 0,    0,
        0,    0,   -2/fn, 0,
        -(right + left)/rl,
        -(top + bottom)/tb,
        -(far + near)/fn,
        1
    }
end

function vecMath.copyMat4(m)
    local n = {}
    for i, v in ipairs(m) do
        table.insert(n, v)
    end
    return n
end

function vecMath.vectorToEuler(dir)
    local x, y, z = -dir.x, dir.y, -dir.z

    local yaw = math.atan2(x, -z)

    local pitch = math.asin(y)

    local roll = 0

    return pitch, yaw, roll
end

-- function vecMath.sunDirMatrix(sunLight, shadowDist)
--     local x, y, z = vectorToEuler(sunLight)

--     local invX = {
--         1, 0, 0, 0,
--         0, math.cos(-x), math.sin(-x), 0,
--         0, -math.sin(-x), math.cos(-x), 0,
--         0, 0, 0, 1
--     }

--     local invY = {
--         math.cos(-y), 0, -math.sin(-y), 0,
--         0, 1, 0, 0,
--         math.sin(-y), 0, math.cos(-y), 0,
--         0, 0, 0, 1
--     }

--     local invZ = {
--         math.cos(-z), math.sin(-z), 0, 0,
--         -math.sin(-z), math.cos(-z), 0, 0,
--         0, 0, 1, 0,
--         0, 0, 0, 1
--     }

--     local translate = {
--         1, 0, 0, -camera.position.x,
--         0, 1, 0, -camera.position.y,
--         0, 0, 1, -camera.position.z,
--         0, 0, 0, 1
--     }

--     local zoom = 1/shadowDist -- >1 zooms out, <1 zooms in

--     local scale = {
--         zoom,0,0,0,
--         0,zoom,0,0,
--         0,0,zoom,0,
--         0,0,0,1
--     }

--     return vecMath:multiplyMat4(scale, vecMath:multiplyMat4(invZ, vecMath:multiplyMat4(invX, vecMath:multiplyMat4(invY, translate))))
-- end

return vecMath
