import Foundation

/// داده‌ی آب‌وهوا از Open-Meteo — بدون کلید و ثبت‌نام.
/// اکستنشن ویجت مستقیم می‌خواند تا به App Group نیاز نباشد
/// (تیم رایگان Personal ممکن است App Group را پشتیبانی نکند).
enum OpenMeteo {

    private struct Forecast: Decodable {
        struct Current: Decodable {
            let time: String
            let temperature_2m: Double
            let relative_humidity_2m: Int
            let weather_code: Int
            let wind_speed_10m: Double
            let wind_gusts_10m: Double
            let is_day: Int
        }
        struct Hourly: Decodable {
            let time: [String]
            let temperature_2m: [Double]
            let uv_index: [Double]?
        }
        struct Daily: Decodable {
            let temperature_2m_max: [Double]
            let temperature_2m_min: [Double]
        }
        let current: Current
        let hourly: Hourly
        let daily: Daily
    }

    private struct AirQuality: Decodable {
        struct Current: Decodable { let us_aqi: Double? }
        let current: Current
    }

    static func fetch(city: City) async throws -> WeatherSnapshot {
        async let forecast = fetchForecast(city: city)
        async let aqi = fetchAQI(city: city)
        let f = try await forecast
        let aqiValue = try? await aqi

        // شاخص ساعت جاری در آرایه‌ی ساعتی (زمان محلی شهر، فرمت ISO بدون ثانیه)
        let hourPrefix = String(f.current.time.prefix(13))
        let startIndex = f.hourly.time.firstIndex { $0.hasPrefix(hourPrefix) } ?? 0
        let hourly = Array(f.hourly.temperature_2m.dropFirst(startIndex).prefix(12))
        let uv = f.hourly.uv_index.flatMap { startIndex < $0.count ? $0[startIndex] : nil }

        let cond = condition(forWMOCode: f.current.weather_code, windSpeed: f.current.wind_speed_10m)
        return WeatherSnapshot(
            city: city,
            temperature: f.current.temperature_2m,
            conditionFa: cond.label,
            kind: cond.kind,
            isDay: f.current.is_day == 1,
            minTemp: f.daily.temperature_2m_min.first ?? f.current.temperature_2m,
            maxTemp: f.daily.temperature_2m_max.first ?? f.current.temperature_2m,
            humidity: f.current.relative_humidity_2m,
            windSpeed: f.current.wind_speed_10m,
            windGust: f.current.wind_gusts_10m,
            hourlyTemps: hourly.isEmpty ? [f.current.temperature_2m] : hourly,
            uvIndex: uv,
            aqi: aqiValue,
            fetchedAt: Date()
        )
    }

    private static func fetchForecast(city: City) async throws -> Forecast {
        var components = URLComponents(string: "https://api.open-meteo.com/v1/forecast")!
        components.queryItems = [
            .init(name: "latitude", value: String(city.latitude)),
            .init(name: "longitude", value: String(city.longitude)),
            .init(name: "current", value: "temperature_2m,relative_humidity_2m,weather_code,wind_speed_10m,wind_gusts_10m,is_day"),
            .init(name: "hourly", value: "temperature_2m,uv_index"),
            .init(name: "daily", value: "temperature_2m_max,temperature_2m_min"),
            .init(name: "timezone", value: "auto"),
            .init(name: "forecast_days", value: "2"),
        ]
        let (data, _) = try await URLSession.shared.data(from: components.url!)
        return try JSONDecoder().decode(Forecast.self, from: data)
    }

    private static func fetchAQI(city: City) async throws -> Int? {
        var components = URLComponents(string: "https://air-quality-api.open-meteo.com/v1/air-quality")!
        components.queryItems = [
            .init(name: "latitude", value: String(city.latitude)),
            .init(name: "longitude", value: String(city.longitude)),
            .init(name: "current", value: "us_aqi"),
            .init(name: "timezone", value: "auto"),
        ]
        let (data, _) = try await URLSession.shared.data(from: components.url!)
        let decoded = try JSONDecoder().decode(AirQuality.self, from: data)
        return decoded.current.us_aqi.map { Int($0.rounded()) }
    }
}
