//
//  MovieDetailView.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import SwiftUI

struct MovieDetailView: View {
    let movie: Movie
    let isFavorite: Bool
    let onFavoriteToggle: () -> Void
    
    @StateObject private var viewModel: MovieDetailViewModel
    @Environment(\.horizontalSizeClass) var horizontalSizeClass
    
    init(movie: Movie, isFavorite: Bool, onFavoriteToggle: @escaping () -> Void) {
        self.movie = movie
        self.isFavorite = isFavorite
        self.onFavoriteToggle = onFavoriteToggle
        _viewModel = StateObject(wrappedValue: MovieDetailViewModel(imdbID: movie.imdbID))
    }
    
    var body: some View {
        ZStack {
            if viewModel.model.isLoading {
                ProgressView()
            } else if let error = viewModel.model.error {
                errorView(error)
            } else if let detail = viewModel.model.movieDetail {
                detailContent(detail)
            }
        }
        .navigationTitle(movie.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .topBarTrailing) {
                Button(action: {
                    onFavoriteToggle()
                    viewModel.send(.toggleFavorite(movie: movie))
                }) {
                    Image(systemName: viewModel.model.isFavorite ? "heart.fill" : "heart")
                        .foregroundColor(viewModel.model.isFavorite ? .red : .gray)
                }
            }
        }
    }
}

private extension MovieDetailView {
    
    func detailContent(_ detail: MovieDetail) -> some View {
        ScrollView {
            VStack(alignment: .leading, spacing: 16) {
                AsyncImage(url: URL(string: detail.poster)) { phase in
                    switch phase {
                    case .success(let image):
                        image
                            .resizable()
                            .aspectRatio(contentMode: .fit)
                    case .failure:
                        Image(systemName: "photo")
                            .foregroundColor(.gray)
                    default:
                        ProgressView()
                    }
                }
                .frame(maxHeight: 300)
                .cornerRadius(8)
                .padding(.horizontal)
                
                VStack(alignment: .leading, spacing: 12) {
                    HStack(spacing: 8) {
                        Image(systemName: "star.fill")
                            .foregroundColor(.yellow)
                        Text(detail.imdbRating)
                            .font(.headline)
                        Text("(\(detail.imdbVotes) votes)")
                            .font(.caption)
                            .foregroundColor(.gray)
                    }
                    
                    DetailInfoRow(label: "Year", value: detail.year)
                    DetailInfoRow(label: "Rated", value: detail.rated)
                    DetailInfoRow(label: "Released", value: detail.released)
                    DetailInfoRow(label: "Runtime", value: detail.runtime)
                    DetailInfoRow(label: "Genre", value: detail.genre)
                    DetailInfoRow(label: "Director", value: detail.director)
                    DetailInfoRow(label: "Writer", value: detail.writer)
                    DetailInfoRow(label: "Actors", value: detail.actors)
                    DetailInfoRow(label: "Country", value: detail.country)
                    DetailInfoRow(label: "Language", value: detail.language)
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Plot")
                            .font(.headline)
                        Text(detail.plot)
                            .font(.body)
                            .foregroundColor(.gray)
                    }
                    
                    if !detail.awards.isEmpty && detail.awards != "N/A" {
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Awards")
                                .font(.headline)
                            Text(detail.awards)
                                .font(.caption)
                                .foregroundColor(.gray)
                        }
                    }
                }
                .padding()
            }
        }
    }
    
    func errorView(_ error: NetworkError) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.red)
            
            Text("Error Loading Details")
                .font(.headline)
            
            Text(error.localizedDescription)
                .font(.body)
                .multilineTextAlignment(.center)
        }
        .padding()
    }
}
