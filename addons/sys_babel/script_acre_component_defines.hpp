// voice volume (api), selectable voice curve scale, 0.1 (whisper) to 1.3 (shout)
#define VOICE_SCALE_WHISPER     0.1
#define VOICE_SCALE_NORMAL      0.7
#define VOICE_SCALE_SHOUT       1.3

// how often the own voice volume and language are checked and published, in seconds
#define PUBLISH_INTERVAL        1

// speaking types that make a voice audible near the speaker
#define SPEAKING_TYPES_NEARBY   [SPEAKING_TYPE_DIRECT, SPEAKING_TYPE_RADIO, SPEAKING_TYPE_INTERCOM]

// icon and radio line stay this long after the speaker stopped, in seconds
#define LINGER_TIME             1.5
// a speaker whose stop event never arrives (connection lost mid-sentence) is dropped after this time, in seconds
#define SPEAKING_TIMEOUT        120

// nearby speakers settings, normal and in the Zeus interface: how the language of a nearby speaker is shown
// - above the speaker's head, see FUNC(getIcons)
#define STYLE_OFF               0
#define STYLE_BUBBLE            1
#define STYLE_TEXT              2
#define STYLE_MARKER            3
#define STYLE_DEFAULT           STYLE_BUBBLE
// - on the HUD
#define HUD_OFF                 0
#define HUD_NOTIFICATION        1
#define HUD_SUBTITLES           2
// sides whose speakers are shown, and the getFriend value from which on the engine sees a side as friendly
#define SIDES_OWN               0
#define SIDES_ALLIED            1
#define SIDES_EVERYONE          2
#define SIDE_FRIENDLY           0.6
// notification: seconds on screen, most at once (ACRE's list has room for 5)
#define NOTIFICATION_TIME       2
#define NOTIFICATIONS_MAX       3

// subtitles: most lines at once, voice curve scale below which it is a whisper and above which it is a shout
#define SUBTITLES_MAX           4
#define SUBTITLE_WHISPER        0.35
#define SUBTITLE_SHOUT          1.05
// lowest opacity behind a wall, unless it is hidden there
#define SUBTITLE_WALL_MIN       0.45
// two lines swap when the upper speaker is this many times nearer, for this long in seconds
#define SUBTITLE_SWAP_FACTOR    1.25
#define SUBTITLE_SWAP_TIME      2
// arrow: steps in degrees, and how far beyond the border of a step a speaker has to be for the next one
#define SUBTITLE_STEP           45
#define SUBTITLE_HYSTERESIS     8
// cell of the game's interface grid
#define GRID_W                  (((safeZoneW / safeZoneH) min 1.2) / 40)
#define GRID_H                  ((((safeZoneW / safeZoneH) min 1.2) / 1.2) / 25)
// layout in grid rows and columns: height of a line; the box in the layout editor, just above the line of the game's
// title text; how much higher in aircraft. The lines stay below this share of the screen height
#define SUBTITLE_LINE           1.5
#define SUBTITLES_DEFAULT_W     (8 * GRID_W)
#define SUBTITLES_DEFAULT_H     (6 * GRID_H)
#define SUBTITLES_DEFAULT_X     (safeZoneX + safeZoneW / 2 - 4 * GRID_W)
#define SUBTITLES_DEFAULT_Y     (safeZoneY + safeZoneH - 14.6 * GRID_H)
#define SUBTITLES_AIRCRAFT      3.4
#define SUBTITLES_TOP           0.55

// icon opacity with distance: full up to this share of the range, then down to 0 at its edge
#define ICON_FADE_START         0.25
// icon size with distance: full size up to this many metres, then (ICON_SIZE_DISTANCE / distance) ^ ICON_SIZE_FALLOFF,
// but never below ICON_SIZE_MIN. By the real distance, not the share of the range: a shout carries farther, and its icon
// would otherwise be bigger than that of a closer speaker
#define ICON_SIZE_DISTANCE      10
#define ICON_SIZE_FALLOFF       0.75
#define ICON_SIZE_MIN           0.3
// icon size by voice volume, at the same distance: when whispering, when shouting (normal volume: 1).
// With the falloff above, a shout looks as big as a normal voice at about three quarters of the distance
#define ICON_SIZE_WHISPER       0.6
#define ICON_SIZE_SHOUT         1.25
// text size without a bubble around it, compared to the text in the bubble
#define ICON_TEXT_SCALE_TEXT    1.6
#define ICON_TEXT_SCALE_MARKER  1.15

