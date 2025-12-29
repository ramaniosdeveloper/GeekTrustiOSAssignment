//
//  ProductRepositoryProtocol.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 28/12/25.
//

import Foundation

//  Repository Protocol
protocol ProductRepositoryProtocol {
    func fetchProducts(page: Int, limit: Int, category: String) async throws -> (products: [Product], pagination: Pagination)
}

