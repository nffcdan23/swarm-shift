extends Node
## Screenshot tour. Drives the real game through every screen and saves a PNG
## of each, so a visual change can be reviewed without playing through by hand.
##
##   godot --path . --resolution 540x1170 -- --shots=/absolute/output/folder
##   ... --shots=/folder --only=run        only shots whose name contains "run"
##
## Needs a window (not --headless): it captures what is actually rendered.
## Uses the in-memory profile, so it never touches a real save.

const DT := 1.0 / 30.0

var _dir := ""
var _only := ""
var _main: Node
var _count := 0


func _ready() -> void:
	_dir = App.cli_text("shots", "user://shots")
	_only = App.cli_text("only")
	_main = get_parent()
	DirAccess.make_dir_recursive_absolute(_dir)
	await _run()
	print("Shot tour: %d screenshots in %s" % [_count, _dir])
	get_tree().quit()


## Research, mastery, evolutions and skins, on a profile well into the game.
func _progression(menu: MenuShell) -> void:
	App.account.add_xp(140000, "tour")
	App.economy.grant(Economy.CREDITS, 90000, "tour")
	for id: String in ["m_damage", "m_hp", "m_credits", "r_evo_lab", "r_flex_rack", "d_glass", "d_bulwark", "r_railgun"]:
		App.meta.buy_many(id, 3)
	App.meta.select_doctrine("d_glass")
	App.save.section("mastery")["pulse"] = {"xp": 1500, "kills": 18400, "damage": 2400000.0, "runs": 38}
	App.save.section("mastery")["mine"] = {"xp": 420, "kills": 5200, "damage": 900000.0, "runs": 11}
	App.save.section("mastery")["orbit"] = {"xp": 90, "kills": 800, "damage": 90000.0, "runs": 3}
	App.mastery.unlock_evolution("pulse", "repeater")
	App.arsenal.unlock(ArsenalService.SKINS, "inferno")
	App.arsenal.select_skin("inferno")
	menu.set_active(true)
	await _wait(3.6)
	await _shot("06_progress_home")
	menu.show_tab("upgrades")
	var research := menu.screen("upgrades") as UpgradesScreen
	for category: String in App.meta.categories():
		research.show_branch(category)
		await _wait(0.5)
		await _shot("06_progress_research_%s" % category)
	menu.show_tab("arsenal")
	var arsenal := menu.screen("arsenal") as ArsenalScreen
	arsenal._tabs.select(1)
	arsenal.refresh()
	await _wait(0.5)
	await _shot("06_progress_arsenal_weapons")
	var modal := WeaponModal.new(menu, "pulse")
	menu.open_dialog(modal)
	await _wait(0.8)
	await _shot("06_progress_weapon_modal")
	modal.close()
	await _wait(0.4)
	arsenal._tabs.select(2)
	arsenal.refresh()
	await _wait(0.8)
	await _shot("06_progress_arsenal_skins")
	# The earned skins at the bottom carry the longest goal texts.
	for scroller in arsenal.find_children("*", "ScrollContainer", true, false):
		(scroller as ScrollContainer).scroll_vertical = 100000
	await _wait(0.5)
	await _shot("06_progress_arsenal_skins_goals")
	# Every skin at lobby size, one after another.
	for id: String in App.data.skins():
		App.save.section("loadout")["skin"] = id
		App.arsenal.grant(ArsenalService.SKINS, id, "tour")
		menu.show_tab("home", true)
		await _wait(0.5)
		await _shot("07_progress_skin_%s" % id)
	App.arsenal.select_skin("default")


func _wait(seconds: float) -> void:
	await get_tree().create_timer(seconds).timeout


func _shot(shot_name: String) -> void:
	if not _only.is_empty() and not shot_name.contains(_only):
		return
	await RenderingServer.frame_post_draw
	var image := get_viewport().get_texture().get_image()
	image.save_png("%s/%s.png" % [_dir, shot_name])
	_count += 1


