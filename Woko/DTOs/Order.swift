import Foundation

// MARK: - Order
public struct Order: Codable {
    
    public let id: Int
    public let name: String
    public let isFavorite: Bool
    public let city: City
    public let price: Double
    
    enum CodingKeys: String, CodingKey {
        case id = "id"
        case name = "name"
        case isFavorite = "favorite"
        case city = "city"
        case price = "price"
    }
    
    public init(id: Int, name: String, favorite: Bool, city: City, price: Double) {
        self.id = id
        self.name = name
        self.isFavorite = favorite
        self.city = city
        self.price = price
    }
}

public enum City: String, Codable {
    case barcelona = "Barcelona"
    case madrid = "Madrid"
    case malaga = "Malaga"
    case pamplona = "Pamplona"
    case rome = "Rome"
    case seville = "Seville"
    case valencia = "Valencia"
}

extension Order: Comparable {
    
    public static func < (lhs: Order, rhs: Order) -> Bool {
        lhs.price < rhs.price
    }
}
