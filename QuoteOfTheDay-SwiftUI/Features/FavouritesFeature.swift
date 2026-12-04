//
//  FavouritesFeature.swift
//  QuoteOfTheDay-SwiftUI
//
//  Created by Panagiotis Vakalis on 4/12/26.
//

import Foundation
import ComposableArchitecture

@Reducer
struct FavouritesFeature {
	@ObservableState
	struct State {
		var favourites: [Quote] = []
		@Presents var alert: AlertState<Action.Alert>?
	}
	
	enum Action {
		case loadFavourites
		case favouritesLoaded([Quote])
		case favouritesLoadFailed(Error)
		case delete(IndexSet)
		case deleted([Quote])
		case deletionFailed(Error)
		case alert(PresentationAction<Alert>)
		
		enum Alert {}
	}
	
	@Dependency(\.favouritesClient) var favouritesClient
	
	var body: some ReducerOf<Self> {
		Reduce { state, action in
			switch action {
			case .loadFavourites:
				state.favourites = []
				return .run { send in
					do {
						let quotes = try await favouritesClient.all()
						await send(.favouritesLoaded(quotes))
					} catch {
						await send(.favouritesLoadFailed(error))
					}
				}
			case .favouritesLoaded(let favourites):
				state.favourites = favourites
				return .none
			case .favouritesLoadFailed(let error):
				state.favourites = []
				state.alert = .error(error)
				return .none
			case .delete(let indexSet):
				let quotesToDelete = indexSet.map { index in	// TODO: Check whether I can use id instead of using indexSet and loop
					state.favourites[index]
				}
				return .run { send in
					var quotesDeleted: [Quote] = []
					do {
						for quote in quotesToDelete {
							try await favouritesClient.remove(quote: quote)
							quotesDeleted.append(quote)
						}
						await send(.deleted(quotesDeleted))
					} catch {
						await send(.deletionFailed(error))
					}
				}
			case .deleted(let quotes):
				state.favourites.removeAll { favourite in
					quotes.contains(favourite)
				}
				return .none
			case .deletionFailed(let error):
				state.alert = .error(error)
				return .send(.loadFavourites)
			case .alert:
				return .none
			}
		}
		.ifLet(\.$alert, action: \.alert)
	}
}
