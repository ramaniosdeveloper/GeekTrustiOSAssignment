//
//  TestHelpers.swift
//  iOSAssignmentTests
//
//  Created by Raman Kumar on 28/12/25.
//

import Foundation
@testable import iOSAssignment

//  Test Helper Functions
enum TestHelpers {
    static func createMockProduct(id: Int = 1) -> Product {
        return Product(
            id: id,
            title: "Test Product \(id)",
            price: 99.99,
            description: "Test description",
            category: "electronics",
            brand: "TestBrand",
            stock: 50,
            image: "https://example.com/image.jpg",
            specs: Product.Specs(
                color: "black",
                weight: "180g",
                storage: "128GB",
                screen: nil,
                ram: nil,
                battery: nil,
                waterproof: nil,
                connection: nil,
                capacity: nil,
                output: nil
            ),
            rating: Product.Rating(rate: 4.5, count: 100)
        )
    }
    
    static func createMockProducts(count: Int) -> [Product] {
        return (1...count).map { createMockProduct(id: $0) }
    }
    
    static func createMockPagination(page: Int = 0, limit: Int = 10, total: Int = 20) -> Pagination {
        return Pagination(page: page, limit: limit, total: total)
    }
    
    static func createMockProductDTO(id: Int = 1) -> ProductDTO {
        return ProductDTO(
            id: id,
            title: "Test Product \(id)",
            price: 99.99,
            description: "Test description",
            category: "electronics",
            brand: "TestBrand",
            stock: 50,
            image: "https://example.com/image.jpg",
            specs: ProductDTO.SpecsDTO(
                color: "black",
                weight: "180g",
                storage: "128GB",
                screen: nil,
                ram: nil,
                battery: nil,
                waterproof: nil,
                connection: nil,
                capacity: nil,
                output: nil
            ),
            rating: ProductDTO.RatingDTO(rate: 4.5, count: 100)
        )
    }
    
    static func createMockProductResponse(productCount: Int = 6) -> ProductResponseDTO {
        let products = (1...productCount).map { createMockProductDTO(id: $0) }
        let pagination = PaginationDTO(page: 1, limit: 10, total: 20)
        return ProductResponseDTO(data: products, pagination: pagination)
    }
}