func _wants(group: String) -> bool:
	return _only.is_empty() or group.contains(_only) or _only.contains(group)


func _run() -> void:
	var menu: MenuShell = _main.menu
	await _wait(1.0)
	if _wants("menu"):
		await _shot("01_menu_home_new_player")

		# A profile part-way through, so every state of every screen is visible.
		App.account.add_xp(2600, "tour")
		App.economy.grant(Economy.CREDITS, 3200, "tour")
		App.economy.grant(Economy.CRYSTALS, 140, "tour")
		App.meta.buy("m_damage")
		App.meta.buy("m_damage")
		App.meta.buy("m_hp")
		App.arsenal.unlock(ArsenalService.WEAPONS, "chain")
		App.campaign.record_run(CampaignService.MODE_SECTOR, 1, true, 312.0)
		App.campaign.record_run(CampaignService.MODE_SECTOR, 2, true, 298.0)
		App.campaign.record_run(CampaignService.MODE_SECTOR, 3, true, 305.0)
		App.stats.add("kills", 4200.0)
		App.stats.add("runs", 9.0)
		App.missions.apply_run({"kills": 620, "time": 310, "bosses": 1, "level_ups": 24, "level": 25, "damage": 61000, "credits": 340, "elites": 4, "runs": 1})
		menu.set_active(true)
		# Let the "Player Level" toasts from the grants above clear first.
		await _wait(3.6)
		await _shot("02_menu_home")
		# A later sector: its mutator is named before the run is started.
		App.campaign.select(4)
		menu.refresh_current()
		await _wait(0.4)
		await _shot("02_menu_home_sector_4")
		App.campaign.select(1)
		for tab: String in ["upgrades", "arsenal", "missions", "shop"]:
			menu.show_tab(tab)
			await _wait(0.6)
			await _shot("03_menu_%s" % tab)
		# App Store Connect's in-app purchase review screenshot: the shop as a
		# player sees it (take it at 645x1398 or larger).
		ShopScreen.show_dev_note = false
		menu.screen("shop").refresh()
		await _wait(0.4)
		await _shot("03_menu_shop_review")
		ShopScreen.show_dev_note = true
		menu.show_tab("upgrades")
		var upgrades := menu.screen("upgrades") as UpgradesScreen
		upgrades._quantity.select(1)
		upgrades._on_quantity(1)
		await _wait(0.5)
		await _shot("03_menu_upgrades_x5")
		upgrades._quantity.select(0)
		upgrades._on_quantity(0)
		(menu.screen("missions") as MissionsScreen).show_achievements()
		menu.show_tab("missions")
		await _wait(0.6)
		await _shot("04_menu_achievements")
		menu.show_tab("home")
		await _wait(0.3)
		for entry: Array in [["settings", SettingsModal.new(menu)], ["licences", LicencesModal.new()], ["profile", ProfileModal.new()], ["daily", DailyRewardModal.new(menu)]]:
			var dialog: Modal = entry[1]
			menu.open_dialog(dialog)
			await _wait(0.7)
			await _shot("05_dialog_%s" % str(entry[0]))
			dialog.close()
			await _wait(0.4)

	if _wants("retention"):
		# Threat and challenges on a profile part-way through the campaign.
		App.account.add_xp(60000, "tour")
		for tier in range(1, 13):
			App.campaign.record_run(CampaignService.MODE_SECTOR, tier, true, 300.0)
		for level in range(1, 4):
			App.campaign.record_run(CampaignService.MODE_SECTOR, 6, true, 300.0, level)
		App.campaign.select(6)
		App.campaign.select_threat(4)
		menu.set_active(true)
		menu.show_tab("home")
		var home := menu.screen("home") as HomeScreen
		home._on_mode_changed(HomeScreen.VIEW_SECTORS)
		await _wait(3.6)
		await _shot("06_retention_lobby_threat")
		home._mode.select(HomeScreen.VIEW_CHALLENGES)
		App.challenges.select(ChallengeService.DAILY)
		home._on_mode_changed(HomeScreen.VIEW_CHALLENGES)
		await _wait(0.5)
		await _shot("06_retention_daily_challenge")
		App.challenges.select(ChallengeService.WEEKLY)
		home.refresh()
		await _wait(0.5)
		await _shot("06_retention_weekly_challenge")
		home._mode.select(HomeScreen.VIEW_SECTORS)
		home._on_mode_changed(HomeScreen.VIEW_SECTORS)
		# A Threat 4 first clear on the results screen.
		var result := {
			"run_id": "tour-threat", "mode": CampaignService.MODE_SECTOR, "tier": 6, "effective_tier": 6.0, "core": "vanguard",
			"time": 334.0, "kills": 2610, "elites": 5, "bosses": 1, "level": 27, "level_ups": 26, "damage": 210000.0,
			"credits_picked": 720, "credit_gain": 1.0, "cleared": true, "died": false, "abandoned": false,
			"synergies": [], "revives": 0, "weapons": {"pulse": 5, "laser": 4}, "passives": {}, "augments": [],
			"damage_by_source": {"pulse": 140000.0, "laser": 70000.0}, "cycle": 0, "threat": 4, "challenge_kind": "", "challenge_id": "",
		}
		var screen := ResultsScreen.new(result, RunLedger.settle(App, result))
		menu.add_child(screen)
		# Part-way through the count: every card on screen, no buttons yet.
		await _wait(2.6)
		await _shot("06_retention_results_counting")
		screen.skip()
		# The buttons fade in over 0.8 s.
		await _wait(1.1)
		await _shot("06_retention_results_threat")
		screen.queue_free()
		await _wait(0.3)
		# A cleared Daily Challenge (its headline once pushed the screen sideways).
		var daily := App.challenges.challenge(ChallengeService.DAILY)
		var daily_result := result.duplicate(true)
		daily_result.merge({"run_id": "tour-daily", "mode": CampaignService.MODE_CHALLENGE, "tier": int(daily.tier), "threat": 0,
			"challenge_kind": ChallengeService.DAILY, "challenge_id": str(daily.id)}, true)
		screen = ResultsScreen.new(daily_result, RunLedger.settle(App, daily_result))
		menu.add_child(screen)
		await _wait(0.4)
		screen.skip()
		await _wait(1.1)
		await _shot("06_retention_results_daily")
		screen.queue_free()
		await _wait(0.3)
		# Back in the lobby after that clear: its best result once pushed the
		# whole lobby to the right. Then the weapon swap.
		App.challenges.select(ChallengeService.DAILY)
		home._mode.select(HomeScreen.VIEW_CHALLENGES)
		home._on_mode_changed(HomeScreen.VIEW_CHALLENGES)
		await _wait(0.5)
		await _shot("06_retention_challenge_cleared")
		for weapon_id: String in ["scatter", "orbit", "missile", "railgun"]:
			App.arsenal.grant(ArsenalService.WEAPONS, weapon_id, "tour")
		home._open_swap()
		await _wait(0.7)
		await _shot("06_retention_challenge_swap")
		var swap_options := App.challenges.swap_options(ChallengeService.DAILY, 0)
		if not swap_options.is_empty():
			App.challenges.swap(ChallengeService.DAILY, 0, swap_options[0])
		for dialog in menu.find_children("*", "ChallengeSwapModal", true, false):
			(dialog as Modal).close()
		await _wait(0.6)
		await _shot("06_retention_challenge_swapped")
		App.challenges.unswap(ChallengeService.DAILY)
		home._mode.select(HomeScreen.VIEW_SECTORS)
		home._on_mode_changed(HomeScreen.VIEW_SECTORS)

	if _wants("progress"):
		await _progression(menu)
	if _wants("evolved"):
		await _evolutions()
	if _wants("sector"):
		await _sector_three()
	if _wants("bosses"):
		await _boss_gallery()
	if _wants("combat"):
		await _combat_readability()
	if not (_wants("run") or _wants("boss") or _wants("levelup") or _wants("results") or _wants("pause")):
		return
	App.cli["autoplay"] = "1"
	App.cli["seed"] = "4"
	App.campaign.select(1)
	_main.start_run(CampaignService.MODE_SECTOR)
	await _wait(1.2)
	var arena: Arena = _main.arena
	var hud: Hud = _main.hud
	arena.ad_revives_left = 0
	arena.free_revives_left = 0
	await _shot("10_run_start")

	await _advance(arena, 18.0)
	await _shot("11_run_early")
	await _advance(arena, 75.0)
	await _shot("12_run_one_minute")

	# Level-up choice, shown as a player would see it.
	var bot := arena.autopilot
	arena.autopilot = null
	arena.add_xp(arena.xp_needed + 1.0)
	await _wait(1.3)
	await _shot("13_levelup")
	if arena.state == Arena.State.CHOOSING:
		arena.choose(0)
	arena.autopilot = bot
	await _wait(0.3)

	await _advance(arena, 170.0)
	await _shot("14_run_mid")
	hud.open_pause()
	await _wait(0.8)
	await _shot("15_pause")
	hud._pause._show_confirm()
	await _wait(0.4)
	await _shot("15_pause_end_run")
	hud.handle_back()
	await _wait(0.2)
	hud.handle_back()
	await _wait(0.4)

	# A late-run build of four weapons, seven passives and eight augments: its
	# strip once pushed the level-up screen off to the right. Shown on an Elite
	# Cache and on the pause screen.
	if _wants("levelup") or _wants("pause"):
		for weapon_id: String in ["scatter", "orbit", "nova"]:
			if arena.build.weapon_order.size() < 4 and not arena.build.weapons.has(weapon_id):
				arena.grant_weapon(weapon_id, 5)
		for entry: Array in [["amplifier", 5], ["plating", 1], ["multishot", 2], ["lethality", 5], ["fortune", 1], ["expander", 2], ["nanobots", 3]]:
			arena.build.set_passive(str(entry[0]), int(entry[1]))
		for augment_id: String in ["reactive", "volatile", "storm_crit", "shatter", "barrage", "split_rounds", "phase_shift", "siphon"]:
			arena.build.add_augment(augment_id)
		arena.autopilot = null
		arena.add_xp(arena.xp_needed + 1.0)
		await _wait(0.6)
		hud._levelup.present(arena.current_offers, true)
		await _wait(1.0)
		await _shot("13_levelup_big_build")
		if arena.state == Arena.State.CHOOSING:
			arena.choose(0)
		await _wait(0.3)
		hud.open_pause()
		await _wait(0.8)
		await _shot("15_pause_big_build")
		hud.handle_back()
		await _wait(0.4)
		arena.autopilot = bot

	await _advance(arena, 250.0)
	await _shot("16_run_late")

	# Every weapon at once (ignoring the slot limit) to review their visuals.
	for weapon_id: String in App.data.weapon_defs():
		arena.grant_weapon(weapon_id, 4)
	await _advance(arena, arena.time + 7.0)
	await _shot("16_all_weapons")
	await _advance(arena, arena.time + 2.5)
	await _shot("16_all_weapons_b")

	arena.player.hp = arena.player.max_hp
	arena.director.timeline_time = maxf(arena.director.timeline_time, arena.director.boss_time() - 7.0)
	await _wait(1.6)
	await _shot("17_boss_warning")
	await _advance(arena, arena.time + 9.0)
	arena.player.hp = arena.player.max_hp
	await _shot("18_boss_fight")
	await _advance(arena, arena.time + 6.0)
	arena.player.hp = arena.player.max_hp
	await _shot("19_boss_attack")

	arena.autopilot = null
	arena.player.invulnerable_for = 0.0
	arena.player.take_hit(1000000.0, arena.player.x, arena.player.y)
	await _wait(0.5)
	await _shot("20_death")
	await _wait(3.2)
	await _shot("21_results_collecting")
	await _wait(6.0)
	await _shot("21_results")


