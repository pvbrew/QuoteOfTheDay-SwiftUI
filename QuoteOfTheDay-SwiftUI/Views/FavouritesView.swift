//
//  FavouritesView.swift
//  QuoteOfTheDay-SwiftUI
//
//  Created by Panagiotis Vakalis on 2/10/26.
//

import SwiftUI
import ComposableArchitecture

struct FavouritesView: View {
	@Bindable var store: StoreOf<FavouritesFeature>
	
    var body: some View {
		Group {
			if !store.favourites.isEmpty {
				List {
					ForEach(store.favourites, id: \.self) { favouriteQuote in
						FavouriteView(quote: favouriteQuote)
							.listRowBackground(Color.clear)
					}
					.onDelete(perform: { indexSet in
						store.send(.delete(indexSet))
					})
				}
				.scrollContentBackground(.hidden)
			} else {
				ContentUnavailableView(
					"No favourites",
					systemImage: "heart.slash"
				)
			}
		}
		.alert($store.scope(\.$alert, action: \.alert))
		.task {
			await store.send(.loadFavourites).finish()
		}
    }
}

#Preview("With favourites") {
	FavouritesView(
		store: Store(initialState: FavouritesFeature.State(), reducer: {
			FavouritesFeature()
		}, withDependencies: { dependencies in
			dependencies.favouritesClient.all = {
				[
					Quote(quote: "Quote 1", author: "Author 1"),
					Quote(quote: "Quote 2", author: "Author 2")
				]
			}
		})
	)
}

#Preview("No favourites") {
	FavouritesView(
		store: Store(initialState: FavouritesFeature.State(), reducer: {
			FavouritesFeature()
		}, withDependencies: { dependencies in
			dependencies.favouritesClient.all = { [] }
		})
	)
}
