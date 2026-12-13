import Foundation

/// Provides 6-locale localized titles and subtitles for synthetic `DemoLibrary` items so switching
/// languages in Demo Mode updates every card, burst cluster, spam finding, and history row live.
public enum DemoLocalization {
    public static func localizedMediaTitle(id: String, locale: AppLocale) -> String? {
        guard locale != .en else { return nil }
        return mediaTitles[id]?[locale]
    }

    public static func localizedMediaSubtitle(id: String, locale: AppLocale) -> String? {
        guard locale != .en else { return nil }
        return mediaSubtitles[id]?[locale]
    }

    public static func localizedCalendarTitle(id: String, fallback: String, locale: AppLocale) -> String {
        if locale == .en { return fallback }
        if let hit = calendarTitles[id]?[locale] { return hit }
        if fallback == "Personal" {
            return calendarTitles["demo-cal-personal"]?[locale] ?? fallback
        }
        if fallback == "System Protection Alerts" {
            return calendarTitles["demo-cal-rogue-sub"]?[locale] ?? fallback
        }
        return fallback
    }

    public static func localizedEventTitle(id: String, fallback: String, locale: AppLocale) -> String {
        guard locale != .en else { return fallback }
        return eventTitles[id]?[locale] ?? fallback
    }

    public static func localizedHistoryItemTitle(_ raw: String, locale: AppLocale) -> String {
        guard locale != .en else { return raw }
        return historyItemTitles[raw]?[locale] ?? raw
    }

    // MARK: - Synthetic Media Titles (es, de, fr, ja, zh-Hans)

