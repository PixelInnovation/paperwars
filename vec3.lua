local v = {}
v.__index = v

function v.new(x,y,z)
    local self = setmetatable({}, v)
    self.x = x
    self.y = y
    self.z = z

    return self
end

function v.__add(a,b)
    return v.new(a.x + b.x, a.y + b.y, a.z + b.z)
end

function v.__sub(a,b)
    return v.new(a.x - b.x, a.y - b.y, a.z - b.z)
end

function v.__mul(a, b)
    if type(a) == "number" then
        return v.new(a * b.x, a * b.y,a * b.z)
    elseif type(b) == "number" then
        return v.new(a.x * b, a.y * b, a.z * b)
    else
        return v.new(a.x * b.x, a.y * b.y, a.z * b.z)
    end
end

function v.__div(a, b)
    if type(b) == "number" then
        return v.new(a.x / b, a.y / b, a.z / b)
    else
        return v.new(a.x / b.x, a.y / b.y, a.z / b.z)
    end
end

function v:length()
    return math.sqrt(self.x ^ 2 + self.y ^ 2 + self.z ^ 2)
end

function v:flat()
    return {self.x, self.y, self.z}
end

return v
