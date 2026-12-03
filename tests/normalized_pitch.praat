form Normalized pitch test
    sentence Test_folder
endform

if folderExists(test_folder$)
    exitScript: "Choose a test folder that does not already exist."
endif
createFolder: test_folder$
input$ = test_folder$ + "/input"
output$ = test_folder$ + "/output"
createFolder: input$
createFolder: output$
createFolder: output$ + "/normalized_pitch"
paletteDir$ = test_folder$ + "/palettes/"
createFolder: paletteDir$
writeFileLine: paletteDir$ + "current.palette", "['rgb(55,126,184)','rgb(255,127,0)']"
appendFileLine: paletteDir$ + "current.palette", "Blue,Orange"
writeFileLine: paletteDir$ + "Colour_Blind_Friendly_CB_Qualitative_Dark2_3_colours.palette",
... "['rgb(27,158,119)','rgb(217,95,2)','rgb(117,112,179)']"
appendFileLine: paletteDir$ + "Colour_Blind_Friendly_CB_Qualitative_Dark2_3_colours.palette", "Mint,Orange,Lavender"
@normalizedPitchPalette: paletteDir$, "current"
@normalizedPitchEscape: "a_b#c%d^e\f*g"
assert normalizedPitchEscape.text$ = "a\_ b\# c\% d\^ e\bsf*g"
@normalizedPitchPalette: paletteDir$, "Colour Blind Friendly CB Qualitative Dark2 3 colours"
assert normalizedPitchPalette.size = 3
@normalizedPitchPalette: paletteDir$, "current"
sound = Create Sound from formula: "octave", 1, 0, 1, 16000,
... "0.5*sin(2*pi*(if x < 0.5 then 120*x else 240*x-60 fi))"
pitch = To Pitch (ac): 0, 60, 15, "no", 0.03, 0.45, 0.01, 0, 0.14, 400
@normalizedPitchWarnJumps: pitch, "octave", 0, 1
assert normalizedPitchWarnJumps.count > 0
@normalizedPitchWarnJumps: pitch, "octave", 0, 0.2
assert normalizedPitchWarnJumps.count = 0
removeObject: pitch, sound
for rep to 2
    if rep = 1
        sound = Create Sound from formula: "rep", 1, 0, 1, 16000,
        ... "if x > 0.25 and x < 0.31 then 0 else 0.5*sin(2*pi*120*x) fi"
    else
        sound = Create Sound from formula: "rep", 1, 0, 1, 16000,
        ... "0.5*sin(2*pi*(if x < 0.7 then 120*x else 180*x-42 fi))"
    endif
    Save as WAV file: input$ + "/rep" + string$(rep) + ".wav"
    grid = Create TextGrid: 0, 1, "syllable", ""
    Insert boundary: 1, 0.1
    if rep = 1
        Insert boundary: 1, 0.4
    else
        Insert boundary: 1, 0.5
    endif
    Insert boundary: 1, 0.9
    Set interval text: 1, 2, "one_1"
    if rep = 1
        Set interval text: 1, 3, "two"
    else
        Set interval text: 1, 3, "two#2"
    endif
    Save as text file: input$ + "/rep" + string$(rep) + ".TextGrid"
    removeObject: sound, grid
endfor

