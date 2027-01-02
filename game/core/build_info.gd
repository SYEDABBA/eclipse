extends RefCounted
## Single source of truth for build identity. Bumped for every shipped build.

const PROJECT := "ECLIPSE: The Last Reality"
const VERSION := "0.4.0"
const BUILD := 5
const CODENAME := "True North"
const MILESTONE := "Day 2 - hero facing fix, controller self-test in CI"
const REPO := "https://github.com/SYEDABBA/eclipse"

static func label() -> String:
	return "%s  v%s (build %d) - %s" % [PROJECT, VERSION, BUILD, CODENAME]
