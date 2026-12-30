import AppIntents
import WidgetKit

/// انتخاب شهر از تنظیمات خودِ کامپلیکیشن — بدون App Group.
struct CityEntity: AppEntity {
    let id: String

    static var typeDisplayRepresentation: TypeDisplayRepresentation { "شهر" }
    static var defaultQuery = CityQuery()

    var displayRepresentation: DisplayRepresentation {
        DisplayRepresentation(title: "\(City.by(id: id).nameFa)")
    }
}

struct CityQuery: EntityQuery {
    func entities(for identifiers: [String]) async throws -> [CityEntity] {
        identifiers.map { CityEntity(id: $0) }
    }

    func suggestedEntities() async throws -> [CityEntity] {
        City.presets.map { CityEntity(id: $0.id) }
    }

    func defaultResult() async -> CityEntity? {
        CityEntity(id: City.default.id)
    }
}

struct SelectCityIntent: WidgetConfigurationIntent {
    static var title: LocalizedStringResource = "انتخاب شهر"
    static var description = IntentDescription("شهری که آب‌وهوایش روی ساعت نشان داده می‌شود.")

    @Parameter(title: "شهر")
    var city: CityEntity?

    var selectedCity: City { City.by(id: city?.id) }
}
