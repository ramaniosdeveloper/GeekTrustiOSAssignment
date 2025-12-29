//
//  MockProductRepository.swift
//  iOSAssignmentTests
//
//  Created by Raman Kumar on 28/12/25.
//

import Foundation
@testable import iOSAssignment

//  Mock Repository for Testing
final class MockProductRepository: ProductRepositoryProtocol {
    var shouldReturnError = false
    var errorToReturn: Error = NetworkError.unknown(NSError(domain: "test", code: -1))
    var productsToReturn: [Product] = []
    var paginationToReturn: Pagination?
    var fetchCallCount = 0
    
    func fetchProducts(page: Int, limit: Int, category: String) async throws -> (products: [Product], pagination: Pagination) {
        fetchCallCount += 1
        
        if shouldReturnError {
            throw errorToReturn
        }
        
        let pagination = paginationToReturn ?? Pagination(page: page, limit: limit, total: productsToReturn.count)
        return (productsToReturn, pagination)
    }
}

