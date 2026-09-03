import Defaults
import RealityKit
import SwiftUI

struct CampusMapView: View {
	let friends: [FriendSummary]
	let selectFriend: (FriendSummary) -> Void

	@Default(.schoolCalendar) private var schoolCalendar
	@Environment(\.accessibilityReduceMotion) private var reduceMotion
	@State private var orbit = CGSize.zero
	@State private var zoom: CGFloat = 1
	@GestureState private var dragTranslation = CGSize.zero
	@GestureState private var gestureZoom: CGFloat = 1
	@State private var sceneRoot = Entity()

	private var mappedFriends: [CampusMapFriend] {
		CampusMapModel.mappedFriends(
			from: friends,
			at: TimetableClock.now,
			calendar: SchoolCalendarProjection.perthCalendar,
			schoolCalendar: schoolCalendar
		)
	}

	var body: some View {
		VStack(alignment: .leading, spacing: 12) {
			HStack {
				Label("Campus map", systemImage: "building.2.fill")
					.font(.title3.weight(.semibold))
				Spacer()
				Button("Reset view", systemImage: "arrow.counterclockwise") {
					withAnimation(reduceMotion ? nil : .snappy) {
						orbit = .zero
						zoom = 1
					}
				}
				.labelStyle(.iconOnly)
				.accessibilityLabel("Reset campus map view")
			}

			mapCanvas
			if mappedFriends.isEmpty {
				Label("No friends currently in a mapped classroom", systemImage: "mappin.slash")
					.font(.caption)
					.foregroundStyle(.secondary)
					.frame(maxWidth: .infinity, alignment: .center)
			}
		}
		.padding(14)
		.glassEffect(.regular.interactive(), in: RoundedRectangle(cornerRadius: 28, style: .continuous))
	}

	private var mapCanvas: some View {
		ZStack {
			RealityView { content, attachments in
				let root = CampusMapRealityScene.makeRoot()
				sceneRoot = root
				content.add(root)
				for mappedFriend in mappedFriends {
					guard let marker = attachments.entity(for: mappedFriend.id.uuidString) else {
						continue
					}
					marker.position = [
						Float(mappedFriend.mapPosition.x),
						Float(mappedFriend.mapPosition.y),
						Float(mappedFriend.mapPosition.z),
					]
					root.addChild(marker)
				}
			} update: { _, _ in
				let horizontalRotation = simd_quatf(
					angle: Float((orbit.width + dragTranslation.width) * 0.004),
					axis: [0, 1, 0]
				)
				let verticalRotation = simd_quatf(
					angle: Float((orbit.height + dragTranslation.height) * 0.002),
					axis: [1, 0, 0]
				)
				sceneRoot.transform.rotation = horizontalRotation * verticalRotation
				sceneRoot.transform.scale = SIMD3<Float>(repeating: Float(zoom * gestureZoom))
			} attachments: {
				ForEach(mappedFriends) { mappedFriend in
					Attachment(id: mappedFriend.id.uuidString) {
						CampusMapMarkerView(friend: mappedFriend, selectFriend: selectFriend)
					}
				}
			}
			.id(mappedFriends.map(\.id))
			.simultaneousGesture(dragGesture.simultaneously(with: magnifyGesture))
			.accessibilityElement(children: .contain)
			.accessibilityLabel("Interactive 3D campus map")
			.accessibilityHint("Drag to orbit and pinch to zoom. Select a friend marker to open their timetable.")
			.frame(minHeight: 300)
			.clipped()
		}
	}

	private var dragGesture: some Gesture {
		DragGesture(minimumDistance: 4)
			.updating($dragTranslation) { value, state, _ in
				state = value.translation
			}
			.onEnded { value in
				orbit.width += value.translation.width
				orbit.height = min(
					max(orbit.height + value.translation.height, -120),
					120
				)
			}
	}

	private var magnifyGesture: some Gesture {
		MagnifyGesture()
			.updating($gestureZoom) { value, state, _ in
				state = value.magnification
			}
			.onEnded { value in
				zoom = min(max(zoom * value.magnification, 0.72), 1.45)
			}
	}
}
