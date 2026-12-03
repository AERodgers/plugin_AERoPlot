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
    Set interval text: 1, 2, "one"
    Set interval text: 1, 3, "two"
    Save as text file: input$ + "/rep" + string$(rep) + ".TextGrid"
    removeObject: sound, grid
endfor

@normalizedPitchBatch: input$, "syllable", 20, 60, 400, 0, 15, 0.03, 0.45, 0.01, 0.35, 0.14,
... output$, 1, 1, 1
run$ = output$ + "/normalized_pitch"
assert fileReadable(run$ + "/mean_interval_durations.tsv")
assert fileReadable(run$ + "/rep1_normalized_pitch.tsv")
assert fileReadable(run$ + "/rep1_normalized_pitch.png")
assert fileReadable(run$ + "/rep2_normalized_pitch.png")
assert fileReadable(run$ + "/superimposed_normalized_pitch.png")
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
... output$, 1, 0, 1
secondRun$ = output$ + "/normalized_pitch_1"
assert fileReadable(secondRun$ + "/rep1_normalized_pitch.png")
table = Read Table from tab-separated file: secondRun$ + "/rep1_normalized_pitch.tsv"
value = Get value: 2, "connect_from_previous"
assert value = 0
value = Get value: 2, "f0_relative_ST"
assert value != undefined
removeObject: table

asserterror no tier matches
runScript: "normalized_pitch_error.praat", input$, output$, "missing tier"
assert not folderExists(output$ + "/normalized_pitch_2")
asserterror Interval count differs
runScript: "normalized_pitch_error.praat", input$, output$, "mismatched intervals"
assert not folderExists(output$ + "/normalized_pitch_2")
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
assert not folderExists(output$ + "/normalized_pitch_2")
asserterror Missing matching WAV
runScript: "normalized_pitch_error.praat", input$, output$, "missing wav"
assert not folderExists(output$ + "/normalized_pitch_2")
writeInfoLine: "Normalized pitch tests passed."

include ../plotScripts/_ui_common.praat
include ../plotScripts/_aeroplotFns.praat
include ../plotScripts/_normalized_pitch.praat
