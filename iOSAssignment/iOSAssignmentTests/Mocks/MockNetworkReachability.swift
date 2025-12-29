//
//  MockNetworkReachability.swift
//  iOSAssignmentTests
//
//  Created by Raman Kumar on 28/12/25.
//

import Foundation
@testable import iOSAssignment

//  Mock Network Reachability for Testing
final class MockNetworkReachability: NetworkReachabilityProtocol {
    var isConnected: Bool = true
}

