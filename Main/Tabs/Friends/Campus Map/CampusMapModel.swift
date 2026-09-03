import Foundation

enum CampusMapModel {
	static let buildings: [CampusMapBuilding] = [
		CampusMapBuilding(
			building: .mills,
			position: .init(x: -4.4, z: -1.2),
			size: .init(width: 4.0, height: 4.2)
		),
		CampusMapBuilding(
			building: .andrews,
			position: .init(x: 0.2, z: -1.7),
			size: .init(width: 3.8, height: 3.4)
		),
		CampusMapBuilding(
			building: .beasley,
			position: .init(x: 4.2, z: -1.0),
			size: .init(width: 3.3, height: 4.5)
		),
		CampusMapBuilding(
			building: .gardham,
			position: .init(x: -3.3, z: 3.6),
			size: .init(width: 3.0, height: 2.4)
		),
		CampusMapBuilding(
			building: .embletonMusicCentre,
			position: .init(x: 0.9, z: 3.8),
			size: .init(width: 3.4, height: 2.2)
		),
		CampusMapBuilding(
			building: .stokes,
			position: .init(x: 4.3, z: 3.8),
			size: .init(width: 2.6, height: 2.2)
		),
	]

	static func mappedFriends(
		from friends: [FriendSummary],
		at date: Date,
		calendar: Calendar,
		schoolCalendar: SchoolCalendarProjection
	) -> [CampusMapFriend] {
		var friendsByRoom: [String: [(FriendSummary, Classroom, CampusMapPosition)]] = [:]

		for friend in friends {
			guard let timetable = friend.timetable,
			      case let .lesson(lesson) = SchoolStateEngine.calculate(
			      	at: date,
			      	subjects: timetable.subjects,
			      	calendar: calendar,
			      	schoolCalendar: schoolCalendar
			      ),
			      case let classroom = lesson.subject.classroom,
			      case .room = classroom,
			      let basePosition = position(for: classroom)
			else {
				continue
			}

			let roomKey = classroom.editorValue.uppercased()
			friendsByRoom[roomKey, default: []].append((friend, classroom, basePosition))
		}

		return friendsByRoom.keys.sorted().flatMap { roomKey in
			let occupants = friendsByRoom[roomKey, default: []]
				.sorted { $0.0.id.uuidString < $1.0.id.uuidString }

			return occupants.enumerated().map { index, occupant in
				let angle = Double(index) * (.pi * 2.0 / Double(max(occupants.count, 1)))
				let radius = index == 0 ? 0.0 : 0.42
				let position = CampusMapPosition(
					x: occupant.2.x + CGFloat(cos(angle) * radius),
					y: occupant.2.y,
					z: occupant.2.z + CGFloat(sin(angle) * radius)
				)

				return CampusMapFriend(
					friend: occupant.0,
					classroom: occupant.1,
					roomKey: roomKey,
					mapPosition: position
				)
			}
		}
	}

	static func position(for classroom: Classroom) -> CampusMapPosition? {
		guard case let .room(building, floor, number) = classroom,
		      let buildingPlan = buildings.first(where: { $0.building == building })
		else {
			return nil
		}

		let columns = max(1, Int(buildingPlan.size.width.rounded()))
		let roomIndex = max(0, number - 1)
		let column = roomIndex % columns
		let row = roomIndex / columns
		let markerHeight: CGFloat = floor == .upper ? 1.55 : 0.95

		return CampusMapPosition(
			x: buildingPlan.position.x + CGFloat(column) * 0.48 - buildingPlan.size.width * 0.22,
			y: markerHeight,
			z: buildingPlan.position.z + CGFloat(row) * 0.42
		)
	}
}
