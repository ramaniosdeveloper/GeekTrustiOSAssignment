//
//  Product.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 28/12/25.
//

import Foundation

//  Domain Entity
struct Product: Equatable {
    let id: Int
    let title: String
    let price: Double
    let description: String
    let category: String
    let brand: String
    let stock: Int
    let image: String
    let specs: Specs?
    let rating: Rating
    
    struct Specs: Equatable {
        let color: String?
        let weight: String?
        let storage: String?
        let screen: String?
        let ram: String?
        let battery: String?
        let waterproof: Bool?
        let connection: String?
        let capacity: String?
        let output: String?
    }
    
    struct Rating: Equatable {
        let rate: Double
        let count: Int
    }
}

