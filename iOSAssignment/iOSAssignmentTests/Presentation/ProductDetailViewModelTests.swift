//
//  ProductDetailViewModelTests.swift
//  iOSAssignmentTests
//
//  Created by Raman Kumar on 28/12/25.
//

import XCTest
@testable import iOSAssignment

//  Tests for ProductDetailViewModel
final class ProductDetailViewModelTests: XCTestCase {
    var sut: ProductDetailViewModel!
    var mockProduct: Product!
    
    override func setUp() {
        super.setUp()
        mockProduct = TestHelpers.createMockProduct(id: 1)
        sut = ProductDetailViewModel(product: mockProduct)
    }
    
    override func tearDown() {
        sut = nil
        mockProduct = nil
        super.tearDown()
    }
    
    func testTitleReturnsCorrectValue() {
        // When/Then
        XCTAssertEqual(sut.title, "Test Product 1")
    }
    
    func testDescriptionReturnsCorrectValue() {
        // When/Then
        XCTAssertEqual(sut.description, "Test description")
    }
    
    func testCategoryReturnsCapitalizedValue() {
        // When/Then
        XCTAssertEqual(sut.category, "Electronics")
    }
    
    func testBrandReturnsCorrectValue() {
        // When/Then
        XCTAssertEqual(sut.brand, "TestBrand")
    }
    
    func testPriceReturnsFormattedValue() {
        // When/Then
        XCTAssertEqual(sut.price, "$99.99")
    }
    
    func testStockReturnsCorrectValue() {
        // When/Then
        XCTAssertEqual(sut.stock, "50 in stock")
    }
    
    func testRatingReturnsFormattedValue() {
        // When/Then
        XCTAssertTrue(sut.rating.contains("4.5"))
        XCTAssertTrue(sut.rating.contains("100"))
        XCTAssertTrue(sut.rating.contains("⭐️"))
    }
    
    func testImageURLReturnsCorrectValue() {
        // When/Then
        XCTAssertEqual(sut.imageURL, "https://example.com/image.jpg")
    }
    
    func testSpecsReturnsFormattedList() {
        // When/Then
        let specs = sut.specs
        XCTAssertTrue(specs.contains("Color: black"))
        XCTAssertTrue(specs.contains("Weight: 180g"))
        XCTAssertTrue(specs.contains("Storage: 128GB"))
        XCTAssertEqual(specs.count, 3)
    }
    
    func testSpecsReturnsEmptyArrayWhenNoSpecs() {
        // Given
        let productWithoutSpecs = Product(
            id: 1,
            title: "Test",
            price: 99.99,
            description: "Test",
            category: "electronics",
            brand: "Test",
            stock: 10,
            image: "test.jpg",
            specs: nil,
            rating: Product.Rating(rate: 4.0, count: 10)
        )
        sut = ProductDetailViewModel(product: productWithoutSpecs)
        
        // When/Then
        XCTAssertTrue(sut.specs.isEmpty)
    }
}

