extends Control
## The Comfort Bureau desk. Builds its UI in code (no art assets yet) and drives Game.sim.
## Flow per shift: intro -> files (approve/deny) -> Board directive -> summary. After day 7: ending.

## Palette lives in scripts/ui/skin.gd (GameSkin; backlog "Skin layer"); these names stay for the desk and tests.
const C_BG := GameSkin.BG
const C_INK := GameSkin.INK
const C_ACCENT := GameSkin.ACCENT
const C_GOOD := GameSkin.GOOD
const C_SMOG := GameSkin.SMOG
const C_CITATION := GameSkin.CITATION
const C_DENY := C_CITATION
const C_RECAP := GameSkin.RECAP  ## muted ink for the ending recap
const C_DEAD := GameSkin.DEAD  ## the stamp mark when an approval spends a citizen's last years
const RECAP_FONT := GameSkin.RECAP_FONT

## Layout: one outer margin (also the overlay card's padding), one gap between blocks, one
## inner padding for panels. Change these, not individual containers.
const MARGIN := 24
const GAP := 16
const WINDOW_CENTRE_X := 70.0  ## the wall window's centre, px right of the title line's centre
const CONCLUDED_RIGHT := 266.0  ## px from the screen's right edge to the concluded tag: between window and clock (room for ONE name)
const PAD := GameSkin.PAD
const STAMP_SIZE := Vector2(240, 72)
const STAMP_SIZE_THREE := 200.0  ## least width of each stamp when the forged one lies beside them
const STAMP_FONT := GameSkin.STAMP_FONT
## Named citizens' portraits: on their file card, and in the Glass after an approval.
const PORTRAIT_SIZE := Vector2(150, 180)
const PORTRAIT_SIZE_LARGE := Vector2(125, 150)  ## on the file at large text: the words need the width
const GLASS_PORTRAIT_SIZE := Vector2(150, 180)
## Height kept at the bottom of the Glass for the denied line (two lines of 15 px text plus padding).
const GLASS_DENIED_H := 56.0
const CONSEQUENCE_FONT := GameSkin.CONSEQUENCE_FONT  ## the consequence line; the largest size the 1280x720 one-line fit allows
const CITATION_H := 136.0  ## space always reserved under the stamps for the slip, so they never jump

## Feel timings (seconds), aliases of GameSkin (skin slice 2b-i). The sim is updated instantly; these only animate what you see.
const SLAM_TIME := GameSkin.SLAM_TIME
const SLAM_SCALE := GameSkin.SLAM_SCALE  ## the stamp mark's size as it starts to land (shrunk for words that would overflow the file)
const GHOST_HOLD := GameSkin.GHOST_HOLD  ## the mark springs back from its squash over this hold
## Stamp squash: the mark lands flattened (wider, shorter), then springs back to its shape during GHOST_HOLD.
## The width never exceeds the file (same clamp as the slam).
const SQUASH := GameSkin.SQUASH
## Screen shake when a stamp lands: the file area (card + ghost, under the mark) steps through these FIXED
## offsets, SHAKE_STEP seconds each, ending at rest. Fixed, not random (no random calls outside the sim's seeded rng).
## Only the file area moves; the stamp buttons, rules and Glass never do (their click areas stay put).
const SHAKE_OFFSETS: Array[Vector2] = GameSkin.SHAKE_OFFSETS
const SHAKE_STEP := GameSkin.SHAKE_STEP
const SHAKE_DEAD := GameSkin.SHAKE_DEAD  ## a stamp that spends a citizen's last years lands harder
const SHAKE_LIVING := GameSkin.SHAKE_LIVING
const PAUSE_MAX := GameSkin.PAUSE_MAX
const AGE_TIME := GameSkin.AGE_TIME
const CLOCK_ROLL := GameSkin.CLOCK_ROLL
const GHOST_TIME := GameSkin.GHOST_TIME
const SLIDE_DELAY := SLAM_TIME + GHOST_HOLD  # new file starts moving as the ghost leaves (later by _ghost_extra)
const LAST_BEAT := GameSkin.LAST_BEAT
const SLIDE_TIME := GameSkin.SLIDE_TIME
## Hover tilt: the file card leans TILT_DEG about its centre while the mouse is over it, and stands up when
## it leaves, a stamp lands or the run starts over. Fixed angle, no randomness. Only the card turns: the stamp
## buttons sit outside the file area, so their click areas never move.
const TILT_DEG := GameSkin.TILT_DEG
const TILT_TIME := GameSkin.TILT_TIME
const FILE_CLIP_REACH := GameSkin.FILE_CLIP_REACH
const LEGEND_FONT := GameSkin.LEGEND_FONT
const CONCLUDE_HOLD := GameSkin.CONCLUDE_HOLD  ## a pre-stamped file (her years already spent) rests on the desk this long, then moves on
const EMPTY_HOLD := 1.8  ## the desk stays, dead, this long after a Glass look took the clerk's last years
const TICK_TIME := SLAM_TIME + GHOST_HOLD + GHOST_TIME * 0.5  ## the years count down while the stamped file is still readable
const CLOCK_TICK_DROP := 14.0  ## px the clock's "+N CC" hangs below the title line, into the gap above the rules
const CLOCK_TICK_HOLD := 1.8  ## and how long it stays
const CLOCK_RELABEL_HOLD := 3.0  ## the old "Your account" stays this long under the new "Your own years"
const SUMMARY_EXTRA_H := 72.0  ## extra height of the end-of-shift card, for the clerk's own pay and costs
const FUSE_STEP_MAX := 0.1  ## one frame never burns more of a fuse than this (a browser tab that was hidden, a hitch)
const LATE_STAMP := 0.5  ## after a file stamped itself (its time ran out, or Fast-track), a stamp or an option meant for it is ignored this long
const YEARS_SEP := "   -   "  ## between Wellness and the years line on a file
## Recalibration on a shift's intro card: per changed label, a line strikes through the old word,
## then the new word types in. Rows play one after another.
const RECAL_START := GameSkin.RECAL_START
const RECAL_STRIKE := GameSkin.RECAL_STRIKE
const RECAL_TYPE_PER_CHAR := GameSkin.RECAL_TYPE_PER_CHAR
const SWAP_TYPE_MAX := 1.5  ## the reveal swap's type-in never takes longer (first-time player: Enter in ~2 s)
const RECAL_ROW_GAP := GameSkin.RECAL_ROW_GAP
## The intro/directive/summary card. Tall enough for the intro plus three recalibrated labels.
const OVERLAY_SIZE := Vector2(760, 440)
const DIRECTIVE_SLIP_H := 60.0  ## extra height of a directive card that repeats a slip: all its broken rules fit without scrolling
const EMBLEM_LINE_FONT := 28  ## the ending text's blank line under the title, where the image sits (~33 px); larger breaks the protected 1280x720 worst-case ending fit
const ROLL_MIN_H := 120.0  ## the ending card's roll call takes the room the ending text leaves, at least this
const ROLL_ROOM_LARGE := 160.0  ## at large text the words around a longer roll call leave it this much (title and ~5 rows)
const ROLL_FONT := GameSkin.ROLL_FONT
const OPENING_FONT := 26  ## the clerk's own death (roll_call.by_ending opening): the biggest words on its card, at either text size
const NAMED_FONT := GameSkin.NAMED_FONT
const ROLL_COLUMNS := 2  ## 2 since Ending polish (d): "Name of District 7  -  55.0 Years of Life taken  -  Dead" wrapped in 3
const ROLL_COLUMN_GAP := 40  ## px kept free right of every column but the last, so two names in a row never read as one
const ROLL_CELL_SPARE := 4.0  ## px a column keeps beyond its widest name: the engine rounds widths up
const ROLL_SCROLL_DELAY := GameSkin.ROLL_SCROLL_DELAY  ## a long roll call rolls up by itself like end credits, after this pause
const OVERLAY_BORDER := 3
const OVERLAY_CORNER := 8
const SKY_FADE_IN := GameSkin.SKY_FADE_IN  ## the ending card opens on its sky alone: it fades in over this many seconds,
const SKY_HOLD := GameSkin.SKY_HOLD  ## holds alone this long,
const SKY_SETTLE := GameSkin.SKY_SETTLE  ## then settles to its faint tint while the words fade in over this long
const SKY_REVEAL := SKY_FADE_IN + SKY_HOLD + SKY_SETTLE
const ROLL_SCROLL_PER_PX := GameSkin.ROLL_SCROLL_PER_PX  ## seconds per pixel of overflow (~1 s per row)
## The ending in sequence (slice 2c-i), on the sky's tween after it settles: the DEAD names one at a time with
## one soft beat each, then the living ("And {n} others"), the payoffs, Mira (flatline if she is dead), silence,
## then the ending title. Enter (or a click) skips it from the first frame, even while the sky is alone, so an
## early key never wipes the ending; the whole reveal stays <= REVEAL_MAX.
const REVEAL_DEAD_STEP := GameSkin.REVEAL_DEAD_STEP  ## seconds per dead name,
const REVEAL_DEAD_BUDGET := GameSkin.REVEAL_DEAD_BUDGET  ## shared out when there are many dead names
const REVEAL_OTHERS_HOLD := GameSkin.REVEAL_OTHERS_HOLD
const REVEAL_FADE := GameSkin.REVEAL_FADE
const REVEAL_SILENCE := GameSkin.REVEAL_SILENCE  ## after Mira, before the ending title
const REVEAL_MAX := GameSkin.REVEAL_MAX
const REVEAL_BPM := GameSkin.REVEAL_BPM  ## the soft beat under each dead name (one lub-dub, ~0.8 s)
const NEXT_TEXT := "Next shift  (Enter)"
const START_OVER_TEXT := "Start over  (Enter)"
const SKIP_TEXT := "Skip  (Enter)"
const SKIP_ARM := GameSkin.SKIP_ARM  ## a press this soon after the ending card opens is ignored (a double Enter/click on Clock out)
const C_ROLL_DEAD := C_INK  ## dead names stand out from the muted living ones

## Keyboard shortcuts. Each key presses the matching on-screen button, so a key can never do
## anything the mouse could not do at that moment (disabled/hidden buttons ignore their key).
## Overlay cards: Enter presses the card's only button; with several (directives) 1-9 pick one.
const KEY_APPROVE := KEY_A
const KEY_DENY := KEY_D
const KEY_FORGE := KEY_F
const KEY_GLASS := KEY_G
const KEY_NOTE := KEY_N
## The player's settings (GameSettings): these work at any moment, on every card; the start screen shows them as switches.
const KEY_SOUND := KEY_M
const KEY_MOTION := KEY_R
const KEY_TEXT := KEY_T
const KEY_TIMER := KEY_C
const NOTE_HOLD := 1.4  ## a settings key pressed mid-shift shows what it set this long,
const NOTE_FADE := 0.4  ## then fades

var sim: ShiftSim
var case_index := 0
## False until the clerk first touches the shift's first file (hover on the card or its price, or a stamp incl.
## its A/D hotkey; the stamp buttons take no focus). On the
## years/truth days (ShiftSim.reveal_from_level() != "") file 1 shows yesterday's words until then, so the reveal
## is something the player does ("Reveal swap in place"). Reset at every shift start (and so on Start over).
var _file_touched := false

var _bg: ColorRect
var _title: Label
var _window: DeskWindow  ## the wall window in the title line: the sky as smog left it when this shift began (desk_window.gd)
var _lamp: DeskLamp  ## right end of the title: flickers as the clerk's clock runs down (ShiftSim.lamp_flicker)
var _clock: Label  ## left of the lamp: the clerk's clock as a number from calibration "truth" (ShiftSim.clock_label)
var _clock_tick: Label  ## under the clock: what just moved it, "+9 CC" (test hook)
var _clock_tween: Tween
var _clock_was := ""  ## the old "Your account" while it still shows after the relabel: a pay tick joins it, never wipes it
var _clock_seen := 0.0  ## the clock _update_status last showed, and the run it belonged to
var _clock_seen_sim: ShiftSim
var _clock_shown := 0.0  ## the clock on screen while it counts to _clock_seen
var _roll_clock_tween: Tween  ## that count (test hook)
var _ghost_extra := 0.0  ## seconds the last stamped file rests beyond GHOST_HOLD: the hit-pause, or her ageing
var _ageing := false  ## a named citizen's face is ageing on the approved file; a stamp input only brings the next file (_input)
var _away := false  ## the desktop window has no focus: the fuse waits (_input ends it too, should the focus-in get lost)
var _edge_dim: EdgeDim  ## the desk's edges darken as the clerk's clock runs out (ShiftSim.clock_danger)
var _own_heart: OwnHeart  ## the clerk's own heartbeat, from the first Begin until the run ends (ShiftSim.own_heart)
var _file_box: VBoxContainer
var _fuse: FileFuse  ## the burning line on the file's top edge (ShiftSim.fuse_left; test hook)
var _late_stamp := 0.0  ## seconds left of LATE_STAMP
var _file_slot: Control  ## the layout box; its clip is _file_clip
var _file_clip: Control  ## cuts the sliding and leaning file, FILE_CLIP_REACH px outside the slot (test hook)
var _file_card: PanelContainer
var _file_text: RichTextLabel
var _file_ghost: PanelContainer
var _ghost_text: RichTextLabel
var _stamp_mark: Label
var _file_mark: Label  ## the dead mark already inked on a file that arrives after its citizen died
var _stamps_row: HBoxContainer
var _conclude_tween: Tween  ## holds a pre-stamped file, then lets it go (_conclude_current)
var _empty_tween: Tween  ## the clerk's clock ran out mid-shift: the hold before the ending
var _concluded_slot: PanelContainer  ## title line, between window and clock: "Concluded: <name>" once a named citizen is gone
var _concluded_text: Label
var _file_portrait: CitizenPortrait
var _ghost_portrait: CitizenPortrait
var _glass_portrait: CitizenPortrait
var _card_tween: Tween
var _ghost_tween: Tween
var _tick_tween: Tween  ## the years count-down on the departing file
var _slam_from := SLAM_SCALE  ## test hook: the scale the last stamp mark slammed down from
var _squash_to := SQUASH  ## test hook: the squashed scale the last stamp mark landed at
var _shake: Control  ## holds the file card and ghost; only this moves in the screen shake (test hook)
var _shake_tween: Tween  ## test hook
var _tilt_tween: Tween  ## test hook
var _approve: Button
var _deny: Button
var _forge: Button  ## the forged stamp, only on a shift that has it (ShiftSim.forge_ready; test hook)
var _rules_text: RichTextLabel
var _glass_btn: Button
var _glass_view: ColorRect
var _glass_city: GlassCity  # the tiny wordless city behind the Glass words (glass_city.gd); smog set in _refresh_glass
var _glass_text: Label
var _glass_denied: Label  # the latest unnamed denial's line, under the peek line (data/glass.json denied)
var _status: Label
var _consequence: Label  ## what the last stamp did, right of the status bar (test hook)
var _consequence_tween: Tween
var _citation_holder: Control
var _citation: PanelContainer
var _citation_text: RichTextLabel
var _citation_tween: Tween
var _track_objects: Dictionary[String, TrackObject] = {}  ## favor, trust, suspicion as things on the desk (test hook)
var _track_sign: Label  ## between the chalk and the chair: what just changed on them, until the next stamp (test hook)
var _tracks_seen_sim: ShiftSim
var _signs_said: Array[String] = []  ## the lines _track_sign has shown this run: each once, then the objects speak for themselves
var _overlay: PanelContainer
var _dim: ColorRect
var _overlay_text: RichTextLabel
var _roll_text: RichTextLabel  ## ending card only: every approved unnamed name, in truth labels (test hook)
var _roll_payoff: RichTextLabel  ## ending card only: one line per answered directive's payoff (test hook)
var _roll_named: RichTextLabel  ## ending card only: the named citizen(s), last, never scrolled away (test hook)
var _roll_tween: Tween  ## scrolls a long roll call up once (test hook)
var _ending_sky: EndingSky  ## ending card only: the final sky behind the roll call, as the Planet score left it (test hook)
var _ending_emblem: EndingEmblem  ## ending card only: the ending's wordless image under its title (data endings[].emblem; test hook)
var _sealed_room: SealedRoom  ## directive card only: the Board's dark sealed room with its blinking light (test hook)
var _type_tween: Tween  ## the directive typing in over the sealed room (test hook)
var _sky_tween: Tween  ## THE ending tween: the final sky, then the roll-call reveal (test hook)
var _roll_dead: Array[String] = []  ## the roll call's dead names as listed: the widest limits its font (_fit_ending)
var _reveal_marks: Array[int] = []  ## _roll_text.visible_characters after each dead name (test hook)
var _reveal_named_dead := false  ## Mira's line is a death: the reveal flatlines on it
var _rolling_up := false  ## _roll_tween is past its pause and moving the list
var _roll_user_scrolled := false  ## the player scrolled the roll call this ending: no automatic scroll pulls it back
var _named_revealed := false  ## _reveal_named ran for this ending (a skip calls it too, never twice)
var _reveal_living := 0  ## the "others" count shown after the dead
var _answered_at := 0.0  ## when the night card answered or an audit card opened, ms (test hook)
var _ending_button: Button  ## the ending card's only button: "Skip" during the names reveal, else "Start over"
var _overlay_buttons: BoxContainer
var _recal_box: VBoxContainer
var _recal_tween: Tween
var _swap_tween: Tween  ## the reveal swap's new words typing in on file 1
var _swap_from := -1  ## where the swapped words start (visible_characters) in the last swap; -1 = none (test hook)
var _title_screen: TitleScreen
var crt: CrtOverlay  ## the full-screen CRT/dither pass (null when GameSkin.CRT_ON is false)
var _note: PanelContainer  ## what a settings key just set, for a moment, in the title line
var _note_text: Label
var _note_tween: Tween
var _fit_queued := false  ## _fit_texts already waits for the end of this frame
var _heartbeat: Heartbeat
var _stamp_sound: StampSound
var _lounge: LoungeMusic  ## the lounge loop under every shift; its tempo is ShiftSim.tempo_bpm()
var _interlude: Interlude  ## the wordless robot interlude behind the summary card (data/shifts.json interlude)
var _chime_hz := 0.0  ## data/shifts.json stamp_sound.chime_hz, read once with the volume
var _jingle_hz := PackedFloat32Array()  ## stamp_sound.jingle_hz: the dome jingle after the chime
var _heart_full_day := 0  ## stamp_sound.heart_full_day: the shift the jingle's low note is a heartbeat
var _flat_hz := 0.0  ## data/calibration.json heartbeat.flatline_hz / _s / _gain, read once
var _flat_s := 0.0
var _flat_gain := 0.0


