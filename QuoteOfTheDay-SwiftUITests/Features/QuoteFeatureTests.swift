//
//  QuoteFeatureTests.swift
//  QuoteOfTheDay-SwiftUITests
//
//  Created by Panagiotis Vakalis on 5/12/26.
//

import Testing
import ComposableArchitecture
@testable import QuoteOfTheDay_SwiftUI

struct QuoteFeatureTests {
	private let quote = Quote(quote: "Quote", author: "Author")
	// MARK: - Fetch tests
	@Test func quoteFeature_whenFetchingQuoteSucceedsAndItIsNotFavourite_quoteShouldBeLoadedAndNotFavourite() async {
		// Given
		let store = TestStore(initialState: QuoteFeature.State()) {
			QuoteFeature()
		} withDependencies: { dependencies in
			dependencies.quoteClient.randomQuote = {
				quote
			}
			dependencies.favouritesClient.isFavourite = { _ in
				false
			}
		}

		// When
		await store.send(.fetchQuote)
		
		// Then
		await store.receive(\.quoteFetched, quote) { state in
			state.loadState = .loaded(quote)
		}
		await store.receive(\.isFavouriteResponded, false)
	}
	
	@Test func quoteFeature_whenFetchingQuoteSucceedsAndItIsFavourite_quoteShouldBeLoadedAndFavourite() async {
		// Given
		let store = TestStore(initialState: QuoteFeature.State()) {
			QuoteFeature()
		} withDependencies: { dependencies in
			dependencies.quoteClient.randomQuote = {
				quote
			}
			dependencies.favouritesClient.isFavourite = { _ in
				true
			}
		}
		
		// When
		await store.send(.fetchQuote)
		
		// Then
		await store.receive(\.quoteFetched, quote) { state in
			state.loadState = .loaded(quote)
		}
		await store.receive(\.isFavouriteResponded, true) { state in
			state.isFavourite = true
		}
	}
	
	@Test func quoteFeature_whenFetchingQuoteFails_loadStateShouldBeFailed() async {
		// Given
		let store = TestStore(initialState: QuoteFeature.State()) {
			QuoteFeature()
		} withDependencies: { dependencies in
			dependencies.quoteClient.randomQuote = {
				throw TestError()
			}
		}
		
		// When
		await store.send(.fetchQuote)
		
		// Then
		await store.receive(\.quoteFetchFailed) { state in
			state.loadState = .failed("Test error")
		}
	}
	
	@Test func quoteFeature_whenFetchingNewQuoteAfterAFavouriteOne_isFavouriteShouldBeResetForTheNewQuote() async {
		// Given
		let otherQuote = Quote(quote: "Other quote", author: "Other author")
		let store = TestStore(
			initialState: QuoteFeature.State(
				loadState: .loaded(quote),
				isFavourite: true
			)
		) {
			QuoteFeature()
		} withDependencies: { dependencies in
			dependencies.quoteClient.randomQuote = {
				otherQuote
			}
			dependencies.favouritesClient.isFavourite = { _ in
				false
			}
		}
		
		// When
		await store.send(.fetchQuote) { state in
			state.loadState = .loading
		}
		
		// Then
		await store.receive(\.quoteFetched, otherQuote) { state in
			state.loadState = .loaded(otherQuote)
			state.isFavourite = false
		}
		await store.receive(\.isFavouriteResponded, false)
	}
	
	@Test func quoteFeature_whenCheckingIsFavouriteFails_alertShouldBeShownAndQuoteShouldStayLoaded() async {
		// Given
		let store = TestStore(initialState: QuoteFeature.State()) {
			QuoteFeature()
		} withDependencies: { dependencies in
			dependencies.quoteClient.randomQuote = {
				quote
			}
			dependencies.favouritesClient.isFavourite = { _ in
				throw TestError()
			}
		}
		
		// When
		await store.send(.fetchQuote)
		
		// Then
		await store.receive(\.quoteFetched, quote) { state in
			state.loadState = .loaded(quote)
		}
		await store.receive(\.isFavouriteFailed) { state in
			state.alert = .error(TestError())
		}
	}
	
	@Test func quoteFeature_whenFetchingWhileTogglingIsInFlight_toggleResultShouldBeDropped() async {
		// Given
		let clock = TestClock()
		let otherQuote = Quote(quote: "Other quote", author: "Other author")
		let store = TestStore(
			initialState: QuoteFeature.State(loadState: .loaded(quote))
		) {
			QuoteFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.toggleFavourite = { _ in
				try await clock.sleep(for: .seconds(1))
				return true
			}
			dependencies.quoteClient.randomQuote = { otherQuote }
			dependencies.favouritesClient.isFavourite = { _ in false }
		}
		
		// When
		await store.send(.toggleFavourite)
		await store.send(.fetchQuote) { state in
			state.loadState = .loading
		}
		await store.receive(\.quoteFetched, otherQuote) { state in
			state.loadState = .loaded(otherQuote)
		}
		await store.receive(\.isFavouriteResponded, false)
		await clock.advance(by: .seconds(1))
		
		// Then
		// No .favouriteToggled is received: isFavourite stays false for the new quote
	}
	
