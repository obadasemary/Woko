//
//  OrderRepository.swift
//  Woko
//
//  Created by Abdelrahman Mohamed on 30.01.2026.
//

import Foundation
import Combine

protocol OrderRepositoryProtocol {
    func fetchOrders(onComplete: @escaping (Result<[Order], Error>) -> Void)
    func fetchOrders() -> AnyPublisher<[Order], Error>
    func fetchOrders() async throws -> [Order]
}

final class OrderRepository {
    private let networkLoader: NetworkLoaderProtocol
    
    init(networkLoader: NetworkLoaderProtocol) {
        self.networkLoader = networkLoader
    }
}

extension OrderRepository: OrderRepositoryProtocol {
    func fetchOrders(
        onComplete: @escaping (Result<[Order], any Error>) -> Void
    ) {
        let endpoint = API.getOrders()
        let task = networkLoader.load(endpoint) { result in
            switch result {
            case .success(let orders):
                onComplete(.success(orders))
            case .failure(let error):
                onComplete(.failure(error))
            }
        }
        task.resume()
    }
    
    func fetchOrders() -> AnyPublisher<[Order], any Error> {
        let endpoint = API.getOrders()
        return Future<[Order], Error> { [weak self] promis in
            let task = self?.networkLoader.load(endpoint) { result in
                promis(result)
            }
            task?.resume()
        }
        .eraseToAnyPublisher()
    }
    
    func fetchOrders() async throws -> [Order] {
        let endpoint = API.getOrders()
        return try await withCheckedThrowingContinuation { continuation in
            let task = networkLoader.load(endpoint) { result in
                continuation.resume(with: result)
            }
            task.resume()
        }
    }
}