func _ready() -> void:
	_build_ui()
	sim = Game.new_run()
	_show_intro()
	_build_crt()  # before the title screen: the title stays the desk's last child; the CanvasLayer draws on top anyway
	_build_title_screen()
	GameSettings.load_saved()
	_apply_settings()
	if SmokeTrace.enabled():
		_trace_places()
	# The window's close button goes through the same safe quit as the Quit button (shutdown hang follow-up).
	get_tree().set_auto_accept_quit(false)


func _process(delta: float) -> void:
	_burn_fuse(minf(delta, FUSE_STEP_MAX))


## The conveyor (Direction B1.3b): burns the open file's fuse, and stamps the file when it runs out. It waits under every
## card (they all use _overlay; the start screen lies over shift 1's), and the sim has no fuse to burn while a file slides
## in, on a pre-stamped file and once the clerk is dead. It does burn during a look into the Glass. Test hook.
func _burn_fuse(delta: float) -> void:
	_late_stamp = maxf(_late_stamp - delta, 0.0)
	if not _overlay.visible and not _away and sim.tick_file(delta):
		_stamp("approve", true)
	elif not _overlay.visible and not _away and sim.tick_fast(delta):
		_stamp("deny", false, true)
	_update_fuse()


func _update_fuse() -> void:
	_fuse.visible = sim.fuse_burning()
	_fuse.left = sim.fuse_left()
	var short := sim.fuse_short()
	if short:
		_fuse.place_words(_file_portrait.custom_minimum_size.x + GAP if _file_portrait.visible else 0.0, sim.fuse_words())
	_fuse.short = short


## Window close (and Cmd+Q) on desktop: quit only after every played generator has aged past the mix window.
func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		_quit_game()
	elif what == NOTIFICATION_WM_WINDOW_FOCUS_OUT:
		_away = away_counts()
	elif what == NOTIFICATION_WM_WINDOW_FOCUS_IN:
		_away = false


## Only a desktop window can be left: a browser stops the frames of a hidden tab itself, and a test has no window.
static func away_counts() -> bool:
	return not OS.has_feature("web") and DisplayServer.get_name() != "headless"


## Before any key or button gets it. While her face ages on the approved file the next one is not on the desk yet, so
## a stamp now could only hit an unread file: it ends the ageing instead.
func _input(event: InputEvent) -> void:
	if not (event is InputEventKey or event is InputEventMouseButton) or not event.is_pressed():
		return
	_away = false
	if not _ageing or _overlay.visible:
		return
	var aimed := false
	var k := event as InputEventKey
	var m := event as InputEventMouseButton
	if k:
		aimed = (k.keycode in [KEY_APPROVE, KEY_DENY] or (k.keycode == KEY_FORGE and _forge.visible)) and not (k.ctrl_pressed or k.meta_pressed or k.alt_pressed)
	elif m.button_index == MOUSE_BUTTON_LEFT:
		var at := m.position
		aimed = _approve.get_global_rect().has_point(at) or _deny.get_global_rect().has_point(at) \
			or (_forge.visible and _forge.get_global_rect().has_point(at))
	if aimed:
		get_viewport().set_input_as_handled()
		if not event.is_echo() and _late_stamp <= 0.0:  # a press just after the file approved itself was meant for that file
			_end_ageing()


## The one way the game quits: never the SceneTree's quit directly (ToneVoice.prepare_quit says why).
func _quit_game() -> void:
	set_process(false)  # and no file approves itself in that wait
	get_viewport().gui_disable_input = true  # no silent stamps during the ~1 s wait (QA 2026-12-12)
	ToneVoice.quit_safely(get_tree())


# ---------- Settings ----------

func _toggle_sound() -> void:
	GameSettings.muted = not GameSettings.muted
	_settings_changed()
	_show_note(_title_screen.sound_button.text)


func _toggle_motion() -> void:
	GameSettings.reduced_motion = not GameSettings.reduced_motion
	_settings_changed()
	_show_note(_title_screen.motion_button.text)


func _toggle_text() -> void:
	GameSettings.large_text = not GameSettings.large_text
	_settings_changed()
	if not _overlay.visible and case_index < sim.cases.size():  # the pip legend's size is written into the file's text
		_stop_swap_type()
		_file_text.text = _file_bb(sim.cases[case_index], _file_level())
	if _ending_sky.visible and not _roll_user_scrolled:  # the list gets a new length: back to its last row
		if not _reveal_skippable():
			_queue_roll_up()
		elif _roll_text.visible_characters < 0:  # mid-reveal, the count line already shown: keep it in view
			get_tree().process_frame.connect(_reveal_others, CONNECT_ONE_SHOT)  # once the new sizes are laid out
	_show_note(_title_screen.text_button.text)


func _next_timer_mode() -> void:
	GameSettings.next_timer_mode()
	_settings_changed()
	_show_note(_title_screen.timer_button.text)


## Says what a settings key just set. Nothing on the start screen: its switches already say it.
func _show_note(words: String) -> void:
	if _title_screen.is_open:
		return
	if _note_tween:
		_note_tween.kill()
	_note_text.text = words
	TextFit.set_size(_note_text, "font_size", GameSkin.BUTTON_FONT if GameSettings.large_text else GameSkin.LABEL_FONT)
	_note.reset_size()
	var w := _window.get_global_rect()
	_note.global_position = Vector2(w.position.x - GAP - _note.size.x, w.get_center().y - _note.size.y / 2.0)
	if _ending_sky.visible:  # the ending card covers the title line: its bottom left corner is empty
		_note.global_position = _overlay.get_global_rect().end - Vector2(_overlay.size.x - MARGIN, MARGIN + _note.size.y)
	_note.modulate.a = 1.0
	_note.visible = true
	_note_tween = create_tween()
	_note_tween.tween_interval(NOTE_HOLD)
	_note_tween.tween_property(_note, "modulate:a", 0.0, NOTE_FADE)
	_note_tween.tween_callback(func() -> void: _note.visible = false)


## Asks for _fit_texts at the end of this frame, when texts and layout are in place (before anything is drawn).
## Called whenever a sized text, or the room it has, changes.
func _request_fit() -> void:
	if not _fit_queued:
		_fit_queued = true
		_fit_texts.call_deferred()


## Large text (TextFit): each text takes the largest size its room allows; at normal text size nothing changes.
## The stamps, the pips, the title line, the bottom line (no width to spare) and the ending's button keep their size.
func _fit_texts() -> void:
	_fit_queued = false
	TextFit.rich(_file_text, GameSkin.FILE_FONT, GameSkin.FILE_FONT_LARGE, _file_text.size.y)
	TextFit.rich(_rules_text, GameSkin.LABEL_FONT, GameSkin.RULES_FONT_LARGE, _rules_text.size.y)
	TextFit.label(_glass_text, GameSkin.LABEL_FONT, GameSkin.GLASS_FONT_LARGE, _glass_view.size.y - (GLASS_DENIED_H if _glass_denied.visible else 0.0))
	TextFit.label(_glass_denied, GameSkin.GLASS_DENIED_FONT, GameSkin.GLASS_DENIED_FONT_LARGE, GLASS_DENIED_H)
	TextFit.buttons([_glass_btn], GameSkin.BUTTON_FONT, GameSkin.BUTTON_FONT_LARGE, _glass_view.size.x)
	TextFit.label(_track_sign, GameSkin.LABEL_FONT, GameSkin.SLIP_FONT_LARGE, CITATION_H)
	TextFit.rich(_citation_text, GameSkin.SLIP_FONT, GameSkin.SLIP_FONT_LARGE, CITATION_H - _citation.get_theme_stylebox("panel").get_minimum_size().y)
	var full := _ending_sky.visible
	TextFit.buttons(_overlay_buttons.get_children(), GameSkin.BUTTON_FONT, GameSkin.BUTTON_FONT if full else GameSkin.BUTTON_FONT_LARGE, OVERLAY_SIZE.x - 2.0 * MARGIN)
	if full:
		if _overlay.is_visible_in_tree():  # a hidden card has no layout to measure; showing it lays it out and asks again
			_fit_ending()
	else:
		TextFit.rich(_overlay_text, GameSkin.CARD_FONT, GameSkin.CARD_FONT_LARGE, _overlay_text.size.y)


## The ending card at large text (backlog "Settings", slice 3): no words on it are smaller than one floor size, the
## biggest that leaves the button on the card and the roll call its room, so the smallest words grow first and the
## ending's own text only when all the rest has caught up. The roll call scrolls, so a longer one is also held by
## its width: no cell may wrap (_scroll_to_dead_row counts rows).
func _fit_ending() -> void:
	var floor_size := GameSkin.CARD_FONT_LARGE if GameSettings.large_text else 0
	_size_ending(floor_size)
	while floor_size > ROLL_FONT and _ending_height() > size.y - 2.0 * MARGIN:
		floor_size -= 1
		_size_ending(floor_size)
	if not _roll_text.fit_content:  # a short list gives the room it does not need to the words around it
		var keep := minf(ROLL_MIN_H, _roll_text.get_content_height()) if GameSettings.large_text else ROLL_MIN_H
		# The longest recap at normal size: the list, which scrolls, gives the few px the card is short of.
		_roll_text.custom_minimum_size.y = keep
		var over := _overlay.get_combined_minimum_size().y - (size.y - 2.0 * MARGIN)
		if over > 0.0 and not GameSettings.large_text:
			_roll_text.custom_minimum_size.y = maxf(keep - over, ROLL_MIN_H / 2.0)


func _size_ending(floor_size: int) -> void:
	TextFit.set_table(_roll_text, _roll_size(floor_size), ROLL_FONT)
	var small := maxi(RECAP_FONT, floor_size)
	TextFit.set_rich(_roll_payoff, small, RECAP_FONT)
	TextFit.set_rich(_roll_named, maxi(NAMED_FONT, floor_size), NAMED_FONT)
	TextFit.set_inline(_roll_named, small)
	TextFit.set_rich(_overlay_text, maxi(GameSkin.CARD_FONT, floor_size), GameSkin.CARD_FONT)
	TextFit.set_inline(_overlay_text, small, EMBLEM_LINE_FONT)


## The roll call's size for this floor: at most what keeps its widest name on one line of its column.
func _roll_size(floor_size: int) -> int:
	var font := _roll_text.get_theme_font("normal_font")
	var gaps := (ROLL_COLUMNS - 1) * (ROLL_COLUMN_GAP + _roll_text.get_theme_constant("table_h_separation"))
	var column := (_roll_text.size.x - _roll_text.get_v_scroll_bar().get_combined_minimum_size().x - gaps) / ROLL_COLUMNS - ROLL_CELL_SPARE
	var s := maxi(ROLL_FONT, floor_size)
	while s > ROLL_FONT and _roll_dead.any(func(l: String) -> bool: return font.get_string_size(l, HORIZONTAL_ALIGNMENT_LEFT, -1, s).x > column):
		s -= 1
	return s


## The height the ending card needs at its present sizes, the roll call at most ROLL_ROOM_LARGE of it.
func _ending_height() -> float:
	var h := _overlay.get_theme_stylebox("panel").get_minimum_size().y + _overlay_buttons.get_combined_minimum_size().y
	for t: RichTextLabel in [_roll_text, _roll_payoff, _roll_named, _overlay_text]:
		if t.visible:
			var need := float(t.get_content_height())
			h += GAP + (minf(need, ROLL_ROOM_LARGE) if t == _roll_text else need)
	return h


func _settings_changed() -> void:
	GameSettings.save()  # a failed save (e.g. a private browser window) only costs the next session's choice
	_apply_settings()


## Puts GameSettings to work at once, whatever is on screen. Reduced motion stops what moves, shakes or flickers
## (stamp slam, shake, tilt, sliding files, lamp, sealed-room light, robot, roll-up); fades and typing stay: they
## carry the order things are told in. Only the file timer reaches the sim, and no other wait changes.
func _apply_settings() -> void:
	GameSettings.apply_audio()
	var still := GameSettings.reduced_motion
	for p: CitizenPortrait in [_file_portrait, _ghost_portrait]:
		p.custom_minimum_size = PORTRAIT_SIZE_LARGE if GameSettings.large_text else PORTRAIT_SIZE
	_lamp.still = still
	_sealed_room.still = still
	if still:
		for o: TrackObject in _track_objects.values():
			o.settle()
	_interlude.still = still
	if still:
		_stop_shake()
		_stop_tilt()
		if _rolling_up and _roll_tween:
			_roll_tween.kill()  # stops where it is; a roll-up still in its pause keeps waiting (_roll_up decides then)
	var said := _bb_escape(sim.timer_line())
	sim.timer_mode = GameSettings.timer_mode  # also for the file on the desk: it keeps the share of time it has left
	_overlay_text.text = _overlay_text.text.replace(said, _bb_escape(sim.timer_line()))  # shift 1's welcome, if it is up
	_title_screen.show_settings(GameSettings.muted, still, GameSettings.large_text, GameSettings.timer_mode)
	_request_fit()
	SmokeTrace.say("settings muted %s still %s large %s" % [GameSettings.muted, still, GameSettings.large_text])
	SmokeTrace.say("timer %s" % GameSettings.timer_mode)


## Debug web builds only: where tools/web_smoke.py finds the switches to click and the drawn art to compare.
func _trace_places() -> void:
	for i in 2:
		await get_tree().process_frame  # the containers settle first
	var places: Dictionary[String, Control] = {"sound": _title_screen.sound_button, "motion": _title_screen.motion_button,
		"text": _title_screen.text_button, "city": _glass_city, "window": _window, "lamp": _lamp}
	for key in places:
		var r := places[key].get_global_rect()
		SmokeTrace.say("place %s %d %d %d %d viewport %d %d" % [key, r.position.x, r.position.y, r.size.x, r.size.y,
			get_viewport_rect().size.x, get_viewport_rect().size.y])


# ---------- UI construction ----------

