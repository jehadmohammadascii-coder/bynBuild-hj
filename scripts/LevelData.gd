extends RefCounted
class_name LevelData

static func get_level(index: int) -> Dictionary:
	var levels := [
		# Sector 01: Loading Bay (Introductory tactical cover & 2 guards)
		{
			"name": "SECTOR 01 // LOADING BAY",
			"size": Vector2(1800, 760),
			"player_spawn": Vector2(120, 580),
			"solids": [
				{"rect": Rect2(0, 640, 1800, 120), "type": "floor"},
				{"rect": Rect2(-40, 0, 40, 760), "type": "wall"},
				{"rect": Rect2(1800, 0, 40, 760), "type": "wall"},
				{"rect": Rect2(0, -40, 1800, 40), "type": "wall"},
				# Tactical crates & barriers
				{"rect": Rect2(320, 576, 64, 64), "type": "crate"},
				{"rect": Rect2(540, 550, 44, 90), "type": "barrier"},
				{"rect": Rect2(760, 480, 220, 26), "type": "platform"},
				{"rect": Rect2(840, 576, 64, 64), "type": "crate"},
				{"rect": Rect2(1140, 550, 52, 90), "type": "barrier"},
				{"rect": Rect2(1380, 450, 240, 26), "type": "platform"},
				{"rect": Rect2(1420, 576, 64, 64), "type": "crate"},
			],
			"lights": [
				{"pos": Vector2(260, 140), "color": Color(0.0, 0.85, 1.0), "energy": 1.6, "scale": 5.5},
				{"pos": Vector2(880, 140), "color": Color(0.68, 0.15, 1.0), "energy": 1.5, "scale": 5.5},
				{"pos": Vector2(1500, 140), "color": Color(0.0, 0.85, 1.0), "energy": 1.6, "scale": 5.5},
			],
			"enemies": [
				{"pos": Vector2(680, 600), "heavy": false, "patrol": 90.0},
				{"pos": Vector2(1340, 600), "heavy": false, "patrol": 110.0},
			],
			"pickups": [
				{"pos": Vector2(870, 460), "ammo": 30},
			]
		},

		# Sector 02: Neon Foundry (Multi-level catwalks & 3 guards)
		{
			"name": "SECTOR 02 // NEON FOUNDRY",
			"size": Vector2(2000, 800),
			"player_spawn": Vector2(110, 620),
			"solids": [
				{"rect": Rect2(0, 680, 2000, 120), "type": "floor"},
				{"rect": Rect2(-40, 0, 40, 800), "type": "wall"},
				{"rect": Rect2(2000, 0, 40, 800), "type": "wall"},
				{"rect": Rect2(0, -40, 2000, 40), "type": "wall"},
				{"rect": Rect2(280, 616, 64, 64), "type": "crate"},
				{"rect": Rect2(440, 520, 220, 24), "type": "platform"},
				{"rect": Rect2(520, 456, 64, 64), "type": "crate"},
				{"rect": Rect2(780, 590, 48, 90), "type": "barrier"},
				{"rect": Rect2(940, 400, 280, 24), "type": "platform"},
				{"rect": Rect2(1040, 336, 64, 64), "type": "crate"},
				{"rect": Rect2(1020, 616, 64, 64), "type": "crate"},
				{"rect": Rect2(1340, 520, 240, 24), "type": "platform"},
				{"rect": Rect2(1580, 590, 48, 90), "type": "barrier"},
				{"rect": Rect2(1740, 616, 64, 64), "type": "crate"},
			],
			"lights": [
				{"pos": Vector2(300, 160), "color": Color(0.72, 0.12, 1.0), "energy": 1.6, "scale": 5.5},
				{"pos": Vector2(980, 140), "color": Color(0.0, 0.9, 1.0), "energy": 1.7, "scale": 6.0},
				{"pos": Vector2(1650, 160), "color": Color(0.72, 0.12, 1.0), "energy": 1.6, "scale": 5.5},
			],
			"enemies": [
				{"pos": Vector2(620, 640), "heavy": false, "patrol": 100.0},
				{"pos": Vector2(1080, 360), "heavy": false, "patrol": 90.0},
				{"pos": Vector2(1460, 640), "heavy": false, "patrol": 120.0},
			],
			"pickups": [
				{"pos": Vector2(1080, 660), "ammo": 30},
			]
		},

		# Sector 03: Cooling Corridors (Tight cover + first Heavy Enforcer, 4 enemies)
		{
			"name": "SECTOR 03 // COOLING CORRIDORS",
			"size": Vector2(2200, 820),
			"player_spawn": Vector2(100, 640),
			"solids": [
				{"rect": Rect2(0, 700, 2200, 120), "type": "floor"},
				{"rect": Rect2(-40, 0, 40, 820), "type": "wall"},
				{"rect": Rect2(2200, 0, 40, 820), "type": "wall"},
				{"rect": Rect2(0, -40, 2200, 40), "type": "wall"},
				{"rect": Rect2(260, 636, 64, 64), "type": "crate"},
				{"rect": Rect2(460, 560, 50, 140), "type": "barrier"},
				{"rect": Rect2(660, 520, 240, 24), "type": "platform"},
				{"rect": Rect2(740, 636, 64, 64), "type": "crate"},
				{"rect": Rect2(1040, 410, 260, 24), "type": "platform"},
				{"rect": Rect2(1130, 346, 64, 64), "type": "crate"},
				{"rect": Rect2(1260, 590, 50, 110), "type": "barrier"},
				{"rect": Rect2(1480, 520, 260, 24), "type": "platform"},
				{"rect": Rect2(1600, 636, 64, 64), "type": "crate"},
				{"rect": Rect2(1880, 590, 50, 110), "type": "barrier"},
			],
			"lights": [
				{"pos": Vector2(320, 160), "color": Color(0.0, 0.85, 1.0), "energy": 1.6, "scale": 5.5},
				{"pos": Vector2(900, 150), "color": Color(0.0, 0.85, 1.0), "energy": 1.5, "scale": 5.5},
				{"pos": Vector2(1480, 150), "color": Color(0.75, 0.1, 1.0), "energy": 1.7, "scale": 6.0},
				{"pos": Vector2(1960, 160), "color": Color(1.0, 0.35, 0.1), "energy": 1.4, "scale": 5.0},
			],
			"enemies": [
				{"pos": Vector2(580, 660), "heavy": false, "patrol": 80.0},
				{"pos": Vector2(820, 480), "heavy": false, "patrol": 80.0},
				{"pos": Vector2(1400, 660), "heavy": true, "patrol": 95.0},
				{"pos": Vector2(1780, 660), "heavy": false, "patrol": 100.0},
			],
			"pickups": [
				{"pos": Vector2(1170, 680), "ammo": 30},
				{"pos": Vector2(1600, 500), "ammo": 30},
			]
		},

		# Sector 04: Reactor Vault (Elevated snipers + heavy patrol, 5 enemies)
		{
			"name": "SECTOR 04 // REACTOR VAULT",
			"size": Vector2(2400, 860),
			"player_spawn": Vector2(110, 680),
			"solids": [
				{"rect": Rect2(0, 740, 2400, 120), "type": "floor"},
				{"rect": Rect2(-40, 0, 40, 860), "type": "wall"},
				{"rect": Rect2(2400, 0, 40, 860), "type": "wall"},
				{"rect": Rect2(0, -40, 2400, 40), "type": "wall"},
				{"rect": Rect2(280, 676, 64, 64), "type": "crate"},
				{"rect": Rect2(440, 570, 240, 24), "type": "platform"},
				{"rect": Rect2(520, 506, 64, 64), "type": "crate"},
				{"rect": Rect2(780, 630, 54, 110), "type": "barrier"},
				{"rect": Rect2(920, 430, 300, 24), "type": "platform"},
				{"rect": Rect2(1040, 366, 64, 64), "type": "crate"},
				{"rect": Rect2(1100, 676, 64, 64), "type": "crate"},
				{"rect": Rect2(1380, 560, 260, 24), "type": "platform"},
				{"rect": Rect2(1480, 496, 64, 64), "type": "crate"},
				{"rect": Rect2(1740, 630, 54, 110), "type": "barrier"},
				{"rect": Rect2(1880, 420, 280, 24), "type": "platform"},
				{"rect": Rect2(2040, 676, 64, 64), "type": "crate"},
			],
			"lights": [
				{"pos": Vector2(360, 170), "color": Color(0.68, 0.12, 1.0), "energy": 1.6, "scale": 5.8},
				{"pos": Vector2(1060, 150), "color": Color(0.0, 0.9, 1.0), "energy": 1.8, "scale": 6.2},
				{"pos": Vector2(1680, 170), "color": Color(0.68, 0.12, 1.0), "energy": 1.6, "scale": 5.8},
				{"pos": Vector2(2140, 160), "color": Color(1.0, 0.25, 0.15), "energy": 1.5, "scale": 5.5},
			],
			"enemies": [
				{"pos": Vector2(640, 700), "heavy": false, "patrol": 90.0},
				{"pos": Vector2(1080, 390), "heavy": false, "patrol": 100.0},
				{"pos": Vector2(1280, 700), "heavy": true, "patrol": 100.0},
				{"pos": Vector2(1520, 520), "heavy": false, "patrol": 80.0},
				{"pos": Vector2(1980, 700), "heavy": true, "patrol": 110.0},
			],
			"pickups": [
				{"pos": Vector2(960, 720), "ammo": 30},
				{"pos": Vector2(1820, 720), "ammo": 30},
			]
		},

		# Sector 05: Core Command (Final stronghold, 6 tactical operatives)
		{
			"name": "SECTOR 05 // CORE COMMAND",
			"size": Vector2(2600, 880),
			"player_spawn": Vector2(110, 700),
			"solids": [
				{"rect": Rect2(0, 760, 2600, 120), "type": "floor"},
				{"rect": Rect2(-40, 0, 40, 880), "type": "wall"},
				{"rect": Rect2(2600, 0, 40, 880), "type": "wall"},
				{"rect": Rect2(0, -40, 2600, 40), "type": "wall"},
				{"rect": Rect2(260, 696, 64, 64), "type": "crate"},
				{"rect": Rect2(440, 590, 240, 24), "type": "platform"},
				{"rect": Rect2(560, 526, 64, 64), "type": "crate"},
				{"rect": Rect2(780, 650, 54, 110), "type": "barrier"},
				{"rect": Rect2(920, 440, 280, 24), "type": "platform"},
				{"rect": Rect2(1020, 376, 64, 64), "type": "crate"},
				{"rect": Rect2(1140, 696, 64, 64), "type": "crate"},
				{"rect": Rect2(1380, 580, 280, 24), "type": "platform"},
				{"rect": Rect2(1500, 516, 64, 64), "type": "crate"},
				{"rect": Rect2(1740, 650, 54, 110), "type": "barrier"},
				{"rect": Rect2(1900, 430, 300, 24), "type": "platform"},
				{"rect": Rect2(2020, 366, 64, 64), "type": "crate"},
				{"rect": Rect2(2160, 696, 64, 64), "type": "crate"},
				{"rect": Rect2(2360, 650, 54, 110), "type": "barrier"},
			],
			"lights": [
				{"pos": Vector2(360, 160), "color": Color(0.0, 0.9, 1.0), "energy": 1.6, "scale": 5.8},
				{"pos": Vector2(1040, 150), "color": Color(0.75, 0.1, 1.0), "energy": 1.7, "scale": 6.0},
				{"pos": Vector2(1680, 150), "color": Color(0.0, 0.9, 1.0), "energy": 1.7, "scale": 6.0},
				{"pos": Vector2(2280, 160), "color": Color(1.0, 0.2, 0.2), "energy": 1.7, "scale": 6.0},
			],
			"enemies": [
				{"pos": Vector2(620, 720), "heavy": false, "patrol": 90.0},
				{"pos": Vector2(1040, 400), "heavy": false, "patrol": 95.0},
				{"pos": Vector2(1280, 720), "heavy": true, "patrol": 100.0},
				{"pos": Vector2(1540, 540), "heavy": false, "patrol": 90.0},
				{"pos": Vector2(2040, 390), "heavy": true, "patrol": 100.0},
				{"pos": Vector2(2260, 720), "heavy": true, "patrol": 110.0},
			],
			"pickups": [
				{"pos": Vector2(980, 740), "ammo": 30},
				{"pos": Vector2(1640, 740), "ammo": 30},
				{"pos": Vector2(2040, 740), "ammo": 30},
			]
		}
	]
	return levels[clampi(index, 0, levels.size() - 1)]
