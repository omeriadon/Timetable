//
//   Device.swift
//   Shared
//
//   Created by Adon Omeri on 15/6/2026.
//

#if canImport(UIKit)
	import UIKit
#endif

enum Device {
	static var isIOS: Bool {
		#if os(iOS)
			true
		#else
			false
		#endif
	}

	static var isMacOS: Bool {
		#if os(macOS)
			true
		#else
			false
		#endif
	}

	static var isWatchOS: Bool {
		#if os(watchOS)
			true
		#else
			false
		#endif
	}

	static var isTVOS: Bool {
		#if os(tvOS)
			true
		#else
			false
		#endif
	}

	static var isNotWatchOS: Bool {
		!isWatchOS
	}

	static var isIPad: Bool {
		#if os(iOS)
			UIDevice.current.userInterfaceIdiom == .pad
		#else
			false
		#endif
	}

	static var isIPhone: Bool {
		#if os(iOS)
			UIDevice.current.userInterfaceIdiom == .phone
		#else
			false
		#endif
	}
}