func _build_ui() -> void:
	# The game's Theme (GameSkin.build_theme) at the desk root: every Label/RichTextLabel/Button/PanelContainer
	# below inherits its ink, font sizes and panel box, so the per-node overrides it duplicates are gone (skin 2b-ii).
	theme = GameSkin.build_theme()
	_bg = ColorRect.new()
	_bg.color = C_BG
	_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_bg)

	var root := MarginContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	for side in ["left", "right", "top", "bottom"]:
		root.add_theme_constant_override("margin_" + side, MARGIN)
	add_child(root)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", GAP)
	root.add_child(col)

	_title = _label("COMFORT BUREAU", 28)
	col.add_child(_title)
	# The clerk's own clock (backlog "Your clock"): a lamp at the title's right end flickers as it runs down;
	# from calibration "truth" the lamp is steady and the number shows left of it. Children of the title,
	# so the desk layout below does not move.
	# The window behind the desk (Milestone 3): centred in the title line, a little right of centre so it stays
	# clear of the title words and of the clock; its sky is set once per shift (_show_intro).
	_window = DeskWindow.new()
	_window.smog_col = C_SMOG
	_window.set_anchors_preset(Control.PRESET_CENTER)
	_window.offset_left = WINDOW_CENTRE_X - DeskWindow.SIZE.x / 2.0
	_window.offset_right = WINDOW_CENTRE_X + DeskWindow.SIZE.x / 2.0
	_window.offset_top = -DeskWindow.SIZE.y / 2.0
	_window.offset_bottom = DeskWindow.SIZE.y / 2.0
	_title.add_child(_window)
	_lamp = DeskLamp.new()
	_lamp.set_anchors_preset(Control.PRESET_CENTER_RIGHT)
	_lamp.offset_left = -DeskLamp.SIZE.x
	_lamp.offset_top = -DeskLamp.SIZE.y / 2.0
	_lamp.offset_bottom = DeskLamp.SIZE.y / 2.0
	_title.add_child(_lamp)
	_clock = _label("", 16)  # theme ink (no override: the skin keeps desk.gd's override count fixed)
	_clock.set_anchors_preset(Control.PRESET_RIGHT_WIDE)
	_clock.offset_right = -DeskLamp.SIZE.x - GAP
	_clock.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	_clock.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_clock.visible = false
	_title.add_child(_clock)
	_clock_tick = _label("", GameSkin.CLOCK_TICK_FONT)
	_clock_tick.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	_clock_tick.offset_right = -DeskLamp.SIZE.x - GAP
	_clock_tick.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_clock_tick.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_clock_tick.visible = false
	_title.add_child(_clock_tick)

	var row := HBoxContainer.new()
	row.size_flags_vertical = Control.SIZE_EXPAND_FILL
	row.add_theme_constant_override("separation", GAP)
	col.add_child(row)

	# Left: the citizen file
	_file_box = VBoxContainer.new()
	_file_box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_file_box.size_flags_stretch_ratio = 1.2
	_file_box.add_theme_constant_override("separation", GAP)
	row.add_child(_file_box)
	_build_file_slot()
	var stamps := HBoxContainer.new()
	stamps.add_theme_constant_override("separation", GAP)
	_file_box.add_child(stamps)
	_stamps_row = stamps
	_approve = _stamp_button("APPROVE  (A)", C_GOOD, func(): _stamp("approve"))
	_deny = _stamp_button("DENY  (D)", C_DENY, func(): _stamp("deny"))
	stamps.add_child(_approve)
	stamps.add_child(_deny)
	_forge = _stamp_button("", C_RECAP, func(): _stamp("forge"))
	_forge.visible = false
	stamps.add_child(_forge)
	_build_citation_slip()

	# Right: rules + the Glass
	var right := VBoxContainer.new()
	right.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right.add_theme_constant_override("separation", GAP)
	row.add_child(right)
	_rules_text = _rich(16)
	_rules_text.custom_minimum_size = Vector2(0, 180)
	right.add_child(_panel(_rules_text))
	_glass_view = ColorRect.new()
	_glass_view.custom_minimum_size = Vector2(0, 200)
	_glass_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	right.add_child(_glass_view)
	_glass_city = GlassCity.new()  # first child: drawn behind the words and the portrait
	_glass_city.smog_col = C_SMOG
	_glass_city.set_anchors_preset(Control.PRESET_FULL_RECT)
	_glass_view.add_child(_glass_city)
	_glass_text = _label("", 16)
	_glass_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_glass_text.set_anchors_preset(Control.PRESET_FULL_RECT)
	_glass_text.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_glass_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_glass_view.add_child(_glass_text)
	_glass_denied = _label("", GameSkin.GLASS_DENIED_FONT)
	_glass_denied.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_glass_denied.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_glass_denied.offset_top = -GLASS_DENIED_H
	_glass_denied.offset_left = PAD
	_glass_denied.offset_right = -PAD
	_glass_denied.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_glass_denied.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_glass_denied.modulate = Color(1, 1, 1, 0.8)
	_glass_denied.visible = false
	_glass_denied.grow_vertical = Control.GROW_DIRECTION_BEGIN  # any overflow pushes up, never over the button
	_glass_view.add_child(_glass_denied)
	_glass_portrait = _portrait(GLASS_PORTRAIT_SIZE)
	_glass_portrait.set_anchors_preset(Control.PRESET_CENTER_LEFT)
	_glass_portrait.offset_left = PAD
	_glass_portrait.offset_right = PAD + GLASS_PORTRAIT_SIZE.x
	_glass_portrait.offset_top = -GLASS_PORTRAIT_SIZE.y / 2.0
	_glass_portrait.offset_bottom = GLASS_PORTRAIT_SIZE.y / 2.0
	_glass_view.add_child(_glass_portrait)
	_glass_btn = _button("", _peek)  # words set at shift start (ShiftSim.glass_button_label)
	GameSkin.style_glass_button(_glass_btn)
	right.add_child(_glass_btn)

	# The bottom row: first, right under the file column, what the last stamp did (ShiftSim.consequence_line)
	# in full ink, one line, so every stamp shows its consequence without costing height; the shift and
	# files left sit at the right end. (12-08: a line inside the file column had neither the width for
	# the longest lines nor the height at 1280x720; see docs/BACKLOG.md.)
	var status_row := HBoxContainer.new()
	status_row.add_theme_constant_override("separation", GAP * 2)
	col.add_child(status_row)
	_consequence = _label("", CONSEQUENCE_FONT)
	_consequence.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_consequence.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_consequence.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS  # a guard; tests keep every line inside
	_consequence.clip_text = true
	status_row.add_child(_consequence)
	_status = _label("", 16)
	_status.add_theme_color_override("font_color", C_RECAP)
	status_row.add_child(_status)

	_build_concluded_slot()
	_edge_dim = EdgeDim.new()  # over the desk, under every card
	add_child(_edge_dim)

	# Overlay for intro, directive, summary, ending: a solid card over a dimmed desk
	_dim = ColorRect.new()
	_dim.color = Color(0.1, 0.1, 0.14, 0.55)
	_dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_dim)
	# The wordless interlude between shifts (summary card only): outside the dome, over the dim, under the card.
	_interlude = Interlude.new()
	_interlude.smog_col = C_SMOG
	_interlude.setup(Content.load_all()["shifts"].get("interlude", {}))
	add_child(_interlude)
	_overlay = PanelContainer.new()
	_overlay.anchor_left = 0.5
	_overlay.anchor_top = 0.5
	_overlay.anchor_right = 0.5
	_overlay.anchor_bottom = 0.5
	_overlay.offset_left = -OVERLAY_SIZE.x / 2.0
	_overlay.offset_right = OVERLAY_SIZE.x / 2.0
	_overlay.offset_top = -OVERLAY_SIZE.y / 2.0
	_overlay.offset_bottom = OVERLAY_SIZE.y / 2.0
	_overlay.add_theme_stylebox_override("panel", GameSkin.overlay_box(OVERLAY_BORDER, OVERLAY_CORNER, MARGIN))
	# The final sky (ending card only), drawn behind the card's content: wordless (backlog slice 2b).
	_ending_sky = EndingSky.new()
	_ending_sky.smog_col = C_SMOG
	_ending_sky.bleed = MARGIN - OVERLAY_BORDER
	_ending_sky.visible = false
	_overlay.add_child(_ending_sky)
	# The Board's sealed room (directive card only), drawn over the card's whole box, border included.
	_sealed_room = SealedRoom.new()
	_sealed_room.bleed = MARGIN
	_sealed_room.corner = OVERLAY_CORNER
	_sealed_room.visible = false
	_overlay.add_child(_sealed_room)
	var ov := VBoxContainer.new()
	ov.add_theme_constant_override("separation", GAP)
	_overlay.add_child(ov)
	# The ending's roll call (hidden on every other card): a scrolling table, then the named line.
	_roll_text = _rich(ROLL_FONT)
	_roll_text.custom_minimum_size.y = ROLL_MIN_H
	_roll_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_roll_text.add_theme_color_override("default_color", C_RECAP)
	_roll_text.visible = false
	# The player scrolling the list themselves stops the roll-up (it never pulls the view back).
	_roll_text.gui_input.connect(func(ev: InputEvent):
		if ev is InputEventMouseButton or ev is InputEventPanGesture:
			_roll_user_scrolled = true  # nor does the reveal's row-by-row scroll afterwards (QA 12-09)
			if _roll_tween:
				_roll_tween.kill())
	ov.add_child(_roll_text)
	# Then what the directives did (ShiftSim.payoff_lines), between the list and the named line.
	_roll_payoff = _rich(RECAP_FONT)
	_roll_payoff.add_theme_font_size_override("italics_font_size", RECAP_FONT)
	_roll_payoff.add_theme_color_override("default_color", C_RECAP)
	_roll_payoff.fit_content = true
	_roll_payoff.scroll_active = false
	_roll_payoff.visible = false
	ov.add_child(_roll_payoff)
	_roll_named = _rich(NAMED_FONT)
	_roll_named.fit_content = true
	_roll_named.scroll_active = false
	_roll_named.visible = false
	ov.add_child(_roll_named)
	_overlay_text = _rich(GameSkin.CARD_FONT)
	_overlay_text.size_flags_vertical = Control.SIZE_EXPAND_FILL
	# Lay the whole text out before typing it in, so centred lines never shift as characters appear (QA 12-13).
	_overlay_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING
	# A click or tap on a directive still typing in shows it whole (it never chooses anything).
	_overlay_text.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and ev.pressed and is_typing():
			finish_typing())
	ov.add_child(_overlay_text)
	# The ending's wordless image, drawn in the blank line under the ending title (no layout room taken).
	_ending_emblem = EndingEmblem.new()
	_ending_emblem.set_anchors_preset(Control.PRESET_FULL_RECT)
	_ending_emblem.visible = false
	_overlay_text.add_child(_ending_emblem)
	_overlay_text.draw.connect(func() -> void:  # re-placed whenever the text is re-laid out (only when shown)
		if _ending_emblem.visible:
			_ending_emblem.queue_redraw())
	_recal_box = VBoxContainer.new()
	_recal_box.add_theme_constant_override("separation", 4)
	_recal_box.visible = false
	ov.add_child(_recal_box)
	_overlay_buttons = BoxContainer.new()
	_overlay_buttons.alignment = BoxContainer.ALIGNMENT_CENTER
	_overlay_buttons.add_theme_constant_override("separation", GAP)
	ov.add_child(_overlay_buttons)
	add_child(_overlay)
	_build_note()
	for c: Control in [_file_text, _rules_text, _glass_view]:  # none of these grows with its text
		c.resized.connect(_request_fit)
	# The slip's height, and the ending text's, follow their words, so only a new width asks again: a height would
	# ask for ever (trying a size out resizes them). On the centred cards a new height means a new room. (A window that
	# only changes height refits the ending card through the desk's own texts behind it, which resize too.)
	for t: RichTextLabel in [_citation_text, _overlay_text]:
		var last := [Vector2(-1.0, -1.0)]
		t.resized.connect(func() -> void:
			var new_room: bool = t.size.x != last[0].x or (not t.fit_content and t.size.y != last[0].y)
			last[0] = t.size
			if new_room:
				_request_fit())


## The settings note: in the title line between the words and the window, or in the ending card's
## bottom left corner (_show_note places it), above any card.
func _build_note() -> void:
	_note = PanelContainer.new()
	_note.mouse_filter = Control.MOUSE_FILTER_IGNORE
	GameSkin.style_note(_note)
	_note_text = _label("", GameSkin.LABEL_FONT)
	_note.add_child(_note_text)
	_note.visible = false
	add_child(_note)


## A small grey slot in the title line, between the window and the clerk's clock, so it covers neither the lamp nor
## "Your own years: n" (outside the layout, so nothing moves). Once a named citizen's years are all spent it reads
## sim.concluded_slot_line(), e.g. "Concluded: Mira Calder". Test hooks: _concluded_slot, _concluded_text.
func _build_concluded_slot() -> void:
	_concluded_slot = PanelContainer.new()
	_concluded_slot.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_concluded_slot.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	_concluded_slot.offset_right = -CONCLUDED_RIGHT
	_concluded_slot.offset_top = MARGIN + 4  # level with the window and the clock number
	_concluded_slot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_concluded_slot.add_theme_stylebox_override("panel", GameSkin.concluded_box(PAD * 0.75, 4))
	_concluded_text = _label("", 16)
	_concluded_text.add_theme_color_override("font_color", C_DEAD)
	_concluded_slot.add_child(_concluded_text)
	_concluded_slot.visible = false
	add_child(_concluded_slot)


func _update_concluded_slot() -> void:
	var line := sim.concluded_slot_line() if sim else ""
	_concluded_text.text = line
	_concluded_slot.visible = line != ""


## The CRT/dither screen over everything (art pass slice 3); its own CanvasLayer, so draw order never matters.
func _build_crt() -> void:
	if GameSkin.CRT_ON:
		crt = CrtOverlay.new()
		add_child(crt)


## The start screen sits over everything; shift 1's intro card is already waiting underneath it.
func _build_title_screen() -> void:
	_title_screen = TitleScreen.new()
	_title_screen.setup(sim.content["shifts"].get("title_screen", {}), not OS.has_feature("web"))
	_title_screen.begin_pressed.connect(_close_title)
	_title_screen.quit_pressed.connect(_quit_game)
	_title_screen.sound_pressed.connect(_toggle_sound)
	_title_screen.motion_pressed.connect(_toggle_motion)
	_title_screen.text_pressed.connect(_toggle_text)
	_title_screen.timer_pressed.connect(_next_timer_mode)
	add_child(_title_screen)


## Any shift starting means we are past the start screen (also covers Start over and test hooks).
func _close_title() -> void:
	if _title_screen and _title_screen.is_open:
		_title_screen.close()


## The file card sits in a plain Control (not a container) so it can slide. A "ghost" copy of the
## stamped file sits on top: it takes the stamp mark, then slides away while the next file slides in.
## Each card is text plus a portrait column that only shows on a named citizen's file.
## Test hooks: _file_card, _file_ghost, _ghost_text, _stamp_mark, _file_portrait, _ghost_portrait.
func _build_file_slot() -> void:
	_file_slot = Control.new()
	_file_slot.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_file_box.add_child(_file_slot)
	# The clip reaches FILE_CLIP_REACH px past the slot, so a leaning card keeps its whole outline; the inset
	# brings the content back to the slot's own size, so the file loses no room.
	_file_clip = _grown(_file_slot, FILE_CLIP_REACH)
	_file_clip.clip_contents = true
	_shake = _grown(_grown(_file_clip, -FILE_CLIP_REACH), 0.0)
	_file_text = _rich(GameSkin.FILE_FONT)
	_file_text.visible_characters_behavior = TextServer.VC_CHARS_AFTER_SHAPING  # the swap types in without re-wrapping lines
	_file_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	# From calibration "years" the price is a link: hovering or clicking it plays a heartbeat.
	_file_text.meta_hover_started.connect(_inspect_price)
	_file_text.meta_clicked.connect(_inspect_price.bind("click"))
	_file_text.meta_clicked.connect(func(meta: Variant) -> void: if String(meta) == "note": _take_note())
	var hb: Dictionary = Content.load_all()["calibration"].get("heartbeat", {})
	_heartbeat = Heartbeat.new(float(hb.get("volume_db", -4.0)))
	_flat_hz = float(hb.get("flatline_hz", 0.0))
	_flat_s = float(hb.get("flatline_s", 0.0))
	_flat_gain = float(hb.get("flatline_gain", 0.0))
	add_child(_heartbeat)
	var ss: Dictionary = Content.load_all()["shifts"].get("stamp_sound", {})
	_stamp_sound = StampSound.new(float(ss.get("volume_db", -8.0)))
	_chime_hz = float(ss.get("chime_hz", 0.0))
	_jingle_hz = PackedFloat32Array(ss.get("jingle_hz", []))
	_heart_full_day = int(ss.get("heart_full_day", 0))
	add_child(_stamp_sound)
	var tempo: Dictionary = Content.load_all()["calibration"].get("tempo", {})
	_lounge = LoungeMusic.new(float(tempo.get("volume_db", -16.0)))
	add_child(_lounge)
	_own_heart = OwnHeart.new(_heartbeat)
	add_child(_own_heart)
	_file_portrait = _portrait(PORTRAIT_SIZE)
	_file_card = _panel(_card_row(_file_text, _file_portrait))
	_file_card.set_anchors_preset(Control.PRESET_FULL_RECT)
	_file_card.mouse_entered.connect(_tilt_card.bind(true))
	_file_card.mouse_entered.connect(_touch_file)
	_file_card.mouse_exited.connect(_untilt_if_left)
	_shake.add_child(_file_card)
	_ghost_text = _rich(GameSkin.FILE_FONT)
	_ghost_text.scroll_active = false
	_ghost_text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_ghost_portrait = _portrait(PORTRAIT_SIZE)
	_file_ghost = _panel(_card_row(_ghost_text, _ghost_portrait))
	_file_ghost.set_anchors_preset(Control.PRESET_FULL_RECT)
	_file_ghost.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_ghost_text.mouse_filter = Control.MOUSE_FILTER_IGNORE
	# A plain Control holds the mark: a container child would lose its tilt and scale on layout.
	var holder := Control.new()
	holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_file_ghost.add_child(holder)
	_stamp_mark = _mark_label(holder)
	# The same mark, already on a file that arrives after its citizen died (pre-stamped).
	var fholder := Control.new()
	fholder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_file_card.add_child(fholder)
	_file_mark = _mark_label(fholder)
	_file_mark.add_theme_color_override("font_color", C_DEAD)
	_file_mark.visible = false
	_fuse = FileFuse.new()
	_file_card.add_child(_fuse)
	_file_ghost.visible = false
	_shake.add_child(_file_ghost)


## A plain Control filling `parent`, `by` px larger on every side (smaller when negative). Ignores the mouse.
func _grown(parent: Control, by: float) -> Control:
	var c := Control.new()
	c.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	c.offset_left = -by
	c.offset_top = -by
	c.offset_right = by
	c.offset_bottom = by
	c.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(c)
	return c