// the game's default vertical field of view (fovTop in the player's profile), the icon layout is made for it
#define FOV_DEFAULT             0.75

// line of sight: seconds between two checks of a speaker, seconds for a full fade in or out
#define SIGHT_INTERVAL          0.3
#define SIGHT_FADE_TIME         0.3

// Zeus view: display of the Zeus interface, and the value published while the mission has no Babel languages
#define ZEUS_DISPLAY            312
#define LANGUAGE_NONE           -1
// type of a text field, see ctrlType
#define CTRL_TYPE_EDIT          2
// Zeus tags setting: never, while the key is held, always
#define ZEUS_TAGS_OFF           0
#define ZEUS_TAGS_KEY           1
#define ZEUS_TAGS_ALWAYS        2

// unconscious unit (ACE and vanilla): its player is unaware of what goes on, its voice is muted
#define IS_UNCONSCIOUS(unit)    (lifeState (unit) isEqualTo "INCAPACITATED")
// Zeus view, tag by distance to the camera in metres: hidden beyond the range, fading out over its second half;
// ZEUS_SIZE up to ZEUS_SIZE_DISTANCE, then smaller, but never below the share ZEUS_SIZE_MIN of it
#define ZEUS_RANGE              600
#define ZEUS_SIZE               0.9
#define ZEUS_SIZE_DISTANCE      50
#define ZEUS_SIZE_MIN           0.5
#define ZEUS_TAG_SIZE(distance) (ZEUS_SIZE * (sqrt (ZEUS_SIZE_DISTANCE / ((distance) max ZEUS_SIZE_DISTANCE)) max ZEUS_SIZE_MIN))
#define ZEUS_OPACITY            0.9
// all languages: the full row only up to this distance, beyond it only the current language
#define ZEUS_ALL_RANGE          60
// shift on the screen, in UI units per size unit: tag to the right of the head, the player's next language to the right
// of it, next row of the same vehicle below
#define ZEUS_OFFSET_X           0.029
#define ZEUS_ROW_OFFSET         0.048
#define ZEUS_STACK_OFFSET       0.037

// radio HUD: most lines at once, fallback picture for a radio without one
#define RADIO_HUD_MAX           8
#define RADIO_HUD_ICON          "\a3\ui_f\data\IGUI\Cfg\simpleTasks\types\radio_ca.paa"

// default colors, sand tones of the ACRE2 logo - base: known bubble, text, lit headset ear;
// contrast: unknown bubble, text on the known bubble, unlit ear. Fully opaque - the opacity setting sets the transparency
#define COLOR_SAND_LIGHT        [0.965, 0.875, 0.549, 1]
#define COLOR_SAND_DARK         [0.235, 0.212, 0.114, 1]
// unknown language without a bubble: the dark color can't be read there
#define COLOR_UNKNOWN           [0.91, 0.91, 0.894, 1]

#define ICON_BUBBLE             QPATHTOF(data\bubble_ca.paa)
// marker: arrow down with a dark outline, below the text
#define ICON_MARKER             QPATHTOF(data\marker_ca.paa)
// subtitles: arrow, pointing up
#define ICON_ARROW              QPATHTOF(data\arrow_ca.paa)
// Zeus tag: plate without a tail, the text fits it with the same size and offset as in the speech bubble
#define ICON_ZEUS_TAG           QPATHTOF(data\tag_ca.paa)
// radio HUD headset: whole headset, halves with a soft edge for the ear the radio plays on
#define ICON_HEADSET            QPATHTOF(data\headset_ca.paa)
#define ICON_HEADSET_LEFT       QPATHTOF(data\headset_left_ca.paa)
#define ICON_HEADSET_RIGHT      QPATHTOF(data\headset_right_ca.paa)

#define ICON_TEXT_FONT          "RobotoCondensedBold"
