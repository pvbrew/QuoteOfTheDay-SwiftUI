//
//  FavouritesClientTests.swift
//  QuoteOfTheDay-SwiftUITests
//
//  Created by Panagiotis Vakalis on 6/12/26.
//

import Testing
import SwiftData
import ComposableArchitecture
@testable import QuoteOfTheDay_SwiftUI

struct FavouritesClientTests {
	private let quote1 = Quote(quote: "Quote1", author: "Author1")
	private let quote2 = Quote(quote: "Quote2", author: "Author2")
	
	// MARK: - all tests
	@Test func favouritesClient_whenThereAreNoFavourites_allShouldReturnEmpty() async throws {
		// Given
		let sut = try makeSut()
		
		// When
		let favourites = try await sut.all()
		
		// Then
		#expect(favourites.isEmpty)
	}
	
	@Test func favouritesClient_whenThereAreFavourites_allShouldReturnThem() async throws {
		// Given
		let sut = try makeSut(with: [quote1, quote2])
		
		// When
		let favourites = try await sut.all()
		
		// Then
		#expect(favourites.count == 2)
		#expect(favourites.contains(quote1))
		#expect(favourites.contains(quote2))
	}
	
	// MARK: - isFavourite tests
	@Test func favouritesClient_whenQuoteIsSaved_isFavouriteShouldBeTrue() async throws {
		// Given
		let sut = try makeSut(with: [quote1])
		
		// When
		let isFavourite = try await sut.isFavourite(quote: quote1)
		
		// Then
		#expect(isFavourite)
	}
	
	@Test func favouritesClient_whenQuoteIsNotSaved_isFavouriteShouldBeFalse() async throws {
		// Given
		let sut = try makeSut(with: [quote1])
		
		// When
		let isFavourite = try await sut.isFavourite(quote: quote2)
		
		// Then
		#expect(!isFavourite)
	}
	
	@Test func favouritesClient_whenOnlyTheQuoteMatches_isFavouriteShouldBeFalse() async throws {
		// Given
		let sut = try makeSut(with: [quote1])
		let sameQuote = Quote(quote: quote1.quote, author: "Another author")
		
		// When
		let isFavourite = try await sut.isFavourite(quote: sameQuote)
		
		// Then
		#expect(!isFavourite)
	}
	
	@Test func favouritesClient_whenOnlyTheAuthorMatches_isFavouriteShouldBeFalse() async throws {
		// Given
		let sut = try makeSut(with: [quote1])
		let sameAuthor = Quote(quote: "Another quote", author: quote1.author)
		
		// When
		let isFavourite = try await sut.isFavourite(quote: sameAuthor)
		
		// Then
		#expect(!isFavourite)
	}
	
	// MARK: - toggleFavourite tests
	@Test func favouritesClient_whenTogglingANonFavourite_shouldSaveItAndReturnTrue() async throws {
		// Given
		let sut = try makeSut()
		
		// When
		let result = try await sut.toggleFavourite(quote: quote1)
		
		// Then
		#expect(result)
		#expect(try await sut.all() == [quote1])
	}
	
	@Test func favouritesClient_whenTogglingAFavourite_shouldRemoveItAndReturnFalse() async throws {
		// Given
		let sut = try makeSut(with: [quote1, quote2])
		
		// When
		let result = try await sut.toggleFavourite(quote: quote1)
		
		// Then
		#expect(!result)
		#expect(try await sut.all() == [quote2])
	}
	
	@Test func favouritesClient_whenTogglingTwice_shouldEndUpFavouriteAgain() async throws {
		// Given
		let sut = try makeSut()
		
		// When
		let first = try await sut.toggleFavourite(quote: quote1)
		let second = try await sut.toggleFavourite(quote: quote1)
		let third = try await sut.toggleFavourite(quote: quote1)
		
		// Then
		#expect(first)
		#expect(!second)
		#expect(third)
		#expect(try await sut.all() == [quote1])
	}
	
	// MARK: - remove tests
	@Test func favouritesClient_whenRemovingAFavourite_shouldDeleteOnlyThatQuote() async throws {
		// Given
		let sut = try makeSut(with: [quote1, quote2])
		
		// When
		try await sut.remove(quote: quote1)
		
		// Then
		#expect(try await sut.all() == [quote2])
	}
	
	@Test func favouritesClient_whenRemovingANonFavourite_shouldLeaveFavouritesUntouched() async throws {
		// Given
		let sut = try makeSut(with: [quote1])
		
		// When
		try await sut.remove(quote: quote2)
		
		// Then
		#expect(try await sut.all() == [quote1])
	}
	
	// MARK: - Helpers
	private func makeSut(with quotes: [Quote] = []) throws -> FavouritesClient {
		let container = try ModelContainer(
			for: FavouriteQuote.self,
			configurations: ModelConfiguration(isStoredInMemoryOnly: true)
		)
		quotes.forEach { quote in
			container.mainContext.insert(
				FavouriteQuote(quote: quote.quote, author: quote.author)
			)
		}
		try container.mainContext.save()
		let sut = withDependencies { dependencies in
			dependencies.modelContainer = container
		} operation: {
			FavouritesClient.liveValue
		}
		return sut
	}
}
