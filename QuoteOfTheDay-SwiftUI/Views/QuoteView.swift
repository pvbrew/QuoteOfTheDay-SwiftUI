//
//  QuoteView.swift
//  QuoteOfTheDay-SwiftUI
//
//  Created by Panagiotis Vakalis on 26/9/26.
//

import SwiftUI
import ComposableArchitecture

struct QuoteView: View {
	let store: StoreOf<QuoteFeature>
	let quote: Quote
	@State private var isPopping = false
	
    var body: some View {
		VStack(spacing: 8.0) {
			Spacer()
			HStack(spacing: 24.0) {
				VStack {
					Text(quote.quote)
						.font(.title)
					Text(quote.author)
						.font(.caption)
						.accessibilityLabel("by \(quote.author)")
				}
				.accessibilityElement(children: .combine)
				Button {
					store.send(.toggleFavourite)
				} label: {
					Image(systemName: store.isFavourite ? "heart.fill" : "heart")
						.foregroundStyle(store.isFavourite ? .red : .gray)
						.animation(.easeInOut, value: store.isFavourite)
						.scaleEffect(isPopping ? 1.3 : 1.0)
				}
				.accessibilityLabel(
					store.isFavourite ? "Remove from favourites" : "Add to favourites"
				)
			}
			Spacer()
			Button("New Quote") {
				store.send(.fetchQuote)
			}
		}
		.onChange(of: store.didToggle) { _, didToggle in
			guard didToggle else { return }
			withAnimation(.spring(response: 0.2, dampingFraction: 0.4)) {
				isPopping = true
			} completion: {
				withAnimation(.spring(response: 0.2, dampingFraction: 0.4)) {
					isPopping = false
				}
			}
		}
    }
}

#Preview("Favourite quote") {
	let quote = Quote(quote: "Quote", author: "Author")
	return QuoteView(
		store: Store(
			initialState: QuoteFeature.State(
				loadState: .loaded(quote),
				isFavourite: true
			),
			reducer: {
				QuoteFeature()
			},
			withDependencies: { dependencies in
				dependencies.favouritesClient = .previewValue
			}
		),
		quote: quote
	)
}

#Preview("Non favourite quote") {
	let quote = Quote(quote: "Quote", author: "Author")
	return QuoteView(
		store: Store(
			initialState: QuoteFeature.State(
				loadState: .loaded(quote),
				isFavourite: false
			),
			reducer: {
				QuoteFeature()
			},
			withDependencies: { dependencies in
				dependencies.favouritesClient = .previewValue
			}
		),
		quote: quote
	)
}
