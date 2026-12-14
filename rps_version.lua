-- RealPlay Scripts - automatic version check (server side).
-- Compares this resource's fxmanifest `version` with the latest release
-- (https://rpschat.opslabsystems.cloud/versions) and prints one line on start,
-- or an UPDATE AVAILABLE banner when a newer version is out. Safe to delete.
-- Uses fxmanifest `rps_repo` if the folder was renamed.
-- Preview the banner: `set rps_version_preview true` in the console, then restart the resource.

local URL = 'https://rpschat.opslabsystems.cloud/versions/'
local W = 74 -- minimum inner width of the banner (grows to fit links)

local function parts(v)
    local t = {}
    for n in tostring(v or ''):gsub('^[vV]', ''):gmatch('%d+') do t[#t + 1] = tonumber(n) end
    return t
end

local function newer(latest, current)
    local a, b = parts(latest), parts(current)
    for i = 1, math.max(#a, #b) do
        local x, y = a[i] or 0, b[i] or 0
        if x ~= y then return x > y end
    end
    return false
end

local function clean(v) return (tostring(v or '?'):gsub('^[vV]', '')) end

-- visible length (ignores ^0-^9 colour codes)
local function vlen(s) return #(s:gsub('%^%d', '')) end

local function wrap(text, width)
    local lines, line = {}, ''
    for word in tostring(text):gsub('%s+', ' '):gmatch('%S+') do
        while #word > width do -- very long words / urls
            if line ~= '' then lines[#lines + 1] = line; line = '' end
            lines[#lines + 1] = word:sub(1, width); word = word:sub(width + 1)
        end
        if line == '' then line = word
        elseif #line + 1 + #word <= width then line = line .. ' ' .. word
        else lines[#lines + 1] = line; line = word end
    end
    if line ~= '' then lines[#lines + 1] = line end
    return lines
end

local function daysAgo(iso)
    local y, m, d = tostring(iso or ''):match('^(%d+)-(%d+)-(%d+)')
    if not y then return nil end
    local t = os.time({ year = tonumber(y), month = tonumber(m), day = tonumber(d), hour = 12 })
    local n = math.floor((os.time() - t) / 86400 + 0.5)
    if n <= 0 then return 'today' elseif n == 1 then return '1 day ago' end
    return n .. ' days ago'
end

local function banner(res, current, data)
    local out = {}
    for _, u in ipairs({ data.changelog_url or '', data.download or '' }) do
        if #u + 13 > W then W = #u + 13 end
    end
    local function row(s) out[#out + 1] = '^5║^0 ' .. s .. string.rep(' ', W - 1 - vlen(s)) .. '^5║^0' end
    local function field(label, value, colour)
        local pad = string.rep(' ', 11 - #label)
        local chunks = wrap(value, W - 13)
        for i, c in ipairs(chunks) do
            row((i == 1 and ('^7' .. label .. pad) or string.rep(' ', 11)) .. (colour or '^7') .. c .. '^0')
        end
    end
    local title = 'REALPLAY SCRIPTS • UPDATE AVAILABLE'
    local tl = #title - 2 -- the bullet is 3 bytes, 1 column
    local left = math.floor((W - tl) / 2)
    out[#out + 1] = '^5╔' .. string.rep('═', W) .. '╗^0'
    out[#out + 1] = '^5║' .. string.rep(' ', left) .. '^5' .. title .. string.rep(' ', W - left - tl) .. '^5║^0'
    out[#out + 1] = '^5╠' .. string.rep('═', W) .. '╣^0'
    row('')
    field('Resource:', res, '^5')
    field('Current:', clean(current), '^1')
    local ago = daysAgo(data.released)
    row('^7Latest:    ^2' .. clean(data.version) .. '^0' .. (ago and ('   ^7(Released ^3' .. ago .. '^7)^0') or ''))
    row('')
    if data.notes and data.notes ~= '' then field('Notes:', data.notes, '^7') end
    if data.changelog_url then field('Changelog:', data.changelog_url, '^3') end
    if data.download then field('Download:', data.download, '^3') end
    row('')
    out[#out + 1] = '^5╚' .. string.rep('═', W) .. '╝^0'
    print('\n' .. table.concat(out, '\n'))
end

CreateThread(function()
    Wait(4000)
    local res = GetCurrentResourceName()
    local repo = GetResourceMetadata(res, 'rps_repo', 0) or res
    local current = GetResourceMetadata(res, 'version', 0) or '0.0.0'
    PerformHttpRequest(URL .. repo, function(code, body)
        if code ~= 200 or not body then
            return -- stay quiet when the check service is unreachable
        end
        local ok, data = pcall(json.decode, body)
        if not ok or type(data) ~= 'table' or not data.version then return end
        if newer(data.version, current) then
            banner(res, current, data)
        elseif GetConvar('rps_version_preview', 'false') == 'true' then
            -- preview: `set rps_version_preview true` then restart the resource
            banner(res, '0.0.0 (preview)', data)
        else
            print(('^2[%s]^0 v%s - up to date'):format(res, clean(current)))
        end
    end, 'GET', '', { ['User-Agent'] = 'rps-version-check' })
end)
