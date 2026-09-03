import SwiftUI

struct CampusMapMarkerView: View {
	let friend: CampusMapFriend
	let selectFriend: (FriendSummary) -> Void

	var body: some View {
		Button {
			selectFriend(friend.friend)
		} label: {
			VStack(spacing: 2) {
				Image(systemName: "person.crop.circle.fill")
					.font(.title2)
					.symbolRenderingMode(.palette)
					.foregroundStyle(.white, .brown)
				Text(friend.displayName)
					.font(.caption2.weight(.semibold))
					.lineLimit(1)
			}
			.padding(4)
			.background(.thinMaterial, in: Capsule())
		}
		.buttonStyle(.plain)
		.accessibilityLabel("\(friend.displayName), \(friend.classroom.displayName)")
		.accessibilityHint("Opens this friend's timetable")
	}
}
