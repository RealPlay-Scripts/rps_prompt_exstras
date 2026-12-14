-- RealPlay Scripts - automatic version check (server side).
-- Compares this resource's fxmanifest `version` with the latest one on GitHub
-- (read via https://rpschat.opslabsystems.cloud/versions) and prints a notice
-- one line in the server console on start (up to date / update available). Safe to delete.
-- Uses fxmanifest `rps_repo` if the folder was renamed.

local URL = 'https://rpschat.opslabsystems.cloud/versions/'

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
        if not newer(data.version, current) then
            print(('^2[%s]^0 v%s - up to date'):format(res, current))
        else
            print(('^1[%s]^0 Update available: ^1%s^0 -> ^2%s^0'):format(res, current, data.version))
            if data.changelog and data.changelog ~= '' then
                print(('^3[%s]^0 Latest change: %s'):format(res, data.changelog))
            end
        end
    end, 'GET', '', { ['User-Agent'] = 'rps-version-check' })
end)
