//
//  QuoteFeature.swift
//  QuoteOfTheDay-SwiftUI
//
//  Created by Panagiotis Vakalis on 4/12/26.
//

import Foundation
import ComposableArchitecture

@Reducer
struct QuoteFeature {
	@ObservableState
	struct State {
		var loadState: LoadState = .loading
		var isFavourite = false
		var didToggle = false
		@Presents var favourites: FavouritesFeature.State?
		@Presents var alert: AlertState<Action.Alert>?
	}
	
	enum Action {
		case fetchQuote
		case quoteFetched(Quote)
		case quoteFetchFailed(Error)
		case isFavouriteResponded(Bool)
		case isFavouriteFailed(Error)
		case toggleFavourite
		case favouriteToggled(Bool)
		case toggleFavouriteFailed(Error)
		case favouritesButtonTapped
		case favourites(PresentationAction<FavouritesFeature.Action>)
		case alert(PresentationAction<Alert>)
		
		enum Alert {}
	}
	
	private enum CancelID {
		case fetch
		case favourite
	}
	
	@Dependency(\.quoteClient) var quoteClient
	@Dependency(\.favouritesClient) var favouritesClient
	
	var body: some ReducerOf<Self> {
		Reduce { state, action in
			switch action {
			case .fetchQuote:
				state.loadState = .loading
				return .merge(
					.cancel(id: CancelID.favourite),
					.run { send in
						do {
							let quote = try await quoteClient.randomQuote()
							await send(.quoteFetched(quote))
						} catch {
							await send(.quoteFetchFailed(error))
						}
					}
					.cancellable(id: CancelID.fetch, cancelInFlight: true)
				)
			case .quoteFetched(let quote):
				state.loadState = .loaded(quote)
				state.isFavourite = false
				return checkIsFavourite(quote)
			case .quoteFetchFailed(let error):
				state.loadState = .failed(error.localizedDescription)
				return .none
			case .isFavouriteResponded(let isFavourite):
				state.isFavourite = isFavourite
				return .none
			case .isFavouriteFailed(let error):
				state.alert = .error(error)
				return .none
			case .toggleFavourite:
				state.didToggle = false
				guard case .loaded(let quote) = state.loadState else {
					return .none
				}
				return .run { send in
					do {
						let isFavourite = try await favouritesClient.toggleFavourite(quote: quote)
						await send(.favouriteToggled(isFavourite))
					} catch {
						await send(.toggleFavouriteFailed(error))
					}
				}
				.cancellable(id: CancelID.favourite)
			case .favouriteToggled(let isFavourite):
				state.isFavourite = isFavourite
				state.didToggle = true
				return .none
			case .toggleFavouriteFailed(let error):
				state.alert = .error(error)
				return .none
			case .favouritesButtonTapped:
				state.favourites = FavouritesFeature.State()
				return .none
			case .favourites(.dismiss):
				guard case .loaded(let quote) = state.loadState else {
					return .none
				}
				return checkIsFavourite(quote)
			case .favourites:
				return .none
			case .alert:
				return .none
			}
		}
		.ifLet(\.$favourites, action: \.favourites) {
			FavouritesFeature()
		}
		.ifLet(\.$alert, action: \.alert)
	}
	
	private func checkIsFavourite(_ quote: Quote) -> Effect<Action> {
		.run { send in
			do {
				let isFavourite = try await favouritesClient.isFavourite(quote: quote)
				await send(.isFavouriteResponded(isFavourite))
			} catch {
				await send(.isFavouriteFailed(error))
			}
		}
		.cancellable(id: CancelID.favourite, cancelInFlight: true)
	}
}

extension QuoteFeature {
	enum LoadState {
		case loading
		case loaded(Quote)
		case failed(String)
	}
}
