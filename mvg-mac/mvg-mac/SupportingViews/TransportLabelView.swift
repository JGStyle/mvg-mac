//
//  TransportLabelView.swift
//  mvg-mac
//
//  Created by Josef Schmid on 03.12.26.
//

import SwiftUI
import MVGKit

struct LineLabelView: View {
    
    var lineName: String
    var textColor: Color = .white
    var color: Color
    // currently ignored
    var width: CGFloat
    var pill: Bool
    
    var body: some View {
        Text(lineName)
            .padding(.horizontal,3)
            .font(.system(size: 15))
            .bold()
            .foregroundStyle(textColor)
            .fixedSize(horizontal: false, vertical: true)
            .multilineTextAlignment(.center)
            .frame(minWidth: width)
            .frame(height: 20)
            .background(RoundedRectangle(cornerSize: CGSize(width: pill ? 12 : 6, height: pill ? 12 : 6)).fill(color))
    }

}

struct TransportLabelView: View {

    var label: String
    var transportType: MVGKit.TransportType

    static let ubahnColors: [String: (Double, Double, Double)] = [
        "U0": (0.247, 0.247, 0.247),
        "U1": (0.243, 0.447, 0.212),
        "U2": (0.761, 0.031, 0.192),
        "U3": (0.925, 0.404, 0.145),
        "U4": (0.000, 0.663, 0.518),
        "U5": (0.737, 0.479, 0.000),
        "U6": (0.000, 0.396, 0.682),
        "U7": (0.243, 0.447, 0.212),
        "U8": (0.925, 0.404, 0.145),
    ]

    static let sbahnColors: [String: (Double, Double, Double, Color)] = [
        "S1": (0.086, 0.753, 0.914, .white),
        "S2": (0.443, 0.749, 0.267, .white),
        "S3": (0.482, 0.063, 0.490, .white),
        "S4": (0.941, 0.110, 0.145, .white),
        "S5": (0.000, 0.329, 0.494, .white),
        "S6": (0.000, 0.541, 0.318, .white),
        "S7": (0.588, 0.220, 0.200, .white),
        "S8": (0.000, 0.000, 0.000, .yellow),
        "S20": (0.941, 0.345, 0.443, .white),
    ]

    static let tramColors: [String: (Double, Double, Double)] = [
        "12": (0.565, 0.247, 0.592),
        "14": (0.655, 0.663, 0.674),
        "16": (0.000, 0.424, 0.702),
        "17": (0.529, 0.353, 0.274),
        "18": (0.125, 0.694, 0.290),
        "19": (0.933, 0.110, 0.145),
        "20": (0.086, 0.753, 0.914),
        "21": (0.737, 0.479, 0.000),
        "23": (0.702, 0.824, 0.208),
        "25": (0.957, 0.561, 0.600),
        "27": (0.984, 0.651, 0.110),
        "28": (0.984, 0.655, 0.118),
        "E7": (0.000, 0.000, 0.000),
    ]

    static let busXColor = Color(red: 0.435, green: 0.812, blue: 0.561)
    static let busUnder100Color = Color(red: 1.000, green: 0.373, blue: 0.000)
    static let bus100AndAboveColor = Color(red: 0.000, green: 0.373, blue: 0.373)
    static let busNightColor = Color(red: 0.247, green: 0.247, blue: 0.247)

