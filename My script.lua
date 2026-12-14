local _a = {}
local _b = menu.new_tab("AimBot", "rbxassetid://10734975692")
local _c = {}
local _d = _b:new_section("RageBot", "Left")

_c._minDamageBindActive = false
_c._minDamageBindLast = false
_c._lastBindNotify = 0

_c.rageEnabled = _d:new_toggle("Enable RageBot", true, function(_e)
    rage.override_enabled(_e)
end)

_c.damageHP = _d:new_slider("DamageHP", 0, 100, 85, 0, " HP", function(_f)
    if not _c._minDamageBindActive then
        rage.override_min_damage(_f)
    end
end)

_c.minDamageBind = _d:new_keybind("MinDamage Bind", "Hold", "E")

_c.minDamageValue = _d:new_slider("MinDamage Value", 0, 100, 25, 0, " HP", function(_g)
    if _c._minDamageBindActive then
        rage.override_min_damage(_g)
        rage.set_hitbox_config("head", { min_damage = _g, hitchance = 1, multipoint = false })
        rage.set_hitbox_config("chest", { min_damage = _g, hitchance = 1, multipoint = false })
        rage.set_hitbox_config("pelvis", { min_damage = _g, hitchance = 1, multipoint = false })
        notify("MinDamage", "Value: " .. _g .. " HP | Wallbang: ON", 1, false)
    end
end)

_c.hitchance = _d:new_slider("Hitchance", 1, 100, 75, 0, "%", function(_h)
    if not _c._minDamageBindActive then
        rage.override_hitchance(_h)
    end
end)

_c.forceBaim = _d:new_toggle("Force BodyAim", false, function(_i)
    if not _c._minDamageBindActive then
        rage.override_force_baim(_i)
    end
end)

_c.forceSafePoint = _d:new_toggle("Force Safe Point", true, function(_j)
    if not _c._minDamageBindActive then
        rage.override_force_safe_point(_j)
    end
end)

_c.targetSelection = _d:new_combobox("Target Selection", {
    "Highest damage",
    "Best hitchance",
    "Nearest to crosshair",
    "Lowest health"
}, "Highest damage", function(_k)
    if not _c._minDamageBindActive then
        rage.override_target_selection(_k)
    end
end)

local _l = { "head", "chest", "pelvis", "legs", "arms" }
local _m = {
    head = "Head",
    chest = "Chest",
    pelvis = "Pelvis",
    legs = "Legs",
    arms = "Arms"
}
local _n = {
    head = true,
    chest = true,
    pelvis = true,
    legs = false,
    arms = false
}

_c.priority = {}

local function _o()
    local _p = {}
    for _q, _r in ipairs(_l) do
        if _c.priority[_r] and _c.priority[_r]:get() then
            table.insert(_p, _r)
        end
    end
    if #_p == 0 then
        _p = { "head" }
    end
    rage.override_hitbox_priority(_p)
    rage.override_hitboxes(_p)
end

for _s, _t in ipairs(_l) do
    _c.priority[_t] = _d:new_toggle("Priority: " .. _m[_t], _n[_t])
end

for _u, _v in ipairs(_l) do
    _c.priority[_v]:set_callback(_o)
end

_o()

local _w = _b:new_section("AntiAim", "Left")

_c.aaEnabled = _w:new_toggle("Enable AntiAim", true)
_c.pitch = _w:new_combobox("Pitch", { "Down", "Up", "Zero", "Disabled" }, "Down")
_c.yaw = _w:new_slider("Yaw", -180, 180, 180, 0, "°")
_c.desync = _w:new_toggle("Enable Desync", true)
_c.desyncValue = _w:new_slider("Desync Value", 30, 86, 86, 0, "°")
_c.desyncSpeed = _w:new_slider("Desync Flip", 50, 1000, 150, 0, " ms", function(_x)
    _c._desyncSpeed = _x / 1000
end)
_c._desyncSpeed = 0.15
_c.jitter = _w:new_slider("Jitter", 0, 60, 25, 0, "°")
_c.jitterFrequency = _w:new_slider("Jitter Freq", 1, 20, 3, 0, " Hz")
_c.inverterBind = _w:new_keybind("Inverter", "Toggle", "F")
_c.inverterOffset = 0
_c._inverterLastState = false

