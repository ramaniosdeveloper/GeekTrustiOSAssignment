//
//  ProductDTOMappingTests.swift
//  iOSAssignmentTests
//
//  Created by Raman Kumar on 28/12/25.
//

import XCTest
@testable import iOSAssignment

//  Tests for DTO to Domain Entity Mapping
final class ProductDTOMappingTests: XCTestCase {
    
    func testProductDTOMapsToDomainEntityCorrectly() {
        // Given
        let dto = TestHelpers.createMockProductDTO(id: 1)
        
        // When
        let domain = dto.toDomain()
        
        // Then
        XCTAssertEqual(domain.id, dto.id)
        XCTAssertEqual(domain.title, dto.title)
        XCTAssertEqual(domain.price, dto.price)
        XCTAssertEqual(domain.description, dto.description)
        XCTAssertEqual(domain.category, dto.category)
        XCTAssertEqual(domain.brand, dto.brand)
        XCTAssertEqual(domain.stock, dto.stock)
        XCTAssertEqual(domain.image, dto.image)
    }
    
    func testSpecsDTOMapsToDomainEntityCorrectly() {
        // Given
        let specsDTO = ProductDTO.SpecsDTO(
            color: "red",
            weight: "200g",
            storage: "256GB",
            screen: "6 inch",
            ram: "8GB",
            battery: "4000mAh",
            waterproof: true,
            connection: "WiFi",
            capacity: "10000mAh",
            output: "2.4A"
        )
        
        // When
        let specs = specsDTO.toDomain()
        
        // Then
        XCTAssertEqual(specs.color, "red")
        XCTAssertEqual(specs.weight, "200g")
        XCTAssertEqual(specs.storage, "256GB")
        XCTAssertEqual(specs.screen, "6 inch")
        XCTAssertEqual(specs.ram, "8GB")
        XCTAssertEqual(specs.battery, "4000mAh")
        XCTAssertEqual(specs.waterproof, true)
        XCTAssertEqual(specs.connection, "WiFi")
        XCTAssertEqual(specs.capacity, "10000mAh")
        XCTAssertEqual(specs.output, "2.4A")
    }
    
    func testRatingDTOMapsToDomainEntityCorrectly() {
        // Given
        let ratingDTO = ProductDTO.RatingDTO(rate: 4.7, count: 250)
        
        // When
        let rating = ratingDTO.toDomain()
        
        // Then
        XCTAssertEqual(rating.rate, 4.7)
        XCTAssertEqual(rating.count, 250)
    }
    
    func testPaginationDTOMapsToDomainEntityCorrectly() {
        // Given
        let paginationDTO = PaginationDTO(page: 2, limit: 10, total: 50)
        
        // When
        let pagination = paginationDTO.toDomain()
        
        // Then
        XCTAssertEqual(pagination.page, 2)
        XCTAssertEqual(pagination.limit, 10)
        XCTAssertEqual(pagination.total, 50)
        XCTAssertTrue(pagination.hasMorePages)
    }
    
    func testPaginationHasMorePagesCalculation() {
        // Given
        let paginationWithMore = PaginationDTO(page: 0, limit: 10, total: 50)
        let paginationNoMore = PaginationDTO(page: 5, limit: 10, total: 50)
        
        // When
        let domainWithMore = paginationWithMore.toDomain()
        let domainNoMore = paginationNoMore.toDomain()
        
        // Then
        XCTAssertTrue(domainWithMore.hasMorePages)
        XCTAssertFalse(domainNoMore.hasMorePages)
    }
}

