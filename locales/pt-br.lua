local Translations = {
    error = {
        not_reporter = 'Você não trabalha na Weazel News',
        off_duty = 'Você não está de serviço',
        too_far = 'Você está longe demais da garagem',
        slow_down = 'Calma',
        spawn_failed = 'Não foi possível retirar o veículo',
        not_news_vehicle = 'Este não é um veículo da Weazel News',
        not_driver = 'Você precisa estar dirigindo',
    },
    success = {
        stored = 'Veículo guardado',
        gear_in_trunk = 'A câmera e os microfones estão no porta-malas',
    },
    info = {
        replaced = 'Seu veículo anterior da Weazel News foi devolvido',
        cam_help = '~INPUT_PICKUP~ Overlay de notícias~n~~INPUT_INTERACTION_MENU~ Overlay de filme',
        cmd_cam = 'Pegar uma câmera de notícias',
        cmd_mic = 'Pegar um microfone de notícias',
        cmd_bmic = 'Pegar um microfone boom',
    },
    text = {
        vehicles = 'Veículos da Weazel News',
        helicopters = 'Helicópteros da Weazel News',
        take_vehicle = 'Veículos',
        take_heli = 'Helicópteros',
        store = 'Guardar veículo',
        enter = 'Entrar na Weazel News',
        go_outside = 'Sair',
        duty = 'Entrar / sair de serviço',
        blip = 'Weazel News',
        vehicle_button = '[E] Veículos',
        heli_button = '[E] Helicópteros',
        store_button = '[E] Guardar veículo',
        enter_button = '[E] Entrar',
        inside_button = '[E] Sair',
        inside_duty_button = '[E] Sair · [G] Serviço',
    },
    overlay = {
        live = 'AO VIVO',
        breaking = 'ÚLTIMAS NOTÍCIAS',
        headline = 'Trazemos as últimas notícias ao vivo, conforme acontecem',
        ticker = 'Exclusivo Weazel News · Fique ligado para mais sobre esta história',
        hint_news = 'Backspace sair · G manchete · Roda zoom',
        hint_film = 'Backspace sair · Roda zoom',
        edit_title = 'Manchete',
        save = 'Salvar',
        cancel = 'Cancelar',
        brand = 'WEAZEL NEWS',
        rec = 'REC',
    },
}

if GetConvar('vanta_locale', GetConvar('qb_locale', 'en')) == 'pt-br' then
    Lang = Locale:new({
        phrases = Translations,
        warnOnMissing = true,
        fallbackLang = Lang,
    })
end
