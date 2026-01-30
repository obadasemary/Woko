import Foundation
import UIKit

enum API {
    
    private static let base: String = "https://api.npoint.io/"
    
    static func getOrders() -> Endpoint<[Order]> {
        return Endpoint(json: .get, url: URL(string: self.base + "b63af24a30ecf4fad015")!)
    }
}
