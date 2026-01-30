//
//  WokoTests.swift
//  WokoTests
//
//  Created by Abdelrahman Mohamed on 30.01.2026.
//

import XCTest
@testable import Woko
import Combine

final class WokoTests: XCTestCase {
    
    @MainActor
    func test_fetchOrder_OnSuccess() async {
        let response = [
            Order(
                id: 1,
                name: "good",
                favorite: true,
                city: .barcelona,
                price: 13
            )
        ]

        let makeSut = {
            MockOrderUseCase(result: .success(response))
        }

        let viewModel = OrderViewModel(orderUseCase: makeSut())

        await viewModel.loadData()

        XCTAssertEqual(viewModel.orders.count, 1)
        XCTAssertEqual(viewModel.orders.first?.id, response.first?.id)
        XCTAssertEqual(viewModel.isLoading, false)
        XCTAssertNil(viewModel.errorMessage)
    }
    
    @MainActor
    func test_fetchOrder_OnFailure() async {
        let expectedError = MockError.stub

        let makeSut = {
            MockOrderUseCase(result: .failure(expectedError))
        }

        let viewModel = OrderViewModel(orderUseCase: makeSut())

        await viewModel.loadData()

        XCTAssertEqual(viewModel.orders.count, 0)
        XCTAssertEqual(viewModel.isLoading, false)
        XCTAssertNotNil(viewModel.errorMessage)
    }
}

enum MockError: Error {
    case stub
}

class MockOrderUseCase: OrderUseCaseProtocol {
    
    private let result: Result<[Woko.Order], any Error>
    
    init(result: Result<[Woko.Order], any Error>) {
        self.result = result
    }
    
    func fetchOrders(
        onComplete: @escaping (Result<[Order], any Error>) -> Void
    ) {
        switch result {
        case .success(let success):
            onComplete(.success(success))
        case .failure(let failure):
            onComplete(.failure(failure))
        }
    }
    
    func fetchOrders() -> AnyPublisher<[Order], any Error> {
        result.publisher.eraseToAnyPublisher()
    }
    
    func fetchOrders() async throws -> [Woko.Order] {
        switch result {
        case .success(let orders):
            return orders
        case .failure(let error):
            throw error
        }
    }
}
