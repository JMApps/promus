import SwiftUI
import WidgetKit

// MARK: - Иконки событий

extension WidgetEvent {
    /// SF Symbol для события.
    var symbol: String {
        switch k {
        case "fajr": return "sun.horizon.fill"
        case "dhuhr": return "sun.max.fill"
        case "asr": return "sun.min.fill"
        case "maghrib": return "sunset.fill"
        case "isha": return "moon.stars.fill"
        case "sunrise": return "sunrise.fill"
        case "duha": return "sun.max.fill"
        case "midnight": return "moon.fill"
        case "lastThird": return "sparkles"
        default: return "clock.fill"
        }
    }
}

// MARK: - Вид

/// Выбирает вид по месту, куда добавлен виджет: экран «Домой» или экран блокировки.
struct EventWidgetView: View {
    let entry: EventEntry

    @Environment(\.widgetFamily) private var family

    var body: some View {
        switch family {
        case .accessoryInline:
            AccessoryInlineEventView(entry: entry)
        case .accessoryCircular:
            AccessoryCircularEventView(entry: entry)
        default:
            SmallEventView(entry: entry)
        }
    }
}

// MARK: - Экран блокировки

/// Круглый «кирпичик» на экране блокировки:
///
///      Зухр
///     12:10
///    2:28:46
///
/// Места очень мало (~70 pt), поэтому размеры фиксированные и маленькие.
/// Таймер не ужимается: сжатый таймер iOS может отрисовать статично,
/// поэтому его размер подобран под самую длинную строку «23:59:59».
struct AccessoryCircularEventView: View {
    let entry: EventEntry

    var body: some View {
        Group {
            if let event = entry.event {
                VStack(spacing: 0) {
                    Text(event.n)
                        .font(.system(size: 11, weight: .semibold, design: .rounded))
                        .lineLimit(1)
                        .minimumScaleFactor(0.7)
                        .widgetAccentable()

                    Text(event.s)
                        .font(.system(size: 17, weight: .bold, design: .rounded))
                        .monospacedDigit()
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)

                    Text(event.date, style: .timer)
                        .font(.system(size: 10, weight: .medium, design: .rounded))
                        .monospacedDigit()
                        .lineLimit(1)
                        .multilineTextAlignment(.center)
                }
                .padding(6)
            } else {
                Image(systemName: "arrow.clockwise")
                    .font(.system(size: 20, weight: .semibold))
            }
        }
        // Прозрачный фон: только текст поверх обоев, без подложки.
        .containerBackground(for: .widget) { Color.clear }
    }
}

/// Строка над часами: «☀︎ Зухр 12:06 · 5:43:00».
/// Система показывает здесь только одну строку текста и иконку.
struct AccessoryInlineEventView: View {
    let entry: EventEntry

    var body: some View {
        Group {
            if let event = entry.event {
                Label {
                    Text("\(event.n) \(event.s) · \(event.date, style: .timer)")
                } icon: {
                    Image(systemName: event.symbol)
                }
            } else {
                Label("Откройте приложение", systemImage: "arrow.clockwise")
            }
        }
        .containerBackground(for: .widget) { Color.clear }
    }
}

// MARK: - Экран «Домой»

/// Маленький виджет, всё по центру:
///
///     ☀︎ Зухр
///      12:06
///     5:43:00
///
/// Размеры шрифтов считаются от ширины виджета, поэтому пропорции
/// одинаковые на любом iPhone (маленький виджет бывает от ~141 до ~170 pt).
struct SmallEventView: View {
    let entry: EventEntry

    @Environment(\.colorScheme) private var systemScheme

