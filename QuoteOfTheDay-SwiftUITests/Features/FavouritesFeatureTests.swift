//
//  FavouritesFeatureTests.swift
//  QuoteOfTheDay-SwiftUITests
//
//  Created by Panagiotis Vakalis on 4/12/26.
//

import Testing
import Foundation
import ComposableArchitecture
@testable import QuoteOfTheDay_SwiftUI

@MainActor
struct FavouritesFeatureTests {
	private struct TestError: LocalizedError, Equatable {
		var errorDescription: String? {
			"Test error"
		}
	}
	
	private let quote1 = Quote(quote: "Quote1", author: "Author1")
	private let quote2 = Quote(quote: "Quote2", author: "Author2")
	private let quote3 = Quote(quote: "Quote3", author: "Author3")
	
	// MARK: - Load tests
    @Test func favouritesFeature_whenLoadingFavouritesSucceeds_favouritesShouldBeLoaded() async {
        // Given
		let quotes = [quote1, quote2, quote3]
		let store = TestStore(initialState: FavouritesFeature.State()) {
			FavouritesFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.all = {
				quotes
			}
		}
		
		// When
		await store.send(.loadFavourites)
		
		// Then
		await store.receive(\.favouritesLoaded, quotes) { state in
			state.favourites = quotes
		}
    }
	
	@Test func favouritesFeature_whenLoadingFavouritesSucceedsWithNoFavourites_favouritesShouldBeEmpty() async {
		// Given
		let store = TestStore(initialState: FavouritesFeature.State()) {
			FavouritesFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.all = {
				[]
			}
		}
		
		// When
		await store.send(.loadFavourites)
		
		// Then
		await store.receive(\.favouritesLoaded, [])
	}
	
	@Test func favouritesFeature_whenLoadingFavouritesWithExistingFavourites_favouritesShouldBeOverriden() async {
		// Given
		let store = TestStore(
			initialState: FavouritesFeature.State(favourites: [quote1])
		) {
			FavouritesFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.all = {
				[quote2, quote3]
			}
		}
		
		// When
		await store.send(.loadFavourites) { state in
			state.favourites = []
		}
		
		// Then
		await store.receive(\.favouritesLoaded, [quote2, quote3]) { state in
			state.favourites = [quote2, quote3]
		}
	}
	
	@Test func favouritesFeature_whenLoadingFavouritesFails_favouritesShouldBeEmptyAndAlertShouldBeShown() async {
		// Given
		let store = TestStore(initialState: FavouritesFeature.State()) {
			FavouritesFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.all = {
				throw TestError()
			}
		}
		
		// When
		await store.send(.loadFavourites)
		
		// Then
		await store.receive(\.favouritesLoadFailed) { state in
			state.favourites = []
			state.alert = .error(TestError())
		}
	}
	
	// MARK: - Delete tests
	@Test func favouritesFeature_whenDeletingOneFavouriteSucceeds_thisFavouriteShouldBeRemoved() async {
		// Given
		let store = TestStore(
			initialState: FavouritesFeature.State(favourites: [quote1, quote2])
		) {
			FavouritesFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.remove = { _ in }
		}
		
		// When
		await store.send(.delete(IndexSet(integer: 0)))
		
		// Then
		await store.receive(\.deleted, [quote1]) { state in
			state.favourites = [quote2]
		}
	}
	
	@Test func favouritesFeature_whenDeletingMultipleFavouritesSucceeds_onlyThoseFavouritesShouldBeRemoved() async {
		// Given
		let store = TestStore(
			initialState: FavouritesFeature.State(
				favourites: [quote1, quote2, quote3]
			)
		) {
			FavouritesFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.remove = { _ in }
		}
		
		// When
		await store.send(.delete(IndexSet([0, 2])))
		
		// Then
		await store.receive(\.deleted, [quote1, quote3]) { state in
			state.favourites = [quote2]
		}
	}
	
	@Test func favouritesFeature_whenDeletingTheOnlyFavouriteSucceeds_favouritesShouldBeEmpty() async {
		// Given
		let store = TestStore(
			initialState: FavouritesFeature.State(favourites: [quote1])
		) {
			FavouritesFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.remove = { _ in }
		}
		
		// When
		await store.send(.delete(IndexSet(integer: 0)))
		
		// Then
		await store.receive(\.deleted, [quote1]) { state in
			state.favourites = []
		}
	}
	
	@Test func favouritesFeature_whenDeletingFails_alertShouldBeShownAndFavouritesShouldBeReloaded() async {
		// Given
		let store = TestStore(
			initialState: FavouritesFeature.State(favourites: [quote1, quote2])
		) {
			FavouritesFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.all = {
				[quote1, quote2]
			}
			dependencies.favouritesClient.remove = { _ in
				throw TestError()
			}
		}

		// When
		await store.send(.delete(IndexSet(integer: 0)))
		
		// Then
		await store.receive(\.deletionFailed) { state in
			state.alert = .error(TestError())
		}
		await store.receive(\.loadFavourites) { state in
			state.favourites = []
		}
		await store.receive(\.favouritesLoaded, [quote1, quote2]) { state in
			state.favourites = [quote1, quote2]
		}
	}
	
	@Test func favouritesFeature_whenDeletingMultipleFavouritesAndTheFirstFails_noOtherFavouriteShouldBeRemoved() async {
		// Given
		let store = TestStore(
			initialState: FavouritesFeature.State(favourites: [quote1, quote2])
		) {
			FavouritesFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.all = {
				[quote1, quote2]
			}
			dependencies.favouritesClient.remove = { _ in
				throw TestError()
			}
		}

		// When
		await store.send(.delete(IndexSet([0, 1])))
		
		// Then
		await store.receive(\.deletionFailed) { state in
			state.alert = .error(TestError())
		}
		await store.receive(\.loadFavourites) { state in
			state.favourites = []
		}
		await store.receive(\.favouritesLoaded, [quote1, quote2]) { state in
			state.favourites = [quote1, quote2]
		}
	}
	
	@Test func favouritesFeature_whenDeletingMultipleFavouritesAndTheSecondFails_favouritesShouldReloadTheExpectedState() async {
		// Given
		let store = TestStore(
			initialState: FavouritesFeature.State(
				favourites: [quote1, quote2, quote3]
			)
		) {
			FavouritesFeature()
		} withDependencies: { dependencies in
			dependencies.favouritesClient.all = {
				[quote2, quote3]
			}
			dependencies.favouritesClient.remove = { quote in
				if quote == quote2 {
					throw TestError()
				}
			}
		}
		
		// When
		await store.send(.delete(IndexSet([0, 1])))
		
		// Then
		await store.receive(\.deletionFailed) { state in
			state.alert = .error(TestError())
		}
		await store.receive(\.loadFavourites) { state in
			state.favourites = []
		}
		await store.receive(\.favouritesLoaded, [quote2, quote3]) { state in
			state.favourites = [quote2, quote3]
		}
	}
	
	// MARK: - Alert tests
	@Test func favouritesFeature_whenAlertIsDismissed_alertShouldBeNil() async {
		// Given
		let store = TestStore(
			initialState: FavouritesFeature.State(alert: .error(TestError()))
		) {
			FavouritesFeature()
		}
		
		// When
		await store.send(\.alert.dismiss) { state in
			// Then
			state.alert = nil
		}
	}
}
