form Windows normalized pitch test
    sentence Test_folder
    sentence Isolated_preferences_folder
endform

test_folder$ = replace$(test_folder$, "\", "/", 0)
isolated_preferences_folder$ = replace$(isolated_preferences_folder$, "\", "/", 0)
if replace$(preferencesDirectory$, "\", "/", 0) != isolated_preferences_folder$
    exitScript: "Run this test with the isolated preferences folder."
endif
if folderExists(test_folder$)
    exitScript: "Choose a test folder that does not already exist."
endif
createFolder: test_folder$
input$ = test_folder$ + "/input café with spaces"
output$ = test_folder$ + "/output with spaces"
createFolder: input$
sound = Create Sound from formula: "example", 1, 0, 1, 16000, "0.5*sin(2*pi*120*x)"
Save as WAV file: input$ + "/example.wav"
removeObject: sound
grid = Create TextGrid: 0, 1, "syllable", ""
Set interval text: 1, 1, "example"
Save as text file: input$ + "/example.TextGrid"
removeObject: grid

createFolder: preferencesDirectory$ + "/plugin_AERoPlot"
createFolder: preferencesDirectory$ + "/plugin_AERoPlot/data"
vars$ = preferencesDirectory$ + "/plugin_AERoPlot/data/vars/"
createFolder: vars$
writeFile: vars$ + "ui_mode.txt", "windows"
@checkDirectoryStructure
palette$ = preferencesDirectory$ + "/plugin_AERoPlot/data/palettes/"
writeFileLine: palette$ + "current.palette", "['rgb(255,0,0)']"
appendFileLine: palette$ + "current.palette", "Red"
@normalizedPitchSettingsLoad: vars$
input_folder$ = input$
output_folder$ = output$
save_individual_plots = 0
save_superimposed_plot = 0
@writeVars: vars$, "normalized_pitch_ui.var"
sentinel = Create Sound from formula: "selection sentinel", 1, 0, 0.1, 16000, "0"
runScript: "../plotScripts/normalizePitchContoursUI.praat"
assert numberOfSelected() = 1 and selected("Sound") = sentinel
assert fileReadable(output$ + "/normalized_pitch/example_normalized_pitch.tsv")
assert fileReadable(output$ + "/normalized_pitch/example_normalized_pitch_1.tsv")
assert readFile$(palette$ + "current.palette") = readFile$(palette$ + "Adjusted_CB_Qualitative_Set1.palette")
@normalizedPitchSettingsLoad: vars$
assert points_per_interval = 12 and input_folder$ = input$ and output_folder$ = output$
settingsBefore$ = readFile$(vars$ + "normalized_pitch_ui.var")
selectObject: sentinel
runScript: "../plotScripts/normalizePitchContoursUI.praat"
assert readFile$(vars$ + "normalized_pitch_ui.var") = settingsBefore$
assert numberOfSelected() = 1 and selected("Sound") = sentinel
removeObject: sentinel
writeFileLine: test_folder$ + "/passed.txt", "Windows normalized pitch test passed."

include ../plotScripts/_ui_common.praat
include ../plotScripts/_aeroplotFns.praat
include ../plotScripts/_genFnBank.praat
include ../plotScripts/_normalized_pitch.praat
include ../plotScripts/_normalized_pitch_settings.praat
