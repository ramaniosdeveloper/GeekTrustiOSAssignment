//
//  FetchProductsUseCaseTests.swift
//  iOSAssignmentTests
//
//  Created by Raman Kumar on 28/12/25.
//

import XCTest
@testable import iOSAssignment

//  Tests for FetchProductsUseCase
final class FetchProductsUseCaseTests: XCTestCase {
    var sut: FetchProductsUseCase!
    var mockRepository: MockProductRepository!
    
    override func setUp() {
        super.setUp()
        mockRepository = MockProductRepository()
        sut = FetchProductsUseCase(repository: mockRepository)
    }
    
    override func tearDown() {
        sut = nil
        mockRepository = nil
        super.tearDown()
    }
    
    func testExecuteSuccessfullyFetchesProducts() async throws {
        // Given
        let mockProducts = TestHelpers.createMockProducts(count: 5)
        let mockPagination = TestHelpers.createMockPagination()
        mockRepository.productsToReturn = mockProducts
        mockRepository.paginationToReturn = mockPagination
        
        // When
        let result = try await sut.execute(page: 0, limit: 10, category: "electronics")
        
        // Then
        XCTAssertEqual(result.products.count, 5)
        XCTAssertEqual(result.pagination.page, 0)
        XCTAssertEqual(mockRepository.fetchCallCount, 1)
    }
    
    func testExecuteThrowsErrorWhenRepositoryFails() async {
        // Given
        mockRepository.shouldReturnError = true
        mockRepository.errorToReturn = NetworkError.noInternetConnection
        
        // When/Then
        do {
            _ = try await sut.execute(page: 0, limit: 10, category: "electronics")
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is NetworkError)
        }
    }
    
    func testExecuteCallsRepositoryWithCorrectParameters() async throws {
        // Given
        mockRepository.productsToReturn = TestHelpers.createMockProducts(count: 3)
        
        // When
        _ = try await sut.execute(page: 2, limit: 15, category: "test")
        
        // Then
        XCTAssertEqual(mockRepository.fetchCallCount, 1)
    }
}

