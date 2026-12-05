//
//  MainView.swift
//  QuoteOfTheDay-SwiftUI
//
//  Created by Panagiotis Vakalis on 25/9/26.
//

import SwiftUI
import ComposableArchitecture

struct MainView: View {
	enum FetchingQuoteState {
		case loading
		case finished
	}
	
	@Bindable var store: StoreOf<QuoteFeature>
	private var fetchingQuoteState: FetchingQuoteState {
		switch store.loadState {
			case .loading: return .loading
			case .loaded, .failed: return .finished
		}
	}

    var body: some View {
		NavigationStack(root: {
			VStack(content: {
				switch store.loadState {
				case .loading:
					LoadingView()
				case .loaded(let quote):
					QuoteView(store: store, quote: quote)
				case .failed(let error):
					ErrorView(error: error) {
						store.send(.fetchQuote)
					}
				}
			})
			.animation(.easeInOut, value: fetchingQuoteState)
			.toolbar(content: {
				Button {
					store.send(.favouritesButtonTapped)
				} label: {
					Text("Favourites")
				}
			})
			.navigationDestination(item: $store.scope(\.favourites, action: \.favourites)) { favouritesStore in
				FavouritesView(store: favouritesStore)
			}
		})
		.padding()
		.alert($store.scope(\.alert, action: \.alert))
		.task {
			await store.send(.fetchQuote).finish()
		}
    }
}

#Preview {
	MainView(store: Store(initialState: QuoteFeature.State(), reducer: {
		QuoteFeature()
	}, withDependencies: { dependencies in
		dependencies.quoteClient = .previewValue
		dependencies.favouritesClient = .previewValue
	}))
}
