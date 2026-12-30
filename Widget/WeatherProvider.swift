import AppIntents
import Foundation
import WidgetKit

struct WeatherEntry: TimelineEntry {
    let date: Date
    let snapshot: WeatherSnapshot
}

struct WeatherProvider: AppIntentTimelineProvider {
    typealias Intent = SelectCityIntent
    typealias Entry = WeatherEntry

    func placeholder(in context: Context) -> WeatherEntry {
        WeatherEntry(date: Date(), snapshot: .placeholder())
    }

    func snapshot(for configuration: SelectCityIntent, in context: Context) async -> WeatherEntry {
        let city = configuration.selectedCity
        if context.isPreview {
            return WeatherEntry(date: Date(), snapshot: .placeholder(city: city))
        }
        return await entry(for: city)
    }

    func timeline(for configuration: SelectCityIntent, in context: Context) async -> Timeline<WeatherEntry> {
        let entry = await entry(for: configuration.selectedCity)
        // به‌روزرسانی حدود هر ۳۰ دقیقه؛ سیستم ممکن است دیرتر اجرا کند.
        let next = Date().addingTimeInterval(30 * 60)
        return Timeline(entries: [entry], policy: .after(next))
    }

    func recommendations() -> [AppIntentRecommendation<SelectCityIntent>] {
        City.presets.map { city in
            let intent = SelectCityIntent()
            intent.city = CityEntity(id: city.id)
            return AppIntentRecommendation(intent: intent, description: city.nameFa)
        }
    }

    private func entry(for city: City) async -> WeatherEntry {
        do {
            let snapshot = try await OpenMeteo.fetch(city: city)
            return WeatherEntry(date: Date(), snapshot: snapshot)
        } catch {
            // خطای شبکه: نمونه‌ی مشخصاً placeholder تا صفحه خالی نماند.
            return WeatherEntry(date: Date(), snapshot: .placeholder(city: city))
        }
    }
}
