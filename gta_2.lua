local cam = nil
local aimHeading = 0.0
local INPUT_AIM = chaos.joaat("INPUT_AIM")
local INPUT_LOOK_LR = chaos.joaat("INPUT_LOOK_LR")
local INPUT_ATTACK = chaos.joaat("INPUT_ATTACK")

chaos.effect{
    name = "GTA 2",
    category = "Camera",
    type = "short",
    conflict = "camera",
    desc = "Classic 90-degree bird's-eye camera with free 360-degree twin-stick aiming.",
    start = function()
        local me = chaos.player()
        if not me:exists() then return end

        aimHeading = ENTITY.GET_ENTITY_HEADING(me)
        local pos = chaos.coords(me)
        cam = CAM.CREATE_CAMERA_WITH_PARAMS(
            chaos.joaat("DEFAULT_SCRIPTED_CAMERA"),
            chaos.vec(pos.x, pos.y, pos.z + 32.0),
            chaos.vec(-90.0, 0.0, 0.0),
            65.0, true, 2
        )
        if cam and cam ~= 0 and CAM.DOES_CAM_EXIST(cam) then
            CAM.SET_CAM_ACTIVE(cam, true)
            CAM.POINT_CAM_AT_COORD(cam, pos)
            CAM.RENDER_SCRIPT_CAMS(true, false, 0, true, false, 0)
        end
    end,
    tick = function(dt)
        if not cam or not CAM.DOES_CAM_EXIST(cam) then return end
        local me = chaos.player()
        if not me:exists() then return end

        local who = chaos.mover()
        if not who or not who:exists() then return end

        local pos = chaos.coords(who)
        CAM.SET_CAM_COORD(cam, chaos.vec(pos.x, pos.y, pos.z + 32.0), false)
        CAM.POINT_CAM_AT_COORD(cam, pos)

        -- Keep aimHeading synced when not actively aiming, or steer it smoothly with mouse/right-stick X while aiming
        local lookX = PAD.GET_CONTROL_UNBOUND_NORMAL(0, INPUT_LOOK_LR)
        if math.abs(lookX) > 0.02 then
            aimHeading = (aimHeading - lookX * 220.0 * (dt or 0.016)) % 360.0
        elseif not PAD.IS_CONTROL_PRESSED(0, INPUT_AIM) and not PAD.IS_CONTROL_PRESSED(0, INPUT_ATTACK) then
            aimHeading = ENTITY.GET_ENTITY_HEADING(me)
        end

        -- When on foot and aiming/firing, steer character heading and keep weapon aimed horizontally (chest height)
        if PED.IS_PED_ON_FOOT(me) and (PAD.IS_CONTROL_PRESSED(0, INPUT_AIM) or PAD.IS_CONTROL_PRESSED(0, INPUT_ATTACK)) then
            ENTITY.SET_ENTITY_HEADING(me, aimHeading)
            local rad = math.rad(aimHeading)
            local aimTarget = chaos.vec(
                pos.x - math.sin(rad) * 25.0,
                pos.y + math.cos(rad) * 25.0,
                pos.z + 0.6
            )
            -- Prevent RAGE from pitching the gun straight down toward the top-down camera
            PED.SET_IK_TARGET(me, 1, nil, 0, aimTarget, 0, -1, -1)
        end
    end,
    stop = function()
        if cam and CAM.DOES_CAM_EXIST(cam) then
            CAM.SET_CAM_ACTIVE(cam, false)
            CAM.DESTROY_CAM(cam, false)
        end
        cam = nil
        CAM.RENDER_SCRIPT_CAMS(false, false, 0, true, false, 0)
    end,
}
