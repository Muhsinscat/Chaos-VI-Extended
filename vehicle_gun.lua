local INPUT_ATTACK = 24
local INPUT_VEH_ATTACK = 68

local requestedModels = {
    "banshee",
    "zorrusso",
    "phoenix",
    "arcturus",
    "feroci",
    "bison900",
    "grangler3600lx",
    "dominatorbuggy",
    "cruiser",
    "buzzard",
    "airgator",
    "duster2",
    "caddy",
    "digger",
    "airbus",
}

local validModels = {}
local lastFire = 0

local function camForward()
    local rot = CAM.GET_FINAL_RENDERED_CAM_ROT(2)
    local rx, rz = rot.x, rot.z
    if math.abs(rx) > 6.3 or math.abs(rz) > 6.3 or (rx == 0 and rz == 0) then
        rx, rz = math.rad(rx), math.rad(rz)
    end
    local cosP = math.cos(rx)
    return chaos.vec(-math.sin(rz) * cosP, math.cos(rz) * cosP, math.sin(rx))
end

chaos.effect{
    name = "Vehicle Gun",
    category = "Player",
    type = "short",
    desc = "Every shot fires a random GTA VI vehicle out of your gun.",
    start = function()
        lastFire = 0
        validModels = {}
        for _, name in ipairs(requestedModels) do
            local h = chaos.joaat(name)
            if STREAMING.IS_MODEL_VALID(h) and STREAMING.IS_MODEL_IN_CDIMAGE(h) then
                validModels[#validModels + 1] = name
            else
                chaos.log("Vehicle Gun: skipping unmatched model -> " .. name)
            end
        end
        if #validModels == 0 then
            validModels = requestedModels
        end
    end,
    tick = function()
        local me = chaos.player()
        if not me:exists() then return end

        local firing = PED.IS_PED_SHOOTING(me)
            or (WEAPON.IS_PED_ARMED(me, 4) and (PAD.IS_CONTROL_PRESSED(0, INPUT_ATTACK) or PAD.IS_CONTROL_PRESSED(0, INPUT_VEH_ATTACK)))

        if firing and (chaos.now() - lastFire >= 0.5) then
            lastFire = chaos.now()
            chaos.run(function()
                local pos = chaos.coords(me)
                local dir = camForward()
                local heading = ENTITY.GET_ENTITY_HEADING(me)
                -- Spawn 7.5 m ahead so large vehicles like airbus and digger clear your character cleanly
                local spawnPos = chaos.vec(
                    pos.x + dir.x * 7.5,
                    pos.y + dir.y * 7.5,
                    pos.z + 1.2
                )
                local model = validModels[math.random(#validModels)]
                local v = chaos.spawnVehicle(model, spawnPos, heading)
                if v and v:exists() then
                    ENTITY.SET_ENTITY_VELOCITY(v, chaos.vec(dir.x * 48.0, dir.y * 48.0, dir.z * 48.0 + 5.0))
                end
            end)
        end
    end,
}