    private static let mediaTitles: [String: [AppLocale: String]] = [
        "demo-burst-gg-1": [
            .es: "Atardecer en el puente · Ráfaga",
            .de: "Brücke bei Sonnenuntergang · Serie",
            .fr: "Pont au coucher du soleil · Rafale",
            .ja: "ゴールデンゲートの夕景 · 連写",
            .zhHans: "金门大桥日落 · 连拍"
        ],
        "demo-burst-gg-2": [
            .es: "Atardecer en el puente · Ráfaga #2",
            .de: "Brücke bei Sonnenuntergang · Serie #2",
            .fr: "Pont au coucher du soleil · Rafale #2",
            .ja: "ゴールデンゲートの夕景 · 連写 #2",
            .zhHans: "金门大桥日落 · 连拍 #2"
        ],
        "demo-burst-gg-3": [
            .es: "Atardecer en el puente · Ráfaga #3",
            .de: "Brücke bei Sonnenuntergang · Serie #3",
            .fr: "Pont au coucher du soleil · Rafale #3",
            .ja: "ゴールデンゲートの夕景 · 連写 #3",
            .zhHans: "金门大桥日落 · 连拍 #3"
        ],
        "demo-burst-gg-4": [
            .es: "Atardecer en el puente · Ráfaga #4",
            .de: "Brücke bei Sonnenuntergang · Serie #4",
            .fr: "Pont au coucher du soleil · Rafale #4",
            .ja: "ゴールデンゲートの夕景 · 連写 #4",
            .zhHans: "金门大桥日落 · 连拍 #4"
        ],
        "demo-burst-cafe-1": [
            .es: "Retrato de espresso artesanal",
            .de: "Espresso-Porträt im Café",
            .fr: "Portrait d’espresso artisanal",
            .ja: "カフェ・エスプレッソ接写",
            .zhHans: "手冲浓缩咖啡人像特写"
        ],
        "demo-burst-cafe-2": [
            .es: "Retrato de espresso artesanal #2",
            .de: "Espresso-Porträt im Café #2",
            .fr: "Portrait d’espresso artisanal #2",
            .ja: "カフェ・エスプレッソ接写 #2",
            .zhHans: "手冲浓缩咖啡人像特写 #2"
        ],
        "demo-burst-cafe-3": [
            .es: "Retrato de espresso artesanal #3",
            .de: "Espresso-Porträt im Café #3",
            .fr: "Portrait d’espresso artisanal #3",
            .ja: "カフェ・エスプレッソ接写 #3",
            .zhHans: "手冲浓缩咖啡人像特写 #3"
        ],
        "demo-burst-cliff-1": [
            .es: "Acantilados de la costa pacífica",
            .de: "Pazifikküste Steilklippe",
            .fr: "Falaises de la côte Pacifique",
            .ja: "ビッグサー太平洋の断崖",
            .zhHans: "大苏尔太平洋海岸悬崖"
        ],
        "demo-burst-cliff-2": [
            .es: "Acantilados de la costa pacífica #2",
            .de: "Pazifikküste Steilklippe #2",
            .fr: "Falaises de la côte Pacifique #2",
            .ja: "ビッグサー太平洋の断崖 #2",
            .zhHans: "大苏尔太平洋海岸悬崖 #2"
        ],
        "demo-burst-cliff-3": [
            .es: "Acantilados de la costa pacífica #3",
            .de: "Pazifikküste Steilklippe #3",
            .fr: "Falaises de la côte Pacifique #3",
            .ja: "ビッグサー太平洋の断崖 #3",
            .zhHans: "大苏尔太平洋海岸悬崖 #3"
        ],
        "demo-burst-kyoto-1": [
            .es: "Callejón neón bajo la lluvia en Kioto",
            .de: "Regnerische Neongasse in Kyōto",
            .fr: "Ruelle néon sous la pluie à Kyoto",
            .ja: "京都・雨上がりのネオン路地",
            .zhHans: "京都雨夜霓虹小巷"
        ],
        "demo-burst-kyoto-2": [
            .es: "Callejón neón bajo la lluvia en Kioto #2",
            .de: "Regnerische Neongasse in Kyōto #2",
            .fr: "Ruelle néon sous la pluie à Kyoto #2",
            .ja: "京都・雨上がりのネオン路地 #2",
            .zhHans: "京都雨夜霓虹小巷 #2"
        ],
        "demo-burst-kyoto-3": [
            .es: "Callejón neón bajo la lluvia en Kioto #3",
            .de: "Regnerische Neongasse in Kyōto #3",
            .fr: "Ruelle néon sous la pluie à Kyoto #3",
            .ja: "京都・雨上がりのネオン路地 #3",
            .zhHans: "京都雨夜霓虹小巷 #3"
        ],
        "demo-shot-boarding": [
            .es: "Tarjeta de embarque caducada SFO → NRT",
            .de: "Abgelaufene Bordkarte SFO → NRT",
            .fr: "Carte d’embarquement expirée SFO → NRT",
            .ja: "使用済み搭乗券スクリーンショット (SFO → NRT)",
            .zhHans: "已过期的登机牌截图 (SFO → NRT)"
        ],
        "demo-shot-receipt": [
            .es: "Confirmación de pedido #4819",
            .de: "Bestellbestätigung #4819",
            .fr: "Confirmation de commande #4819",
            .ja: "配送注文 #4819 確認画面",
            .zhHans: "外卖订单 #4819 确认页截图"
        ],
        "demo-shot-wifi": [
            .es: "Portal de inicio Wi-Fi del hotel",
            .de: "Hotel-WLAN-Anmeldebildschirm",
            .fr: "Portail Wi-Fi invité de l’hôtel",
            .ja: "ホテル客室Wi-Fiログイン画面",
            .zhHans: "酒店访客 Wi-Fi 登录页截图"
        ],
        "demo-shot-meme": [
            .es: "Captura de chat grupal",
            .de: "Gruppenchat-Bildschirmfoto",
            .fr: "Capture de conversation de groupe",
            .ja: "グループメッセージ画面キャプチャ",
            .zhHans: "群聊对话截屏"
        ],
        "demo-video-dolomites": [
            .es: "Cresta alpina 4K60 ProRes HDR",
            .de: "Alpenkamm 4K60 ProRes HDR",
            .fr: "Crête alpine 4K60 ProRes HDR",
            .ja: "ドロミテ山稜 4K60 ProRes HDR",
            .zhHans: "多洛米蒂山脊 4K60 ProRes HDR"
        ],
        "demo-video-concert": [
            .es: "Escenario en vivo 4K60 Audio espacial",
            .de: "Live-Konzertbühne 4K60 3D-Audio",
            .fr: "Scène live 4K60 Audio spatial",
            .ja: "ライブアンコールステージ 4K60 空間オーディオ",
            .zhHans: "现场安可舞台 4K60 空间音频"
        ],
        "demo-video-coast": [
            .es: "Costa del Pacífico Cinemático 4K",
            .de: "Pazifikküste Kinomodus 4K",
            .fr: "Côte Pacifique Cinématique 4K",
            .ja: "太平洋コーストライン シネマティック4K",
            .zhHans: "太平洋海岸线电影效果 4K"
        ],
        "demo-video-slomo": [
            .es: "Cámara lenta 240 fps al atardecer",
            .de: "Goldene Stunde 240 fps Zeitlupe",
            .fr: "Heure dorée ralenti 240 i/s",
            .ja: "夕暮れの庭 240fps スローモーション",
            .zhHans: "后院黄金时刻 240fps 慢动作"
        ],
        "demo-blur-pocket": [
            .es: "Disparo accidental en el bolsillo",
            .de: "Versehentliche Taschenauslösung",
            .fr: "Déclenchement accidentel dans la poche",
            .ja: "ポケット内の誤シャッター撮影",
            .zhHans: "口袋误触路面抓拍"
        ],
        "demo-blur-taxi": [
            .es: "Estela borrosa desde ventana nocturna",
            .de: "Verwackelte Nachtfahrt aus dem Taxi",
            .fr: "Flou de bougé nocturne en taxi",
            .ja: "夜間タクシー車窓の手ブレ写真",
            .zhHans: "夜间出租车窗运动模糊"
        ],
        "demo-blur-receipt": [
            .es: "Ticket de estacionamiento desenfocado",
            .de: "Unscharfes Parkticket",
            .fr: "Ticket de parking hors mise au point",
            .ja: "ピント外れの駐車券マクロ撮影",
            .zhHans: "失焦模糊的停车票据"
        ],
        "demo-blur-floor": [
            .es: "Foto accidental del suelo al caminar",
            .de: "Versehentliches Bodenfoto beim Gehen",
            .fr: "Photo floue du sol en marchant",
            .ja: "歩行中の誤シャッター床面写真",
            .zhHans: "行走时误触拍到的地面"
        ],
        "demo-live-puppy": [
            .es: "Salto en el parque · Live",
            .de: "Sprung im Park · Live",
            .fr: "Saut au parc · Live",
            .ja: "公園でジャンプする愛犬 · Live",
            .zhHans: "金毛犬公园跃起 · 实况"
        ],
        "demo-live-wave": [
            .es: "Ola en poza de marea · Live",
            .de: "Gezeitenwelle an der Küste · Live",
            .fr: "Vague sur le rivage · Live",
            .ja: "潮だまりの波しぶき · Live",
            .zhHans: "海岸潮池浪花 · 实况"
        ],
        "demo-live-candle": [
            .es: "Velas de cena de cumpleaños · Live",
            .de: "Geburtstagskerzen am Abend · Live",
            .fr: "Bougies d’anniversaire · Live",
            .ja: "バースデーディナーのキャンドル · Live",
            .zhHans: "生日晚餐烛光 · 实况"
        ],
        "demo-live-rain": [
            .es: "Gotas de lluvia en la ventana · Live",
            .de: "Regentropfen am Caféfenster · Live",
            .fr: "Gouttes de pluie sur la vitre · Live",
            .ja: "カフェ窓辺の雨粒 · Live",
            .zhHans: "咖啡馆窗边雨滴 · 实况"
        ]
    ]

