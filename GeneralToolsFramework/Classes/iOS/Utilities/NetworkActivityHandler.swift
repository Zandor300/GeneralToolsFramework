//
//  NetworkActivityHandler.swift
//  GeneralToolsFramework
//
//  Created by Zandor Smith on 10/12/2018.
//

#if os(iOS)
import UIKit

public class NetworkActivityHandler {

    /// Guards `count`. Requests push from the thread that starts them and pop from URLSession's delegate queue, so
    /// `count` is changed from several threads at once.
    private static let lock = NSLock()
    /// The number of running network activities. Only read it under `lock`, or when nothing pushes or pops.
    private(set) static var count: Int = 0

    public static func pushNetworkActivity() {
        updateActivityIndicator(changingCountBy: 1)
    }

    public static func popNetworkActivity() {
        updateActivityIndicator(changingCountBy: -1)
    }

    /// `UIApplication.shared` is unavailable in app extensions, so it's looked up at runtime instead.
    /// Returns `nil` when running in an app extension, since there is no shared application there.
    private static var sharedApplication: UIApplication? {
        guard Bundle.main.bundleURL.pathExtension != "appex" else { return nil }
        return UIApplication.perform(NSSelectorFromString("sharedApplication"))?.takeUnretainedValue() as? UIApplication
    }

    private static func updateActivityIndicator(changingCountBy change: Int) {
        lock.lock()
        count += change
        let newCount = count
        lock.unlock()

        if newCount < 0 {
            assertionFailure("Count is below 0. You used one too many popNetworkActivity()")
        }

        #if !targetEnvironment(macCatalyst)
        DispatchQueue.main.async {
            // Read the count again, since updates scheduled earlier can run after later ones changed it.
            lock.lock()
            let isActive = count > 0
            lock.unlock()
            sharedApplication?.isNetworkActivityIndicatorVisible = isActive
        }
        #endif
    }

}
#endif