    var body: some View {
        switch transportType {
        case .ubahn:
            let c = Self.ubahnColors[label] ?? (0.5, 0.5, 0.5)
            LineLabelView(lineName: label, color: Color(red: c.0, green: c.1, blue: c.2), width: 35, pill: false)
        case .tram:
            let c = Self.tramColors[label] ?? (0.5, 0.5, 0.5)
            LineLabelView(lineName: label, color: Color(red: c.0, green: c.1, blue: c.2), width: 35, pill: false)
        case .sbahn:
            let c = Self.sbahnColors[label] ?? (0.5, 0.5, 0.5, .white)
            LineLabelView(lineName: label, textColor: c.3, color: Color(red: c.0, green: c.1, blue: c.2), width: 35, pill: true)
        case .bus:
            if label.hasPrefix("X") {
                LineLabelView(lineName: label, color: Self.busXColor, width: 40, pill: false)
            } else if label.hasPrefix("N") {
                LineLabelView(lineName: label, textColor: Color(red: 1.000, green: 1.000, blue: 0.000), color: Self.busNightColor, width: 40, pill: false)
            } else if let number = Int(label) {
                if number < 100 {
                    LineLabelView(lineName: label, color: Self.busUnder100Color, width: 40, pill: false)
                } else {
                    LineLabelView(lineName: label, color: Self.bus100AndAboveColor, width: 40, pill: false)
                }
            } else {
                LineLabelView(lineName: label, color: .gray, width: 40, pill: false)
            }
        default:
            LineLabelView(lineName: label, color: .gray, width: 35, pill: false)
        }
    }

}

// https://de.wikipedia.org/wiki/Liste_der_Münchner_U-Bahnhöfe
#Preview {
    HStack {
        VStack {
            TransportLabelView(label: "U1", transportType: .ubahn)
            TransportLabelView(label: "U2", transportType: .ubahn)
            TransportLabelView(label: "U3", transportType: .ubahn)
            TransportLabelView(label: "U4", transportType: .ubahn)
            TransportLabelView(label: "U5", transportType: .ubahn)
            TransportLabelView(label: "U6", transportType: .ubahn)
            TransportLabelView(label: "U7", transportType: .ubahn)
            TransportLabelView(label: "U8", transportType: .ubahn)
        }
        .frame(maxWidth: .infinity, alignment: .center)

        VStack {
            TransportLabelView(label: "S1", transportType: .sbahn)
            TransportLabelView(label: "S2", transportType: .sbahn)
            TransportLabelView(label: "S3", transportType: .sbahn)
            TransportLabelView(label: "S4", transportType: .sbahn)
            TransportLabelView(label: "S5", transportType: .sbahn)
            TransportLabelView(label: "S6", transportType: .sbahn)
            TransportLabelView(label: "S7", transportType: .sbahn)
            TransportLabelView(label: "S8", transportType: .sbahn)
            TransportLabelView(label: "S20", transportType: .sbahn)
        }
        .frame(maxWidth: .infinity, alignment: .center)
        VStack {
            TransportLabelView(label: "12", transportType: .tram)
            TransportLabelView(label: "14", transportType: .tram)
            TransportLabelView(label: "16", transportType: .tram)
            TransportLabelView(label: "17", transportType: .tram)
            TransportLabelView(label: "18", transportType: .tram)
            TransportLabelView(label: "19", transportType: .tram)
            TransportLabelView(label: "20", transportType: .tram)
            TransportLabelView(label: "21", transportType: .tram)
            TransportLabelView(label: "23", transportType: .tram)
            TransportLabelView(label: "25", transportType: .tram)
            TransportLabelView(label: "27", transportType: .tram)
            TransportLabelView(label: "28", transportType: .tram)
            TransportLabelView(label: "E7", transportType: .tram)
        }
        .frame(maxWidth: .infinity, alignment: .center)

        VStack {
            TransportLabelView(label: "X30", transportType: .bus)
            TransportLabelView(label: "X35", transportType: .bus)
            TransportLabelView(label: "X205", transportType: .bus)
            TransportLabelView(label: "50", transportType: .bus)
            TransportLabelView(label: "51", transportType: .bus)
            TransportLabelView(label: "100", transportType: .bus)
            TransportLabelView(label: "130", transportType: .bus)
            TransportLabelView(label: "N40", transportType: .bus)
            TransportLabelView(label: "N41", transportType: .bus)
        }
        .frame(maxWidth: .infinity, alignment: .center)
    }
    .frame(width: 300, height: 500)
}
