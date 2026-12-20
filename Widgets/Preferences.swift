import AppIntents
import WidgetKit
import SwiftUI

enum Finish: String, AppEnum {
    case coral, ice, mint, mono
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Оформление"
    static var caseDisplayRepresentations: [Finish: DisplayRepresentation] = [
        .coral: "Коралл", .ice: "Лёд", .mint: "Мята", .mono: "Графит"
    ]
    var tint: Color {
        switch self {
        case .coral: return Color(red: 1, green: 0.39, blue: 0.32)
        case .ice: return Color(red: 0.39, green: 0.71, blue: 1)
        case .mint: return Color(red: 0.31, green: 0.88, blue: 0.73)
        case .mono: return .white
        }
    }
}

enum Favorite: String, AppEnum {
    case mute, pause, home, back, captions, audio, settings, previous, next
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Быстрая кнопка"
    static var caseDisplayRepresentations: [Favorite: DisplayRepresentation] = [
        .mute: "Без звука", .pause: "Пуск / пауза", .home: "Домой", .back: "Назад",
        .captions: "Субтитры", .audio: "Аудиодорожка", .settings: "Настройки ТВ",
        .previous: "Предыдущий трек", .next: "Следующий трек"
    ]
    var key: Key {
        switch self {
        case .mute: return .mute
        case .pause: return .play
        case .home: return .home
        case .back: return .back
        case .captions: return .captions
        case .audio: return .audio
        case .settings: return .settings
        case .previous: return .previous
        case .next: return .next
        }
    }
}
enum RoundAction: String, AppEnum {
    case quieter, louder, favorite
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Круглая кнопка"
    static var caseDisplayRepresentations: [RoundAction: DisplayRepresentation] = [
        .quieter: "Тише", .louder: "Громче", .favorite: "Быстрая кнопка"
    ]
}
enum Increment: String, AppEnum {
    case one, two, three
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Шаг громкости"
    static var caseDisplayRepresentations: [Increment: DisplayRepresentation] = [
        .one: "1 деление", .two: "2 деления", .three: "3 деления"
    ]
    var count: Int { self == .one ? 1 : (self == .two ? 2 : 3) }
}
enum Density: String, AppEnum {
    case spacious, compact
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Кнопки"
    static var caseDisplayRepresentations: [Density: DisplayRepresentation] = [
        .spacious: "Крупнее", .compact: "Больше команд"
    ]
}
enum LockKeys: String, AppEnum {
    case sound, transport, cinema, full
    static var typeDisplayRepresentation: TypeDisplayRepresentation = "Под часами"
    static var caseDisplayRepresentations: [LockKeys: DisplayRepresentation] = [
        .sound: "А · Громкость и пауза", .transport: "Б · Перемотка и возврат",
        .cinema: "Кино · 6 кнопок", .full: "Пульт · 8 кнопок"
    ]
}
struct Settings: WidgetConfigurationIntent {
    @Parameter(title: "Под часами", default: .sound) var lockKeys: LockKeys
    @Parameter(title: "На экране «Домой»", default: .spacious) var density: Density
    static var title: LocalizedStringResource = "Настроить пульт"
    @Parameter(title: "Шаг громкости", default: .one) var step: Increment
    @Parameter(title: "Быстрая кнопка", default: .mute) var quick: Favorite
    @Parameter(title: "Круглая кнопка под часами", default: .louder) var circle: RoundAction
    @Parameter(title: "Оформление главного экрана", default: .coral) var finish: Finish
}
struct Snapshot: TimelineEntry {
    let date = Date()
    let config: Settings
}
struct Provider: AppIntentTimelineProvider {
    func placeholder(in context: Context) -> Snapshot { Snapshot(config: Settings()) }
    func snapshot(for configuration: Settings, in context: Context) async -> Snapshot { Snapshot(config: configuration) }
    func timeline(for configuration: Settings, in context: Context) async -> Timeline<Snapshot> {
        Timeline(entries: [Snapshot(config: configuration)], policy: .never)
    }
}
