import Foundation

/// شهرهای از پیش تعیین‌شده — مختصات ثابت، بدون نیاز به مجوز لوکیشن.
struct City: Identifiable, Hashable, Codable {
    let id: String
    let nameFa: String
    let latitude: Double
    let longitude: Double

    static let presets: [City] = [
        City(id: "shiraz",  nameFa: "شیراز",  latitude: 29.5918, longitude: 52.5837),
        City(id: "tehran",  nameFa: "تهران",  latitude: 35.6892, longitude: 51.3890),
        City(id: "mashhad", nameFa: "مشهد",   latitude: 36.2605, longitude: 59.6168),
        City(id: "isfahan", nameFa: "اصفهان", latitude: 32.6539, longitude: 51.6660),
        City(id: "tabriz",  nameFa: "تبریز",  latitude: 38.0962, longitude: 46.2738),
        City(id: "karaj",   nameFa: "کرج",    latitude: 35.8400, longitude: 50.9391),
        City(id: "ahvaz",   nameFa: "اهواز",  latitude: 31.3183, longitude: 48.6706),
        City(id: "qom",     nameFa: "قم",     latitude: 34.6416, longitude: 50.8746),
        City(id: "rasht",   nameFa: "رشت",    latitude: 37.2808, longitude: 49.5832),
        City(id: "kerman",  nameFa: "کرمان",  latitude: 30.2907, longitude: 57.0679),
    ]

    /// شهر پیش‌فرض همان شهر نمونه‌ی طراحی است.
    static let `default` = presets[0]

    static func by(id: String?) -> City {
        presets.first { $0.id == id } ?? .default
    }
}
