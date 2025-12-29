//
//  ProductRepository.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 27/12/25.
//

import Foundation
//  Repository Implementation
final class ProductRepository: ProductRepositoryProtocol {
    private let networkService: NetworkServiceProtocol
    
    init(networkService: NetworkServiceProtocol = NetworkService()) {
        self.networkService = networkService
    }
    
    func fetchProducts(page: Int, limit: Int, category: String) async throws -> (products: [Product], pagination: Pagination) {
        let endpoint = APIEndpoint.products(page: page, limit: limit, category: category)
        let response: ProductResponseDTO = try await networkService.request(endpoint)
        
        let products = response.data.map { $0.toDomain() }
        let pagination = response.pagination.toDomain()
        
        return (products, pagination)
    }
}

