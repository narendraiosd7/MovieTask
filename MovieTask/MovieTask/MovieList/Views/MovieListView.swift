//
//  MovieListView.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import SwiftUI

struct MovieListView: View {
    @StateObject private var viewModel = MovieListViewModel()
    @State private var searchText: String = ""
    
    var body: some View {
        NavigationStack {
            VStack(spacing: 0) {
                SearchBar(text: $searchText, onSearch: { query in
                    viewModel.send(.searchMovies(query: query))
                })
                .onChange(of: searchText) { oldValue, newValue in
                    if newValue.isEmpty && !oldValue.isEmpty {
                        viewModel.send(.clearResults)
                        viewModel.send(.loadFavorites)
                    }
                }
                .padding()
                
                if viewModel.model.movies.isEmpty &&
                    viewModel.model.error == nil &&
                    searchText.isEmpty {
                    emptyStateView
                } else if let error = viewModel.model.error {
                    errorView(error)
                } else if viewModel.model.movies.isEmpty &&
                            !searchText.isEmpty &&
                            !viewModel.model.isLoading {
                    noResultsView
                } else {
                    movieListView
                }
            }
            .navigationTitle("Movies")
            .navigationDestination(isPresented: $viewModel.showDetailView) {
                if let selectedMovie = viewModel.model.selectedMovie {
                    MovieDetailView(
                        movie: selectedMovie,
                        isFavorite: viewModel.model.favorites.contains(selectedMovie.imdbID),
                        onFavoriteToggle: {
                            viewModel.send(.toggleFavorite(movie: selectedMovie))
                        }
                    )
                }
            }
        }
    }
}

private extension MovieListView {
    
    var movieListView: some View {
        List {
            ForEach(viewModel.model.movies) { movie in
                MovieListItemView(
                    movie: movie,
                    isFavorite: viewModel.model.favorites.contains(movie.imdbID),
                    onTap: {
                        viewModel.send(.showDetail(movie: movie))
                    },
                    onFavoriteTap: {
                        viewModel.send(.toggleFavorite(movie: movie))
                    }
                )
            }
            
            if viewModel.model.hasMoreResults &&
                !viewModel.model.isLoading &&
                !viewModel.model.searchQuery.isEmpty {
                HStack {
                    Spacer()
                    ProgressView()
                    Spacer()
                }
                .id(UUID())
                .listRowInsets(EdgeInsets())
                .listRowSeparator(.hidden)
                .onAppear {
                    if !viewModel.model.isLoading && viewModel.model.hasMoreResults {
                        viewModel.send(.loadNextPage)
                    }
                }
            }
        }
        .listStyle(.plain)
        .overlay {
            if viewModel.model.isLoading &&
                !viewModel.model.searchQuery.isEmpty &&
                viewModel.model.movies.isEmpty {
                ProgressView()
            }
        }
    }
    
    var emptyStateView: some View {
        VStack(spacing: 16) {
            Image(systemName: "film")
                .font(.system(size: 48))
                .foregroundColor(.gray)
            
            Text("Search for movies")
                .font(.headline)
                .foregroundColor(.gray)
            
            Text("Start typing to find your favorite movies")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGray6))
    }
    
    var noResultsView: some View {
        VStack(spacing: 16) {
            Image(systemName: "magnifyingglass")
                .font(.system(size: 48))
                .foregroundColor(.gray)
            
            Text("No Movies Found")
                .font(.headline)
                .foregroundColor(.gray)
            
            Text("Try searching with different keywords")
                .font(.caption)
                .foregroundColor(.gray)
        }
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGray6))
    }
    
    func errorView(_ error: NetworkError) -> some View {
        VStack(spacing: 12) {
            Image(systemName: "exclamationmark.triangle")
                .font(.system(size: 48))
                .foregroundColor(.red)
            
            Text("Error")
                .font(.headline)
            
            Text(error.localizedDescription)
                .font(.body)
                .multilineTextAlignment(.center)
            
            Button(action: {
                viewModel.send(.retry)
            }) {
                Text("Retry")
                    .fontWeight(.semibold)
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding(.vertical, 12)
                    .background(Color.blue)
                    .cornerRadius(8)
            }
            .padding(.top, 8)
        }
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(Color(.systemGray6))
    }
}
