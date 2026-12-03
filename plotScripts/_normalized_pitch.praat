# Batch pitch analysis. Outputs are written only after the usable pairs have
# passed analysis validation.
procedure normalizedPitchBatch: .input$, .tier$, .points, .floor, .ceiling, .timeStep, .candidates,
... .silence, .voicing, .octave, .jump, .voiced, .output$, .individual, .overlay, .dpi,
... .smoothing, .warnJumps
    .originalSelection# = selected#()
    .sound = 0
    .grid = 0
    .pitchCount = 0
    .tableCount = 0
    .input$ = replace$(.input$, "\", "/", 0)
    .output$ = replace$(.output$, "\", "/", 0)
    if not folderExists(.input$)
        exitScript: "Input folder does not exist: " + .input$
    endif
    if .points = undefined or .points < 1 or .points != floor(.points)
        exitScript: "Points per interval must be a positive integer."
    endif
    if .floor = undefined or .ceiling = undefined or .timeStep = undefined or .candidates = undefined or
    ... .silence = undefined or .voicing = undefined or .octave = undefined or .jump = undefined or
    ... .voiced = undefined or .smoothing = undefined or
    ... .floor <= 0 or .ceiling <= .floor or .timeStep < 0 or .candidates < 2 or
    ... .candidates != floor(.candidates) or
    ... .silence < 0 or .silence > 1 or .voicing < 0 or .voicing > 1 or
    ... .octave < 0 or .jump < 0 or .voiced < 0 or .smoothing <= 0
        exitScript: "Invalid autocorrelation pitch settings. Check the floor, ceiling, time step, candidates, thresholds and costs."
    endif
    if .output$ = "" or (left$(.output$, 1) != "/" and mid$(.output$, 2, 2) != ":/")
        exitScript: "Enter an absolute output folder."
    endif
    .grids = Create Strings as file list: "TextGrid files", .input$ + "/*.TextGrid"
    .gridCount = Get number of strings
    .count = 0
    for .g to .gridCount
        selectObject: .grids
        .candidateGrid$ = Get string: .g
        .candidateName$ = left$(.candidateGrid$, length(.candidateGrid$) - 9)
        .candidateWav$ = .input$ + "/" + .candidateName$ + ".wav"
        if not fileReadable(.candidateWav$)
            appendInfoLine: "Warning: skipping ", .candidateGrid$, ": no matching WAV file."
        else
            .sound = Read from file: .candidateWav$
            if left$(selected$(), 6) != "Sound "
                appendInfoLine: "Warning: skipping ", .candidateName$, ": the WAV file is not a Sound."
                removeObject: .sound
                .sound = 0
            else
                .soundStart = Get starting time
                .soundEnd = Get end time
                .grid = Read from file: .input$ + "/" + .candidateGrid$
                if left$(selected$(), 9) != "TextGrid "
                    appendInfoLine: "Warning: skipping ", .candidateName$, ": the TextGrid file is not a TextGrid."
                else
                    .gridStart = Get starting time
                    .gridEnd = Get end time
                    if abs(.soundStart - .gridStart) > 0.000001 or abs(.soundEnd - .gridEnd) > 0.000001
                        appendInfoLine: "Warning: skipping ", .candidateName$, ": Sound and TextGrid time domains differ."
                    else
                        .count += 1
                        .gridName$[.count] = .candidateGrid$
                        .name$[.count] = .candidateName$
                        .wav$[.count] = .candidateWav$
                    endif
                endif
                removeObject: .sound, .grid
                .sound = 0
                .grid = 0
            endif
        endif
    endfor
    .wavs = Create Strings as file list: "WAV files", .input$ + "/*.wav"
    .wavCount = Get number of strings
    for .w to .wavCount
        selectObject: .wavs
        .wavName$ = Get string: .w
        .base$ = left$(.wavName$, length(.wavName$) - 4)
        if not fileReadable(.input$ + "/" + .base$ + ".TextGrid")
            appendInfoLine: "Warning: skipping ", .wavName$, ": no matching TextGrid."
        endif
    endfor
    removeObject: .wavs, .grids
    if .count = 0
        @normalizedPitchAbort: "The input folder must contain at least one usable TextGrid and WAV pair."
    elsif .count = 1
        appendInfoLine: "Only one usable pair: interval durations will remain unchanged."
    endif

    for .r to .count
        .sound = Read from file: .wav$[.r]
        .grid = Read from file: .input$ + "/" + .gridName$[.r]
        .previousSoftErrors = 0
        if variableExists("aeroSoftErrors")
            .previousSoftErrors = aeroSoftErrors
        endif
        aeroSoftErrors = 1
        @resolveTierNumber: .grid, .tier$, "Interval tier in " + .gridName$[.r], "interval"
        aeroSoftErrors = .previousSoftErrors
        if resolveTierNumber.error$ != ""
            @normalizedPitchAbort: resolveTierNumber.error$
        endif
        .tierNumber = resolveTierNumber.tier
        selectObject: .grid
        .total = Get number of intervals: .tierNumber
        .first = 0
        .last = 0
        for .i to .total
            .label$ = Get label of interval: .tierNumber, .i
            .label$ = replace_regex$(.label$, "^[ \t\r\n]+|[ \t\r\n]+$", "", 0)
            if .label$ != ""
                if .first = 0
                    .first = .i
                endif
                .last = .i
            endif
        endfor
        if .first = 0
            @normalizedPitchAbort: "The selected tier has no labelled intervals in " + .gridName$[.r]
        endif
        .n = .last - .first + 1
        if .r = 1
            .intervals = .n
        elsif .n != .intervals
            @normalizedPitchAbort: "Interval count differs in " + .gridName$[.r] + ". Check the annotations."
        endif
        for .i to .intervals
            .index = .first + .i - 1
            .start[.r,.i] = Get start time of interval: .tierNumber, .index
            .end[.r,.i] = Get end time of interval: .tierNumber, .index
            .label$ = Get label of interval: .tierNumber, .index
            .label$[.r,.i] = .label$
            if .r = 1
                .labels$[.i] = .label$
            elsif .label$ != .labels$[.i]
                appendInfoLine: "Warning: interval ", .i, " label differs in ", .gridName$[.r], "."
            endif
            .duration = .end[.r,.i] - .start[.r,.i]
            if .duration <= 0
                @normalizedPitchAbort: "An interval has non-positive duration in " + .gridName$[.r]
            endif
            if .r = 1
                .mean[.i] = 0
            endif
            .mean[.i] += .duration / .count
        endfor
        selectObject: .sound
        .pitch[.r] = To Pitch (ac): .timeStep, .floor, .candidates, "no",
        ... .silence, .voicing, .octave, .jump, .voiced, .ceiling
        .pitchCount = .r
        .analysisPitch[.r] = .pitch[.r]
        if .warnJumps
            @normalizedPitchWarnJumps: .pitch[.r], .name$[.r], .start[.r,1], .end[.r,.intervals]
        endif
        if .smoothing != 999
            selectObject: .pitch[.r]
            .analysisPitch[.r] = Smooth: .smoothing
        endif
        selectObject: .analysisPitch[.r]
        .median[.r] = Get quantile: .start[.r,1], .end[.r,.intervals], 0.5, "semitones re 1 Hz"
        if .median[.r] = undefined
            @normalizedPitchAbort: "No voiced pitch values in the selected intervals of " + .name$[.r]
        endif
        removeObject: .sound, .grid
        .sound = 0
        .grid = 0
    endfor

    .duration = 0
    for .i to .intervals
        .pseudoStart[.i] = .duration
        .duration += .mean[.i]
    endfor
    .rows = .intervals * .points
    .low = 0
    .high = 0
    for .r to .count
        selectObject: .pitch[.r]
        .frames = Get number of frames
        .frameTime = Get time from frame number: 1
        .frameStep = Get time step
        .voicedSamples = 0
        .table[.r] = Create Table with column names: .name$[.r] + "_normalized_pitch", .rows,
        ... "interval proportion real_time_s pseudo_time_s raw_f0_Hz f0_Hz f0_relative_ST median_f0_ST_re_1Hz connect_from_previous"
        .tableCount = .r
        for .i to .intervals
            for .p from 0 to .points - 1
                .row = (.i - 1) * .points + .p + 1
                .fraction = .p / .points
                .real = .start[.r,.i] + .fraction * (.end[.r,.i] - .start[.r,.i])
                .pseudo[.r,.row] = .pseudoStart[.i] + .fraction * .mean[.i]
                .connect[.r,.row] = .row > 1
                selectObject: .pitch[.r]
                .rawF0 = Get value at time: .real, "Hertz", "Linear"
                if .row > 1
                    .firstFrame = max(1, ceiling((.previousTime - .frameTime) / .frameStep) + 1)
                    .lastFrame = min(.frames, floor((.real - .frameTime) / .frameStep) + 1)
                    for .frame from .firstFrame to .lastFrame
                        .frameF0 = Get value in frame: .frame, "Hertz"
                        if .frameF0 = undefined
                            .connect[.r,.row] = 0
                        endif
                    endfor
                endif
                .previousTime = .real
                .f0 = undefined
                if .rawF0 != undefined
                    selectObject: .analysisPitch[.r]
                    .f0 = Get value at time: .real, "Hertz", "Linear"
                endif
                .st[.r,.row] = undefined
                if .f0 != undefined and .f0 > 0
                    .st[.r,.row] = 12 * log2(.f0) - .median[.r]
                    .voicedSamples += 1
                    .low = min(.low, .st[.r,.row])
                    .high = max(.high, .st[.r,.row])
                endif
                if .st[.r,.row] = undefined
                    .connect[.r,.row] = 0
                elsif .row > 1
                    if .st[.r,.row - 1] = undefined
                        .connect[.r,.row] = 0
                    endif
                endif
                selectObject: .table[.r]
                Set numeric value: .row, "interval", .i
                Set numeric value: .row, "proportion", .fraction
                Set numeric value: .row, "real_time_s", .real
                Set numeric value: .row, "pseudo_time_s", .pseudo[.r,.row]
                Set numeric value: .row, "raw_f0_Hz", .rawF0
                Set numeric value: .row, "f0_Hz", .f0
                Set numeric value: .row, "f0_relative_ST", .st[.r,.row]
                Set numeric value: .row, "median_f0_ST_re_1Hz", .median[.r]
                Set numeric value: .row, "connect_from_previous", .connect[.r,.row]
            endfor
        endfor
        if .voicedSamples = 0
            @normalizedPitchAbort: "No voiced pitch was found at the requested sample points in " + .name$[.r] + ". Increase the points per interval."
        endif
    endfor

    .run$ = .output$ + "/normalized_pitch"
    @prepareImageSave: .run$, "probe"
    .overlayStem$ = "superimposed_normalized_pitch"
    if .individual and .overlay
        for .r to .count
            if lowerCase$(.name$[.r]) = "superimposed"
                .overlayStem$ = "superimposed_normalized_pitch_overlay"
            endif
        endfor
    endif
    .suffix = 0
    .tag$ = ""
    .taken = 1
    while .taken
        .taken = fileReadable(.run$ + "/mean_interval_durations" + .tag$ + ".tsv")
        for .r to .count
            .stem$ = .run$ + "/" + .name$[.r] + "_normalized_pitch" + .tag$
            if fileReadable(.stem$ + ".tsv") or (.individual and fileReadable(.stem$ + ".png"))
                .taken = 1
            endif
        endfor
        if .overlay and fileReadable(.run$ + "/" + .overlayStem$ + .tag$ + ".png")
            .taken = 1
        endif
        if .taken
            .suffix += 1
            .tag$ = "_" + string$(.suffix)
        endif
    endwhile
    .meanTable = Create Table with column names: "mean_interval_durations", .intervals,
    ... "interval label mean_duration_s pseudo_start_s"
    for .i to .intervals
        Set numeric value: .i, "interval", .i
        Set string value: .i, "label", .labels$[.i]
        Set numeric value: .i, "mean_duration_s", .mean[.i]
        Set numeric value: .i, "pseudo_start_s", .pseudoStart[.i]
    endfor
    Save as tab-separated file: .run$ + "/mean_interval_durations" + .tag$ + ".tsv"
    for .r to .count
        selectObject: .table[.r]
        Save as tab-separated file: .run$ + "/" + .name$[.r] + "_normalized_pitch" + .tag$ + ".tsv"
    endfor
    .margin = max(0.5, (.high - .low) * 0.1)
    .low -= .margin
    .high += .margin
    @niceTimeInterval: .high - .low
    .axisStep = niceTimeInterval.major
    .low = floor(.low / .axisStep) * .axisStep
    .high = ceiling(.high / .axisStep) * .axisStep
    if .individual
        for .r to .count
            @normalizedPitchDraw: .r, .r, .name$[.r], .duration, .low, .high
            @prepareImageSave: .run$, .name$[.r] + "_normalized_pitch" + .tag$
            @normalizedPitchSave: prepareImageSave.path$, .dpi
        endfor
    endif
    if .overlay
        @normalizedPitchDraw: 1, .count, "Normalized pitch contours", .duration, .low, .high
        @prepareImageSave: .run$, .overlayStem$ + .tag$
        @normalizedPitchSave: prepareImageSave.path$, .dpi
    endif
    appendInfoLine: "Normalized pitch output: ", .run$
    for .r to .count
        if .analysisPitch[.r] != .pitch[.r]
            removeObject: .analysisPitch[.r]
        endif
        removeObject: .table[.r], .pitch[.r]
    endfor
    removeObject: .meanTable
endproc

procedure normalizedPitchAbort: .message$
    if normalizedPitchBatch.sound
        removeObject: normalizedPitchBatch.sound
    endif
    if normalizedPitchBatch.grid
        removeObject: normalizedPitchBatch.grid
    endif
    for .r to normalizedPitchBatch.tableCount
        removeObject: normalizedPitchBatch.table[.r]
    endfor
    for .r to normalizedPitchBatch.pitchCount
        if normalizedPitchBatch.analysisPitch[.r] != normalizedPitchBatch.pitch[.r]
            removeObject: normalizedPitchBatch.analysisPitch[.r]
        endif
        removeObject: normalizedPitchBatch.pitch[.r]
    endfor
    if size(normalizedPitchBatch.originalSelection#) > 0
        selectObject: normalizedPitchBatch.originalSelection#
    endif
    exitScript: .message$
endproc

procedure normalizedPitchWarnJumps: .pitch, .name$, .start, .end
    selectObject: .pitch
    .frames = Get number of frames
    .previousF0 = undefined
    .count = 0
    for .frame to .frames
        .time = Get time from frame number: .frame
        .f0 = Get value in frame: .frame, "Hertz"
        if .time >= .start and .time <= .end and .f0 != undefined and .previousF0 != undefined
            if abs(12 * log2(.f0 / .previousF0)) >= 9
                .count += 1
                appendInfoLine: "Warning: possible octave jump in ", .name$,
                ... " at ", fixed$(.time, 3), " s (",
                ... fixed$(.previousF0, 1), " to ", fixed$(.f0, 1), " Hz)."
            endif
        endif
        .previousF0 = .f0
    endfor
endproc

procedure normalizedPitchDraw: .first, .last, .title$, .duration, .low, .high
    Erase all
    .width = 8.6
    .height = 6.4
    if .last > .first
        .maxName = 0
        for .r from .first to .last
            .maxName = max(.maxName, length(normalizedPitchBatch.name$[.r]))
        endfor
        .width = 9.2 + .maxName * 0.12
        .height = max(.height, 1 + (.last - .first + 1) * 0.3)
    endif
    Helvetica
    Font size: 14
    Select inner viewport: 1.25, 8.25, 0.8, 4.65
    Line width: 1.5
    Axes: 0, .duration, .low, .high
    Draw inner box
    @niceTimeInterval: .high - .low
    Marks left every: 1, niceTimeInterval.major, "yes", "yes", "no"
    Font size: 16
    Text left: "yes", "F0 relative to median (semitones)"
    @normalizedPitchEscape: .title$
    Text top: "yes", normalizedPitchEscape.text$
    Font size: 14
    Colour: "Silver"
    Line width: 1
    Dotted line
    for .i from 2 to normalizedPitchBatch.intervals
        Draw line: normalizedPitchBatch.pseudoStart[.i], .low, normalizedPitchBatch.pseudoStart[.i], .high
    endfor
    Solid line
    Line width: 4
    for .r from .first to .last
        @normalizedPitchStyle: .r
        for .row from 2 to normalizedPitchBatch.rows
            .y1 = normalizedPitchBatch.st[.r,.row - 1]
            .y2 = normalizedPitchBatch.st[.r,.row]
            if .y1 != undefined and .y2 != undefined and normalizedPitchBatch.connect[.r,.row]
                Draw line: normalizedPitchBatch.pseudo[.r,.row - 1], .y1,
                ... normalizedPitchBatch.pseudo[.r,.row], .y2
            endif
        endfor
        for .row to normalizedPitchBatch.rows
            .hasNext = 0
            if .row < normalizedPitchBatch.rows
                .hasNext = normalizedPitchBatch.connect[.r,.row + 1]
            endif
            if normalizedPitchBatch.st[.r,.row] != undefined and
            ... not normalizedPitchBatch.connect[.r,.row] and not .hasNext
                Draw line: normalizedPitchBatch.pseudo[.r,.row] - .duration * 0.003,
                ... normalizedPitchBatch.st[.r,.row],
                ... normalizedPitchBatch.pseudo[.r,.row] + .duration * 0.003,
                ... normalizedPitchBatch.st[.r,.row]
            endif
        endfor
    endfor
    Solid line
    Black
    .grid = Create TextGrid: 0, .duration, "interval", ""
    for .i to normalizedPitchBatch.intervals
        if .i > 1
            Insert boundary: 1, normalizedPitchBatch.pseudoStart[.i]
        endif
        @normalizedPitchEscape: normalizedPitchBatch.label$[.first,.i]
        Set interval text: 1, .i, normalizedPitchEscape.text$
    endfor
    Times
    Font size: 12
    Select inner viewport: 1.25, 8.25, 0.8, 5.6125
    Line width: 1
    selectObject: .grid
    Draw: 0, .duration, "no", "yes", "no"
    removeObject: .grid
    Helvetica
    Font size: 14
    Select inner viewport: 1.25, 8.25, 0.8, 5.6125
    Axes: 0, .duration, 0, 1
    @niceTimeInterval: .duration
    Marks bottom every: 1, niceTimeInterval.major, "yes", "yes", "no"
    Marks bottom every: 1, niceTimeInterval.minor, "no", "yes", "no"
    Font size: 16
    if normalizedPitchBatch.count = 1
        Text bottom: "yes", "Time from first interval (s)"
    else
        Text bottom: "yes", "Time normalized to mean interval durations (s)"
    endif
    if .last > .first
        Font size: 14
        Select inner viewport: 8.55, .width - 0.2, 0.8, 0.8 + (.last - .first + 1) * 0.35
        Axes: 0, 1, 0, .last - .first + 1
        for .r from .first to .last
            @normalizedPitchStyle: .r
            Line width: 4
            .y = .last - .r + 0.5
            Draw line: 0, .y, 0.12, .y
            Black
            @normalizedPitchEscape: normalizedPitchBatch.name$[.r]
            Text: 0.16, "left", .y, "half", normalizedPitchEscape.text$
        endfor
    endif
    Solid line
    Black
    Line width: 1
endproc

procedure normalizedPitchStyle: .index
    .colour = (.index - 1) mod normalizedPitchPalette.size + 1
    Colour: normalizedPitchPalette.colour$[.colour]
    .style = floor((.index - 1) / normalizedPitchPalette.size) mod 3
    if .style = 0
        Solid line
    elsif .style = 1
        Dashed line
    else
        Dotted line
    endif
endproc

procedure normalizedPitchEscape: .input$
    .text$ = replace$(.input$, "\", "\bs", 0)
    .text$ = replace_regex$(.text$, "[%#\^_]", "\\& ", 0)
endproc

procedure normalizedPitchPaletteName: .scheme, .other$
    .name$ = "current"
    if .scheme = 2
        .name$ = "Adjusted_CB_Qualitative_Set1"
    elsif .scheme = 3
        .name$ = "Colour_Blind_Friendly_CB_Qualitative_Dark2_3_colours"
    elsif .scheme = 4
        .name$ = "Greyscale_4_shades"
    elsif .scheme = 5
        .name$ = "ZXSpectrum_14_colours"
    elsif .scheme = 6
        .name$ = "Praat_Native_Colours"
    elsif .scheme = 7
        .name$ = .other$
    endif
endproc

procedure normalizedPitchPalette: .directory$, .name$
    .originalSelection# = selected#()
    .name$ = replace$(.name$, " ", "_", 0)
    if .name$ = "" or index(.name$, "/") or index(.name$, "\") or index(.name$, "..")
        exitScript: "Enter an AERoPlot palette name, such as current."
    endif
    if right$(.name$, 8) != ".palette"
        .name$ += ".palette"
    endif
    .path$ = .directory$ + .name$
    if not fileReadable(.path$)
        exitScript: "AERoPlot colour palette not found: " + .path$
    endif
    .strings = Read Strings from raw text file: .path$
    .lines = Get number of strings
    if .lines < 2
        removeObject: .strings
        if size(.originalSelection#) > 0
            selectObject: .originalSelection#
        endif
        exitScript: "Invalid AERoPlot palette: " + .path$
    endif
    .rgb$ = Get string: 1
    removeObject: .strings
    if size(.originalSelection#) > 0
        selectObject: .originalSelection#
    endif
    @decodeCB_JS_RGB: .rgb$, "normalizedPitchPalette.size", "normalizedPitchPalette.colour$"
    if decodeCB_JS_RGB.error or .size < 1
        exitScript: "Invalid AERoPlot palette: " + .path$
    endif
    .components$ = replace$(.rgb$, "'rgb(", "", 0)
    .components$ = replace$(.components$, ")'", "", 0)
    .components$ = replace$(replace$(.components$, "[", "", 0), "]", "", 0)
    @csvLine2Array: .components$, "normalizedPitchPalette.componentCount", "normalizedPitchPalette.component$"
    if .componentCount != .size * 3
        exitScript: "Invalid AERoPlot palette: " + .path$
    endif
    for .i to .componentCount
        .component = number(.component$[.i])
        if .component = undefined or .component < 0 or .component > 255
            exitScript: "AERoPlot palette has RGB values outside 0-255: " + .path$
        endif
    endfor
endproc

procedure normalizedPitchSave: .path$, .dpi
    Select outer viewport: 0, normalizedPitchDraw.width, 0, normalizedPitchDraw.height
    if .dpi = 2
        Save as 600-dpi PNG file: .path$
    else
        Save as 300-dpi PNG file: .path$
    endif
    appendInfoLine: "Saved: ", .path$
endproc
