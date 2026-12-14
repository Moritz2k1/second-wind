//
//  SecondWindWidgetLiveActivity.swift
//  SecondWindWidget
//
//  Created by Moritz Gutschi on 14.12.26.
//

import ActivityKit
import WidgetKit
import SwiftUI

struct SecondWindWidgetAttributes: ActivityAttributes {
    public struct ContentState: Codable, Hashable {
        // Dynamic stateful properties about your activity go here!
        var emoji: String
    }

    // Fixed non-changing properties about your activity go here!
    var name: String
}

struct SecondWindWidgetLiveActivity: Widget {
    var body: some WidgetConfiguration {
        ActivityConfiguration(for: SecondWindWidgetAttributes.self) { context in
            // Lock screen/banner UI goes here
            VStack {
                Text("Hello \(context.state.emoji)")
            }
            .activityBackgroundTint(Color.cyan)
            .activitySystemActionForegroundColor(Color.black)

        } dynamicIsland: { context in
            DynamicIsland {
                // Expanded UI goes here.  Compose the expanded UI through
                // various regions, like leading/trailing/center/bottom
                DynamicIslandExpandedRegion(.leading) {
                    Text("Leading")
                }
                DynamicIslandExpandedRegion(.trailing) {
                    Text("Trailing")
                }
                DynamicIslandExpandedRegion(.bottom) {
                    Text("Bottom \(context.state.emoji)")
                    // more content
                }
            } compactLeading: {
                Text("L")
            } compactTrailing: {
                Text("T \(context.state.emoji)")
            } minimal: {
                Text(context.state.emoji)
            }
            .widgetURL(URL(string: "http://www.apple.com"))
            .keylineTint(Color.red)
        }
    }
}

extension SecondWindWidgetAttributes {
    fileprivate static var preview: SecondWindWidgetAttributes {
        SecondWindWidgetAttributes(name: "World")
    }
}

extension SecondWindWidgetAttributes.ContentState {
    fileprivate static var smiley: SecondWindWidgetAttributes.ContentState {
        SecondWindWidgetAttributes.ContentState(emoji: "😀")
     }
     
     fileprivate static var starEyes: SecondWindWidgetAttributes.ContentState {
         SecondWindWidgetAttributes.ContentState(emoji: "🤩")
     }
}

#Preview("Notification", as: .content, using: SecondWindWidgetAttributes.preview) {
   SecondWindWidgetLiveActivity()
} contentStates: {
    SecondWindWidgetAttributes.ContentState.smiley
    SecondWindWidgetAttributes.ContentState.starEyes
}