local _y = { 90, 0, -90, 0 }
local _z = 0

local _A = _b:new_section("Resolver", "Right")

_c.resolverEnabled = _A:new_toggle("Enable Resolver", true, function(_B)
    rage.set_resolver_enabled(_B)
end)

_c.resolverMode = _A:new_combobox("Mode", {
    "Adaptive",
    "Brute-force",
    "Freestanding",
    "Exploit"
}, "Adaptive", function(_C)
    if _C == "Exploit" then
        rage.set_resolver_mode("Freestanding")
    else
        rage.set_resolver_mode(_C)
    end
end)

_c.resolverExploit = _A:new_toggle("Exploit ByPass", true)

_c.resolverMissLimit = _A:new_slider("Miss Limit", 1, 8, 2, 0, "", function(_D)
    rage.set_resolver_miss_limit(_D)
end)

_c.resolverBaimAfter = _A:new_slider("Baim After Misses", 1, 8, 2, 0, "", function(_E)
    rage.set_resolver_baim_after_misses(_E)
end)

rage.set_resolver_miss_limit(2)
rage.set_resolver_baim_after_misses(2)

local _F = {}
local _G = { 58, -58, 86, -86, 30, -30, 0, 45, -45, 70, -70, 15, -15 }

local function _H(_I)
    if not _F[_I] then
        _F[_I] = { misses = 0, stage = 1 }
    end
    return _F[_I]
end

local _J = _b:new_section("AutoStop", "Right")

_c.autoStop = _J:new_toggle("Enable AutoStop", true)
_c.autoStopMode = _J:new_combobox("Mode", { "Always", "Smart", "Legit" }, "Smart")
_c.autoStopHC = _J:new_slider("Smart Min Hitchance", 1, 100, 60, 0, "%")

local _K = {
    stopping = false,
    orig_speed = 21,
    hold_until = 0
}

local function _L()
    local _M = entity.get_local_player()
    if not _M or not _M.Character then
        return nil
    end
    return _M.Character:FindFirstChildOfClass("Humanoid")
end

local function _N()
    if not _K.stopping then
        return
    end
    local _O = _L()
    if _O then
        _O.WalkSpeed = _K.orig_speed
    end
    _K.stopping = false
end

local function _P()
    if not _c.autoStop:get() then
        _N()
        return
    end

    local _Q, _R = pcall(function()
        return client.get_server_info()
    end)

    if _Q and _R and _R.nospread then
        _N()
        return
    end

    local _S = _L()
    if not _S or _S.Health <= 0 then
        _K.stopping = false
        return
    end

    local _T = rage.get_target()
    local _U = false

    if _T then
        local _V = _c.autoStopMode:get()
        if _V == "Always" then
            _U = true
        elseif _V == "Smart" then
            if _K.stopping then
                _U = true
            else
                local _W = _T.hitchance or 100
                _U = _W < _c.autoStopHC:get()
            end
        elseif _V == "Legit" then
            _U = input.is_mouse_down(1)
        end
    end

    local _X = globals.realtime()

    if _U then
        if not _K.stopping then
            _K.orig_speed = _S.WalkSpeed
            _K.stopping = true
        end
        _S.WalkSpeed = 0
        _K.hold_until = _X + 0.15
    else
        if _K.stopping and _X > _K.hold_until then
            _N()
        end
    end
end

local _Y = _b:new_section("Profiles", "Right")

