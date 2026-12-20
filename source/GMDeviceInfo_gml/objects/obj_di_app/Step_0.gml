/// Refreshes the snapshots, runs the self-test when asked

if (!available)
{
    if (autotest) game_end();
    exit;
}

// The performance session wants the time each frame's work took (here: from this Step to the start of Draw GUI)
if (perf_on && work_us > 0) device_info_perf_report_work(work_us);
frame_start = get_timer();

// Snapshots are cheap, but there is no need to read them every frame for a dashboard
if (--refresh <= 0)
{
    refresh = 15;
    battery = device_info_get_battery();
    thermal = device_info_get_thermal();
    memory = device_info_get_memory();
    safe = device_info_get_safe_area();
    power_info = device_info_get_power();
}

if (tests != undefined && !tests.done)
{
    if (tests.update())
    {
        add_event($"self-test: {tests.passed} passed, {tests.failed} failed", tests.failed == 0 ? DI_COL_OK : DI_COL_BAD);
        listen(); // the test took the listeners over
        if (autotest)
        {
            global.di_autotest_log($"checks: {tests.passed} passed, {tests.failed} failed, {array_length(tests.results)} total");
            autotest_phase = 1;
            autotest_timer = 90; // let the dashboard draw its listeners' first events
        }
    }
}

if (autotest)
{
    if (autotest_phase == 0 && tests == undefined)
    {
        tests = new DiTests();
        tests.log = global.di_autotest_log;
    }
    else if (autotest_phase == 1 && --autotest_timer <= 0)
    {
        if (os_browser == browser_not_a_browser) screen_save(game_save_id + "gmdi_autotest_dashboard.png"); // no screen_save in browsers
        global.di_autotest_log(listen_results);
        global.di_autotest_log("RESULT: " + (tests.failed == 0 ? "PASS" : "FAIL"));
        autotest_phase = 2;
        game_end();
    }
}
