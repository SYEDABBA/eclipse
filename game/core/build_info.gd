extends RefCounted
## Single source of truth for build identity. Bumped for every shipped build.

const PROJECT := "ECLIPSE: The Last Reality"
const VERSION := "0.2.0"
const BUILD := 2
const CODENAME := "Watchtower"
const MILESTONE := "Day 1 - camera collision proxies, performance instrumentation"
const REPO := "https://github.com/SYEDABBA/eclipse"

static func label() -> String:
	return "%s  v%s (build %d) - %s" % [PROJECT, VERSION, BUILD, CODENAME]