local function _Z(_ba)
    ui.set(_c.rageEnabled, _ba.rage_enabled)
    ui.set(_c.damageHP, _ba.damage_hp)
    ui.set(_c.minDamageValue, _ba.min_damage)
    ui.set(_c.hitchance, _ba.hitchance)
    ui.set(_c.forceBaim, _ba.force_baim)
    ui.set(_c.forceSafePoint, _ba.force_safe_point)

    for _bb, _bc in ipairs(_l) do
        ui.set(_c.priority[_bc], _ba.priority[_bc] or false)
    end

    _o()

    rage.override_min_damage(_ba.damage_hp)
    rage.override_hitchance(_ba.hitchance)
    rage.override_force_safe_point(_ba.force_safe_point)
    rage.override_force_baim(_ba.force_baim)
    rage.override_target_selection(_ba.target_selection)
    rage.override_hitboxes(_ba.hitboxes)
    rage.override_hitbox_priority(_ba.hitboxes)

    if _ba.hitbox_configs then
        for _bd, _be in pairs(_ba.hitbox_configs) do
            rage.set_hitbox_config(_bd, _be)
        end
    end

    rage.set_resolver_enabled(true)
    ui.set(_c.resolverEnabled, true)
    ui.set(_c.resolverMode, _ba.resolver_ui_mode or _ba.resolver_mode)
    rage.set_resolver_mode(_ba.resolver_mode)
    ui.set(_c.resolverExploit, _ba.resolver_exploit)
    ui.set(_c.pitch, _ba.pitch)
    ui.set(_c.yaw, _ba.yaw)
    ui.set(_c.desync, _ba.desync)
    ui.set(_c.desyncValue, _ba.desync_value)
    ui.set(_c.desyncSpeed, _ba.desync_speed)
    ui.set(_c.jitter, _ba.jitter)

    _c.inverterOffset = _ba.inverter_offset or 0
    _z = 0

    notify("Profile", _ba.name .. " loaded", 2, true)
end

_Y:new_button("NoSpread", function()
    _Z({
        name = "NoSpread",
        rage_enabled = true,
        damage_hp = 30,
        min_damage = 25,
        hitchance = 100,
        force_baim = false,
        force_safe_point = false,
        target_selection = "Best hitchance",
        priority = { head = true, chest = false, pelvis = false, legs = false, arms = false },
        hitboxes = { "head" },
        hitbox_configs = {
            head = { min_damage = 25, hitchance = 100, multipoint = true }
        },
        resolver_mode = "Freestanding",
        resolver_ui_mode = "Exploit",
        resolver_exploit = true,
        pitch = "Down",
        yaw = 180,
        desync = true,
        desync_value = 86,
        desync_speed = 100,
        jitter = 25
    })
end)

_Y:new_button("Default", function()
    _Z({
        name = "Default",
        rage_enabled = true,
        damage_hp = 89,
        min_damage = 35,
        hitchance = 75,
        force_baim = false,
        force_safe_point = true,
        target_selection = "Highest damage",
        priority = { head = true, chest = true, pelvis = true, legs = false, arms = false },
        hitboxes = { "head", "chest", "pelvis" },
        hitbox_configs = {
            head = { min_damage = 85, hitchance = 75, multipoint = true },
            chest = { min_damage = 85, hitchance = 75, multipoint = true },
            pelvis = { min_damage = 85, hitchance = 75, multipoint = true }
        },
        resolver_mode = "Adaptive",
        resolver_ui_mode = "Adaptive",
        resolver_exploit = true,
        pitch = "Zero",
        yaw = 180,
        desync = true,
        desync_value = 86,
        desync_speed = 150,
        jitter = 15
    })
end)

_Y:new_button("iqHvH", function()
    _Z({
        name = "iqHvH",
        rage_enabled = true,
        damage_hp = 100,
        min_damage = 50,
        hitchance = 60,
        force_baim = false,
        force_safe_point = false,
        target_selection = "Highest damage",
        priority = { head = true, chest = true, pelvis = true, legs = true, arms = true },
        hitboxes = { "head", "chest", "pelvis", "legs", "arms" },
        hitbox_configs = {
            head = { min_damage = 100, hitchance = 60, multipoint = true },
            chest = { min_damage = 100, hitchance = 60, multipoint = true },
            pelvis = { min_damage = 100, hitchance = 60, multipoint = true },
            legs = { min_damage = 100, hitchance = 60, multipoint = true },
            arms = { min_damage = 100, hitchance = 60, multipoint = true }
        },
        resolver_mode = "Freestanding",
        resolver_ui_mode = "Exploit",
        resolver_exploit = true,
        pitch = "Down",
        yaw = 180,
        desync = true,
        desync_value = 86,
        desync_speed = 80,
        jitter = 30
    })
end)

