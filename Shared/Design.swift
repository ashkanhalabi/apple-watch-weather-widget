import SwiftUI

// MARK: - آیکون ابر و خورشید نرم (بدون دارایی کپی‌شده)

struct WeatherIcon: View {
    let kind: WeatherKind
    let isDay: Bool
    var size: CGFloat = 44

    var body: some View {
        ZStack {
            if kind == .clear || kind == .partlyCloudy {
                Circle()
                    .fill(RadialGradient(
                        colors: [Color(red: 1.0, green: 0.85, blue: 0.35),
                                 Color(red: 0.95, green: 0.55, blue: 0.15)],
                        center: .center, startRadius: 1, endRadius: size * 0.32))
                    .frame(width: size * 0.58, height: size * 0.58)
                    .offset(x: size * 0.20, y: -size * 0.20)
            }
            if kind != .clear {
                cloud
            }
            if kind == .rain || kind == .thunder {
                rainStreaks
            }
            if kind == .snow {
                snowDots
            }
        }
        .frame(width: size, height: size)
        .accessibilityHidden(true)
    }

    private var cloud: some View {
        ZStack {
            Ellipse().frame(width: size * 0.72, height: size * 0.42)
                .offset(y: size * 0.14)
            Circle().frame(width: size * 0.44, height: size * 0.44)
                .offset(x: -size * 0.14, y: -size * 0.02)
            Circle().frame(width: size * 0.36, height: size * 0.36)
                .offset(x: size * 0.16, y: size * 0.02)
        }
        .foregroundStyle(LinearGradient(
            colors: [.white, Color(red: 0.88, green: 0.92, blue: 0.97)],
            startPoint: .top, endPoint: .bottom))
        .shadow(color: .black.opacity(0.15), radius: size * 0.05, y: size * 0.03)
    }

    private var rainStreaks: some View {
        HStack(spacing: size * 0.13) {
            ForEach(0..<3, id: \.self) { _ in
                Capsule()
                    .fill(Color(red: 0.25, green: 0.55, blue: 0.95))
                    .frame(width: size * 0.045, height: size * 0.20)
            }
        }
        .offset(y: size * 0.40)
    }

    private var snowDots: some View {
        HStack(spacing: size * 0.16) {
            ForEach(0..<3, id: \.self) { _ in
                Circle().fill(.white).frame(width: size * 0.07, height: size * 0.07)
            }
        }
        .offset(y: size * 0.40)
    }
}

// MARK: - خط روند دما

struct Sparkline: View {
    let values: [Double]
    var lineColor: Color = .white

    var body: some View {
        GeometryReader { geo in
            let points = normalizedPoints(in: geo.size)
            ZStack {
                Path { path in
                    guard let first = points.first else { return }
                    path.move(to: first)
                    for point in points.dropFirst() { path.addLine(to: point) }
                }
                .stroke(lineColor.opacity(0.9), style: StrokeStyle(lineWidth: 1.4, lineJoin: .round))

                if let peakIndex = values.indices.max(by: { values[$0] < values[$1] }),
                   peakIndex < points.count {
                    Circle()
                        .fill(Color(red: 1.0, green: 0.80, blue: 0.20))
                        .frame(width: 5, height: 5)
                        .position(points[peakIndex])
                }
            }
        }
        .accessibilityHidden(true)
    }

    private func normalizedPoints(in size: CGSize) -> [CGPoint] {
        guard values.count > 1 else { return [] }
        let minValue = values.min() ?? 0
        let maxValue = values.max() ?? 1
        let range = max(maxValue - minValue, 1)
        let inset: CGFloat = 4
        return values.enumerated().map { index, value in
            let x = inset + (size.width - inset * 2) * CGFloat(index) / CGFloat(values.count - 1)
            let fraction = CGFloat((value - minValue) / range)
            let y = inset + (size.height - inset * 2) * (1 - fraction)
            return CGPoint(x: x, y: y)
        }
    }
}

// MARK: - پس‌زمینه‌ی کارت اصلی

struct HeroBackground: View {
    let kind: WeatherKind

    var body: some View {
        ZStack {
            LinearGradient(colors: kind.cardColors, startPoint: .topLeading, endPoint: .bottomTrailing)
            RadialGradient(
                colors: [kind.cardColors.last!.opacity(0.85), .clear],
                center: UnitPoint(x: 0.72, y: 0.45), startRadius: 4, endRadius: 130)
        }
    }
}

// MARK: - کارت اصلی (مستطیلی / Smart Stack / اپ همراه)

struct HeroCard: View {
    let snapshot: WeatherSnapshot
    var compact: Bool = false

