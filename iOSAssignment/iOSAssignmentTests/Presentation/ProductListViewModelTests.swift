//
//  ProductListViewModelTests.swift
//  iOSAssignmentTests
//
//  Created by Raman Kumar on 28/12/25.
//

import XCTest
@testable import iOSAssignment

//  Tests for ProductListViewModel
final class ProductListViewModelTests: XCTestCase {
    var sut: ProductListViewModel!
    var mockRepository: MockProductRepository!
    var mockUseCase: FetchProductsUseCase!
    
    override func setUp() {
        super.setUp()
        mockRepository = MockProductRepository()
        mockUseCase = FetchProductsUseCase(repository: mockRepository)
        sut = ProductListViewModel(fetchProductsUseCase: mockUseCase)
    }
    
    override func tearDown() {
        sut = nil
        mockUseCase = nil
        mockRepository = nil
        super.tearDown()
    }
    
    func testInitialState() {
        // Then
        XCTAssertEqual(sut.numberOfProducts(), 0)
        XCTAssertEqual(sut.currentPage, 0)
        XCTAssertFalse(sut.isLoading)
        XCTAssertTrue(sut.hasMorePages)
    }
    
    func testLoadProductsSuccessfully() async {
        // Given
        let mockProducts = TestHelpers.createMockProducts(count: 6)
        mockRepository.productsToReturn = mockProducts
        mockRepository.paginationToReturn = Pagination(page: 0, limit: 10, total: 20)
        
        let expectation = XCTestExpectation(description: "Products loaded")
        var stateChanges: [ViewState] = []
        
        sut.onStateChanged = { state in
            stateChanges.append(state)
            if case .success = state {
                expectation.fulfill()
            }
        }
        
        // When
        sut.loadProducts()
        
        // Then
        await fulfillment(of: [expectation], timeout: 2.0)
        XCTAssertEqual(sut.numberOfProducts(), 6)
        XCTAssertEqual(sut.currentPage, 1)
        XCTAssertTrue(stateChanges.contains(where: { if case .loading = $0 { return true }; return false }))
        XCTAssertTrue(stateChanges.contains(where: { if case .success = $0 { return true }; return false }))
    }
    
    func testLoadProductsWithError() async {
        // Given
        mockRepository.shouldReturnError = true
        mockRepository.errorToReturn = NetworkError.noInternetConnection
        
        let expectation = XCTestExpectation(description: "Error received")
        var receivedError: Error?
        
        sut.onStateChanged = { state in
            if case .error(let error) = state {
                receivedError = error
                expectation.fulfill()
            }
        }
        
        // When
        sut.loadProducts()
        
        // Then
        await fulfillment(of: [expectation], timeout: 2.0)
        XCTAssertNotNil(receivedError)
        XCTAssertEqual(sut.numberOfProducts(), 0)
    }
    
    func testLoadProductsWithRefresh() async {
        // Given
        let initialProducts = TestHelpers.createMockProducts(count: 3)
        mockRepository.productsToReturn = initialProducts
        mockRepository.paginationToReturn = Pagination(page: 0, limit: 10, total: 20)
        
        let expectation1 = XCTestExpectation(description: "First load")
        sut.onStateChanged = { state in
            if case .success = state {
                expectation1.fulfill()
            }
        }
        
        sut.loadProducts()
        await fulfillment(of: [expectation1], timeout: 2.0)
        
        // When - Refresh
        let newProducts = TestHelpers.createMockProducts(count: 5)
        mockRepository.productsToReturn = newProducts
        
        let expectation2 = XCTestExpectation(description: "Refresh load")
        sut.onStateChanged = { state in
            if case .success = state {
                expectation2.fulfill()
            }
        }
        
        sut.loadProducts(refresh: true)
        await fulfillment(of: [expectation2], timeout: 2.0)
        
        // Then
        XCTAssertEqual(sut.numberOfProducts(), 5)
        XCTAssertEqual(sut.currentPage, 1)
    }
    
    func testLoadNextPage() async {
        // Given - Initial load
        let initialProducts = TestHelpers.createMockProducts(count: 6)
        mockRepository.productsToReturn = initialProducts
        mockRepository.paginationToReturn = Pagination(page: 0, limit: 10, total: 20)
        
        let expectation1 = XCTestExpectation(description: "First load")
        sut.onStateChanged = { state in
            if case .success = state {
                expectation1.fulfill()
            }
        }
        sut.loadProducts()
        await fulfillment(of: [expectation1], timeout: 2.0)
        
        // When - Load next page
        let nextPageProducts = TestHelpers.createMockProducts(count: 6)
        mockRepository.productsToReturn = nextPageProducts
        mockRepository.paginationToReturn = Pagination(page: 1, limit: 10, total: 20)
        
        let expectation2 = XCTestExpectation(description: "Next page loaded")
        sut.onProductsUpdated = { _ in
            expectation2.fulfill()
        }
        
        sut.loadNextPage()
        await fulfillment(of: [expectation2], timeout: 2.0)
        
        // Then
        XCTAssertEqual(sut.numberOfProducts(), 12)
        XCTAssertEqual(sut.currentPage, 2)
    }
    
    func testLoadProductsShowsEmptyState() async {
        // Given
        mockRepository.productsToReturn = []
        mockRepository.paginationToReturn = Pagination(page: 0, limit: 10, total: 0)
        
        let expectation = XCTestExpectation(description: "Empty state")
        
        sut.onStateChanged = { state in
            if case .empty = state {
                expectation.fulfill()
            }
        }
        
        // When
        sut.loadProducts()
        
        // Then
        await fulfillment(of: [expectation], timeout: 2.0)
        XCTAssertEqual(sut.numberOfProducts(), 0)
    }
    
    func testProductAtIndex() async {
        // Given
        let mockProducts = TestHelpers.createMockProducts(count: 3)
        mockRepository.productsToReturn = mockProducts
        mockRepository.paginationToReturn = Pagination(page: 0, limit: 10, total: 20)
        
        let expectation = XCTestExpectation(description: "Products loaded")
        sut.onStateChanged = { state in
            if case .success = state {
                expectation.fulfill()
            }
        }
        
        sut.loadProducts()
        await fulfillment(of: [expectation], timeout: 2.0)
        
        // When/Then
        let product = sut.product(at: 1)
        XCTAssertNotNil(product)
        XCTAssertEqual(product?.id, 2)
        
        let invalidProduct = sut.product(at: 10)
        XCTAssertNil(invalidProduct)
    }
    
    func testShouldLoadMore() async {
        // Given
        let mockProducts = TestHelpers.createMockProducts(count: 10)
        mockRepository.productsToReturn = mockProducts
        mockRepository.paginationToReturn = Pagination(page: 0, limit: 10, total: 20)
        
        let expectation = XCTestExpectation(description: "Products loaded")
        sut.onStateChanged = { state in
            if case .success = state {
                expectation.fulfill()
            }
        }
        
        sut.loadProducts()
        await fulfillment(of: [expectation], timeout: 2.0)
        
        // When/Then
        XCTAssertTrue(sut.shouldLoadMore(at: 7)) // Within threshold
        XCTAssertTrue(sut.shouldLoadMore(at: 9)) // At the end
        XCTAssertFalse(sut.shouldLoadMore(at: 0)) // Beginning
    }
}