func _mark_label(holder: Control) -> Label:
	var m := _label("", 64)
	m.rotation_degrees = -12.0
	m.mouse_filter = Control.MOUSE_FILTER_IGNORE
	holder.add_child(m)
	return m


func _card_row(text: Control, portrait: CitizenPortrait) -> HBoxContainer:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", GAP)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(text)
	row.add_child(portrait)
	return row


func _portrait(sz: Vector2) -> CitizenPortrait:
	var p := CitizenPortrait.new()
	p.custom_minimum_size = sz
	p.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	p.visible = false
	return p


## Inks the stamped file (old_text, and the face it showed, if any) with the verdict, then slides it off.
## Instant in the sim. old_wear < 0 means the file had no portrait. dead: the approval spent the last of
## the citizen's years, so the file is inked with stamp_mark("dead") in grey and the face greys out. auto: the file
## stamped itself, so no button is pressed. moved: the years it took; the more, the longer the landed mark holds still
## (hit-pause) and the harder the desk shakes. new_wear > old_wear: her face ages on the file, which waits for it.
func _play_stamp(verdict: String, old_text: String, old_wear := -1.0, dead := false, auto := false, moved := 0.0, new_wear := -1.0) -> void:
	_stop_swap_type()  # the stamp never lands on half-typed words
	_stop_tilt()  # the ghost is drawn upright, so the card under it stands up too (also for "concluded")
	if _ghost_tween:
		_ghost_tween.kill()
	var col := C_DEAD if dead else (C_DENY if verdict == "deny" else C_GOOD)  # a forged APPROVED looks like any other
	_ghost_text.text = old_text
	TextFit.copy_rich(_file_text, _ghost_text)
	_ghost_portrait.visible = old_wear >= 0.0
	_ghost_portrait.dead = dead
	_ageing = verdict == "approve" and old_wear >= 0.0 and new_wear > old_wear
	if _ageing:
		_ghost_portrait.age_to(old_wear, new_wear, dead, AGE_TIME, SLAM_TIME)
	elif old_wear >= 0.0:
		_ghost_portrait.set_wear(1.0 if dead else old_wear)
	_stamp_mark.text = sim.stamp_mark("dead" if dead else verdict)
	_stamp_mark.add_theme_color_override("font_color", col)
	_file_ghost.visible = true
	_file_ghost.position = Vector2.ZERO
	_file_ghost.modulate.a = 1.0
	_stamp_mark.reset_size()
	_stamp_mark.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
	_stamp_mark.pivot_offset = _stamp_mark.size / 2.0
	# The mark slams down from up to 1.8x, never wider than the file (CONCLUDED is a long word).
	_slam_from = clampf(_file_slot.size.x / maxf(_stamp_mark.size.x, 1.0), 1.0, SLAM_SCALE)
	var flat := verdict == "concluded" or GameSettings.reduced_motion  # no slam, no squash
	if flat:  # pre-stamped: the mark is already down, the file only leaves
		_slam_from = 1.0
	# It lands squashed (wider and flatter, never wider than the file), then springs back during the hold.
	_squash_to = Vector2(clampf(_file_slot.size.x / maxf(_stamp_mark.size.x, 1.0), 1.0, SQUASH.x), SQUASH.y)
	if flat:
		_squash_to = Vector2.ONE
	var pause := 0.0 if flat else (PAUSE_MAX if dead else minf(moved * GameSkin.PAUSE_PER_YEAR, PAUSE_MAX))
	_ghost_extra = maxf(pause, AGE_TIME - GHOST_HOLD if _ageing else 0.0)
	_stamp_mark.scale = Vector2(_slam_from, _slam_from)
	_stamp_mark.modulate.a = 1.0 if verdict == "concluded" else 0.0  # a pre-inked mark never blinks
	_ghost_tween = create_tween()
	_ghost_tween.tween_property(_stamp_mark, "scale", _squash_to, SLAM_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	_ghost_tween.parallel().tween_property(_stamp_mark, "modulate:a", 1.0, SLAM_TIME * 0.6)
	_ghost_tween.tween_interval(pause)
	_ghost_tween.tween_property(_stamp_mark, "scale", Vector2.ONE, GHOST_HOLD).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_ghost_tween.tween_interval(_ghost_extra - pause)
	_ghost_tween.tween_callback(func() -> void: _ageing = false)
	_ghost_leaves()
	if verdict != "concluded" and not GameSettings.reduced_motion:
		if not auto:
			_bump({"approve": _approve, "deny": _deny, "forge": _forge}[verdict])
		_shake_desk(SLAM_TIME, SHAKE_DEAD if dead else minf(1.0 + moved * GameSkin.SHAKE_PER_YEAR, SHAKE_LIVING))


## The rest of _ghost_tween: the stamped file slides away, or only fades with reduced motion. Then,
## after LAST_BEAT, _last_file_gone: whoever rebuilds this tween must end on it, or a shift never ends.
func _ghost_leaves() -> void:
	var away := Vector2.ZERO if GameSettings.reduced_motion else Vector2(-_file_slot.size.x * 0.35, 30.0)  # reduced: it only fades
	_ghost_tween.tween_property(_file_ghost, "position", away, GHOST_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	_ghost_tween.parallel().tween_property(_file_ghost, "modulate:a", 0.0, GHOST_TIME)
	_ghost_tween.tween_callback(func(): _file_ghost.visible = false)
	_ghost_tween.tween_interval(LAST_BEAT)
	_ghost_tween.tween_callback(_last_file_gone)


## The shift's last stamped file has left and its pay is counted: only now does the Board's directive come. Until then
## there is no card and nothing to press (_show_case); an audit between two files waits for the same beat. After any other
## file, or with a card already up, it does nothing.
func _last_file_gone() -> void:
	if _overlay.visible:
		return
	if case_index >= sim.cases.size():
		_show_directive()
	elif sim.audit_waits():
		_show_audit()


## The player does not wait for her face: it is as old as it will get, the file leaves and the next one comes.
func _end_ageing() -> void:
	if not _ageing:
		return
	_ageing = false
	_ghost_portrait.finish_ageing()
	_glass_portrait.finish_ageing()
	if _tick_tween and _tick_tween.is_valid():
		_tick_tween.custom_step(SLAM_TIME + AGE_TIME)  # her years are down too
	_stamp_mark.scale = Vector2.ONE
	_stamp_mark.modulate.a = 1.0
	_ghost_tween.kill()
	_ghost_tween = create_tween()
	_ghost_leaves()
	if case_index < sim.cases.size() and not sim.audit_waits() and not sim.is_concluded(sim.cases[case_index]):  # the inspector comes first; a pre-stamped file's own hold is already counting
		_slide_in_card(0.0)


## Screen shake as the mark lands: after `delay`, the file area steps through SHAKE_OFFSETS (x strength)
## and ends at rest. A new stamp restarts it from rest; Start over (_show_intro) stops it.
func _shake_desk(delay: float, strength: float) -> void:
	_stop_shake()
	_shake_tween = create_tween()
	_shake_tween.tween_interval(delay)
	for o: Vector2 in SHAKE_OFFSETS:
		_shake_tween.tween_property(_shake, "position", o * strength, SHAKE_STEP)


## Leans the file card TILT_DEG about its centre (on) or stands it back up (off), over TILT_TIME.
func _tilt_card(on: bool) -> void:
	if _tilt_tween:
		_tilt_tween.kill()
	on = on and not GameSettings.reduced_motion
	_file_card.pivot_offset = _file_card.size / 2.0
	_tilt_tween = create_tween()
	_tilt_tween.tween_property(_file_card, "rotation_degrees", TILT_DEG if on else 0.0, TILT_TIME).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## The tilt turns the card's hit area too, so a mouse near the edge can "leave" the turned card while it is
## still inside the upright one: only a mouse outside the upright rect stands it up (no edge flicker).
func _untilt_if_left() -> void:
	if not _file_card.get_global_rect().has_point(_file_card.get_global_mouse_position()):
		_tilt_card(false)


## Stands the file card up at once (a stamp, Start over).
func _stop_tilt() -> void:
	if _tilt_tween:
		_tilt_tween.kill()
		_tilt_tween = null
	_file_card.rotation_degrees = 0.0


func _stop_shake() -> void:
	if _shake_tween:
		_shake_tween.kill()
		_shake_tween = null
	_shake.position = Vector2.ZERO


## On an approval the departing file's years line counts down from its years to what is left after the
## request (sim.years_after), while the stamp lands and the file leaves. Instant in the sim.
func _tick_years(c: Dictionary, verdict: String, old_text: String) -> void:
	if _tick_tween:
		_tick_tween.kill()
	var from := sim.years_left(c)
	var to := sim.years_after(c, verdict)
	var seg := YEARS_SEP + _years_bb(c)  # today's words: _stamp swapped them in before this file was read
	var at := old_text.find(seg)
	if is_equal_approx(from, to) or at < 0:
		return
	# Built once on the sim the file was stamped under (even if the run restarts mid-tick), so the label
	# and the number-or-pips form stay that shift's; each frame only re-formats the years (pips keep red).
	var s := sim
	var tint := _pip_tint(c)
	var line := PipShapes.to_bb(_bb_escape(s.years_line(c)), tint)
	var head := old_text.substr(0, at) + seg.substr(0, seg.find(line))
	var tail := old_text.substr(at + seg.find(line) + line.length())
	_tick_tween = create_tween()
	# Pips drain in the stamp's beat: they hold until the mark lands (SLAM_TIME), then empty while it springs
	# back, done by TICK_TIME like the number form (which counts down from the press).
	var wait := 0.0 if s.years_as_number() else SLAM_TIME
	var secs := SLAM_TIME + AGE_TIME if _ageing else TICK_TIME  # beside her ageing face they go together
	if wait > 0.0:
		_tick_tween.tween_interval(wait)
	var last := [s.years_line(c)]  # re-build the ghost text only when the shown line changes (pips: ~10 times)
	_tick_tween.tween_method(func(v: float) -> void:
		var now := s.years_line(c, v)
		if now != last[0]:
			last[0] = now
			_ghost_text.text = head + PipShapes.to_bb(_bb_escape(now), tint) + tail, from, to, secs - wait).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)


## The file's years line as BBCode: escaped, and in citation red while sim.pips_red (before level "years",
## approving would leave the citizen under the protect threshold).
## Pips are drawn as shapes (PipShapes), tinted like the text around them.
## level = "" means today's level (as in ShiftSim); the reveal passes only ShiftSim.reveal_from_level().
func _years_bb(c: Dictionary, level := "") -> String:
	var line := PipShapes.to_bb(_bb_escape(sim.years_line(c, -1.0, level)), _pip_tint(c, level))
	if sim.pips_red(c, level):
		return "[color=#%s]%s[/color]" % [C_CITATION.to_html(false), line]
	return line


## The pip shapes' tint: citation red on a red file, else the file's ink.
func _pip_tint(c: Dictionary, level := "") -> Color:
	return C_CITATION if sim.pips_red(c, level) else C_INK


## After the price, in small muted type (the years line has no room at 1280x720): what a hollow pip means (data/calibration.json pip_legend), on
## every file that shows one; its leading "o" is shown as the ring shape (PipShapes). Empty once the years are a number or when the file shows no hollow pip.
func _pip_legend(c: Dictionary, level := "") -> String:
	if sim.years_as_number(level) or not sim.years_line(c, -1.0, level).contains(ShiftSim.PIP_STAKE):
		return ""
	var legend := String(sim.content["calibration"].get("pip_legend", ""))
	if legend == "":
		return ""
	# The leading hollow-pip glyph is drawn as the same ring, size and tint as on the Vitality line (first-time
	# player 12-10: same shape and colour so the two match at a glance); the words stay small and muted (narrative).
	var ring := ""
	if legend.begins_with(ShiftSim.PIP_STAKE):
		ring = PipShapes.tag(ShiftSim.PIP_STAKE, _pip_tint(c, level))
		if ring == ShiftSim.PIP_STAKE:
			ring = ""  # shape not cached (tag's fallback): keep the old small muted letter instead
		else:
			legend = legend.substr(ShiftSim.PIP_STAKE.length())
	return "   %s[font_size=%d][color=#%s]%s[/color][/font_size]" % [ring, GameSkin.LEGEND_FONT_LARGE if GameSettings.large_text else LEGEND_FONT, C_RECAP.to_html(false), _bb_escape(legend)]


## The next file slides in from the right (under the ghost, if one is leaving).
func _slide_in_card(delay: float) -> void:
	if _card_tween:
		_card_tween.kill()
	_stop_tilt()
	_file_card.position = Vector2.ZERO if GameSettings.reduced_motion else Vector2(maxf(_file_slot.size.x, 200.0) * 0.5, 0.0)
	_file_card.modulate.a = 0.0
	_card_tween = create_tween()
	_card_tween.tween_interval(delay)
	_card_tween.tween_property(_file_card, "position", Vector2.ZERO, SLIDE_TIME).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	_card_tween.parallel().tween_property(_file_card, "modulate:a", 1.0, SLIDE_TIME * 0.8)
	_card_tween.tween_callback(_light_fuse)
	_card_tween.tween_callback(func() -> void:  # the new file leans at once if the mouse already rests on it
		if _file_card.get_global_rect().has_point(_file_card.get_global_mouse_position()):
			_tilt_card(true))


## The file has landed: its time starts (ShiftSim.open_file, once per file; none for a pre-stamped one).
func _light_fuse() -> void:
	if not _overlay.visible and case_index < sim.cases.size():
		sim.open_file(sim.cases[case_index])


## A short squash on the pressed stamp button, so a key press feels like a mouse press.
func _bump(b: Control) -> void:
	b.pivot_offset = b.size / 2.0
	b.scale = Vector2(0.92, 0.92)
	create_tween().tween_property(b, "scale", Vector2.ONE, 0.15).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)


## A small red warning notice under the stamps, shown only after a wrong stamp.
## It sits in a fixed-height holder (CITATION_H) that is always in the layout, so showing or hiding
## the slip never resizes the file slot or moves the stamp buttons. The slip is not clipped: a slip
## taller than CITATION_H would overlap the status bar (tests/run_tests.gd checks the worst case).
## Test hooks (tests/run_tests.gd): _begin_cases, _stamp, _directive_chosen, _show_intro, _citation, _citation_holder, _citation_text, _overlay_text.
func _build_citation_slip() -> void:
	_citation_holder = Control.new()
	_citation_holder.custom_minimum_size = Vector2(0, CITATION_H)
	_citation_holder.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_file_box.add_child(_citation_holder)
	_build_track_objects()  # first: the slip lies over them
	_citation = PanelContainer.new()
	_citation.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_citation.add_theme_stylebox_override("panel", GameSkin.citation_box(PAD * 0.75))
	_citation_text = _rich(GameSkin.SLIP_FONT)
	_citation_text.fit_content = true
	_citation_text.scroll_active = false
	_citation_text.add_theme_color_override("default_color", C_CITATION)
	_citation.add_child(_citation_text)
	_citation.visible = false
	_citation_holder.add_child(_citation)


## The three hidden tracks as things on the desk (Direction B2.1b, track_object.gd): the pins in the title line, left of
## the window; the chalk and the chair in the slip's empty room under the stamps, so nothing else moves. A slip lies over
## those two while it is there, like paper; the pins, which a slip can cost, stay in view.
func _build_track_objects() -> void:
	for k: String in TrackObject.SIZES:
		_track_objects[k] = TrackObject.new(k)
	var pins := _track_objects["favor"]
	pins.set_anchors_preset(Control.PRESET_CENTER)
	pins.offset_right = _window.offset_left - MARGIN
	pins.offset_left = pins.offset_right - TrackObject.SIZES["favor"].x
	pins.offset_top = -TrackObject.SIZES["favor"].y / 2.0
	pins.offset_bottom = -pins.offset_top
	_title.add_child(pins)
	_citation_holder.add_child(_track_objects["trust"])
	var chair := _track_objects["suspicion"]
	chair.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	chair.offset_left = -TrackObject.SIZES["suspicion"].x
	chair.offset_bottom = TrackObject.SIZES["suspicion"].y
	_citation_holder.add_child(chair)
	_track_sign = _label("", GameSkin.LABEL_FONT)
	_track_sign.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_track_sign.set_anchors_preset(Control.PRESET_FULL_RECT)
	_track_sign.offset_left = TrackObject.SIZES["trust"].x + GAP
	_track_sign.offset_right = -TrackObject.SIZES["suspicion"].x - GAP
	_track_sign.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	_track_sign.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_track_sign.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_citation_holder.add_child(_track_sign)


## Puts each object where its track is and says what changed; a new run's objects are simply there. Called when a stamp
## lands and when a shift's files begin: what a directive or an evening changed is seen then, not behind the cards.
## Each line is said once a run (panel 2026-12-26); with reduced motion, where nothing moves, every time.
func _update_track_objects() -> void:
	var fresh := _tracks_seen_sim != sim
	_tracks_seen_sim = sim
	if fresh:
		_signs_said.clear()
	var lines: Array[String] = []
	for k: String in _track_objects:
		var change := int(sim.tracks[k]) - _track_objects[k].target
		_track_objects[k].show_track(int(sim.tracks[k]), not fresh)
		if change != 0 and not fresh and not _citation.visible:  # a slip says itself what it cost, and lies here
			var line := sim.track_line(k, change)
			if GameSettings.reduced_motion or not line in _signs_said:
				lines.append(line)
				_signs_said.append(line)
	_track_sign.text = "\n".join(lines)
	_request_fit()