    // MARK: - Synthetic Media Subtitles

    private static let mediaSubtitles: [String: [AppLocale: String]] = [
        "demo-burst-gg-1": [
            .es: "48 MP ProRAW · f/1.78 · ISO 64",
            .de: "48 MP ProRAW · f/1.78 · ISO 64",
            .fr: "48 Mpx ProRAW · f/1.78 · ISO 64",
            .ja: "48 MP ProRAW · f/1.78 · ISO 64",
            .zhHans: "48 MP ProRAW · f/1.78 · ISO 64"
        ],
        "demo-burst-gg-2": [
            .es: "48 MP ProRAW · Horizonte ligeramente inclinado",
            .de: "48 MP ProRAW · Leicht schräger Horizont",
            .fr: "48 Mpx ProRAW · Horizon légèrement penché",
            .ja: "48 MP ProRAW · わずかな水平傾き",
            .zhHans: "48 MP ProRAW · 地平线轻微倾斜"
        ],
        "demo-burst-gg-3": [
            .es: "48 MP ProRAW · Microvibración al disparar",
            .de: "48 MP ProRAW · Minimale Verwacklung",
            .fr: "48 Mpx ProRAW · Micro-bougé au déclenchement",
            .ja: "48 MP ProRAW · シャッター微ブレ",
            .zhHans: "48 MP ProRAW · 快门微震抖动"
        ],
        "demo-burst-gg-4": [
            .es: "48 MP ProRAW · Altas luces recortadas",
            .de: "48 MP ProRAW · Überbelichtete Lichter",
            .fr: "48 Mpx ProRAW · Hautes lumières saturées",
            .ja: "48 MP ProRAW · ハイライト白飛び",
            .zhHans: "48 MP ProRAW · 高光轻微过曝"
        ],
        "demo-burst-cafe-1": [
            .es: "24 MP HEIF · Teleobjetivo 2× · Enfoque nítido",
            .de: "24 MP HEIF · 2× Tele · Scharfer Fokus",
            .fr: "24 Mpx HEIF · Téléobjectif 2× · Mise au point nette",
            .ja: "24 MP HEIF · 2×望遠 · ジャストフォーカス",
            .zhHans: "24 MP HEIF · 2× 长焦 · 焦点精准清晰"
        ],
        "demo-burst-cafe-2": [
            .es: "24 MP HEIF · Transición de enfoque suave",
            .de: "24 MP HEIF · Weicher Fokusübergang",
            .fr: "24 Mpx HEIF · Mise au point légèrement douce",
            .ja: "24 MP HEIF · フォーカス移行中の微ボケ",
            .zhHans: "24 MP HEIF · 对焦过渡偏软"
        ],
        "demo-burst-cafe-3": [
            .es: "24 MP HEIF · Encuadre descentrado",
            .de: "24 MP HEIF · Außermittiger Bildausschnitt",
            .fr: "24 Mpx HEIF · Cadrage décentré",
            .ja: "24 MP HEIF · 構図ずれフレーム",
            .zhHans: "24 MP HEIF · 构图略微偏离中心"
        ],
        "demo-burst-cliff-1": [
            .es: "48 MP ProRAW · Horizonte ultra nítido",
            .de: "48 MP ProRAW · Ultrascharfer Horizont",
            .fr: "48 Mpx ProRAW · Horizon ultra-net",
            .ja: "48 MP ProRAW · 超高精細ホライズン",
            .zhHans: "48 MP ProRAW · 海岸线极致锐利"
        ],
        "demo-burst-cliff-2": [
            .es: "48 MP ProRAW · Suavidad por viento",
            .de: "48 MP ProRAW · Bewegungsunschärfe durch Wind",
            .fr: "48 Mpx ProRAW · Légère douceur due au vent",
            .ja: "48 MP ProRAW · 風によるわずかな被写体ブレ",
            .zhHans: "48 MP ProRAW · 海风导致轻微柔和"
        ],
        "demo-burst-cliff-3": [
            .es: "48 MP ProRAW · Horquillado HDR duplicado",
            .de: "48 MP ProRAW · Doppelte HDR-Belichtungsreihe",
            .fr: "48 Mpx ProRAW · Exposition HDR redondante",
            .ja: "48 MP ProRAW · 重複HDRブラケット撮影",
            .zhHans: "48 MP ProRAW · 冗余 HDR 包围曝光帧"
        ],
        "demo-burst-kyoto-1": [
            .es: "48 MP Modo Noche · Letreros nítidos",
            .de: "48 MP Nachtmodus · Scharfe Leuchtschilder",
            .fr: "48 Mpx Mode Nuit · Enseignes parfaitement nettes",
            .ja: "48 MP ナイトモード · 看板まで鮮明",
            .zhHans: "48 MP 夜间模式 · 招牌字迹清晰锐利"
        ],
        "demo-burst-kyoto-2": [
            .es: "48 MP Modo Noche · Estela de pulso 1,0 s",
            .de: "48 MP Nachtmodus · 1,0 s Freihand-Unschärfe",
            .fr: "48 Mpx Mode Nuit · Léger filé à main levée (1,0 s)",
            .ja: "48 MP ナイトモード · 1.0秒手持ち露光ブレ",
            .zhHans: "48 MP 夜间模式 · 1.0 秒手持轻微拖影"
        ],
        "demo-burst-kyoto-3": [
            .es: "48 MP Modo Noche · Exposición redundante",
            .de: "48 MP Nachtmodus · Redundante Belichtung",
            .fr: "48 Mpx Mode Nuit · Exposition redondante",
            .ja: "48 MP ナイトモード · 重複露出ショット",
            .zhHans: "48 MP 夜间模式 · 重复曝光副本"
        ],
        "demo-screen-rec-1": [
            .es: "14 min 22 s · 1290×2796 · Audio del sistema",
            .de: "14 Min. 22 Sek. · 1290×2796 · Systemton",
            .fr: "14 min 22 s · 1290×2796 · Audio système",
            .ja: "14分22秒 · 1290×2796 · システム音声付き",
            .zhHans: "14分22秒 · 1290×2796 · 系统内录音频"
        ],
        "demo-screen-rec-2": [
            .es: "6 min 10 s · 1290×2796 · Grabación de pantalla",
            .de: "6 Min. 10 Sek. · 1290×2796 · Bildschirmaufnahme",
            .fr: "6 min 10 s · 1290×2796 · Enregistrement d’écran",
            .ja: "6分10秒 · 1290×2796 · 画面収録",
            .zhHans: "6分10秒 · 1290×2796 · 屏幕录制"
        ],
        "demo-shot-boarding": [
            .es: "Captura PNG · hace 108 días",
            .de: "PNG-Screenshot · vor 108 Tagen",
            .fr: "Capture PNG · il y a 108 jours",
            .ja: "PNGスクリーンショット · 108日前",
            .zhHans: "PNG 截屏 · 108 天前"
        ],
        "demo-shot-receipt": [
            .es: "Captura PNG · hace 79 días",
            .de: "PNG-Screenshot · vor 79 Tagen",
            .fr: "Capture PNG · il y a 79 jours",
            .ja: "PNGスクリーンショット · 79日前",
            .zhHans: "PNG 截屏 · 79 天前"
        ],
        "demo-shot-wifi": [
            .es: "Captura PNG · hace 94 días",
            .de: "PNG-Screenshot · vor 94 Tagen",
            .fr: "Capture PNG · il y a 94 jours",
            .ja: "PNGスクリーンショット · 94日前",
            .zhHans: "PNG 截屏 · 94 天前"
        ],
        "demo-shot-meme": [
            .es: "Captura PNG · hace 63 días",
            .de: "PNG-Screenshot · vor 63 Tagen",
            .fr: "Capture PNG · il y a 63 jours",
            .ja: "PNGスクリーンショット · 63日前",
            .zhHans: "PNG 截屏 · 63 天前"
        ],
        "demo-video-dolomites": [
            .es: "3 min 48 s · 3840×2160 · HDR de alta tasa",
            .de: "3 Min. 48 Sek. · 3840×2160 · HDR High Bitrate",
            .fr: "3 min 48 s · 3840×2160 · HDR haut débit",
            .ja: "3分48秒 · 3840×2160 · 高ビットレートHDR",
            .zhHans: "3分48秒 · 3840×2160 · 高码率 HDR"
        ],
        "demo-video-concert": [
            .es: "5 min 14 s · 3840×2160 · HEVC alta tasa",
            .de: "5 Min. 14 Sek. · 3840×2160 · HEVC hohe Bitrate",
            .fr: "5 min 14 s · 3840×2160 · HEVC haut débit",
            .ja: "5分14秒 · 3840×2160 · HEVC高ビットレート",
            .zhHans: "5分14秒 · 3840×2160 · HEVC 高码率"
        ],
        "demo-video-coast": [
            .es: "4 min 05 s · 3840×2160 · Profundidad cinemática",
            .de: "4 Min. 05 Sek. · 3840×2160 · Kinotiefe",
            .fr: "4 min 05 s · 3840×2160 · Profondeur cinématique",
            .ja: "4分05秒 · 3840×2160 · シネマティック被写界深度",
            .zhHans: "4分05秒 · 3840×2160 · 电影级景深"
        ],
        "demo-video-slomo": [
            .es: "2 min 52 s · 1920×1080 · 240 fps",
            .de: "2 Min. 52 Sek. · 1920×1080 · 240 fps",
            .fr: "2 min 52 s · 1920×1080 · 240 i/s",
            .ja: "2分52秒 · 1920×1080 · 240 fps",
            .zhHans: "2分52秒 · 1920×1080 · 240 fps"
        ],
        "demo-blur-pocket": [
            .es: "Nitidez 5,4 / 100 · Desenfoque severo por movimiento",
            .de: "Schärfe 5,4 / 100 · Starke Bewegungsunschärfe",
            .fr: "Netteté 5,4 / 100 · Flou de mouvement prononcé",
            .ja: "鮮明度 5.4 / 100 · 激しいモーションブレ",
            .zhHans: "锐度 5.4 / 100 · 严重运动拖影"
        ],
        "demo-blur-taxi": [
            .es: "Nitidez 8,9 / 100 · Vibración de cámara",
            .de: "Schärfe 8,9 / 100 · Kameraverwacklung",
            .fr: "Netteté 8,9 / 100 · Bougé d’appareil",
            .ja: "鮮明度 8.9 / 100 · カメラ手ブレ",
            .zhHans: "锐度 8.9 / 100 · 镜头晃动模糊"
        ],
        "demo-blur-receipt": [
            .es: "Nitidez 11,2 / 100 · Enfoque macro fallido",
            .de: "Schärfe 11,2 / 100 · Verfehlter Makrofokus",
            .fr: "Netteté 11,2 / 100 · Mise au point macro ratée",
            .ja: "鮮明度 11.2 / 100 · マクロピント外れ",
            .zhHans: "锐度 11.2 / 100 · 微距失焦"
        ],
        "demo-blur-floor": [
            .es: "Nitidez 4,7 / 100 · Sin plano focal definido",
            .de: "Schärfe 4,7 / 100 · Keine Schärfeebene",
            .fr: "Netteté 4,7 / 100 · Aucun plan de netteté",
            .ja: "鮮明度 4.7 / 100 · 合焦面なし",
            .zhHans: "锐度 4.7 / 100 · 无清晰焦平面"
        ],
        "demo-live-puppy": [
            .es: "Bucle Live HEVC de 3,1 s + maestro 48 MP",
            .de: "3,1 s HEVC-Live-Schleife + 48-MP-Original",
            .fr: "Boucle Live HEVC 3,1 s + original 48 Mpx",
            .ja: "3.1秒 HEVCモーション + 48 MPマスター",
            .zhHans: "3.1 秒 HEVC 动态循环 + 48 MP 原图"
        ],
        "demo-live-wave": [
            .es: "Paquete Live de larga exposición (3,0 s)",
            .de: "3,0 s Langzeitbelichtungs-Live-Paket",
            .fr: "Live Photo pose longue (3,0 s)",
            .ja: "3.0秒 長時間露光Liveバンドル",
            .zhHans: "3.0 秒长曝光实况动态包"
        ],
        "demo-live-candle": [
            .es: "Clip Live nocturno de 2,9 s",
            .de: "2,9 s Nacht-Live-Bewegungsclip",
            .fr: "Clip animé Live nocturne (2,9 s)",
            .ja: "2.9秒 ナイトモードLiveクリップ",
            .zhHans: "2.9 秒夜间实况动态短片"
        ],
        "demo-live-rain": [
            .es: "Paquete Live en bucle de 3,0 s",
            .de: "3,0 s Endlosschleifen-Live-Paket",
            .fr: "Boucle rebond Live Photo (3,0 s)",
            .ja: "3.0秒 バウンスループバンドル",
            .zhHans: "3.0 秒来回播放实况包"
        ]
    ]

