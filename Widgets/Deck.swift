import AppIntents
import WidgetKit
import SwiftUI

enum Key: Int {
    case quieter = 25, louder = 24, mute = 164, play = 85, rewind = 89, forward = 90
    case home = 3, back = 4, up = 19, down = 20, left = 21, right = 22, ok = 23
    case previous = 88, next = 87, captions = 175, audio = 222, settings = 176, menu = 82
    var description: (String, String) {
        switch self {
        case .quieter: return ("minus","Тише")
        case .louder: return ("plus","Громче")
        case .mute: return ("speaker.slash.fill","Выключить или вернуть звук")
        case .play: return ("playpause.fill","Пуск или пауза")
        case .rewind: return ("backward.fill","Перемотка назад")
        case .forward: return ("forward.fill","Перемотка вперёд")
        case .home: return ("house.fill","Домой")
        case .back: return ("arrow.uturn.left","Назад")
        case .up: return ("chevron.up","Вверх")
        case .down: return ("chevron.down","Вниз")
        case .left: return ("chevron.left","Влево")
        case .right: return ("chevron.right","Вправо")
        case .ok: return ("checkmark","Выбрать")
        case .previous: return ("backward.end.fill","Предыдущий трек")
        case .next: return ("forward.end.fill","Следующий трек")
        case .captions: return ("captions.bubble.fill","Субтитры")
        case .audio: return ("waveform","Аудиодорожка")
        case .settings: return ("gearshape.fill","Настройки ТВ")
        case .menu: return ("line.3.horizontal","Меню")
        }
    }
}

enum Layout: String { case lock, sound, movie, full, main }
struct Deck: View {
    let layout: Layout
    let config: Settings
    @Environment(\.widgetRenderingMode) private var rendering
    @Environment(\.widgetFamily) private var family
    var color: Color { config.finish.tint }
    var lock: Bool { family == .accessoryRectangular || family == .accessoryCircular }
    var plain: Bool { lock || rendering != .fullColor }
    var ink: Color { plain ? .primary : .white }
    var quick: Key { config.quick.key }
    var compact: Bool { config.density == .compact }
    var gap: CGFloat { lock ? 2 : 5 }
    var largePortrait: Bool {
        if #available(iOS 27.0, *) { return family == .systemExtraLargePortrait }
        return false
    }
    var iconSize: CGFloat {
        if lock { return layout == .lock || layout == .sound ? 21 : 16 }
        if largePortrait { return 31 }
        if family == .systemSmall { return compact ? 21 : 25 }
        return family == .systemLarge ? 27 : 25
    }
    var circle: Key {
        switch config.circle {
        case .quieter: return .quieter
        case .louder: return .louder
        case .favorite: return quick
        }
    }
    func key(_ key: Key, hot: Bool = false) -> some View {
        let n = key == .quieter || key == .louder ? config.step.count : 1
        let label = Image(systemName: key.description.0)
            .symbolRenderingMode(.monochrome)
            .font(.system(size: iconSize, weight: .bold))
            .foregroundStyle(hot && !plain ? Color.black : ink)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(hot && !plain ? color : ink.opacity(hot ? 0.36 : (lock ? 0.21 : 0.13)),
                        in: RoundedRectangle(cornerRadius: lock ? 9 : 16, style: .continuous))
            .contentShape(Rectangle())
        return Group {
            if family == .accessoryCircular {
                label.widgetURL(URL(string:"kadrhandset://key/\(key.rawValue)/\(n)"))
            } else {
                Link(destination: URL(string:"kadrhandset://key/\(key.rawValue)/\(n)")!) { label }
            }
        }
        .accessibilityLabel(Text(key.description.1))
    }
    func row(_ keys: [Key], accent: Key? = nil) -> some View {
        HStack(spacing: gap) {
            ForEach(keys.indices, id:\.self) { i in
                key(keys[i], hot: keys[i] == accent)
            }
        }
    }
    @ViewBuilder private var six: some View {
        row([.rewind,.play,.forward],accent:.play)
        row([.quieter,quick == .play ? .mute : quick,.louder],accent:quick)
    }
    @ViewBuilder private var eight: some View {
        row([.back,.rewind,.forward,.home])
        row([.quieter,quick == .play ? .mute : quick,.play,.louder],accent:.play)
    }
    var body: some View {
        VStack(spacing: gap) {
            switch family {
            case .accessoryCircular:
                key(circle,hot:true)
            case .accessoryRectangular:
                if layout == .sound {
                    row([.back,.rewind,.forward,.home])
                } else if layout == .movie {
                    six
                } else if layout == .full {
                    eight
                } else {
                    row([.quieter,quick,quick == .play ? .mute : .play,.louder],accent:quick)
                }
            case .systemSmall:
                if compact {
                    six
                } else {
                    row([.quieter,.louder])
                    row([quick, quick == .play ? .mute : .play],accent:quick)
                }
            case .systemMedium:
                if compact { eight } else { six }
            default:
                row([.back,.up,.home])
                row([.left,.ok,.right],accent:.ok)
                row([.menu,.down,.settings])
                if compact && !largePortrait {
                    row([.previous,.rewind,.play,.forward,.next],accent:.play)
                    row([.quieter,.captions,.mute,.audio,.louder],accent:.mute)
                } else {
                    if largePortrait { row([.previous,.captions,.audio,.next]) }
                    row([.rewind,.play,.forward],accent:.play)
                    row([.quieter,quick == .play ? .mute : quick,.louder],accent:quick)
                }
            }
        }
        .padding(.horizontal, lock ? 0 : 9)
        .padding(.vertical, lock ? 0 : 9)
        .containerBackground(for: .widget) {
            if !lock {
                ZStack {
                    Color(red:0.065,green:0.07,blue:0.09)
                    LinearGradient(colors:[color.opacity(0.16),.clear],startPoint:.topLeading,endPoint:.bottomTrailing)
                }
            }
        }
    }
}