## Sector 3 adds Weavers, Mortars, Bombers and bombardments: show them.
func _sector_three() -> void:
	App.cli["autoplay"] = "1"
	App.cli["seed"] = "9"
	App.campaign.record_run(CampaignService.MODE_SECTOR, 1, true, 312.0)
	App.campaign.record_run(CampaignService.MODE_SECTOR, 2, true, 298.0)
	App.campaign.select(3)
	_main.start_run(CampaignService.MODE_SECTOR)
	await _wait(1.2)
	var arena: Arena = _main.arena
	for weapon_id: String in ["pulse", "orbit", "nova"]:
		arena.grant_weapon(weapon_id, 3)
	await _advance(arena, 4.0)
	await _shot("30_sector_3_start")
	await _advance(arena, 141.5)
	await _shot("31_sector_3_bombardment")
	await _advance(arena, 150.0)
	await _shot("32_sector_3_mid")
	await _advance(arena, 205.0)
	await _shot("33_sector_3_mortars")
	await _advance(arena, 264.5)
	await _shot("34_sector_3_bombers")
	_main._teardown_run()
	_main.menu.set_active(true)
	await _wait(0.5)
	App.campaign.select(1)


## Every sector's boss mid-fight, plus the lobby card that names it.
func _boss_gallery() -> void:
	App.cli["autoplay"] = "1"
	for tier in range(1, App.campaign.sector_count() + 1):
		App.campaign.record_run(CampaignService.MODE_SECTOR, tier, true, 300.0)
	App.campaign.select(8)
	_main.menu.set_active(true)
	await _wait(0.8)
	await _shot("40_bosses_lobby_sector_8")
	for tier in range(1, App.campaign.sector_count() + 1):
		App.cli["seed"] = str(tier)
		App.campaign.select(tier)
		_main.start_run(CampaignService.MODE_SECTOR)
		await _wait(0.6)
		var arena: Arena = _main.arena
		for weapon_id: String in ["pulse", "orbit"]:
			arena.grant_weapon(weapon_id, 3)
		arena.player.invulnerable_for = 1000.0
		arena.director.timeline_time = arena.director.boss_time() - 0.3
		await _advance(arena, arena.time + 7.5)
		arena.player.invulnerable_for = 1000.0
		await _shot("41_bosses_%02d_%s" % [tier, arena.boss.boss_id])
		_main._teardown_run()
		_main.menu.set_active(true)
		await _wait(0.2)
	App.campaign.select(1)


