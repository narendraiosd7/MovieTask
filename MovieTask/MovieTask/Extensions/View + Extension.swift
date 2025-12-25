//
//  ccc.swift
//  MovieTask
//
//  Created by NCS on 25/12/25.
//

import SwiftUI

extension View {
    func borderBottom() -> some View {
        self.overlay(
            VStack {
                Spacer()
                Divider()
            }
        )
    }
}