## file_no is 1-based so the slip says which (already stamped) file it is about.
## The directive card repeats the slip without its footer: what was wrong matters there, and the room is short.
func _citation_bbcode(slip: Dictionary, file_no: int, with_footer := true) -> String:
	var file_label := String(sim.content["shifts"]["citation_slip"].get("file_label", "File"))
	var rows: Array[String] = ["[b]%s  -  %s %d: %s[/b]" % [_bb_escape(String(slip["title"])), _bb_escape(file_label), file_no, _bb_escape(String(slip["name"]))]]
	for line: String in slip["lines"]:
		rows.append(_bb_escape(line))
	if with_footer:
		rows.append("[i]%s[/i]" % _bb_escape(String(slip["footer"])))
	return "\n".join(rows)


## auto_line: the file approved itself (ShiftSim.auto_line); said first and in plain ink, and the slip then drops its
## footer to make room. Also what the Fast-track did. Without a citation the slip is not red.
func _show_citation(slip: Dictionary, file_no: int, auto_line := "") -> void:
	if _citation_tween:
		_citation_tween.kill()
	if slip.is_empty() and auto_line == "":
		_citation.visible = false
		return
	var rows: Array[String] = []
	if auto_line != "":
		rows.append("[color=#%s]%s[/color]" % [C_INK.to_html(false), _bb_escape(auto_line)])
	if not slip.is_empty():
		rows.append(_citation_bbcode(slip, file_no, auto_line == ""))
	GameSkin.style_slip(_citation, not slip.is_empty())
	_citation_text.text = "\n".join(rows)
	_request_fit()
	_citation.visible = true
	_citation.modulate.a = 0.0
	_citation_tween = create_tween()
	_citation_tween.tween_property(_citation, "modulate:a", 1.0, 0.25)


func _label(text: String, size: int) -> Label:
	var l := Label.new()
	l.text = text
	GameSkin.style_label(l, size)
	return l


func _rich(size: int) -> RichTextLabel:
	var r := RichTextLabel.new()
	r.bbcode_enabled = true
	r.fit_content = false
	r.scroll_active = true
	GameSkin.style_rich(r, size)
	return r


## A desk panel: white, ink border 2, PAD padding. The box comes from the desk's Theme, so the panel must sit
## under the desk root to show it (every caller adds it there).
func _panel(child: Control) -> PanelContainer:
	var p := PanelContainer.new()
	p.size_flags_vertical = Control.SIZE_EXPAND_FILL
	p.add_child(child)
	return p


func _button(text: String, cb: Callable) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(160, 48)
	GameSkin.style_button(b)
	# Shortcuts drive the desk; a focused button would also eat Enter/Space and re-press itself.
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(cb)
	return b


## A big rubber-stamp button: tinted border, fills with its colour while pressed.
func _stamp_button(text: String, col: Color, cb: Callable) -> Button:
	var b := _button(text, cb)
	b.custom_minimum_size = STAMP_SIZE
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.add_theme_font_size_override("font_size", STAMP_FONT)
	var boxes := GameSkin.stamp_boxes(col)
	for state: String in boxes:
		b.add_theme_stylebox_override(state, boxes[state])
	var fonts := GameSkin.stamp_font_colors(col)
	for key: String in fonts:
		b.add_theme_color_override(key, fonts[key])
	return b


## Every overlay card starts clean: no buttons, no recalibration block.
func _clear_overlay_buttons() -> void:
	_hide_recalibration()
	_overlay_buttons.vertical = false
	# Detach now (not just queue_free) so key handling never sees a stale button this frame.
	for c in _overlay_buttons.get_children():
		_overlay_buttons.remove_child(c)
		c.queue_free()


func _set_desk_enabled(on: bool) -> void:
	_approve.disabled = not on
	_deny.disabled = not on
	_forge.disabled = not on
	_glass_btn.disabled = not on or sim.peeked_this_shift


# ---------- Recalibration (intro card) ----------

## Fills the intro card's recalibration block from sim.calibration_changes() and plays it.
## Purely visual: Enter can begin the shift at any time (the block is hidden with the card).
## Test hooks: _recal_box (rows are HBoxContainers: [old Label (child 0 = strike ColorRect), arrow, new Label]).
func _show_recalibration(changes: Array[Dictionary]) -> void:
	_hide_recalibration()
	if changes.is_empty():
		return
	var head := _label(sim.calibration_notice(), 17)
	head.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	head.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	head.add_theme_color_override("font_color", C_ACCENT.darkened(0.25))
	_recal_box.add_child(head)
	_recal_tween = create_tween()
	_recal_tween.tween_interval(RECAL_START)
	for ch: Dictionary in changes:
		var row := HBoxContainer.new()
		row.alignment = BoxContainer.ALIGNMENT_CENTER
		row.add_theme_constant_override("separation", GAP)
		var old := _label(String(ch["old"]), 20)
		old.add_theme_color_override("font_color", C_SMOG)
		var strike := ColorRect.new()
		strike.color = C_CITATION
		strike.mouse_filter = Control.MOUSE_FILTER_IGNORE
		strike.size = Vector2(0, 3)
		old.add_child(strike)
		var arrow := _label(">>", 20)
		arrow.add_theme_color_override("font_color", C_SMOG)
		arrow.modulate.a = 0.0
		var neu := _label(String(ch["new"]), 20)
		row.add_child(old)
		row.add_child(arrow)
		row.add_child(neu)
		_recal_box.add_child(row)
		# Strike width follows the laid-out label, so it is right at any font size.
		_recal_tween.tween_method(func(t: float) -> void:
			strike.position = Vector2(-2.0, old.size.y * 0.5 - 1.5)
			strike.size = Vector2((old.size.x + 4.0) * t, 3.0), 0.0, 1.0, RECAL_STRIKE)
		_recal_tween.tween_property(arrow, "modulate:a", 1.0, 0.15)
		_type_in(neu, 0, _recal_tween)
		_recal_tween.tween_interval(RECAL_ROW_GAP)
	_recal_box.visible = true


## Types a label's text in from character `from_char` (the ones before it stay shown) at RECAL_TYPE_PER_CHAR
## each, ending fully shown (visible_characters -1). Hides the rest at once; appends to `tw` when given (the
## recalibration rows' sequence), else makes its own tween. Shared by the recalibration rows and the reveal swap.
## `label` is a Label or a RichTextLabel (both have visible_characters and get_total_character_count).
## `max_time` > 0 caps the whole typing (the reveal swap: the words after the change type in too).
func _type_in(label: Control, from_char: int, tw: Tween = null, max_time := 0.0) -> Tween:
	assert(label is Label or label is RichTextLabel, "_type_in: a Label or RichTextLabel")
	var n := int(label.call("get_total_character_count"))
	if tw == null:
		tw = create_tween()
	from_char = clampi(from_char, 0, n)
	label.set("visible_characters", from_char)
	var secs := RECAL_TYPE_PER_CHAR * (n - from_char)
	if max_time > 0.0:
		secs = minf(secs, max_time)
	tw.tween_property(label, "visible_characters", n, secs).from(from_char)
	tw.tween_callback(func() -> void: label.set("visible_characters", -1))
	return tw


## Stops the reveal swap's typing and shows the whole file at once (a stamp, a move-on, a new file, Start over).
func _stop_swap_type() -> void:
	if _swap_tween:
		_swap_tween.kill()
		_swap_tween = null
	_file_text.visible_characters = -1


## True while the reveal swap's new words are still typing in.
func is_swap_typing() -> bool:
	return _swap_tween != null and _swap_tween.is_valid() and _swap_tween.is_running()


func _hide_recalibration() -> void:
	if _recal_tween:
		_recal_tween.kill()
		_recal_tween = null
	_recal_box.visible = false
	for c in _recal_box.get_children():
		_recal_box.remove_child(c)
		c.queue_free()


# ---------- Keyboard ----------

func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	# Leave Ctrl/Cmd/Alt combos to the OS (Ctrl+D must not stamp a file).
	if k.ctrl_pressed or k.meta_pressed or k.alt_pressed:
		return
	var code := k.keycode
	# Digits by physical position, so the top row works on AZERTY too.
	if k.physical_keycode >= KEY_1 and k.physical_keycode <= KEY_9:
		code = k.physical_keycode
	if handle_key(code):
		get_viewport().set_input_as_handled()


## Maps a keycode to the button it presses (M, R, T and C: the settings switches). Returns true if a button was pressed.
## Test hook: tests/run_tests.gd calls this directly.
## Note for tests: right after _ready the start screen is open, so the first Enter presses Begin
## (it reveals shift 1's intro card); call _show_intro or _begin_cases to skip it.
func handle_key(keycode: Key) -> bool:
	if keycode == KEY_SOUND:
		_toggle_sound()
		return true
	if keycode == KEY_MOTION:
		_toggle_motion()
		return true
	if keycode == KEY_TEXT:
		_toggle_text()
		return true
	if keycode == KEY_TIMER:
		_next_timer_mode()
		return true
	if _title_screen and _title_screen.is_open:
		if keycode == KEY_ENTER or keycode == KEY_KP_ENTER:
			return _press(_title_screen.begin_button)
		return false
	if _overlay.visible:
		var buttons := _overlay_buttons.get_children()
		if keycode == KEY_ENTER or keycode == KEY_KP_ENTER:
			if is_typing():  # Enter on a directive still typing in shows it whole; it presses nothing, so it returns false
				finish_typing()
				return false
			return buttons.size() == 1 and _press(buttons[0])
		var n := int(keycode) - int(KEY_1)
		if keycode >= KEY_KP_1 and keycode <= KEY_KP_9:
			n = int(keycode) - int(KEY_KP_1)
		if n >= 0 and n < mini(buttons.size(), 9) and buttons.size() > 1:
			return _press(buttons[n])
		return false
	match keycode:
		KEY_APPROVE:
			return _press(_approve)
		KEY_DENY:
			return _press(_deny)
		KEY_FORGE:
			return _press(_forge)
		KEY_GLASS:
			return _press(_glass_btn)
		KEY_NOTE:
			return _take_note()
	return false


func _press(b: BaseButton) -> bool:
	if b == null or b.disabled or not b.is_visible_in_tree():
		return false
	b.pressed.emit()
	return true


# ---------- Flow ----------

## The ending is its own full-screen card (roll call on top); every other card is the centred OVERLAY_SIZE one.
func _set_overlay_full(on: bool) -> void:
	_overlay.anchor_left = 0.0 if on else 0.5
	_overlay.anchor_top = 0.0 if on else 0.5
	_overlay.anchor_right = 1.0 if on else 0.5
	_overlay.anchor_bottom = 1.0 if on else 0.5
	_overlay.offset_left = MARGIN if on else -OVERLAY_SIZE.x / 2.0
	_overlay.offset_right = -MARGIN if on else OVERLAY_SIZE.x / 2.0
	_overlay.offset_top = MARGIN if on else -OVERLAY_SIZE.y / 2.0
	_overlay.offset_bottom = -MARGIN if on else OVERLAY_SIZE.y / 2.0
	_request_fit()  # every card opens here; its words and buttons are in place by the end of the frame
	_roll_text.visible = on
	_roll_payoff.visible = on
	_roll_named.visible = on
	_ending_sky.visible = on
	_ending_emblem.visible = false  # only _show_ending shows it, once it knows the ending
	_ending_emblem.self_modulate.a = 1.0
	# Full card: the ending text takes what it needs and the roll call the rest; else the text fills the card.
	_overlay_text.fit_content = on
	_overlay_text.size_flags_vertical = Control.SIZE_SHRINK_BEGIN if on else Control.SIZE_EXPAND_FILL
	_set_sealed(false)  # every card opens pastel; only _show_directive seals it again
	_interlude.close()  # every card opens over the dimmed desk; only _show_summary opens the outside behind it
	if _lounge:
		_lounge.duck(false)  # the music comes back with every other card (next shift's intro, Start over)
	if not on:
		if _roll_tween:
			_roll_tween.kill()
		if _sky_tween:
			if _sky_tween.is_valid() and _sky_tween.is_running():
				_heartbeat.stop()  # a reveal beat or Mira's flatline never outlives the ending card
			_sky_tween.kill()
		for t: Control in _ending_words():
			t.modulate.a = 1.0
			t.self_modulate.a = 1.0
		_roll_text.visible_characters = -1
		_roll_text.text = ""
		_roll_payoff.text = ""
		_roll_named.text = ""


func _show_intro() -> void:
	_close_title()
	_set_overlay_full(false)
	_heartbeat.stop()
	_stamp_sound.stop()
	_stop_conclude()
	_stop_shake()
	_stop_tilt()
	_stop_swap_type()
	_stop_empty()
	_clear_file()
	_late_stamp = 0.0
	sim.timer_mode = GameSettings.timer_mode  # every new sim opens its first shift here
	var shift := sim.start_shift()
	_update_fuse()
	_forge.visible = sim.forge_ready
	_forge.text = sim.forge_label()
	for b: Button in [_approve, _deny, _forge]:  # three stamps share the row two had
		b.custom_minimum_size.x = STAMP_SIZE_THREE if sim.forge_ready else STAMP_SIZE.x
	case_index = 0
	_file_touched = false
	_swap_from = -1
	_title.text = "COMFORT BUREAU  -  SHIFT %d" % sim.day
	_window.smog = sim.smog()  # the window darkens shift by shift: never per stamp (desk_window.gd DECISION)
	_update_glass_button()
	_refresh_glass("")
	var rules_txt := "[b]Today's rules[/b]\n"
	for r in shift.get("rules", []):
		rules_txt += "- %s\n" % _bb_escape(String(r["text"]))
	if sim.fast_ready:
		rules_txt += "[i]%s[/i]" % _bb_escape(sim.fast_rule_line())
	_rules_text.text = rules_txt
	var changes_txt := ""
	var change_lines := sim.rule_change_lines()
	if not change_lines.is_empty():  # tell the player what changed on the rules panel the card covers
		changes_txt = "\n\n[color=#%s]%s[/color]" % [C_ACCENT.darkened(0.25).to_html(false), _bb_escape("\n".join(change_lines))]
	var recal := sim.calibration_changes()
	# On a recalibration day the card is full: the rule changes replace the SHARED intro line (it fits on day 5).
	# A shift's own welcome is never dropped.
	var has_welcome := String(sim.shift.get("welcome", "")) != ""
	var intro := sim.intro_line() if changes_txt == "" or recal.is_empty() or has_welcome else ""
	var body := _bb_escape(intro) + changes_txt if intro != "" else changes_txt.trim_prefix("\n\n")
	var warning := sim.audit_warning()  # what a wrong stamp may cost today, on a shift the inspector could come
	var last_line := _bb_escape(sim.waiting_line()) if warning == "" else "[color=#%s]%s[/color]" % [C_CITATION.to_html(false), _bb_escape(warning)]
	_overlay_text.text = "[center][b]%s[/b]\n\n%s\n\n%s[/center]" % [_bb_escape(sim.shift_title()), body, last_line]
	_clear_overlay_buttons()
	_overlay_buttons.add_child(_button("Begin shift  (Enter)", _begin_cases))
	_show_recalibration(recal)
	_overlay.visible = true
	_dim.visible = true
	_set_desk_enabled(false)
	_citation.visible = false
	_show_consequence("")
	_update_status()
	_update_concluded_slot()
	_track_sign.text = ""
	if _tracks_seen_sim != sim:
		_update_track_objects()
	SmokeTrace.say("shift %d calibration %s heartbeat %s" % [sim.day, sim.calibration_id(), sim.heartbeat_active()])


## Takes the last file off the desk, the one still leaving included: a shift's card opens over an empty desk, so
## after Start over the dead clerk's file does not lie behind the new clerk's first card.
func _clear_file() -> void:
	if _ghost_tween:
		_ghost_tween.kill()
	_ageing = false
	_file_ghost.visible = false
	_file_text.text = ""
	_file_portrait.visible = false
	_file_mark.visible = false


func _begin_cases() -> void:
	_close_title()
	_hide_recalibration()
	_overlay.visible = false
	_dim.visible = false
	_own_heart.start_loop()
	_update_track_objects()
	_lounge.start_loop()  # the music starts with the first shift's files and runs until Clock out
	_show_case()
	# The third stamp or the Fast-track has come, or gone. One line: a closed Fast-track goes first, because nothing else says so
	# (an open one stands on the rules panel, a new stamp lies under the file).
	var perk := sim.fast_notice()
	var third := sim.forge_notice()
	_show_consequence(perk if perk != "" and (third == "" or not sim.fast_ready) else third)


