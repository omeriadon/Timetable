import SwiftUI

struct AppPaperBackground: View {
	var body: some View {
		Color.black
			.ignoresSafeArea()
	}
}

extension View {
	func appPaperBackground() -> some View {
		scrollContentBackground(.hidden)
			.background {
				AppPaperBackground()
			}
	}

	func appPaperPresentation() -> some View {
		presentationBackground {
			AppPaperBackground()
		}
		.appPaperBackground()
	}
}
