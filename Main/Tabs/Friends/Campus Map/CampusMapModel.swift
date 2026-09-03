import CoreGraphics
import Foundation

enum CampusMapModel {
	static let buildings: [CampusMapBuilding] = [
		CampusMapBuilding(
			building: .mills,
			position: .init(x: -5.4, z: -2.3),
			size: .init(width: 2.6, height: 1.6)
		),
		CampusMapBuilding(
			building: .andrews,
			position: .init(x: 1.6, z: 3.1),
			size: .init(width: 2.6, height: 1.5)
		),
		CampusMapBuilding(
			building: .beasley,
			position: .init(x: -1.5, z: 3.3),
			size: .init(width: 2.8, height: 1.4)
		),
		CampusMapBuilding(
			building: .gardham,
			position: .init(x: -5.3, z: -4.2),
			size: .init(width: 2.4, height: 1.3)
		),
		CampusMapBuilding(
			building: .embletonMusicCentre,
			position: .init(x: -4.0, z: 4.0),
			size: .init(width: 2.5, height: 1.4)
		),
		CampusMapBuilding(
			building: .stokes,
			position: .init(x: 5.2, z: 4.3),
			size: .init(width: 2.0, height: 1.2)
		),
	]

	static let campusBounds = CGRect(x: -8, y: -6, width: 16, height: 12)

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
