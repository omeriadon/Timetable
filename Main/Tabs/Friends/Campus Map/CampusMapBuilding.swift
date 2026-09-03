import Foundation

struct CampusMapBuilding: Hashable, Identifiable {
	let building: Classroom.Building
	let position: CampusMapPosition
	let size: CGSize

	var id: Classroom.Building {
		building
	}
}
