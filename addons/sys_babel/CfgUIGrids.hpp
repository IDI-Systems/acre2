class CfgUIGrids {
    class IGUI {
        class Presets {
            class Arma3 {
                class Variables {
                    grid_ACRE_subtitles[] = {
                        {
                            QUOTE(SUBTITLES_DEFAULT_X),
                            QUOTE(SUBTITLES_DEFAULT_Y),
                            QUOTE(SUBTITLES_DEFAULT_W),
                            QUOTE(SUBTITLES_DEFAULT_H)
                        },
                        QUOTE(GRID_W),
                        QUOTE(GRID_H)
                    };
                };
            };
        };

        class Variables {
            class grid_ACRE_subtitles {
                displayName = CSTRING(subtitlesGrid_displayName);
                description = CSTRING(subtitlesGrid_description);
                preview = QPATHTOF(data\subtitles_preview_ca.paa);
                saveToProfile[] = {0, 1};
                canResize = 0;
            };
        };
    };
};
