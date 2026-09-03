import Foundation

struct CampusMapFriend: Identifiable, Hashable {
	let friend: FriendSummary
	let classroom: Classroom
	let roomKey: String
	let mapPosition: CampusMapPosition

	var id: UUID {
		friend.id
	}

	var displayName: String {
		friend.friend.displayName
	}
}
