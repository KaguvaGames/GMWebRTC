/// @desc The page, and the autotests
if (os_browser != browser_not_a_browser && (page_w != browser_width || page_h != browser_height))
{
    // as large as the page allows
    page_w = browser_width;
    page_h = browser_height;
    var _scale = min(page_w / DEMO_W, page_h / DEMO_H);
    window_set_size(floor(DEMO_W * _scale), floor(DEMO_H * _scale));
    window_center();
}
if (page != undefined) page.step(min(delta_time / 1000000, 0.1));
if (!autotest)
{
    if (page != undefined && keyboard_check_pressed(vk_escape)) open_page("menu");
    exit;
}
if (finished) exit;
frames++;

// the pair test: straight to the chat page; it presses "< Back to menu" when it is over
if (pair_mode)
{
    if (turn < 0 && frames > 20)
    {
        turn = 0;
        open_page("chat");
    }
    if (turn == 0 && page == undefined)
    {
        finished = true;
        if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) game_end();
    }
    exit;
}

// the self-test, then a look at every page and a press of every button
if (turn < 0)
{
    if (frames < 30) exit; // let the window appear
    turn = 0;
    frames = 0;
    open_page(order[0]);
    exit;
}
if (order[turn] == "tests" && !global.wr_test.done)
{
    frames = 0;
    exit;
}
if (order[turn] == "chat")
{
    // every button of the chat page once (without a signalling server it only writes in its own log)
    var _buttons = ["Hello!", "Good game", "Ready?", "Send"];
    if (frames >= 20 && frames < 20 + 10 * array_length(_buttons) && frames mod 10 == 0) press = _buttons[(frames - 20) div 10];
    if (frames == 100) shot = "chat";
    if (frames == 110) press = "< Back to menu";
    if (frames < 120) exit;
}
else
{
    if (frames == 10) shot = order[turn];
    if (frames < 10 + (os_browser == browser_not_a_browser ? 3 : 90)) exit; // in a browser the picture is taken from outside, a little later
}
frames = 0;
turn++;
if (turn < array_length(order))
{
    if (order[turn] != "menu") open_page(order[turn]);
    else open_page("menu");
    exit;
}
var _t = global.wr_test;
var _buttons_ok = (pressed[$ "Hello!"] ?? false) && (pressed[$ "Good game"] ?? false) && (pressed[$ "Ready?"] ?? false) && (pressed[$ "Send"] ?? false) && (pressed[$ "< Back to menu"] ?? false);
demo_log(_buttons_ok ? "ok   every button pressed once" : "FAIL a button was not pressed");
// the exact number, so that a run that leaves something out is no PASS
var _result = _t.failed == 0 && _t.passed == WR_SELFTEST_CHECKS && _buttons_ok ? "PASS" : "FAIL";
demo_log($"{_t.passed} passed, {_t.failed} failed (expected {WR_SELFTEST_CHECKS})");
demo_write_log("gmwebrtc_autotest_log.txt", _result);
finished = true;
autotest = false;
if (os_browser == browser_not_a_browser && os_type != os_android && os_type != os_ios) game_end(); // phones keep running: the log is in the file
