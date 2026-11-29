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

/// Маленький виджет:
///
///     ☀︎ Зухр
///     12:06
///     ⏳ -5:43:00
struct EventWidgetView: View {
    let entry: EventEntry

    @Environment(\.colorScheme) private var systemScheme

    var body: some View {
        let palette = ResolvedPalette.resolve(entry.theme, system: systemScheme)

        Group {
            if let event = entry.event {
                VStack(alignment: .leading, spacing: 0) {
                    // Иконка и название
                    HStack(spacing: 5) {
                        Image(systemName: event.symbol)
                            .font(.system(size: 13, weight: .semibold))
                            .symbolRenderingMode(.hierarchical)
                        Text(event.n)
                            .font(.system(size: 15, weight: .semibold, design: .rounded))
                            .lineLimit(1)
                            .minimumScaleFactor(0.8)
                    }
                    .foregroundStyle(palette.accent)
                    .widgetAccentable()

                    Spacer(minLength: 0)

                    // Время события
                    Text(event.s)
                        .font(.system(size: 40, weight: .semibold, design: .rounded))
                        .monospacedDigit()
                        .foregroundStyle(palette.fg)
                        .lineLimit(1)
                        .minimumScaleFactor(0.6)
                        .contentTransition(.numericText())

                    Spacer(minLength: 0)

                    // Встроенный таймер до даты события, без начала интервала:
                    // тикает сразу, даже если запись отрисована заранее.
                    // В момент события таймлайн переключится на следующее.
                    HStack(spacing: 4) {
                        Image(systemName: "hourglass")
                            .font(.system(size: 12, weight: .semibold))
                        Text("-\(Text(event.date, style: .timer))")
                            .font(.system(size: 17, weight: .medium, design: .rounded))
                            .monospacedDigit()
                            .lineLimit(1)
                            .multilineTextAlignment(.leading)
                    }
                    .foregroundStyle(palette.muted)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            } else {
                VStack(alignment: .leading, spacing: 6) {
                    Image(systemName: "arrow.clockwise.circle.fill")
                        .font(.system(size: 26))
                        .foregroundStyle(palette.accent)
                        .widgetAccentable()
                    Spacer(minLength: 0)
                    Text("Откройте приложение, чтобы обновить время")
                        .font(.system(size: 14, weight: .medium, design: .rounded))
                        .foregroundStyle(palette.fg)
                        .multilineTextAlignment(.leading)
                }
                .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .leading)
            }
        }
        .containerBackground(for: .widget) {
            // Мягкий градиент от цвета акцента сверху к фону приложения.
            LinearGradient(
                colors: [palette.accent.opacity(0.12), palette.bg],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )
            .background(palette.bg)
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
                .environment(\.locale, Locale(identifier: "ru_RU"))
        }
        .configurationDisplayName("Намазы")
        .description("Ближайший намаз и время до него")
        .supportedFamilies([.systemSmall])
    }
}

struct SunnahWidget: Widget {
    /// = HomeWidgetSync.sunnahWidgetKind
    let kind = "SunnahWidget"

    var body: some WidgetConfiguration {
        StaticConfiguration(kind: kind, provider: EventProvider(kind: .sunnah)) { entry in
            EventWidgetView(entry: entry)
                .environment(\.locale, Locale(identifier: "ru_RU"))
        }
        .configurationDisplayName("Восход и ночь")
        .description("Восход, Ад-Духа, полночь и последняя треть ночи")
        .supportedFamilies([.systemSmall])
    }
}

// MARK: - Превью

#Preview("Намазы", as: .systemSmall) {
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