    var body: some View {
        let palette = ResolvedPalette.resolve(entry.theme, system: systemScheme)

        GeometryReader { geo in
            let w = geo.size.width

            Group {
                if let event = entry.event {
                    VStack(spacing: 0) {
                        HStack(spacing: w * 0.035) {
                            Image(systemName: event.symbol)
                                .font(.system(size: w * 0.12, weight: .semibold))
                                .symbolRenderingMode(.hierarchical)
                            Text(event.n)
                                .font(.system(size: w * 0.16, weight: .semibold, design: .rounded))
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                        }
                        .foregroundStyle(palette.accent)
                        .widgetAccentable()

                        Spacer(minLength: 0)

                        Text(event.s)
                            .font(.system(size: w * 0.32, weight: .bold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(palette.fg)
                            .lineLimit(1)
                            .minimumScaleFactor(0.6)

                        Spacer(minLength: 0)

                        // Встроенный таймер до даты события (как в старом виджете).
                        Text(event.date, style: .timer)
                            .font(.system(size: w * 0.15, weight: .semibold, design: .rounded))
                            .monospacedDigit()
                            .foregroundStyle(palette.timer)
                            .lineLimit(1)
                            .multilineTextAlignment(.center)
                    }
                    .padding(.vertical, w * 0.04)
                } else {
                    VStack(spacing: w * 0.06) {
                        Image(systemName: "arrow.clockwise.circle.fill")
                            .font(.system(size: w * 0.2))
                            .foregroundStyle(palette.accent)
                            .widgetAccentable()
                        Text("Откройте приложение, чтобы обновить время")
                            .font(.system(size: w * 0.1, weight: .medium, design: .rounded))
                            .foregroundStyle(palette.fg)
                            .multilineTextAlignment(.center)
                            .minimumScaleFactor(0.7)
                    }
                }
            }
            .frame(width: geo.size.width, height: geo.size.height)
        }
        .containerBackground(for: .widget) {
            ZStack {
                palette.bg

                // Мягкий градиент от цвета акцента сверху к фону приложения.
                LinearGradient(
                    colors: [palette.accent.opacity(0.14), palette.bg.opacity(0)],
                    startPoint: .topLeading,
                    endPoint: .bottomTrailing
                )

                // Двойная окантовка. ContainerRelativeShape повторяет скругление
                // самого виджета, поэтому углы рамки всегда концентричны краю
                // на любом iPhone.
                ContainerRelativeShape()
                    .inset(by: 6)
                    .strokeBorder(
                        LinearGradient(
                            colors: [palette.accent.opacity(0.65), palette.accent.opacity(0.2)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1.5
                    )

                ContainerRelativeShape()
                    .inset(by: 10)
                    .strokeBorder(palette.accent.opacity(0.18), lineWidth: 0.75)
            }
        }
    }
}

// MARK: - Виджеты

struct PrayersWidget: Widget {
    /// = HomeWidgetSync.prayersWidgetKind
    let kind = "PrayersWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: EventProvider(kind: .prayers)) { entry in
            EventWidgetView(entry: entry)
        }
        .configurationDisplayName("Молитвы")
        .description("Ближайшая молитва и время до неё")
        .supportedFamilies([.systemSmall, .accessoryCircular, .accessoryInline])
    }
}

struct SunnahWidget: Widget {
    /// = HomeWidgetSync.sunnahWidgetKind
    let kind = "SunnahWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: EventProvider(kind: .sunnah)) { entry in
            EventWidgetView(entry: entry)
        }
        .configurationDisplayName("Восход и ночь")
        .description("Восход, Ад-Духа, полночь и тахаджуд")
        .supportedFamilies([.systemSmall, .accessoryCircular, .accessoryInline])
    }
}

// MARK: - Превью

#Preview("Молитвы", as: .systemSmall) {
    PrayersWidget()
} timeline: {
    EventEntry(
        date: .now,
        event: WidgetEvent(
            k: "dhuhr",
            n: "Зухр",
            t: Date.now.addingTimeInterval(5 * 3600 + 43 * 60).timeIntervalSince1970,
            s: "12:06"
        ),
        theme: nil
    )
    EventEntry(date: .now, event: nil, theme: nil)
}

#Preview("Восход и ночь", as: .systemSmall) {
    SunnahWidget()
} timeline: {
    EventEntry(
        date: .now,
        event: WidgetEvent(
            k: "midnight",
            n: "Полночь",
            t: Date.now.addingTimeInterval(15 * 3600 + 49 * 60).timeIntervalSince1970,
            s: "23:30"
        ),
        theme: nil
    )
}

#Preview("Экран блокировки", as: .accessoryCircular) {
    PrayersWidget()
} timeline: {
    EventEntry(
        date: .now,
        event: WidgetEvent(
            k: "dhuhr",
            n: "Зухр",
            t: Date.now.addingTimeInterval(2 * 3600 + 28 * 60).timeIntervalSince1970,
            s: "12:10"
        ),
        theme: nil
    )
}
