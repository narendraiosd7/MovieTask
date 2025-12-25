//
//  NetworkError.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation

enum NetworkError: LocalizedError, Equatable {
    case invalidURL
    case networkError(String)
    case decodingError
    case invalidResponse
    case notFound
    case serverError(Int)
    case unknown
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL"
        case .networkError(let message):
            return "Network error: \(message)"
        case .decodingError:
            return "Failed to decode response"
        case .invalidResponse:
            return "Invalid response from server"
        case .notFound:
            return "Resource not found"
        case .serverError(let code):
            return "Server error: \(code)"
        case .unknown:
            return "Unknown error occurred"
        }
    }
}
