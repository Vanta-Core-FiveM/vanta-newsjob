local Translations = {
    error = {
        not_reporter = 'You don\'t work for Weazel News',
        off_duty = 'You\'re not on duty',
        too_far = 'You\'re too far from the garage',
        slow_down = 'Slow down',
        spawn_failed = 'The vehicle couldn\'t be taken out',
        not_news_vehicle = 'This isn\'t a Weazel News vehicle',
        not_driver = 'You must be driving it',
    },
    success = {
        stored = 'Vehicle stored',
        gear_in_trunk = 'The camera and microphones are in the trunk',
    },
    info = {
        replaced = 'Your previous Weazel News vehicle was returned',
        cam_help = '~INPUT_PICKUP~ News overlay~n~~INPUT_INTERACTION_MENU~ Film overlay',
        cmd_cam = 'Grab a news camera',
        cmd_mic = 'Grab a news microphone',
        cmd_bmic = 'Grab a boom microphone',
    },
    text = {
        blip = 'Weazel News',
        vehicles = 'Weazel News Vehicles',
        helicopters = 'Weazel News Helicopters',
        take_vehicle = 'Vehicles',
        take_heli = 'Helicopters',
        store = 'Store vehicle',
        enter = 'Enter Weazel News',
        go_outside = 'Go outside',
        duty = 'Sign on / off duty',
        vehicle_button = '[E] Vehicles',
        heli_button = '[E] Helicopters',
        store_button = '[E] Store vehicle',
        enter_button = '[E] Enter',
        inside_button = '[E] Go outside',
        inside_duty_button = '[E] Go outside · [G] Duty',
    },
    overlay = {
        brand = 'WEAZEL NEWS',
        live = 'LIVE',
        rec = 'REC',
        breaking = 'BREAKING NEWS',
        headline = 'We bring you the latest news live as it happens',
        ticker = 'Weazel News Exclusive · Stay tuned for more on this developing story',
        hint_news = 'Backspace exit · G headline · Scroll zoom',
        hint_film = 'Backspace exit · Scroll zoom',
        edit_title = 'Headline',
        save = 'Save',
        cancel = 'Cancel',
    },
}

Lang = Lang or Locale:new({
    phrases = Translations,
    warnOnMissing = true
})