## Readability under load: enemy fire through a crowd and explosions, then the
## Prism Lance and Plasma Mines working a swarm.
## Evolved weapons at work, each in a different skin, and the card that offers them.
func _evolutions() -> void:
	App.economy.grant(Economy.CREDITS, 900000, "tour")
	App.account.add_xp(900000, "tour")
	App.meta.buy("r_evo_lab")
	App.save.section("mastery")["pulse"] = {"xp": 4000}
	App.mastery.unlock_evolution("pulse", "repeater")
	App.mastery.unlock_evolution("pulse", "breach")
	var shots: Array[Array] = [
		["void", "pulse", "breach"], ["solar", "laser", "sweep"], ["quantum", "chain", "conductor"], ["inferno", "mine", "stasis"],
		["glacier", "nova", "permafrost"], ["paragon", "orbit", "ripper"], ["default", "railgun", ""], ["overseer", "nanite", ""],
		["ember", "singularity", "supernova"], ["rose", "missile", "hive"], ["amethyst", "laser", "rail"],
	]
	for entry: Array in shots:
		App.save.section("loadout")["skin"] = str(entry[0])
		App.arsenal.grant(ArsenalService.SKINS, str(entry[0]), "tour")
		App.cli["seed"] = "21"
		App.campaign.select(1)
		_main.start_run(CampaignService.MODE_SECTOR)
		await _wait(1.2)
		var arena: Arena = _main.arena
		arena.autopilot = null
		arena.director.paused = true
		arena.player.invulnerable_for = 1000.0
		var weapon_id := str(entry[1])
		arena.grant_weapon(weapon_id, 5)
		if not str(entry[2]).is_empty():
			arena.evolve_weapon(weapon_id, str(entry[2]))
		arena.player.xp_gain = 0.0
		var hud: Hud = _main.hud
		var types := ["swarmer", "swarmer", "swarmer", "brute", "splitter"]
		for k in 180:
			var angle := arena.rng.randf() * TAU
			var dist := arena.rng.randf_range(170.0, 620.0)
			arena.enemies.spawn(arena.enemies.type_of(types[k % types.size()]), arena.player.x + cos(angle) * dist, arena.player.y + sin(angle) * dist)
		arena.enemies.spawn(arena.enemies.type_of("tank"), arena.player.x + 300.0, arena.player.y - 280.0)
		for s in 110:
			arena.move_input = Vector2(cos(float(s) * 0.05), sin(float(s) * 0.05)) * 0.7
			arena.step(DT)
			if weapon_id == "laser" and s >= 50 and arena.weapon_node("laser").is_firing():
				break
			if arena.enemies.count < 90:
				for k in 40:
					var angle := arena.rng.randf() * TAU
					arena.enemies.spawn(arena.enemies.type_of("swarmer"), arena.player.x + cos(angle) * 380.0, arena.player.y + sin(angle) * 380.0)
		for k in 6:
			await get_tree().process_frame
		await _shot("08_evolved_%s_%s" % [str(entry[0]), str(entry[2]) if not str(entry[2]).is_empty() else weapon_id])
		_main._teardown_run()
		await _wait(0.3)

	# The choice itself: both paths side by side on the level-up screen.
	App.save.section("loadout")["skin"] = "default"
	_main.start_run(CampaignService.MODE_SECTOR)
	await _wait(1.2)
	var arena: Arena = _main.arena
	arena.autopilot = null
	arena.director.paused = true
	arena.grant_weapon("pulse", 5)
	arena.add_xp(arena.xp_needed + 1.0)
	await _wait(1.3)
	await _shot("08_evolved_choice_card")
	if arena.state == Arena.State.CHOOSING:
		arena.choose(0)
	await _wait(1.0)
	await _shot("08_evolved_banner")
	# Priority Signal: four cards must still fit, with the buttons below them.
	arena.config.base_mods["run.extra_choices"] = 1.0
	arena.build.recompute()
	arena.add_xp(arena.xp_needed + 1.0)
	await _wait(1.3)
	await _shot("08_evolved_four_cards")
	if arena.state == Arena.State.CHOOSING:
		arena.choose(0)
	_main._teardown_run()
	await _wait(0.3)


