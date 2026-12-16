//
//  TransportationTypeLabelView.swift
//  mvg-mac
//
//  Created by Josef Schmid on 04.12.26.
//

import SwiftUI
import MVGKit

struct UBahnLogoView: View {
    var body: some View {
        Text("U")
            .font(.system(size: 16))
            .bold()
            .foregroundStyle(.white)
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.center)
            .frame(width: 20, height: 20)
            .background(RoundedRectangle(cornerSize: CGSize(width: 3, height: 3)).fill(.blue))
            .drawingGroup()
    }
}

struct SBahnLogoView: View {
    var body: some View {
        Text("S")
            .font(.system(size: 16))
            .bold()
            .foregroundStyle(.white)
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.center)
            .frame(width: 20, height: 20)
            .background(RoundedRectangle(cornerSize: CGSize(width: 12, height: 12)).fill(.green))
    }
}

struct TramLogoView: View {
    var body: some View {
        Text("Tram")
            .font(.system(size: 6))
            .bold()
            .foregroundStyle(.white)
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.center)
            .frame(width: 20, height: 20)
            .background(RoundedRectangle(cornerSize: CGSize(width: 3, height: 3)).fill(.red))
    }
}

struct BusLogoView: View {
    var body: some View {
        Text("BUS")
            .foregroundStyle(.white)
            .bold()
            .font(.system(size: 6))
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.center)
            .frame(width: 20, height: 20)
            .background(RoundedRectangle(cornerSize: CGSize(width: 12, height: 12)).fill(Color(red: 0.000, green: 0.373, blue: 0.373)))
    }
}

struct BahnLogoView: View {
    var body: some View {
        Text("DB")
            .tracking(-0.3)
            .font(.system(size: 12))
            .bold()
            .foregroundStyle(.red)
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.center)
            .frame(width: 20, height: 20)
            .background(
                RoundedRectangle(cornerSize: CGSize(width: 3, height: 3))
                    .fill(Color(red: 1.0, green: 1.0, blue: 1.0))
                    .stroke(.red, lineWidth: 2)
            )
    }
}

struct TTtoLogoView: View {
    var transportType: MVGKit.TransportType
    var body: some View {
        switch transportType {
        case .ubahn:
            UBahnLogoView()
        case .tram:
            TramLogoView()
        case .sbahn:
            SBahnLogoView()
        case .bus, .regionalBus:
            BusLogoView()
        case .bahn:
            BahnLogoView()
        }
    }
}

struct StationTTLogoViewLinear: View {
    var transportTypes: [MVGKit.TransportType] = []

    var body: some View {
        HStack(spacing:2) {
            ForEach(transportTypes, id: \.rawValue) { transportT in
                TTtoLogoView(transportType: transportT)
            }
        }
    }
}

#Preview {
    VStack {
        HStack {
            UBahnLogoView()
            
            SBahnLogoView()
            
            TramLogoView()
            
            BusLogoView()
            
            BahnLogoView()
        }
        Divider()
        VStack {
            
            StationTTLogoViewLinear(transportTypes: [.bus, .tram, .ubahn, .sbahn])
            StationTTLogoViewLinear(transportTypes: [.bus, .tram, .ubahn])
            StationTTLogoViewLinear(transportTypes: [.bus, .tram, ])
            StationTTLogoViewLinear(transportTypes: [.bus, ])

        }
    }
    .padding()
}
