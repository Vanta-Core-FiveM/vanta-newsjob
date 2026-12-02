local Translations = {
    error = {
        not_reporter = 'Du arbeitest nicht für Weazel News',
        off_duty = 'Du bist nicht im Dienst',
        too_far = 'Du bist zu weit von der Garage entfernt',
        slow_down = 'Langsam',
        spawn_failed = 'Das Fahrzeug konnte nicht ausgeparkt werden',
        not_news_vehicle = 'Das ist kein Weazel-News-Fahrzeug',
        not_driver = 'Du musst es fahren',
    },
    success = {
        stored = 'Fahrzeug eingeparkt',
        gear_in_trunk = 'Kamera und Mikrofone liegen im Kofferraum',
    },
    info = {
        replaced = 'Dein vorheriges Weazel-News-Fahrzeug wurde zurückgebracht',
        cam_help = '~INPUT_PICKUP~ News-Overlay~n~~INPUT_INTERACTION_MENU~ Film-Overlay',
        cmd_cam = 'Eine Nachrichtenkamera nehmen',
        cmd_mic = 'Ein Nachrichtenmikrofon nehmen',
        cmd_bmic = 'Ein Galgenmikrofon nehmen',
    },
    text = {
        vehicles = 'Weazel News Fahrzeuge',
        helicopters = 'Weazel News Hubschrauber',
        take_vehicle = 'Fahrzeuge',
        take_heli = 'Hubschrauber',
        store = 'Fahrzeug einparken',
        enter = 'Weazel News betreten',
        go_outside = 'Nach draußen',
        duty = 'Dienst an / aus',
        blip = 'Weazel News',
        vehicle_button = '[E] Fahrzeuge',
        heli_button = '[E] Hubschrauber',
        store_button = '[E] Fahrzeug einparken',
        enter_button = '[E] Betreten',
        inside_button = '[E] Nach draußen',
        inside_duty_button = '[E] Nach draußen · [G] Dienst',
    },
    overlay = {
        live = 'LIVE',
        breaking = 'EILMELDUNG',
        headline = 'Wir bringen dir die neuesten Nachrichten live',
        ticker = 'Weazel News Exklusiv · Bleib dran für mehr zu dieser Geschichte',
        hint_news = 'Rücktaste beenden · G Schlagzeile · Mausrad Zoom',
        hint_film = 'Rücktaste beenden · Mausrad Zoom',
        edit_title = 'Schlagzeile',
        save = 'Speichern',
        cancel = 'Abbrechen',
        brand = 'WEAZEL NEWS',
        rec = 'REC',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'de' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
