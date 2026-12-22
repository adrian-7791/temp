import SwiftUI

let bmwLight = Color(red: 0.29, green: 0.62, blue: 0.84)
let bmwBlue = Color(red: 0.21, green: 0.19, blue: 0.54)
let bmwRed = Color(red: 0.84, green: 0.23, blue: 0.22)

@main
struct TempMonApp: App {
    var body: some Scene { WindowGroup { ContentView() } }
}

struct MStripe: View {
    var body: some View {
        HStack(spacing: 0) { bmwLight; bmwBlue; bmwRed }.frame(height: 6)
    }
}

struct StatusBar: View {
    @ObservedObject var obd: OBDManager

    var indicatorColor: Color {
        switch obd.conn {
        case .connected: return .green
        case .connecting: return .orange
        case .disconnected: return .red
        }
    }

    var buttonTitle: String {
        switch obd.conn {
        case .connected: return "Deconectează"
        case .connecting: return "Oprește"
        case .disconnected: return "Conectează"
        }
    }

    var body: some View {
        VStack(spacing: 0) {
            MStripe()
            HStack(spacing: 12) {
                Circle().fill(indicatorColor).frame(width: 12, height: 12)
                Text(obd.statusLine)
                    .font(.subheadline.weight(.semibold))
                    .foregroundColor(.white)
                    .lineLimit(1)
                Spacer()
                Button(buttonTitle) {
                    obd.toggleConnection()
                }
                .buttonStyle(.borderedProminent)
                .tint(obd.conn == .disconnected ? .green : bmwRed)
                .controlSize(.small)
            }
            .padding(.horizontal)
            .padding(.vertical, 10)
            .background(Color(white: 0.1))
        }
    }
}

struct IconMetricCard: View {
    let icon: String
    let valueText: String
    let unit: String
    let accent: Color

    var body: some View {
        VStack(spacing: 14) {
            Image(systemName: icon)
                .font(.system(size: 56, weight: .semibold))
                .foregroundColor(accent)
            HStack(alignment: .firstTextBaseline, spacing: 6) {
                Text(valueText)
                    .font(.system(size: 58, weight: .heavy, design: .rounded))
                    .foregroundColor(.white)
                Text(unit)
                    .font(.title2.weight(.semibold))
                    .foregroundColor(.white.opacity(0.65))
            }
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 32)
        .background(Color(white: 0.11))
        .overlay(RoundedRectangle(cornerRadius: 22).stroke(accent.opacity(0.45), lineWidth: 1.5))
        .cornerRadius(22)
    }
}

struct ContentView: View {
    @StateObject private var obd = OBDManager()

    var coolantText: String { obd.coolant.map { "\($0)" } ?? "--" }
    var voltageText: String { obd.voltage.map { String(format: "%.1f", $0) } ?? "--" }

    var body: some View {
        VStack(spacing: 0) {
            StatusBar(obd: obd)
            VStack(spacing: 20) {
                Spacer()
                IconMetricCard(
                    icon: "thermometer.medium",
                    valueText: coolantText,
                    unit: "°C",
                    accent: obd.coolant != nil ? bmwLight : .gray
                )
                IconMetricCard(
                    icon: "bolt.car.fill",
                    valueText: voltageText,
                    unit: "V",
                    accent: obd.voltage != nil ? .green : .gray
                )
                Spacer()
                Button("Live Activity") { obd.startActivity() }
                    .buttonStyle(.bordered)
                    .tint(bmwLight)
            }
            .padding(20)
            .background(Color.black)
        }
        .background(Color.black.ignoresSafeArea())
        .preferredColorScheme(.dark)
    }
}