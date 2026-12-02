local Translations = {
    error = {
        not_reporter = 'Tu ne travailles pas pour Weazel News',
        off_duty = 'Tu n’es pas en service',
        too_far = 'Tu es trop loin du garage',
        slow_down = 'Doucement',
        spawn_failed = 'Le véhicule n’a pas pu être sorti',
        not_news_vehicle = 'Ce n’est pas un véhicule Weazel News',
        not_driver = 'Tu dois le conduire',
    },
    success = {
        stored = 'Véhicule rangé',
        gear_in_trunk = 'La caméra et les micros sont dans le coffre',
    },
    info = {
        replaced = 'Ton ancien véhicule Weazel News a été rendu',
        cam_help = '~INPUT_PICKUP~ Overlay info~n~~INPUT_INTERACTION_MENU~ Overlay film',
        cmd_cam = 'Prendre une caméra',
        cmd_mic = 'Prendre un micro',
        cmd_bmic = 'Prendre une perche micro',
    },
    text = {
        vehicles = 'Véhicules Weazel News',
        helicopters = 'Hélicoptères Weazel News',
        take_vehicle = 'Véhicules',
        take_heli = 'Hélicoptères',
        store = 'Ranger le véhicule',
        enter = 'Entrer chez Weazel News',
        go_outside = 'Sortir',
        duty = 'Prendre / quitter le service',
        blip = 'Weazel News',
        vehicle_button = '[E] Véhicules',
        heli_button = '[E] Hélicoptères',
        store_button = '[E] Ranger le véhicule',
        enter_button = '[E] Entrer',
        inside_button = '[E] Sortir',
        inside_duty_button = '[E] Sortir · [G] Service',
    },
    overlay = {
        live = 'EN DIRECT',
        breaking = 'FLASH INFO',
        headline = 'Les dernières infos en direct',
        ticker = 'Exclusivité Weazel News · Restez avec nous pour la suite',
        hint_news = 'Retour arrière quitter · G titre · Molette zoom',
        hint_film = 'Retour arrière quitter · Molette zoom',
        edit_title = 'Titre',
        save = 'Enregistrer',
        cancel = 'Annuler',
        brand = 'WEAZEL NEWS',
        rec = 'REC',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'fr' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
