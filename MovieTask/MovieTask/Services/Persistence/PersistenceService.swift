//
//  PersistenceService.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation
import SwiftData

protocol PersistenceService {
    func saveFavorite(movie: Movie) async throws
    func removeFavorite(imdbID: String) async throws
    func isFavorite(imdbID: String) async throws -> Bool
    func getAllFavorites() async throws -> [Movie]
}

@Model
final class MovieModel {
    var id: String
    var title: String
    var year: String
    var imdbID: String
    var type: String
    var poster: String
    var timestamp: Date
    
    init(movie: Movie) {
        self.id = movie.id
        self.title = movie.title
        self.year = movie.year
        self.imdbID = movie.imdbID
        self.type = movie.type
        self.poster = movie.poster
        self.timestamp = Date()
    }
}

class PersistenceServiceImp: PersistenceService {
    private let modelContext: ModelContext
    
    init(modelContext: ModelContext? = nil) {
        if let context = modelContext {
            self.modelContext = context
        } else {
            let schema = Schema([MovieModel.self])
            let modelConfiguration = ModelConfiguration(schema: schema, isStoredInMemoryOnly: false)
            let modelContainer = try! ModelContainer(for: schema, configurations: [modelConfiguration])
            self.modelContext = ModelContext(modelContainer)
        }
    }
    
    func saveFavorite(movie: Movie) async throws {
        let movieModel = MovieModel(movie: movie)
        modelContext.insert(movieModel)
        try modelContext.save()
    }
    
    func removeFavorite(imdbID: String) async throws {
        let descriptor = FetchDescriptor<MovieModel>(
            predicate: #Predicate { $0.imdbID == imdbID }
        )
        let results = try modelContext.fetch(descriptor)
        
        for movie in results {
            modelContext.delete(movie)
        }
        try modelContext.save()
    }
    
    func isFavorite(imdbID: String) async throws -> Bool {
        let descriptor = FetchDescriptor<MovieModel>(
            predicate: #Predicate { $0.imdbID == imdbID }
        )
        let results = try modelContext.fetch(descriptor)
        return !results.isEmpty
    }
    
    func getAllFavorites() async throws -> [Movie] {
        let descriptor = FetchDescriptor<MovieModel>(
            sortBy: [SortDescriptor(\.timestamp, order: .reverse)]
        )
        let results = try modelContext.fetch(descriptor)
        return results.map { Movie(from: $0) }
    }
}
