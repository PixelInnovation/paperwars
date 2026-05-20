local json = {}

local function skipWS(s, p)
    while p <= #s do
        local c = s:sub(p, p)
        if c == ' ' or c == '\t' or c == '\n' or c == '\r' then p = p + 1 else break end
    end
end


local parseValue

local function parseStr(s, p)
    p = p + 1
    local t = {}
    while p <= #s do
        local c = s:sub(p,p)
        if c == '"' then return table.concat(t), p+1 end
        if c == '\\' then
            local n = s:sub(p+1,p+1)
            if n=='n' then t[#t+1]='\n' elseif n=='t' then t[#t+1]='\t'
            elseif n=='r' then t[#t+1]='\r' elseif n=='"' then t[#t+1]='"'
            elseif n=='\\' then t[#t+1]='\\'
            elseif n=='u' then
                local code = tonumber(s:sub(p+2,p+5),16) or 63
                t[#t+1] = code < 128 and string.char(code) or '?'
                p = p + 4
            else t[#t+1] = n end
            p = p + 2
        else t[#t+1]=c; p=p+1 end
    end
    error("gay")
end

local function parseNum(s, p)
    local start = p
    if s:sub(p,p)=='-' then p=p+1 end
    while p<=#s and s:sub(p,p):match('%d') do p=p+1 end
    if p<=#s and s:sub(p,p)=='.' then p=p+1 while p<=#s and s:sub(p,p):match('%d') do p=p+1 end end
    if p<=#s and s:sub(p,p):match('[eE]') then p=p+1 if s:sub(p,p):match('[+-]') then p=p+1 end while p<=#s and s:sub(p,p):match('%d') do p=p+1 end end
    return tonumber(s:sub(start,p-1)), p
end

local function parseObj(s, p)
    p = p + 1; local r = {}
    p = skipWS(s,p)
    if s:sub(p,p)=='}' then return r, p+1 end
    while true do
        p = skipWS(s,p); local k; k,p = parseStr(s,p)
        p = skipWS(s,p); assert(s:sub(p,p)==':'); p = p+1
        p = skipWS(s,p); local v; v,p = parseValue(s,p)
        r[k] = v; p = skipWS(s,p)
        local c = s:sub(p,p)
        if c=='}' then return r, p+1 end
        assert(c==','); p=p+1
    end
end

local function parseArr(s, p)
    p = p + 1; local r = {}
    p = skipWS(s,p)
    if s:sub(p,p)==']' then return r, p+1 end
    while true do
        p = skipWS(s,p); local v; v,p = parseValue(s,p)
        r[#r+1] = v; p = skipWS(s,p)
        local c = s:sub(p,p)
        if c==']' then return r, p+1 end
        assert(c==','); p=p+1
    end
end

parseValue = function(s, p)
    local c = s:sub(p,p)
    if c=='"' then return parseStr(s,p)
    elseif c=='{' then return parseObj(s,p)
    elseif c=='[' then return parseArr(s,p)
    elseif c=='t' then return true, p+4
    elseif c=='f' then return false, p+5
    elseif c=='n' then return nil, p+4
    else return parseNum(s,p) end
end

function json.decode(s)
    local v,_ = parseValue(s, skipWS(s,1))
    return v
end

return json
