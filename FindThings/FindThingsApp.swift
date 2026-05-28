//
//  FindThingsApp.swift
//  FindThings
//
//  Created by Jai Sung NOH on 6/3/25.
//

import SwiftUI
import AVFoundation

@main

struct FindThingsApp: App {
    
  init () {
     

      do {
          let audioSession = AVAudioSession.sharedInstance()
          try audioSession.setCategory(.playback, mode: .default, options: [.mixWithOthers])
          try audioSession.setActive(true)
      } catch {
          print("Failed to set audio session category.")
      }

    }
    
    
    var body: some Scene {
        WindowGroup {
            
            ContentView()
        }
    }
}