    private var dateText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "fa_IR")
        formatter.dateFormat = "EEEE d MMMM"
        return "امروز " + formatter.string(from: snapshot.fetchedAt)
    }

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 2 : 6) {
            HStack {
                Label(snapshot.city.nameFa, systemImage: "mappin")
                    .font(.system(size: compact ? 11 : 13, weight: .medium))
                Spacer()
                Text(dateText)
                    .font(.system(size: compact ? 9 : 11))
                    .padding(.horizontal, 7).padding(.vertical, 2)
                    .background(.white.opacity(0.22), in: Capsule())
            }
            HStack(alignment: .bottom, spacing: 8) {
                WeatherIcon(kind: snapshot.kind, isDay: snapshot.isDay,
                            size: compact ? 34 : 52)
                DottedText(text: "\(Int(snapshot.temperature.rounded()))°",
                           height: compact ? 30 : 46)
                Text(snapshot.conditionFa)
                    .font(.system(size: compact ? 11 : 14, weight: .medium))
                    .padding(.bottom, compact ? 3 : 6)
                Spacer()
                VStack(alignment: .trailing, spacing: 0) {
                    Text("↑\(Int(snapshot.maxTemp.rounded()))°")
                    Text("↓\(Int(snapshot.minTemp.rounded()))°")
                }
                .font(.system(size: compact ? 10 : 12))
                .opacity(0.9)
            }
            Sparkline(values: snapshot.hourlyTemps)
                .frame(height: compact ? 14 : 22)
        }
        .foregroundStyle(.white)
        .environment(\.layoutDirection, .rightToLeft)
    }
}

// MARK: - کاشی متریک (AQI / UV / رطوبت)

struct MetricTile: View {
    let title: String
    let symbol: String
    let valueText: String
    let statusFa: String
    let statusColor: Color
    /// موقعیت تیک فعال روی مقیاس ۰ تا ۱
    let tickFraction: Double
    var compact: Bool = false

    var body: some View {
        VStack(alignment: .leading, spacing: compact ? 2 : 5) {
            Label(title, systemImage: symbol)
                .font(.system(size: compact ? 10 : 12, weight: .medium))
                .foregroundStyle(.secondary)
            HStack(alignment: .bottom, spacing: 6) {
                DottedText(text: valueText, height: compact ? 22 : 32,
                           color: Color(red: 0.10, green: 0.10, blue: 0.12))
                Text(statusFa)
                    .font(.system(size: compact ? 9 : 11, weight: .semibold))
                    .foregroundStyle(statusColor)
                    .padding(.horizontal, 6).padding(.vertical, 2)
                    .background(statusColor.opacity(0.15), in: Capsule())
            }
            tickScale
        }
        .environment(\.layoutDirection, .rightToLeft)
    }

    private var tickScale: some View {
        GeometryReader { geo in
            let tickCount = 14
            let active = min(tickCount - 1, max(0, Int(tickFraction * Double(tickCount))))
            HStack(spacing: 2) {
                ForEach(0..<tickCount, id: \.self) { index in
                    Capsule()
                        .fill(index == active ? statusColor : Color.gray.opacity(0.30))
                        .frame(width: max(2, (geo.size.width - CGFloat(tickCount - 1) * 2) / CGFloat(tickCount)),
                               height: index == active ? 9 : 6)
                }
            }
            .frame(maxHeight: .infinity, alignment: .bottom)
        }
        .frame(height: 10)
        .accessibilityHidden(true)
    }
}

// MARK: - وضعیت متریک‌ها

enum MetricStatus {
    static func aqi(_ value: Int) -> (label: String, color: Color, fraction: Double) {
        switch value {
        case ..<51: return ("پاک", .green, Double(value) / 300)
        case ..<101: return ("متوسط", .yellow, Double(value) / 300)
        case ..<151: return ("ناسالم برای حساس‌ها", .orange, Double(value) / 300)
        case ..<201: return ("ناسالم", .red, Double(value) / 300)
        default: return ("بسیار ناسالم", .purple, min(1, Double(value) / 300))
        }
    }

    static func uv(_ value: Double) -> (label: String, color: Color, fraction: Double) {
        switch value {
        case ..<3: return ("کم", .green, value / 11)
        case ..<6: return ("متوسط", .yellow, value / 11)
        case ..<8: return ("زیاد", .orange, value / 11)
        case ..<11: return ("بسیار زیاد", .red, value / 11)
        default: return ("شدید", .purple, 1)
        }
    }

    static func humidity(_ value: Int) -> (label: String, color: Color, fraction: Double) {
        switch value {
        case ..<30: return ("خشک", .orange, Double(value) / 100)
        case ..<61: return ("مطلوب", .green, Double(value) / 100)
        case ..<76: return ("کمی بالا", Color(red: 0.90, green: 0.35, blue: 0.45), Double(value) / 100)
        default: return ("بالا", .red, Double(value) / 100)
        }
    }
}
