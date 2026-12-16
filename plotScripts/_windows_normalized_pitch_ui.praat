# The Windows helper collects settings; Praat performs analysis and palette edits.
procedure windowsNormalizedPitchDialog: .varsDir$
    .exe$ = "../windows-ui/bin/AERoPlotWindowsUI.exe"
    .temp$ = preferencesDirectory$ + "/plugin_AERoPlot/data/temp"
    createFolder: .temp$
    .temp$ += "/normalized-pitch-ui"
    createFolder: .temp$
    .done = 0
    while not .done
        .settings$ = input_folder$ + tab$ + interval_tier$ + tab$ + string$(points_per_interval) + tab$ +
        ... string$(pitch_floor_Hz) + tab$ + string$(pitch_ceiling_Hz) + tab$ +
        ... string$(pitch_time_step_seconds) + tab$ + string$(maximum_candidates) + tab$ +
        ... string$(silence_threshold) + tab$ + string$(voicing_threshold) + tab$ +
        ... string$(octave_cost) + tab$ + string$(octave_jump_cost) + tab$ +
        ... string$(voiced_unvoiced_cost) + tab$ + string$(smoothing_bandwidth_Hz) + tab$ +
        ... string$(warn_about_possible_octave_jumps) + tab$ + string$(colour_scheme) + tab$ +
        ... other_palette_name$ + tab$ + output_folder$ + tab$ +
        ... string$(save_individual_plots) + tab$ + string$(save_superimposed_plot) + tab$ +
        ... string$(png_resolution)
        if index_regex(input_folder$ + interval_tier$ + other_palette_name$ + output_folder$, "[\t\r\n]")
            exitScript: "The Windows interface cannot use tabs or line breaks in settings. Use the Praat interface instead."
        endif
        .token$ = runSubprocess$(.exe$, "NORMALIZEDPITCH", .temp$, .settings$)
        .token$ = replace_regex$(.token$, "[\r\n]+$", "", 0)
        if .token$ = "CANCEL"
            .done = 1
        else
            if not index_regex(.token$, "^[a-f0-9]{32}$")
                exitScript: "The Windows normalized pitch interface returned an invalid response."
            endif
            .responseFile$ = .temp$ + "/response-" + .token$ + ".txt"
            if not fileReadable(.responseFile$)
                exitScript: "The Windows normalized pitch interface did not return its settings."
            endif
            .response$ = readFile$(.responseFile$)
            deleteFile: .responseFile$
            @windowsNormalizedPitchApply: .response$
            if windowsNormalizedPitchApply.action = 2
                @normalizedPitchManageColours: windowsNormalizedPitchApply.colourAction, colour_scheme, other_palette_name$
            else
                @normalizedPitchSettingsRun: "normalizePitchContours.praat", .varsDir$
            endif
            if size(normalizedOriginalSelection#) > 0
                selectObject: normalizedOriginalSelection#
            endif
            .done = windowsNormalizedPitchApply.action = 4
        endif
    endwhile
endproc

procedure windowsNormalizedPitchApply: .response$
    # Values may contain spaces, so parse one key/value pair per line.
    .allowed$ = " input_folder$ interval_tier$ points_per_interval pitch_floor_Hz pitch_ceiling_Hz " +
    ... "pitch_time_step_seconds maximum_candidates silence_threshold voicing_threshold octave_cost " +
    ... "octave_jump_cost voiced_unvoiced_cost smoothing_bandwidth_Hz warn_about_possible_octave_jumps " +
    ... "colour_scheme other_palette_name$ output_folder$ save_individual_plots save_superimposed_plot png_resolution "
    .action = 0
    .colourAction = 0
    .count = 0
    .rest$ = .response$
    while .rest$ != ""
        .end = index(.rest$, newline$)
        if .end = 0
            .line$ = .rest$
            .rest$ = ""
        else
            .line$ = left$(.rest$, .end - 1)
            .rest$ = mid$(.rest$, .end + 1, length(.rest$))
        endif
        .line$ = replace_regex$(.line$, "\r$", "", 0)
        .tab = index(.line$, tab$)
        if .tab > 0
            .key$ = left$(.line$, .tab - 1)
            .value$ = mid$(.line$, .tab + 1, length(.line$))
            if .key$ = "action"
                .action = number(.value$)
            elsif .key$ = "colour_action"
                .colourAction = number(.value$)
            elsif index(.allowed$, " " + .key$ + " ")
                if right$(.key$, 1) = "$"
                    '.key$' = .value$
                else
                    '.key$' = number(.value$)
                endif
                .count += 1
            else
                exitScript: "The Windows normalized pitch interface returned an unknown setting."
            endif
        endif
    endwhile
    if .count != 20 or (.action != 2 and .action != 3 and .action != 4) or
    ... (.action = 2 and (.colourAction < 1 or .colourAction > 5))
        exitScript: "The Windows normalized pitch interface returned incomplete settings."
    endif
endproc
