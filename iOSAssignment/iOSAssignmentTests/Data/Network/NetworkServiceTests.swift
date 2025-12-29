//
//  NetworkServiceTests.swift
//  iOSAssignmentTests
//
//  Created by Raman Kumar on 28/12/25.
//

import XCTest
@testable import iOSAssignment

//  Tests for NetworkService
final class NetworkServiceTests: XCTestCase {
    var sut: NetworkService!
    var mockReachability: MockNetworkReachability!
    
    override func setUp() {
        super.setUp()
        mockReachability = MockNetworkReachability()
        
        let configuration = URLSessionConfiguration.ephemeral
        configuration.protocolClasses = [MockURLProtocol.self]
        let session = URLSession(configuration: configuration)
        
        sut = NetworkService(session: session, reachability: mockReachability)
    }
    
    override func tearDown() {
        sut = nil
        mockReachability = nil
        MockURLProtocol.requestHandler = nil
        super.tearDown()
    }
    
    func testRequestThrowsErrorWhenNoInternet() async {
        // Given
        mockReachability.isConnected = false
        let endpoint = APIEndpoint.products(page: 0, limit: 10, category: "electronics")
        
        // When/Then
        do {
            let _: ProductResponseDTO = try await sut.request(endpoint)
            XCTFail("Expected error to be thrown")
        } catch {
            XCTAssertTrue(error is NetworkError)
            if case NetworkError.noInternetConnection = error {
                // Success
            } else {
                XCTFail("Expected noInternetConnection error")
            }
        }
    }
    
    func testRequestSuccessfullyDecodesResponse() async throws {
        // Given
        let mockResponse = TestHelpers.createMockProductResponse()
        let jsonData = try JSONEncoder().encode(mockResponse)
        
        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 200,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, jsonData)
        }
        
        let endpoint = APIEndpoint.products(page: 0, limit: 10, category: "electronics")
        
        // When
        let result: ProductResponseDTO = try await sut.request(endpoint)
        
        // Then
        XCTAssertEqual(result.data.count, 6)
        XCTAssertEqual(result.pagination.page, 1)
    }
    
    func testRequestThrowsServerErrorForBadStatusCode() async {
        // Given
        MockURLProtocol.requestHandler = { request in
            let response = HTTPURLResponse(
                url: request.url!,
                statusCode: 500,
                httpVersion: nil,
                headerFields: nil
            )!
            return (response, Data())
        }
        
        let endpoint = APIEndpoint.products(page: 0, limit: 10, category: "electronics")
        
        // When/Then
        do {
            let _: ProductResponseDTO = try await sut.request(endpoint)
            XCTFail("Expected error to be thrown")
        } catch {
            if case NetworkError.serverError(let statusCode) = error {
                XCTAssertEqual(statusCode, 500)
            } else {
                XCTFail("Expected serverError")
            }
        }
    }
}

// MARK: - Mock URLProtocol for testing
class MockURLProtocol: URLProtocol {
    static var requestHandler: ((URLRequest) throws -> (HTTPURLResponse, Data))?
    
    override class func canInit(with request: URLRequest) -> Bool {
        return true
    }
    
    override class func canonicalRequest(for request: URLRequest) -> URLRequest {
        return request
    }
    
    override func startLoading() {
        guard let handler = MockURLProtocol.requestHandler else {
            fatalError("Request handler not set")
        }
        
        do {
            let (response, data) = try handler(request)
            client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
            client?.urlProtocol(self, didLoad: data)
            client?.urlProtocolDidFinishLoading(self)
        } catch {
            client?.urlProtocol(self, didFailWithError: error)
        }
    }
    
    override func stopLoading() {}
}

