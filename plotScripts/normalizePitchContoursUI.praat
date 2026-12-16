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

normalizedDone = 0
@getUIMode
if getUIMode.mode$ = "windows"
    @windowsNormalizedPitchDialog: normalizedVarsDir$
    normalizedDone = 1
endif
while not normalizedDone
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
    normalizedClicked = endPause: "Cancel", "Colour settings", "Apply", "OK", 3, 1
    if normalizedClicked = 1
        exit
    endif

    if normalizedClicked = 2
        beginPause: "Normalized pitch: Colour settings"
            comment: "Changes update the shared current AERoPlot palette."
            optionMenu: "Colour action", 1
                option: "Add or change colour scheme"
                option: "Re-sort by brightness"
                option: "Re-sort by maximal perceptual difference"
                option: "Re-sort manually"
                option: "Restore the original default palette"
        normalizedColourChoice = endPause: "Back", "Continue", 2, 1
        if normalizedColourChoice = 2
            @normalizedPitchManageColours: colour_action, colour_scheme, other_palette_name$
        endif
    else
        @normalizedPitchSettingsRun: "normalizePitchContours.praat", normalizedVarsDir$
    endif
    if size(normalizedOriginalSelection#) > 0
        selectObject: normalizedOriginalSelection#
    endif
    normalizedDone = normalizedClicked = 4
endwhile

include _ui_common.praat
include _aeroplotFns.praat
include _genFnBank.praat
include _normalized_pitch.praat
include _normalized_pitch_settings.praat
include _windows_normalized_pitch_ui.praat
