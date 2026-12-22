// The demo's buttons and texts, and its settings. The pages are in scr_wr_pages, the self-test in scr_wr_tests, the
// talk with the example signalling server in scr_wr_signal.

#macro DEMO_W 1280
#macro DEMO_H 720
#macro DEMO_AUTOTEST false // the Android and iOS scripts turn it on: there are no environment variables
#macro Autotest:DEMO_AUTOTEST true // the configuration Autotest does too
#macro DEMO_SETTINGS "" // test builds for phones (no command line there) put "pair=1&signal=...&room=..." here
#macro DEMO_BACK #12161f
#macro DEMO_PANEL #1b2230
#macro DEMO_LINE #2d3850
#macro DEMO_TEXT #e8eef8
#macro DEMO_SOFT #8b9ab5
#macro DEMO_HOT #ffb454
#macro DEMO_COOL #5cc8ff
#macro DEMO_GOOD #7bdc9a
#macro DEMO_BAD #ff7a7a

/// @param {Real} _size height of the letters' line in pixels
function demo_text(_x, _y, _text, _color = DEMO_TEXT, _size = 24, _align = fa_left)
{
    draw_set_font(fnt_wr);
    draw_set_halign(_align);
    var _s = _size / 32;
    draw_text_transformed_color(_x, _y, _text, _s, _s, 0, _color, _color, _color, _color, 1);
    draw_set_halign(fa_left);
}
function demo_box(_x, _y, _w, _h, _color)
{
    draw_rectangle_color(_x, _y, _x + _w - 1, _y + _h - 1, _color, _color, _color, _color, false);
}
function demo_round(_x, _y, _w, _h, _color, _r = 12)
{
    draw_roundrect_color_ext(_x, _y, _x + _w - 1, _y + _h - 1, _r, _r, _color, _color, false);
}
function demo_dot(_x, _y, _r, _color) { draw_circle_color(_x, _y, _r, _color, _color, false); }
function demo_mouse_in(_x, _y, _w, _h)
{
    return point_in_rectangle(device_mouse_x_to_gui(0), device_mouse_y_to_gui(0), _x, _y, _x + _w, _y + _h);
}
/// A button: true when it was clicked or touched just now. The autotest presses buttons by their text (obj_wr_app.press)
function demo_button(_x, _y, _w, _h, _text, _lit = false, _size = 24)
{
    var _over = demo_mouse_in(_x, _y, _w, _h);
    demo_round(_x, _y, _w, _h, _lit ? #2c6e93 : (_over ? #35435f : #27324a));
    demo_text(_x + _w / 2, _y + _h / 2 - _size * 0.68, _text, _lit ? c_white : DEMO_TEXT, _size, fa_center);
    if (obj_wr_app.press == _text)
    {
        obj_wr_app.press = "";
        obj_wr_app.pressed[$ _text] = true;
        return true;
    }
    return _over && mouse_check_button_pressed(mb_left) && !obj_wr_app.autotest;
}
/// A color for each of several things
function demo_color(_index, _light = 220) { return make_color_hsv((_index * 37 + 140) mod 255, 130, _light); }

/// A setting from the command line (-name value or name=value), the environment (GMWEBRTC_NAME), or a browser page's
/// address (?name=value)
function demo_setting(_name, _default = "")
{
    for (var _i = 1; _i <= parameter_count(); _i++)
    {
        var _p = parameter_string(_i);
        if (_p == "-" + _name && _i < parameter_count()) return parameter_string(_i + 1);
        var _at = string_pos(_name + "=", _p);
        if (_at > 0 && (_at == 1 || string_char_at(_p, _at - 1) == "?" || string_char_at(_p, _at - 1) == "&"))
        {
            var _v = string_delete(_p, 1, _at + string_length(_name));
            var _end = string_pos("&", _v);
            if (_end > 0) _v = string_copy(_v, 1, _end - 1);
            return _v;
        }
    }
    if (os_browser == browser_not_a_browser)
    {
        var _e = environment_get_variable("GMWEBRTC_" + string_upper(_name));
        if (_e != "") return _e;
    }
    var _all = "&" + DEMO_SETTINGS;
    var _at2 = string_pos("&" + _name + "=", _all);
    if (_at2 > 0)
    {
        var _v2 = string_delete(_all, 1, _at2 + string_length(_name) + 1);
        var _end2 = string_pos("&", _v2);
        return _end2 > 0 ? string_copy(_v2, 1, _end2 - 1) : _v2;
    }
    return _default;
}

/// Where the example signalling server is: in a browser the page's own computer, else this computer
function demo_signal_url()
{
    var _u = demo_setting("signal", "");
    if (_u != "") return _u;
    if (os_browser != browser_not_a_browser) return "http://" + url_get_domain() + ":8787";
    return "http://127.0.0.1:8787";
}

/// The log of the autotest (lines also go to the debug output, where the browser test tool reads them)
function demo_log(_line)
{
    show_debug_message("GWR: " + _line);
    array_push(obj_wr_app.log_lines, _line);
    if (array_length(obj_wr_app.log_lines) > 4000) array_delete(obj_wr_app.log_lines, 0, 1);
}

/// Writes the log file of an autotest run (desktop and phones; browsers only have the debug output)
function demo_write_log(_file, _result)
{
    show_debug_message($"GWR: RESULT={_result}");
    if (os_browser != browser_not_a_browser) return;
    var _f = file_text_open_write(_file);
    var _lines = obj_wr_app.log_lines;
    for (var _i = 0; _i < array_length(_lines); _i++) file_text_write_string(_f, _lines[_i] + "\n");
    file_text_write_string(_f, $"RESULT={_result}\n");
    file_text_close(_f);
}

/// What runs this copy of the demo, for the screens and logs
function demo_platform_name()
{
    if (os_browser != browser_not_a_browser) return "browser";
    switch (os_type)
    {
        case os_windows: return "Windows";
        case os_macosx: return "macOS";
        case os_linux: return "Linux";
        case os_android: return "Android";
        case os_ios: return "iOS";
    }
    return "?";
}
