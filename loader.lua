local loader = {}
loader.__index = loader

function loader.loadOBJ(filename)
    local positions = {}
    local texcoords = {}
    local vertices = {}
    local indices = {}
    local vertexMap = {}
    local nextIndex = 1

    local function parseFaceElement(element)
        local vi, ti = element:match("^(%d+)/(%d+)")
        return tonumber(vi), tonumber(ti)
    end

    for line in love.filesystem.lines(filename) do
        local type, rest = line:match("^(%w+)%s+(.+)")
        if type == "v" then
            local x, y, z = rest:match("([%-%d%.eE]+)%s+([%-%d%.eE]+)%s+([%-%d%.eE]+)")
            table.insert(positions, {tonumber(x), tonumber(y), tonumber(z)})
        elseif type == "vt" then
            local u, v = rest:match("([%-%d%.eE]+)%s+([%-%d%.eE]+)")
            table.insert(texcoords, {tonumber(u), 1 - tonumber(v)})
        elseif type == "f" then
            local face = {}
            for vert in rest:gmatch("%S+") do
                local vi, ti = parseFaceElement(vert)
                if vi and ti then
                    table.insert(face, {vi, ti})
                end
            end

            for i = 2, #face - 1 do
                local tri = {face[1], face[i], face[i + 1]}
                for _, v in ipairs(tri) do
                    local key = v[1] .. "/" .. v[2]
                    if not vertexMap[key] then
                        local pos = positions[v[1]]
                        local uv = texcoords[v[2]]
                        table.insert(vertices, {pos[1], pos[2], pos[3], uv[1], uv[2]})
                        vertexMap[key] = nextIndex
                        nextIndex = nextIndex + 1
                    end
                    table.insert(indices, vertexMap[key])
                end
            end
        end
    end

    print("Loaded model:", filename)
    return vertices, indices
end

function loader.genMeshes(models)
    local meshes = {}
    for i = 1, #models do
        local indices = {}
        local model = models[i]
        local vertices = model.vertices
        local triangles = model.triangles

        if type(triangles[1]) == "table" then
            for k = 1, #triangles do
                table.insert(indices, triangles[k][1])
                table.insert(indices, triangles[k][2])
                table.insert(indices, triangles[k][3])
            end
        else
            for k = 1, #triangles do
                table.insert(indices, triangles[k])
            end
        end

        local mesh = love.graphics.newMesh({
            {"VertexPosition", "float", 3},
            {"VertexTexCoord", "float", 2}
        }, vertices, "triangles", "static")
        
        mesh:setVertexMap(indices)
        meshes[i] = mesh
    end
    return meshes
end

function loader.genMesh(model)
    local indices = {}
    local vertices = model.vertices
    local triangles = model.triangles

    if type(triangles[1]) == "table" then
        for k = 1, #triangles do
            table.insert(indices, triangles[k][1])
            table.insert(indices, triangles[k][2])
            table.insert(indices, triangles[k][3])
        end
    else
        for k = 1, #triangles do
            table.insert(indices, triangles[k])
        end
    end

    local mesh = love.graphics.newMesh({
        {"VertexPosition", "float", 3},
        {"VertexTexCoord", "float", 2}
    }, vertices, "triangles", "static")

    mesh:setVertexMap(indices)
    return mesh
end

return loader