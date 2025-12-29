//
//  ProductDTO.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 27/12/25.
//

import Foundation

//  Data Transfer Object for Product API Response
struct ProductResponseDTO: Codable {
    let data: [ProductDTO]
    let pagination: PaginationDTO
}

struct ProductDTO: Codable {
    let id: Int
    let title: String
    let price: Double
    let description: String
    let category: String
    let brand: String
    let stock: Int
    let image: String
    let specs: SpecsDTO?
    let rating: RatingDTO
    
    struct SpecsDTO: Codable {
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
    
    struct RatingDTO: Codable {
        let rate: Double
        let count: Int
    }
}

// MARK: - Mapping to Domain Entity
extension ProductDTO {
    func toDomain() -> Product {
        return Product(
            id: id,
            title: title,
            price: price,
            description: description,
            category: category,
            brand: brand,
            stock: stock,
            image: image,
            specs: specs?.toDomain(),
            rating: rating.toDomain()
        )
    }
}

extension ProductDTO.SpecsDTO {
    func toDomain() -> Product.Specs {
        return Product.Specs(
            color: color,
            weight: weight,
            storage: storage,
            screen: screen,
            ram: ram,
            battery: battery,
            waterproof: waterproof,
            connection: connection,
            capacity: capacity,
            output: output
        )
    }
}

extension ProductDTO.RatingDTO {
    func toDomain() -> Product.Rating {
        return Product.Rating(rate: rate, count: count)
    }
}

