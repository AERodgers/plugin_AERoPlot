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
