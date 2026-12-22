/// The demo's controller: the menu, one page at a time, and the autotests
page = undefined;
page_w = 0;
page_h = 0;
press = "";       // the autotest presses a button by its text
pressed = {};     // the buttons pressed so far
log_lines = [];
shot = "";
draw_set_circle_precision(24);
display_set_gui_size(DEMO_W, DEMO_H);
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) window_set_size(DEMO_W, DEMO_H);

// Unattended runs:
//   self-test: GMWEBRTC_AUTOTEST=1, the argument -autotest, or ?autotest=1 in a browser. Log gmwebrtc_autotest_log.txt
//   pair test between two copies: GMWEBRTC_PAIR=1 (or -pair 1, ?pair=1) with GMWEBRTC_SIGNAL and GMWEBRTC_ROOM.
//   Log gmwebrtc_pair_log.txt
pair_mode = demo_setting("pair", "") != "";
autotest = DEMO_AUTOTEST || pair_mode || (os_browser == browser_not_a_browser && environment_get_variable("GMWEBRTC_AUTOTEST") != "");
for (var _i = 1; _i <= parameter_count(); _i++) if (string_pos("autotest", parameter_string(_i)) > 0) autotest = true;
order = ["tests", "chat", "menu"];
turn = -1;
frames = 0;
finished = false;

open_page = function(_name)
{
    if (page != undefined) page.clean();
    page = undefined;
    switch (_name)
    {
        case "chat": page = new DemoChatPage(pair_mode); break;
        case "tests": page = new DemoTestsPage(); break;
    }
};

if (autotest) exception_unhandled_handler(function(_e)
{
    demo_log($"exception {_e.longMessage}");
    demo_write_log(pair_mode ? "gmwebrtc_pair_log.txt" : "gmwebrtc_autotest_log.txt", "FAIL");
    return 1;
});
demo_log($"{webrtc_get_version()} on {demo_platform_name()} (os {os_type}, browser {os_browser}), autotest {autotest}, pair {pair_mode}");
