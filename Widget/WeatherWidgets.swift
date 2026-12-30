import SwiftUI
import WidgetKit

// MARK: - ویجت اصلی آب‌وهوا

struct WeatherWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: WeatherEntry

    private var snapshot: WeatherSnapshot { entry.snapshot }
    private var tempText: String { "\(Int(snapshot.temperature.rounded()))°" }

    var body: some View {
        switch family {
        case .accessoryInline:
            Text("\(inlineSymbol) \(tempText) \(snapshot.city.nameFa)")
        case .accessoryCircular:
            VStack(spacing: 0) {
                WeatherIcon(kind: snapshot.kind, isDay: snapshot.isDay, size: 22)
                DottedText(text: tempText, height: 16)
            }
            .containerBackground(for: .widget) { HeroBackground(kind: snapshot.kind) }
        #if os(watchOS)
        case .accessoryCorner:
            DottedText(text: tempText, height: 24)
                .widgetLabel {
                    Text("\(snapshot.city.nameFa) ↑\(Int(snapshot.maxTemp.rounded()))° ↓\(Int(snapshot.minTemp.rounded()))°")
                }
                .containerBackground(for: .widget) { HeroBackground(kind: snapshot.kind) }
        #endif
        default: // accessoryRectangular — کارت اصلی و Smart Stack
            HeroCard(snapshot: snapshot, compact: true)
                .containerBackground(for: .widget) { HeroBackground(kind: snapshot.kind) }
        }
    }

    private var inlineSymbol: String {
        switch snapshot.kind {
        case .clear: return "☀️"
        case .partlyCloudy: return "⛅"
        case .cloudy, .fog: return "☁️"
        case .rain, .thunder: return "🌧"
        case .snow: return "🌨"
        case .wind: return "💨"
        }
    }
}

struct WeatherWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "WeatherWidget", intent: SelectCityIntent.self,
                               provider: WeatherProvider()) { entry in
            WeatherWidgetView(entry: entry)
        }
        .configurationDisplayName("آب‌وهوا")
        .description("دمای نقطه‌ای، وضعیت و روند ساعتی شهر انتخابی.")
        #if os(watchOS)
        .supportedFamilies([.accessoryRectangular, .accessoryCircular, .accessoryCorner, .accessoryInline])
        #else
        .supportedFamilies([.accessoryRectangular, .accessoryCircular, .accessoryInline])
        #endif
    }
}

// MARK: - ویجت‌های متریک: کیفیت هوا / UV / رطوبت

enum MetricKind {
    case aqi, uv, humidity

    var title: String {
        switch self {
        case .aqi: return "کیفیت هوا"
        case .uv: return "شاخص UV"
        case .humidity: return "رطوبت"
        }
    }

    var symbol: String {
        switch self {
        case .aqi: return "aqi.medium"
        case .uv: return "sun.max"
        case .humidity: return "drop"
        }
    }
}

struct MetricWidgetView: View {
    @Environment(\.widgetFamily) private var family
    let entry: WeatherEntry
    let metric: MetricKind

    private var tile: (value: String, label: String, color: Color, fraction: Double) {
        let s = entry.snapshot
        switch metric {
        case .aqi:
            let value = s.aqi ?? 0
            let status = MetricStatus.aqi(value)
            return ("\(value)", status.label, status.color, status.fraction)
        case .uv:
            let value = s.uvIndex ?? 0
            let status = MetricStatus.uv(value)
            return ("\(Int(value.rounded()))", status.label, status.color, status.fraction)
        case .humidity:
            let status = MetricStatus.humidity(s.humidity)
            return ("\(s.humidity)%", status.label, status.color, status.fraction)
        }
    }

    var body: some View {
        switch family {
        case .accessoryCircular:
            VStack(spacing: 0) {
                Image(systemName: metric.symbol)
                    .font(.system(size: 13))
                    .foregroundStyle(tile.color)
                DottedText(text: tile.value, height: 15,
                           color: Color(red: 0.10, green: 0.10, blue: 0.12))
            }
            .containerBackground(for: .widget) { Color(red: 0.97, green: 0.97, blue: 0.96) }
        case .accessoryInline:
            Text("\(metric.title): \(tile.value) \(tile.label)")
        default:
            MetricTile(title: metric.title, symbol: metric.symbol,
                       valueText: tile.value, statusFa: tile.label,
                       statusColor: tile.color, tickFraction: tile.fraction,
                       compact: true)
                .containerBackground(for: .widget) { Color(red: 0.97, green: 0.97, blue: 0.96) }
        }
    }
}

struct AQIWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "AQIWidget", intent: SelectCityIntent.self,
                               provider: WeatherProvider()) { entry in
            MetricWidgetView(entry: entry, metric: .aqi)
        }
        .configurationDisplayName("کیفیت هوا")
        .description("شاخص AQI شهر انتخابی با وضعیت رنگی.")
        .supportedFamilies([.accessoryRectangular, .accessoryCircular, .accessoryInline])
    }
}

struct UVWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "UVWidget", intent: SelectCityIntent.self,
                               provider: WeatherProvider()) { entry in
            MetricWidgetView(entry: entry, metric: .uv)
        }
        .configurationDisplayName("شاخص UV")
        .description("شاخص فرابنفش شهر انتخابی.")
        .supportedFamilies([.accessoryRectangular, .accessoryCircular, .accessoryInline])
    }
}

struct HumidityWidget: Widget {
    var body: some WidgetConfiguration {
        AppIntentConfiguration(kind: "HumidityWidget", intent: SelectCityIntent.self,
                               provider: WeatherProvider()) { entry in
            MetricWidgetView(entry: entry, metric: .humidity)
        }
        .configurationDisplayName("رطوبت")
        .description("رطوبت نسبی شهر انتخابی.")
        .supportedFamilies([.accessoryRectangular, .accessoryCircular, .accessoryInline])
    }
}

@main
struct WeatherWidgetBundle: WidgetBundle {
    var body: some Widget {
        WeatherWidget()
        AQIWidget()
        UVWidget()
        HumidityWidget()
    }
}
