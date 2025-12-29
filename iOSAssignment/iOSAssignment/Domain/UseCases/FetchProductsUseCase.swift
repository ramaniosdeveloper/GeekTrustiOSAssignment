//
//  FetchProductsUseCase.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 28/12/25.
//

import Foundation

//  Use Case for fetching products
protocol FetchProductsUseCaseProtocol {
    func execute(page: Int, limit: Int, category: String) async throws -> (products: [Product], pagination: Pagination)
}

final class FetchProductsUseCase: FetchProductsUseCaseProtocol {
    private let repository: ProductRepositoryProtocol
    
    init(repository: ProductRepositoryProtocol) {
        self.repository = repository
    }
    
    func execute(page: Int, limit: Int, category: String) async throws -> (products: [Product], pagination: Pagination) {
        return try await repository.fetchProducts(page: page, limit: limit, category: category)
    }
}

