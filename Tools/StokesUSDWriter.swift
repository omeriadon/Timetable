import Foundation

struct StokesUSDWriter {
	private(set) var prims: [String] = []
	private var anchors: [String] = []

	var document: String {
		"""
		#usda 1.0
		(
		    defaultPrim = "StokesBuilding"
		    metersPerUnit = 1
		    upAxis = "Y"
		)

		def Xform "StokesBuilding" {
		\(material("Brick", "(0.45, 0.16, 0.10)", "0.0", "0.9"))
		\(material("Roof", "(0.82, 0.81, 0.76)", "0.0", "0.82"))
		\(material("Courtyard", "(0.32, 0.29, 0.24)", "0.0", "0.95"))
		\(prims.joined(separator: "\n"))
		    def Xform "ClassroomAnchors" {
		\(anchors.joined(separator: "\n"))
		    }
		}
		"""
	}

	mutating func addAnchor(name: String, center: (Double, Double, Double)) {
		anchors.append("""
		        def Xform "\(name)" {
		            double3 xformOp:translate = \(point(center))
		            uniform token[] xformOpOrder = ["xformOp:translate"]
		        }
		""")
	}

	mutating func addBox(name: String, center: (Double, Double, Double), size: (Double, Double, Double), material: String) {
		let (x, y, z) = center
		let (sx, sy, sz) = size
		let offsets = [(-sx / 2, -sy / 2, -sz / 2), (sx / 2, -sy / 2, -sz / 2), (sx / 2, -sy / 2, sz / 2), (-sx / 2, -sy / 2, sz / 2), (-sx / 2, sy / 2, -sz / 2), (sx / 2, sy / 2, -sz / 2), (sx / 2, sy / 2, sz / 2), (-sx / 2, sy / 2, sz / 2)]
		let points = offsets.map { point(($0.0 + x, $0.1 + y, $0.2 + z)) }.joined(separator: ", ")
		addMesh(name: name, points: points, counts: "4, 4, 4, 4, 4, 4", indices: "0, 3, 2, 1, 4, 5, 6, 7, 0, 1, 5, 4, 1, 2, 6, 5, 2, 3, 7, 6, 3, 0, 4, 7", material: material)
	}

	mutating func addGableRoof(name: String, center: (Double, Double, Double), width: Double, depth: Double, ridgeAlongX: Bool, eaveHeight: Double = 5.0, ridgeHeight: Double = 6.9) {
		let (cx, _, cz) = center
		let a = width / 2
		let b = depth / 2
		let raw: [(Double, Double, Double)] = ridgeAlongX ? [(-a, eaveHeight, -b), (0, ridgeHeight, 0), (-a, eaveHeight, b), (a, eaveHeight, -b), (0, ridgeHeight, 0), (a, eaveHeight, b)] : [(-b, eaveHeight, -a), (0, ridgeHeight, 0), (b, eaveHeight, -a), (-b, eaveHeight, a), (0, ridgeHeight, 0), (b, eaveHeight, a)]
		let points = raw.map { ridgeAlongX ? point(($0.0 + cx, $0.1, $0.2 + cz)) : point(($0.2 + cx, $0.1, $0.0 + cz)) }.joined(separator: ", ")
		let indices = ridgeAlongX ? "0, 1, 2, 3, 5, 4, 0, 3, 4, 1, 1, 4, 5, 2, 2, 5, 3, 0, 0, 2, 5, 3" : "0, 2, 1, 3, 4, 5, 0, 1, 4, 3, 1, 2, 5, 4, 2, 0, 3, 5, 0, 3, 5, 2"
		addMesh(name: name, points: points, counts: "3, 3, 4, 4, 4", indices: indices, material: "Roof")
	}

	private mutating func addMesh(name: String, points: String, counts: String, indices: String, material: String) {
		prims.append("""
		    def Mesh "\(name)" {
		        point3f[] points = [\(points)]
		        int[] faceVertexCounts = [\(counts)]
		        int[] faceVertexIndices = [\(indices)]
		        rel material:binding = </StokesBuilding/\(material)>
		        uniform token subdivisionScheme = "none"
		    }
		""")
	}

	private func point(_ p: (Double, Double, Double)) -> String {
		"(\(n(p.0)), \(n(p.1)), \(n(p.2)))"
	}

	private func material(_ name: String, _ color: String, _ metallic: String, _ roughness: String) -> String {
		"""
		    def Material "\(name)" {
		        uniform token outputs:surface.connect = </StokesBuilding/\(name)/PreviewSurface.outputs:surface>
		        def Shader "PreviewSurface" {
		            uniform token info:id = "UsdPreviewSurface"
		            color3f inputs:diffuseColor = \(color)
		            float inputs:metallic = \(metallic)
		            float inputs:roughness = \(roughness)
		            token outputs:surface
		        }
		    }
		"""
	}

	private func n(_ value: Double) -> String {
		String(format: "%.3f", value)
	}
}
