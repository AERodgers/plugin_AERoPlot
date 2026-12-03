form AERoPlot: Normalize pitch contours
    sentence Input_folder
    sentence Interval_tier syllable
    natural Points_per_interval 20
    positive Pitch_floor_Hz 60
    positive Pitch_ceiling_Hz 400
    real Pitch_time_step_seconds 0
    natural Maximum_candidates 15
    real Silence_threshold 0.03
    real Voicing_threshold 0.45
    real Octave_cost 0.01
    real Octave_jump_cost 0.35
    real Voiced_unvoiced_cost 0.14
    comment Smoothing: 999 disables; 19 is mild.
    positive Smoothing_bandwidth_Hz 999
    boolean Warn_about_possible_octave_jumps 1
    optionmenu Colour_scheme 1
        option Current AERoPlot palette
        option Adjusted ColorBrewer Set1
        option Colour-blind-friendly Dark2
        option Greyscale
        option ZX Spectrum
        option Praat native colours
        option Other palette by name
    comment For Other palette, enter an installed palette name.
    sentence Other_palette_name
    comment Output folder: leave blank to save in the input folder.
    sentence Output_folder
    boolean Save_individual_plots 1
    boolean Save_superimposed_plot 1
    optionmenu Png_resolution 1
        option 300 dpi
        option 600 dpi
endform

explicitOutput = output_folder$ != ""
if output_folder$ = ""
    output_folder$ = input_folder$
endif
normalizedOriginalSelection# = selected#()
createFolder: preferencesDirectory$ + "/plugin_AERoPlot"
@checkDirectoryStructure
colour_palette$ = "current"
if colour_scheme = 2
    colour_palette$ = "Adjusted_CB_Qualitative_Set1"
elsif colour_scheme = 3
    colour_palette$ = "Colour_Blind_Friendly_CB_Qualitative_Dark2_3_colours"
elsif colour_scheme = 4
    colour_palette$ = "Greyscale_4_shades"
elsif colour_scheme = 5
    colour_palette$ = "ZXSpectrum_14_colours"
elsif colour_scheme = 6
    colour_palette$ = "Praat_Native_Colours"
elsif colour_scheme = 7
    colour_palette$ = other_palette_name$
endif
@normalizedPitchPalette: preferencesDirectory$ + "/plugin_AERoPlot/data/palettes/", colour_palette$
@normalizedPitchBatch: input_folder$, interval_tier$, points_per_interval,
... pitch_floor_Hz, pitch_ceiling_Hz, pitch_time_step_seconds, maximum_candidates,
... silence_threshold, voicing_threshold, octave_cost, octave_jump_cost, voiced_unvoiced_cost,
... output_folder$, save_individual_plots, save_superimposed_plot, png_resolution,
... smoothing_bandwidth_Hz, warn_about_possible_octave_jumps
if explicitOutput
    saveDir$ = output_folder$
    @setSharedSaveFolder
endif
if size(normalizedOriginalSelection#) > 0
    selectObject: normalizedOriginalSelection#
endif

include _ui_common.praat
include _aeroplotFns.praat
include _genFnBank.praat
include _normalized_pitch.praat
