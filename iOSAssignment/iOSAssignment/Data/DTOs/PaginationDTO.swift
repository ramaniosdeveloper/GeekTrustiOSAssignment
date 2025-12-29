//
//  PaginationDTO.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 27/12/25.
//

import Foundation
//  Data Transfer Object for Pagination
struct PaginationDTO: Codable {
    let page: Int
    let limit: Int
    let total: Int
}

// MARK: - Mapping to Domain Entity
extension PaginationDTO {
    func toDomain() -> Pagination {
        return Pagination(page: page, limit: limit, total: total)
    }
}

