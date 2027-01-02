extends RefCounted
## Single source of truth for build identity. Bumped for every shipped build.

const PROJECT := "ECLIPSE: The Last Reality"
const VERSION := "0.3.1"
const BUILD := 4
const CODENAME := "Understory"
const MILESTONE := "Day 2 - tree collision for the player, camera minimum distance"
const REPO := "https://github.com/SYEDABBA/eclipse"

static func label() -> String:
	return "%s  v%s (build %d) - %s" % [PROJECT, VERSION, BUILD, CODENAME]
