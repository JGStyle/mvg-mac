//
//  ProgressBarView.swift
//  mvg-mac
//
//  Created by Josef Schmid on 07.12.26.
//

import SwiftUI

struct ProgressBarView: View {

    var loading: Bool

    @State private var offsetAnim: CGFloat = -1
    @State private var barOpacity: Double = 0

    var body: some View {
        GeometryReader { reader in
            Rectangle()
                .fill(.blue)
                .frame(height: 2)
                .offset(x: reader.size.width * offsetAnim)
                .opacity(barOpacity)
                .onChange(of: loading) {
                    if loading {
                        barOpacity = 1

                        withAnimation(.easeOut(duration: 5)) {
                            offsetAnim = -0.3
                        }
                    } else {
                        withAnimation(.linear(duration: 0.15)) {
                            offsetAnim = 0
                        } completion: {
                            withAnimation(.easeOut(duration: 0.15)) {
                                barOpacity = 0
                            } completion: {
                                offsetAnim = -1
                            }
                        }
                    }
                }
        }
        .frame(height: 3)
        .clipped()
    }
}


#Preview {
    HStack {
        ProgressBarView(loading: true)
    }
    .frame(width: 190, height: 40)
}
