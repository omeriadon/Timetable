import CoreGraphics
import Foundation

struct CampusPathUSDWriter {
	let routes: [CampusPathRoute]
	let width: CGFloat
	let thickness: CGFloat

	var document: String {
		"""
		#usda 1.0
		(
		    defaultPrim = "CampusPaths"
		    metersPerUnit = 1
		    upAxis = "Y"
		)

		def Xform "CampusPaths" {
		    def Material "PathMaterial" {
		        token outputs:surface.connect = </CampusPaths/PathMaterial/PreviewSurface.outputs:surface>

		        def Shader "PreviewSurface" {
		            uniform token info:id = "UsdPreviewSurface"
		            color3f inputs:diffuseColor = (1.0, 0.055, 0.18)
		            float inputs:metallic = 0
		            float inputs:roughness = 0.82
		            token outputs:surface
		        }
		    }

		    def Xform "Paths" {
		\(routes.map(mesh).joined(separator: "\n"))
		    }
		}
		"""
	}

	private func mesh(for route: CampusPathRoute) -> String {
		let outline = ribbonOutline(for: route.points)
		let vertexCount = outline.count
		let topY = thickness
		let topPoints = outline.map {
			"(\(number($0.x)), \(number(topY)), \(number($0.y)))"
		}
		let bottomPoints = outline.map {
			"(\(number($0.x)), 0, \(number($0.y)))"
		}
		let points = (topPoints + bottomPoints).joined(separator: ", ")
		let topFace = Array(0 ..< vertexCount)
		let bottomFace = Array((vertexCount ..< vertexCount * 2).reversed())
		let sideFaces = (0 ..< vertexCount).flatMap { index -> [Int] in
			let next = (index + 1) % vertexCount
			return [index, index + vertexCount, next + vertexCount, next]
		}
		let faceCounts = ([vertexCount, vertexCount] + Array(repeating: 4, count: vertexCount))
			.map(String.init)
			.joined(separator: ", ")
		let indices = (topFace + bottomFace + sideFaces)
			.map(String.init)
			.joined(separator: ", ")

		return """
		        def Mesh "\(route.name)" {
		            point3f[] points = [\(points)]
		            int[] faceVertexCounts = [\(faceCounts)]
		            int[] faceVertexIndices = [\(indices)]
		            rel material:binding = </CampusPaths/PathMaterial>
		            uniform bool doubleSided = 1
		            uniform token subdivisionScheme = "none"
		        }
		"""
	}

	private func ribbonOutline(for points: [CGPoint]) -> [CGPoint] {
		guard points.count >= 2 else {
			return points
		}

		let halfWidth = width / 2
		let offsets = points.indices.map { index -> CGPoint in
			let previous = points[max(0, index - 1)]
			let next = points[min(points.count - 1, index + 1)]
			let direction = normalized(CGPoint(
				x: next.x - previous.x,
				y: next.y - previous.y
			))
			return CGPoint(x: -direction.y * halfWidth, y: direction.x * halfWidth)
		}
		let left = zip(points, offsets).map {
			CGPoint(x: $0.x + $1.x, y: $0.y + $1.y)
		}
		let right = zip(points, offsets).map {
			CGPoint(x: $0.x - $1.x, y: $0.y - $1.y)
		}
		let endDirection = normalized(CGPoint(
			x: points[points.count - 1].x - points[points.count - 2].x,
			y: points[points.count - 1].y - points[points.count - 2].y
		))
		let startDirection = normalized(CGPoint(
			x: points[1].x - points[0].x,
			y: points[1].y - points[0].y
		))
		let endCap = cap(
			center: points[points.count - 1],
			direction: endDirection,
			startAngleOffset: .pi / 2,
			radius: halfWidth
		)
		let startCap = cap(
			center: points[0],
			direction: startDirection,
			startAngleOffset: -.pi / 2,
			radius: halfWidth
		)

		return left + endCap + right.reversed() + startCap
	}

	private func cap(
		center: CGPoint,
		direction: CGPoint,
		startAngleOffset: CGFloat,
		radius: CGFloat
	) -> [CGPoint] {
		let directionAngle = atan2(direction.y, direction.x)
		return (1 ..< 8).map { segment in
			let progress = CGFloat(segment) / 8
			let angle = directionAngle + startAngleOffset - .pi * progress
			return CGPoint(
				x: center.x + cos(angle) * radius,
				y: center.y + sin(angle) * radius
			)
		}
	}

	private func normalized(_ point: CGPoint) -> CGPoint {
		let length = max(hypot(point.x, point.y), 0.0001)
		return CGPoint(x: point.x / length, y: point.y / length)
	}

	private func number(_ value: CGFloat) -> String {
		String(format: "%.4f", Double(value))
	}
}