// Only the primary kind can occupy Home Screen space. Accessory layouts stay under the clock.
struct MoviePanel: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind:"Kadr.Six.v2", intent:Settings.self, provider:Provider()) { snapshot in
            Deck(layout:.movie,config:snapshot.config)
        }.configurationDisplayName("Кино · 6 кнопок")
         .description("Громкость, пауза, перемотка и быстрая кнопка.")
         .supportedFamilies([.accessoryRectangular]).contentMarginsDisabled()
    }
}
struct FullPanel: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind:"Kadr.Eight.v2", intent:Settings.self, provider:Provider()) { snapshot in
            Deck(layout:.full,config:snapshot.config)
        }.configurationDisplayName("Пульт · 8 кнопок")
         .description("Звук, плеер, возврат и домашний экран.")
         .supportedFamilies([.accessoryRectangular]).contentMarginsDisabled()
    }
}
struct LockPanel: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind:"Kadr.lock", intent:Settings.self, provider:Provider()) { snapshot in
            Deck(layout:.lock,config:snapshot.config)
        }.configurationDisplayName("А · Громкость и пауза")
         .description("Одна назначаемая кнопка или компактный ряд.")
         .supportedFamilies([.accessoryCircular,.accessoryRectangular]).contentMarginsDisabled()
    }
}
struct SoundPanel: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind:"Kadr.sound", intent:Settings.self, provider:Provider()) { snapshot in
            Deck(layout:.sound,config:snapshot.config)
        }.configurationDisplayName("Б · Перемотка и возврат")
         .description("Под часами поставьте рядом с панелью А.")
         .supportedFamilies([.accessoryRectangular]).contentMarginsDisabled()
    }
}
struct NavigationPanel: Widget {
    private var sizes: [WidgetFamily] {
        var result: [WidgetFamily] = [.systemSmall, .systemMedium, .systemLarge]
        if #available(iOS 27.0, *) { result.append(.systemExtraLargePortrait) }
        return result
    }
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind:"Kadr.Home.v3", intent:Settings.self, provider:Provider()) { snapshot in
            Deck(layout:.main,config:snapshot.config)
        }.configurationDisplayName("Пульт ТВ · все размеры")
         .description("Выберите размер. В настройках можно увеличить кнопки или добавить команды.")
         .supportedFamilies(sizes).contentMarginsDisabled()
    }
}
@main
struct RemoteWidgets: WidgetBundle {
    var body: some Widget {
        NavigationPanel()
        LockPanel()
        SoundPanel()
        FullPanel()
        MoviePanel()
    }
}
