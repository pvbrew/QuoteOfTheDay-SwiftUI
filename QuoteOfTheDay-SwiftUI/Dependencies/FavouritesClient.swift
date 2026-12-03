//
//  FavouritesLocalClient.swift
//  QuoteOfTheDay-SwiftUI
//
//  Created by Panagiotis Vakalis on 3/12/26.
//

import Foundation
import ComposableArchitecture
import SwiftData

@DependencyClient
struct FavouritesClient {
	var all: () async throws -> [Quote]
	var remove: (_ quote: Quote) async throws -> Void
}

extension FavouritesClient: DependencyKey {
	static let liveValue = FavouritesClient.live(container: .shared)
	static let testValue = FavouritesClient()
	static let previewValue = FavouritesClient { [] } remove: { _ in }
	
	private static func live(container: ModelContainer) -> FavouritesClient {
		FavouritesClient {
			try await MainActor.run {
				let favourites = try container.mainContext.fetch(
					FetchDescriptor<FavouriteQuote>()
				)
				return favourites.map { favouriteQuote in
					Quote(
						quote: favouriteQuote.quote,
						author: favouriteQuote.author
					)
				}
			}
		} remove: { quote in
			try await MainActor.run {
				let context = container.mainContext
				let predicate = #Predicate<FavouriteQuote> { favouriteQuote in
					favouriteQuote.quote == quote.quote
					&& favouriteQuote.author == quote.author
				}
				let matches = try context.fetch(
					FetchDescriptor<FavouriteQuote>(predicate: predicate)
				)
				matches.forEach(context.delete)
				try context.save()
			}
		}
	}
}

extension DependencyValues {
	var favouritesClient: FavouritesClient {
		get {
			self[FavouritesClient.self]
		}
		set {
			self[FavouritesClient.self] = newValue
		}
	}
}