func _combat_readability() -> void:
	App.cli["seed"] = "12"
	App.campaign.select(1)
	_main.start_run(CampaignService.MODE_SECTOR)
	await _wait(1.2)
	var arena: Arena = _main.arena
	arena.autopilot = null
	arena.director.paused = true
	arena.player.invulnerable_for = 1000.0
	for weapon_id: String in ["pulse", "scatter", "missile"]:
		arena.grant_weapon(weapon_id, 5)
	arena.build.add_augment("volatile")
	arena.refresh_build()
	var types := ["swarmer", "brute", "shooter", "swarmer", "splitter"]
	for k in 320:
		var angle := arena.rng.randf() * TAU
		var dist := arena.rng.randf_range(120.0, 640.0)
		arena.enemies.spawn(arena.enemies.type_of(types[k % types.size()]), arena.player.x + cos(angle) * dist, arena.player.y + sin(angle) * dist)
	var src := arena.combat.source("tour")
	for s in 24:
		for k in 2:
			var angle := arena.rng.randf() * TAU
			arena.bullets.spawn(arena.player.x + cos(angle) * 420.0, arena.player.y + sin(angle) * 420.0, -cos(angle) * 250.0, -sin(angle) * 250.0, 1.0)
		if s % 6 == 0:
			arena.combat.blast(arena.player.x + arena.rng.randf_range(-260.0, 260.0), arena.player.y + arena.rng.randf_range(-260.0, 260.0), 130.0, 1.0e6, src, Color.WHITE)
		arena.step(DT)
	for k in 6:
		await get_tree().process_frame
	await _shot("35_combat_enemy_fire_in_a_crowd")
	_main._teardown_run()
	await _wait(0.3)
	_main.start_run(CampaignService.MODE_SECTOR)
	await _wait(1.2)
	arena = _main.arena
	arena.autopilot = null
	arena.director.paused = true
	arena.player.invulnerable_for = 1000.0
	arena.grant_weapon("laser", 5)
	arena.grant_weapon("mine", 5)
	# After the grants, which recompute the player's stats: no level-up screens.
	arena.player.xp_gain = 0.0
	for k in 260:
		var angle := arena.rng.randf() * TAU
		var dist := arena.rng.randf_range(160.0, 600.0)
		arena.enemies.spawn(arena.enemies.type_of("swarmer" if k % 4 else "brute"), arena.player.x + cos(angle) * dist, arena.player.y + sin(angle) * dist)
	for s in 120:
		arena.move_input = Vector2(cos(float(s) * 0.05), sin(float(s) * 0.05)) * 0.6
		arena.step(DT)
		if arena.weapon_node("laser").is_firing() and s > 40:
			break
	for k in 4:
		await get_tree().process_frame
	await _shot("36_combat_lance_and_mines")
	# The longest synergy text, then a banner under the boss bar. A bot at the
	# wheel stops a lost window focus from pausing the run mid-capture.
	arena.autopilot = Autopilot.new()
	arena.autopilot.setup(arena, 0.7, 12)
	var hud: Hud = _main.hud
	hud._banners.notify_synergy("ABSOLUTE ZERO", GameData.text(App.data.synergies().get("zero_shatter", {}), "desc", "Chilled enemies take a further +75% damage and shatter into more shards."))
	# It may have to wait for the sector title to finish.
	for k in 80:
		if hud._banners.current_title() == "ABSOLUTE ZERO":
			break
		await _wait(0.05)
	await _wait(0.5)
	await _shot("37_combat_synergy_banner")
	await _wait(2.6)
	hud._on_boss_appeared("THE OVERSEER")
	hud._banners.notify("WARNING  THE OVERSEER", "", "boss")
	await _wait(0.7)
	await _shot("38_combat_banner_under_boss_bar")
	arena.move_input = Vector2.ZERO
	_main._teardown_run()
	_main.menu.set_active(true)
	await _wait(0.5)


## Runs the simulation flat out until `target` seconds of run time, then lets a
## few real frames render so effects are mid-flight in the capture.
func _advance(arena: Arena, target: float) -> void:
	var guard := 0
	while arena.time < target and arena.state != Arena.State.ENDED and guard < 40000:
		if arena.state == Arena.State.PLAYING:
			# Keep the bot alive: the tour ends the run itself, on cue.
			arena.player.hp = maxf(arena.player.hp, arena.player.max_hp * 0.6)
			arena.step(DT)
		else:
			await get_tree().process_frame
		guard += 1
		if guard % 240 == 0:
			await get_tree().process_frame
	await _wait(0.5)
