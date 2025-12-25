//
//  NetworkService.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation

protocol NetworkService {
    func fetch<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T
}

class NetworkServiceImp: NetworkService {
    private let session: URLSession
    private let decoder: JSONDecoder
    
    init(session: URLSession = .shared) {
        self.session = session
        self.decoder = JSONDecoder()
    }
    
    func fetch<T: Decodable>(_ endpoint: APIEndpoint) async throws -> T {
        guard let components = endpoint.buildURLComponents(),
              let url = components.url else {
            throw NetworkError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.timeoutInterval = Constants.API.timeout
        request.httpMethod = "GET"
        
        do {
            let (data, response) = try await session.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }
            
            switch httpResponse.statusCode {
            case 200...299:
                do {
                    let decodedResponse = try decoder.decode(T.self, from: data)
                    return decodedResponse
                } catch {
                    throw NetworkError.decodingError
                }
            case 404:
                throw NetworkError.notFound
            case 400...499:
                throw NetworkError.invalidResponse
            case 500...599:
                throw NetworkError.serverError(httpResponse.statusCode)
            default:
                throw NetworkError.unknown
            }
        } catch let error as NetworkError {
            throw error
        } catch {
            throw NetworkError.networkError(error.localizedDescription)
        }
    }
}
