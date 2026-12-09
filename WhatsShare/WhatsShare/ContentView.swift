//
//  ContentView.swift
//  WhatsShare
//
//  Created by Pedro Brito on 09/12/26.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Share a photo to WhatsApp")
                .font(.headline)
            Text("Open the intended chat in WhatsApp. Then select one photo in Photos and choose Share → WhatsApp.")
            Text("WhatsShare is an unofficial utility by BRITX Studio.")
                .foregroundStyle(.secondary)
            Text("Review the attachment and choose when to send it in WhatsApp.")
                .foregroundStyle(.secondary)
        }
        .frame(width: 300, alignment: .leading)
        .padding(24)
    }
}

#Preview {
    ContentView()
}
