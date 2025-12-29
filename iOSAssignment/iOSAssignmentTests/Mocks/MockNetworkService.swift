//
//  MockNetworkService.swift
//  iOSAssignmentTests
//
//  Created by Raman Kumar on 28/12/25.
//

import Foundation
@testable import iOSAssignment

//  Mock Network Service for Testing
final class MockNetworkService: NetworkServiceProtocol {
    var shouldReturnError = false
    var errorToReturn: Error = NetworkError.unknown(NSError(domain: "test", code: -1))
    var dataToReturn: Decodable?
    var requestCallCount = 0
    
    func request<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        requestCallCount += 1
        
        if shouldReturnError {
            throw errorToReturn
        }
        
        guard let data = dataToReturn as? T else {
            throw NetworkError.decodingError(NSError(domain: "test", code: -1))
        }
        
        return data
    }
}

