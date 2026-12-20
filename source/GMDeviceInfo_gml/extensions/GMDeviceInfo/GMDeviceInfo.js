// GMDeviceInfo for HTML5 (hand written; extgen makes no web code).
//
// The generated GML wrappers call the same __EXT_NATIVE__* functions as on native platforms, with the same buffer
// protocol (on HTML5, buffer_get_address() gives the buffer's ArrayBuffer): struct results are written at offset 0
// of the return buffer, callbacks are queued as packets and handed over by __EXT_NATIVE__GMDeviceInfo_invocation_handler,
// which ExtensionCore polls every frame. See src/native/di_core.cpp for the reference behaviour.
//
// What browsers give: Battery Status API (Chrome, Edge, Opera; not Firefox / Safari), Compute Pressure API "cpu"
// (Chrome 125+, as the thermal state), navigator.deviceMemory and performance.memory (Chrome), User-Agent Client
// Hints, CSS env(safe-area-inset-*). Everything else answers "unknown".
(function () {
    "use strict";

    var VERSION = "1.1.0";
    // codec ids: the order of the structs in spec.gmidl (= __GMDeviceInfo_get_decoders)
    var CODEC_BATTERY = 0, CODEC_THERMAL = 1, CODEC_MEMORY_EVENT = 3, CODEC_POWER = 6;
    var GM_ARRAY = 254, GM_TYPED_STRUCT = 249;

    var S = {
        battery: null,         // BatteryManager once navigator.getBattery() resolved
        batteryAsked: false,
        pressure: null,        // last PressureObserver state: "nominal" | "fair" | "serious" | "critical"
        pressureObserver: null,
        pressureAsked: false,
        hints: null,           // high-entropy User-Agent Client Hints
        cb: { battery: null, thermal: null, memory: null, power: null },  // 8-byte handles (Uint8Array)
        last: { battery: null, thermal: null, power: null },
        sim: { battery: null, thermal: -1, memory: -1, power: null },
        queue: [],             // Uint8Array packets
        device: null
    };

    // ---------------------------------------------------------------------------------------------------------------
    // Byte writer (little endian, like every GameMaker buffer)
    // ---------------------------------------------------------------------------------------------------------------
    function Writer() { this.bytes = []; }
    Writer.prototype.u8 = function (v) { this.bytes.push(v & 255); return this; };
    Writer.prototype.u16 = function (v) { this.bytes.push(v & 255, (v >> 8) & 255); return this; };
    Writer.prototype.u32 = function (v) { this.bytes.push(v & 255, (v >>> 8) & 255, (v >>> 16) & 255, (v >>> 24) & 255); return this; };
    Writer.prototype.s32 = function (v) { return this.u32(v | 0); };
    Writer.prototype.bool = function (v) { return this.u8(v ? 1 : 0); };
    Writer.prototype.f64 = function (v) {
        var dv = new DataView(new ArrayBuffer(8));
        dv.setFloat64(0, v, true);
        for (var i = 0; i < 8; i++) this.bytes.push(dv.getUint8(i));
        return this;
    };
    Writer.prototype.str = function (s) {
        var b = new TextEncoder().encode(String(s));
        this.u32(b.length);
        for (var i = 0; i < b.length; i++) this.bytes.push(b[i]);
        return this.u8(0);
    };
    Writer.prototype.raw = function (arr) { for (var i = 0; i < arr.length; i++) this.bytes.push(arr[i]); return this; };
    Writer.prototype.into = function (ab) {
        if (!(ab instanceof ArrayBuffer) || ab.byteLength < this.bytes.length) return false;
        new Uint8Array(ab).set(this.bytes, 0);
        return true;
    };

    // ---------------------------------------------------------------------------------------------------------------
    // Struct encoders (field order of spec.gmidl)
    // ---------------------------------------------------------------------------------------------------------------
    function writeBattery(w, b) {
        w.bool(b.supported).f64(b.level).s32(b.state).s32(b.source).bool(b.plugged).bool(b.low_power_mode)
            .bool(b.low_power_mode_supported).f64(b.seconds_to_empty).f64(b.seconds_to_full).f64(b.temperature)
            .bool(b.has_temperature).bool(b.simulated);
    }
    function writeThermal(w, t) {
        w.bool(t.supported).s32(t.state).s32(t.platform_status).f64(t.headroom).f64(t.temperature).bool(t.has_temperature).bool(t.simulated);
    }
    function writeMemory(w, m) {
        w.f64(m.total).f64(m.available).f64(m.app_used).f64(m.app_available).s32(m.pressure).bool(m.low_memory).bool(m.low_ram_device);
    }
    function writeMemoryEvent(w, e) {
        w.s32(e.pressure).str(e.source).s32(e.platform_level).f64(e.available).f64(e.app_used).bool(e.simulated);
    }
    function writeDevice(w, d) {
        w.str(d.model).str(d.manufacturer).str(d.os_name).str(d.os_version).s32(d.api_level).str(d.browser).s32(d.cpu_cores)
            .str(d.cpu_arch).str(d.cpu_name).f64(d.total_memory).s32(d.form_factor).bool(d.is_emulator).bool(d.has_battery);
    }
    function writeSafeArea(w, s) {
        w.bool(s.supported).f64(s.left).f64(s.top).f64(s.right).f64(s.bottom).f64(s.width).f64(s.height);
    }
    function writePower(w, p) {
        w.bool(p.power_saver_supported).bool(p.power_saver).s32(p.game_mode).bool(p.game_state_supported)
            .bool(p.perf_hint_supported).bool(p.perf_session_active).f64(p.perf_preferred_rate_us).bool(p.simulated);
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Callbacks: packets for ExtensionCore's dispatcher
    // ---------------------------------------------------------------------------------------------------------------
    function readHandle(ab, len) {
        if (!(ab instanceof ArrayBuffer) || ab.byteLength < 8) return null;
        return new Uint8Array(ab.slice(0, 8));
    }
    function call(handle, codec, writeFn, value) {
        if (!handle) return;
        var w = new Writer();
        w.raw(handle).u8(1);                       // Execute
        w.u8(GM_ARRAY).u16(1);                     // one argument
        w.u8(GM_TYPED_STRUCT).u32(codec);
        writeFn(w, value);
        S.queue.push(w.bytes);
    }
    function release(handle) {
        if (!handle) return;
        var w = new Writer();
        w.raw(handle).u8(2);                       // Release
        S.queue.push(w.bytes);
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Readings
    // ---------------------------------------------------------------------------------------------------------------
    function startBattery() {
        if (S.batteryAsked) return;
        S.batteryAsked = true;
        try {
            if (typeof navigator.getBattery !== "function") return;
            navigator.getBattery().then(function (bm) {
                S.battery = bm;
                var changed = function () { deliverBattery(false); };
                bm.addEventListener("levelchange", changed);
                bm.addEventListener("chargingchange", changed);
                bm.addEventListener("chargingtimechange", changed);
                bm.addEventListener("dischargingtimechange", changed);
                deliverBattery(false);
            }, function () { });
        } catch (e) { }
    }

    function startPressure() {
        if (S.pressureAsked) return;
        S.pressureAsked = true;
        try {
            if (typeof window.PressureObserver !== "function") return;
            var po = new window.PressureObserver(function (records) {
                if (!records || !records.length) return;
                S.pressure = records[records.length - 1].state;
                deliverThermal(false);
            });
            var p = po.observe("cpu", { sampleInterval: 1000 });
            if (p && typeof p.then === "function") p.then(function () { S.pressureObserver = po; }, function () { S.pressureAsked = true; });
            else S.pressureObserver = po;
        } catch (e) { }
    }

    function startHints() {
        try {
            var uad = navigator.userAgentData;
            if (uad && typeof uad.getHighEntropyValues === "function")
                uad.getHighEntropyValues(["architecture", "bitness", "model", "platformVersion", "fullVersionList"]).then(function (h) {
                    S.hints = h;
                    S.device = null; // read again with the hints
                }, function () { });
        } catch (e) { }
    }

    function realBattery() {
        var b = { supported: false, level: -1, state: 0, source: 0, plugged: false, low_power_mode: false, low_power_mode_supported: false,
                  seconds_to_empty: -1, seconds_to_full: -1, temperature: 0, has_temperature: false, simulated: false };
        var bm = S.battery;
        if (!bm) return b;
        b.supported = true;
        b.level = typeof bm.level === "number" ? Math.max(0, Math.min(1, bm.level)) : -1;
        if (bm.charging) {
            // Chrome reports a desktop without a battery as charging at 100 % with chargingTime 0
            b.state = (b.level >= 1 && bm.chargingTime === 0) ? 3 : 2;
            b.plugged = true;
            if (b.state === 2 && isFinite(bm.chargingTime) && bm.chargingTime > 0) b.seconds_to_full = bm.chargingTime;
        } else {
            b.state = 1;
            b.source = 1;
            if (isFinite(bm.dischargingTime) && bm.dischargingTime > 0) b.seconds_to_empty = bm.dischargingTime;
        }
        return b;
    }
    function batteryNow() { return S.sim.battery ? S.sim.battery : realBattery(); }

    var PRESSURE_STATES = { nominal: 0, fair: 1, serious: 2, critical: 3 };
    function thermalNow() {
        var t = { supported: false, state: -1, platform_status: -1, headroom: -1, temperature: 0, has_temperature: false, simulated: false };
        if (S.pressure && PRESSURE_STATES.hasOwnProperty(S.pressure)) {
            t.supported = true;
            t.state = t.platform_status = PRESSURE_STATES[S.pressure];
        }
        if (S.sim.thermal >= 0) {
            t.state = t.platform_status = S.sim.thermal;
            t.simulated = true;
        }
        return t;
    }

    function memoryNow() {
        var m = { total: -1, available: -1, app_used: -1, app_available: -1, pressure: -1, low_memory: false, low_ram_device: false };
        if (typeof navigator.deviceMemory === "number") m.total = navigator.deviceMemory * 1073741824;
        var pm = (typeof performance !== "undefined") ? performance.memory : undefined;
        if (pm && typeof pm.usedJSHeapSize === "number") {
            m.app_used = pm.usedJSHeapSize;
            if (typeof pm.jsHeapSizeLimit === "number") m.app_available = Math.max(0, pm.jsHeapSizeLimit - pm.usedJSHeapSize);
        }
        if (S.sim.memory >= 0) {
            m.pressure = S.sim.memory;
            m.low_memory = S.sim.memory === 2;
        }
        return m;
    }

    function uaParse() {
        var ua = navigator.userAgent || "";
        var os = "", ver = "", browser = "", m;
        if ((m = ua.match(/Windows NT ([\d.]+)/))) { os = "Windows"; ver = m[1]; }
        else if ((m = ua.match(/Android ([\d.]+)/))) { os = "Android"; ver = m[1]; }
        else if ((m = ua.match(/(iPhone|iPad|iPod).*? OS ([\d_]+)/))) { os = m[1] === "iPad" ? "iPadOS" : "iOS"; ver = m[2].replace(/_/g, "."); }
        else if ((m = ua.match(/Mac OS X ([\d_.]+)/))) { os = (navigator.maxTouchPoints > 1) ? "iPadOS" : "macOS"; ver = m[1].replace(/_/g, "."); }
        else if (/CrOS/.test(ua)) os = "ChromeOS";
        else if (/Linux/.test(ua)) os = "Linux";
        if ((m = ua.match(/Edg\/([\d]+)/))) browser = "Edge " + m[1];
        else if ((m = ua.match(/OPR\/([\d]+)/))) browser = "Opera " + m[1];
        else if ((m = ua.match(/Firefox\/([\d.]+)/))) browser = "Firefox " + m[1];
        else if ((m = ua.match(/(?:Chrome|CriOS)\/([\d]+)/))) browser = "Chrome " + m[1];
        else if ((m = ua.match(/Version\/([\d.]+).*Safari/))) browser = "Safari " + m[1];
        return { os: os, ver: ver, browser: browser };
    }

    function deviceNow() {
        if (S.device) return S.device;
        var p = uaParse();
        var uad = navigator.userAgentData, h = S.hints;
        var d = { model: "", manufacturer: "", os_name: p.os, os_version: p.ver, api_level: 0, browser: p.browser,
                  cpu_cores: navigator.hardwareConcurrency || -1, cpu_arch: "", cpu_name: "", total_memory: -1,
                  form_factor: 0, is_emulator: false, has_battery: false };
        if (uad && uad.platform) d.os_name = uad.platform === "macOS" && navigator.maxTouchPoints > 1 ? "iPadOS" : uad.platform;
        if (h) {
            if (h.model) d.model = h.model;
            if (h.platformVersion && d.os_name !== "Windows") d.os_version = h.platformVersion;
            if (h.platformVersion && d.os_name === "Windows") {
                // Client Hints: platformVersion 13+ = Windows 11, 1..10 = Windows 10
                var major = parseInt(h.platformVersion, 10);
                d.os_version = (major >= 13 ? "11" : (major > 0 ? "10" : d.os_version)) + " (" + h.platformVersion + ")";
            }
            if (h.architecture) d.cpu_arch = h.architecture === "x86" ? (h.bitness === "64" ? "x86_64" : "x86") : (h.architecture === "arm" ? (h.bitness === "64" ? "arm64" : "armv7") : h.architecture);
        }
        if (typeof navigator.deviceMemory === "number") d.total_memory = navigator.deviceMemory * 1073741824;
        var mobile = uad ? !!uad.mobile : /Mobi|Android|iPhone|iPad/.test(navigator.userAgent || "");
        var small = Math.min(screen.width || 0, screen.height || 0);
        if (mobile || d.os_name === "Android" || d.os_name === "iOS" || d.os_name === "iPadOS")
            d.form_factor = (d.os_name === "iPadOS" || small >= 600) ? 2 : 1;
        else d.form_factor = 3;
        var b = realBattery();
        d.has_battery = b.supported && b.state !== 3;
        if (d.form_factor === 3 && d.has_battery) d.form_factor = 4;
        if (S.battery) S.device = d; // battery known: final answer (until the hints arrive)
        return d;
    }

    function safeAreaNow() {
        var s = { supported: false, left: 0, top: 0, right: 0, bottom: 0, width: 0, height: 0 };
        var canvas = document.getElementById("canvas") || document.querySelector("canvas");
        if (canvas) { s.width = canvas.width; s.height = canvas.height; }
        try {
            if (!(window.CSS && CSS.supports && CSS.supports("padding-top: env(safe-area-inset-top)"))) return s;
            var probe = document.getElementById("__gmdi_safe");
            if (!probe) {
                probe = document.createElement("div");
                probe.id = "__gmdi_safe";
                probe.style.cssText = "position:fixed;left:0;top:0;width:0;height:0;visibility:hidden;pointer-events:none;" +
                    "padding:env(safe-area-inset-top) env(safe-area-inset-right) env(safe-area-inset-bottom) env(safe-area-inset-left)";
                document.body.appendChild(probe);
            }
            var cs = getComputedStyle(probe);
            var k = (canvas && canvas.clientWidth > 0) ? canvas.width / canvas.clientWidth : (window.devicePixelRatio || 1);
            s.supported = true;
            s.left = (parseFloat(cs.paddingLeft) || 0) * k;
            s.top = (parseFloat(cs.paddingTop) || 0) * k;
            s.right = (parseFloat(cs.paddingRight) || 0) * k;
            s.bottom = (parseFloat(cs.paddingBottom) || 0) * k;
        } catch (e) { }
        return s;
    }

    function pct(l) { return l < 0 ? -1 : Math.round(l * 100); }
    function batteryDiffers(a, b) {
        return a.supported !== b.supported || a.state !== b.state || a.source !== b.source || a.plugged !== b.plugged ||
            a.low_power_mode !== b.low_power_mode || a.simulated !== b.simulated || Math.abs(pct(a.level) - pct(b.level)) >= 1;
    }
    function thermalDiffers(a, b) { return a.supported !== b.supported || a.state !== b.state || a.simulated !== b.simulated; }

    function deliverBattery(force) {
        if (!S.cb.battery) return;
        var b = batteryNow();
        if (!force && (!S.last.battery || !batteryDiffers(b, S.last.battery))) return;
        S.last.battery = b;
        call(S.cb.battery, CODEC_BATTERY, writeBattery, b);
    }
    // Browsers tell a page nothing about power saving, game modes or performance hints: only simulated values,
    // or a simulated battery's low power mode
    function powerNow() {
        var p = { power_saver_supported: false, power_saver: false, game_mode: -1, game_state_supported: false,
                  perf_hint_supported: false, perf_session_active: false, perf_preferred_rate_us: -1, simulated: false };
        if (S.sim.battery) { p.power_saver_supported = true; p.power_saver = !!S.sim.battery.low_power_mode; }
        if (S.sim.power) {
            p.power_saver_supported = true;
            p.power_saver = S.sim.power.power_saver;
            p.game_mode = S.sim.power.game_mode;
            p.simulated = true;
        }
        return p;
    }
    function powerDiffers(a, b) {
        return a.power_saver_supported !== b.power_saver_supported || a.power_saver !== b.power_saver ||
            a.game_mode !== b.game_mode || a.simulated !== b.simulated;
    }
    function deliverPower(force) {
        if (!S.cb.power) return;
        var p = powerNow();
        if (!force && (!S.last.power || !powerDiffers(p, S.last.power))) return;
        S.last.power = p;
        call(S.cb.power, CODEC_POWER, writePower, p);
    }
    function deliverThermal(force) {
        if (!S.cb.thermal) return;
        var t = thermalNow();
        if (!force && (!S.last.thermal || !thermalDiffers(t, S.last.thermal))) return;
        S.last.thermal = t;
        call(S.cb.thermal, CODEC_THERMAL, writeThermal, t);
    }

    // ---------------------------------------------------------------------------------------------------------------
    // Exports (the externalName of every function in GMDeviceInfo.yy)
    // ---------------------------------------------------------------------------------------------------------------
    function ret(ab, writeFn, value) {
        var w = new Writer();
        writeFn(w, value);
        w.into(ab);
        return 0;
    }

    var X = {};
    X.__EXT_NATIVE__device_info_get_battery = function (ab, len) { startBattery(); return ret(ab, writeBattery, batteryNow()); };
    X.__EXT_NATIVE__device_info_get_thermal = function (ab, len) { startPressure(); return ret(ab, writeThermal, thermalNow()); };
    X.__EXT_NATIVE__device_info_get_memory = function (ab, len) { return ret(ab, writeMemory, memoryNow()); };
    X.__EXT_NATIVE__device_info_get_device = function (ab, len) { return ret(ab, writeDevice, deviceNow()); };
    X.__EXT_NATIVE__device_info_get_safe_area = function (ab, len) { return ret(ab, writeSafeArea, safeAreaNow()); };
    X.__EXT_NATIVE__device_info_get_power = function (ab, len) { return ret(ab, writePower, powerNow()); };

    X.__EXT_NATIVE__device_info_battery_level = function () { startBattery(); return batteryNow().level; };
    X.__EXT_NATIVE__device_info_battery_state = function () { startBattery(); return batteryNow().state; };
    X.__EXT_NATIVE__device_info_low_power_mode = function () { return batteryNow().low_power_mode ? 1 : 0; };
    X.__EXT_NATIVE__device_info_thermal_state = function () { startPressure(); return thermalNow().state; };
    X.__EXT_NATIVE__device_info_memory_pressure = function () { return memoryNow().pressure; };
    X.__EXT_NATIVE__device_info_memory_available = function () { return memoryNow().available; };
    X.__EXT_NATIVE__device_info_power_saver = function () { return powerNow().power_saver ? 1 : 0; };
    X.__EXT_NATIVE__device_info_game_mode = function () { return powerNow().game_mode; };
    X.__EXT_NATIVE__device_info_thermal_headroom = function (forecast) { return -1; };

    // Performance hints and game state: Android only. Same argument checks, then Unsupported (-1)
    function validTimeUs(us) { return us >= 100 && us <= 1000000; }
    X.__EXT_NATIVE__device_info_perf_session_create = function (us) { return validTimeUs(us) ? -1 : -2; };
    X.__EXT_NATIVE__device_info_perf_report_work = function (us) { return (us > 0 && us <= 60000000) ? -1 : -2; };
    X.__EXT_NATIVE__device_info_perf_update_target = function (us) { return validTimeUs(us) ? -1 : -2; };
    X.__EXT_NATIVE__device_info_perf_session_close = function () { return -3; };
    X.__EXT_NATIVE__device_info_set_game_state = function (loading, mode) {
        return (mode >= 0 && mode <= 4 && (mode | 0) === mode) ? -1 : -2;
    };

    X.__EXT_NATIVE__device_info_battery_listen = function (ab, len) {
        var h = readHandle(ab, len);
        if (!h) return -2;
        release(S.cb.battery);
        S.cb.battery = h;
        S.last.battery = null;
        startBattery();
        deliverBattery(true);
        return (typeof navigator.getBattery === "function") ? 0 : -1;
    };
    X.__EXT_NATIVE__device_info_battery_unlisten = function () { release(S.cb.battery); S.cb.battery = null; S.last.battery = null; return 0; };

    X.__EXT_NATIVE__device_info_thermal_listen = function (ab, len) {
        var h = readHandle(ab, len);
        if (!h) return -2;
        release(S.cb.thermal);
        S.cb.thermal = h;
        S.last.thermal = null;
        startPressure();
        deliverThermal(true);
        return (typeof window.PressureObserver === "function") ? 0 : -1;
    };
    X.__EXT_NATIVE__device_info_thermal_unlisten = function () { release(S.cb.thermal); S.cb.thermal = null; S.last.thermal = null; return 0; };

    X.__EXT_NATIVE__device_info_memory_listen = function (ab, len) {
        var h = readHandle(ab, len);
        if (!h) return -2;
        release(S.cb.memory);
        S.cb.memory = h;
        return -1; // browsers send no memory warnings: only simulated events arrive
    };
    X.__EXT_NATIVE__device_info_memory_unlisten = function () { release(S.cb.memory); S.cb.memory = null; return 0; };

    X.__EXT_NATIVE__device_info_power_listen = function (ab, len) {
        var h = readHandle(ab, len);
        if (!h) return -2;
        release(S.cb.power);
        S.cb.power = h;
        S.last.power = null;
        deliverPower(true);
        return -1; // browsers report no power saver or game mode changes: only simulated ones arrive
    };
    X.__EXT_NATIVE__device_info_power_unlisten = function () { release(S.cb.power); S.cb.power = null; S.last.power = null; return 0; };

    X.__EXT_NATIVE__device_info_set_poll_interval = function (s) { return (s >= 0.25 && s <= 60) ? 0 : -2; };

    X.__EXT_NATIVE__device_info_simulate_battery = function (level, state, lpm) {
        if (!(level >= 0 && level <= 1) || !(state >= 0 && state <= 5) || (state | 0) !== state) return -2;
        var plugged = state === 2 || state === 3 || state === 4 || state === 5;
        S.sim.battery = { supported: true, level: level, state: state, source: state === 1 ? 1 : (plugged ? 2 : 0), plugged: plugged,
                          low_power_mode: !!lpm, low_power_mode_supported: true, seconds_to_empty: -1, seconds_to_full: -1,
                          temperature: 0, has_temperature: false, simulated: true };
        deliverBattery(true);
        deliverPower(false); // the power saver follows the simulated battery's low power mode
        return 0;
    };
    X.__EXT_NATIVE__device_info_simulate_power = function (saver, mode) {
        if (!(mode >= -1 && mode <= 4) || (mode | 0) !== mode) return -2;
        S.sim.power = { power_saver: !!saver, game_mode: mode };
        deliverPower(true);
        return 0;
    };
    X.__EXT_NATIVE__device_info_simulate_thermal = function (state) {
        if (!(state >= 0 && state <= 3) || (state | 0) !== state) return -2;
        S.sim.thermal = state;
        deliverThermal(true);
        return 0;
    };
    X.__EXT_NATIVE__device_info_simulate_memory_warning = function (pressure) {
        if (!(pressure >= 0 && pressure <= 2) || (pressure | 0) !== pressure) return -2;
        S.sim.memory = pressure;
        if (S.cb.memory) {
            var m = memoryNow();
            call(S.cb.memory, CODEC_MEMORY_EVENT, writeMemoryEvent,
                 { pressure: pressure, source: "simulated", platform_level: 0, available: m.available, app_used: m.app_used, simulated: true });
        }
        return 0;
    };
    X.__EXT_NATIVE__device_info_simulate_clear = function () {
        var b = !!S.sim.battery, t = S.sim.thermal >= 0, p = b || !!S.sim.power;
        S.sim.battery = null;
        S.sim.thermal = -1;
        S.sim.memory = -1;
        S.sim.power = null;
        if (b) deliverBattery(false);
        if (t) deliverThermal(false);
        if (p) deliverPower(false);
        return 0;
    };

    X.__EXT_NATIVE__device_info_get_version = function () { return "GMDeviceInfo " + VERSION + " (html5)"; };

    X.__EXT_NATIVE__device_info_shutdown = function () {
        release(S.cb.battery); release(S.cb.thermal); release(S.cb.memory); release(S.cb.power);
        S.cb.battery = S.cb.thermal = S.cb.memory = S.cb.power = null;
        S.last.battery = S.last.thermal = S.last.power = null;
        S.sim.battery = null; S.sim.thermal = -1; S.sim.memory = -1; S.sim.power = null;
        return 0;
    };

    // ExtensionCore polls this every frame while callbacks are registered: write the queued packets as one array
    X.__EXT_NATIVE__GMDeviceInfo_invocation_handler = function (ab, len) {
        if (!S.queue.length) return 0;
        var w = new Writer();
        w.u8(GM_ARRAY).u16(S.queue.length);
        for (var i = 0; i < S.queue.length; i++) w.raw(S.queue[i]);
        if (!(ab instanceof ArrayBuffer) || ab.byteLength < w.bytes.length) return -w.bytes.length;
        w.into(ab);
        S.queue = [];
        return w.bytes.length;
    };

    // Ask the browser early: the Battery API, the pressure observer and the client hints answer asynchronously
    startBattery();
    startHints();

    for (var k in X) if (Object.prototype.hasOwnProperty.call(X, k)) window[k] = X[k];
})();
