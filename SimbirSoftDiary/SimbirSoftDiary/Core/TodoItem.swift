import Foundation

struct TodoItem: Codable, Hashable {
    let id: String
    let startDate: Date
    let endDate: Date
    let name: String
    let description: String

    enum CodingKeys: String, CodingKey {
        case id
        case startDate = "date_start"
        case endDate = "date_finish"
        case name
        case description
    }

    init(id: String, startDate: Date, endDate: Date, name: String, description: String) {
        self.id = id
        self.startDate = startDate
        self.endDate = endDate
        self.name = name
        self.description = description
    }

    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        id = try container.decode(String.self, forKey: .id)
        name = try container.decode(String.self, forKey: .name)
        description = try container.decode(String.self, forKey: .description)

        let startTimestamp = try container.decode(TimeInterval.self, forKey: .startDate)
        let endTimestamp = try container.decode(TimeInterval.self, forKey: .endDate)
        startDate = Date(timeIntervalSince1970: startTimestamp)
        endDate = Date(timeIntervalSince1970: endTimestamp)
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(name, forKey: .name)
        try container.encode(description, forKey: .description)
        try container.encode(Int(startDate.timeIntervalSince1970), forKey: .startDate)
        try container.encode(Int(endDate.timeIntervalSince1970), forKey: .endDate)
    }

    var timeRangeText: String {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "ru_RU")
        formatter.dateFormat = "HH:mm"
        return "\(formatter.string(from: startDate)) - \(formatter.string(from: endDate))"
    }
}
