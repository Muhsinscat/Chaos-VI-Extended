-- Removes every weapon from the player's inventory without leaving dropped weapons on the ground.
chaos.effect{
    name = "Drop All Weapons",
    category = "Player",
    type = "instant",
    desc = "Drops every weapon from your inventory.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        chaos.run(function()
            local pos = chaos.coords(me)
            local unarmed = WEAPON._GET_DEFAULT_UNARMED_WEAPON_HASH(me)
            local removed = 0

            -- 1. Strip every valid weapon from the player's inventory and delete the spawned pickup object
            for _, w in ipairs(chaos.weapons()) do
                local h = w.hash
                if h ~= unarmed and WEAPON.IS_WEAPON_VALID(h) then
                    if WEAPON.HAS_PED_GOT_WEAPON(me, h, 0, false) or WEAPON.IS_PED_CARRYING_WEAPON(me, h) then
                        WEAPON.SET_PED_DROPS_INVENTORY_WEAPON(me, h, chaos.vec(0.0, 0.0, 0.0), false)
                        removed = removed + 1
                    end
                end
            end

            -- Also force-drop any currently held weapon in case a custom weapon wasn't matched above
            local held = WEAPON._GET_PED_CURRENT_HELD_WEAPON(me)
            if held and held ~= 0 and held ~= unarmed then
                local dropObj = WEAPON.MAKE_PED_DROP_WEAPON(me, false, 0, false, false)
                if dropObj and dropObj:exists() then
                    OBJECT.DELETE_OBJECT(dropObj)
                end
            end

            -- 2. Wait 1 frame for dropped weapon entities to instantiate, then delete them all nearby
            chaos.wait(0)
            pos = chaos.coords(me)
            for _, w in ipairs(chaos.weapons()) do
                local obj = OBJECT.GET_CLOSEST_OBJECT_OF_TYPE(pos, 15.0, w.hash, false, false, false)
                if obj and obj:exists() then
                    OBJECT.DELETE_OBJECT(obj)
                end
            end

            -- 3. Clear all remaining ammo and force hands to unarmed
            WEAPON._REMOVE_ALL_PED_AMMO(me)
            if unarmed and unarmed ~= 0 then
                WEAPON.SET_CURRENT_PED_WEAPON(me, unarmed, true, 0, false, false, 0)
            end

            chaos.log("Disarm Player: wiped " .. removed .. " weapons from inventory")
            chaos.notify("Inventory wiped!")
        end)
    end,
}
