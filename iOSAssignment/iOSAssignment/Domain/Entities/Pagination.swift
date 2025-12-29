//
//  Pagination.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 28/12/25.
//

import Foundation

//  Domain Entity
struct Pagination: Equatable {
    let page: Int
    let limit: Int
    let total: Int
    
    var hasMorePages: Bool {
        return (page * limit) < total
    }
    
    var totalPages: Int {
        return (total + limit - 1) / limit
    }
}

