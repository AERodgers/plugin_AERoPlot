procedure normalizedPitchSettingsLoad: .dir$
    input_folder$ = ""
    interval_tier$ = "syllable"
    points_per_interval = 20
    pitch_floor_Hz = 60
    pitch_ceiling_Hz = 400
    pitch_time_step_seconds = 0
    maximum_candidates = 15
    silence_threshold = 0.03
    voicing_threshold = 0.45
    octave_cost = 0.01
    octave_jump_cost = 0.35
    voiced_unvoiced_cost = 0.14
    smoothing_bandwidth_Hz = 999
    warn_about_possible_octave_jumps = 1
    colour_scheme = 1
    other_palette_name$ = ""
    output_folder$ = ""
    save_individual_plots = 1
    save_superimposed_plot = 1
    png_resolution = 1

    .file$ = .dir$ + "normalized_pitch_ui.var"
    if not fileReadable(.file$)
        writeFileLine: .file$, "variable", tab$, "value"
        appendFileLine: .file$, "input_folder$", tab$, input_folder$
        appendFileLine: .file$, "interval_tier$", tab$, interval_tier$
        appendFileLine: .file$, "points_per_interval", tab$, points_per_interval
        appendFileLine: .file$, "pitch_floor_Hz", tab$, pitch_floor_Hz
        appendFileLine: .file$, "pitch_ceiling_Hz", tab$, pitch_ceiling_Hz
        appendFileLine: .file$, "pitch_time_step_seconds", tab$, pitch_time_step_seconds
        appendFileLine: .file$, "maximum_candidates", tab$, maximum_candidates
        appendFileLine: .file$, "silence_threshold", tab$, silence_threshold
        appendFileLine: .file$, "voicing_threshold", tab$, voicing_threshold
        appendFileLine: .file$, "octave_cost", tab$, octave_cost
        appendFileLine: .file$, "octave_jump_cost", tab$, octave_jump_cost
        appendFileLine: .file$, "voiced_unvoiced_cost", tab$, voiced_unvoiced_cost
        appendFileLine: .file$, "smoothing_bandwidth_Hz", tab$, smoothing_bandwidth_Hz
        appendFileLine: .file$, "warn_about_possible_octave_jumps", tab$, warn_about_possible_octave_jumps
        appendFileLine: .file$, "colour_scheme", tab$, colour_scheme
        appendFileLine: .file$, "other_palette_name$", tab$, other_palette_name$
        appendFileLine: .file$, "output_folder$", tab$, output_folder$
        appendFileLine: .file$, "save_individual_plots", tab$, save_individual_plots
        appendFileLine: .file$, "save_superimposed_plot", tab$, save_superimposed_plot
        appendFileLine: .file$, "png_resolution", tab$, png_resolution
    endif
    @readVars: .dir$, "normalized_pitch_ui.var"
endproc

procedure normalizedPitchManageColours: .action, .scheme, .other$
    createFolder: preferencesDirectory$ + "/plugin_AERoPlot"
    @checkDirectoryStructure
    .dir$ = preferencesDirectory$ + "/plugin_AERoPlot/data/palettes/"
    .current$ = .dir$ + "current.palette"
    aeroNormalizedPitchColourRequest = 1
    .changed = 1
    if .action = 1
        colrPalFile$ = "current.palette"
        @normalizedPitchPalette: .dir$, "current"
        @readInColPal: .dir$, colrPalFile$, "curPalette"
        @changeAddColSch: .dir$, "colrPalFile$"
        .changed = not changeAddColSch.cancelled
    elsif .action = 5
        .default$ = .dir$ + "Adjusted_CB_Qualitative_Set1.palette"
        @normalizedPitchPalette: .dir$, "Adjusted_CB_Qualitative_Set1"
        @readInColPal: .dir$, "Adjusted_CB_Qualitative_Set1.palette", "curPalette"
        writeFile: .current$, readFile$(.default$)
    else
        @normalizedPitchPaletteName: .scheme, .other$
        @normalizedPitchPalette: .dir$, normalizedPitchPaletteName.name$
        .source$ = normalizedPitchPalette.path$
        @readInColPal: .dir$, replace$(.source$, .dir$, "", 1), "curPalette"
        .previous$ = readFile$(.current$)
        if .source$ != .current$
            writeFile: .current$, readFile$(.source$)
        endif
        if .action = 2
            colrAdj# = {0.299,0.587,0.114}
            @sortByBrightness: .dir$, curPaletteSize, "curPaletteVector$", "curPaletteName$"
        elsif .action = 3
            @seqColrByDist: .dir$, "curPalette"
        elsif .action = 4
            @makeNewColSeq: "curPaletteName$", "curPaletteVector$", curPaletteSize, .dir$, "current.palette"
            if makeNewColSeq.cancelled
                .changed = 0
                if .source$ != .current$
                    writeFile: .current$, .previous$
                endif
            endif
        endif
    endif
    if .changed
        colour_scheme = 1
    else
        colour_scheme = .scheme
    endif
endproc

procedure normalizedPitchSettingsRun: .script$, .dir$
    .colour$[1] = "Current AERoPlot palette"
    .colour$[2] = "Adjusted ColorBrewer Set1"
    .colour$[3] = "Colour-blind-friendly Dark2"
    .colour$[4] = "Greyscale"
    .colour$[5] = "ZX Spectrum"
    .colour$[6] = "Praat native colours"
    .colour$[7] = "Other palette by name"
    .resolution$[1] = "300 dpi"
    .resolution$[2] = "600 dpi"
    runScript: .script$, input_folder$, interval_tier$, points_per_interval,
    ... pitch_floor_Hz, pitch_ceiling_Hz, pitch_time_step_seconds, maximum_candidates,
    ... silence_threshold, voicing_threshold, octave_cost, octave_jump_cost, voiced_unvoiced_cost,
    ... smoothing_bandwidth_Hz, warn_about_possible_octave_jumps, .colour$[colour_scheme],
    ... other_palette_name$, output_folder$, save_individual_plots, save_superimposed_plot,
    ... .resolution$[png_resolution]
    @writeVars: .dir$, "normalized_pitch_ui.var"
endproc
