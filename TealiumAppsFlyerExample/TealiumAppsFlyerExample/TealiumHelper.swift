//
//  TealiumHelper.swift
//  TealiumAppsFlyerExample
//
//  Created by Christina S on 6/18/19.
//  Copyright © 2019 Tealium. All rights reserved.
//

import UIKit
import TealiumCore
import TealiumLifecycle
import TealiumRemoteCommands
import TealiumTagManagement
import TealiumAppsFlyer

enum TealiumConfiguration {
    static let account = "tealiummobile"
    static let profile = "appsflyer-tag"
    static let environment = "dev"
}

class TealiumHelper {

    static let shared = TealiumHelper()

    let config = TealiumConfig(account: TealiumConfiguration.account,
                               profile: TealiumConfiguration.profile,
                               environment: TealiumConfiguration.environment)

    var tealium: Tealium?

    // JSON Remote Command. `.automatic`: the `initialize` command registers the session-ready
    // listener and calls `start()` in it, so this app registers no listener of its own.
    let appsFlyerRemoteCommand = AppsFlyerRemoteCommand(sessionMode: .automatic,
                                                        type: .local(file: "appsflyer"),
                                                        logLevel: .debug)

    private init() {
        config.shouldUseRemotePublishSettings = false
        config.batchingEnabled = false
        config.remoteAPIEnabled = true
        config.logLevel = .info
        // Deep link tracking is automatic, but the `deep_link` event that drives the
        // `handleopen` command is opt-in. Without this the AppsFlyer SDK never sees the link.
        config.sendDeepLinkEvent = true
        config.collectors = [Collectors.Lifecycle]
        config.dispatchers = [Dispatchers.TagManagement, Dispatchers.RemoteCommands]

        config.addRemoteCommand(appsFlyerRemoteCommand)

        tealium = Tealium(config: config)
    }

    public func start() {
        _ = TealiumHelper.shared
    }

    class func trackView(title: String, data: [String: Any]?) {
        let tealiumView = TealiumView(title, dataLayer: data)
        TealiumHelper.shared.tealium?.track(tealiumView)
    }

    class func trackScreen(_ view: UIViewController, name: String) {
        TealiumHelper.trackView(title: "screen_view", data: ["screen_name": name, "screen_class": "\(view.classForCoder)"])
    }

    class func trackEvent(title: String, data: [String: Any]?) {
        let tealiumEvent = TealiumEvent(title, dataLayer: data)
        TealiumHelper.shared.tealium?.track(tealiumEvent)
    }

}