_Y:new_button("DefaultV2", function()
    _Z({
        name = "DefaultV2",
        rage_enabled = true,
        damage_hp = 60,
        min_damage = 25,
        hitchance = 50,
        force_baim = false,
        force_safe_point = true,
        target_selection = "Best hitchance",
        priority = { head = true, chest = true, pelvis = false, legs = false, arms = false },
        hitboxes = { "head", "chest" },
        hitbox_configs = {
            head = { min_damage = 60, hitchance = 50, multipoint = true },
            chest = { min_damage = 60, hitchance = 50, multipoint = true }
        },
        resolver_mode = "Adaptive",
        resolver_ui_mode = "Adaptive",
        resolver_exploit = true,
        pitch = "Zero",
        yaw = 90,
        desync = true,
        desync_value = 60,
        desync_speed = 300,
        jitter = 10
    })
end)

task.spawn(function()
    local _bf = true
    while true do
        local _bg = _c._desyncSpeed or 0.15
        local _bh = _bg * (0.95 + math.random() * 0.10)
        task.wait(_bh)

        if _c.desync:get() and _c.aaEnabled:get() then
            local _bi = _c.desyncValue:get()
            if _bf then
                aa.override_desync(_bi, -_bi)
            else
                aa.override_desync(-_bi, _bi)
            end
            _bf = not _bf
        end
    end
end)

local function _bj(_bk)
    _bk = _bk % 360
    if _bk > 180 then
        _bk = _bk - 360
    end
    return _bk
end

events.on_tick(function(_bl)
    _P()

    local _bm = _c.minDamageBind:get()
    if _bm ~= _c._minDamageBindLast then
        _c._minDamageBindLast = _bm
        _c._minDamageBindActive = _bm

        if _bm then
            local _bn = _c.minDamageValue:get()

            rage.override_min_damage(_bn)
            rage.override_force_safe_point(false)
            rage.override_force_baim(false)
            rage.override_hitchance(1)
            rage.override_hitbox_priority({ "head", "chest", "pelvis", "legs", "arms" })
            rage.override_hitboxes({ "head", "chest", "pelvis", "legs", "arms" })

            rage.set_hitbox_config("head", { min_damage = _bn, hitchance = 1, multipoint = false })
            rage.set_hitbox_config("chest", { min_damage = _bn, hitchance = 1, multipoint = false })
            rage.set_hitbox_config("pelvis", { min_damage = _bn, hitchance = 1, multipoint = false })

            _c._lastBindNotify = globals.realtime()
            notify("MinDamage", "BIND ACTIVE | " .. _bn .. " HP | WALLBANG: ON", 2, true)
        else
            rage.override_min_damage(_c.damageHP:get())
            rage.override_hitchance(_c.hitchance:get())
            rage.override_force_safe_point(_c.forceSafePoint:get())
            rage.override_force_baim(_c.forceBaim:get())
            _o()

            notify("MinDamage", "Bind released | Normal mode | " .. _c.damageHP:get() .. " HP", 1, false)
        end
    end

    if _c._minDamageBindActive then
        local _bo = globals.realtime()
        if _bo - _c._lastBindNotify > 3 then
            _c._lastBindNotify = _bo
            notify("MinDamage", "ACTIVE | " .. _c.minDamageValue:get() .. " HP | WALLBANG: ON", 1, false)
        end
    end

    local _bp = _c.inverterBind:get()
    if _bp ~= _c._inverterLastState then
        _c._inverterLastState = _bp
        _z = (_z % 4) + 1
        _c.inverterOffset = _y[_z]
        notify("Inverter", "Offset: " .. _c.inverterOffset .. "°", 1, false)
    end

    if not _c.aaEnabled:get() then
        aa.reset()
        return
    end

    aa.override_pitch(_c.pitch:get())

    local _bq = _bj(_c.yaw:get() + _c.inverterOffset)
    aa.override_yaw(_bq, "camera")

    if _c.desync:get() then
        aa.override_body_yaw(true)
        local _br = _c.desyncValue:get()
        aa.override_desync_limits(_br, _br)
    else
        aa.override_body_yaw(false)
    end

    local _bs = _c.jitter:get()
    if _bs and _bs > 0 then
        local _bt = _c.jitterFrequency:get()
        aa.override_yaw_modifier(function(_bu, _bv)
            return math.sin(globals.curtime() * _bt) * _bs
        end)
    else
        aa.override_yaw_modifier("Disabled")
    end
end)

