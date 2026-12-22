import WidgetKit
import SwiftUI
import ActivityKit

let mLight = Color(red: 0.29, green: 0.62, blue: 0.84)
let mBlue = Color(red: 0.21, green: 0.19, blue: 0.54)
let mRed = Color(red: 0.84, green: 0.23, blue: 0.22)

struct TempMonLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: OBDAttributes.self) { context in
            LockScreenView(state: context.state)
                .activityBackgroundTint(.black)
        } dynamicIsland: { context in
            DynamicIsland {
                DynamicIslandExpandedRegion(.center) {
                    HStack(spacing: 20) {
                        Text(coolantText(context.state)).foregroundColor(mLight)
                        Text(voltageText(context.state)).foregroundColor(.green)
                    }
                }
            } compactLeading: {
                Text(coolantText(context.state)).foregroundColor(mLight)
            } compactTrailing: {
                Text(voltageText(context.state)).foregroundColor(.green)
            } minimal: {
                Circle().fill(context.state.connected ? Color.green : Color.red).frame(width: 10, height: 10)
            }
        }
        .supplementalActivityFamilies([.small])   // aspect dedicat pentru CarPlay
    }
}

func coolantText(_ s: OBDAttributes.ContentState) -> String {
    s.coolant.map { "\($0)°" } ?? "--°"
}

func voltageText(_ s: OBDAttributes.ContentState) -> String {
    s.voltage.map { String(format: "%.1fV", $0) } ?? "--"
}

struct LockScreenView: View {
    @Environment(\.activityFamily) var family
    let state: OBDAttributes.ContentState

    var body: some View {
        HStack(spacing: family == .small ? 12 : 24) {
            HStack(spacing: 6) {
                Image(systemName: "thermometer.medium").foregroundColor(mLight)
                Text(coolantText(state)).foregroundColor(.white)
            }
            HStack(spacing: 6) {
                Image(systemName: "bolt.car.fill").foregroundColor(.green)
                Text(voltageText(state)).foregroundColor(.white)
            }
        }
        .font(family == .small ? .headline.bold() : .title2.bold())
        .lineLimit(1)
        .minimumScaleFactor(0.7)
        .padding(14)
    }
}

@main
struct TempMonBundle: WidgetBundle {
    var body: some Widget { TempMonLiveActivity() }
}