    // MARK: - Demo Calendar & Spam Event Titles

    private static let calendarTitles: [String: [AppLocale: String]] = [
        "demo-cal-personal": [
            .es: "Personal",
            .de: "Privat",
            .fr: "Personnel",
            .ja: "個人",
            .zhHans: "个人"
        ],
        "demo-cal-holidays": [
            .es: "Festivos",
            .de: "Feiertage",
            .fr: "Jours fériés",
            .ja: "日本の祝日",
            .zhHans: "节假日"
        ],
        "demo-cal-rogue-sub": [
            .es: "Alertas de protección del sistema",
            .de: "Systemschutz-Warnungen",
            .fr: "Alertes de protection système",
            .ja: "システム保護アラート（不審な購読）",
            .zhHans: "系统安全警报（可疑订阅）"
        ]
    ]

    private static let eventTitles: [String: [AppLocale: String]] = [
        "demo-evt-spam-virus": [
            .es: "Alerta falsa: Advertencia de seguridad del iPhone — Toca para limpiar",
            .de: "Warnung: Gefälschte iPhone-Sicherheitsmeldung — Hier tippen",
            .fr: "Alerte : Avertissement de sécurité iPhone — Touchez pour vérifier",
            .ja: "偽の警告: iPhoneセキュリティ通知 — タップして確認",
            .zhHans: "虚假警告：iPhone 安全提醒 — 点按立即处理"
        ],
        "demo-evt-spam-prize": [
            .es: "Ganador seleccionado: Reclama tu premio y pago pendiente",
            .de: "Gewinnbenachrichtigung: Preis & Auszahlung jetzt anfordern",
            .fr: "Gagnant tiré au sort : Réclamez votre récompense immédiate",
            .ja: "当選通知: 賞品と報酬の受け取り手続き",
            .zhHans: "中奖通知：立即领取您的奖励与返现"
        ],
        "demo-evt-sub-scareware": [
            .es: "Aviso del sistema: Cuenta suspendida — Acción inmediata requerida",
            .de: "Systemwarnung: Konto gesperrt — Sofortiges Handeln erforderlich",
            .fr: "Alerte système : Compte suspendu — Action immédiate requise",
            .ja: "システム警告: アカウント停止 — 直ちに対応が必要です",
            .zhHans: "系统警告：账户已暂停 — 需立即验证"
        ]
    ]

