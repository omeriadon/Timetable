import CoreGraphics
import Foundation
import RealityKit

@main
struct GenerateCampusPaths {
	static func main() async throws {
		let outputURL = URL(
			fileURLWithPath: CommandLine.arguments.dropFirst().first
				?? "Exports/CampusPaths.usda"
		)
		let writer = CampusPathUSDWriter(
			routes: routes,
			width: 0.9,
			thickness: 0.04
		)

		try FileManager.default.createDirectory(
			at: outputURL.deletingLastPathComponent(),
			withIntermediateDirectories: true
		)
		try writer.document.write(
			to: outputURL,
			atomically: true,
			encoding: .utf8
		)

		let entity = try await Entity(contentsOf: outputURL)
		let bounds = entity.visualBounds(relativeTo: nil)
		print(outputURL.path)
		print("Routes: \(routes.count)")
		print("Bounds: \(bounds.extents.x) × \(bounds.extents.y) × \(bounds.extents.z) metres")
	}

	private static let routes: [CampusPathRoute] = [
		route("WestToSouthEastSpine", pixels: [
			(98, 302), (175, 292), (245, 291), (315, 303), (382, 319),
			(455, 329), (535, 338), (582, 349), (602, 374), (613, 423),
			(627, 485), (645, 535), (668, 557), (716, 550), (790, 549),
			(875, 549), (968, 549), (1060, 545), (1115, 542), (1162, 551),
			(1210, 566), (1265, 573), (1310, 591), (1360, 619), (1408, 660),
		]),
		route("GardhamWestSpur", pixels: [
			(341, 77), (341, 138), (337, 193), (334, 224), (342, 260), (351, 310),
		]),
		route("OvalWestDivider", pixels: [
			(599, 107), (600, 176), (600, 244), (599, 303), (593, 350),
		]),
		route("MillsEastSpur", pixels: [
			(542, 229), (572, 229), (599, 229),
		]),
		route("EmbletonPerimeter", pixels: [
			(647, 558), (621, 566), (611, 580), (612, 641), (612, 704),
			(612, 744), (577, 748), (531, 752), (507, 754), (497, 741),
			(495, 686), (494, 622), (495, 570), (503, 542), (518, 533),
			(559, 535), (606, 543), (647, 558),
		]),
		route("EmbletonCrossPath", pixels: [
			(618, 806), (618, 754), (618, 690), (618, 625), (618, 570),
		]),
		route("AndrewsSouthSpur", pixels: [
			(875, 551), (876, 586), (883, 620), (894, 666), (900, 741),
		]),
		route("TMLWestCurve", pixels: [
			(1230, 95), (1230, 137), (1229, 163), (1211, 177), (1193, 203),
			(1179, 240), (1172, 271), (1177, 307), (1183, 347), (1184, 395),
			(1184, 445), (1184, 484), (1174, 510), (1151, 535), (1136, 543),
		]),
		route("TMLEastEnclosure", pixels: [
			(1228, 163), (1261, 169), (1298, 174), (1300, 225), (1300, 286),
			(1301, 344), (1311, 375), (1332, 390), (1360, 390),
		]),
		route("NorthEastHook", pixels: [
			(1501, 95), (1499, 128), (1496, 155), (1502, 163), (1536, 164),
			(1574, 162), (1608, 163), (1626, 171), (1631, 185), (1630, 203),
			(1617, 217),
		]),
		route("NorthEastLoop", pixels: [
			(1815, 100), (1814, 122), (1805, 143), (1789, 166), (1766, 192),
			(1742, 217), (1717, 239), (1698, 258), (1695, 271), (1705, 284),
			(1737, 296), (1761, 281), (1783, 255), (1805, 227), (1828, 194),
			(1847, 164), (1828, 145), (1810, 132),
		]),
		route("StokesDiagonal", pixels: [
			(1357, 390), (1398, 393), (1440, 401), (1478, 419), (1515, 452),
			(1556, 490),
		]),
		route("StokesSouthDivider", pixels: [
			(1332, 389), (1332, 437), (1332, 489), (1332, 540), (1333, 587),
		]),
	]

	private static func route(
		_ name: String,
		pixels: [(CGFloat, CGFloat)]
	) -> CampusPathRoute {
		CampusPathRoute(
			name: name,
			points: pixels.map(mapPoint)
		)
	}

	private static func mapPoint(_ pixel: (CGFloat, CGFloat)) -> CGPoint {
		let imageBounds = CGRect(x: 42, y: 41, width: 1982, height: 824)
		let mapWidth: CGFloat = 160
		let mapDepth = mapWidth * imageBounds.height / imageBounds.width

		return CGPoint(
			x: (pixel.0 - imageBounds.midX) / imageBounds.width * mapWidth,
			y: (pixel.1 - imageBounds.midY) / imageBounds.height * mapDepth
		)
	}
}
