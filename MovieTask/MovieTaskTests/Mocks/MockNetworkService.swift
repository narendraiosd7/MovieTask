//
//  MockNetworkService.swift
//  MovieTaskTests
//
//  Created by NCS on 25/12/25.
//

import Foundation
@testable import MovieTask

final class MockNetworkService: NetworkService {
    var mockResponse: SearchResponse?
    var mockDetailResponse: MovieDetailDTO?
    var mockError: Error?
    
    func fetch<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        if let error = mockError {
            throw error
        }
        
        if let response = mockResponse as? T {
            return response
        }
        
        if let detailResponse = mockDetailResponse as? T {
            return detailResponse
        }
        
        throw NetworkError.unknown
    }
}
