import Defaults
import RealityKit
import SwiftUI

struct CampusMapView: View {
	let friends: [FriendSummary]
	let selectFriend: (FriendSummary) -> Void

	@Default(.schoolCalendar) private var schoolCalendar
	@State private var mapGeneration = 0

	private var mappedFriends: [CampusMapFriend] {
		CampusMapModel.mappedFriends(
			from: friends,
			at: TimetableClock.now,
			calendar: SchoolCalendarProjection.perthCalendar,
			schoolCalendar: schoolCalendar
		)
	}

	var body: some View {
		ZStack(alignment: .top) {
			mapCanvas

			HStack {
				Label("Campus map", systemImage: "building.2.fill")
					.font(.title3.weight(.semibold))
				Spacer()
				Button("Reset view", systemImage: "arrow.counterclockwise") {
					mapGeneration += 1
				}
				.labelStyle(.iconOnly)
				.accessibilityLabel("Reset campus map view")
			}
			.padding(14)
			.background(.thinMaterial)

			if mappedFriends.isEmpty {
				Label("No friends currently in a mapped classroom", systemImage: "mappin.slash")
					.font(.caption)
					.foregroundStyle(.secondary)
					.padding(10)
					.background(.thinMaterial, in: Capsule())
					.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
					.padding(.bottom, 14)
			} else {
				friendLegend
					.frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottom)
					.padding(.bottom, 12)
			}
		}
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.background(.regularMaterial)
		.clipShape(RoundedRectangle(cornerRadius: 28, style: .continuous))
		.overlay {
			RoundedRectangle(cornerRadius: 28, style: .continuous)
				.stroke(.white.opacity(0.15), lineWidth: 1)
		}
	}

	private var mapCanvas: some View {
		RealityView { content in
			let root = CampusMapRealityScene.makeRoot(mappedFriends: mappedFriends)
			content.cameraTarget = root
			content.add(root)
		}
		.realityViewCameraControls(.orbit)
		.id(mapGeneration)
		.accessibilityElement(children: .contain)
		.accessibilityLabel("Interactive 3D campus map")
		.accessibilityHint("Drag to orbit and pinch to zoom. Select a friend in the legend to open their timetable.")
		.frame(maxWidth: .infinity, maxHeight: .infinity)
		.clipped()
	}

	private var friendLegend: some View {
		ScrollView(.horizontal) {
			HStack(spacing: 8) {
				ForEach(mappedFriends) { mappedFriend in
					CampusMapMarkerView(friend: mappedFriend, selectFriend: selectFriend)
				}
			}
			.padding(.horizontal, 12)
		}
		.scrollIndicators(.hidden)
	}
}
