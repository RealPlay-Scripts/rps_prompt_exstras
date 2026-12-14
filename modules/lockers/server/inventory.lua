--[[
    Stash layer for the locker engine (personal lockers, armory, evidence).
    Everything goes through rps_lib — no inventory-specific code here; the
    active inventory is whatever rps_lib detects (its Config.Inventory).

      RegisterStash / ForceOpenStash / GetStashItems / RemoveStashItem /
      AddStashItem / HasStashSupport   (server, rps_lib >= 3.4)
      OpenStash                        (client, see client/inventory.lua)
      CanCarryItem / AddItem / GetItemCount  (player side)

    rps_lib stashes are shared, so a PERSONAL locker is its own stash per
    character: rps_locker_<group>_<identifier>, registered on first open.
]]

if not LockerEngineEnabled() then return end

LockerInv = {}

local registered = {}   -- [stashId] = true

function LockerInv.Name()
    return exports.rps_lib:GetInventoryName()
end

local function sanitize(identifier)
    return (tostring(identifier):gsub('[^%w_]', '_'))
end

--- Shared groups (armory / evidence) are one stash for everyone; personal
--- groups get one stash per character.
function LockerInv.StashId(group, identifier)
    local data = Config.Lockers.Groups[group]
    if data and data.shared then
        return 'rps_locker_' .. group
    end
    return ('rps_locker_%s_%s'):format(group, sanitize(identifier))
end

local function ensureRegistered(stashId, data)
    if registered[stashId] then return true end
    if exports.rps_lib:RegisterStash(stashId, data.label, data.slots, data.weight) then
        registered[stashId] = true
        return true
    end
    return false
end

--- Called once on start: registers the shared stashes up front.
function LockerInv.Init()
    print(('^5[rps_prompt_exstras]^7 lockers using inventory (via rps_lib): ^3%s^7'):format(LockerInv.Name()))
    for group, data in pairs(Config.Lockers.Groups) do
        if data.shared then ensureRegistered(LockerInv.StashId(group), data) end
    end
end

--- Opens `group`'s stash of `ownerIdentifier` for `source` (ownerIdentifier ~=
--- the player's own only for admin inspection of a personal locker).
--- Returns ok, clientData — clientData is set when the client still has to
--- open it itself (inventories without a server-side open in rps_lib).
function LockerInv.Open(source, group, ownerIdentifier)
    local data = Config.Lockers.Groups[group]
    if not data or LockerInv.Name() == 'none' then return false end

    local stashId = LockerInv.StashId(group, ownerIdentifier)
    if not ensureRegistered(stashId, data) then return false end

    if exports.rps_lib:ForceOpenStash(source, stashId, data.label, data.slots, data.weight) then
        return true, nil
    end
    return true, { id = stashId, slots = data.slots, weight = data.weight }
end

-- ─── armory loadout: move items from a shared stash to a player ─────────────

--- True when rps_lib can read/edit stash contents on this inventory.
function LockerInv.CanTakeFromStash()
    return exports.rps_lib:HasStashSupport() == true
end

--- Moves up to `wanted` of `item` from `group`'s (shared) stash into
--- `source`'s inventory, slot by slot so per-item metadata (weapon serials,
--- ammo, durability) is kept. Returns the amount actually moved.
--- Verified by the player's item count (rps_lib's qb-family AddItem always
--- reports success); whatever didn't arrive goes back into the stash.
local warnedUnsupported = false
function LockerInv.TakeFromStash(group, source, item, wanted)
    if not LockerInv.CanTakeFromStash() then
        if not warnedUnsupported then
            warnedUnsupported = true
            print(('^3[rps_prompt_exstras]^7 armory loadout: rps_lib has no stash item support for %s'):format(LockerInv.Name()))
        end
        return 0
    end

    local stashId = LockerInv.StashId(group)
    ensureRegistered(stashId, Config.Lockers.Groups[group])
    local wantedName = item:lower()
    local moved = 0

    for _, s in ipairs(exports.rps_lib:GetStashItems(stashId) or {}) do
        if moved >= wanted then break end

        if s.name and s.name:lower() == wantedName and (s.count or 0) > 0 then
            local take = math.min(s.count, wanted - moved)

            if exports.rps_lib:CanCarryItem(source, item, take)
                and exports.rps_lib:RemoveStashItem(stashId, s.name, take, s.slot) then

                local before = exports.rps_lib:GetItemCount(source, item) or 0
                exports.rps_lib:AddItem(source, s.name, take, s.metadata)
                local received = math.max(0, math.min(take, (exports.rps_lib:GetItemCount(source, item) or 0) - before))

                moved = moved + received
                if received < take then
                    exports.rps_lib:AddStashItem(stashId, s.name, take - received, s.metadata, s.slot)   -- rollback
                    break   -- player is full
                end
            end
        end
    end

    return moved
end
