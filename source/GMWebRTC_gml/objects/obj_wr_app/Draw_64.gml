draw_clear(DEMO_BACK);
if (page != undefined)
{
    page.draw();
    if (page != undefined)
    {
        demo_text(DEMO_W / 2, 14, page.title, DEMO_TEXT, 30, fa_center);
        if (demo_button(12, 8, 210, 50, "< Back to menu")) open_page("menu");
    }
    exit;
}
demo_text(DEMO_W / 2, 30, "GMWebRTC", c_white, 64, fa_center);
demo_text(DEMO_W / 2, 128, "Players connect straight to each other: games on Windows, macOS, Linux, Android, iOS and in browsers", DEMO_SOFT, 24, fa_center);
var _cards = [
    ["chat", "Chat and dot", "Talk and move dots with other copies of this demo:\nhere, on other computers or phones, or in a browser.\nNeeds signalling/server.py running"],
    ["tests", "Self-test", "Two players inside this game connect\nand try every function"]];
var _go = "";
for (var _i = 0; _i < 2; _i++)
{
    var _x = 70 + _i * 580, _y = 210;
    var _over = demo_mouse_in(_x, _y, 560, 200);
    demo_round(_x, _y, 560, 200, _over ? #2c3a55 : DEMO_PANEL, 24);
    demo_round(_x, _y + 22, 8, 156, demo_color(_i * 2), 6);
    demo_text(_x + 32, _y + 14, _cards[_i][1], c_white, 36);
    demo_text(_x + 32, _y + 66, _cards[_i][2], DEMO_SOFT, 22);
    if (_over && mouse_check_button_pressed(mb_left) && !autotest) _go = _cards[_i][0];
}
demo_text(DEMO_W / 2, 470, $"Signalling server: {demo_signal_url()}   room: {demo_setting("room", "demo")}", DEMO_SOFT, 20, fa_center);
demo_text(DEMO_W / 2, 500, "Change them with -signal <url> -room <name> (or ?signal=...&room=... in a browser)", DEMO_SOFT, 18, fa_center);
demo_text(DEMO_W / 2, 668, webrtc_is_supported() ? webrtc_get_version() : "This browser has no WebRTC", DEMO_SOFT, 20, fa_center);
if (_go != "") open_page(_go);
