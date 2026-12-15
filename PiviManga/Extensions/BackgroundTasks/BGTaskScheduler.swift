//
//  BGTaskScheduler.swift
//  PiviManga
//
//  Created by skitty on 8/16/26.
//

import BackgroundTasks

extension BGTaskScheduler {
    func submit(request: BGTaskRequest) async throws {
#if PIVI_SDK27
       if #available(iOS 27.0, *) {
           try await submitTaskRequest(request)
       } else {
            try submit(request)
       }
#else
        // PiviManga: built with the iOS 26 SDK (Xcode 26.6)
        try submit(request)
#endif
    }
}
