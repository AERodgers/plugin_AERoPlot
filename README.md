# AERoPlot - a Praat plug-in for plotting data

AERoPlot allows you to generate elegant plots from data in Praat.

## **Download and installation**
To use it, [download Praat](https://www.praat.org). Praat 6.2.0 or later is recommended. The plugin's version check accepts Praat 6.0.60 or later, but compatibility with all older versions has not been verified.

1. Download this repository as a ZIP and unzip it.

2. Make sure the extracted folder is named exactly **plugin_AERoPlot**. A ZIP
   downloaded from a branch may add a suffix to the folder name; rename it if
   needed. Copy the complete folder, including `windows-ui\bin`, into the
   location from which Praat loads plug-ins (usually the **Praat preferences
   folder**).
    - [Click on this link](https://praat.org/manual/preferences_folder.html) for guidelines on how to locate this folder on your computer.
3. Restart Praat.
4. On Windows, Praat 6.4.60 or newer uses the included Windows helper automatically. No compiler or separate helper installation is required. Older versions continue to use Praat's native interface. If the helper is missing, AERoPlot explains what is unavailable and continues with the native interface.
5. On Windows with Praat 6, the helper warms up in the background at startup.
   In Praat 7 and later it starts only when needed, so the first Windows dialog
   may take a few seconds to appear.

Praat 7 asks for permission when a script writes files or launches the Windows
helper. Different AERoPlot functions may run different scripts and therefore
show separate prompts. **Allow once** permits only the requested action; the
full-trust choice grants the named script and scripts it calls much broader
access. Choose it only if you trust them. To use native dialogs instead of the
Windows helper, select **Praat > AERoPlot > Use Praat interface**; Praat may
still ask permission for file operations.

Bundled files such as the Windows helper and example data are found relative to
the installed plug-in folder. User settings, palettes, and temporary files are
stored in Praat's preferences folder, which can be different from the plug-in
folder.

## **Functionality**

### **PitchPlus and Spectrogram**
The contextual **AERoPlot** menu offers **PitchPlus** and **Spectrogram** when you select a Sound object, with or without a TextGrid. PitchPlus was previously called C3PoGram.

This can generate an **F0 contour** and a possible **secondary parameter** represented by point size and colour intensity.

Possible secondary parameters include:

* **Cepstral peak prominence (CPP)**
* **Intensity residual**
* **H1-H2 of the differentiated glottal pulse**
* **Harmonicity**

It can also draw the **intensity contour** alone or just the **spectrogram (and waveform)** without any contour.

**Spectrogram** always draws a spectrogram and offers a simplified interface without contour settings. It supports the same waveform and TextGrid options as PitchPlus.

### **Normalize pitch contours**

Choose **Praat > AERoPlot > Normalize pitch contours**. This batch workflow
uses the chosen interface on Windows and the native Praat settings dialog on
other platforms. The Windows dialog provides folder browsers and groups settings
into Data, Pitch and Output tabs. Praat waits while the Windows dialog is open;
the dialog closes when Praat performs analysis or opens a colour-management
dialog. Both interfaces
remember the last successful run's settings, including the input folder and an
explicitly entered output folder. **Apply** runs the analysis and reopens the
dialog; **OK** runs it and closes the dialog. Leave the output folder blank to keep using each input
folder as the default. Enter a folder containing at least one `.wav` and
`.TextGrid` pairs with matching basenames, representing
repetitions of the same utterance. Enter the interval tier's name or number.
The Sound and TextGrid time domains must match. Leading and trailing blank
intervals are excluded; all intervals between the first and last labelled
intervals are included. Repetitions must have the same number of intervals in
that span, in corresponding order. Label differences are reported as warnings;
check that the annotations genuinely correspond before interpreting results.
Unmatched files, files containing the wrong object type, and Sound/TextGrid pairs
with different time domains are reported and skipped; at least one usable pair
is required. Unreadable or corrupt files, invalid tiers, differing interval counts
and recordings without usable pitch stop the run with an error.
For anticipated analysis-validation errors, temporary analysis objects are removed
and the original object selection is restored.

The script averages the duration of each corresponding interval across
repetitions. By default, it samples each interval at 20 positions, from 0% to
95% in steps of 5%. A sample's pseudo-time is the sum of preceding mean
durations plus its fractional position times its own interval's mean duration.
For a single usable pair, interval durations remain unchanged and plot time
starts at the first included interval; pitch is still centered on its median.
Autocorrelation pitch settings can be adjusted in the form. Smoothing uses
Praat's Pitch: Smooth bandwidth in Hz: 999 disables smoothing (the default),
and 19 is mild smoothing. When enabled, smoothing is applied before sampling
and calculating the median, so both tables and plots reflect it. The original
pitch values remain in `raw_f0_Hz`; `f0_Hz` contains the values used for
normalization. Original unvoiced samples and gaps remain unvoiced even with
smoothing. Each repetition is centered on the median of its voiced pitch frames
over the selected interval span, in semitones re 1 Hz. Thus the normalized value is
`12 * log2(F0 in Hz) - median(12 * log2(F0 in Hz))`; the reference and the
Hz values are retained in the output.

The optional octave-jump warning reports adjacent voiced pitch frames differing
by at least 9 semitones, before smoothing. It is a prompt to inspect the sound
and spectrogram, not an automatic correction or a diagnosis: genuine jumps may
be flagged, while errors without a voiced-to-voiced jump can be missed. For
suspected pitch halving, try a suitable speaker-specific pitch floor and adjust
the autocorrelation settings, then check the resulting track. Smoothing alone
does not correct octave errors.

Choose whether to draw and save individual contours and/or a superimposed plot.
The final plot remains in Praat's Picture window. Outputs are saved in the
`normalized_pitch` folder inside the output folder; it contains a
mean-duration TSV, a TSV per repetition, and requested PNGs. Repeat runs reuse
that folder and add the same numeric suffix to all files from a run whenever
necessary to avoid overwriting existing files.
Plots use dynamically spaced axes, thicker contours and a labelled TextGrid
tier directly beneath the plot, with the time axis below it. The tier is
aligned with the mean-duration boundaries. Individual plots show their
own labels; overlays show the first repetition's labels. Text is displayed
literally rather than interpreted as Praat style codes. Select an AERoPlot
colour scheme in the form; `Current AERoPlot palette` uses the shared current
palette, and `Other palette by name` accepts the name of a custom palette
already installed in AERoPlot. **Colour settings** can add or select a scheme,
reorder the selected scheme by brightness, perceptual difference or manually,
or restore the original default. These actions update the shared current
AERoPlot palette and select it for the next plot. Line styles vary as palette
colours repeat.

Contour tables include the interval number, fractional position, original and
pseudo times, raw and analysis Hz, median-relative semitones, reference median, and a
`connect_from_previous` flag for preserving unvoiced gaps when plotting the
table elsewhere. Leave the output folder blank to save in
`[input folder]/normalized_pitch`. This default does
not change AERoPlot's shared image folder; explicitly specifying an output
folder updates that shared folder. Existing output is not overwritten.

### **Line spectrum**

Select a Sound, optionally with a TextGrid, and choose **AERoPlot > Line
spectrum**. Choose FFT, LPC, or both. With a TextGrid, select a point tier:
each labelled point produces a separate plot, while blank or whitespace-only
labels are ignored. Without a TextGrid, analyse the whole Sound or enter a
specific time in seconds.

For time slices, the analysis window is the effective Gaussian window length;
the Sound must extend at least one window length on either side of every
selected time. FFT and LPC use the nearest frames of Praat's spectrogram and
autocorrelation LPC analyses, respectively. The whole-sound FFT uses the
complete Sound; whole-sound LPC uses one Gaussian frame spanning the Sound
(its effective window length is half the Sound duration). LPC coefficients
set to 0 use the sampling-rate-based choice from the original script.
Maximum frequency cannot exceed the Sound's Nyquist frequency.

FFT is black and LPC is blue when both are shown. Their dB axes are independent;
automatic ranges or separately specified manual ranges can be used to adjust
their vertical alignment. Both share the frequency axis. Choose **Save**,
**Skip**, or **Cancel** after each plot. A filename uses the Sound object name
and point label; whole-sound and time plots use a descriptive suffix. Existing
files are not overwritten. This workflow uses the Praat interface on all
platforms, including when the Windows interface is selected.
 
### **Plots from data tables**

Create three plot types from tables generated with **Create Table**, or from any well-formed, compatible table or table file:

* **F1–F2 plots**
* **Formant plots** (2+ formants; called “Ladefoged plots” here)
* **Formants-over-time plots** (similar to Ladefoged plots, with time on the x-axis)

Tables created from **Create Table** are very useful for extracting standard acoustic and TextGrid parameters.

## A Quick tutorial using the sample data  
In Praat's Objects window:
* Use **Praat > AERoPlot > Load example sound and text grid** to load the example Sound and TextGrid.
* Select both the Sound and TextGrid objects
* Use **Create Table** to convert the nested TextGrid tiers to a data table
* Select the **Table** to access the F1-F2, Ladefoged, and Formants-over-time plots under **AERoPlot**.
* Select a **Sound** to access **PitchPlus**, **Spectrogram**, or **Line spectrum**; select a Sound and TextGrid to use a tier.
(Note this is more suited to short sound files rather than the full sample data files.)

### How Create Table reads a nested TextGrid

Create Table turns the labels of a TextGrid into one table row per item of the
**base tier**.

* **Base tier**: the finest tier, with one row per interval or point. For example,
  with tiers Speaker, Type, Segment, IPA and Element, where IPA points sit inside
  Segment intervals, choose IPA or Element as the base tier. A Segment base would
  give one row per segment, so segments with one or two formant points could not
  fill the same columns.
* **Other tiers**: tiers that contain the base tier (here Speaker, Type and
  Segment). Each base item takes the label of the item that contains it, and each
  tier becomes a column. Tiers that lie inside the base tier would give empty
  columns, so they are not offered (Windows) or are rejected with a message.
* **Duration tiers** (optional): select up to three interval tiers. Each adds
  a `[tierName]_dur` column in seconds for the interval containing each row.
* **Intensity tiers** (optional): select up to three point or interval tiers.
  Point tiers give intensity at the point. For each interval tier choose mean,
  midpoint, minimum or maximum intensity.
* **Formants** (optional): measured on the base tier, at each point for a point
  tier, or averaged over the interval for an interval tier.

In the original **Create Table** dialog, tier fields
accept either a tier name or its number in the TextGrid. Separate multiple
additional tiers with commas. Numeric tier names can be confused with tier
positions; if an entry matches two different tiers, rename the numeric tier
before continuing. Duplicate tier names also need to be made unique.

Formants are measured on the base tier: at each point for a point tier, or as
the mean of the defined values (in the chosen Hertz or Bark scale) across the
interval for an interval tier. To get one row per point inside a longer
segment, use the finest point tier as the base tier. Select both the vowel and
syllable interval tiers to include their durations, for example. Existing
single-duration settings remain valid; older saved settings for the separate
formant point-tier field are ignored.

Intensity requires a Sound. The selected tier must give at most one measurement
per base row: if an interval base contains multiple points on an intensity tier,
choose that point tier as the base instead. An interval measurement must contain
the complete base item. Points on an interval boundary belong to the interval
on their right. A missing match or undefined measurement is left undefined and
reported in the Info window. Intensity is calculated using Praat's
`To Intensity` with the selected pitch floor (default 100 Hz), automatic time
step and mean subtraction. Interval means are energy averages in dB; extrema
use parabolic interpolation, and point and midpoint values use cubic
interpolation. Values are rounded to one decimal place in dB relative to
20 micropascals; absolute sound pressure levels require a calibrated recording.
The resulting columns identify the tier and statistic, such as
`vowel_intensity_mean_dB` or `points_intensity_dB`.
The Praat dialog shows all three duration and intensity slots at once; the
Windows dialog reveals additional slots as they are selected. The native dialog
is tall and may not fit on shorter displays.

When both a Sound and TextGrid are selected, both interfaces offer separate dropdowns for the interval tier used to crop the plot to its first and last non-empty intervals, and the tier shown with the spectrogram. Point tiers are available for display but not cropping. Choose **Do not crop** to use the full Sound duration, or **No TextGrid** in the display menu to hide the tier. The boundary checkbox controls dotted extensions of tier boundaries or points over the plot; separators in the tier itself remain visible. The TextGrid font can be selected independently; **Times** uses Praat's Times serif face. Axis and TextGrid text use 12 pt, and the title uses 16 pt. Without a selected TextGrid, the TextGrid controls are hidden and the full Sound duration is used. The interfaces share remembered general settings and the boundary checkbox; TextGrid tier selections and font are not remembered between runs. Existing PitchPlotPlus or C3PoGram settings are migrated on first use, leaving the old settings file intact. Spectrogram does not change PitchPlus's contour or spectrogram-toggle preferences.

Choose **Draw** to draw and reopen the settings with all choices intact, including TextGrid choices for the current run. Each redraw replaces the previous picture. Choose **Draw & Exit** to draw and finish, or **Cancel** to finish without drawing again.

You can also practise using the formant Datasets from the Literature, which are baked into Praat (`New --> Table --> Datasets from the literature`). For example, if you use the Peterson and Barney (1952) dataset, use the columns "IPA", "Type", and "Sex" as grouping factors.


## Saving Images
The F1-F2, Ladefoged, Formants-over-time and Line spectrum plots save PNG images, when requested, to `plugin_AERoPlot/data/AERoPlot_Images` inside your [Praat preferences folder](https://praat.org/manual/preferences_folder.html). Their **Save folder** field accepts an absolute path and shares the most recently specified folder across these plot types; leave it blank to restore the default. Missing folders are created when saving, and existing image files are preserved by adding a numbered suffix. The table plots' **Save name** field is a filename, not a path; `.png` is added if needed.

PitchPlus and Spectrogram draw in Praat's Picture window; use the Picture window's save or export commands to save them.

## Quality of Life
The plugin has several quality of life features, including:
 * the ability to display Hertz logarithmically or along the bark scale;
 * memory - menus remember your choices from across different sessions;
 * an automatic legend function, which chooses the optimal location for the plot on the chart;
 * several colour palette choices and colour sorting methods (default, by in order of maximal difference in the colour space, etc.);
 * cross-hatching to help distinguish elements;
 * shading and outlining of text and plot elements to make them more readable;
 * the ability to categorise data by main and sub categories and to use tertiary filters to exclude unnecessary data;
 * a high degree of customisability for displaying / hiding many plot elements.

There are quite a few other not-so-obvious quality-of-life features and many ways to customise your plot in terms of content and appearance. Controls are kept compact to avoid menu bloat.

## Useful Things to know 

PitchPlus can draw an F0 contour with or without a secondary parameter, intensity alone, or a background without a contour. The spectrogram and waveform can be enabled separately. Lower H1-H2 values produce larger, more saturated points. The time-axis tick spacing adjusts to the displayed duration. Window width controls the plot width in inches; spectrogram pre-emphasis is fixed at 8 dB/octave. Both interfaces scale the selected Sound object to 70 dB in Praat; this does not change the original sound file.

PitchPlus, Spectrogram and optional formant extraction from a TextGrid warn before processing recordings longer than 60 seconds. To change the threshold, edit `warningSeconds` in the `warnLongRecording` procedure in [the general function bank](plotScripts/_genFnBank.praat).

For formants-over-time plots with relative time, each combination of main factor and repetition must have exactly one row for the chosen reference element. If repetitions are present, provide a repetition column; missing or duplicate reference times are reported instead of producing incorrectly aligned data.

Formants-over-time ellipses describe each comparison-factor and sequencing-factor group separately for each formant. Display jitter does not change their centres or spread.

The Praat scripts in [tests](tests) provide batch tests for shared helpers, image saving and line-spectrum analysis, plus interactive plot smoke tests. For batch tests, put Praat's options before the script filename, for example `Praat --no-plugins --no-pref-files --run tests/shared_helpers.praat`; these flags avoid loading installed plug-ins or changing preferences. The image-save test also takes an absolute path to a test folder that does not yet exist, for example `Praat --no-plugins --no-pref-files --run tests/image_save.praat C:\temp\aeroplot-image-test`, and leaves its test files there for inspection and removal. Run the plot smoke tests from Praat's GUI; their settings windows require choosing **Draw**, **Draw & Exit**, or **Cancel**.

`tests\normalized_pitch.praat` takes an absolute path to a new test folder and
checks batch normalization, gap handling, plot output and invalid inputs. Praat
7 may require `--FULL-TRUST` for this test's file operations; use it only for
scripts you trust. `tests\normalized_pitch_form.praat` additionally tests the
form and save-folder behaviour. Run it with `--pref-dir` set to an existing
isolated preferences folder, and pass a new test folder and that preferences
folder as its two arguments.
`tests\windows_normalized_pitch.praat` exercises the Windows dialog on an
interactive desktop with the same arguments. First try zero points and dismiss
the validation message; then set points per interval to 12, press **Apply**,
restore the default palette in **Colour settings**, press **OK**, and cancel
the reopened test dialog after changing a field. It checks outputs, selection and
remembered settings.

On Windows, run `tests\table_tier_references_isolated.ps1` with `-Praat` and a
new `-TestDirectory` to check tier name and number resolution, ambiguity and
type errors, and vowel duration extraction. The runner also accepts an optional
`-SampleTextGrid` argument for the documented 35-row sample regression.
`tests\line_spectrum_ui_isolated.ps1` takes the same `-Praat` and new
`-TestDirectory` arguments and checks the native dialogs, per-image decisions,
filenames and shared save folder on an interactive Windows desktop.

### Interfaces

Every workflow has the same functions behind up to three interfaces. Interface
code only collects settings; shared code validates them and does the work.

1. **Praat interface**: the native pause windows. Line spectrum currently uses
   this interface only. It is the fallback
   whenever another interface cannot be used, and the default everywhere except
   on Windows.
2. **Command-line interface**: `plotScripts\cli_table.praat`,
   `cli_pitch_plus.praat` and `cli_spectrogram.praat` use Praat `form` fields so
   they can be run with `Praat --run`. All fields are positional, and the output
   path and an overwrite flag are always supplied, so nothing is asked
   interactively. Dropdown fields take the option text (for example `F1 and F2`
   or `300 dpi`), and tick boxes take 0 or 1. F1-F2, Ladefoged and
   formants-over-time forms are not available yet.
3. **Windows interface** (Normalize pitch contours, Create Table, PitchPlus, Spectrogram, F1-F2, Ladefoged and Formants-over-time;
   the default on Windows): see below.

Choose between the Praat and Windows interfaces with **Praat > AERoPlot >
Use Praat interface** or **Use Windows interface**. These two entries appear
on Windows only; elsewhere the Praat interface is the only one, so there is
nothing to choose. Until you choose, Windows uses the Windows interface when it
is usable. The choice
is remembered in `data\vars\ui_mode.txt`. If Windows was selected but is no
longer usable, AERoPlot explains why and continues with the Praat interface,
remembering that fallback to avoid repeated warnings. When the bundled helper
is missing on Windows, the same explanation is shown even before an interface
has been selected. After fixing the issue, choose **Use Windows interface** to
re-enable it; that menu command reports the specific prerequisite that is
missing. F1-F2, Ladefoged and Formants-over-time use the Windows
interface when one Table is selected and the Praat interface otherwise (for
example to read a table file).

The three Windows table-plot dialogs share appearance, colour,
image-saving and action controls. They keep the settings window open for
redrawing, save the currently displayed plot, and offer **Draw & Exit**.
The Ladefoged dialog lets you choose a sequencing factor, an optional
comparison factor, and up to four numeric formant columns. It also includes
level selection and filters, x-axis labels, plot layers and frequency scale.
The Formants-over-time dialog adds a numeric time column, an optional
repetition column and a reference element. If a reference is selected, each
included comparison group and repetition must have exactly one reference time.
The reference element can be excluded from the plotted sequencing levels.

When Praat starts on Windows the plug-in launches the helper in the background
so Windows can check and load it before the first dialog is opened.

Optional text fields (such as the duration tier, title and
TextGrid in the PitchPlus and Spectrogram forms) are switched off by leaving
them blank or entering `none` or `null` in any capitalisation. Required fields
never accept these values, and `0` is not an off value.

Tiers can be given by name or number in Create Table and the PitchPlus and
Spectrogram forms. The native Praat table-plot dialogs accept a column header
or column number; the Windows table-plot dialogs use dropdowns populated from
the selected Table's headers. If a header is itself a number that differs from
its position, the number is ambiguous; use descriptive headers. A missing
column is reported with the list of real headers.

`tests\interface_helpers.praat` (run with `--pref-dir` set to a new folder and
that folder as its argument) checks off values, column resolution, interface
preferences, and Windows readiness for unsupported Praat versions, a missing
helper and non-Windows platforms. `tests\cli_forms_isolated.ps1` runs the
command-line forms against sample files (`-Praat`, a new `-TestDirectory` and
`-SampleDirectory`).
`tests\windows_fot_isolated.ps1` exercises the bundled Windows Formants-over-time
dialog, including drawing and saving, with `-Praat` and a new `-TestDirectory`.

The main native Praat dialog procedures for F1-F2, Ladefoged, formants over
time, and Create Table live in separate `_praat_*_ui.praat` files. PitchPlus and
Spectrogram share a plotting script with separate native, Windows and form
dialog procedures. These adapters still use the existing shared variables and
settings; the shared filtering, colour, saving and warning prompts have not yet
been separated from their processing procedures.

On Windows, `tests\praat_ui_refactor_isolated.ps1` exercises the native
PitchPlus and Spectrogram draw-and-exit paths and opens and exits the initial
native dialogs for the other four workflows. It runs in an interactive desktop
and requires a new test directory:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\praat_ui_refactor_isolated.ps1 -Praat "C:\Program Files\Praat\Praat.exe" -TestDirectory "C:\temp\aeroplot-native-ui-test"
```

The test saves PitchPlus and Spectrogram images in the test directory for
comparison. It does not yet test the complete table or formant-plot workflows.

## Experimental Windows interfaces

These Windows Forms interfaces are **proofs of concept, not a finished
installer**. They are launched from Praat, while Praat remains responsible for
processing and drawing. The original Praat dialogs remain available. The
prebuilt `windows-ui\bin\AERoPlotWindowsUI.exe` is included in the repository
download, so end users do not need to build it.

To use the Windows interfaces:

1. Use Praat 6.4.60 or newer. The prototype was tested with Praat 6.4.60.
2. Copy the complete folder, including `windows-ui\bin`, into Praat's
   plug-in location as described above and restart Praat.

Developers who change the C# helper can regenerate it by running
`windows-ui\build.cmd`; this requires the .NET Framework 4 compiler. The
generated helper is intentionally included in downloads for end users.

### Create Table

Select one Sound and one TextGrid, choose **Use Windows interface** as above,
then choose **Create Table** under **AERoPlot**. The dialog lists the actual tier names and
creates a Table in the same Praat session.

Choose a base tier and, optionally, additional tiers. Additional tiers are
processed in their TextGrid order. The dialog also offers an optional
**Duration** tier, formant extraction (F1 to F4, in Hertz or Bark) with the
`To Formant (Burg)` settings, and remembers its settings between runs. The
settings are shown in two columns so the dialog fits on one screen; the
formant analysis fields appear only when formants are selected. Tier names
must be unique and cannot be empty, contain leading/trailing or repeated
spaces, commas, quotes, wildcard characters, tabs or line breaks. Table names
must start with an English letter and use only English letters, digits and
underscores. The Windows dialog cannot handle very long lists of tier names. Use the
original action if these restrictions are unsuitable.

Praat waits while the Windows dialog is open, so its windows will not respond
until the dialog is closed. Cancel leaves the original selection intact. If
Praat is forcibly closed while the dialog is open, close the dialog separately.
This synchronous design avoids sending a command to a different Praat session,
but needs further usability and error-handling work before release.

### F1-F2 plot

With one Table selected, **F1-F2 plot** opens a Windows dialog that stays open
while Praat remains usable.

* **Data**: dropdowns of the table's columns for the main and secondary factors
  and for F1 and F2. F1 and F2 are pre-selected from numeric columns whose names
  look like them (`F1`, `f1`, `Formant1`, `F_1_Hz`, but not `F10`). Bark is
  chosen when the names say Bark or all F2 values are below 30.
* **Include**: tick the levels of each factor to draw. **Add filter** keeps only
  chosen values of any other column.
* **Plot**: title, size, legend and the F1 and F2 ranges (reset when the input
  units change).
* **Appearance**: **Font**, **Output units**, **Save folder** and **Colour
  settings** open small dialogs and show the current choice. Colour changes
  apply when you press **OK**; manual re-sorting, matching levels to colours
  and adding a scheme open their Praat windows immediately. Matched colours
  remain in use across redraws until changed or this dialog closes. Selecting
  another palette or sorting option clears the matches.
  **Restore the original default palette** restores the original colours and
  ordering without deleting custom schemes.
* **Layers**: how to mark data points, show means, the core level, the most
  prominent layer, ellipses and arrows.

**Draw** keeps the dialog open; **Draw & Exit** draws and closes it. **Save
image** saves the plot now shown in the Picture window under **Save name** in
the save folder; drawing alone never writes a file. Settings are remembered in
`data\vars\f1f1Plot.var`, shared with the Praat interface. The source is
`windows-ui\TablePlotUI.cs`, with the Praat side in
`plotScripts\_windows_f1f2_ui.praat`.
`tests\windows_f1f2_isolated.ps1` checks the dialog (Draw, Save image, Draw &
Exit, selection restored) with the same `-Praat` and `-TestDirectory`
arguments as the other Windows tests.

### PitchPlus and Spectrogram

With **Use Windows interface** chosen, the **PitchPlus** and **Spectrogram**
actions are available for a Sound, with or without a TextGrid, and open a
Windows dialog.
They expose the existing plot settings in a Windows dialog, including the
TextGrid crop/display controls when a TextGrid is selected. Spectrogram hides
PitchPlus-only controls. **Draw** redraws and keeps the dialog open; **Draw & Exit**
draws once and closes it. Praat's existing plotting procedures still do the
analysis and drawing; with **Use Praat interface** the same actions keep their
Praat pause forms.

The Windows dialog for PitchPlus and Spectrogram is not modal: Praat stays
usable while it is open. **Draw** sends a request to Praat, which draws the plot
in the Picture window; the dialog stays open and its buttons are disabled until
drawing finishes. The dialog shows the Sound duration and asks before drawing
recordings longer than 60 seconds; confirmation applies to later redraws in that
dialog. **Draw & Exit** draws and then closes the dialog; **Cancel** closes it
without drawing. The dialog closes by itself if Praat exits. If an input object
is removed while the dialog is open, Praat reports it on the next Draw. Draws
use the current contents of the selected objects; close and reopen the dialog
after changing the TextGrid's tier structure so its tier choices refresh. After
each Draw the Objects selection is restored and the Picture viewport covers the
complete image, including any waveform and TextGrid tier, at the selected
width. Plot settings use the existing PitchPlus settings file, so the
interfaces share remembered general settings.

Requests travel through Praat's `Message.txt` in its preferences folder. The
Windows helper serializes its own plot requests and refuses a request if
another AERoPlot plot is still in progress. Other tools that write to the same
`Message.txt` do not share that lock, so avoid using them while a plot is being
drawn. The explicit `windowsPitchPlusPrototype.praat` and
`windowsSpectrogramPrototype.praat` scripts, used by the tests, and the Create
Table dialog remain synchronous.

`tests\windows_async_plot_isolated.ps1` copies the plug-in runtime files into a
new preferences folder, loads them normally, and uses the bundled helper
to check the asynchronous plot dialog (Praat responsive while open, repeated
Draw, Draw & Exit, selection restored, plot saved, and dialog closing when
Praat exits). It also captures the live Praat Picture window as
`praat-picture-window.png` and saves the exported plot for visual inspection.
Run it from the repository root with a new test directory:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\windows_async_plot_isolated.ps1 -Praat "C:\Program Files\Praat\Praat.exe" -TestDirectory "C:\temp\aeroplot-clean-install-test"
```

The test needs an interactive Windows desktop and leaves its isolated profile,
screenshots and output images in the test directory.

The Windows UI tests in [tests](tests) require Windows, Praat, and an
interactive desktop. Tests that compile the helper also require the .NET
Framework compiler. `tests\windows_plot_ui_isolated.ps1` exercises the bundled
helper in a new isolated preferences folder and automates Table, PitchPlus,
Spectrogram, redraw, no-TextGrid, title, and cancellation checks. Run it from
the repository root using a test directory that does not already exist:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\windows_plot_ui_isolated.ps1 -Praat "C:\Program Files\Praat\Praat.exe" -TestDirectory "C:\temp\aeroplot-plot-ui-test"
```

The test opens and controls several Praat and dialog windows, and leaves its
isolated test files for inspection. The table prototype's example comparison
test is described below; all UI tests are separate from the existing batch
tests.

The example comparison test runs both interfaces on the example Sound and
TextGrid and compares the complete tab-separated Tables. It requires a Praat
GUI and an `AEROPLOT_TEST_RESULT` environment variable containing an absolute
path in a test directory; it writes the result and two `.tsv` files there. Run
it once with its `Base tier times only` argument set to `yes` and once with
`no`, using a different unused result path each time. In both dialogs choose
`Element` as the base tier and `Speaker`,
`Context`, and `Segment` as additional tiers, in that order. In the original
dialog, name the Table `native_comparison`, choose no formants, and clear the
duration-tier field. Match the timing checkbox to the script
argument in both dialogs. The test expects 35 rows and either 5 or 9 columns.

### Asynchronous integration experiment

The separate [isolated test](tests/windows_async_isolated.ps1) investigates
whether Praat can remain responsive while a companion dialog is open. It is
not a user-facing action. On Windows, with Praat and the .NET Framework 4
compiler installed, run it from the repository root in an interactive desktop:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass -File tests\windows_async_isolated.ps1 -Praat "C:\Program Files\Praat\Praat.exe" -TestDirectory "C:\path\to\new-test-directory"
```

Choose a test directory that does not exist. The test creates it, copies Praat
into separate instance directories, builds a test helper there, and leaves
these files for inspection. It opens and controls several Praat and dialog
windows; avoid interacting with them during the test.

The test checks responsiveness, changed selection, two overlapping dialogs,
cancellation, errors after either original object is removed, and the test
driver refusing to send to a closed Praat process. The driver, not the helper,
delivers callbacks and checks whether Praat has closed; the helper does not
automatically close when Praat exits. The callback creates a simple test Table,
not the complete AERoPlot output.

Each test instance has its own preferences directory. Praat's Windows messaging
uses a shared `Message.txt`, so targeting a specific window is not sufficient
to avoid interference from other senders that do not use the AERoPlot helper's
request lock. Automatic helper lifecycle and edits to input objects while the
dialog is open remain areas for further testing. The Create Table Windows
dialog remains synchronous; the PitchPlus and Spectrogram dialogs use this
mechanism (see above).

## Legacy Manual

[v1.4 PDF manual](AERoPlot_v.1.4_Manual.pdf) remains available as a guide to plotting options, but its installation instructions, menus, and some features may be outdated. Use this README for current installation and access instructions. The [editable Word version](AERoPlot_v.1.4_Manual.docx) is also included for a future update.


## Known issues / future plans:
* The full interactive Formants over Time workflow still needs validation.
* There will be an easily accessible archive function to make facilitate the reproduction and alteration of previous plots.
* Intelligibility / intuitiveness of menus will be improved (feedback much appreciated and needed here).
___

The plugin is free software: you can redistribute it and/or modify it under the terms of the GNU General Public License as published by the Free Software Foundation, either version 3 of the License, or (at your option) any later version.

The plugin is distributed in the hope that it will be useful, but WITHOUT ANY  WARRANTY; without even the implied warranty of MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE. See the GNU General Public License for more details.

You should have received a copy of the GNU General Public License along with this. If not, see <http://www.gnu.org/licenses/>.