func _show_case() -> void:
	if case_index >= sim.cases.size():
		_empty_desk()
		if not _file_ghost.visible:  # else the last file gets its beat first (_last_file_gone)
			_show_directive()
		return
	if sim.audit_waits():  # the inspector comes before the next file, once the last one has left (_last_file_gone)
		_empty_desk()
		_file_text.text = ""  # no price of a file already stamped to hover
		_file_portrait.visible = false
		if not _file_ghost.visible:
			_show_audit()
		return
	var c: Dictionary = sim.cases[case_index]
	var concluded := sim.is_concluded(c)
	_stop_swap_type()
	_file_text.text = _file_bb(c, _file_level())
	_request_fit()
	_file_portrait.visible = bool(c["named"])
	_file_portrait.dead = concluded
	if c["named"]:
		_file_portrait.set_wear(1.0 if concluded else sim.named_wear(String(c["citizen"])))
	_file_mark.visible = concluded
	if concluded:
		_file_mark.text = sim.stamp_mark("dead")
		_file_mark.reset_size()
		_file_mark.set_anchors_and_offsets_preset(Control.PRESET_CENTER, Control.PRESET_MODE_MINSIZE)
		_file_mark.pivot_offset = _file_mark.size / 2.0
	var delay := SLIDE_DELAY + _ghost_extra if _file_ghost.visible else 0.0
	_slide_in_card(delay)
	_set_desk_enabled(not concluded)
	_stamps_row.modulate.a = 0.0 if concluded else 1.0  # no stamp buttons on a pre-stamped file
	if concluded:
		_glass_btn.disabled = true
		_stop_conclude()
		_conclude_tween = create_tween()
		_conclude_tween.tween_interval(delay + SLIDE_TIME + CONCLUDE_HOLD)
		_conclude_tween.tween_callback(_conclude_current)
	if SmokeTrace.enabled():  # where the card will settle, in canvas pixels (the slot does not move)
		var r := _file_slot.get_global_rect()
		SmokeTrace.say("file %d/%d slot %d %d %d %d viewport %d %d" % [case_index + 1, sim.cases.size(),
			r.position.x, r.position.y, r.size.x, r.size.y,
			get_viewport_rect().size.x, get_viewport_rect().size.y])


## The current file's text (BBCode) with its years, price and legend in `level`'s words ("" = today's).
func _file_bb(c: Dictionary, level := "") -> String:
	var req: Dictionary = c["request"]
	var price := sim.price_text(req, level)
	if sim.heartbeat_active() and not sim.is_concluded(c):  # no heartbeat to hear on a file whose years are spent
		price = "[url=price]%s[/url]" % _bb_escape(price)
	else:
		price = _bb_escape(price)
	var txt := "[b]FILE %d / %d[/b]\n\n" % [case_index + 1, sim.cases.size()]
	var note := sim.request_note(c)
	var folded := _folded_line(c)
	# A file with the citizen's own words, or with a folded note, drops the spacer line above the request, so the note costs no height.
	# "(returning)" only from shift 2: on shift 1 nobody at the desk has met her yet.
	txt += "[b]%s[/b]%s\nAge %d   -   District %d\nWellness %d%s%s\n%s" % [_bb_escape(String(c["name"])), "  (returning)" if c["named"] and sim.day >= 2 else "", int(c["age"]), int(c["district"]), int(c["wellness"]), YEARS_SEP, _years_bb(c, level), "" if note != "" or folded != "" else "\n"]
	txt += "Requests: [b]%s[/b]\nPrice: %s%s" % [_bb_escape(String(req["label"])), price, _pip_legend(c, level)]
	if note != "":
		txt += "\n[i]\"%s\"[/i]" % _bb_escape(note)
	var consent := sim.consent_note(c)
	if consent != "":
		txt += "\n%s" % _bb_escape(consent)
	if folded != "":
		folded = "[i]%s[/i]" % _bb_escape(folded)
		txt += "\n[color=#%s]%s[/color]" % [C_ACCENT.darkened(0.25).to_html(false), folded if sim.note_text != "" else "[url=note]%s[/url]" % folded]
	var hint := sim.hint_for(case_index)
	if hint != "":
		txt += "\n\n[color=#%s][i]%s: %s[/i][/color]" % [C_ACCENT.darkened(0.25).to_html(false), _bb_escape(sim.hint_label()), _bb_escape(hint)]
	return txt


## The words the current file shows: yesterday's level on file 1 of a reveal day until it is touched, else today's ("").
func _file_level() -> String:
	if _file_touched or case_index != 0 or case_index >= sim.cases.size():
		return ""
	if sim.is_concluded(sim.cases[case_index]):
		return ""  # a pre-stamped file 1 is never touched: its mark lands under today's words (review 12-12)
	return sim.reveal_from_level()


## The clerk touched the current file (hover on the card or its price, or a stamp; the stamp buttons take no
## focus, so a stamp hotkey is the keyboard's touch and lands only after the swap): on file 1 of a reveal day its
## words swap in place to today's. Once per shift; later files always show today's words.
func _touch_file() -> void:
	if _file_touched or _overlay.visible:  # a hover under a card (intro, directive) is not a touch
		return
	var was := _file_level()
	_file_touched = true
	if was != "" and case_index < sim.cases.size():
		var before := _file_text.get_parsed_text()
		_file_text.text = _file_bb(sim.cases[case_index])
		var old_clock := sim.clock_label(was)  # the true number, even while the shown one still counts
		_update_status()
		if not sim.clock_in_years(was) and sim.clock_in_years():  # their own account was years all along
			_show_clock_note(old_clock, C_RECAP, CLOCK_RELABEL_HOLD)
			_clock_was = old_clock
		_request_fit()
		# Only the swapped words type in: everything before the first changed character stays on the page.
		var after := _file_text.get_parsed_text()
		var at := 0
		while at < before.length() and at < after.length() and before[at] == after[at]:
			at += 1
		_stop_swap_type()
		_swap_from = at
		if at < _file_text.get_total_character_count():
			_swap_tween = _type_in(_file_text, at, null, SWAP_TYPE_MAX)


## Hover or click on the file's price (a [url=price] link from calibration "years" on).
func _inspect_price(meta: Variant, how := "hover") -> bool:
	if String(meta) != "price" or case_index >= sim.cases.size() or not sim.heartbeat_active() or sim.clock_empty():
		return false
	_touch_file()
	var req: Dictionary = sim.cases[case_index]["request"]
	var beats := int(sim.content["calibration"]["heartbeat"].get("beats", 3))
	var started := _heartbeat.play(sim.heartbeat_bpm(float(req["years_cost"])), beats)
	if started:
		SmokeTrace.say("price bpm %d beats %d via %s" % [roundi(_heartbeat.last_bpm), beats, how])
	return started


## The current file's line about a folded note; none on the demo's last shift, which has no evening to use it.
func _folded_line(c: Dictionary) -> String:
	return "" if DemoMode.ends_after(sim.content["shifts"], sim.day) else sim.note_line(c)


## Pockets the note folded behind the current file (Direction B2.2b): N, or a click on its line. Its words take
## the line's place. False (nothing happens) on any other file, under a card and while no file can be stamped.
func _take_note() -> bool:
	if _overlay.visible or _approve.disabled or _ageing or case_index >= sim.cases.size():  # _ageing: this file is not on the desk yet
		return false
	var c: Dictionary = sim.cases[case_index]
	if _folded_line(c) == "" or not sim.take_note(c):
		return false
	_file_text.text = _file_bb(c, _file_level())
	_request_fit()
	SmokeTrace.say("note taken")
	return true


## A pre-stamped file (sim.is_concluded) moves on by itself: recorded with sim.conclude (no score), its
## ghost leaves with the dead mark already on it (no slam, no sound, no flatline). Called by _conclude_tween;
## a test hook too.
func _conclude_current() -> void:
	_stop_conclude()
	# Only _show_intro (which kills this tween) puts a card up mid-shift, so the overlay check is a guard,
	# not a path: if a future card ever opens during the hold, re-arm the move-on when it closes.
	if _overlay.visible or case_index >= sim.cases.size() or not sim.is_concluded(sim.cases[case_index]):
		return
	var c: Dictionary = sim.cases[case_index]
	_touch_file()  # belt: the departing file always reads today's words
	_stop_swap_type()
	var old_text := String(_file_text.text)
	var line := sim.consequence_line(sim.conclude(c))  # nobody stamped it: clears the line
	if case_index > 0 or line != "":  # but the shift's first file leaves the word about the third stamp or the Fast-track (_begin_cases)
		_show_consequence(line)
	_play_stamp("concluded", old_text, 1.0, true)
	_file_mark.visible = false
	case_index += 1
	_update_status()
	_show_case()


func _stop_conclude() -> void:
	if _conclude_tween:
		_conclude_tween.kill()
		_conclude_tween = null


## THE one way a file gets its verdict: a pressed stamp, auto = its time ran out, or fast = the Fast-track denied it (_burn_fuse).
func _stamp(verdict: String, auto := false, fast := false) -> void:
	if case_index >= sim.cases.size():
		return
	if verdict == "forge" and not sim.forge_ready:
		return
	if _late_stamp > 0.0 and not auto and not fast:  # aimed at the file that just stamped itself, not at this unread one
		return
	if sim.clock_empty():  # the clerk is dead: nothing on this desk can be stamped again
		return
	var c: Dictionary = sim.cases[case_index]
	# Her years are already spent: the file came pre-stamped and nobody can stamp it again (slice 1b).
	if sim.is_concluded(c):
		return
	_touch_file()  # a stamp hotkey with no hover/focus still lands under today's words
	_stop_swap_type()  # ...all of them, at once
	var old_text := String(_file_text.text)
	var old_wear := _file_portrait.wear if _file_portrait.visible else -1.0
	var moved := sim.years_left(c) - sim.years_after(c, verdict)
	var entry := sim.decide(c, verdict, auto, fast)
	if auto or fast:
		_late_stamp = LATE_STAMP
		_set_desk_enabled(false)  # lets go of a stamp button held down for this file; _show_case turns them on again
		if auto:
			SmokeTrace.say("file %d approved itself" % (case_index + 1))
		else:
			SmokeTrace.say("file %d fast-tracked" % (case_index + 1))
	var dies := bool(entry["killed"])
	if not _heartbeat.is_flatlining():
		_heartbeat.stop()  # the next price beats at its own pace; a flatline plays out
	# A death gets no approval chime: the thunk, then (once the heartbeat exists) the flatline. Nor does a forged stamp: only the clerk hears that.
	_stamp_sound.play_stamp("approve" if verdict == "forge" else verdict, 0.0 if dies or verdict == "forge" else _chime_hz, _jingle_hz, StampSound.heart_blend(sim.day, _heart_full_day))
	if dies and sim.heartbeat_active():
		_heartbeat.flatline(_flat_hz, _flat_s, _flat_gain)
	var new_wear := sim.named_wear(String(c["citizen"])) if c["named"] else -1.0
	_play_stamp(verdict, old_text, old_wear, dies, auto or fast, moved, new_wear)
	_tick_years(c, verdict, old_text)
	_show_citation(sim.citation(entry), case_index + 1, sim.auto_line(entry, bool(entry["cited"])))
	if case_index + 1 < sim.cases.size() or _citation.visible:
		_update_track_objects()
	else:  # the directive card would cover it within a second: it waits for the next shift's files
		_track_sign.text = ""
	# Her approval's line goes to the Glass below (with her face), so the status bar does not repeat it.
	_show_consequence("" if verdict == "approve" and c["named"] else sim.consequence_line(entry))
	# The Glass shows her right after each approval, a little more worn each time (grey if this one took her last years).
	if verdict == "approve" and c["named"]:
		var who := String(c["citizen"])
		var line := sim.named_glass_line(who)
		if line != "":
			_refresh_glass(line, new_wear, "", dies)
			if _ageing:
				_glass_portrait.age_to(old_wear, new_wear, dies, AGE_TIME, SLAM_TIME)
	case_index += 1
	_update_status()
	_update_concluded_slot()
	_show_case()


## Fades in the last stamp's consequence line ("" clears it) under the file column: a report, not an order.
func _show_consequence(line: String) -> void:
	if _consequence_tween:
		_consequence_tween.kill()
	_consequence.text = line
	_consequence.modulate.a = 0.0
	if line == "":
		return
	_consequence_tween = create_tween()
	_consequence_tween.tween_property(_consequence, "modulate:a", 1.0, 0.3).set_delay(SLAM_TIME)


func _peek() -> void:
	if sim.peek_glass():
		_refresh_glass(_glass_cued("approved", sim.glass_peek_line()), -1.0, _glass_cued("denied", sim.glass_denied_line()))
		_glass_btn.disabled = true
		_update_glass_button()
		_update_status()
		if sim.clock_empty():
			_clock_ran_out()


## That look took the clerk's last years (Direction B1.1b): the stamps go dead at once, the music stops (the lamp
## is already out, _update_status), the flatline sounds (from the heartbeat level on), and after EMPTY_HOLD the Empty Desk ending shows.
## The other ways to run out (a directive, the end-of-shift drain) go through the summary's Clock out button.
func _clock_ran_out() -> void:
	_set_desk_enabled(false)
	_stop_conclude()
	_heartbeat.stop()
	_lounge.stop()
	_own_heart.stop()
	if sim.heartbeat_active():
		_heartbeat.flatline(_flat_hz, _flat_s, _flat_gain)
	_stop_empty()
	_empty_tween = create_tween()
	_empty_tween.tween_interval(EMPTY_HOLD)
	_empty_tween.tween_callback(_show_ending)


func _stop_empty() -> void:
	if _empty_tween:
		_empty_tween.kill()
		_empty_tween = null


## The Glass button's words from data/glass.json via ShiftSim.glass_button_label:
## "Look into the Glass: 1 look today  (G)", then "...: seen today  (G)" once the shift's one peek is spent.
func _update_glass_button() -> void:
	_glass_btn.text = sim.glass_button_label(_file_level())
	GameSkin.warn_glass_button(_glass_btn, sim.look_is_fatal())


## A Glass line with its "Yesterday: " cue when it is about last shift's stamp (ShiftSim.glass_yesterday_cue).
func _glass_cued(kind: String, line: String) -> String:
	return sim.glass_yesterday_cue(kind) + line if line != "" else ""


## portrait_wear >= 0 shows a named citizen's portrait beside the text (after approving her);
## portrait_dead greys it (the approval spent her last years).
## denied != "" shows the latest unnamed denial's line under the text (peeks only).
## Test hooks: _glass_text, _glass_denied, _glass_portrait.
func _refresh_glass(text: String, portrait_wear := -1.0, denied := "", portrait_dead := false) -> void:
	var smog := sim.smog() if sim else 0.0
	_glass_view.color = EndingSky.sky_colour(smog, C_SMOG)
	_glass_city.smog = smog
	_glass_text.text = text if text != "" else "(the %s is quiet)" % (sim.glass_noun() if sim else "City View")
	_glass_portrait.visible = portrait_wear >= 0.0
	_glass_portrait.dead = portrait_dead
	if portrait_wear >= 0.0:
		_glass_portrait.set_wear(portrait_wear)
	# Keep the words clear of the portrait and of the panel's edges.
	_glass_text.offset_left = (GLASS_PORTRAIT_SIZE.x + PAD * 2.0) if _glass_portrait.visible else float(PAD)
	_glass_text.offset_right = -PAD
	_glass_denied.text = denied
	_glass_denied.visible = denied != ""
	_glass_text.offset_bottom = -GLASS_DENIED_H if _glass_denied.visible else 0.0
	_request_fit()


## No file left: nothing to press, and only the stamped file still sliding away.
func _empty_desk() -> void:
	_set_desk_enabled(false)
	if _card_tween:
		_card_tween.kill()
	_file_card.modulate.a = 0.0


func _show_directive() -> void:
	_set_overlay_full(false)
	_empty_desk()
	if not _heartbeat.is_flatlining():
		_heartbeat.stop()  # the last file's price; a last death's flatline plays out over the card
	var d := Content.directive_by_id(sim.content, String(sim.shift.get("directive", "")))
	var txt := "[center][b]Directive from the Board[/b]\n\n%s[/center]" % _bb_escape(String(d.get("text", "")))
	var doomed := sim.doomed_line()
	if doomed != "":  # one more line, one more bit of card: large text keeps its room
		_overlay.offset_top -= DIRECTIVE_SLIP_H / 2.0
		_overlay.offset_bottom += DIRECTIVE_SLIP_H / 2.0
		txt = txt.trim_suffix("[/center]") + "\n\n[color=#%s][b]%s[/b][/color][/center]" % [GameSkin.SEALED_CITATION.to_html(false), _bb_escape(doomed)]
	# The slip under the stamps is hidden by this overlay, so repeat the last file's citation here.
	# The last STAMPED file of today (a pre-stamped, concluded file has no slip and must not hide one).
	var last := {}
	for i in range(sim.history.size() - 1, -1, -1):
		var h: Dictionary = sim.history[i]
		if int(h["day"]) != sim.day:
			break
		if h["verdict"] != "concluded":
			last = h
			break
	if not last.is_empty():
		var slip := sim.citation(last)
		var auto_line := sim.auto_line(last, not slip.is_empty())
		if not slip.is_empty():
			txt = "[color=#%s]%s[/color]\n\n%s" % [GameSkin.SEALED_CITATION.to_html(false), _citation_bbcode(slip, sim.cases.size(), false), txt]
			# Taller from the centre; the next card's _set_overlay_full puts the usual size back.
			_overlay.offset_top -= DIRECTIVE_SLIP_H / 2.0
			_overlay.offset_bottom += DIRECTIVE_SLIP_H / 2.0
		if auto_line != "":  # the last file approved itself: say so here too, on a card one more slip taller
			txt = "%s\n\n%s" % [_bb_escape(auto_line), txt]
			_overlay.offset_top -= DIRECTIVE_SLIP_H / 2.0
			_overlay.offset_bottom += DIRECTIVE_SLIP_H / 2.0
	_overlay_text.text = txt
	_set_sealed(true)
	_clear_overlay_buttons()
	var opts: Array = d.get("options", [])
	# Directive labels are long: stack them so three options fit the card's width.
	_overlay_buttons.vertical = opts.size() > 1
	for i in opts.size():
		var oid: String = opts[i]["id"]
		var key_tag := "%d  " % (i + 1) if opts.size() > 1 and i < 9 else ""
		_overlay_buttons.add_child(_button(key_tag + sim.option_label(opts[i]) + sim.option_price(opts[i]), func(): _directive_chosen(oid)))
	_overlay.visible = true
	_dim.visible = true


