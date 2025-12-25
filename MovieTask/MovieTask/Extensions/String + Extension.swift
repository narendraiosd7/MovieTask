//
//  String + Extension.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import Foundation

extension String {
    func isValidSearchQuery() -> Bool {
        let trimmed = trimmingCharacters(in: .whitespaces)
        return trimmed.count >= Constants.Validation.minSearchLength &&
        trimmed.count <= Constants.Validation.maxSearchLength
    }
}
