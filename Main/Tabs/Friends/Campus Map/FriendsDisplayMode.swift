enum FriendsDisplayMode: String, CaseIterable, Identifiable {
	case list
	case map

	var id: String {
		rawValue
	}

	var title: String {
		switch self {
			case .list: "List"
			case .map: "Map"
		}
	}

	var symbol: String {
		switch self {
			case .list: "list.bullet"
			case .map: "map"
		}
	}
}
