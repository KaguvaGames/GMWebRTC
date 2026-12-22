/// @desc The autotest's pictures. In a browser the test tool takes them: it waits for this line
if (shot == "") exit;
show_debug_message($"GWR: shot {shot} .");
if (os_browser == browser_not_a_browser) screen_save(game_save_id + $"gmwebrtc_autotest_{shot}.png");
shot = "";
