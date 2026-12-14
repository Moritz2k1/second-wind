//
//  SecondWindWidgetBundle.swift
//  SecondWindWidget
//
//  Created by Moritz Gutschi on 14.12.26.
//

import WidgetKit
import SwiftUI

@main
struct SecondWindWidgetBundle: WidgetBundle {
    var body: some Widget {
        SecondWindWidget()
        SecondWindWidgetLiveActivity()
    }
}
