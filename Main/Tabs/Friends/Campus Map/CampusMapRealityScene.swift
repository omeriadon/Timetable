import RealityKit
import UIKit

enum CampusMapRealityScene {
	static func makeRoot(mappedFriends: [CampusMapFriend] = []) -> Entity {
		let root = Entity()
		let ground = ModelEntity(
			mesh: .generateBox(size: [14, 0.12, 10]),
			materials: [material(.systemGreen.withAlphaComponent(0.18))]
		)
		ground.position = [0, -0.3, 0]
		root.addChild(ground)
		root.addChild(oval())
		root.addChild(tennisCourts())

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
		for structure in auxiliaryStructures {
			root.addChild(box(
				size: structure.size,
				position: structure.position,
				height: structure.height,
				angle: structure.angle
			))
		}
		for friend in mappedFriends {
			root.addChild(friendPin(at: friend.mapPosition))
		}

		return root
	}

	private static let paths: [(x: CGFloat, z: CGFloat, width: CGFloat, depth: CGFloat)] = [
		(0, 0.4, 13, 0.38),
		(-1.7, -1.2, 0.38, 8.0),
		(3.1, 0.8, 0.38, 8.6),
		(-4.0, 0.0, 6.0, 0.34),
	]

	private static let auxiliaryStructures: [(size: SIMD2<Float>, position: SIMD2<Float>, height: Float, angle: Float)] = [
		([3.8, 0.8], [-3.4, -0.7], 1.15, 0.2),
		([2.4, 0.7], [-3.8, -2.0], 0.75, -0.35),
		([2.8, 0.8], [4.2, -1.7], 1.0, -0.15),
		([2.0, 0.6], [4.9, -0.4], 0.7, 0.3),
	]

	private static func oval() -> ModelEntity {
		let entity = ModelEntity(
			mesh: .generateCylinder(height: 0.08, radius: 2.7),
			materials: [material(.systemGreen.withAlphaComponent(0.9))]
		)
		entity.position = [0, -0.2, 0]
		entity.scale = [1.35, 1, 0.72]
		return entity
	}

	private static func tennisCourts() -> ModelEntity {
		let entity = ModelEntity(
			mesh: .generateBox(size: [3.0, 0.05, 1.8]),
			materials: [material(.systemTeal.withAlphaComponent(0.75))]
		)
		entity.position = [5.0, -0.2, -3.2]
		return entity
	}

	private static func box(
		size: SIMD2<Float>,
		position: SIMD2<Float>,
		height: Float,
		angle: Float
	) -> ModelEntity {
		let entity = ModelEntity(
			mesh: .generateBox(size: [size.x, height, size.y]),
			materials: [material(.systemBlue.withAlphaComponent(0.7))]
		)
		entity.position = [position.x, height / 2 - 0.25, position.y]
		entity.orientation = simd_quatf(angle: angle, axis: [0, 1, 0])
		return entity
	}

	private static func friendPin(at position: CampusMapPosition) -> Entity {
		let pin = Entity()
		let stem = ModelEntity(
			mesh: .generateCylinder(height: 0.46, radius: 0.08),
			materials: [material(.systemOrange)]
		)
		stem.position = [0, 0.23, 0]
		pin.addChild(stem)
		let head = ModelEntity(
			mesh: .generateSphere(radius: 0.18),
			materials: [material(.systemOrange)]
		)
		head.position = [0, 0.53, 0]
		pin.addChild(head)
		pin.position = [Float(position.x), Float(position.y), Float(position.z)]
		return pin
	}

	private static func material(_ color: UIColor) -> SimpleMaterial {
		SimpleMaterial(color: color, roughness: 0.8, isMetallic: false)
	}
}
