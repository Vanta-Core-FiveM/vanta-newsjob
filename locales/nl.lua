local Translations = {
    error = {
        not_reporter = 'Je werkt niet voor Weazel News',
        off_duty = 'Je bent niet in dienst',
        too_far = 'Je bent te ver van de garage',
        slow_down = 'Rustig aan',
        spawn_failed = 'Het voertuig kon niet worden uitgegeven',
        not_news_vehicle = 'Dit is geen Weazel News-voertuig',
        not_driver = 'Je moet zelf rijden',
    },
    success = {
        stored = 'Voertuig geparkeerd',
        gear_in_trunk = 'De camera en microfoons liggen in de kofferbak',
    },
    info = {
        replaced = 'Je vorige Weazel News-voertuig is teruggebracht',
        cam_help = '~INPUT_PICKUP~ Nieuws-overlay~n~~INPUT_INTERACTION_MENU~ Film-overlay',
        cmd_cam = 'Een nieuwscamera pakken',
        cmd_mic = 'Een nieuwsmicrofoon pakken',
        cmd_bmic = 'Een hengelmicrofoon pakken',
    },
    text = {
        vehicles = 'Weazel News voertuigen',
        helicopters = 'Weazel News helikopters',
        take_vehicle = 'Voertuigen',
        take_heli = 'Helikopters',
        store = 'Voertuig parkeren',
        enter = 'Weazel News binnengaan',
        go_outside = 'Naar buiten',
        duty = 'In / uit dienst',
        blip = 'Weazel News',
        vehicle_button = '[E] Voertuigen',
        heli_button = '[E] Helikopters',
        store_button = '[E] Voertuig parkeren',
        enter_button = '[E] Binnengaan',
        inside_button = '[E] Naar buiten',
        inside_duty_button = '[E] Naar buiten · [G] Dienst',
    },
    overlay = {
        live = 'LIVE',
        breaking = 'BREAKING NEWS',
        headline = 'Het laatste nieuws, live terwijl het gebeurt',
        ticker = 'Weazel News exclusief · Blijf kijken voor meer over dit verhaal',
        hint_news = 'Backspace stoppen · G kop · Scroll zoom',
        hint_film = 'Backspace stoppen · Scroll zoom',
        edit_title = 'Kop',
        save = 'Opslaan',
        cancel = 'Annuleren',
        brand = 'WEAZEL NEWS',
        rec = 'REC',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'nl' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
