//
//  OrderViewModel.swift
//  Woko
//
//  Created by Abdelrahman Mohamed on 30.01.2026.
//

import Foundation
import Combine

final class OrderViewModel: ObservableObject {
    
    private let orderUseCase: OrderUseCaseProtocol
    
    @Published private(set) var orders: [Order] = []
    @Published private(set) var isLoading: Bool = false
    @Published private(set) var errorMessage: String?
    
    private let formatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.numberStyle = .currency
        formatter.maximumFractionDigits = 3
        formatter.locale = Locale(identifier: "es_ES")
        return formatter
    }()
    
    init(orderUseCase: OrderUseCaseProtocol) {
        self.orderUseCase = orderUseCase
    }
    
    func loadData() async {
        isLoading = true
        errorMessage = nil
        
        do {
            let fetchedOrder = try await orderUseCase.fetchOrders()
            setOrder(orders: fetchedOrder)
            isLoading = false
        } catch {
            isLoading = false
            errorMessage = error.localizedDescription
        }
    }
    
    func setOrder(orders: [Order]) {
        self.orders = orders
//        self.orders = alternateSort(orders, by: <=)
    }
    
    // MARK: - Presentation Logic
    func formattedPrice(for order: Order) -> String {
        formatter.string(from: NSNumber(value: order.price)) ?? ""
    }
    
    private func alternateSort<T>(
        _ orders: [T],
        by areInIncreasingOrder: (T, T) -> Bool = { $0 < $1 }
      ) -> [T] where T: Comparable {
        guard orders.count > 1 else { return orders }

        var sortedOrders = orders.sorted(by: areInIncreasingOrder)

        for i in stride(from: 1, to: sortedOrders.count, by: 2) {
          if i + 1 < sortedOrders.count && areInIncreasingOrder(sortedOrders[i], sortedOrders[i + 1]) {
            sortedOrders.swapAt(i, i + 1)
          }
        }

        return sortedOrders
      }
}
