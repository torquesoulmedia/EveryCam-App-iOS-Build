//
//  Every_Cam_App_iOS_BuildApp.swift
//  Every Cam App iOS Build
//
//  Created by Steffen Adamczyk on 18.07.26.
//

import SwiftUI

@main
struct Every_Cam_App_iOS_BuildApp: App {
    // supportedInterfaceOrientationsFor läuft bei reinen SwiftUI-Apps über den
    // AppDelegate (siehe RecordingOrientationLock).
    @UIApplicationDelegateAdaptor(AppDelegate.self) private var appDelegate

    var body: some Scene {
        WindowGroup {
            RootView()
        }
    }
}
