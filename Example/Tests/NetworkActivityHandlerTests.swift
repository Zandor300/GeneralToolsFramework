//
//  NetworkActivityHandlerTests.swift
//  GeneralToolsFramework_Tests
//
//  Created by Zandor Smith on 27/11/2026.
//  Copyright © 2026 CocoaPods. All rights reserved.
//

import XCTest
@testable import GeneralToolsFramework

class NetworkActivityHandlerTests: XCTestCase {

    /// Requests push from the thread that starts them and pop from URLSession's delegate queue. Without a lock, updates
    /// to the count got lost, so it drifted and could go below 0, which crashes Debug builds.
    func testConcurrentPushAndPopKeepCount() {
        let initialCount = NetworkActivityHandler.count

        DispatchQueue.concurrentPerform(iterations: 100_000) { _ in
            NetworkActivityHandler.pushNetworkActivity()
            NetworkActivityHandler.popNetworkActivity()
        }

        XCTAssertEqual(NetworkActivityHandler.count, initialCount)

        // Let the indicator updates that were queued on the main queue run within this test.
        let indicatorUpdated = expectation(description: "Indicator updates on the main queue have run")
        DispatchQueue.main.async {
            indicatorUpdated.fulfill()
        }
        wait(for: [indicatorUpdated], timeout: 30)
    }

}
