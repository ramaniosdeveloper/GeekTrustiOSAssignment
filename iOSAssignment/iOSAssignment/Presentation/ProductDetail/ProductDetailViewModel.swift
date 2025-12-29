//
//  ProductDetailViewModel.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 28/12/25.
//

import Foundation

//  ViewModel for Product Detail
final class ProductDetailViewModel {
    private let product: Product
    
    init(product: Product) {
        self.product = product
    }
    
    var title: String {
        return product.title
    }
    
    var description: String {
        return product.description
    }
    
    var category: String {
        return product.category.capitalized
    }
    
    var brand: String {
        return product.brand
    }
    
    var price: String {
        return String(format: "$%.2f", product.price)
    }
    
    var stock: String {
        return "\(product.stock) in stock"
    }
    
    var rating: String {
        let stars = String(repeating: "⭐️", count: Int(product.rating.rate))
        return "\(stars) \(String(format: "%.1f", product.rating.rate)) (\(product.rating.count) reviews)"
    }
    
    var imageURL: String {
        return product.image
    }
    
    var specs: [String] {
        guard let specs = product.specs else { return [] }
        var specsList: [String] = []
        
        if let color = specs.color {
            specsList.append("Color: \(color)")
        }
        if let weight = specs.weight {
            specsList.append("Weight: \(weight)")
        }
        if let storage = specs.storage {
            specsList.append("Storage: \(storage)")
        }
        if let screen = specs.screen {
            specsList.append("Screen: \(screen)")
        }
        if let ram = specs.ram {
            specsList.append("RAM: \(ram)")
        }
        if let battery = specs.battery {
            specsList.append("Battery: \(battery)")
        }
        if let waterproof = specs.waterproof {
            specsList.append("Waterproof: \(waterproof ? Constants.Product.yes : Constants.Product.no)")
        }
        if let connection = specs.connection {
            specsList.append("Connection: \(connection)")
        }
        if let capacity = specs.capacity {
            specsList.append("Capacity: \(capacity)")
        }
        if let output = specs.output {
            specsList.append("Output: \(output)")
        }
        
        return specsList
    }
}

