--[[
    Client half of the stash layer — via rps_lib only:
      - opens a stash when the server couldn't (exports.rps_lib:OpenStash)
      - waits until the inventory UI is closed again, so the locker
        "close door" animation plays at the right moment. Every inventory
        rps_lib supports is an NUI that takes focus while open.
]]

if not LockerEngineEnabled() then return end

LockerInvClient = {}

--- data = the table returned by the server's LockerInv.Open (nil when the
--- server already opened it through rps_lib's ForceOpenStash).
function LockerInvClient.Open(data)
    if not data then return end
    exports.rps_lib:OpenStash(data.id, data.slots, data.weight)
end

--- Blocks until the inventory UI has opened and closed again.
--- Returns false if it never opened (within openTimeout ms).
function LockerInvClient.WaitForClose(openTimeout)
    local started = GetGameTimer()
    while not IsNuiFocused() do
        if GetGameTimer() - started > (openTimeout or 3000) then return false end
        Wait(50)
    end

    local ped = PlayerPedId()
    while IsNuiFocused() do
        if IsEntityDead(ped) then break end
        Wait(150)
    end
    return true
end

-- Admin inspection / evidence menu when the client has to open it itself
RegisterNetEvent('rps_prompt_exstras:lockers:clientOpen', function(data)
    LockerInvClient.Open(data)
end)
