//
//  PlayerContainerView.swift
//  Zenlife
//
//  Created by Kaushal on 13/09/25.
//

import SwiftUI

struct PlayerContainerView: View {
    @State private var isExpanded: Bool = false
    let track: AudioTrack
    var queue: [AudioTrack] = []

    var body: some View {
        ZStack {
            // Full screen Now Playing
            if isExpanded {
                NowPlayingView(track: track, queue: queue)
                    .transition(.move(edge: .bottom))
                    .zIndex(1)
                    .overlay(
                        Button(action: {
                            withAnimation(.spring()) {
                                isExpanded = false
                            }
                        }) {
                            Image(systemName: "chevron.down")
                                .padding()
                                .background(Color.white.opacity(0.7))
                                .clipShape(Circle())
                        }
                        .padding(.top, 50)
                        .padding(.leading, 20),
                        alignment: .topLeading
                    )
            }

            // Mini Player anchored at bottom
            VStack {
                Spacer()
                MiniPlayerView(isExpanded: $isExpanded)
            }
            .zIndex(0)
        }
    }
}
