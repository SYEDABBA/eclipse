extends RefCounted
## Single source of truth for build identity. Bumped for every shipped build.

const PROJECT := "ECLIPSE: The Last Reality"
const VERSION := "0.3.0"
const BUILD := 3
const CODENAME := "First Body"
const MILESTONE := "Day 2 - rigged hero with locomotion animation state machine"
const REPO := "https://github.com/SYEDABBA/eclipse"

static func label() -> String:
	return "%s  v%s (build %d) - %s" % [PROJECT, VERSION, BUILD, CODENAME]