client.set_event_callback("aim_miss", function(_bw)
    if not _c.resolverEnabled:get() then
        return
    end

    local _bx = _bw.target
    if not _bx then
        return
    end

    local _by = _H(_bx)
    local _bz = _c.resolverMode:get()

    if _bw.reason == "resolver" or _bw.reason == "spread" or _bw.reason == "occlusion" then
        _by.misses = _by.misses + 1
        _by.stage = (_by.stage % #_G) + 1

        local _bA = _a[_bw.id]
        if _bA and (_bz == "Brute-force" or _bz == "Exploit") then
            pcall(function()
                plist.set(_bA, "Force body yaw", true)
                plist.set(_bA, "Override yaw offset", _G[_by.stage])
            end)
        end

        if _c.resolverExploit:get() and _by.misses >= _c.resolverBaimAfter:get() then
            pcall(function()
                aa.force_teleport()
            end)
            pcall(function()
                rage.shift_ticks()
            end)
            _by.misses = 0
        end
    end
end)

client.set_event_callback("aim_hit", function(_bB)
    if _bB.id then
        _a[_bB.id] = nil
    end
    if _bB.target then
        _F[_bB.target] = nil
    end
end)

client.set_event_callback("aim_fire", function(_bC)
    if _bC.id and _bC.player then
        _a[_bC.id] = _bC.player
    end

    if _c.autoStop:get() then
        local _bD = _L()
        if _bD then
            if not _K.stopping then
                _K.orig_speed = _bD.WalkSpeed
                _K.stopping = true
            end
            _bD.WalkSpeed = 0
            _K.hold_until = globals.realtime() + 0.15
        end
    end
end)

local _bE = menu.new_tab("ClanTag", "rbxassetid://10734975692")
local _bF = _bE:new_section("ClanTag", "Left")

local _bG = true
local _bH = "flash"
local _bI = 0.25

local _bJ = {
    iq_frames = {
        "i", "iq", "iq.", "iq.l", "iq.lu", "iq.lua", "iq.lua", "iq.lu", "iq.l", "iq.", "iq", "i", ""
    },
    iqm_frames = {
        "i", "iq", "iqm", "iqm0", "iqm0v", "iqm0v3", "iqm0v3m", "iqm0v3m3",
        "iqm0v3m3n", "iqm0v3m3nt", "iqm0v3m3nt", "iqm0v3m3n", "iqm0v3m3",
        "iqm0v3m", "iqm0v3", "iqm0v", "iqm0", "iqm", "iq", "i", ""
    },
    flash = {
        "IQ.LUA", "iq.lua", "Iq.Lua", "iq.lua", "IQ.lua", "iq.LUA", ""
    },
    pulse = {
        "iq", "iq.", "iq.l", "iq.lu", "iq.lua", ".lua", "lua", "ua", "a", ""
    },
    glitch = {
        "iq.lua", "1q.lua", "iq,lua", "iq.lua", "iq|lua", "iq.lu4", "iq.lu@", "iq.lua", ""
    }
}

local _bK = {
    "static",
    "marquee",
    "typewriter",
    "iq_frames",
    "iqm_frames",
    "flash",
    "pulse",
    "glitch"
}

local function _bL()
    if not _bG then
        clantag.reset()
        return
    end

    if _bJ[_bH] then
        clantag.set_frames(_bJ[_bH], _bI)
    else
        clantag.set("iq.lua", _bH, _bI)
    end
end

_bF:new_toggle("Enable ClanTag", true, function(_bM)
    _bG = _bM
    _bL()
end)

_bF:new_combobox("Style", _bK, "flash", function(_bN)
    _bH = _bN
    _bL()
end)

_bF:new_slider("Speed", 5, 200, 25, 0, "%", function(_bO)
    _bI = _bO / 100
    _bL()
end)

task.spawn(function()
    task.wait(1)
    _bL()
end)

client.set_event_callback("shutdown", function()
    _N()
    aa.reset()
    rage.reset()
    clantag.reset()
end)
