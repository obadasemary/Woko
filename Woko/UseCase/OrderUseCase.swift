//
//  OrderUseCase.swift
//  Woko
//
//  Created by Abdelrahman Mohamed on 30.01.2026.
//

import Foundation
import Combine

protocol OrderUseCaseProtocol {
    func fetchOrders(onComplete: @escaping (Result<[Order], Error>) -> Void)
    func fetchOrders() -> AnyPublisher<[Order], Error>
    func fetchOrders() async throws -> [Order]
}

final class OrderUseCase {
    private let orderRepository: OrderRepositoryProtocol
    
    init(orderRepository: OrderRepositoryProtocol) {
        self.orderRepository = orderRepository
    }
}

extension OrderUseCase: OrderUseCaseProtocol {
    
    func fetchOrders(
        onComplete: @escaping (Result<[Order], any Error>) -> Void
    ) {
        orderRepository.fetchOrders { result in
            switch result {
            case .success(let success):
                onComplete(.success(success))
            case .failure(let failure):
                onComplete(.failure(failure))
            }
        }
    }
    
    func fetchOrders() -> AnyPublisher<[Order], any Error> {
        orderRepository.fetchOrders()
    }
    
    func fetchOrders() async throws -> [Order] {
        try await orderRepository.fetchOrders()
    }
}
