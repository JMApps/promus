import SwiftUI
import WidgetKit

// MARK: - Данные из приложения (HomeWidgetSync в Dart)

struct WidgetEvent: Decodable {
    /// Ключ: fajr, dhuhr, asr, maghrib, isha, sunrise, duha, midnight, lastThird.
    /// Необязательный — для совместимости с данными без него.
    let k: String?
    /// Название: «Зухр», «Восход»…
    let n: String
    /// Момент события, секунды Unix.
    let t: TimeInterval
    /// Время строкой в формате пользователя (12/24 ч).
    let s: String

    var date: Date { Date(timeIntervalSince1970: t) }
}

struct WidgetPalette: Decodable {
    let bg: String
    let fg: String
    let accent: String
    let muted: String
    /// Цвет оставшегося времени. Необязательный — для данных старого формата.
    let timer: String?
}

struct WidgetTheme: Decodable {
    /// system / light / dark — как в настройках приложения.
    let mode: String
    let light: WidgetPalette
    let dark: WidgetPalette
}

struct WidgetPayload: Decodable {
    let v: Int
    let theme: WidgetTheme
    let prayers: [WidgetEvent]
    let sunnah: [WidgetEvent]
}

enum WidgetStore {
    /// Должны совпадать с HomeWidgetSync.appGroupId и HomeWidgetSync.dataKey.
    static let appGroupId = "group.taqweem.apps.promus"
    static let dataKey = "widget_events"
    static let formatVersion = 1

    static func load() -> WidgetPayload? {
        guard
            let json = UserDefaults(suiteName: appGroupId)?.string(forKey: dataKey),
            let data = json.data(using: .utf8),
            let payload = try? JSONDecoder().decode(WidgetPayload.self, from: data),
            payload.v == formatVersion
        else { return nil }
        return payload
    }
}

// MARK: - Таймлайн

enum EventKind {
    case prayers
    case sunnah
}

struct EventEntry: TimelineEntry {
    let date: Date
    /// nil — данных нет или они закончились: просим открыть приложение.
    let event: WidgetEvent?
    let theme: WidgetTheme?
}

struct EventProvider: TimelineProvider {
    let kind: EventKind

    /// Сколько смен события класть в один таймлайн. Когда он закончится,
    /// WidgetKit сам запросит новый (policy: .atEnd).
    private let maxEntries = 30

    func placeholder(in context: Context) -> EventEntry {
        EventEntry(
            date: .now,
            event: WidgetEvent(
                k: kind == .prayers ? "dhuhr" : "sunrise",
                n: kind == .prayers ? "Зухр" : "Восход",
                t: Date.now.addingTimeInterval(5 * 3600 + 43 * 60).timeIntervalSince1970,
                s: "12:06"
            ),
            theme: nil
        )
    }

    func getSnapshot(in context: Context, completion: @escaping (EventEntry) -> Void) {
        completion(entries(from: .now).first ?? placeholder(in: context))
    }

    func getTimeline(in context: Context, completion: @escaping (Timeline<EventEntry>) -> Void) {
        completion(Timeline(entries: entries(from: .now), policy: .atEnd))
    }

    /// Первое событие позже текущего момента, затем смена в момент каждого события.
    private func entries(from now: Date) -> [EventEntry] {
        guard let payload = WidgetStore.load() else {
            return [EventEntry(date: now, event: nil, theme: nil)]
        }

        let all = kind == .prayers ? payload.prayers : payload.sunnah
        let upcoming = all.filter { $0.date > now }
        guard let first = upcoming.first else {
            return [EventEntry(date: now, event: nil, theme: payload.theme)]
        }

        var result = [EventEntry(date: now, event: first, theme: payload.theme)]
        let count = min(upcoming.count, maxEntries)
        for i in 1..<count {
            // Как только наступило событие i-1, показываем событие i.
            result.append(EventEntry(date: upcoming[i - 1].date, event: upcoming[i], theme: payload.theme))
        }

        // Данные закончились раньше, чем таймлайн: после последнего события
        // просим открыть приложение.
        if upcoming.count <= maxEntries, let last = upcoming.last {
            result.append(EventEntry(date: last.date, event: nil, theme: payload.theme))
        }
        return result
    }
}

// MARK: - Цвета

extension Color {
    /// "#RRGGBB"
    init(hex: String) {
        let value = UInt64(hex.trimmingCharacters(in: CharacterSet(charactersIn: "#")), radix: 16) ?? 0
        self.init(
            red: Double((value >> 16) & 0xFF) / 255,
            green: Double((value >> 8) & 0xFF) / 255,
            blue: Double(value & 0xFF) / 255
        )
    }
}

struct ResolvedPalette {
    let bg: Color
    let fg: Color
    let accent: Color
    let muted: Color
    let timer: Color

    /// Пока данных нет — системные цвета.
    static let fallback = ResolvedPalette(
        bg: Color(.systemBackground),
        fg: .primary,
        accent: .accentColor,
        muted: .secondary,
        timer: .red
    )

    init(bg: Color, fg: Color, accent: Color, muted: Color, timer: Color) {
        self.bg = bg
        self.fg = fg
        self.accent = accent
        self.muted = muted
        self.timer = timer
    }

    init(_ p: WidgetPalette) {
        self.init(
            bg: Color(hex: p.bg),
            fg: Color(hex: p.fg),
            accent: Color(hex: p.accent),
            muted: Color(hex: p.muted),
            timer: Color(hex: p.timer ?? p.muted)
        )
    }

    /// Тема как в приложении: принудительно светлая/тёмная или как в системе.
    static func resolve(_ theme: WidgetTheme?, system: ColorScheme) -> ResolvedPalette {
        guard let theme else { return .fallback }
        switch theme.mode {
        case "light": return ResolvedPalette(theme.light)
        case "dark": return ResolvedPalette(theme.dark)
        default: return ResolvedPalette(system == .dark ? theme.dark : theme.light)
        }
    }
}