@normalizedPitchBatch: input$, "syllable", 20, 60, 400, 0, 15, 0.03, 0.45, 0.01, 0.35, 0.14,
... output$, 1, 1, 1, 999, 1
assert normalizedPitchBatch.label$[1,2] = "two"
assert normalizedPitchBatch.label$[2,2] = "two#2"
run$ = output$ + "/normalized_pitch"
assert fileReadable(run$ + "/mean_interval_durations.tsv")
assert fileReadable(run$ + "/rep1_normalized_pitch.tsv")
assert fileReadable(run$ + "/rep1_normalized_pitch.png")
assert fileReadable(run$ + "/rep2_normalized_pitch.png")
assert fileReadable(run$ + "/superimposed_normalized_pitch.png")
originalTable$ = readFile$(run$ + "/rep1_normalized_pitch.tsv")
means = Read Table from tab-separated file: run$ + "/mean_interval_durations.tsv"
value = Get value: 1, "mean_duration_s"
assert abs(value - 0.35) < 1e-8
value = Get value: 2, "mean_duration_s"
assert abs(value - 0.45) < 1e-8
table = Read Table from tab-separated file: run$ + "/rep1_normalized_pitch.tsv"
rows = Get number of rows
assert rows = 40
value = Get value: 20, "proportion"
assert abs(value - 0.95) < 1e-8
value = Get value: 20, "pseudo_time_s"
assert abs(value - 0.3325) < 1e-8
value = Get value: 21, "pseudo_time_s"
assert abs(value - 0.35) < 1e-8
value = Get value: 21, "real_time_s"
assert abs(value - 0.4) < 1e-8
value = Get value: 5, "f0_relative_ST"
assert abs(value) < 0.1
removeObject: means, table
table = Read Table from tab-separated file: run$ + "/rep2_normalized_pitch.tsv"
f0 = Get value: 39, "f0_Hz"
reference = Get value: 39, "median_f0_ST_re_1Hz"
value = Get value: 39, "f0_relative_ST"
assert abs(value - (12 * log2(f0) - reference)) < 1e-8
assert abs(value - 12 * log2(1.5)) < 0.5
removeObject: table

@normalizedPitchBatch: input$, "syllable", 1, 60, 400, 0, 15, 0.03, 0.45, 0.01, 0.35, 0.14,
... output$, 1, 0, 1, 999, 0
assert not folderExists(output$ + "/normalized_pitch_1")
assert fileReadable(run$ + "/rep1_normalized_pitch_1.png")
assert fileReadable(run$ + "/mean_interval_durations_1.tsv")
assert readFile$(run$ + "/rep1_normalized_pitch.tsv") = originalTable$
table = Read Table from tab-separated file: run$ + "/rep1_normalized_pitch_1.tsv"
value = Get value: 2, "connect_from_previous"
assert value = 0
value = Get value: 2, "f0_relative_ST"
assert value != undefined
removeObject: table

@normalizedPitchBatch: input$, "syllable", 20, 60, 400, 0, 15, 0.03, 0.45, 0.01, 0.35, 0.14,
... output$, 0, 0, 1, 5, 0
table = Read Table from tab-separated file: run$ + "/rep2_normalized_pitch_2.tsv"
raw = Get value: 30, "raw_f0_Hz"
smoothed = Get value: 30, "f0_Hz"
assert abs(raw - smoothed) > 0.01
reference = Get value: 30, "median_f0_ST_re_1Hz"
value = Get value: 30, "f0_relative_ST"
assert abs(value - (12 * log2(smoothed) - reference)) < 1e-8
removeObject: table
table = Read Table from tab-separated file: run$ + "/rep1_normalized_pitch_2.tsv"
raw = Get value: 12, "raw_f0_Hz"
smoothed = Get value: 12, "f0_Hz"
assert raw = undefined and smoothed = undefined
removeObject: table
sound = Read from file: input$ + "/rep1.wav"
pitch = To Pitch (ac): 0, 60, 15, "no", 0.03, 0.45, 0.01, 0.35, 0.14, 400
smoothPitch = Smooth: 5
frames = Get number of frames
for frame to frames
    selectObject: pitch
    raw = Get value in frame: frame, "Hertz"
    selectObject: smoothPitch
    smoothed = Get value in frame: frame, "Hertz"
    assert (raw = undefined) = (smoothed = undefined)
endfor
removeObject: smoothPitch, pitch, sound

writeFile: run$ + "/rep1_normalized_pitch_3.png", "existing image"
@normalizedPitchBatch: input$, "syllable", 20, 60, 400, 0, 15, 0.03, 0.45, 0.01, 0.35, 0.14,
... output$, 1, 0, 1, 999, 0
assert readFile$(run$ + "/rep1_normalized_pitch_3.png") = "existing image"
assert not fileReadable(run$ + "/mean_interval_durations_3.tsv")
assert fileReadable(run$ + "/mean_interval_durations_4.tsv")
assert fileReadable(run$ + "/rep1_normalized_pitch_4.png")

skipInput$ = test_folder$ + "/skip input"
skipOutput$ = test_folder$ + "/skip output"
createFolder: skipInput$
for rep to 2
    sound = Read from file: input$ + "/rep" + string$(rep) + ".wav"
    Save as WAV file: skipInput$ + "/rep" + string$(rep) + ".wav"
    removeObject: sound
    grid = Read from file: input$ + "/rep" + string$(rep) + ".TextGrid"
    Save as text file: skipInput$ + "/rep" + string$(rep) + ".TextGrid"
    removeObject: grid
