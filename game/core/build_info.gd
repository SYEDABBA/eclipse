extends RefCounted
## Single source of truth for build identity. Bumped for every shipped build.

const PROJECT := "ECLIPSE: The Last Reality"
const VERSION := "0.1.0"
const BUILD := 1
const CODENAME := "Threshold"
const MILESTONE := "Day 0 - pipeline, runtime skeleton, world foundation"
const REPO := "https://github.com/SYEDABBA/eclipse"

static func label() -> String:
	return "%s  v%s (build %d) - %s" % [PROJECT, VERSION, BUILD, CODENAME]
