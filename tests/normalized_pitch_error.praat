form Normalized pitch error test
    sentence Input_folder
    sentence Output_folder
    sentence Case
endform

tier$ = "syllable"
if case$ = "settings failure"
    varsDir$ = preferencesDirectory$ + "/plugin_AERoPlot/data/vars/"
    @normalizedPitchSettingsLoad: varsDir$
    input_folder$ = input_folder$ + "/missing"
    @normalizedPitchSettingsRun: "../plotScripts/normalizePitchContours.praat", varsDir$
    exitScript: "Expected the input folder to be missing."
elsif case$ = "missing palette"
    @normalizedPitchPalette: input_folder$ + "/", "missing"
    exitScript: "Expected the palette to be missing."
elsif case$ = "invalid rgb"
    @normalizedPitchPalette: input_folder$ + "/", "invalid_rgb"
    exitScript: "Expected invalid RGB values to be rejected."
elsif case$ = "undefined settings"
    @normalizedPitchBatch: input_folder$, tier$, 20, undefined, 400, 0, 15, 0.03, 0.45, 0.01, 0.35, 0.14,
    ... output_folder$, 0, 0, 1, 999, 0
    exitScript: "Expected undefined pitch settings to be rejected."
elsif case$ = "no voiced samples"
    @normalizedPitchBatch: input_folder$, tier$, 1, 60, 400, 0, 15, 0.03, 0.45, 0.01, 0.35, 0.14,
    ... output_folder$, 0, 0, 1, 19, 0
    exitScript: "Expected the requested sample point to be unvoiced."
elsif case$ = "invalid colour names"
    @normalizedPitchManageColours: 2, 7, "invalid_names"
    exitScript: "Expected invalid colour names to be rejected."
elsif case$ = "missing tier"
    tier$ = "missing"
elsif case$ = "mismatched intervals"
    grid = Create TextGrid: 0, 1, "syllable", ""
    Insert boundary: 1, 0.1
    Insert boundary: 1, 0.9
    Set interval text: 1, 2, "one"
    Save as text file: input_folder$ + "/rep2.TextGrid"
    removeObject: grid
elsif case$ = "unvoiced"
    sound = Create Sound from formula: "silent", 1, 0, 1, 16000, "0"
    Save as WAV file: input_folder$ + "/rep2.wav"
    removeObject: sound
endif
@normalizedPitchBatch: input_folder$, tier$, 20, 60, 400, 0, 15, 0.03, 0.45, 0.01, 0.35, 0.14,
... output_folder$, 0, 0, 1, 999, 0

include ../plotScripts/_ui_common.praat
include ../plotScripts/_aeroplotFns.praat
include ../plotScripts/_genFnBank.praat
include ../plotScripts/_normalized_pitch_settings.praat
include ../plotScripts/_normalized_pitch.praat