endfor
grid = Create TextGrid: 0, 1, "syllable", ""
Set interval text: 1, 1, "orphan"
Save as text file: skipInput$ + "/aa_orphan.TextGrid"
Save as text file: skipInput$ + "/ab_mismatch.TextGrid"
Save as text file: skipInput$ + "/ac_wrong_sound.TextGrid"
Save as text file: skipInput$ + "/ac_wrong_sound.wav"
removeObject: grid
sound = Create Sound from formula: "short", 1, 0, 0.5, 16000, "0.5*sin(2*pi*120*x)"
Save as WAV file: skipInput$ + "/ab_mismatch.wav"
Save as WAV file: skipInput$ + "/zz_orphan.wav"
Save as WAV file: skipInput$ + "/ad_wrong_grid.wav"
Save as WAV file: skipInput$ + "/ad_wrong_grid.TextGrid"
removeObject: sound
@normalizedPitchBatch: skipInput$, "syllable", 20, 60, 400, 0, 15, 0.03, 0.45, 0.01, 0.35, 0.14,
... skipOutput$, 0, 0, 1, 999, 0
assert normalizedPitchBatch.count = 2
assert normalizedPitchBatch.name$[1] = "rep1" and normalizedPitchBatch.name$[2] = "rep2"
skipRun$ = skipOutput$ + "/normalized_pitch"
assert fileReadable(skipRun$ + "/rep1_normalized_pitch.tsv")
assert fileReadable(skipRun$ + "/rep2_normalized_pitch.tsv")
assert not fileReadable(skipRun$ + "/ab_mismatch_normalized_pitch.tsv")
assert not fileReadable(skipRun$ + "/ac_wrong_sound_normalized_pitch.tsv")
assert not fileReadable(skipRun$ + "/ad_wrong_grid_normalized_pitch.tsv")
means = Read Table from tab-separated file: skipRun$ + "/mean_interval_durations.tsv"
value = Get value: 1, "mean_duration_s"
assert abs(value - 0.35) < 1e-8
removeObject: means

singleInput$ = test_folder$ + "/single input"
singleOutput$ = test_folder$ + "/single output"
createFolder: singleInput$
sound = Read from file: input$ + "/rep1.wav"
Save as WAV file: singleInput$ + "/rep1.wav"
removeObject: sound
grid = Read from file: input$ + "/rep1.TextGrid"
Save as text file: singleInput$ + "/rep1.TextGrid"
Save as text file: singleInput$ + "/orphan.TextGrid"
removeObject: grid
@normalizedPitchBatch: singleInput$, "syllable", 20, 60, 400, 0, 15, 0.03, 0.45, 0.01, 0.35, 0.14,
... singleOutput$, 1, 1, 1, 999, 0
singleRun$ = singleOutput$ + "/normalized_pitch"
assert normalizedPitchBatch.count = 1
assert fileReadable(singleRun$ + "/rep1_normalized_pitch.png")
assert fileReadable(singleRun$ + "/superimposed_normalized_pitch.png")
means = Read Table from tab-separated file: singleRun$ + "/mean_interval_durations.tsv"
value = Get value: 1, "mean_duration_s"
assert abs(value - 0.3) < 1e-8
value = Get value: 2, "mean_duration_s"
assert abs(value - 0.5) < 1e-8
removeObject: means
table = Read Table from tab-separated file: singleRun$ + "/rep1_normalized_pitch.tsv"
for row to 40
    realTime = Get value: row, "real_time_s"
    pseudoTime = Get value: row, "pseudo_time_s"
    assert abs(pseudoTime - (realTime - 0.1)) < 1e-8
endfor
removeObject: table

emptyInput$ = test_folder$ + "/no pairs input"
emptyOutput$ = test_folder$ + "/no pairs output"
createFolder: emptyInput$
grid = Read from file: singleInput$ + "/orphan.TextGrid"
Save as text file: emptyInput$ + "/orphan.TextGrid"
removeObject: grid
sentinel = Create Sound from formula: "selection sentinel", 1, 0, 0.1, 16000, "0"
asserterror at least one usable TextGrid and WAV pair
runScript: "normalized_pitch_error.praat", emptyInput$, emptyOutput$, "no pairs"
assert numberOfSelected() = 1 and selected("Sound") = sentinel
assert not folderExists(emptyOutput$ + "/normalized_pitch")
removeObject: sentinel