## The directive card's sealed room: dark panel, light ink, one blinking light, and the text typed in from the
## first character (SEALED_TYPE_PER_CHAR each, capped at SEALED_TYPE_MAX). Off restores the pastel card at
## once: ink back, every character shown, the typing stopped. The option buttons work throughout.
func _set_sealed(on: bool) -> void:
	_sealed_room.visible = on
	GameSkin.set_rich_ink(_overlay_text, GameSkin.SEALED_INK if on else C_INK)
	if _type_tween:
		_type_tween.kill()
		_type_tween = null
	_overlay_text.visible_characters = -1
	if not on:
		return
	var n := _overlay_text.get_total_character_count()
	if n <= 0:
		return
	_overlay_text.visible_ratio = 0.0
	_type_tween = create_tween()
	_type_tween.tween_property(_overlay_text, "visible_ratio", 1.0, type_time(n))
	_type_tween.tween_callback(func() -> void: _overlay_text.visible_characters = -1)


## How long a sealed-room text of n characters takes to type in.
static func type_time(n: int) -> float:
	return minf(maxf(n, 0) * GameSkin.SEALED_TYPE_PER_CHAR, GameSkin.SEALED_TYPE_MAX)


## True while the directive is still typing in.
func is_typing() -> bool:
	return _type_tween != null and _type_tween.is_valid() and _type_tween.is_running()


## Shows the whole directive at once (a click, a tap or Enter while it types).
func finish_typing() -> void:
	if _type_tween:
		_type_tween.kill()
		_type_tween = null
	_overlay_text.visible_characters = -1


## An audit (Direction B2.4, data/audit.json): one card between two files. First whose file and which stamp, then, when the
## clerk hands it over, what the inspector finds. It uses _overlay, so no fuse burns under it.
func _show_audit() -> void:
	var file := sim.audit_file()
	if file.is_empty():
		_show_case()
		return
	if not _heartbeat.is_flatlining():
		_heartbeat.stop()
	var words: Dictionary = sim.content["audit"]
	var lines: Array[String] = [sim.audit_file_line(file)]
	if bool(file["forged"]):
		lines.append(String(words["remember"]))
	_audit_card(lines, String(words["open"]), _open_audit)


func _open_audit() -> void:
	var found := sim.open_audit()
	if found.is_empty():
		return
	var file: Dictionary = found["entry"]
	var words: Dictionary = sim.content["audit"]
	var lines: Array[String] = [sim.audit_file_line(file), "\n".join(sim.audit_answer(found))]
	SmokeTrace.say("audit %s took %.2f" % [found["result"], found["took"]])
	_show_consequence("")  # the last stamp's line may just have become untrue
	if bool(found["gone"]) and bool(file["named"]):
		_refresh_glass(sim.named_glass_line(String(file["citizen"])), 1.0, "", true)
	if found["result"] != "clean":
		_stamp_sound.play_stamp("deny", 0.0, _jingle_hz, 0.0)  # the same thunk, on the clerk this time
	if sim.clock_empty():
		_lounge.stop()
		_own_heart.stop()
	if (bool(found["gone"]) or sim.clock_empty()) and sim.heartbeat_active():
		_heartbeat.flatline(_flat_hz, _flat_s, _flat_gain)
	if sim.clock_empty():
		_audit_card(lines, "Clock out  (Enter)", _show_ending)
	else:
		_audit_card(lines, String(words["back"]), _close_audit)
	_update_status()  # the clock counts to what is left
	_update_concluded_slot()


## The audit card with these paragraphs and its one button, which lies where the last one was: a press in its first
## SKIP_ARM seconds is ignored, so a double Enter skips nothing.
func _audit_card(lines: Array[String], button: String, then: Callable) -> void:
	_set_overlay_full(false)
	_overlay_text.text = "[center][b]%s[/b]\n\n%s[/center]" % [_bb_escape(String(sim.content["audit"]["title"])), _bb_escape("\n\n".join(lines))]
	_clear_overlay_buttons()
	_answered_at = Time.get_ticks_msec()
	_overlay_buttons.add_child(_button(button, func() -> void:
		if Time.get_ticks_msec() - _answered_at >= SKIP_ARM * 1000.0:
			then.call()))
	_overlay.visible = true
	_dim.visible = true


func _close_audit() -> void:
	_overlay.visible = false
	_dim.visible = false
	_show_case()


func _directive_chosen(option_id: String) -> void:
	if _late_stamp > 0.0:  # the last file just approved itself: this press was meant for it
		return
	sim.choose_directive(option_id)
	sim.end_shift()
	_show_summary()


func _show_summary() -> void:
	_set_overlay_full(false)
	_overlay.offset_top -= SUMMARY_EXTRA_H / 2.0  # the next card's _set_overlay_full puts the usual size back
	_overlay.offset_bottom += SUMMARY_EXTRA_H / 2.0
	_citation.visible = false
	# ShiftSim.shift_summary (data/shifts.json summary): counts, citations and the Board's mood; the latest
	# cited stranger's name (cited_summary_line); the quota pledged yesterday (quota_line); the reply to the directive's answer; the clerk's own clock; then
	# a blank line and Mira's visit (data/citizens.json), in italics, so she is the last thing read.
	var txt := "[center][b]%s[/b]\n\n%s" % [_bb_escape(sim.summary_title()), _bb_escape("\n".join(sim.shift_summary()))]
	var cited := sim.cited_summary_line()  # the latest unnamed file cited this shift, by name
	if cited != "":
		txt += "\n" + _bb_escape(cited)
	var quota := sim.quota_line()  # yesterday's pledge, held against today's files
	if quota != "":
		txt += "\n" + _bb_escape(quota)
	var reply := sim.directive_reply()  # what came of the answer just given, right above what it cost
	if reply != "":
		txt += "\n" + _bb_escape(reply)
	var own := sim.clock_summary_lines()  # the clerk's own pay, costs and what is left; plainly so when that is nothing
	if not own.is_empty():
		var last := _bb_escape(own.pop_back())
		txt += "".join(own.map(func(l: String) -> String: return "\n" + _bb_escape(l))) + ("\n[b]%s[/b]" % last if sim.clock_empty() else "\n" + last)
	var named := sim.named_summary_lines()
	if not named.is_empty():
		txt += "\n\n[i]%s[/i]" % _bb_escape("\n".join(named))
	var cameo := sim.cameo_summary_lines()  # Nell Lark, when denied this shift: her own italic line after Mira's
	if not cameo.is_empty():
		txt += ("\n" if not named.is_empty() else "\n\n") + "[i]%s[/i]" % _bb_escape("\n".join(cameo))
	_overlay_text.text = txt + "[/center]"
	_interlude.open(sim.smog())  # between shifts, the robot sweeps outside behind the card
	_lounge.duck(_interlude.is_open)  # outside the dome: (nearly) silence while the robot sweeps
	_clear_overlay_buttons()
	if DemoMode.ends_after(sim.content["shifts"], sim.day):  # first: a clerk who dies on the demo's last shift gets its card too
		_overlay_buttons.add_child(_button("Clock out  (Enter)", _show_demo_end))
	elif sim.is_finished():
		_overlay_buttons.add_child(_button("Clock out  (Enter)", _show_ending))
	elif sim.night_options().is_empty():
		_overlay_buttons.add_child(_button(NEXT_TEXT, _show_intro))
	else:
		_overlay_buttons.add_child(_button("%s  (Enter)" % String(sim.content["night"]["leave"]), _show_night))
	_update_status()


## Where do you go tonight? (Direction B2.2a, data/night.json) One card, keys 1, 2 (3), no timer: Enter alone picks
## nothing. The same card then answers with a line or two, and its one button opens the next shift.
func _show_night() -> void:
	_set_overlay_full(false)
	var words: Array[String] = ["[b]%s[/b]" % _bb_escape(sim.night_title())]
	var tired := sim.night_tired_line()
	if tired != "":
		words.append(_bb_escape(tired))
	_overlay_text.text = "[center]%s[/center]" % "\n\n".join(words)
	_clear_overlay_buttons()
	_overlay_buttons.vertical = true
	var opts := sim.night_options()
	for i in opts.size():
		var id := String(opts[i]["id"])
		_overlay_buttons.add_child(_button("%d  %s" % [i + 1, sim.night_label(opts[i])], func() -> void: _night_chosen(id)))
	_update_status()


func _night_chosen(option_id: String) -> void:
	if sim.choose_night(option_id).is_empty():
		return
	_set_overlay_full(false)
	_overlay_text.text = "[center][b]%s[/b]\n\n%s[/center]" % [_bb_escape(sim.night_title()), _bb_escape("\n\n".join(sim.night_answer()))]
	_clear_overlay_buttons()
	_answered_at = Time.get_ticks_msec()
	_overlay_buttons.add_child(_button(NEXT_TEXT, func() -> void:
		if Time.get_ticks_msec() - _answered_at >= SKIP_ARM * 1000.0:  # it lies where the last option was: a double click must not skip the answer
			_show_intro()))
	_update_status()  # the clock counts to what the night cost or gave


## The demo's last card (DemoMode; words in data/shifts.json demo), after the last demo shift's summary: no ending,
## no roll call, no link. In silence, like the ending. Its one button starts a fresh run; a press in the first
## SKIP_ARM seconds is ignored, so a double Enter on Clock out cannot skip the card.
func _show_demo_end() -> void:
	_lounge.stop()
	_own_heart.stop()
	_set_overlay_full(false)
	var demo: Dictionary = sim.content["shifts"]["demo"]
	_overlay_text.text = "[center][b]%s[/b]\n\n%s[/center]" % [_bb_escape(String(demo["title"])), _bb_escape("\n\n".join(PackedStringArray(demo["lines_dead" if sim.clock_empty() else "lines"])))]
	_clear_overlay_buttons()
	var opened := Time.get_ticks_msec()
	_overlay_buttons.add_child(_button(START_OVER_TEXT, func() -> void:
		if Time.get_ticks_msec() - opened >= SKIP_ARM * 1000.0:
			_start_over()))


## A fresh run from shift 1's intro card: the button of the ending and of the demo card.
func _start_over() -> void:
	if _tick_tween:
		_tick_tween.kill()
	_heartbeat.stop()
	_own_heart.stop()
	_ghost_portrait.set_dead(false)
	_glass_portrait.set_dead(false)
	sim = Game.new_run()
	_show_intro()


## THE one escape helper: every piece of data text (data/*.json, names, sim lines) that goes into a
## BBCode RichTextLabel passes through here, so a literal "[" never opens a tag. Markup is added by
## desk.gd around the escaped text, never inside data.
static func _bb_escape(t: String) -> String:
	return t.replace("[", "[lb]")


func _show_ending() -> void:
	_stop_empty()
	# Mid-shift (the clerk's clock ran out) no card is up yet; after a summary these are already so.
	_set_desk_enabled(false)
	_citation.visible = false
	_overlay.visible = true
	_dim.visible = true
	_own_heart.stop()
	_lounge.stop()  # the ending's sky, names and heartbeats play in silence
	_set_overlay_full(true)
	_show_roll_call(sim.roll_call())
	var e := sim.ending()
	# The blank line under the title is EMBLEM_LINE_FONT tall: the ending's image (EndingEmblem) is drawn in it.
	var txt := "[center][b]%s[/b]\n[font_size=%d] [/font_size]\n%s[/center]" % [_bb_escape(String(e["title"])), EMBLEM_LINE_FONT, _bb_escape(String(e["text"]))]
	# "Your choices": what the clerk did, so the ending reads as a consequence (data/endings.json recap).
	var lines := sim.recap()
	lines.append_array(sim.flag_recap())
	lines.append_array(sim.cameo_fate_lines())  # Nell Lark's fate, last in the recap (slice 2b-i-2)
	if not lines.is_empty():
		var title := String(sim.content["endings"].get("recap", {}).get("title", ""))
		txt += "\n[center][color=#%s][font_size=%d]%s%s[/font_size][/color][/center]" % [C_RECAP.to_html(false), RECAP_FONT, ("[b]%s[/b]\n" % _bb_escape(title)) if title != "" else "", _bb_escape("\n".join(lines))]
	_overlay_text.text = txt
	_ending_emblem.kind = String(e.get("emblem", ""))
	_ending_emblem.visible = EndingEmblem.KINDS.has(_ending_emblem.kind)
	_clear_overlay_buttons()
	_ending_button = _button(START_OVER_TEXT, func():
		if _reveal_skippable():  # during the reveal the button reads "Skip" and shows the card at once
			if _sky_tween.get_total_elapsed_time() >= SKIP_ARM:
				_finish_reveal()
			return
		_start_over())
	_overlay_buttons.add_child(_ending_button)
	_show_final_sky()  # last: its tween reveals what is built above
	SmokeTrace.say("ending %s dead %d reveal %.1f" % [String(e.get("id", "")), _reveal_marks.size(), _reveal_total()])


## The ending card opens on its sky alone (sim.smog(), the Glass colour): the sky fades in at full strength
## and holds, then settles to its faint tint while the words fade in over it (wordless; backlog slice 2b).
## The ending button stays usable throughout: it reads Skip until the reveal is in, then Start over.
func _show_final_sky() -> void:
	if _sky_tween:
		_sky_tween.kill()
	_ending_sky.set_smog(sim.smog())
	_ending_sky.strength = 1.0
	_ending_sky.modulate.a = 0.0
	for t: Control in _ending_words():
		t.modulate.a = 0.0
	_sky_tween = create_tween()
	_sky_tween.tween_property(_ending_sky, "modulate:a", 1.0, SKY_FADE_IN)
	_sky_tween.tween_interval(SKY_HOLD)
	_sky_tween.tween_property(_ending_sky, "strength", 0.0, SKY_SETTLE)
	for t: Control in _ending_words():
		_sky_tween.parallel().tween_property(t, "modulate:a", 1.0, SKY_SETTLE)
	_add_reveal(_sky_tween)


## Slice 2c-i: the roll call in sequence on the ending tween, after the sky settles. The card's words are
## faded in by then (modulate), but held back by self_modulate / visible_characters until their turn:
## the roll call's title, each DEAD name with one soft beat, the living and "And {n} others", the payoffs,
## Mira (flatline if she is dead), REVEAL_SILENCE, then the ending title and text.
func _add_reveal(tw: Tween) -> void:
	for t: Control in [_roll_payoff, _roll_named, _overlay_text, _ending_emblem]:
		t.self_modulate.a = 0.0
	var step := _reveal_dead_step()
	_set_skip_label(true)  # from the first frame: the sky alone is part of the reveal
	for i in _reveal_marks.size():
		tw.tween_callback(_reveal_dead_name.bind(i))
		tw.tween_interval(step)
	tw.tween_callback(_reveal_others)
	if _reveal_living > 0:
		tw.tween_interval(REVEAL_OTHERS_HOLD)
	if _has_payoffs():
		tw.tween_property(_roll_payoff, "self_modulate:a", 1.0, REVEAL_FADE)
	tw.tween_callback(_reveal_named)
	tw.tween_property(_roll_named, "self_modulate:a", 1.0, REVEAL_FADE)
	tw.tween_interval(REVEAL_SILENCE)
	tw.tween_property(_overlay_text, "self_modulate:a", 1.0, REVEAL_FADE)
	tw.parallel().tween_property(_ending_emblem, "self_modulate:a", 1.0, REVEAL_FADE)  # with its title
	tw.tween_callback(_set_skip_label.bind(false))
	tw.tween_callback(SmokeTrace.say.bind("ending revealed"))


func _has_payoffs() -> bool:
	return not _roll_payoff.text.is_empty()


## The ending button says what a click (or Enter) does now: skip the reveal, or start over.
func _set_skip_label(skip: bool) -> void:
	if is_instance_valid(_ending_button):
		_ending_button.text = SKIP_TEXT if skip else START_OVER_TEXT


func _reveal_dead_step() -> float:
	return minf(REVEAL_DEAD_STEP, REVEAL_DEAD_BUDGET / maxf(1.0, float(_reveal_marks.size())))


## Seconds from the ending card opening to the ending title fully in (test hook; <= REVEAL_MAX).
func _reveal_total() -> float:
	var t := SKY_REVEAL + _reveal_marks.size() * _reveal_dead_step()
	t += REVEAL_OTHERS_HOLD if _reveal_living > 0 else 0.0
	t += REVEAL_FADE if _has_payoffs() else 0.0
	return t + REVEAL_FADE + REVEAL_SILENCE + REVEAL_FADE