	// MARK: - Toggle tests
	@Test func quoteFeature_whenTogglingANonFavouriteQuote_quoteShouldBecomeFavourite() async {
		// Given
		let store = TestStore(
			initialState: QuoteFeature.State(loadState: .loaded(quote))
		) {
			QuoteFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.toggleFavourite = { _ in
				true
			}
		}
		
		// When
		await store.send(.toggleFavourite)
		
		// Then
		await store.receive(\.favouriteToggled, true) { state in
			state.isFavourite = true
			state.didToggle = true
		}
	}
	
	@Test func quoteFeature_whenTogglingAFavouriteQuote_quoteShouldNoLongerBeFavourite() async {
		// Given
		let store = TestStore(
			initialState: QuoteFeature.State(
				loadState: .loaded(quote),
				isFavourite: true
			)
		) {
			QuoteFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.toggleFavourite = { _ in
				false
			}
		}
		
		// When
		await store.send(.toggleFavourite)
		
		// Then
		await store.receive(\.favouriteToggled, false) { state in
			state.isFavourite = false
			state.didToggle = true
		}
	}
	
	@Test func quoteFeature_whenTogglingTwice_didToggleShouldBeResetAndSetAgainEachTime() async {
		// Given
		let store = TestStore(
			initialState: QuoteFeature.State(loadState: .loaded(quote))
		) {
			QuoteFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.toggleFavourite = { _ in
				true
			}
		}
		
		// When
		await store.send(.toggleFavourite)
		await store.receive(\.favouriteToggled, true) { state in
			state.isFavourite = true
			state.didToggle = true
		}
		await store.send(.toggleFavourite) { state in
			state.didToggle = false
		}
		
		// Then
		await store.receive(\.favouriteToggled, true) { state in
			state.didToggle = true
		}
	}
	
	@Test func quoteFeature_whenTogglingFails_alertShouldBeShownAndNothingElseShouldChange() async {
		// Given
		let store = TestStore(
			initialState: QuoteFeature.State(loadState: .loaded(quote))
		) {
			QuoteFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.toggleFavourite = { _ in
				throw TestError()
			}
		}
		
		// When
		await store.send(.toggleFavourite)
		
		// Then
		await store.receive(\.toggleFavouriteFailed) { state in
			state.alert = .error(TestError())
		}
	}
	
	@Test func quoteFeature_whenTogglingWhileNoQuoteIsLoaded_nothingShouldHappen() async {
		// Given
		let store = TestStore(initialState: QuoteFeature.State()) {
			QuoteFeature()
		}
		
		// When / Then
		await store.send(.toggleFavourite)
	}
	
	// MARK: - Favourites navigation tests
	@Test func quoteFeature_whenFavouritesButtonIsTapped_favouritesShouldBePresented() async {
		// Given
		let store = TestStore(initialState: QuoteFeature.State()) {
			QuoteFeature()
		}
		
		// When
		await store.send(.favouritesButtonTapped) { state in
			// Then
			state.favourites = FavouritesFeature.State()
		}
	}
	
	@Test func quoteFeature_whenFavouritesIsDismissed_isFavouriteShouldBeCheckedAgain() async {
		// Given
		// The quote was removed from the favourites list while it was presented
		let store = TestStore(
			initialState: QuoteFeature.State(
				loadState: .loaded(quote),
				isFavourite: true,
				favourites: FavouritesFeature.State()
			)
		) {
			QuoteFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.isFavourite = { _ in
				false
			}
		}
		
		// When
		await store.send(.favourites(.dismiss)) { state in
			state.favourites = nil
		}
		
		// Then
		await store.receive(\.isFavouriteResponded, false) { state in
			state.isFavourite = false
		}
	}
	
	@Test func quoteFeature_whenFavouritesIsDismissedWhileNoQuoteIsLoaded_nothingShouldBeChecked() async {
		// Given
		let store = TestStore(
			initialState: QuoteFeature.State(
				favourites: FavouritesFeature.State()
			)
		) {
			QuoteFeature()
		}
		
		// When / Then
		await store.send(.favourites(.dismiss)) { state in
			state.favourites = nil
		}
	}
	
	@Test func quoteFeature_whenFavouritesSendsAChildAction_childShouldHandleItAndParentShouldNotChange() async {
		// Given
		let otherQuote = Quote(quote: "Other quote", author: "Other author")
		let store = TestStore(
			initialState: QuoteFeature.State(
				loadState: .loaded(quote),
				isFavourite: true,
				favourites: FavouritesFeature.State(
					favourites: [quote, otherQuote]
				)
			)
		) {
			QuoteFeature()
		}
		
		// When
		await store.send(.favourites(.presented(.deleted([quote])))) { state in
			state.favourites?.favourites = [otherQuote]
		}
		
		// Then
		// isFavourite is untouched, and no effect is run
	}
	
	// MARK: - Alert tests
	@Test func quoteFeature_whenAlertIsDismissed_alertShouldBeNil() async {
		// Given
		let store = TestStore(
			initialState: QuoteFeature.State(alert: .error(TestError()))
		) {
			QuoteFeature()
		}
		
		// When
		await store.send(.alert(.dismiss)) { state in
			// Then
			state.alert = nil
		}
	}
}
