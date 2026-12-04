import SwiftUI
import Playgrounds
import MVGKit

struct ContentView: View {
    
    @State private var limitSelection = "10"
    @State private var departures : [MVGKit.Departure] = []
    
    private var formatter = DateFormatter()
    
    init() {
        self.formatter.dateFormat = "HH:mm"
    }
    
    var body: some View {
        VStack {
            
            VStack(alignment: .leading, spacing: 2) {
                HStack (alignment: .center, spacing: 2) {
                    Text("Josephsplatz")
                        .font(.system(size: 18))
                        .bold()
                    
                    Image(systemName: "location.fill")
                }
                
                Text("Updated now")
                    .foregroundStyle(.secondary)
            }
            .frame(maxWidth:.infinity, alignment: .leading)
            
            Divider()
            
            HStack {
                
                Button(action: {
                    print("test")
                    Task {
                        departures = try await MVGKit.getDeparturesFromStation(globalId: "de:09162:130", limit: 4)
                    }
                }) {
                    Text("Refresh")
                }
                
                Spacer()
                
                Picker("", selection: $limitSelection) {
                        Text("10").tag("10")
                        Text("20").tag("20")
                        Text("30").tag("30")
                    }
                    .pickerStyle(.segmented)
            }
            .padding(.bottom)
            
            Grid(alignment: .leading, horizontalSpacing: 6.0, verticalSpacing: 10.0) {
                ForEach(departures) { departure in
                    GridRow {
                        Text(formatter.string(from: departure.realtimeDepartureTime))
                            .bold()
                            .font(.system(size: 15))
                        TransportLabelView(label: departure.label, transportType: TransportType(rawValue: departure.transportType) ?? .bus)
                            .frame(width: 40)
                        Text(departure.destination)
                            .font(.system(size: 15))
                    }
                }
            }
            .frame(maxWidth: .infinity, alignment: .leading)
        }
        .frame(maxWidth:.infinity, alignment: .leading)
        .padding()
    }
}

#Preview {
    ContentView()
        .frame(width:300, height: 500)

}
