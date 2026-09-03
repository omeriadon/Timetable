import Foundation

struct CampusMapPosition: Hashable {
	let x: CGFloat
	let y: CGFloat
	let z: CGFloat

	init(x: CGFloat, y: CGFloat = 0, z: CGFloat) {
		self.x = x
		self.y = y
		self.z = z
	}
}
