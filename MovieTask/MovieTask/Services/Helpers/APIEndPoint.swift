//
//  APIEndPoint.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation

enum APIEndpoint {
    case searchMovies(query: String, page: Int = 1)
    case getMovieDetails(imdbID: String)
    
    var path: String {
        return ""
    }
    
    func buildURLComponents() -> URLComponents? {
        var components = URLComponents(string: Constants.API.baseURL)
        components?.queryItems = [
            URLQueryItem(name: "apikey", value: Constants.API.apiKey)
        ]
        
        switch self {
        case .searchMovies(let query, let page):
            components?.queryItems?.append(contentsOf: [
                URLQueryItem(name: "s", value: query),
                URLQueryItem(name: "type", value: "movie"),
                URLQueryItem(name: "page", value: "\(page)")
            ])
            
        case .getMovieDetails(let imdbID):
            components?.queryItems?.append(contentsOf: [
                URLQueryItem(name: "i", value: imdbID),
                URLQueryItem(name: "plot", value: "full")
            ])
        }
        
        return components
    }
}
