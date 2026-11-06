class_name ChallengeSwapModal
extends Modal
## Trade one of the selected challenge's weapons for one the player owns. One
## swap per challenge: picking again replaces it, and RESET puts the set
## loadout back. The reward stays the same. See ChallengeService.swap().

var _kind := ""
var _slot := 0
var _content: VBoxContainer


func _init(kind: String) -> void:
	_kind = kind
	heading = "SWAP A WEAPON"
	accent = Palette.AMBER
	card_width = 660.0


func _build(into: VBoxContainer) -> void:
	_content = UiKit.vbox(10)
	into.add_child(_content)
	var c := App.challenges.challenge(_kind)
	# Start on the weapon already swapped, if there is one.
	var weapons: Array = c.weapons
	var set_weapons: Array = c.set_weapons
	for k in weapons.size():
		if weapons[k] != set_weapons[k]:
			_slot = k
	_fill()


func _fill() -> void:
	for child in _content.get_children():
		child.queue_free()
	var challenges := App.challenges
	var c := challenges.challenge(_kind)
	var set_weapons: Array = c.set_weapons
	_content.add_child(UiKit.paragraph("Trade one of this challenge's weapons for one you own. The reward stays the same.",
		UiTheme.SMALL, Palette.MUTED))
	if set_weapons.size() > 1:
		_content.add_child(UiKit.caption("REPLACE", UiTheme.TINY, Palette.DIM.lightened(0.3)))
		var names: PackedStringArray = []
		for weapon_id: String in set_weapons:
			names.append(_name(weapon_id))
		var which := SegmentedControl.make(names, _slot, UiTheme.TINY)
		which.changed.connect(func(index: int) -> void:
			_slot = index
			_fill())
		_content.add_child(which)
	else:
		_content.add_child(UiKit.caption("REPLACE %s WITH" % _name(str(set_weapons[0])), UiTheme.TINY, Palette.DIM.lightened(0.3)))
	var options := challenges.swap_options(_kind, _slot)
	var current: Array = c.weapons
	if options.is_empty():
		_content.add_child(UiKit.paragraph("You do not own another weapon that can take this slot yet. Unlock more in the Arsenal.",
			UiTheme.SMALL, Palette.MUTED))
	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 10)
	grid.add_theme_constant_override("v_separation", 10)
	for weapon_id in options:
		var def := App.data.weapon(weapon_id)
		var chosen: bool = current[_slot] == weapon_id
		var button := NeonButton.make(_name(weapon_id), NeonButton.Kind.PRIMARY if chosen else NeonButton.Kind.SECONDARY,
			GameData.color(def, "color", Palette.CYAN), GameData.text(def, "icon", "star"), 72.0, UiTheme.TINY)
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.side_padding = 8.0
		button.pressed.connect(_pick.bind(weapon_id))
		grid.add_child(button)
	_content.add_child(grid)
	if bool(c.swapped):
		var reset := NeonButton.make("RESET TO %s" % _set_name(set_weapons),
			NeonButton.Kind.GHOST, Palette.MUTED, "reroll", 64.0, UiTheme.TINY)
		reset.pressed.connect(func() -> void:
			App.challenges.unswap(_kind)
			close())
		_content.add_child(reset)


func _pick(weapon_id: String) -> void:
	if App.challenges.swap(_kind, _slot, weapon_id):
		App.haptics.light()
		close()


func _name(weapon_id: String) -> String:
	return GameData.text(App.data.weapon(weapon_id), "name", weapon_id).to_upper()


func _set_name(set_weapons: Array) -> String:
	var names: PackedStringArray = []
	for weapon_id: String in set_weapons:
		names.append(_name(weapon_id))
	return " AND ".join(names)
