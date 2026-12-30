import SwiftUI

struct ContentView: View {
    @AppStorage("selectedCityID") private var selectedCityID = City.default.id
    @State private var snapshot: WeatherSnapshot?
    @State private var loadFailed = false

    private var city: City { City.by(id: selectedCityID) }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    heroSection
                    metricSection
                    cityPicker
                    guidanceSection
                }
                .padding(16)
            }
            .background(Color(red: 0.96, green: 0.95, blue: 0.94))
            .navigationTitle("آب‌وهوا")
        }
        .environment(\.layoutDirection, .rightToLeft)
        .task(id: selectedCityID) { await load() }
    }

    @ViewBuilder
    private var heroSection: some View {
        if let snapshot {
            HeroCard(snapshot: snapshot)
                .padding(18)
                .background {
                    HeroBackground(kind: snapshot.kind)
                        .clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
                }
                .overlay(alignment: .bottomLeading) {
                    if snapshot.isPlaceholder {
                        Text("داده‌ی نمونه — اتصال برقرار نشد")
                            .font(.caption2)
                            .foregroundStyle(.white.opacity(0.85))
                            .padding(10)
                    }
                }
        } else {
            ProgressView("در حال گرفتن آب‌وهوا…")
                .frame(maxWidth: .infinity, minHeight: 150)
        }
    }

    @ViewBuilder
    private var metricSection: some View {
        if let snapshot {
            let aqi = MetricStatus.aqi(snapshot.aqi ?? 0)
            let uv = MetricStatus.uv(snapshot.uvIndex ?? 0)
            let humidity = MetricStatus.humidity(snapshot.humidity)
            VStack(spacing: 12) {
                metricCard(MetricTile(title: "کیفیت هوا", symbol: "aqi.medium",
                                      valueText: "\(snapshot.aqi ?? 0)", statusFa: aqi.label,
                                      statusColor: aqi.color, tickFraction: aqi.fraction))
                HStack(spacing: 12) {
                    metricCard(MetricTile(title: "شاخص UV", symbol: "sun.max",
                                          valueText: "\(Int((snapshot.uvIndex ?? 0).rounded()))",
                                          statusFa: uv.label, statusColor: uv.color,
                                          tickFraction: uv.fraction))
                    metricCard(MetricTile(title: "رطوبت", symbol: "drop",
                                          valueText: "\(snapshot.humidity)%",
                                          statusFa: humidity.label, statusColor: humidity.color,
                                          tickFraction: humidity.fraction))
                }
            }
        }
    }

    private func metricCard(_ tile: MetricTile) -> some View {
        tile
            .padding(14)
            .frame(maxWidth: .infinity, alignment: .leading)
            .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
            .shadow(color: .black.opacity(0.05), radius: 8, y: 3)
    }

    private var cityPicker: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("شهر")
                .font(.headline)
            Picker("شهر", selection: $selectedCityID) {
                ForEach(City.presets) { city in
                    Text(city.nameFa).tag(city.id)
                }
            }
            .pickerStyle(.menu)
            .frame(maxWidth: .infinity, alignment: .leading)
            Text("شهر کامپلیکیشن ساعت از تنظیمات خودِ کامپلیکیشن روی واچ عوض می‌شود؛ این انتخاب فقط نمایش اپ آیفون است.")
                .font(.footnote)
                .foregroundStyle(.secondary)
        }
        .padding(14)
        .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private var guidanceSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("نصب روی ساعت و تمدید")
                .font(.headline)
            Text("۱. اپ ساعت را از اپ Watch روی آیفون نصب کن (بخش My Watch ← اپ در دسترس).")
            Text("۲. روی صفحه‌ی ساعت نگه دار، ویرایش را بزن و کامپلیکیشن «آب‌وهوا» را در جای مستطیلی بگذار؛ برای Smart Stack هم همان کارت می‌آید.")
            Text("۳. با حساب رایگان اپل، نصب هر ۷ روز منقضی می‌شود و باید با SideStore رفرش شود. حداکثر ۳ اپ سایدلود هم‌زمان.")
            if loadFailed {
                Text("آخرین تلاش برای گرفتن داده ناموفق بود؛ داده‌ی نمونه نشان داده می‌شود.")
                    .foregroundStyle(.orange)
            }
        }
        .font(.footnote)
        .frame(maxWidth: .infinity, alignment: .leading)
        .padding(14)
        .background(.white, in: RoundedRectangle(cornerRadius: 24, style: .continuous))
    }

    private func load() async {
        do {
            snapshot = try await OpenMeteo.fetch(city: city)
            loadFailed = false
        } catch {
            snapshot = .placeholder(city: city)
            loadFailed = true
        }
    }
}
