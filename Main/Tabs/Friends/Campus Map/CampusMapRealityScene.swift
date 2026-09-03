import RealityKit
import UIKit

enum CampusMapRealityScene {
	static func makeRoot() -> Entity {
		let root = Entity()
		let ground = ModelEntity(
			mesh: .generateBox(size: [14, 0.12, 10]),
			materials: [material(.systemGreen.withAlphaComponent(0.18))]
		)
		ground.position = [0, -0.3, 0]
		root.addChild(ground)

		for path in paths {
			let entity = ModelEntity(
				mesh: .generateBox(size: [Float(path.width), 0.04, Float(path.depth)]),
				materials: [material(.systemGray.withAlphaComponent(0.45))]
			)
			entity.position = [Float(path.x), -0.19, Float(path.z)]
			root.addChild(entity)
		}

		for building in CampusMapModel.buildings {
			let entity = ModelEntity(
				mesh: .generateBox(
					size: [
						Float(building.size.width),
						0.9,
						Float(building.size.height),
					]
				),
				materials: [material(.brown.withAlphaComponent(0.75))]
			)
			entity.position = [Float(building.position.x), 0.2, Float(building.position.z)]
			root.addChild(entity)
		}

		return root
	}

	private static let paths: [(x: CGFloat, z: CGFloat, width: CGFloat, depth: CGFloat)] = [
		(0, 0.8, 12, 0.42),
		(-1.0, 1.8, 0.42, 4.5),
		(2.6, 1.5, 0.42, 4.0),
	]

	private static func material(_ color: UIColor) -> SimpleMaterial {
		SimpleMaterial(color: color, roughness: 0.8, isMetallic: false)
	}
}
