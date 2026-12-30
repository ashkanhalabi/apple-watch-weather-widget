import SwiftUI

struct WatchContentView: View {
    @State private var cityID = City.default.id
    @State private var snapshot: WeatherSnapshot?

    private var city: City { City.by(id: cityID) }

    var body: some View {
        ScrollView {
            VStack(spacing: 10) {
                if let snapshot {
                    HeroCard(snapshot: snapshot, compact: true)
                        .padding(12)
                        .background {
                        HeroBackground(kind: snapshot.kind)
                            .clipShape(RoundedRectangle(cornerRadius: 20, style: .continuous))
                    }

                    let aqi = MetricStatus.aqi(snapshot.aqi ?? 0)
                    let uv = MetricStatus.uv(snapshot.uvIndex ?? 0)
                    let humidity = MetricStatus.humidity(snapshot.humidity)
                    metricCard(MetricTile(title: "کیفیت هوا", symbol: "aqi.medium",
                                          valueText: "\(snapshot.aqi ?? 0)", statusFa: aqi.label,
                                          statusColor: aqi.color, tickFraction: aqi.fraction, compact: true))
                    metricCard(MetricTile(title: "شاخص UV", symbol: "sun.max",
                                          valueText: "\(Int((snapshot.uvIndex ?? 0).rounded()))",
                                          statusFa: uv.label, statusColor: uv.color,
                                          tickFraction: uv.fraction, compact: true))
                    metricCard(MetricTile(title: "رطوبت", symbol: "drop",
                                          valueText: "\(snapshot.humidity)%",
                                          statusFa: humidity.label, statusColor: humidity.color,
                                          tickFraction: humidity.fraction, compact: true))
                    if snapshot.isPlaceholder {
                        Text("داده‌ی نمونه — اتصال برقرار نشد")
                            .font(.caption2)
                            .foregroundStyle(.orange)
                    }
                } else {
                    ProgressView()
                }

                Picker("شهر", selection: $cityID) {
                    ForEach(City.presets) { city in
                        Text(city.nameFa).tag(city.id)
                    }
                }
                .pickerStyle(.navigationLink)
            }
            .padding(.horizontal, 4)
        }
        .environment(\.layoutDirection, .rightToLeft)
        .task(id: cityID) { await load() }
    }

    private func metricCard(_ tile: MetricTile) -> some View {
        tile
            .padding(10)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(Color(red: 0.97, green: 0.97, blue: 0.96),
                        in: RoundedRectangle(cornerRadius: 18, style: .continuous))
    }

    private func load() async {
        do {
            snapshot = try await OpenMeteo.fetch(city: city)
        } catch {
            snapshot = .placeholder(city: city)
        }
    }
}
