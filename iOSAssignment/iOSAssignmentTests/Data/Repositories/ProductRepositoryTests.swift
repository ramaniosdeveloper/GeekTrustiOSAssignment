//
//  ProductRepositoryTests.swift
//  iOSAssignmentTests
//
//  Created by Raman Kumar on 28/12/25.
//

import XCTest
@testable import iOSAssignment

//  Tests for ProductRepository
final class ProductRepositoryTests: XCTestCase {
    var sut: ProductRepository!
    var mockNetworkService: MockNetworkService!
    
    override func setUp() {
        super.setUp()
        mockNetworkService = MockNetworkService()
        sut = ProductRepository(networkService: mockNetworkService)
    }
    
    override func tearDown() {
        sut = nil
        mockNetworkService = nil
        super.tearDown()
    }
    
    func testFetchProductsSuccessfullyMapsDTO() async throws {
        // Given
        let mockResponse = TestHelpers.createMockProductResponse(productCount: 3)
        mockNetworkService.dataToReturn = mockResponse
        
        // When
        let result = try await sut.fetchProducts(page: 0, limit: 10, category: "electronics")
        
        // Then
        XCTAssertEqual(result.products.count, 3)
        XCTAssertEqual(result.products[0].title, "Test Product 1")
        XCTAssertEqual(result.pagination.page, 1)
        XCTAssertEqual(result.pagination.limit, 10)
        XCTAssertEqual(mockNetworkService.requestCallCount, 1)
    }
    
    func testFetchProductsThrowsErrorWhenNetworkFails() async {
        // Given
        mockNetworkService.shouldReturnError = true
        mockNetworkService.errorToReturn = NetworkError.noInternetConnection
        
        // When/Then
        do {
            _ = try await sut.fetchProducts(page: 0, limit: 10, category: "electronics")
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is NetworkError)
        }
    }
    
    func testFetchProductsMapsDTOToDomainEntityCorrectly() async throws {
        // Given
        let mockResponse = TestHelpers.createMockProductResponse(productCount: 1)
        mockNetworkService.dataToReturn = mockResponse
        
        // When
        let result = try await sut.fetchProducts(page: 0, limit: 10, category: "electronics")
        
        // Then
        let product = result.products[0]
        XCTAssertEqual(product.id, 1)
        XCTAssertEqual(product.title, "Test Product 1")
        XCTAssertEqual(product.price, 99.99)
        XCTAssertEqual(product.category, "electronics")
        XCTAssertEqual(product.brand, "TestBrand")
        XCTAssertEqual(product.stock, 50)
        XCTAssertNotNil(product.specs)
        XCTAssertEqual(product.specs?.color, "black")
        XCTAssertEqual(product.rating.rate, 4.5)
        XCTAssertEqual(product.rating.count, 100)
    }
}

