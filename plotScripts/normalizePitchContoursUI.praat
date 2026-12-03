@checkPraatVersion
normalizedOriginalSelection# = selected#()
normalizedVarsDir$ = preferencesDirectory$ + "/plugin_AERoPlot/data/vars/"
createFolder: preferencesDirectory$ + "/plugin_AERoPlot"
createFolder: preferencesDirectory$ + "/plugin_AERoPlot/data"
createFolder: normalizedVarsDir$
@normalizedPitchSettingsLoad: normalizedVarsDir$
if size(normalizedOriginalSelection#) > 0
    selectObject: normalizedOriginalSelection#
endif

beginPause: "AERoPlot: Normalize pitch contours"
    sentence: "Input folder", input_folder$
    sentence: "Interval tier", interval_tier$
    natural: "Points per interval", points_per_interval
    positive: "Pitch floor Hz", pitch_floor_Hz
    positive: "Pitch ceiling Hz", pitch_ceiling_Hz
    real: "Pitch time step seconds", pitch_time_step_seconds
    natural: "Maximum candidates", maximum_candidates
    real: "Silence threshold", silence_threshold
    real: "Voicing threshold", voicing_threshold
    real: "Octave cost", octave_cost
    real: "Octave jump cost", octave_jump_cost
    real: "Voiced unvoiced cost", voiced_unvoiced_cost
    comment: "Smoothing: 999 disables; 19 is mild."
    positive: "Smoothing bandwidth Hz", smoothing_bandwidth_Hz
    boolean: "Warn about possible octave jumps", warn_about_possible_octave_jumps
    optionMenu: "Colour scheme", colour_scheme
        option: "Current AERoPlot palette"
        option: "Adjusted ColorBrewer Set1"
        option: "Colour-blind-friendly Dark2"
        option: "Greyscale"
        option: "ZX Spectrum"
        option: "Praat native colours"
        option: "Other palette by name"
    comment: "For Other palette, enter an installed palette name."
    sentence: "Other palette name", other_palette_name$
    comment: "Output folder: leave blank to save in the input folder."
    sentence: "Output folder", output_folder$
    boolean: "Save individual plots", save_individual_plots
    boolean: "Save superimposed plot", save_superimposed_plot
    optionMenu: "Png resolution", png_resolution
        option: "300 dpi"
        option: "600 dpi"
normalizedClicked = endPause: "Cancel", "Run", 2, 1
if normalizedClicked = 1
    exit
endif

@normalizedPitchSettingsRun: "normalizePitchContours.praat", normalizedVarsDir$
if size(normalizedOriginalSelection#) > 0
    selectObject: normalizedOriginalSelection#
endif

include _genFnBank.praat
include _normalized_pitch_settings.praat
