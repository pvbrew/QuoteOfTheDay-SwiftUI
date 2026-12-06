//
//  FavouritesClient.swift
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
	var isFavourite: (_ quote: Quote) async throws -> Bool
	var toggleFavourite: (_ quote: Quote) async throws -> Bool
}

extension FavouritesClient: DependencyKey {
	static var liveValue: FavouritesClient {
		@Dependency(\.modelContainer) var container
		return live(container: container)
	}
	static let testValue = FavouritesClient()
	static let previewValue = FavouritesClient {
		[]
	} remove: { _ in
	} isFavourite: { _ in
		false
	} toggleFavourite: { _ in
		true
	}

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
				let matches = try find(quote, in: context)
				matches.forEach(context.delete)
				try context.save()
			}
		} isFavourite: { quote in
			try await MainActor.run {
				try !find(quote, in: container.mainContext).isEmpty
			}
		} toggleFavourite: { quote in
			try await MainActor.run {
				let context = container.mainContext
				let matches = try find(quote, in: context)
				if matches.isEmpty {
					context.insert(
						FavouriteQuote(quote: quote.quote, author: quote.author)
					)
					try context.save()
					return true
				} else {
					matches.forEach(context.delete)
					try context.save()
					return false
				}
			}
		}
	}
	
	@MainActor
	private static func find(
		_ quote: Quote,
		in context: ModelContext
	) throws -> [FavouriteQuote] {
		let predicate = #Predicate<FavouriteQuote> { favouriteQuote in
			favouriteQuote.quote == quote.quote
			&& favouriteQuote.author == quote.author
		}
		return try context.fetch(
			FetchDescriptor<FavouriteQuote>(predicate: predicate)
		)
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