## All of the list at once, "{n} still counting down." included, scrolled into view (QA 12-09: it was read
## unseen under a long list until the roll-up).
func _reveal_others() -> void:
	_roll_text.visible_characters = -1
	if _reveal_living > 0 and not _roll_user_scrolled:
		var bar := _roll_text.get_v_scroll_bar()
		bar.value = bar.max_value - bar.page


func _reveal_dead_name(i: int) -> void:
	_roll_text.visible_characters = _reveal_marks[i]
	_scroll_to_dead_row(i)  # a long list: keep the new name in view
	_heartbeat.stop()  # each name gets its own beat, even when the names come faster than one beat
	_heartbeat.play(REVEAL_BPM, 1)


## The dead names sit in one [table], which RichTextLabel counts as ONE line, so scrolling to a name's
## line always lands on the table's top (QA 12-09). Scroll by row instead: the table's height split into
## its rows (assumes no cell wraps: ROLL_COLUMNS and the no-wrap tests keep it so), and only far enough down that the row of name i is fully in view.
func _scroll_to_dead_row(i: int) -> void:
	var table_line := _roll_text.get_character_line(_reveal_marks[i] - 1)
	var rows := ceili(_reveal_marks.size() / float(ROLL_COLUMNS))
	if table_line < 0 or rows <= 0 or _roll_user_scrolled:
		return
	var row_h := _roll_text.get_line_height(table_line) / float(rows)
	var bottom := _roll_text.get_line_offset(table_line) + (floori(i / float(ROLL_COLUMNS)) + 1) * row_h
	var bar := _roll_text.get_v_scroll_bar()
	if bottom > bar.value + bar.page:
		bar.value = bottom - bar.page


func _reveal_named() -> void:
	if _named_revealed:
		return
	_named_revealed = true
	if _reveal_named_dead and _flat_hz > 0.0:
		_heartbeat.flatline(_flat_hz, _flat_s, _flat_gain)


## Enter (or a click) skips the reveal while any of it is still running, the sky alone included (Ending
## polish (a): an early Enter used to start over and wipe the ending unseen). Afterwards Enter starts over.
func _reveal_skippable() -> bool:
	return _sky_tween != null and _sky_tween.is_valid() and _sky_tween.is_running()


## Shows the whole ending card at once (Enter during the reveal); the roll-up follows after its usual pause.
func _finish_reveal() -> void:
	_sky_tween.kill()
	_ending_sky.modulate.a = 1.0
	_ending_sky.strength = 0.0
	for t: Control in _ending_words():
		t.modulate.a = 1.0
		t.self_modulate.a = 1.0
	_ending_emblem.self_modulate.a = 1.0
	_roll_text.visible_characters = -1
	_set_skip_label(false)
	if not _heartbeat.is_flatlining():
		_heartbeat.stop()
	_reveal_named()  # a skip still lets a dead Mira flatline (once)
	if _roll_tween and _roll_tween.is_valid():
		_queue_roll_up()


## Rolls the list up after the usual pause (an earlier roll-up, waiting or moving, gives way).
func _queue_roll_up() -> void:
	if _roll_tween:
		_roll_tween.kill()
	_rolling_up = false
	_roll_tween = create_tween()
	_roll_tween.tween_interval(ROLL_SCROLL_DELAY)
	_roll_tween.tween_callback(_roll_up)


## The ending card's words, faded in over the final sky (the buttons are not among them).
func _ending_words() -> Array[Control]:
	return [_roll_text, _roll_payoff, _roll_named, _overlay_text]


## The roll call (ShiftSim.roll_call): the ending's own opening line if any, title, the dead among the approved unnamed names in ROLL_COLUMNS
## columns (scrolls when long), the living as one count line (roll_call.others), then the directives' payoff lines, then the named citizen alone underneath, so Mira is the
## last name read before the ending.
func _show_roll_call(rc: Dictionary) -> void:
	if _roll_tween:
		_roll_tween.kill()
	_roll_text.text = ""
	_roll_payoff.text = ""
	_roll_named.text = ""
	_roll_text.visible_characters = -1
	_request_fit()
	_roll_dead.clear()
	_reveal_marks.clear()
	_reveal_living = 0
	_reveal_named_dead = false
	_named_revealed = false
	_roll_user_scrolled = false
	if rc.is_empty():
		_roll_text.visible = false
		_roll_payoff.visible = false
		_roll_named.visible = false
		return
	var opening := String(rc.get("opening", ""))
	var txt := "[center][b][font_size=%d]%s[/font_size][/b]\n[/center]" % [OPENING_FONT, _bb_escape(opening)] if opening != "" else ""
	txt += "[center][b]%s[/b][/center]\n" % _bb_escape(String(rc["title"]))
	var lines: Array = rc["lines"]
	var dead: Array = rc.get("dead", [])
	# The dead each in full (ink), in desk order; the living are only counted (roll_call.others) since Ending polish (b).
	var dead_lines: Array[String] = []
	var living_lines: Array[String] = []
	for i in lines.size():
		if i < dead.size() and bool(dead[i]):
			dead_lines.append(String(lines[i]))
		else:
			living_lines.append(String(lines[i]))
	_roll_dead = dead_lines
	_reveal_living = living_lines.size()
	# No dead names: the list is just the title and the count, so it shrinks to fit and leaves no gap (QA 12-09).
	_roll_text.size_flags_vertical = Control.SIZE_EXPAND_FILL if not dead_lines.is_empty() else Control.SIZE_SHRINK_BEGIN
	_roll_text.custom_minimum_size.y = ROLL_MIN_H if not dead_lines.is_empty() else 0.0
	_roll_text.fit_content = dead_lines.is_empty()
	# Ending polish (b): only the dead are named; the living are a count ("{n} still counting down.").
	if not dead_lines.is_empty():
		txt += "[table=%d]" % ROLL_COLUMNS
		for i in dead_lines.size():
			var gap := 0 if i % ROLL_COLUMNS == ROLL_COLUMNS - 1 else ROLL_COLUMN_GAP
			txt += "[cell expand=1 padding=0,0,%d,0][color=#%s]%s[/color][/cell]" % [gap, C_ROLL_DEAD.to_html(false), _bb_escape(dead_lines[i])]
		for i in range((ROLL_COLUMNS - dead_lines.size() % ROLL_COLUMNS) % ROLL_COLUMNS):
			txt += "[cell expand=1] [/cell]"
		txt += "[/table]"
	var others := String(sim.content["endings"].get("roll_call", {}).get("others", "")) if sim else ""
	if _reveal_living > 0 and others != "":
		txt += "\n[center][i]%s[/i][/center]" % _bb_escape(others.replace("{n}", str(_reveal_living)))
	_roll_text.text = txt
	_roll_text.scroll_to_line(0)
	# Where each dead name ends in the parsed text: the reveal shows the title, then one more name per beat.
	var parsed := _roll_text.get_parsed_text()
	var at := parsed.find(String(rc["title"])) + String(rc["title"]).length()
	_roll_text.visible_characters = at if not lines.is_empty() else -1
	for l: String in dead_lines:
		var f := parsed.find(l, at)
		if f < 0:
			break
		at = f + l.length()
		_reveal_marks.append(at)
	var nd: Array = rc.get("named_dead", [])
	_reveal_named_dead = not nd.is_empty() and bool(nd[-1])  # one named citizen (Mira) today; revisit for a second
	var payoffs: Array[String] = rc.get("payoffs", [] as Array[String])
	_roll_payoff.text = "[center][i]%s[/i][/center]" % _bb_escape("\n".join(payoffs)) if not payoffs.is_empty() else ""
	_roll_payoff.visible = not payoffs.is_empty()
	# Each named citizen's line, then her fate under it in italics (not in the recap: said once, 2c-ii).
	var named_txt := ""
	var fates: Array = rc.get("fates", [])
	for i in (rc["named"] as Array).size():
		named_txt += ("\n" if i > 0 else "") + "[b]%s[/b]" % _bb_escape(String(rc["named"][i]))
		if i < fates.size() and String(fates[i]) != "":
			named_txt += "\n[i][font_size=%d]%s[/font_size][/i]" % [RECAP_FONT, _bb_escape(String(fates[i]))]
	_roll_named.text = "[center]%s[/center]" % named_txt
	_rolling_up = false
	_roll_tween = create_tween()
	_roll_tween.tween_interval(_reveal_total() + ROLL_SCROLL_DELAY)  # counted from when the whole reveal is in
	_roll_tween.tween_callback(_roll_up)


## Rolls a roll call that overflows its space up to its last row, once (the player can still scroll back).
func _roll_up() -> void:
	var bar := _roll_text.get_v_scroll_bar()
	var over := bar.max_value - bar.page - bar.value
	if over <= 1.0 or not _roll_text.visible:
		return
	if GameSettings.reduced_motion:  # same last row, without the scroll (no key scrolls the list)
		bar.value = bar.max_value - bar.page
		return
	_rolling_up = true
	_roll_tween = create_tween()
	_roll_tween.tween_property(bar, "value", bar.max_value - bar.page, over * ROLL_SCROLL_PER_PX)


func _update_status() -> void:
	# The shift and the files still waiting (ShiftSim.status_line): the sky in the Glass panel shows the
	# planet, the heartbeat is heard on the price.
	_status.text = sim.status_line()
	# Every score change passes here (stamp, Glass, directive, night, new shift): the loop's next phrase plays at it.
	_lounge.bpm = sim.tempo_bpm()
	_lamp.flicker = sim.lamp_flicker()
	_lamp.out = sim.clock_empty()  # the clerk is dead: the lamp goes out (a new run lights it again)
	_update_clock()


## The clerk's own clock (Direction B1.2): the number, what just moved it, the Glass look's price, the heartbeat and
## the dimmed edges. File 1 of the "years" shift still shows yesterday's credits until it is touched (_file_level).
func _update_clock() -> void:
	var now := float(sim.scores["clock"])
	var danger := sim.clock_danger()
	if _clock_seen_sim != sim:
		_stop_clock_roll()
		_clock_shown = now
	elif not is_equal_approx(now, _clock_seen):  # the number counts there, never jumps (_clock_seen moves below)
		_stop_clock_roll()
		_roll_clock_tween = create_tween()
		_roll_clock_tween.tween_method(_show_clock_at, _clock_shown, now, CLOCK_ROLL).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_show_clock_at(_clock_shown)
	_clock.visible = _clock.text != ""
	GameSkin.ink_clock(_clock, C_CITATION if danger > 0.0 else C_INK)
	if _clock_seen_sim != sim:  # another run: nothing moved, the desk only shows a new clerk
		_hide_clock_tick()
	elif not is_equal_approx(now, _clock_seen):
		_show_clock_tick(now - _clock_seen)
	_clock_seen_sim = sim
	_clock_seen = now
	_update_glass_button()
	_edge_dim.strength = danger
	_own_heart.follow(sim.own_heart())
	if sim.clock_empty():
		_own_heart.stop()


func _show_clock_at(years: float) -> void:
	_clock_shown = years
	_clock.text = sim.clock_label(_file_level(), years)


func _stop_clock_roll() -> void:
	if _roll_clock_tween:
		_roll_clock_tween.kill()
		_roll_clock_tween = null


## "+9 CC" (green) or "-20 CC" (red) under the clock for a moment; it rises a little unless motion is reduced.
func _show_clock_tick(change: float) -> void:
	var was := "" if sim.clock_empty() else _clock_was  # a dead clerk has no account left to show
	var words := ("+" if change > 0.0 else "-") + sim.clock_amount(change, _file_level())
	_show_clock_note(words if was == "" else "%s   %s" % [was, words], C_GOOD.darkened(0.3) if change > 0.0 else C_CITATION, CLOCK_TICK_HOLD if was == "" else CLOCK_RELABEL_HOLD)
	_clock_was = was


func _show_clock_note(words: String, ink: Color, hold: float) -> void:
	_hide_clock_tick()
	if not _clock.visible:
		return
	_clock_tick.text = words
	GameSkin.ink_clock(_clock_tick, ink)
	var need := _clock_tick.get_minimum_size()
	_clock_tick.offset_right = _clock.offset_right  # under the number, right ends in line
	_clock_tick.offset_left = _clock_tick.offset_right - need.x
	_clock_tick.offset_bottom = CLOCK_TICK_DROP
	_clock_tick.offset_top = CLOCK_TICK_DROP - need.y
	_clock_tick.modulate.a = 1.0
	_clock_tick.visible = true
	_clock_tween = create_tween()
	if not GameSettings.reduced_motion:
		var y := _clock_tick.position.y
		_clock_tween.tween_property(_clock_tick, "position:y", y, 0.25).from(y + 6.0).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_clock_tween.tween_interval(hold)
	_clock_tween.tween_property(_clock_tick, "modulate:a", 0.0, 0.4)
	_clock_tween.tween_callback(_hide_clock_tick)


func _hide_clock_tick() -> void:
	if _clock_tween:
		_clock_tween.kill()
		_clock_tween = null
	_clock_tick.visible = false
	_clock_tick.text = ""
	_clock_was = ""


# --- Test contract (docs/TEST_CONTRACT.md) ---------------------------------------------------------
# Read-only views of what the desk SHOWS, for tests. They read the displayed widgets (never the sim), so
# a test that uses them still proves the player sees it; a visual change (e.g. pips drawn as shapes) only
# has to keep these answers true.

## The years line on the current file: {"line": plain text (escapes undone, no BBCode), "red": shown in
## citation red}. "line" is "" when the file shows no years line.
func shown_years() -> Dictionary:
	return _years_shown_in(String(_file_text.text))


## The same for the departing (ghost) file, i.e. after an approval's count-down.
func ghost_years() -> Dictionary:
	return _years_shown_in(String(_ghost_text.text))


## The current file as the player reads it: BBCode stripped, escapes undone (pip shapes are images, so they
## are not in it; use shown_years() for those).
func shown_file() -> String:
	return _file_text.get_parsed_text()


## The status bar's text.
func shown_status() -> String:
	return _status.text


## What just moved the clerk's clock, "+9 CC" ("" when nothing shows).
func shown_clock_tick() -> String:
	return _clock_tick.text if _clock_tick.visible else ""


## The clerk's clock as the desk shows it, right of the title.
func shown_clock() -> String:
	return _clock.text if _clock.visible else ""


## How hard the desk lamp flickers (0 = steady).
func shown_lamp_flicker() -> float:
	return _lamp.flicker


## The smog the wall window shows (set when the shift began).
func shown_window_smog() -> float:
	return _window.smog


## The consequence line right of the status bar ("" when none).
func shown_consequence() -> String:
	return _consequence.text


## The Glass label's text (the peek line, or the quiet line), also before any peek, so a check can prove
## what the Glass would show.
func shown_glass() -> String:
	return _glass_text.text


## The denied line under the Glass peek line; "" when it is hidden.
func shown_glass_denied() -> String:
	return _glass_denied.text if _glass_denied.visible else ""


## The overlay card's text (intro, directive, summary or ending card), whether or not the overlay is up and
## also mid-reveal: BBCode stripped, escapes undone. The roll call and Mira's ending line are separate widgets.
func shown_card() -> String:
	return _overlay_text.get_parsed_text()


## The ending card's button label ("Skip" during the names reveal, else "Start over"); "" when there is no
## ending button, it was taken off the row (a later card cleared the buttons), or it or its row is hidden.
## Like shown_card(), it ignores whether the overlay itself is up.
func shown_ending_button() -> String:
	if not is_instance_valid(_ending_button) or _ending_button.get_parent() != _overlay_buttons:
		return ""
	if not _ending_button.visible or not _overlay_buttons.visible:
		return ""
	return _ending_button.text


## The roll call list on the ending card (title, the dead names, the living count line) as the player reads
## it once revealed: BBCode stripped, escapes undone, the whole list also mid-reveal (visible_characters is
## reveal timing, not content); "" when the list is hidden. Like shown_card(), it ignores whether the overlay
## itself is up.
func shown_roll_call() -> String:
	return _roll_text.get_parsed_text() if _roll_text.visible else ""


## The named citizen's line under the roll call (Mira, and her fate), parsed the same way; "" when hidden.
func shown_roll_named() -> String:
	return _roll_named.get_parsed_text() if _roll_named.visible else ""


## The years segment of a file's BBCode: the "Wellness N" row, after YEARS_SEP.
func _years_shown_in(txt: String) -> Dictionary:
	var out := {"line": "", "red": false}
	var at := txt.find("\nWellness ")
	if at < 0:
		return out
	var end := txt.find("\n", at + 1)
	var row := txt.substr(at + 1, (end if end >= 0 else txt.length()) - at - 1)
	var sep := row.find(YEARS_SEP)
	if sep < 0:
		return out
	var seg := row.substr(sep + YEARS_SEP.length())
	var red_open := "[color=#%s]" % C_CITATION.to_html(false)
	if seg.begins_with(red_open) and seg.ends_with("[/color]"):
		out["red"] = true
		seg = seg.substr(red_open.length(), seg.length() - red_open.length() - "[/color]".length())
	out["line"] = PipShapes.to_glyphs(seg).replace("[lb]", "[")  # pip shapes read back as the sim's glyphs
	return out
