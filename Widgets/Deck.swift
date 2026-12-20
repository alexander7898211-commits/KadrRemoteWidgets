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

enum Layout: String { case lock, sound, movie, full }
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
    var gap: CGFloat { lock ? 3 : 7 }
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
            .font(.system(size: lock ? 17 : 19, weight: .semibold))
            .foregroundStyle(hot && !plain ? Color.black : ink)
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(hot && !plain ? color : ink.opacity(hot ? 0.26 : 0.105),
                        in: RoundedRectangle(cornerRadius: lock ? 12 : 16, style: .continuous))
            .contentShape(Rectangle())
        return Group {
            if config.open && family == .accessoryCircular {
                label.widgetURL(URL(string:"kadrhandset://key/\(key.rawValue)/\(n)"))
            } else if config.open {
                Link(destination: URL(string:"kadrhandset://key/\(key.rawValue)/\(n)")!) { label }
            } else {
                Button(intent: RemotePress(key.rawValue,n)) { label }.buttonStyle(.plain)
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
    func heading(_ title: String) -> some View {
        HStack(spacing: 6) {
            Image(systemName:"tv.fill").foregroundStyle(plain ? ink : color).widgetAccentable()
            Text(title).fontWeight(.semibold).lineLimit(1).minimumScaleFactor(0.7)
            Spacer(minLength: 0)
            if config.step.count > 1 { Text("×\(config.step.count)").foregroundStyle(ink.opacity(0.72)) }
        }
        .font(.system(size: 13, weight:.medium, design:.rounded)).foregroundStyle(ink)
    }
    var body: some View {
        VStack(spacing: gap) {
            switch family {
            case .accessoryCircular:
                key(circle,hot:true)
            case .accessoryRectangular:
                if layout == .movie {
                    row([.quieter,.rewind,.forward,.louder])
                } else if layout == .full {
                    row([.quieter,.back,.home,.louder])
                } else {
                    row([.quieter,quick,quick == .play ? .mute : .play,.louder],accent:quick)
                }
            case .systemSmall:
                heading(layout == .movie ? "Кино" : "Пульт")
                row([.quieter,.louder])
                row([quick, quick == .play ? .mute : .play],accent:quick)
            case .systemMedium:
                heading(layout == .full ? "Навигация" : "Кинопульт")
                if layout == .full {
                    row([.left,.up,.ok,.down,.right],accent:.ok)
                } else {
                    row([.previous,.rewind,.play,.forward,.next],accent:.play)
                }
                row([.quieter,quick == .back ? .mute : .back,quick,quick == .home ? .settings : .home,.louder],accent:quick)
            default:
                heading("Пульт")
                row([.back,.up,.home])
                row([.left,.ok,.right],accent:.ok)
                row([.menu,.down,.settings])
                row([.previous,.rewind,.play,.forward,.next],accent:.play)
                row([.quieter,quick == .captions ? .mute : .captions,quick,quick == .audio ? .settings : .audio,.louder],accent:quick)
            }
        }
        .padding(.horizontal, lock ? 1 : 14)
        .padding(.vertical, lock ? 3 : 13)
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

@MainActor
private func panel(_ layout: Layout, _ families: [WidgetFamily], _ name: LocalizedStringKey,
                   _ hint: LocalizedStringKey) -> some WidgetConfiguration {
    AppIntentConfiguration(kind:"Kadr." + layout.rawValue, intent:Settings.self, provider:Provider()) { entry in
        Deck(layout:layout,config:entry.config)
    }
    .configurationDisplayName(name)
    .description(hint)
    .supportedFamilies(families)
    .contentMarginsDisabled()
}
struct LockPanel: Widget {
    var body: some WidgetConfiguration {
        panel(.lock,[.accessoryCircular,.accessoryRectangular],"Пульт под часами","Круглая кнопка на выбор или ряд с громкостью и паузой.")
    }
}
struct SoundPanel: Widget {
    var body: some WidgetConfiguration {
        panel(.sound,[.systemSmall,.systemMedium,.systemLarge],"Пульт ТВ","Громкость, плеер и навигация. Выберите размер.")
    }
}
struct MoviePanel: Widget {
    var body: some WidgetConfiguration {
        panel(.movie,[.systemMedium,.systemSmall,.systemLarge,.accessoryRectangular],"Кинопульт","Громкость, пауза и перемотка.")
    }
}
struct FullPanel: Widget {
    var body: some WidgetConfiguration {
        panel(.full,[.systemLarge,.systemMedium,.systemSmall,.accessoryRectangular],"Навигация","Стрелки, выбор, настройки ТВ и громкость.")
    }
}
@main
struct RemoteWidgets: WidgetBundle {
    var body: some Widget {
        LockPanel()
        SoundPanel()
        MoviePanel()
        FullPanel()
    }
}
