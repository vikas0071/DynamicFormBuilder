//
//  UnknownComponent.swift
//  DynamicFormBuilder
//
//  Created by Vikas Bishnoi on 20/05/26.
//

import SwiftUI

/// Graceful fallback for unrecognized field types. Renders nothing.
struct UnknownComponent: View {
    var body: some View {
        EmptyView()
    }
}
