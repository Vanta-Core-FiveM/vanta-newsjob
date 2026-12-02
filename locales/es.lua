local Translations = {
    error = {
        not_reporter = 'No trabajas para Weazel News',
        off_duty = 'No estás de servicio',
        too_far = 'Estás demasiado lejos del garaje',
        slow_down = 'Más despacio',
        spawn_failed = 'No se pudo sacar el vehículo',
        not_news_vehicle = 'Este no es un vehículo de Weazel News',
        not_driver = 'Debes conducirlo',
    },
    success = {
        stored = 'Vehículo guardado',
        gear_in_trunk = 'La cámara y los micrófonos están en el maletero',
    },
    info = {
        replaced = 'Tu vehículo anterior de Weazel News fue devuelto',
        cam_help = '~INPUT_PICKUP~ Overlay de noticias~n~~INPUT_INTERACTION_MENU~ Overlay de cine',
        cmd_cam = 'Coger una cámara de noticias',
        cmd_mic = 'Coger un micrófono de noticias',
        cmd_bmic = 'Coger un micrófono de pértiga',
    },
    text = {
        vehicles = 'Vehículos Weazel News',
        helicopters = 'Helicópteros Weazel News',
        take_vehicle = 'Vehículos',
        take_heli = 'Helicópteros',
        store = 'Guardar vehículo',
        enter = 'Entrar en Weazel News',
        go_outside = 'Salir',
        duty = 'Entrar / salir de servicio',
        blip = 'Weazel News',
        vehicle_button = '[E] Vehículos',
        heli_button = '[E] Helicópteros',
        store_button = '[E] Guardar vehículo',
        enter_button = '[E] Entrar',
        inside_button = '[E] Salir',
        inside_duty_button = '[E] Salir · [G] Servicio',
    },
    overlay = {
        live = 'EN VIVO',
        breaking = '¡ÚLTIMA HORA!',
        headline = 'Te traemos las últimas noticias en directo',
        ticker = 'Exclusiva de Weazel News · Sigue atento para más sobre esta noticia',
        hint_news = 'Retroceso salir · G titular · Rueda zoom',
        hint_film = 'Retroceso salir · Rueda zoom',
        edit_title = 'Titular',
        save = 'Guardar',
        cancel = 'Cancelar',
        brand = 'WEAZEL NEWS',
        rec = 'REC',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'es' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
