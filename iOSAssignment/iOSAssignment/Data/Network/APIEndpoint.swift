//
//  APIEndpoint.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 27/12/25.
//

import Foundation

//  API Endpoint Configuration
enum APIEndpoint {
    case products(page: Int, limit: Int, category: String)
    
    var url: URL? {
        switch self {
        case .products(let page, let limit, let category):
            var components = URLComponents(string: "https://fakeapi.net/products")
            components?.queryItems = [
                URLQueryItem(name: "page", value: "\(page)"),
                URLQueryItem(name: "limit", value: "\(limit)"),
                URLQueryItem(name: "category", value: category)
            ]
            return components?.url
        }
    }
    
    var method: String {
        switch self {
        case .products:
            return "GET"
        }
    }
    
    var headers: [String: String] {
        return [
            "Content-Type": "application/json",
            "Accept": "application/json"
        ]
    }
}

