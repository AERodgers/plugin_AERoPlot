# Batch pitch analysis. Arrays and tables are retained until all inputs have
# passed validation, so an invalid repetition cannot produce partial output.
procedure normalizedPitchBatch: .input$, .tier$, .points, .floor, .ceiling, .timeStep, .candidates,
... .silence, .voicing, .octave, .jump, .voiced, .output$, .individual, .overlay, .dpi
    .input$ = replace$(.input$, "\", "/", 0)
    .output$ = replace$(.output$, "\", "/", 0)
    if not folderExists(.input$)
        exitScript: "Input folder does not exist: " + .input$
    endif
    if .points < 1 or .points != floor(.points)
        exitScript: "Points per interval must be a positive integer."
    endif
    if .floor <= 0 or .ceiling <= .floor or .timeStep < 0 or .candidates < 2 or
    ... .silence < 0 or .silence > 1 or .voicing < 0 or .voicing > 1 or
    ... .octave < 0 or .jump < 0 or .voiced < 0
        exitScript: "Invalid autocorrelation pitch settings. Check the floor, ceiling, time step, candidates, thresholds and costs."
    endif
    if .output$ = "" or (left$(.output$, 1) != "/" and mid$(.output$, 2, 2) != ":/")
        exitScript: "Enter an absolute output folder."
    endif
    .grids = Create Strings as file list: "TextGrid files", .input$ + "/*.TextGrid"
    .count = Get number of strings
    if .count < 2
        exitScript: "The input folder must contain at least two TextGrid and WAV pairs."
    endif
    for .r to .count
        selectObject: .grids
        .gridName$[.r] = Get string: .r
        .name$[.r] = left$(.gridName$[.r], length(.gridName$[.r]) - 9)
        .wav$[.r] = .input$ + "/" + .name$[.r] + ".wav"
        if not fileReadable(.wav$[.r])
            exitScript: "Missing matching WAV file for " + .gridName$[.r]
        endif
    endfor
    .wavs = Create Strings as file list: "WAV files", .input$ + "/*.wav"
    .wavCount = Get number of strings
    for .w to .wavCount
        selectObject: .wavs
        .wavName$ = Get string: .w
        .base$ = left$(.wavName$, length(.wavName$) - 4)
        if not fileReadable(.input$ + "/" + .base$ + ".TextGrid")
            exitScript: "Missing matching TextGrid for " + .wavName$
        endif
    endfor
    removeObject: .wavs, .grids

    for .r to .count
        .sound = Read from file: .wav$[.r]
        .soundStart = Get starting time
        .soundEnd = Get end time
        .grid = Read from file: .input$ + "/" + .gridName$[.r]
        .gridStart = Get starting time
        .gridEnd = Get end time
        if abs(.soundStart - .gridStart) > 0.000001 or abs(.soundEnd - .gridEnd) > 0.000001
            exitScript: "Sound and TextGrid time domains differ for " + .name$[.r]
        endif
        @resolveTierNumber: .grid, .tier$, "Interval tier in " + .gridName$[.r], "interval"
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
            exitScript: "The selected tier has no labelled intervals in " + .gridName$[.r]
        endif
        .n = .last - .first + 1
        if .r = 1
            .intervals = .n
        elsif .n != .intervals
            exitScript: "Interval count differs in " + .gridName$[.r] + ". Check the annotations."
        endif
        for .i to .intervals
            .index = .first + .i - 1
            .start[.r,.i] = Get start time of interval: .tierNumber, .index
            .end[.r,.i] = Get end time of interval: .tierNumber, .index
            .label$ = Get label of interval: .tierNumber, .index
            if .r = 1
                .labels$[.i] = .label$
            elsif .label$ != .labels$[.i]
                appendInfoLine: "Warning: interval ", .i, " label differs in ", .gridName$[.r], "."
            endif
            .duration = .end[.r,.i] - .start[.r,.i]
            if .duration <= 0
                exitScript: "An interval has non-positive duration in " + .gridName$[.r]
            endif
            if .r = 1
                .mean[.i] = 0
            endif
            .mean[.i] += .duration / .count
        endfor
        selectObject: .sound
        .pitch[.r] = To Pitch (ac): .timeStep, .floor, .candidates, "no",
        ... .silence, .voicing, .octave, .jump, .voiced, .ceiling
        .median[.r] = Get quantile: .start[.r,1], .end[.r,.intervals], 0.5, "semitones re 1 Hz"
        if .median[.r] = undefined
            exitScript: "No voiced pitch values in the selected intervals of " + .name$[.r]
        endif
        removeObject: .sound, .grid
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
        ... "interval proportion real_time_s pseudo_time_s f0_Hz f0_relative_ST median_f0_ST_re_1Hz connect_from_previous"
        for .i to .intervals
            for .p from 0 to .points - 1
                .row = (.i - 1) * .points + .p + 1
                .fraction = .p / .points
                .real = .start[.r,.i] + .fraction * (.end[.r,.i] - .start[.r,.i])
                .pseudo[.r,.row] = .pseudoStart[.i] + .fraction * .mean[.i]
                .connect[.r,.row] = .row > 1
                selectObject: .pitch[.r]
                .f0 = Get value at time: .real, "Hertz", "Linear"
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
                Set numeric value: .row, "f0_Hz", .f0
                Set numeric value: .row, "f0_relative_ST", .st[.r,.row]
                Set numeric value: .row, "median_f0_ST_re_1Hz", .median[.r]
                Set numeric value: .row, "connect_from_previous", .connect[.r,.row]
            endfor
        endfor
        if .voicedSamples = 0
            exitScript: "No voiced pitch was found at the requested sample points in " + .name$[.r] + ". Increase the points per interval."
        endif
    endfor

    # Allocate a fresh run directory so tables and images are never overwritten.
    .run$ = .output$ + "/normalized_pitch"
    .suffix = 1
    while folderExists(.run$)
        .run$ = .output$ + "/normalized_pitch_" + string$(.suffix)
        .suffix += 1
    endwhile
    @prepareImageSave: .run$, "probe"
    .meanTable = Create Table with column names: "mean_interval_durations", .intervals,
    ... "interval label mean_duration_s pseudo_start_s"
    for .i to .intervals
        Set numeric value: .i, "interval", .i
        Set string value: .i, "label", .labels$[.i]
        Set numeric value: .i, "mean_duration_s", .mean[.i]
        Set numeric value: .i, "pseudo_start_s", .pseudoStart[.i]
    endfor
    Save as tab-separated file: .run$ + "/mean_interval_durations.tsv"
    for .r to .count
        selectObject: .table[.r]
        Save as tab-separated file: .run$ + "/" + .name$[.r] + "_normalized_pitch.tsv"
    endfor
    .margin = max(1, (.high - .low) * 0.1)
    .low -= .margin
    .high += .margin
    if .individual
        for .r to .count
            @normalizedPitchDraw: .r, .r, .name$[.r], .duration, .low, .high
            @prepareImageSave: .run$, .name$[.r] + "_normalized_pitch"
            @normalizedPitchSave: prepareImageSave.path$, .dpi
        endfor
    endif
    if .overlay
        @normalizedPitchDraw: 1, .count, "Normalized pitch contours", .duration, .low, .high
        @prepareImageSave: .run$, "superimposed_normalized_pitch"
        @normalizedPitchSave: prepareImageSave.path$, .dpi
    endif
    appendInfoLine: "Normalized pitch output: ", .run$
    for .r to .count
        removeObject: .table[.r], .pitch[.r]
    endfor
    removeObject: .meanTable
endproc

procedure normalizedPitchDraw: .first, .last, .title$, .duration, .low, .high
    Erase all
    .width = 8
    .height = 5
    if .last > .first
        .width = 10
        .height = max(5, 1 + (.last - .first + 1) * 0.25)
    endif
    Select outer viewport: 0, 7, 0, .height
    Helvetica
    Font size: 12
    Axes: 0, .duration, .low, .high
    Draw inner box
    Marks bottom: 5, "yes", "yes", "no"
    Marks left: 5, "yes", "yes", "no"
    Text bottom: "yes", "Time normalized to mean interval durations (s)"
    Text left: "yes", "F0 relative to median (semitones)"
    Text top: "yes", .title$
    Colour: "Silver"
    Dotted line
    for .i from 2 to normalizedPitchBatch.intervals
        Draw line: normalizedPitchBatch.pseudoStart[.i], .low, normalizedPitchBatch.pseudoStart[.i], .high
    endfor
    Solid line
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
    if .last > .first
        Select inner viewport: 7.2, 9.8, 0.5, .height - 0.5
        Axes: 0, 1, 0, .last - .first + 1
        Font size: 10
        for .r from .first to .last
            @normalizedPitchStyle: .r
            .y = .last - .r + 0.5
            Draw line: 0, .y, 0.15, .y
            Text: 0.19, "left", .y, "half", normalizedPitchBatch.name$[.r]
        endfor
    endif
    Solid line
    Black
endproc

procedure normalizedPitchStyle: .index
    .colour = (.index - 1) mod 6
    if .colour = 0
        Colour: "Blue"
    elsif .colour = 1
        Colour: "Red"
    elsif .colour = 2
        Colour: "Green"
    elsif .colour = 3
        Colour: "Magenta"
    elsif .colour = 4
        Colour: "Cyan"
    else
        Colour: "Black"
    endif
    .style = floor((.index - 1) / 6) mod 3
    if .style = 0
        Solid line
    elsif .style = 1
        Dashed line
    else
        Dotted line
    endif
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
