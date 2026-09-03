import SwiftUI

struct CampusMapMarkerView: View {
	let friend: CampusMapFriend
	let selectFriend: (FriendSummary) -> Void

	var body: some View {
		Button {
			selectFriend(friend.friend)
		} label: {
			HStack(spacing: 6) {
				Image(systemName: "person.crop.circle.fill")
					.font(.title3)
					.symbolRenderingMode(.palette)
					.foregroundStyle(.white, .brown)
				VStack(alignment: .leading, spacing: 1) {
					Text(friend.displayName)
						.font(.caption.weight(.semibold))
						.lineLimit(1)
					Text(friend.classroom.displayName)
						.font(.caption2)
						.foregroundStyle(.secondary)
				}
			}
			.padding(4)
			.background(.thinMaterial, in: Capsule())
		}
		.buttonStyle(.plain)
		.accessibilityLabel("\(friend.displayName), \(friend.classroom.displayName)")
		.accessibilityHint("Opens this friend's timetable")
	}
}