    // MARK: - Demo Cleanup History Item Titles

    private static let historyItemTitles: [String: [AppLocale: String]] = [
        "Alps Ridge 4K60 ProRes.mov (4.2 GB → 1.08 GB HEVC)": [
            .es: "Cresta_Alpina_4K60_ProRes.mov (4,2 GB → 1,08 GB HEVC)",
            .de: "Alpenkamm_4K60_ProRes.mov (4,2 GB → 1,08 GB HEVC)",
            .fr: "Crete_Alpine_4K60_ProRes.mov (4,2 Go → 1,08 Go HEVC)",
            .ja: "アルプス山稜_4K60_ProRes.mov (4.2 GB → 1.08 GB HEVC)",
            .zhHans: "阿尔卑斯山脊_4K60_ProRes.mov (4.2 GB → 1.08 GB HEVC)"
        ],
        "Expired Boarding Pass Screenshot": [
            .es: "Captura de tarjeta de embarque caducada",
            .de: "Abgelaufene Bordkarte (Screenshot)",
            .fr: "Capture de carte d’embarquement expirée",
            .ja: "使用済み搭乗券のスクリーンショット",
            .zhHans: "已过期的登机牌截屏"
        ],
        "+12 more screenshots & soft burst frames": [
            .es: "+12 capturas y fotogramas de ráfaga desenfocados más",
            .de: "+12 weitere Screenshots & unscharfe Serienbilder",
            .fr: "+12 autres captures d’écran et clichés flous",
            .ja: "ほかスクリーンショット・連写控え12件",
            .zhHans: "另有 12 张旧截屏与微糊连拍帧"
        ],
        "Harbor Sunset · Live → Crisp Still": [
            .es: "Atardecer en el puerto · Live → Foto fija nítida",
            .de: "Hafen-Sonnenuntergang · Live → Scharfes Standbild",
            .fr: "Coucher de soleil au port · Live → Image fixe nette",
            .ja: "港の夕景 · Live → 高精細静止画",
            .zhHans: "海港日落 · 实况 → 高清静态图"
        ],
        "Garden Espresso · Live → Crisp Still": [
            .es: "Espresso en el jardín · Live → Foto fija nítida",
            .de: "Garten-Espresso · Live → Scharfes Standbild",
            .fr: "Espresso au jardin · Live → Image fixe nette",
            .ja: "テラスのエスプレッソ · Live → 高精細静止画",
            .zhHans: "花园浓缩咖啡 · 实况 → 高清静态图"
        ],
        "City Rain Reflection · Live → Crisp Still": [
            .es: "Reflejo de lluvia urbana · Live → Foto fija nítida",
            .de: "Regenspiegelung in der Stadt · Live → Scharfes Standbild",
            .fr: "Reflets de pluie en ville · Live → Image fixe nette",
            .ja: "雨の街角リフレクション · Live → 高精細静止画",
            .zhHans: "城市雨夜倒影 · 实况 → 高清静态图"
        ]
    ]
}
