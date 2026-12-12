import CoreGraphics
import Foundation
import RealityKit

@main
struct GenerateCampusBoundary {
	static func main() async throws {
		let outputURL = URL(
			fileURLWithPath: CommandLine.arguments.dropFirst().first
				?? "Exports/CampusBoundary.usda"
		)
		let corners = [
			RoundedCorner(point: CGPoint(x: 0, y: 0), offset: 0.35),
			RoundedCorner(point: CGPoint(x: 16, y: 0), offset: 0.3),
			RoundedCorner(point: CGPoint(x: 12, y: 6), offset: 1.65),
			RoundedCorner(point: CGPoint(x: 0, y: 6), offset: 0.4),
		]
		let roundedFootprint = roundedPolygon(corners: corners, segmentsPerCorner: 8)
		let footprint = scaledToRequestedBounds(
			roundedFootprint,
			width: 16,
			depth: 6
		)
		let document = makeUSDDocument(footprint: footprint, thickness: 0.06)

		try FileManager.default.createDirectory(
			at: outputURL.deletingLastPathComponent(),
			withIntermediateDirectories: true
		)
		try document.write(
			to: outputURL,
			atomically: true,
			encoding: .utf8
		)

		let exported = try await Entity(contentsOf: outputURL)
		let bounds = exported.visualBounds(relativeTo: nil)
		print(outputURL.path)
		print("Bounds: \(bounds.extents.x) × \(bounds.extents.y) × \(bounds.extents.z) metres")
	}

	private static func roundedPolygon(
		corners: [RoundedCorner],
		segmentsPerCorner: Int
	) -> [CGPoint] {
		corners.indices.flatMap { index -> [CGPoint] in
			let previous = corners[(index - 1 + corners.count) % corners.count].point
			let corner = corners[index]
			let next = corners[(index + 1) % corners.count].point
			let start = moved(from: corner.point, toward: previous, distance: corner.offset)
			let end = moved(from: corner.point, toward: next, distance: corner.offset)

			return (0 ... segmentsPerCorner).map { segment in
				let progress = CGFloat(segment) / CGFloat(segmentsPerCorner)
				let inverse = 1 - progress
				return CGPoint(
					x: inverse * inverse * start.x
						+ 2 * inverse * progress * corner.point.x
						+ progress * progress * end.x,
					y: inverse * inverse * start.y
						+ 2 * inverse * progress * corner.point.y
						+ progress * progress * end.y
				)
			}
		}
	}

	private static func moved(
		from origin: CGPoint,
		toward destination: CGPoint,
		distance: CGFloat
	) -> CGPoint {
		let deltaX = destination.x - origin.x
		let deltaY = destination.y - origin.y
		let length = hypot(deltaX, deltaY)
		let clampedDistance = min(distance, length / 2)

		return CGPoint(
			x: origin.x + deltaX / length * clampedDistance,
			y: origin.y + deltaY / length * clampedDistance
		)
	}

	private static func scaledToRequestedBounds(
		_ points: [CGPoint],
		width: CGFloat,
		depth: CGFloat
	) -> [CGPoint] {
		let minimumX = points.map(\.x).min() ?? 0
		let maximumX = points.map(\.x).max() ?? width
		let minimumY = points.map(\.y).min() ?? 0
		let maximumY = points.map(\.y).max() ?? depth
		let sourceWidth = maximumX - minimumX
		let sourceDepth = maximumY - minimumY

		return points.map { point in
			CGPoint(
				x: (point.x - minimumX) / sourceWidth * width,
				y: (point.y - minimumY) / sourceDepth * depth
			)
		}
	}

	private static func makeUSDDocument(
		footprint: [CGPoint],
		thickness: Double
	) -> String {
		let halfThickness = thickness / 2
		let topPoints = footprint.map {
			"            (\(number($0.x)), \(number(halfThickness)), \(number($0.y)))"
		}
		let bottomPoints = footprint.map {
			"            (\(number($0.x)), \(number(-halfThickness)), \(number($0.y)))"
		}
		let points = (topPoints + bottomPoints).joined(separator: ",\n")
		let vertexCount = footprint.count
		let topFace = Array((0 ..< vertexCount).reversed())
		let bottomFace = Array(vertexCount ..< vertexCount * 2)
		let sideFaces = (0 ..< vertexCount).flatMap { index -> [Int] in
			let next = (index + 1) % vertexCount
			return [index, next, next + vertexCount, index + vertexCount]
		}
		let faceCounts = ([vertexCount, vertexCount] + Array(repeating: 4, count: vertexCount))
			.map(String.init)
			.joined(separator: ", ")
		let faceIndices = (topFace + bottomFace + sideFaces)
			.map(String.init)
			.joined(separator: ", ")

		return """
		#usda 1.0
		(
		    defaultPrim = "CampusBoundary"
		    metersPerUnit = 1
		    upAxis = "Y"
		)

		def Xform "CampusBoundary" {
		    def Material "GroundMaterial" {
		        token outputs:surface.connect = </CampusBoundary/GroundMaterial/PreviewSurface.outputs:surface>

		        def Shader "PreviewSurface" {
		            uniform token info:id = "UsdPreviewSurface"
		            color3f inputs:diffuseColor = (0.26, 0.45, 0.27)
		            float inputs:metallic = 0
		            float inputs:roughness = 0.9
		            token outputs:surface
		        }
		    }

		    def Mesh "BoundaryMesh" {
		        point3f[] points = [
		\(points)
		        ]
		        int[] faceVertexCounts = [\(faceCounts)]
		        int[] faceVertexIndices = [\(faceIndices)]
		        rel material:binding = </CampusBoundary/GroundMaterial>
		        uniform token subdivisionScheme = "none"
		    }
		}
		"""
	}

	private static func number(_ value: CGFloat) -> String {
		String(format: "%.4f", Double(value))
	}

	private static func number(_ value: Double) -> String {
		String(format: "%.4f", value)
	}
}
