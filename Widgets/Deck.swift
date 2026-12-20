import AppIntents
import WidgetKit
import SwiftUI

enum Key: Int {
    case quieter = 25, louder = 24, mute = 164, play = 85, rewind = 89, forward = 90
    case home = 3, back = 4, up = 19, down = 20, left = 21, right = 22, ok = 23
    case dim = 220, brighten = 221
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
        case .dim: return ("sun.min.fill","Темнее")
        case .brighten: return ("sun.max.fill","Ярче")
        }
    }
}

enum Layout: String { case lock, sound, movie, full }
struct Deck: View {
    let layout: Layout
    let config: Settings
    @Environment(\.widgetRenderingMode) private var rendering
    var color: Color { config.finish.tint }
    var lock: Bool { layout == .lock }
    var plain: Bool { lock || rendering != .fullColor }
    var ink: Color { plain ? .primary : .white }
    var quick: Key { config.quick.key }
    var gap: CGFloat { lock ? 4 : 7 }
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
            if config.open {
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
            switch layout {
            case .lock:
                row([.quieter,quick,.louder],accent:quick)
            case .sound:
                heading("Звук")
                row([.quieter,.louder])
                key(quick,hot:true)
            case .movie:
                heading("Кинопульт")
                row([.rewind,.play,.forward],accent:.play)
                row([.quieter,quick == .play ? .mute : quick,.louder],accent:quick == .play ? nil : quick)
            case .full:
                heading("Пульт")
                row([quick == .back ? .mute : .back,.up,quick == .home ? .mute : .home])
                row([.left,.ok,.right],accent:.ok)
                row([.dim,.down,.brighten])
                row([.rewind,quick == .play ? .mute : .play,.forward])
                row([.quieter,quick,.louder],accent:quick)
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
private func panel(_ layout: Layout, _ family: WidgetFamily, _ name: LocalizedStringKey,
                   _ hint: LocalizedStringKey) -> some WidgetConfiguration {
    AppIntentConfiguration(kind:"Kadr." + layout.rawValue, intent:Settings.self, provider:Provider()) { entry in
        Deck(layout:layout,config:entry.config)
    }
    .configurationDisplayName(name)
    .description(hint)
    .supportedFamilies([family])
    .contentMarginsDisabled()
}
struct LockPanel: Widget {
    var body: some WidgetConfiguration {
        panel(.lock,.accessoryRectangular,"Звук на экране блокировки","Тише, быстрая кнопка и громче.")
    }
}
struct SoundPanel: Widget {
    var body: some WidgetConfiguration {
        panel(.sound,.systemSmall,"Звук","Громкость телевизора и любимая кнопка.")
    }
}
struct MoviePanel: Widget {
    var body: some WidgetConfiguration {
        panel(.movie,.systemMedium,"Кинопульт","Громкость, пауза и перемотка.")
    }
}
struct FullPanel: Widget {
    var body: some WidgetConfiguration {
        panel(.full,.systemLarge,"Пульт","Стрелки, выбор, яркость, воспроизведение и громкость.")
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