sentinel = Create Sound from formula: "selection sentinel", 1, 0, 0.1, 16000, "0"
asserterror no tier matches
runScript: "normalized_pitch_error.praat", input$, output$, "missing tier"
assert numberOfSelected() = 1 and selected("Sound") = sentinel
assert not fileReadable(run$ + "/mean_interval_durations_3.tsv")
asserterror No object
selectObject: "TextGrid rep1"
asserterror No object
selectObject: "Sound rep1"
removeObject: sentinel
asserterror AERoPlot colour palette not found
runScript: "normalized_pitch_error.praat", input$, output$, "missing palette"
assert not fileReadable(run$ + "/mean_interval_durations_3.tsv")
invalidPalette$ = input$ + "/invalid_rgb.palette"
writeFileLine: invalidPalette$, "['rgb(255.1,0,0)']"
appendFileLine: invalidPalette$, "Red"
invalidBefore$ = readFile$(invalidPalette$)
sentinel = Create Sound from formula: "selection sentinel", 1, 0, 0.1, 16000, "0"
asserterror RGB values outside 0-255
runScript: "normalized_pitch_error.praat", input$, output$, "invalid rgb"
assert readFile$(invalidPalette$) = invalidBefore$
assert numberOfSelected() = 1 and selected("Sound") = sentinel
removeObject: sentinel
asserterror Invalid autocorrelation pitch settings
runScript: "normalized_pitch_error.praat", input$, output$, "undefined settings"
assert not fileReadable(run$ + "/mean_interval_durations_3.tsv")
asserterror Interval count differs
runScript: "normalized_pitch_error.praat", input$, output$, "mismatched intervals"
assert not fileReadable(run$ + "/mean_interval_durations_3.tsv")
grid = Create TextGrid: 0, 1, "syllable", ""
Insert boundary: 1, 0.1
Insert boundary: 1, 0.5
Insert boundary: 1, 0.9
Set interval text: 1, 2, "one"
Set interval text: 1, 3, "two"
Save as text file: input$ + "/rep2.TextGrid"
removeObject: grid
asserterror No voiced pitch values
runScript: "normalized_pitch_error.praat", input$, output$, "unvoiced"
assert not fileReadable(run$ + "/mean_interval_durations_3.tsv")
asserterror No object
selectObject: "Pitch rep1"
asserterror No object
selectObject: "Pitch rep2"

noSamplesInput$ = test_folder$ + "/no samples input"
noSamplesOutput$ = test_folder$ + "/no samples output"
createFolder: noSamplesInput$
sound = Create Sound from formula: "voiced", 1, 0, 1, 16000, "0.5*sin(2*pi*120*x)"
Save as WAV file: noSamplesInput$ + "/voiced.wav"
pitch = To Pitch (ac): 0, 60, 15, "no", 0.03, 0.45, 0.01, 0.35, 0.14, 400
smoothed = Smooth: 19
smoothedName$ = selected$()
removeObject: sound, pitch, smoothed
grid = Create TextGrid: 0, 1, "syllable", ""
Set interval text: 1, 1, "whole"
Save as text file: noSamplesInput$ + "/voiced.TextGrid"
removeObject: grid
sentinel = Create Sound from formula: "selection sentinel", 1, 0, 0.1, 16000, "0"
asserterror No voiced pitch was found at the requested sample points
runScript: "normalized_pitch_error.praat", noSamplesInput$, noSamplesOutput$, "no voiced samples"
assert numberOfSelected() = 1 and selected("Sound") = sentinel
assert not folderExists(noSamplesOutput$ + "/normalized_pitch")
asserterror No object
selectObject: "Pitch voiced"
asserterror No object
selectObject: smoothedName$
asserterror No object
selectObject: "Table voiced_normalized_pitch"
removeObject: sentinel
writeInfoLine: "Normalized pitch tests passed."

include ../plotScripts/_ui_common.praat
include ../plotScripts/_aeroplotFns.praat
include ../plotScripts/_genFnBank.praat
include ../plotScripts/_normalized_pitch.praat
