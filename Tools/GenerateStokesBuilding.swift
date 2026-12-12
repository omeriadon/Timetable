import Foundation
import RealityKit

@main
struct GenerateStokesBuilding {
	static func main() async throws {
		let outputURL = URL(fileURLWithPath: CommandLine.arguments.dropFirst().first ?? "Exports/StokesBuilding.usda")
		var writer = StokesUSDWriter()
		writer.addBox(name: "CourtyardSurface", center: (0, 0.02, 0), size: (21.5, 0.08, 14.5), material: "Courtyard")
		writer.addBox(name: "SouthWing", center: (0, 2.45, -10.2), size: (30, 4.9, 4.6), material: "Brick")
		writer.addBox(name: "NorthWing", center: (0, 2.45, 10.2), size: (30, 4.9, 4.6), material: "Brick")
		writer.addBox(name: "WestWing", center: (-12.8, 2.45, 0), size: (4.6, 4.9, 16.3), material: "Brick")
		writer.addBox(name: "EastWing", center: (12.8, 2.45, 0), size: (4.6, 4.9, 16.3), material: "Brick")
		writer.addGableRoof(name: "SouthRoof", center: (0, 5.0, -10.2), width: 31.0, depth: 5.6, ridgeAlongX: true)
		writer.addGableRoof(name: "NorthRoof", center: (0, 5.0, 10.2), width: 31.0, depth: 5.6, ridgeAlongX: true)
		writer.addGableRoof(name: "WestRoof", center: (-12.8, 5.0, 0), width: 17.3, depth: 5.6, ridgeAlongX: false)
		writer.addGableRoof(name: "EastRoof", center: (12.8, 5.0, 0), width: 17.3, depth: 5.6, ridgeAlongX: false)
		writer.addBox(name: "CentralHall", center: (0, 5.15, 0), size: (15.5, 5.2, 6.5), material: "Brick")
		writer.addGableRoof(name: "CentralHallRoof", center: (0, 7.9, 0), width: 16.4, depth: 7.3, ridgeAlongX: true, eaveHeight: 7.35, ridgeHeight: 9.0)
		for index in 0 ..< 8 {
			let x = -8.4 + Double(index % 4) * 5.6
			let z = index < 4 ? -7.2 : 7.2
			writer.addAnchor(name: "room_S\(index + 1)", center: (x, 1.0, z))
		}
		try FileManager.default.createDirectory(at: outputURL.deletingLastPathComponent(), withIntermediateDirectories: true)
		try writer.document.write(to: outputURL, atomically: true, encoding: .utf8)
		let entity = try await Entity(contentsOf: outputURL)
		let bounds = entity.visualBounds(relativeTo: nil)
		print(outputURL.path)
		print("Bounds: \(bounds.extents.x) × \(bounds.extents.y) × \(bounds.extents.z) metres")
		print("Entity count: \(entity.children.count)")
	}
}
