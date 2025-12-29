//
//  NetworkError.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 27/12/25.
//

import Foundation

//  Network Error Types
enum NetworkError: Error, LocalizedError {
    case noInternetConnection
    case invalidURL
    case invalidResponse
    case decodingError(Error)
    case serverError(statusCode: Int)
    case unknown(Error)
    
    var errorDescription: String? {
        switch self {
        case .noInternetConnection:
            return "No internet connection. Please check your network settings."
        case .invalidURL:
            return "Invalid URL. Please try again later."
        case .invalidResponse:
            return "Invalid response from server."
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        case .serverError(let statusCode):
            return "Server error with status code: \(statusCode)"
        case .unknown(let error):
            return "An unexpected error occurred: \(error.localizedDescription)"
        }
    }
}

