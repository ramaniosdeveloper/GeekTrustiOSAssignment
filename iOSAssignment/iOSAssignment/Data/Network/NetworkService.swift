//
//  NetworkService.swift
//  iOSAssignment
//
//  Created by Raman Kumar on 27/12/25.
//

import Foundation

//  Generic Network Service using NSURLSession
protocol NetworkServiceProtocol {
    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T
}

final class NetworkService: NetworkServiceProtocol {
    private let session: URLSession
    private let reachability: NetworkReachabilityProtocol
    
    init(session: URLSession = .shared, reachability: NetworkReachabilityProtocol = NetworkReachability.shared) {
        self.session = session
        self.reachability = reachability
    }
    
    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        // Check internet connectivity
        guard reachability.isConnected else {
            throw NetworkError.noInternetConnection
        }
        
        // Validate URL
        guard let url = endpoint.url else {
            throw NetworkError.invalidURL
        }
        
        // Create request
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method
        endpoint.headers.forEach { key, value in
            request.setValue(value, forHTTPHeaderField: key)
        }
        
        // Make network call
        let (data, response) = try await session.data(for: request)
        
        // Validate response
        guard let httpResponse = response as? HTTPURLResponse else {
            throw NetworkError.invalidResponse
        }
        
        guard (200...299).contains(httpResponse.statusCode) else {
            throw NetworkError.serverError(statusCode: httpResponse.statusCode)
        }
        
        // Decode response
        do {
            let decoder = JSONDecoder()
            let decodedData = try decoder.decode(T.self, from: data)
            return decodedData
        } catch {
            throw NetworkError.decodingError(error)
        }
    }
}

