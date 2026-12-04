//
//  AlertState+Error.swift
//  QuoteOfTheDay-SwiftUI
//
//  Created by Panagiotis Vakalis on 4/12/26.
//

import Foundation
import ComposableArchitecture

extension AlertState {
	static func error(_ error: Error) -> AlertState {
		AlertState {
			TextState("Error")
		} actions: {
			ButtonState(role: .cancel) {
				TextState("OK")
			}
		} message: {
			TextState(error.localizedDescription)
		}
	}
}
