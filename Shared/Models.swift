import Foundation
import SwiftUI

enum WeatherKind {
    case clear, partlyCloudy, cloudy, fog, rain, snow, thunder, wind

    /// رنگ غالب کارت بر اساس وضعیت — از نمونه‌ی طراحی.
    var cardColors: [Color] {
        switch self {
        case .clear, .partlyCloudy:
            return [Color(red: 0.36, green: 0.42, blue: 0.52), Color(red: 0.85, green: 0.42, blue: 0.22)]
        case .cloudy, .fog:
            return [Color(red: 0.30, green: 0.40, blue: 0.52), Color(red: 0.45, green: 0.58, blue: 0.72)]
        case .rain, .thunder:
            return [Color(red: 0.05, green: 0.55, blue: 0.75), Color(red: 0.10, green: 0.75, blue: 0.85)]
        case .snow:
            return [Color(red: 0.45, green: 0.62, blue: 0.80), Color(red: 0.75, green: 0.86, blue: 0.95)]
        case .wind:
            return [Color(red: 0.85, green: 0.20, blue: 0.55), Color(red: 0.95, green: 0.45, blue: 0.70)]
        }
    }

    var symbol: String {
        switch self {
        case .clear: return "sun.max.fill"
        case .partlyCloudy: return "cloud.sun.fill"
        case .cloudy: return "cloud.fill"
        case .fog: return "cloud.fog.fill"
        case .rain: return "cloud.rain.fill"
        case .snow: return "cloud.snow.fill"
        case .thunder: return "cloud.bolt.rain.fill"
        case .wind: return "wind"
        }
    }
}

struct WeatherSnapshot {
    var city: City
    var temperature: Double
    var conditionFa: String
    var kind: WeatherKind
    var isDay: Bool
    var minTemp: Double
    var maxTemp: Double
    var humidity: Int
    var windSpeed: Double
    var windGust: Double
    var hourlyTemps: [Double]
    var uvIndex: Double?
    var aqi: Int?
    var fetchedAt: Date
    var isPlaceholder: Bool = false

    static func placeholder(city: City = .default) -> WeatherSnapshot {
        WeatherSnapshot(
            city: city, temperature: 11, conditionFa: "نیمه ابری", kind: .partlyCloudy,
            isDay: true, minTemp: 6, maxTemp: 17, humidity: 79,
            windSpeed: 12, windGust: 20,
            hourlyTemps: [8, 9, 11, 13, 15, 17, 16, 14, 12, 11, 10, 9],
            uvIndex: 4, aqi: 48, fetchedAt: Date(), isPlaceholder: true
        )
    }
}

/// نگاشت کد وضعیت WMO به برچسب فارسی و نوع بصری.
func condition(forWMOCode code: Int, windSpeed: Double) -> (label: String, kind: WeatherKind) {
    switch code {
    case 0: return ("آفتابی", .clear)
    case 1: return ("عمدتاً آفتابی", .partlyCloudy)
    case 2: return ("نیمه ابری", .partlyCloudy)
    case 3: return ("ابری", .cloudy)
    case 45, 48: return ("مه‌آلود", .fog)
    case 51, 53, 55: return ("باران ریز", .rain)
    case 56, 57: return ("باران یخ‌زده", .rain)
    case 61, 63: return ("بارانی", .rain)
    case 65: return ("باران شدید", .rain)
    case 66, 67: return ("باران یخ‌زده", .rain)
    case 71, 73: return ("برفی", .snow)
    case 75: return ("برف شدید", .snow)
    case 77: return ("دانه‌های برف", .snow)
    case 80, 81: return ("رگبار", .rain)
    case 82: return ("رگبار شدید", .rain)
    case 85, 86: return ("رگبار برف", .snow)
    case 95: return ("رعدوبرق", .thunder)
    case 96, 99: return ("رعدوبرق و تگرگ", .thunder)
    default:
        return windSpeed >= 40 ? ("باد شدید", .wind) : ("نامشخص", .cloudy)
    }
}
