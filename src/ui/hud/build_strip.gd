class_name BuildStrip
extends VBoxContainer
## Compact read-out of the current build, shown on the level-up and pause
## screens so a choice can be made with the whole build in view.
##
## Three labelled sections, top to bottom: WEAPONS, PASSIVES, AUGMENTS. Within
## a section the rarest come first (legendary, epic, rare, common), and items
## of the same rarity keep the order they were taken in. A section with nothing
## in it is left out.
## Weapons wear their own colour, passives are plain, augments wear their
## rarity's colour, as on the cards that offer them.
##
## Each section's chips flow: they fill a row as wide as the screen the strip
## sits on, centred, then carry on in the next row down. Nothing here can be
## wider than one chip, so a big build never widens (and so never shifts) the
## screen around it. Until November 2026 each group was one fixed row, and a
## late-run build pushed the level-up screen off to the right.

const WEAPONS := "weapons"
const PASSIVES := "passives"
const AUGMENTS := "augments"
const SECTIONS: Array[String] = [WEAPONS, PASSIVES, AUGMENTS]
const TITLES := {WEAPONS: "WEAPONS", PASSIVES: "PASSIVES", AUGMENTS: "AUGMENTS"}
## Rarities from rarest down. Anything else sorts after common.
const RARITY_ORDER: Array[String] = ["legendary", "epic", "rare", "common"]

## Each shown section's chip flow, by section id.
var flows: Dictionary = {}


static func make(arena: Arena) -> BuildStrip:
	var strip := BuildStrip.new()
	strip.add_theme_constant_override("separation", 4)
	strip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.fill(arena)
	return strip


func fill(arena: Arena) -> void:
	for child in get_children():
		child.queue_free()
	flows.clear()
	var all := sections(arena)
	for section_id in SECTIONS:
		var items: Array = all[section_id]
		if items.is_empty():
			continue
		if not flows.is_empty():
			add_child(UiKit.gap(6))
		add_child(UiKit.caption(str(TITLES[section_id]), UiTheme.TINY, Palette.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
		var flow := HFlowContainer.new()
		flow.alignment = FlowContainer.ALIGNMENT_CENTER
		flow.add_theme_constant_override("h_separation", 10)
		flow.add_theme_constant_override("v_separation", 10)
		flow.mouse_filter = Control.MOUSE_FILTER_IGNORE
		for entry: Dictionary in items:
			flow.add_child(_chip(str(entry.icon), entry.color, int(entry.level), int(entry.max_level), bool(entry.evolved)))
		add_child(flow)
		flows[section_id] = flow


## The build by section: {WEAPONS: [...], PASSIVES: [...], AUGMENTS: [...]},
## each a list of {id, rarity, icon, color, level, max_level, evolved}, rarest
## first and in the order taken within a rarity.
static func sections(arena: Arena) -> Dictionary:
	var data := arena.data
	var build := arena.build
	var max_weapon := GameData.integer(data.weapons, "max_level", 5)

	var weapons: Array[Dictionary] = []
	for weapon_id in build.weapon_order:
		var def := data.weapon(weapon_id)
		weapons.append({"id": weapon_id, "rarity": GameData.text(def, "rarity", "rare"), "icon": GameData.text(def, "icon", "star"), "color": GameData.color(def, "color", Palette.CYAN),
			"level": build.weapon_level(weapon_id), "max_level": max_weapon, "evolved": build.evolved.has(weapon_id)})

	var passives: Array[Dictionary] = []
	for passive_id in build.passive_order:
		var def := GameData.dict(data.passives(), passive_id)
		passives.append({"id": passive_id, "rarity": GameData.text(def, "rarity", "common"), "icon": GameData.text(def, "icon", "star"), "color": Palette.TEXT,
			"level": build.passive_level(passive_id), "max_level": GameData.integer(def, "max_level", 5), "evolved": false})

	var augments: Array[Dictionary] = []
	for augment_id in build.augments:
		var def := GameData.dict(data.augments(), augment_id)
		var rarity_id := GameData.text(def, "rarity", "epic")
		var rarity := data.rarity(rarity_id)
		augments.append({"id": augment_id, "rarity": rarity_id, "icon": GameData.text(def, "icon", "star"), "color": GameData.color(rarity, "color", Palette.VIOLET),
			"level": 0, "max_level": 0, "evolved": false})

	return {WEAPONS: _by_rarity(weapons), PASSIVES: _by_rarity(passives), AUGMENTS: _by_rarity(augments)}


## Rarest first, keeping the order taken within a rarity.
static func _by_rarity(items: Array[Dictionary]) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for rarity_id in RARITY_ORDER:
		for item in items:
			if str(item.rarity) == rarity_id:
				out.append(item)
	for item in items:
		if not RARITY_ORDER.has(str(item.rarity)):
			out.append(item)
	return out


func _chip(icon_id: String, color: Color, level: int, max_level: int, evolved: bool = false) -> PanelContainer:
	var panel := PanelContainer.new()
	var maxed := max_level > 0 and level >= max_level
	var style := UiTheme.box(Palette.with_alpha(color, 0.1), Palette.with_alpha(Palette.GOLD if maxed else color, 0.75), 12, 2)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var box := UiKit.vbox(2)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(IconGlyph.make(icon_id, 40.0, color))
	if max_level > 0:
		var note := "EVO" if evolved else ("MAX" if maxed else str(level))
		box.add_child(UiKit.label(note, UiTheme.TINY, Palette.GOLD if maxed else Palette.MUTED, HORIZONTAL_ALIGNMENT_CENTER))
	panel.add_child(box)
	return panel
