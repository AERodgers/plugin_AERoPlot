form Normalized pitch form test
    sentence Test_folder
    sentence Isolated_preferences_folder
endform

test_folder$ = replace$(test_folder$, "\", "/", 0)
isolated_preferences_folder$ = replace$(isolated_preferences_folder$, "\", "/", 0)
actualPreferences$ = replace$(preferencesDirectory$, "\", "/", 0)
if actualPreferences$ != isolated_preferences_folder$
    exitScript: "Run this test with --pref-dir set to the isolated preferences folder."
endif
if folderExists(test_folder$)
    exitScript: "Choose a test folder that does not already exist."
endif
createFolder: test_folder$
input$ = test_folder$ + "/input"
explicit$ = test_folder$ + "/explicit output"
createFolder: input$
createFolder: actualPreferences$ + "/plugin_AERoPlot"
createFolder: actualPreferences$ + "/plugin_AERoPlot/data"
varsDir$ = actualPreferences$ + "/plugin_AERoPlot/data/vars/"
createFolder: varsDir$
@normalizedPitchSettingsLoad: varsDir$
assert input_folder$ = "" and interval_tier$ = "syllable"
assert points_per_interval = 20 and smoothing_bandwidth_Hz = 999
assert output_folder$ = "" and colour_scheme = 1 and png_resolution = 1
input_folder$ = input$
interval_tier$ = "words with spaces"
points_per_interval = 12
pitch_floor_Hz = 95
pitch_ceiling_Hz = 300
pitch_time_step_seconds = 0.01
maximum_candidates = 17
silence_threshold = 0.02
voicing_threshold = 0.5
octave_cost = 0.02
octave_jump_cost = 0.4
voiced_unvoiced_cost = 0.2
smoothing_bandwidth_Hz = 19
warn_about_possible_octave_jumps = 0
colour_scheme = 7
other_palette_name$ = "custom palette"
output_folder$ = explicit$
save_individual_plots = 0
save_superimposed_plot = 1
png_resolution = 2
@writeVars: varsDir$, "normalized_pitch_ui.var"
@normalizedPitchSettingsLoad: varsDir$
assert input_folder$ = input$ and interval_tier$ = "words with spaces"
assert points_per_interval = 12 and pitch_floor_Hz = 95 and pitch_ceiling_Hz = 300
assert pitch_time_step_seconds = 0.01 and maximum_candidates = 17
assert silence_threshold = 0.02 and voicing_threshold = 0.5
assert octave_cost = 0.02 and octave_jump_cost = 0.4 and voiced_unvoiced_cost = 0.2
assert smoothing_bandwidth_Hz = 19 and warn_about_possible_octave_jumps = 0
assert colour_scheme = 7 and other_palette_name$ = "custom palette"
assert output_folder$ = explicit$ and save_individual_plots = 0
assert save_superimposed_plot = 1 and png_resolution = 2
output_folder$ = ""
@writeVars: varsDir$, "normalized_pitch_ui.var"
@normalizedPitchSettingsLoad: varsDir$
assert output_folder$ = "" and input_folder$ = input$
for rep to 5
    name$ = "rep_" + string$(rep)
    if rep = 5
        name$ = "superimposed"
    endif
    sound = Create Sound from formula: name$, 1, 0, 1, 16000, "0.5*sin(2*pi*120*x)"
    Save as WAV file: input$ + "/" + name$ + ".wav"
    grid = Create TextGrid: 0, 1, "syllable", ""
    Insert boundary: 1, 0.14
    Insert boundary: 1, 0.18
    Insert boundary: 1, 0.38
    Insert boundary: 1, 0.58
    Insert boundary: 1, 0.71
    Insert boundary: 1, 0.86
    Set interval text: 1, 1, "Then"
    Set interval text: 1, 2, "the"
    Set interval text: 1, 3, "Sun_1"
    Set interval text: 1, 4, "shone"
    Set interval text: 1, 5, "out"
    Set interval text: 1, 6, "warm#2"
    Set interval text: 1, 7, "ly"
    Save as text file: input$ + "/" + name$ + ".TextGrid"
    removeObject: sound, grid
endfor

interval_tier$ = "syllable"
colour_scheme = 3
other_palette_name$ = ""
output_folder$ = test_folder$ + "/remembered output"
save_individual_plots = 0
save_superimposed_plot = 0
@normalizedPitchSettingsRun: "../plotScripts/normalizePitchContours.praat", varsDir$
assert fileReadable(output_folder$ + "/normalized_pitch/rep_1_normalized_pitch.tsv")
@normalizedPitchSettingsLoad: varsDir$
assert input_folder$ = input$ and interval_tier$ = "syllable" and colour_scheme = 3
assert output_folder$ = test_folder$ + "/remembered output"
assert save_individual_plots = 0 and save_superimposed_plot = 0
sentinel = Create Sound from formula: "selection sentinel", 1, 0, 0.1, 16000, "0"
asserterror no tier matches
runScript: "../plotScripts/normalizePitchContours.praat", input$, "missing", 20,
... 60, 400, 0, 15, 0.03, 0.45, 0.01, 0.35, 0.14, 999, 0,
... "Current AERoPlot palette", "", explicit$, 0, 0, "300 dpi"
assert numberOfSelected() = 1 and selected("Sound") = sentinel
removeObject: sentinel
settingsBefore$ = readFile$(varsDir$ + "normalized_pitch_ui.var")
asserterror Input folder does not exist
runScript: "normalized_pitch_error.praat", input$, explicit$, "settings failure"
assert readFile$(varsDir$ + "normalized_pitch_ui.var") = settingsBefore$

paletteDir$ = actualPreferences$ + "/plugin_AERoPlot/data/palettes/"
customPalette$ = paletteDir$ + "custom_test.palette"
writeFileLine: customPalette$, "['rgb(255,0,0)','rgb(255,255,255)','rgb(0,0,0)']"
appendFileLine: customPalette$, "Red,White,Black"
customBefore$ = readFile$(customPalette$)
@normalizedPitchManageColours: 2, 7, "custom_test"
@normalizedPitchPalette: paletteDir$, "current"
assert normalizedPitchPalette.colour$[1] = "{0,0,0}"
assert normalizedPitchPalette.colour$[2] = "{1.000,0,0}"
assert normalizedPitchPalette.colour$[3] = "{1.000,1.000,1.000}"
assert colour_scheme = 1 and readFile$(customPalette$) = customBefore$
@normalizedPitchManageColours: 3, 7, "custom_test"
@normalizedPitchPalette: paletteDir$, "current"
assert normalizedPitchPalette.colour$[1] = "{1.000,1.000,1.000}"
assert normalizedPitchPalette.colour$[2] = "{0,0,0}"
assert normalizedPitchPalette.colour$[3] = "{1.000,0,0}"
assert readFile$(customPalette$) = customBefore$
@normalizedPitchManageColours: 5, 1, ""
assert readFile$(paletteDir$ + "current.palette") = readFile$(paletteDir$ + "Adjusted_CB_Qualitative_Set1.palette")
invalidPalette$ = paletteDir$ + "invalid_names.palette"
writeFileLine: invalidPalette$, "['rgb(255,0,0)','rgb(0,0,0)']"
appendFileLine: invalidPalette$, "Red"
invalidBefore$ = readFile$(invalidPalette$)
currentBefore$ = readFile$(paletteDir$ + "current.palette")
asserterror Colour names do not match colour values
runScript: "normalized_pitch_error.praat", input$, explicit$, "invalid colour names"
assert readFile$(invalidPalette$) = invalidBefore$
assert readFile$(paletteDir$ + "current.palette") = currentBefore$

runScript: "../plotScripts/normalizePitchContours.praat", input$, "syllable", 20,
... 60, 400, 0, 15, 0.03, 0.45, 0.01, 0.35, 0.14, 19, 1,
... "Colour-blind-friendly Dark2", "", explicit$, 0, 0, "300 dpi"
shared$ = actualPreferences$ + "/plugin_AERoPlot/data/sharedSaveFolder.txt"
saved$ = replace$(readFile$(shared$), newline$, "", 0)
assert saved$ = explicit$

runScript: "../plotScripts/normalizePitchContours.praat", input$, "syllable", 20,
... 60, 400, 0, 15, 0.03, 0.45, 0.01, 0.35, 0.14, 19, 1,
... "Colour-blind-friendly Dark2", "", "", 1, 1, "300 dpi"
runScript: "../plotScripts/normalizePitchContours.praat", input$, "syllable", 20,
... 60, 400, 0, 15, 0.03, 0.45, 0.01, 0.35, 0.14, 19, 1,
... "Colour-blind-friendly Dark2", "", "", 0, 0, "300 dpi"
saved$ = replace$(readFile$(shared$), newline$, "", 0)
assert saved$ = explicit$
assert fileReadable(explicit$ + "/normalized_pitch/rep_1_normalized_pitch.tsv")
assert fileReadable(input$ + "/normalized_pitch/rep_1_normalized_pitch.png")
assert fileReadable(input$ + "/normalized_pitch/rep_4_normalized_pitch.png")
assert fileReadable(input$ + "/normalized_pitch/superimposed_normalized_pitch.png")
assert fileReadable(input$ + "/normalized_pitch/superimposed_normalized_pitch_overlay.png")
assert fileReadable(input$ + "/normalized_pitch/rep_1_normalized_pitch_1.tsv")
assert not folderExists(input$ + "/normalized_pitch_1")
writeInfoLine: "Normalized pitch form tests passed."

include ../plotScripts/_ui_common.praat
include ../plotScripts/_aeroplotFns.praat
include ../plotScripts/_genFnBank.praat
include ../plotScripts/_normalized_pitch.praat
include ../plotScripts/_normalized_pitch_settings.praat
