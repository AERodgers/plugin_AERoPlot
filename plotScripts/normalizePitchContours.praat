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
    sentence Output_folder
    boolean Save_individual_plots 1
    boolean Save_superimposed_plot 1
    optionmenu Png_resolution 1
        option 300 dpi
        option 600 dpi
endform

@readSharedSaveFolder
if output_folder$ = ""
    output_folder$ = saveDir$
endif
normalizedOriginalSelection# = selected#()
@normalizedPitchBatch: input_folder$, interval_tier$, points_per_interval,
... pitch_floor_Hz, pitch_ceiling_Hz, pitch_time_step_seconds, maximum_candidates,
... silence_threshold, voicing_threshold, octave_cost, octave_jump_cost, voiced_unvoiced_cost,
... output_folder$, save_individual_plots, save_superimposed_plot, png_resolution
saveDir$ = output_folder$
createFolder: preferencesDirectory$ + "/plugin_AERoPlot"
createFolder: preferencesDirectory$ + "/plugin_AERoPlot/data"
@setSharedSaveFolder
if size(normalizedOriginalSelection#) > 0
    selectObject: normalizedOriginalSelection#
endif

include _ui_common.praat
include _aeroplotFns.praat
include _normalized_pitch.praat
