# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [0.4.0] - 2026-12-04

### Added

- `WithoutLineContinuation` stops a backslash at the end of a line from continuing it. Enter then submits, or in multiline mode does what the `WithIsComplete` predicate says, and the backslash stays in the entry, so a Windows path such as `dir C:\` can be submitted as typed. Without the option nothing changes ([#232](https://github.com/nao1215/prompt/issues/232)).

### Changed

- atago specs in `e2e/atago` run a small program built on the prompt in a real terminal on Linux, macOS, and Windows, and check what Enter does with a trailing backslash with and without the new option.
- Mutation testing runs gomagi instead of gremlins, on the whole package of every pull request that changes Go sources or module files rather than only the lines it changes, and fails below 90%. `terminal.go`, which only a real terminal runs, is left out, as it is from coverage.
- Tests check the boundaries mutation testing found unchecked (reverse search rows and keys, menu scrolling, highlight spans at line breaks, paste redraws, cursor moves of zero), which raises the package's efficacy from 85% to 92%.

## [0.3.3] - 2026-11-27

### Changed

- Fuzzy completion is about 40% faster: a candidate is matched in place instead of being copied into a slice of runes first. Measuring a line for wrapping skips the width table for printable ASCII, which makes redrawing a multiline entry about 12% faster, and a history line without a backslash is read without being decoded, which halves the allocations of loading such a file.
- A history save that leaves entries out decides whether to rotate from the read of the file it already made, without a second look at the file that could fail after the oldest backup is removed.
- CI requires 99% coverage that may not drop, runs the unit tests as `GOARCH=386`, fuzzes every target for 15 seconds on a pull request, fails mutation testing below 90% on the changed lines and below the measured 85% on the weekly run, and compares the benchmarks of the base and the head of a pull request on one runner.

## [0.3.2] - 2026-11-19

### Fixed

- `NewFuzzyCompleter` and reverse search (Ctrl+R) list entries that score the same in the order they were given, which for reverse search is the order they were typed. The sort swapped a pair of tied entries whenever a better match stood after them, so their order depended on what else was in the list.

### Changed

- CI scans the repository with gosec and Trivy on every pull request (Trivy covers dependency vulnerabilities, committed secrets and misconfigurations, and also runs daily). Workflow actions are recorded in `.github/workflows/actions.lock`, which CI verifies against the pinned commits.
- Dependencies updated: `golang.org/x/sys` 0.50.0 and `golang.org/x/term` 0.48.0. The Go minimum stays at 1.26.
- CI scans the commits of pull requests and of pushes to main for committed secrets with gitleaks (Dependabot pull requests are skipped: they only change version numbers, and their read-only token cannot list the commits), runs the tests once more under the race detector, and moves govulncheck to v1.10.0. A new push to a pull request cancels the run it supersedes.
- Property-based, metamorphic and differential tests (with rapid) cover the cursor split, the word and line before the cursor, the fuzzy matcher and the history, and draw 20,000 inputs per test every night. Mutation testing with gremlins runs on the lines a pull request changes and on the whole package weekly; `doc/testing.md` records the first score and how to run each technique.

## [0.3.1] - 2026-09-28

### Changed

- No change to the library's code or API since 0.3.0. This release only covers repository and CI work.
- CI runs govulncheck against the Go vulnerability database on pull requests, pushes to main and daily, for the go.mod minimum and the latest Go, and a nightly workflow fuzzes every Fuzz target instead of only replaying the seed corpus.
- CI workflows run with least-privilege token permissions and pin third-party actions by commit SHA; CodeQL and OpenSSF Scorecard workflows were added, and golangci-lint moved to v2.14.0.
- The README gained an all-contributors section.

## [0.3.0] - 2026-09-21

### Changed

- prompt now requires Go 1.26 or later (was 1.24). golang.org/x/term had been held at v0.40.0 because later releases require a newer Go; it moves to v0.46.0 and golang.org/x/sys to v0.48.0, both declaring `go 1.26.0`. Go 1.26 and 1.27 are the two releases the Go team still supports.

## [0.2.1] - 2026-09-12

### Changed

- Dependencies updated: `github.com/mattn/go-runewidth` 0.0.30, `github.com/mattn/go-isatty` 0.0.24 and `github.com/clipperhouse/uax29/v2` 2.7.0. `golang.org/x/term` and `golang.org/x/sys` are still held at 0.40.0 and 0.41.0: the whole golang.org/x family now declares `go 1.26.0`, and this library's floor is 1.24.0, which is a promise to its callers.
- CI cross-builds for FreeBSD, OpenBSD and NetBSD. The terminal handling is split by build tag into a Windows half and a `!windows` half, so every BSD compiles the same files macOS does, and nothing was checking that they still compile.

### Added

- The read loop's answer to every action a key can be bound to, held by a table. Each action is bound to a key nothing binds and driven on a line with the cursor inside it, so what it does is visible on both sides. The reason it exists: `ActionHistoryUp` and `ActionHistoryDown` were exported, documented and bindable, and the read loop had no case for either, so a key bound to one did nothing and nothing said so. An action is only real where the loop answers it, and this is the list of the answers.

- The read loop's answer to every byte it can see, enumerated and held by tests. Each of the thirty-two bytes below a space, and the delete byte above the printable range, types a line around it, so what it did shows in the entry that comes back or in the error that ended it; the same is done for the bytes that are not valid UTF-8, where the number of replacement characters is what tells an overlong encoding from a surrogate. Both rules are now in the package documentation as well: a control byte the key map binds to nothing is dropped, because putting a raw control byte into the line would be worse than losing it, and a byte that is not valid UTF-8 is typed as U+FFFD, which is visible where dropping it would be silent and leaves the entry valid UTF-8 where keeping the byte would not. The mock terminal the tests drive holds the script as bytes and decodes it the way the real terminal does, rather than as runes: holding runes decoded them in the test file, where a byte that is not valid UTF-8 became U+FFFD before the prompt had seen it, so a test of what the prompt does with such a byte was a test of that conversion. Nothing in the package changed; what changed is that it is written down and checked, since the two bugs found in this surface last week were both in paths no test drove.

## [0.2.0] - 2026-09-02

### Changed

- The documentation says what a trailing backslash does. A line ending in one is continued rather than submitted -- in either mode, with or without `WithMultiline`, and whatever the `WithIsComplete` predicate says -- and the backslash is taken out of the entry, since it said how to read the line rather than being part of it. `WithMultiline`'s godoc said "without it Enter always submits", which this is the exception to.

- The documentation says what a bracketed paste does to the keys inside it: between the markers a terminal wraps a paste in, every key is content, so a newline does not submit, Tab does not complete and Ctrl+C does not interrupt, which is what keeps a pasted statement from running itself a line at a time. It follows that a paste opened and never closed -- which a terminal does not do, but a program writing the input by hand can -- holds the line until the input or the context ends, and `Run`'s godoc now says so beside the list of what ends a line. The behavior is unchanged and is now covered by tests.

### Fixed

- An entry can end in a backslash, by typing two ([#167](https://github.com/nao1215/prompt/issues/167)). Enter asked whether the line's last non-whitespace character was a backslash, so two of them continued the line as one did and one of the two was deleted: there was no way to end an entry in a backslash and no way to say so, while the obvious thing to try -- doubling it, which is what a shell takes as an escaped backslash -- ate a character instead. Enter now counts them. An odd number ends in a continuation marker, which is removed as before; an even number is data and the line submits with every one of them.

- `ESC O` no longer eats the key pressed after it ([#165](https://github.com/nao1215/prompt/issues/165)). SS3 -- what a terminal sends for F1 through F4 and several keypad keys, and what Alt+O sends on its own -- was read as `ESC O` plus exactly one rune, whatever that rune was, and the rune was thrown away when it was not part of a sequence. Enter was the worst of them: pressing Alt+O and then Enter left the line unsubmittable, and the next Enter submitted it, so from the outside the first Enter did nothing. Ctrl+A and Backspace went the same way. The CSI branch beside it has had a case for this since a byte outside its grammar was found doing the same thing, and its comment names the same symptom; SS3 now shares the rule, so a rune outside the final-byte range ends no sequence and is pushed back for whoever typed it.

### Added

- `WithoutHistory` builds a prompt that keeps no history: nothing is remembered, the arrow keys and Ctrl+R have nothing to walk, `AddHistory` and `SetHistory` do nothing, and no file is read or written. `Run` remembers every line it returns, so without it a one-off question -- a password, a token, an answer holding something private -- is walkable with the Up key for the rest of the session and written to disk if the prompt was given a file. Version 0.1.0 removed the only way to ask for this, which was the `Enabled` field of the `HistoryConfig` it unexported; this is that capability back, as one option rather than a five-field struct. Like the other history options it is last-wins.

## [0.1.0] - 2026-09-02

### Breaking Changes

- The exported surface is what a program uses, and the rest is unexported or gone (PR [#162](https://github.com/nao1215/prompt/pull/162)). It carried go-prompt's vocabulary and this package's own history: a `Suggest` alias, a `Config` struct whose every field was API because `Option` was a function over it, a `Theme` field beside `ColorScheme` with `WithTheme` and `WithColorScheme` writing to either, three ways to ask for a history, Get-prefixed accessors and two entry points for reading a line. Exported top-level names go from 44 to 37 and methods from 26 to 19.

  Migration, one line each: `p.Run()` is `p.Run(context.Background())`, and `p.RunWithContext(ctx)` is `p.Run(ctx)`. `prompt.WithColorScheme(t)` is `prompt.WithTheme(t)`. `prompt.WithMultiline(true)` is `prompt.WithMultiline()`. `prompt.WithHistory(&prompt.HistoryConfig{MaxEntries: n, File: f})` is `prompt.WithFileHistory(f, n)`, and without a file `prompt.WithMemoryHistory(n)`; the file history keeps a megabyte and three backups, which were the defaults, and a history can no longer be disabled, which nothing did. `p.GetHistory()` is `p.History()`, and `p.ClearHistory()` is `p.SetHistory(nil)`. `d.GetWordBeforeCursor()` is `d.WordBeforeCursor()` and `d.GetWordBeforeCursorEscaped()` is `d.WordBeforeCursorEscaped()`. `prompt.Suggest` is `prompt.Suggestion`. `prompt.GetDefaultHistoryFile()` is `filepath.Join(dir, "prompt", "history")` over `os.UserConfigDir()`, which is what it computed. A program that built a `prompt.Config` by hand passes the same values to `New` as options. `SetCompleter` and `SetContinuationPrefix` have no replacement: the completer and the continuation prefix are set when the prompt is built. `KeyMap.GetAction` and `GetSequenceAction` are `Action` and `SequenceAction`. `ActionPasteStart` and `ActionPasteEnd` are unexported, and the JSON tags on `Color`, `ColorScheme` and `SuggestionColors` are gone, since nothing read them.

### Added

- Godoc examples for the exported surface (PR [#162](https://github.com/nao1215/prompt/pull/162)). The ones that open a terminal are compiled and not run, so they cannot rot; the ones over `Document`, the two completers, `Suggestion.Replace` and `Color.ToANSI` run with an output.

### Changed

- The package documentation is written around what the package does rather than around go-prompt (PR [#162](https://github.com/nao1215/prompt/pull/162)): reading a line, the options, completion, keys, multiline entries, the gap between prompts, and goroutines, with what `Run` returns and why in one place.

- `SECURITY.md` names the supported release series, the way filesql's does, and says what the library touches (PR [#162](https://github.com/nao1215/prompt/pull/162)).

- The mock terminal lives in a test file (PR [#162](https://github.com/nao1215/prompt/pull/162)). It was compiled into every program that imported the package.

## [0.0.30] - 2026-09-02

### Fixed

- An entry taller than the terminal is redrawn in place instead of scrolling the screen on every keystroke (PR [#130](https://github.com/nao1215/prompt/pull/130), [df75ebc](https://github.com/nao1215/prompt/commit/df75ebc), [#124](https://github.com/nao1215/prompt/issues/124)). The renderer drew the whole block whatever the terminal's height, so a twelve-row statement on an eight-row terminal pushed four rows of the session off the top per redraw, and the erase that precedes a redraw is a move up the terminal clamps at its top row, so it started in the middle of the block. Editing a line that had scrolled off drew the caret wherever that clamp left the move. The block now gets a viewport: the rows around the caret the terminal has room for are drawn, the rest are left undrawn, and the row counts the renderer remembers describe that window, which is what the erase arithmetic already took them for.

- The output printed after a multiline entry no longer lands on top of the entry (PR [#130](https://github.com/nao1215/prompt/pull/130), [8a199da](https://github.com/nao1215/prompt/commit/8a199da), [#128](https://github.com/nao1215/prompt/issues/128)). Submitting from a line above the last wrote the line break from the caret's row, so an application printing its result drew it through the rows of the statement below the cursor. The entry is now redrawn with the caret after its last character before the line break is written, which leaves the cursor at the foot of the block.

- Ctrl+C no longer writes `^C` through the entry or leaves rows of it on screen (PR [#130](https://github.com/nao1215/prompt/pull/130), [8a199da](https://github.com/nao1215/prompt/commit/8a199da), [#129](https://github.com/nao1215/prompt/issues/129)). It wrote from wherever the caret was, so it ate the character under the cursor and the rows below it survived into the next prompt, which is told that what is on screen is not its to erase. The interrupt ends the line at the foot of the block, as submitting does.

- `Document.CurrentLine` returns the line the cursor is on rather than the whole entry ([#131](https://github.com/nao1215/prompt/issues/131)). It returned `Text` and never looked at `CursorPosition`, so a completer asked to decide from the current line of a multiline statement was handed every line of it with the breaks still in. A single-line entry hid it, because there the line and the entry are the same string. It is also what go-prompt's method of the same name returns, so a completer ported across no longer changes its answers in silence.

- A key bound to `ActionHistoryUp` or `ActionHistoryDown` walks the history ([#132](https://github.com/nao1215/prompt/issues/132)). Both actions are exported and neither had a case in the read loop, so binding one made the key do nothing. The history walk now lives in one place that the arrow keys and the two actions share, and the actions walk it whatever the entry looks like: on a multiline entry the arrow keys are moving the cursor between lines, which is what leaves the history out of reach and what Ctrl+P and Ctrl+N are bound for.

- Ctrl+R on a multiline entry no longer scrolls the entry off the screen ([#134](https://github.com/nao1215/prompt/issues/134)). The reverse-search block is drawn from the row the caret was left on and was measured against the terminal's whole height, so the rows the entry occupies above the caret were rows nothing counted: a five-row entry on an eight-row terminal pushed itself and four rows of the session off the top the moment the search opened. The block is now bounded by what the terminal has left under the caret, and the header is still drawn however little that is.

- `RunWithContext` returns while a reverse search is open ([#135](https://github.com/nao1215/prompt/issues/135)). The search is a read loop of its own and read the terminal directly, so a canceled context was noticed only on the keystroke after it and an idle prompt never noticed it at all. It now reads through the context the caller was given, and a canceled one ends the call.

- A second Ctrl+C while `WatchInterrupt` is still watching no longer kills the application ([#137](https://github.com/nao1215/prompt/issues/137)). The watcher returned as soon as it had something to cancel for, and the call that gives the signal's default action back was deferred inside it, so the protection ended on the first interrupt rather than when the caller stopped the watch. The window is the one a person presses the key in again: the work has been told to stop and has not finished stopping. The watch now runs until it is stopped, cancels once, and holds what comes after.

- `Close` ends the session below the entry that was on screen ([#138](https://github.com/nao1215/prompt/issues/138)). It wrote its line break from wherever the caret was, so closing a prompt while a `Run` was in progress -- which is how a session is ended from another goroutine -- left the shell's next prompt drawn into the middle of a multiline entry with the rest of it below, and nothing redraws over that. It now moves to the foot of the block first, and writes a carriage return with the line break so the column is right even if the terminal was left in raw mode.

- Typing while more than one `WatchInterrupt` watch is active keeps the order of the keys ([#140](https://github.com/nao1215/prompt/issues/140)). Every watch ran a receiver of its own on the shared reader's channel, and two receivers hold what they took in whichever order the scheduler gives them, so `abcdef` typed through two watches reached the next `Run` as `abdcef`. There is now one watcher for the prompt however many watches are active, and an interrupt cancels all of them, which is what an interrupt means when the work being watched is nested. Two smaller things came with it: a watch outlives the input it watches, because the keyboard having nothing more to say is not the caller saying its work is done, and `Close` ends a watch nobody stopped rather than leaving it holding the interrupt for the rest of the process.

- `NewFileCompleter` completes the word before the cursor rather than the whole line ([#142](https://github.com/nao1215/prompt/issues/142)). It handed everything to the left of the cursor to the path walk, so a line holding anything but the path -- a command, which is what a shell line starts with -- named a directory nothing is called and completed nothing: Tab after `cat /et` offered no files, and after `cat ` it offered none either, because an empty path was read as `.` whose base is `.` and only dot files start with one. The godoc now says what it does not do as well: no `~`, no quoting or escapes, no idea which argument of which command it is completing.

- `NewFileCompleter` offers the path as it was typed ([#143](https://github.com/nao1215/prompt/issues/143)). The candidate was built with `filepath.Join`, which cleans what it builds, so completing `./al` offered `alpha.txt` and completing a path with a doubled separator offered one without it. Neither starts with the word being completed, and a suggestion that does not is dropped before it is drawn, so the key appeared to do nothing. The candidate is now what was typed up to the last separator, exactly as it was written, with the entry's name after it, and a directory is offered with the separator the path was written with rather than always a forward slash.

- `SetTheme(nil)` takes the default theme rather than panicking on the next render ([#145](https://github.com/nao1215/prompt/issues/145)). `New` normalizes a nil scheme, because the renderer reads colors off it on every render without checking, and the setter wrote the value straight through. It also built a whole new renderer to change a color, which threw away what that renderer knew about the screen: a theme changed between one keystroke and the next left the next redraw erasing from the wrong row, drawing the entry a second time under the first.

- A paste is no longer redrawn once per character ([#147](https://github.com/nao1215/prompt/issues/147)). The read loop drew the whole block after every pasted rune, so a twenty-thousand-character statement -- which is what pasting a generated query is -- wrote about fifty megabytes of escape sequences and took seconds before the prompt read another key, which from the outside is a shell that has hung. The paste is now drawn every few hundred characters and once at its end, which for that statement is a hundred kilobytes and sixteen milliseconds.

- A prefix that is not valid UTF-8 is drawn as what it is measured as ([#154](https://github.com/nao1215/prompt/issues/154)). Everything the renderer measures is measured by decoding runes, which turns an invalid byte into U+FFFD and counts the one cell that glyph occupies, while what was written was the raw byte -- so a terminal that drew it as nothing, or as two cells, left the caret that far from the text, and the two drawing paths did not agree with each other either. `singleLine` now normalizes a string that is not valid UTF-8, keeping its fast path for one that is.

- `ThemeAccessible` draws the input in the terminal's own foreground instead of white ([#152](https://github.com/nao1215/prompt/issues/152)). It is the theme someone picks because they need to read the screen, and it was the one naming white on a background it does not choose. It keeps the blue and orange pair, which is what makes it colorblind-safe.

- The default theme draws the input in the terminal's own foreground instead of white ([#152](https://github.com/nao1215/prompt/issues/152)). A prompt that names no theme drew what the user types in bold white, which cannot be seen on a light background: the prefix was there and the line was not. Every foreground a theme picks is wrong on the background it did not assume, so the theme that has not been chosen now picks none for the input or the menu's candidates, and keeps color for what reads on both -- the prefix, the selection, a description.

### Changed

- A `StyleSpan` whose `Color` is the zero value is drawn as ordinary input, in the scheme's `Input` color. It is how a highlighter says it has nothing to say about a run rather than leaving the run out, and it is the same thing the zero `Color` says in a scheme, one level down.

- The zero `Color` is the terminal's own foreground rather than black ([#152](https://github.com/nao1215/prompt/issues/152)). `ToANSI` writes no color for it, which is what makes a `ColorScheme` literal that leaves a field out draw readable text rather than black on black. `Bold` is not a color and still applies on its own.

  Migration: a scheme that asked for black by leaving a `Color` at its zero value now draws in the terminal's foreground. Ask for `Color{B: 1}`, which is black to any eye.

- Ctrl+U deletes the line the cursor is on rather than the whole entry ([#150](https://github.com/nao1215/prompt/issues/150)). It emptied the buffer whatever the entry looked like, so on a statement typed across several lines the key that says "delete the line" discarded the statement, with no undo. Ctrl+K beside it has asked which line it is on since multiline entries existed.

  Migration: the key that discards a whole entry is Ctrl+C, which ends the line and returns `ErrInterrupted`. On an entry of one line Ctrl+U is unchanged, because there the line is the entry.

- Ctrl+L clears the screen and leaves the scrollback ([#149](https://github.com/nao1215/prompt/issues/149)). It sent Erase Saved Lines along with the screen clear, so the output a person had Ctrl+L in front of them -- the results they had been reading -- could not be scrolled back to, and nothing undoes that. What a shell's Ctrl+L sends is the terminal's clear capability, which homes the cursor and erases the screen.

- The key map examples in the README and the godoc bind Ctrl+P and Ctrl+N to the history instead of rebinding Ctrl+L. Every one of them replaced a key the default map already uses, and one bound `ActionNewLine` under a comment that said it cleared the screen.

- `example/shell` hands the whole document to the file completer instead of cutting the command off and putting it back in front of every candidate. Those candidates were dropped by the prompt before they reached the screen, because a suggestion is measured against the word being typed and "cat /etc/hosts" does not start with "/etc/ho": the example's file completion did nothing at all.

## [0.0.29] - 2026-09-01

### Fixed

- The caret is drawn in front of the character it is in front of when that character is the one that took the wrap (PR [#125](https://github.com/nao1215/prompt/pull/125), [b911f6a](https://github.com/nao1215/prompt/commit/b911f6a), [#122](https://github.com/nao1215/prompt/issues/122)). A row the text has filled leaves a terminal holding the cursor on the last cell with the wrap owed rather than taken, and the renderer reported that cell whatever followed it. With the line continuing, the character at the cursor had already been drawn on the next row, so the caret was drawn on top of the last character of the row above and the position before it was drawn in the same cell: pressing Left or Right across a wrap boundary moved nothing the user could see. The filled row is still reported at the end of a line, where nothing has been drawn past it and reporting the row below left the next erase one row too high.

- A completion menu with room for fewer than ten candidates scrolls to its last one (PR [#125](https://github.com/nao1215/prompt/pull/125), [b911f6a](https://github.com/nao1215/prompt/commit/b911f6a), [#123](https://github.com/nao1215/prompt/issues/123)). The scroll offset was capped at the last position ten candidates could be listed from, but ten is only the ceiling on the menu: under a short terminal or a wrapped input it lists fewer, and the cap then refused the offsets that would have brought the last candidates into view. Holding Down through fourteen candidates on an eight-row terminal froze the list after the eleventh while the selection went on advancing, marked on no row, and Enter accepted a candidate that had never been shown. The cap is now the offset of the window that ends on the last candidate.

## [0.0.28] - 2026-09-01

### Added

- `example/demo`, a toy SQL shell showing context-aware completion, syntax highlighting and multi-line statements in one program, and the animation in the README recorded from it (PR [#120](https://github.com/nao1215/prompt/pull/120)). The animation it replaced was a screen recording of a desktop -- window chrome, a recorder's banner and somebody's shell prompt included -- made three months and forty fixes earlier, and nothing in the repository said it had gone stale. It is now generated by [VHS](https://github.com/charmbracelet/vhs) from a tape beside the program it drives, `make demo` records it, and a test fails when the tape, the program or the animation changes without the other two, so the README cannot go on showing something the library no longer does.

### Fixed

- A save no longer deletes entries the history file held without keeping them anywhere (PR [#119](https://github.com/nao1215/prompt/pull/119), [07750be](https://github.com/nao1215/prompt/commit/07750be), [#116](https://github.com/nao1215/prompt/issues/116)). A save writes over the file, so every entry the file holds and the save does not write is destroyed, and only one of the two ways that happens was asked about. `MaxFileSize` cuts what is written, which is the overflow `rotateIfNeeded` was given; `MaxEntries` cuts what is held, and it does it at load, before any save is considered, so the entries it dropped were not in the list that overflow is computed from and could not make it true. A history file with more entries than `MaxEntries` was cut down to `MaxEntries` on the next save with no backup taken, however much room `MaxFileSize` had left. The default limits are 1000 entries and 1MB and an ordinary history of one-line commands reaches 1000 entries long before it reaches a megabyte, so the entry limit is the binding one in practice and it was the one with nothing behind it: starting an application built on `WithFileHistory(path, 100)` and quitting again without typing deleted 400 entries of a 500-entry file, and there was nothing on disk to recover them from. A save now counts what the file holds and rotates when it is about to write fewer entries than that, which is the one question that covers both limits. The once-per-manager latch [#75](https://github.com/nao1215/prompt/issues/75) added is unchanged, so rotation still happens when the file fills rather than on every save.
- Enter on a reverse search that matched nothing leaves the line alone (PR [#119](https://github.com/nao1215/prompt/pull/119), [07750be](https://github.com/nao1215/prompt/commit/07750be), [#118](https://github.com/nao1215/prompt/issues/118)). It returned the query, so Ctrl+R followed by text nothing matches put that text on the command line as though it had been typed there -- and the next Enter, which is the natural thing to press when the first one appeared to do nothing, ran it. The block names the entry Enter would take and with no matches it names none, so there was nothing to accept; an empty history reaches this with no unusual typing at all, because every query fails when there is nothing to match. Enter with no matches now returns nothing, which is what Escape and Ctrl+C already return and what the read loop already handles by leaving the line as the search found it.
- A completion candidate or a recalled history entry holding an escape sequence is drawn rather than obeyed (PR [#115](https://github.com/nao1215/prompt/pull/115), [1ffd3b2](https://github.com/nao1215/prompt/commit/1ffd3b2), [#112](https://github.com/nao1215/prompt/issues/112)). The completion menu and the reverse-search block have replaced every control character with a space before drawing it since [#60](https://github.com/nao1215/prompt/issues/60) and [#61](https://github.com/nao1215/prompt/issues/61); the line being edited did not, and the line is where a candidate and a history entry end up. A menu row reading `select red` was written to the terminal as `select` followed by a real `ESC [ 31 m` the moment it was accepted: the rest of the line turned red and stayed red, and the cursor was drawn four columns right of the last character, because the layout walk measures an escape sequence as no cells while the terminal draws four of them. Every answer the wrap arithmetic gives inherited that -- the column the cursor is moved to, the rows the next redraw erases, where the menu is placed under the input. Neither route is typing: a typed ESC starts a key sequence and a paste is sanitized as it is inserted, so only text an application supplies arrives unfiltered, and a completer built from a file offers whatever the file holds. The line is now flattened once, before anything is measured or written. The buffer is left alone, so `Run` returns the string the completer offered and the history keeps it.
- A prefix holding an escape sequence draws the cursor past the text, and one holding a newline no longer walks the prompt down the screen (PR [#115](https://github.com/nao1215/prompt/pull/115), [1ffd3b2](https://github.com/nao1215/prompt/commit/1ffd3b2), [#113](https://github.com/nao1215/prompt/issues/113)). The prefix reaches the same measurement by another route: the application builds it, and one that builds it out of data -- sqly builds it from the working directory's name, and a directory name may hold any byte except `/` -- does not choose what goes in it. An escape sequence cost the cursor the sequence's length in columns. A newline cost a row instead, and not one the block counted: `calculateRenderedLines` splits the input on `\n` and never the prefix, so a two-row block was recorded as one, the erase that starts the next render was a row short, and the block was redrawn below the one before it -- three keystrokes left three copies of the prefix's first line on the screen. The prefix and the continuation prefix are now flattened the way the menu already was. This makes an embedded escape sequence visibly not work rather than quietly break the cursor, which is the honest answer for a renderer that measures its own layout: the prefix is text, and the scheme colors it. `Config.Prefix`, `Config.ContinuationPrefix` and `SetPrefix` say so.
- A candidate or a history entry holding a C1 control is flattened along with the rest (PR [#115](https://github.com/nao1215/prompt/pull/115), [1ffd3b2](https://github.com/nao1215/prompt/commit/1ffd3b2), [#114](https://github.com/nao1215/prompt/issues/114)). `leavesRow` decides what `singleLine` replaces, and its comment says it reports whether a terminal would do something other than draw the rune on the row it is on, while what it tested was `r < 0x20 || r == 0x7f` -- the C0 controls and DEL. That is half of Unicode's `Cc` category. The other half, U+0080 to U+009F, is executed by a terminal reading UTF-8: U+0085 is NEL, which takes the cursor to the next row, and U+009B is CSI, which opens a control sequence. Both measure zero cells, so a menu row holding one was drawn taller than it was counted and the extra row survived the erase -- the defect #60 and #61 named, still open for the range they did not cover. The test is now `unicode.IsControl`, which is exactly `Cc`. It stops there: U+2028 and U+2029 are line separators to a text layout engine and ordinary zero-width runes to a terminal, so flattening them would put a space where the terminal spends nothing, which is the same disagreement in the other direction. The C0 range is the half a person can type; the C1 range arrives only in data, from a file a completer read or a history file another program wrote, which is why the hand-written test covered one and not the other.
- Ctrl+Right no longer stops between a letter and the accent on it (PR [#110](https://github.com/nao1215/prompt/pull/110), [e88af68](https://github.com/nao1215/prompt/commit/e88af68), [#111](https://github.com/nao1215/prompt/issues/111)). A combining mark is in Unicode's Mark category rather than Letter, so word navigation treated it as a separator: on `café` typed or pasted in decomposed form -- an `e` followed by U+0301, which is what macOS hands back for a filename -- Ctrl+Right stopped after the `e` and left the accent ahead of the cursor. That is a cursor inside a character: Backspace there took the accent off a letter the user meant to keep, and the renderer, which measures a mark as no cells at all, drew the cursor on the letter's own cell, so the screen and the buffer disagreed about where the cursor was. A mark now counts as part of a word, which cannot join two words that were separate because a mark only ever follows what it belongs to. This is the input [#56](https://github.com/nao1215/prompt/issues/56) was about in the form it did not cover: it fixed `naïve` written with one rune and left the decomposed spelling alone.
- `NewFuzzyCompleter` completes a candidate holding a space, one reached by an input in another case, and one matched as a subsequence (PR [#110](https://github.com/nao1215/prompt/pull/110), [fb78f15](https://github.com/nao1215/prompt/commit/fb78f15), [#108](https://github.com/nao1215/prompt/issues/108)). It matches the input before the cursor, ignoring case, and accepts a subsequence; the read loop then kept only the candidates starting with the word before the cursor, case-sensitively, which does none of those three things. Pressing Tab after typing `git st` left the prompt asking whether `git status` starts with `st`, so every candidate was discarded, no menu opened and the key changed nothing -- the candidate list in the function's own documentation could not be completed past its first word. The suggestions now name the span they stand for, which is the mechanism the prompt already has for a completer that owns its matching, so the filter is skipped and the candidate replaces the input before the cursor. The filter itself is unchanged: it is what makes a plain list of candidates work, and the auto-accept when exactly one candidate matches depends on it.
- Reverse search and `NewFuzzyCompleter` no longer list entries that do not match (PR [#110](https://github.com/nao1215/prompt/pull/110), [fb78f15](https://github.com/nao1215/prompt/commit/fb78f15), [#109](https://github.com/nao1215/prompt/issues/109)). The subsequence pass added ten per character it found and returned whatever it had when the candidate ran out, which is how far the query got rather than whether it arrived, and every caller reads a score above zero as a match: Ctrl+R for `sql` offered an entry holding no `q`, and any entry sharing the query's first character was listed, so the list barely narrowed as the user typed. A match is now the whole query or nothing. The exact, prefix and substring tiers keep the scores they had, so nothing reorders among true matches.
- Reverse search fits the terminal it is drawn on (PR [#110](https://github.com/nao1215/prompt/pull/110), [0513a77](https://github.com/nao1215/prompt/commit/0513a77), [#107](https://github.com/nao1215/prompt/issues/107)). Ctrl+R drew a header and up to five matches without asking the terminal how many rows it had. The block is redrawn on every keystroke and erased by a cursor move back up its own height from the row below it, so it has to leave that row on screen: the room for it is a row less than the terminal's height. A block that took more never got its first row back. Every redraw started a row lower than the last and pushed that many rows of the session off the top -- three rows per keystroke for a twelve-row block on an 80x10 terminal -- and the header, which names the entry Enter would take, was the first thing gone, so the user was steering a search they could not see. Five statements of the length a pasted query reaches are twelve rows on that terminal; nothing bounds an entry, so a terminal of the usual size reaches it too, and any history at all reaches it in a split pane. The block is now measured against the height as well as the width. The header is always drawn, however little room there is, because a search that shows nothing is a search the user cannot steer, and it is cut to the rows available; what the height costs is matches, down to none.
- A completion menu stays inside the terminal whichever candidate is selected (PR [#110](https://github.com/nao1215/prompt/pull/110), [2193e57](https://github.com/nao1215/prompt/commit/2193e57), [#106](https://github.com/nao1215/prompt/issues/106)). The selected candidate was marked with a black right-pointing triangle while every entry was measured with the two spaces drawn in front of an unselected one. Unicode calls that triangle East Asian Ambiguous, so go-runewidth reports it as two cells under a CJK locale and one elsewhere: the selected indicator took three cells where it had been counted as two, so a candidate that filled its row wrapped when the selection reached it, and the menu grew a row past what the window had room for. The terminal scrolled, and the line being completed is the first thing to go -- which is what [#104](https://github.com/nao1215/prompt/issues/104) had just fixed for every other row. No measurement could have been right, because a terminal makes its own choice about an ambiguous glyph as well, and one that draws the triangle in a single cell puts the arithmetic out in the other direction. Both indicators are now ASCII and both are two cells, so the counted row and the drawn row are the same row by construction; the selected row is still told apart by the scheme's `Selected` color.

- A completion menu no longer scrolls the line being completed off the screen (PR [#105](https://github.com/nao1215/prompt/pull/105), [60de54e](https://github.com/nao1215/prompt/commit/60de54e), [#104](https://github.com/nao1215/prompt/issues/104)). The menu's size was a count of entries, ten, and the renderer never read the terminal's height, so the menu's height in rows was whatever those ten happened to occupy: a candidate wider than the terminal was drawn, and counted, as the rows it wrapped onto. Ten candidates of about 215 cells are 30 rows on an ordinary 80x24 terminal, and ten short ones do not fit in a ten-row split pane. The terminal scrolled to make room and the first rows to go were the prompt and the line being completed, so Tab left the user reading candidates with no sight of what they were completing, and scrolled the previous command's output away as well. The menu now lists at most ten candidates and only as many as fit in the rows left under the input block, and none at all when nothing fits. The scroll position is worked out from the same measurement the menu is drawn with, because a window smaller than the read loop assumed would leave the highlight off screen while Enter still accepted the candidate it was on.
- `WatchInterrupt` sees Ctrl+C in a session that did not ask for persistent raw mode, instead of the key killing the application (PR [#103](https://github.com/nao1215/prompt/pull/103), [6c1c7aa](https://github.com/nao1215/prompt/commit/6c1c7aa), [#101](https://github.com/nao1215/prompt/issues/101)). It looked only for the byte 0x03, which a terminal delivers only in raw mode, and outside a persistent session raw mode is given back when `Run` returns -- so the gap the watch covers is a cooked terminal, where the driver turns the key into SIGINT for the foreground process group. The context was never canceled, and the signal's default action ended the process in the middle of the work the watch exists to cancel, with nothing deferred run and the session's history unsaved. The README's own example is this arrangement: a prompt built without that option, doing work between prompts. The watch now registers for the signal as well as reading the byte, so either one cancels the context; registering also takes the signal's default action away for as long as the watch is active. A persistent session is unchanged, because with `ISIG` off no signal is generated and the byte path cancels as before. An interrupt sent any other way, such as `kill -INT`, cancels the work too: nothing tells it apart from the key.
- A `Run` on a closed prompt returns `ErrEOF` at once, instead of entering raw mode on a terminal the session has already given up and leaving it that way (PR [#103](https://github.com/nao1215/prompt/pull/103), [6c1c7aa](https://github.com/nao1215/prompt/commit/6c1c7aa), [#102](https://github.com/nao1215/prompt/issues/102)). It entered raw mode before discovering the terminal was gone, and because raw mode is set on a descriptor `Close` never touches, the attempt succeeded: in a session using `WithPersistentRawMode` the per-call restore is skipped by design and the `Close` that would have restored the terminal had already run, so the application exited leaving the user's shell with no echo, no line editing, a dead Ctrl+C, and bracketed paste still on. `Close` now records that the session is over, `Run` answers before touching anything, and a `Run` ended by a `Close` from another goroutine reports `ErrEOF` too rather than an unexported terminal error a caller could not match -- so a REPL loop written the way the README shows it leaves its loop instead of drawing the prompt again on a terminal that has been given up.
- Moving the cursor with the completion menu open no longer mangles the line (PR [#100](https://github.com/nao1215/prompt/pull/100), [53e147a](https://github.com/nao1215/prompt/commit/53e147a), [#98](https://github.com/nao1215/prompt/issues/98)). A suggestion stands for the word before the cursor at the moment Tab was pressed, and applying it works that word out again from wherever the cursor is now. Moving left made the two disagree: `cre`, Tab, Left, Tab inserted part of the suggestion into the middle of the word already there and gave `createe`, and `cre`, Tab, Home, Tab gave `createcre`. Left, Home, End, and the two word moves now end the completion, so the next Tab asks the completer again for the word the cursor is on. Right still accepts the highlighted suggestion, and Up and Down still walk the menu.
- Ctrl+U, Ctrl+K and Ctrl+R close the completion menu, as every other key that changes the line already did (PR [#100](https://github.com/nao1215/prompt/pull/100), [53e147a](https://github.com/nao1215/prompt/commit/53e147a), [#99](https://github.com/nao1215/prompt/issues/99)). They replaced what was on the line and left the menu drawn over it, so the prompt listed completions under an empty prefix and the next accept put the discarded text back -- which is the opposite of what Ctrl+U is for.

### Changed

- `MaxBackups: 0` keeps no backups, instead of three (PR [#119](https://github.com/nao1215/prompt/pull/119), [07750be](https://github.com/nao1215/prompt/commit/07750be), [#117](https://github.com/nao1215/prompt/issues/117)). `New` normalized `MaxBackups <= 0` to 3, while `rotateHistoryFile` has a branch implementing zero and `newHistoryManager` deliberately let zero through -- so the branch could never run from the public API, and a test in this repository already pinned the behavior it implements. Zero is a setting rather than an omission for this field: what the history file holds is what the user typed, which is where a password given on a command line ends up, and that is why [#74](https://github.com/nao1215/prompt/issues/74) made the file readable by its owner alone. An application that says it does not want copies of that content left beside the file now gets none.

  Migration: a `HistoryConfig` literal that leaves `MaxBackups` out now keeps no backups. Set it to 3 to keep what you had. Passing no `HistoryConfig` at all is unchanged and still takes every default, and `WithFileHistory` still asks for three.

## [0.0.27] - 2026-09-01

### Removed

- `ColorScheme.Background`, `ColorScheme.Cursor`, `SuggestionColors.Match`, and `SuggestionColors.Background` are gone ([#93](https://github.com/nao1215/prompt/issues/93)). Nothing ever read them: the prompt writes a foreground color and nothing else, so setting one changed nothing on screen. The one application using this library set `Cursor` and `Suggestion.Match` on every one of its twelve themes, so those colors were chosen twelve times and never drawn. A field that changes nothing is worse than one that is missing.

  Coloring the part of a suggestion that matched would need the completer to say which part matched, which is what `Suggestion.Replace` is for and is not something the renderer is told today; a background would mean painting cells no text covers, which is a different renderer from this one; and a cursor color would mean OSC 12 and restoring the terminal's own afterwards. None of the three can be turned on from where the field sat, which is why they are removed rather than implemented.

  Migration: delete those fields from any `ColorScheme` literal. Nothing else changes -- the colors they held were never on screen to lose.

## [0.0.26] - 2026-09-01

### Fixed

- A history configured with `Enabled: false` stays empty (PR [#91](https://github.com/nao1215/prompt/pull/91), [28e8de1](https://github.com/nao1215/prompt/commit/28e8de1), [#90](https://github.com/nao1215/prompt/issues/90)). `SetHistory` fell into the branch meant for a prompt with no history manager at all, so the entries landed in the list the arrow keys walk while `GetHistory` reported none: pressing Up brought back an entry the getter said was not there. A disabled manager is now given nothing, the way `AddHistory` already treated it.

## [0.0.25] - 2026-09-01

### Fixed

- The cursor is visible again when the prompt gives the terminal back (PR [#85](https://github.com/nao1215/prompt/pull/85), [d668f57](https://github.com/nao1215/prompt/commit/d668f57), [#84](https://github.com/nao1215/prompt/issues/84)). The completion menu hides the cursor while it is drawn and shows it again on the next render without one, and an interrupt returns before that render: Ctrl+C with the menu open handed the terminal back with no cursor, and an application that exits on Ctrl+C left the shell it returned to without one for the rest of that terminal's life.
- A history entry longer than 64KB no longer makes the history file unreadable (PR [#82](https://github.com/nao1215/prompt/pull/82), [c533f95](https://github.com/nao1215/prompt/commit/c533f95), [#80](https://github.com/nao1215/prompt/issues/80)). The read used a `bufio.Scanner`, which refuses a line over that, while nothing bounds an entry -- a paste is content, and what the user submits is whatever they typed -- so the writer could produce a file the reader rejected. The load failed, took the whole history with it, and `New` returns that error: one long pasted statement left the application unable to start until the file was deleted by hand. Reading with a `bufio.Reader` has no line-length limit, and a last line that ends without a newline is kept.
- `New` closes the terminal when it cannot finish (PR [#82](https://github.com/nao1215/prompt/pull/82), [c533f95](https://github.com/nao1215/prompt/commit/c533f95), [#81](https://github.com/nao1215/prompt/issues/81)). It opens the terminal before loading the history, and a load that failed returned the error with nothing left to close it, so the go-tty handle, the descriptor the reader polls, and the pipe that wakes it leaked -- three per attempt for a caller that retries.

## [0.0.24] - 2026-09-01

### Fixed

- The history file is created readable by its owner alone (PR [#76](https://github.com/nao1215/prompt/pull/76), [88ba9b4](https://github.com/nao1215/prompt/commit/88ba9b4), [#74](https://github.com/nao1215/prompt/issues/74)). It was created with `os.Create`, which asks for 0666 and lets the umask decide, so on a common default it was readable by everyone -- while holding what the user typed, which is where a password given on a command line ends up. A file that already exists keeps the mode it was given.
- `MaxFileSize` bounds what is written, and rotation happens once rather than on every save (PR [#76](https://github.com/nao1215/prompt/pull/76), [88ba9b4](https://github.com/nao1215/prompt/commit/88ba9b4), [#75](https://github.com/nao1215/prompt/issues/75)). Rotation wrote a file the size of the one it had just moved aside, so the new file was over the limit the moment it appeared and the next save rotated again: within `MaxBackups` saves every backup held a near-identical copy of the newest history and the oldest entries had been deleted. Above 200 entries it halved the history instead, dropping half of what the running session could recall. The newest entries whose encoded lines fit are now written and the rest stay in the backup, the history held in memory is left alone, and rotation happens the first time the history outgrows the file.
- Fuzzy matching finds characters outside ASCII (PR [#73](https://github.com/nao1215/prompt/pull/73), [4ff7963](https://github.com/nao1215/prompt/commit/4ff7963), [#72](https://github.com/nao1215/prompt/issues/72)). `calculateFuzzyScore` ranged over the input, which yields characters, and indexed the candidate, which yields bytes, then compared the two: one byte of a UTF-8 sequence can never equal the character it belongs to, so every candidate written in another alphabet scored zero on the character-by-character pass. Ctrl+R could not find a command written in Japanese by its characters and `NewFuzzyCompleter` could not offer one, while prefix and substring matches, which are tested first, kept working. An ASCII query keeps the score it had, because for ASCII the two walks visit the same positions.
- Ctrl+D on an empty line reports `ErrEOF`, the error the documentation names (PR [#71](https://github.com/nao1215/prompt/pull/71), [0b69e1f](https://github.com/nao1215/prompt/commit/0b69e1f), [#70](https://github.com/nao1215/prompt/issues/70)). It returned `io.EOF` while every other end of input returned `ErrEOF`, so a REPL written the way the README shows it never ended: the loop breaks on `errors.Is(err, prompt.ErrEOF)`, which was false, so it took the error branch and drew the prompt again on every Ctrl+D. `ErrEOF` now wraps `io.EOF`, so a caller matching either one is right, and its message and identity are unchanged.
- Pressing Down after Up brings back the line that was being typed, instead of emptying the prompt (PR [#69](https://github.com/nao1215/prompt/pull/69), [46dfd9a](https://github.com/nao1215/prompt/commit/46dfd9a), [#68](https://github.com/nao1215/prompt/issues/68)). The index past the newest history entry is where the line being edited belongs, and nothing had saved that line, so looking up an earlier command cost whatever was half typed. It is now saved when Up moves off that index -- leaving the line, rather than moving between entries -- and restored when Down returns there. Typing already puts the prompt back on a fresh line, so an edit made to a history entry stays where it was made.
- `RunWithContext` returns when its context is canceled, rather than on the keystroke after it (PR [#67](https://github.com/nao1215/prompt/pull/67), [33c010c](https://github.com/nao1215/prompt/commit/33c010c), [#66](https://github.com/nao1215/prompt/issues/66)). The context was checked at the top of the read loop and then the prompt blocked in a terminal read, which nothing but a key ends, so a deadline fired one keystroke late and a prompt nobody was typing at never returned at all -- which is the case the documented 30-second timeout example is written for. Where the context can be canceled the read now goes through the shared reader goroutine, whose channel is waited on alongside the context; a rune that goroutine had already taken reaches the next `Run`, as a watcher's type-ahead does. A context that can never be canceled, which is what `Run` passes, still reads the terminal directly and starts no goroutine, because on Windows `Close` does not wait for a reader and a session that never asked for cancellation should not grow one.

## [0.0.23] - 2026-09-01

### Fixed

- A tab that reaches the right margin no longer pushes the text after it onto a row the terminal never used (PR [#59](https://github.com/nao1215/prompt/pull/59), [7766180](https://github.com/nao1215/prompt/commit/7766180), [#54](https://github.com/nao1215/prompt/issues/54)). A terminal moves a tab to the next tab stop and, when the row holds no further stop, to the last column -- where the cursor sits without a wrap owed, so the next character prints beside it. The measurement stopped the tab one column further, at the width, which is how a filled row is spelled, so a wrap was claimed that never happened. Everything the wrap arithmetic answers inherited it: the cursor was drawn a row below the text and up to eight columns left of it, and the next redraw moved up past the top of its own block and erased the line the application had printed above the prompt, taking a line of scrollback with it on every keystroke. On an 80-column terminal the tab has to land on column 73 or later, which one pasted TSV row, or one indented statement, is enough to reach.
- A CSI sequence longer than `maxCSILength` no longer has its tail inserted into the line as typed text (PR [#59](https://github.com/nao1215/prompt/pull/59), [7766180](https://github.com/nao1215/prompt/commit/7766180), [#55](https://github.com/nao1215/prompt/issues/55)). The read was bounded by a rune count, and returning at the bound only stopped reading: whatever the terminal was still sending stayed in the input and reached the read loop as keystrokes, so a long terminal reply appeared in the user's line one parameter at a time. The loop now follows the CSI grammar. It reads to the final byte whatever the length and remembers at most `maxCSILength` of it, so a sequence too long to name is still consumed whole; and a byte outside the grammar aborts the sequence and is pushed back as input, so `ESC [` followed by Enter no longer swallows the Enter.
- Ctrl+W, Ctrl+Left, and Ctrl+Right no longer run past the word they are in when the line is not written in ASCII (PR [#59](https://github.com/nao1215/prompt/pull/59), [7766180](https://github.com/nao1215/prompt/commit/7766180), [#56](https://github.com/nao1215/prompt/issues/56)). A word character was a letter in `a-z` or `A-Z`, a digit, or an underscore, which made every other alphabet a separator: word navigation walked over a word written in Japanese as if it were whitespace and carried on into the ASCII word before it, so `select 名前` lost `select` too, and a letter with a diacritic split its own word in two, so Ctrl+W on `naïve ` left `naï`. A letter is now a letter in any script. The ASCII behavior is unchanged. Completion decides what a word is by a separate rule, which this does not touch.
- The history keeps at most `MaxEntries` entries, and reloading a history file replaces what is held rather than adding to it (PR [#59](https://github.com/nao1215/prompt/pull/59), [7766180](https://github.com/nao1215/prompt/commit/7766180), [#57](https://github.com/nao1215/prompt/issues/57), [#58](https://github.com/nao1215/prompt/issues/58)). The limit was applied a layer above the history, by reading it back, cutting it, and writing the shortened copy down again, so the history itself grew for as long as the process ran; it is now applied where the entries are held. A load answers what is in the file, and appending made asking twice -- after another shell wrote to it, after the user edited it -- return every entry twice.

- A completion menu row and a reverse-search result are drawn as the one terminal row they are counted as (PR [#59](https://github.com/nao1215/prompt/pull/59), [c90b66b](https://github.com/nao1215/prompt/commit/c90b66b), [#60](https://github.com/nao1215/prompt/issues/60), [#61](https://github.com/nao1215/prompt/issues/61)). Both heights are measured by walking the text for cells, and a newline occupies no cells while moving the terminal to the next row, so an entry carrying one was drawn taller than it was counted and the extra row survived the erase. A statement entered across several lines is stored as one history entry -- that is what the history file's escaping is for -- so reverse search over a multiline statement drew four rows where it had counted two, and left two on screen each time the search closed. The other C0 controls were worse than uncounted: the history file preserves whatever was typed, so an entry can hold an escape sequence, and drawing it handed the terminal a command. Both lists now flatten what they draw, replacing every rune that would take the cursor off the row with a space, and measure the flattened text. A tab is kept, because a terminal keeps it on the row and the layout walk measures it against tab stops.

- Backslash continuation no longer panics on a line holding a character outside ASCII (PR [#65](https://github.com/nao1215/prompt/pull/65), [32cc371](https://github.com/nao1215/prompt/commit/32cc371), [#63](https://github.com/nao1215/prompt/issues/63)). The buffer is a `[]rune` and the line's start indexes it, but the trailing backslash was located by adding the byte length of the line's text, so every multi-byte rune on the line moved the position three cells further past the end. Pressing Enter on `select 名前 \` ended in a slice bounds error that took the application down and left the terminal in raw mode; where the buffer's capacity happened to reach the computed index the slice was legal instead, and the prompt deleted a rune that was not the backslash. The check runs on every Enter, so neither `WithMultiline` nor any other option was needed to reach it.
- Reverse search reads the whole escape sequence of a key that is spelled as one (PR [#65](https://github.com/nao1215/prompt/pull/65), [491cfca](https://github.com/nao1215/prompt/commit/491cfca), [#64](https://github.com/nao1215/prompt/issues/64)). It read raw runes and treated `ESC` as the cancel key, so an arrow key ended the search and left the rest of its sequence in the input, where the read loop took it as typing: pressing Up put `[A` in front of the user. A bare Escape still cancels. Up and Down now move through the matches, which Tab already does in one direction, and every other sequence is consumed and ignored.

### Removed

- `HistoryManager`, `NewHistoryManager`, `DefaultHistoryConfig`, `NewHistorySearcher`, `KeyBinding`, and `Reset` are no longer exported (PR [#59](https://github.com/nao1215/prompt/pull/59), [a10a22f](https://github.com/nao1215/prompt/commit/a10a22f)). The exported surface goes from 39 top-level names to 33, and seven exported methods go with it. `HistoryManager` had no caller outside the package, and both history bugs above lived in exactly the path an outside caller would have taken, so the history now has one owner and one contract. `KeyBinding` was a struct nothing read. `Reset` was a package-level function named as though it reset the prompt, used only to close a color run while drawing. Migration: reach history through `WithHistory`, `WithMemoryHistory`, `WithFileHistory`, and the prompt's own `GetHistory`, `SetHistory`, `AddHistory`, and `ClearHistory`; build a `HistoryConfig` literal in place of `DefaultHistoryConfig()`; reach reverse search through Ctrl+R.

## [0.0.22] - 2026-08-31

### Added

- `WithAutoIndent` sets what a new line opens with while a multiline entry is being typed. It is called with the input up to where the line breaks, and what it returns is inserted at the start of the new line. Every way a line can break goes through it -- an input the application reports incomplete, a newline key, a trailing backslash -- so a continuation looks the same however it was asked for. Without the option nothing is inserted, which is what a prompt did before it: every continuation line started at the margin, however deep in a bracket the writer was.
- `WithHighlighter` colors the input as it is drawn. It is given the whole input and returns the runs to draw in a color of their own, as rune offsets into that input; everything no run covers keeps the scheme's color. The prompt has no opinion about what the runs mean, so a highlighter for SQL colors keywords and string literals and one for a shell colors the command and its flags. It decides colors and nothing else: the input is drawn exactly as it is, and the prompt measures its layout from that text rather than from what is written to the terminal, so a highlighter cannot move the cursor away from the character under it or wrap a line early. A run reaching outside the input, an inverted one, and two that overlap are drawn over rather than rejected, because getting a color wrong must not cost the user the line they are typing.

## [0.0.21] - 2026-08-31

### Fixed

- `Close` now ends the goroutine that reads the terminal on Unix, so a prompt opened after one was closed reads its input ([#47](https://github.com/nao1215/prompt/issues/47)). `WatchInterrupt` starts a shared reader whose goroutine blocks in a terminal read, and closing the terminal did not end it: go-tty calls `Fd()` on the file it reads, which takes it out of the runtime's poller and back into blocking mode, and a blocking read is what nothing can interrupt. The goroutine was left in `read(2)` on a descriptor number the kernel had taken back, and running a child process is enough to get that number reused — by the next prompt's own `/dev/tty`. The abandoned reader then held the new prompt's terminal, which drew its prefix and swallowed every keystroke, `Ctrl-D` included, so the session could not be ended. On Unix the prompt now reads the terminal itself, through a non-blocking descriptor and a `poll(2)` that also watches a pipe `Close` writes to, so a read waiting for a key ends the moment the terminal is given up; `Close` then waits for the reader to finish. Handing the descriptor to the runtime's poller instead would have been smaller but is not portable: neither `os.OpenFile` with `O_NONBLOCK` nor `os.NewFile` over an already non-blocking descriptor polls a terminal on the BSDs, where both return `EAGAIN` from every read rather than waiting for a key. Windows still reads through go-tty, where raw mode is routed through the same handle, and `Close` does not wait there.

## [0.0.20] - 2026-08-31

### Added

- `Suggestion.Replace` names the span of the input a suggestion overwrites (PR [#45](https://github.com/nao1215/prompt/pull/45), [c04734e](https://github.com/nao1215/prompt/commit/c04734e)), so a completer can match by its own rule. The prompt otherwise decides what a suggestion stands for by taking the word before the cursor and keeping only the suggestions that word is a case-sensitive prefix of. A completer matching case-insensitively had its whole answer discarded — typing `sel` and pressing Tab did nothing, because `SELECT` is not prefixed by `sel` — and one completing a qualified name such as `t.na` could not say that only the part after the dot was being replaced. A suggestion carrying `Replace` is applied literally, and a set containing one skips the built-in filter; leaving it nil keeps the existing behavior. The span is counted in runes and clamped to the buffer.

### Fixed

- `Document.CursorPosition` is now read as the rune offset it is everywhere in `Document` (PR [#45](https://github.com/nao1215/prompt/pull/45), [c04734e](https://github.com/nao1215/prompt/commit/c04734e)): it indexes the prompt's `[]rune` buffer, but `TextBeforeCursor`, `TextAfterCursor`, and `GetWordBeforeCursor` sliced the text by it as a byte offset, so with any multi-byte rune on the line a completer was handed a prefix shorter than what had been typed, cut mid-character.

### Changed

- Dependencies updated (`golang.org/x/term`, `golang.org/x/sys`, `github.com/mattn/go-tty`, `github.com/mattn/go-colorable`, `github.com/mattn/go-runewidth`, `github.com/stretchr/testify`), holding `x/term` at 0.40.0 and `x/sys` at 0.41.0 so the supported Go floor stays at 1.24.0. The GitHub Actions pins move from v5 to v7, and the unit-test matrix runs the floor and the newest Go release.

## [0.0.19] - 2026-08-09

### Fixed
- A completion suggestion wider than the terminal left rows of the menu behind ([#36](https://github.com/nao1215/prompt/issues/36)): the height remembered for the menu was the number of suggestions shown, and a suggestion that wraps occupies more rows than that. The erase moved up too few rows, so closing or accepting the completion left the wrapped rows sitting above the new prompt. The menu now reports the rows it drew, measured the same way the input line is.
- A tab in pasted input left the cursor several columns left of the text and the redraw cleared too few rows ([#37](https://github.com/nao1215/prompt/issues/37)): the renderer measures with `runewidth`, which reports 0 for a tab because it has no notion of tab stops, while a terminal advances a tab up to eight columns, to the next stop. The cursor was drawn that far left of the text, and a line the tab pushed past the terminal width was undercounted. A tab reaches the buffer through a bracketed paste — pasted SQL, a TSV row — since a typed Tab runs completion instead. The wrap arithmetic now advances a tab to the next stop, clamped at the right margin, which is where a terminal leaves it.
- A history entry came back changed after being saved and reloaded (PR [#40](https://github.com/nao1215/prompt/pull/40), [#38](https://github.com/nao1215/prompt/issues/38), [#39](https://github.com/nao1215/prompt/issues/39)): entries were written raw and read back one physical line at a time, so an entry containing a newline came back as several. Every entry was also trimmed on load, so a command submitted with leading or trailing spaces was recalled without them. Entries are now escaped on write (`\`, `\n`, `\r`) and unescaped on read, which keeps a multi-line command one entry and leaves an entry's own whitespace alone. Only the line terminator (including the `\r` of a CRLF file) and empty lines are dropped. An escape the format does not define is read back as it was written, so a line written before this encoding is unchanged unless it contains `\`.

## [0.0.18] - 2026-08-08

### Fixed
- Input that filled a terminal row exactly misplaced the cursor and erased the line above the prompt (PR [#34](https://github.com/nao1215/prompt/pull/34), [#30](https://github.com/nao1215/prompt/issues/30)): a terminal that has just written its last column holds the cursor there until another character arrives, so the row below it does not exist yet. The renderer counted the cursor onto that row anyway, which put it at column 0 on top of the text, and left the next redraw moving up one row too many — erasing whatever the application had printed above the prompt. In a shell whose prefix is a path, some statement length always lands on that boundary, so the row eaten was the bottom of the result the user was reading.
- A prompt prefix wider than the terminal left a stale copy of its first row behind (PR [#34](https://github.com/nao1215/prompt/pull/34), [#31](https://github.com/nao1215/prompt/issues/31)): the row count short-circuited to one whenever the input was empty, or when the first line held nothing but the prefix, and a wrapping prefix occupies more rows than that. The first keystroke of every line therefore cleared only the prefix's last row and redrew the whole prefix from there, orphaning the rows above it — one torn fragment per line entered.
- A wide character wrapped whole at the right margin shifted the cursor one cell left of the text (PR [#34](https://github.com/nao1215/prompt/pull/34), [#32](https://github.com/nao1215/prompt/issues/32)): a terminal never splits a glyph across the margin, so a double-width rune that does not fit moves to the next row and leaves the last cell blank. Row and column came from dividing total cells by the terminal width, which does not know about that blank cell, so the cursor drifted one cell per straddle and the block's height was undercounted. Both now come from walking the line a cell at a time.
- Ctrl+R drew a new search block per keystroke and left all of them on screen (PR [#34](https://github.com/nao1215/prompt/pull/34), [#33](https://github.com/nao1215/prompt/issues/33)): the search interface cleared one line and printed its header and results below the previous block, so typing a three-letter query stacked three copies, and nothing removed them when the search ended — the accepted line appeared at the foot of a column of dead results. The search now remembers the rows it drew, erases them before the next render, and erases the last of them however it returns.

## [0.0.17] - 2026-08-05

### Fixed
- **The prompt erased the last line of whatever was printed before it (PR [#28](https://github.com/nao1215/prompt/pull/28))**: the renderer remembers the block it drew so it can erase it on the next keystroke, and it still remembered it after the line was submitted. By then that block belongs to the finished line, and the application has printed its own output underneath it, so the next prompt moved up into that output and erased from there. One row up per row the entry had occupied: a single-line entry erased nothing extra, while a statement typed across a continuation line ate the last line of the result printed for it — a table lost its bottom border. The renderer now forgets the block when a line ends, so a fresh prompt erases only the line it is on.

## [0.0.16] - 2026-08-05

### Added
- **`WatchInterrupt` for work that runs between prompts (PR [#26](https://github.com/nao1215/prompt/pull/26), [3c3d896](https://github.com/nao1215/prompt/commit/3c3d896))**: `Run` returns as soon as a line is submitted, so while the application executes that line nothing is reading the terminal. In raw mode Ctrl+C is a byte rather than a signal, so it could not reach the running work at all: it waited in the input buffer and was read as part of the next line once the work was over. `WatchInterrupt` watches for it during that gap and returns a context canceled when the key arrives, which is what lets an embedding shell stop a long query. Everything else typed meanwhile is held and delivered to the next `Run` in the order it was typed, so typing ahead keeps working, and the terminal is read in one place so a watcher and the line editor cannot take half of a keystroke each.

## [0.0.15] - 2026-08-05

### Changed
- **Ctrl+C no longer releases the terminal in persistent raw mode (PR [#24](https://github.com/nao1215/prompt/pull/24))**: the interrupt ends the line, not the session, so a REPL that reports `ErrInterrupted` and calls `Run` again used to pay a raw-to-cooked-to-raw switch on every Ctrl+C — the same mode-switch window `WithPersistentRawMode` exists to close, reopened at the moment the user is typing. Raw mode is now released by `Close` or at EOF. An application that treats `ErrInterrupted` as fatal must call `Close`, as it should anyway. The default (non-persistent) mode is unchanged: every `Run` still restores the terminal before returning.

### Fixed
- **Pasted text was obeyed as keystrokes (PR [#24](https://github.com/nao1215/prompt/pull/24))**: a bracketed paste was inserted literally only for Enter. Every other byte still ran its key binding, so a TAB inside pasted text ran completion instead of reaching the buffer — it silently disappeared, and with a matching candidate the pasted word was rewritten (`SELECT ab<TAB>c` became `SELECT abcdefc`). A 0x03 carried in the pasted text ended the prompt with `ErrInterrupted`. Paste is now content: printable runes and TAB are inserted, other control bytes are dropped, and only the paste-end marker leaves paste mode.
- **A pasted CRLF became two line breaks (PR [#24](https://github.com/nao1215/prompt/pull/24))**: text copied on Windows arrives as CR LF and both bytes submit, so each line break in the paste inserted a blank line. A line break now yields exactly one "\n" however the terminal spells it.
- **Escape swallowed the characters typed after it (PR [#24](https://github.com/nao1215/prompt/pull/24))**: the escape reader consumed up to three more runes whatever they were, so a bare Escape — or Alt+key, or any unmapped ESC-prefixed key — ate the start of the next word. Pressing Escape and typing `SELECT 1` ran `ECT 1`. Only CSI (`[`) and SS3 (`O`) now introduce a sequence; anything else is pushed back for the read loop. A CSI sequence is also read to its real final byte instead of being cut after three runes.
- **Escape could not close the completion popup (PR [#24](https://github.com/nao1215/prompt/pull/24))**: with suggestions on screen Enter accepts one instead of submitting, and nothing dismissed them, so the popup could leave a line unrunnable. A bare Escape now closes it.

## [0.0.14] - 2026-08-05

### Fixed
- **The prompt climbed the screen when the cursor was not on the last line (PR [#23](https://github.com/nao1215/prompt/pull/23))**: a redraw erased the block it had drawn by moving up its height, which is where the cursor is only while it sits on the block's last row. A left arrow crossing a line break puts it on an earlier row, so every keystroke after that erased one row too high: the prompt moved up the screen and took a line of scrollback with it each time. The renderer now remembers the row it left the cursor on and erases from there. Cursor positioning is wrap-aware for the same reason — a line long enough to wrap put the cursor's column on an earlier row, and moving back by columns alone can never leave the row it is on, so the cursor stopped at the left margin of the wrong row.
- **A keystroke typed during a redraw could be swallowed, and every redraw cost 100ms (PR [#23](https://github.com/nao1215/prompt/pull/23))**: the terminal was measured with go-tty's `Size`, which falls back to asking the terminal for its size in pixels — it writes `\x1b[14t` and reads the reply back from the input handle — whenever the kernel reports no pixel dimensions, which is the normal case under tmux and most terminals. A terminal that does not answer costs the 100ms read timeout, and anything typed while that read was waiting was consumed with the reply and never reached the prompt. The size now comes from an ioctl on the terminal's own descriptor: nothing is written to the terminal and nothing is read from it. A render also measures once rather than per question, so the clear, the draw, and the cursor cannot disagree about the width halfway through.

## [0.0.13] - 2026-07-29

### Fixed
- **A wide or zero-width character misplaced the cursor and miscounted wrapped rows ([#19](https://github.com/nao1215/prompt/issues/19))**: Prefix and line widths were counted in runes. A rune is not a terminal cell: `"データ> "` is 5 runes and 8 columns, an emoji is 1 rune and 2 columns, and a combining mark is a rune that occupies none. A CJK or emoji prompt prefix therefore left the cursor several columns from the character it was meant to sit on, and a line that wrapped at the terminal edge was counted as fitting, so the redraw cleared too few rows and left stale text behind. Cursor positioning and the wrapped-row count now measure display cells, including the text before the cursor on its own line, which the multi-line branch had ignored entirely.

## [0.0.12] - 2026-07-29

### Added
- **Continuation prefix (`WithContinuationPrefix`, `SetContinuationPrefix`) (PR [#18](https://github.com/nao1215/prompt/pull/18), [e89e17b](https://github.com/nao1215/prompt/commit/e89e17b))**: A multiline prompt can now draw a marker in front of every line after the first. Without one, a buffer that `WithIsComplete` declined left the cursor on a bare line with nothing in front of it, which is indistinguishable from a hung program — the user could not tell that the prompt was waiting for the rest of a statement. This is the state sqlite3 shows as "   ...> ", psql as "db-# ", and mysql as "    -> ". The prefix is drawn in the prompt's own color, counted when positioning the cursor and when measuring how many terminal rows the input occupies, and never enters the returned input. The default is empty, which preserves the previous appearance.

## [0.0.11] - 2026-07-07

### Fixed
- **Interactive sessions broken on macOS by the v0.0.10 raw-mode change ([#13](https://github.com/nao1215/prompt/issues/13))**: v0.0.10 routed raw mode through go-tty's `Raw` on every platform, which sets raw mode on a `/dev/tty` descriptor go-tty opens itself. On macOS that regressed interactive sessions: the terminal ended up in a state where the first read returned immediately and the prompt exited without accepting input. Raw mode is now split by platform — Unix keeps the proven `golang.org/x/term.MakeRaw` on `os.Stdin` (the pty slave, the same terminal go-tty reads through), and only Windows routes raw mode through go-tty, where its read handle (CONIN$) genuinely differs from `os.Stdin`. This keeps the Windows ConPTY fix while restoring the working Unix path.

## [0.0.10] - 2026-07-07

### Fixed
- **Raw mode applied to the wrong handle on Windows ([#13](https://github.com/nao1215/prompt/issues/13))**: The terminal entered raw mode with `golang.org/x/term.MakeRaw` on `os.Stdin`, but read input through go-tty's own handle (its `/dev/tty` on Unix, `CONIN$` on Windows). On a Windows ConPTY those are different handles, so raw mode never governed the handle reads actually came from, and input delivered right after a prompt was re-rendered could be mishandled instead of buffered — a command could be typed but never executed. Raw mode now goes through go-tty's `Raw`, so it and the read path share one handle. `SetRaw`/`Restore` are also idempotent, so a persistent session enters raw mode once and cleanup paths stay balanced.

## [0.0.9] - 2026-07-07

### Added
- **Persistent raw mode (`WithPersistentRawMode`) (PR [#11](https://github.com/nao1215/prompt/pull/11), [3f8681a](https://github.com/nao1215/prompt/commit/3f8681a))**: An embedding REPL can keep the terminal in raw mode across consecutive `Run` calls instead of re-acquiring it on every call. Raw mode is entered once on the first `Run` and restored once — by `Close`, on interrupt (Ctrl+C), or on EOF. Off by default, so the classic single-shot usage keeps cooked-mode output after each `Run`.

### Fixed
- **Interactive input lost between lines ([#10](https://github.com/nao1215/prompt/issues/10), PR [#11](https://github.com/nao1215/prompt/pull/11), [3f8681a](https://github.com/nao1215/prompt/commit/3f8681a))**: A REPL that calls `Run` once per line toggled the terminal between raw and cooked around every command. Input a fast or automated driver (a pipe or pseudo-terminal) sent right after a re-rendered prompt could be dropped in the mode-switch window, making scripted sessions hang intermittently. `WithPersistentRawMode` removes that window; `enterRawMode`/`exitRawMode` are now idempotent so raw mode is acquired and released exactly once per session.

## [0.0.8] - 2026-06-28

### Added
- **Clear-screen action (`ActionClearScreen`)**: A new key action clears the terminal screen and scrollback and redraws the prompt at the top with the current input preserved. The default key map binds it to Ctrl+L, matching the typical shell shortcut.

## [0.0.7] - 2026-06-28

### Added
- **Escaped word boundaries for completion (`WithWordEscape`)**: An embedding app can opt into treating backslash-escaped whitespace as part of the word before the cursor, so a shell-style path like `my\ data.csv` completes and is accepted as one word instead of breaking at the escaped space. The new `Document.GetWordBeforeCursorEscaped` exposes the same boundary rule. Off by default, so existing word boundaries are unchanged.

## [0.0.6] - 2026-06-28

### Added
- **Multiline submit predicate (`WithIsComplete`)**: In multiline mode, an embedding app can supply a predicate that decides whether Enter submits the buffer or inserts a newline to keep editing. When it returns false, the input is treated as incomplete, so apps can buffer multi-line input (for example SQL until a trailing `;`). Backslash continuation and bracketed paste are unaffected; with no predicate or with multiline off, Enter always submits.

### Fixed
- **Bracketed paste multiline handling ([04b4805](https://github.com/nao1215/prompt/commit/04b4805))**: Preserve pasted newlines and trailing backslashes in multiline prompts without changing manual backslash continuation behavior

## [0.0.4] - 2025-01-22

### Fixed
- **Multi-line cursor positioning ([307ee32](https://github.com/nao1215/prompt/commit/307ee32))**: Completely fixed cursor and input character positioning issues in multi-line mode
  - Fixed cursor positioning calculation for continuation lines to start from line beginning (column 0)
  - Eliminated progressive character drift that caused input characters to move rightward over time
  - Simplified position calculations by removing complex prefix-based indentation logic
  - Added explicit carriage return (`\r`) and line clear (`\x1b[K`) for continuation lines to ensure proper line start positioning
  - Resolved visual misalignment between cursor position and actual character input location

### Enhanced
- **Multi-line input reliability**: Continuation lines now consistently start from line beginning without complex position calculations
- **User experience**: Eliminated confusing cursor/input position discrepancies that made multi-line editing difficult
- **Code maintainability**: Simplified renderer logic by removing error-prone position calculations for continuation lines

### Technical Improvements
- **Renderer simplification**: Updated `positionCursor` function to use simple line-start positioning for continuation lines
- **Consistent behavior**: Both cursor positioning and character rendering now follow the same simple rules
- **Cross-platform reliability**: Removed Unicode and terminal-specific positioning edge cases
- **Performance**: Eliminated complex calculations that could cause cumulative positioning errors

## [0.0.3] - 2025-01-21

### Fixed
- **Multi-line history navigation ([b160784](https://github.com/nao1215/prompt/commit/b160784))**: Fixed display position issues when navigating through multi-line command history
  - Improved `clearPreviousLines` function to properly clear multi-line content
  - Enhanced line count tracking for accurate terminal positioning
  - Fixed cursor position management for multi-line input navigation

- **Terminal line wrapping calculation ([b160784](https://github.com/nao1215/prompt/commit/b160784))**: Improved handling of long input lines that wrap across multiple terminal lines
  - Added `calculateRenderedLines` function to accurately count rendered lines
  - Accounts for terminal width when calculating line wrapping
  - Fixed prompt duplication issues when text wraps to next line
  - Properly handles prefix length in line wrapping calculations

### Technical Improvements
- **Renderer enhancements**: Added terminal interface to renderer for dynamic size detection
- **Terminal width awareness**: Renderer now considers terminal width for accurate line wrapping
- **Line counting accuracy**: More precise calculation of actual rendered lines vs logical lines
- **State management**: Improved tracking of rendered line count for better screen clearing

## [0.0.2] - 2025-01-20

### Fixed
- **Completion suggestion scrolling ([994b558](https://github.com/nao1215/prompt/commit/994b558))**: Fixed infinite scrolling bug when navigating through completion suggestions beyond the visible range
  - Implemented proper scroll boundaries to prevent selection from continuing into empty fields
  - Added offset-based rendering system for smooth scrolling through large suggestion lists
  - Maximum 10 suggestions displayed at once with proper up/down navigation
- **Terminal boundary display issues**: Fixed completion suggestions jumping to screen top when displayed at terminal bottom
  - Improved ANSI escape sequence handling for terminal edge cases
  - Enhanced cursor positioning to avoid terminal boundary artifacts
- **Cursor flickering during completion ([994b558](https://github.com/nao1215/prompt/commit/994b558))**: Eliminated excessive cursor movement during suggestion navigation
  - Implemented cursor hiding during suggestion display with `\x1b[?25l`/`\x1b[?25h`
  - Optimized rendering to minimize cursor position updates
  - Added state management to track suggestion display status
- **Suggestion list persistence**: Fixed completion suggestions not clearing after TAB selection
  - Implemented comprehensive screen clearing with `\x1b[0J` escape sequence
  - Added proper state transition handling between suggestion display and normal input
  - Enhanced cleanup of suggestion rendering areas

### Enhanced
- **Scroll test example**: Updated autocomplete example with 23+ commands and 15+ items to demonstrate scrolling functionality
  - Added comprehensive test scenarios for suggestion scrolling
  - Included detailed README with testing instructions
  - Improved user experience validation tools

### Technical Improvements
- **Renderer architecture**: Enhanced separation between cursor management and suggestion rendering
- **State management**: Improved tracking of suggestion display state with `suggestionsActive` flag
- **Screen clearing**: More robust terminal content clearing with multiple fallback strategies
- **Cross-platform compatibility**: Better handling of terminal differences across operating systems

## [0.0.1] - 2025-09-18

### Added
- **Initial implementation of modern prompt library ([45519e9](https://github.com/nao1215/prompt/commit/45519e9))**: Complete rewrite of go-prompt with improved architecture and cross-platform support
- **Functional options API pattern**: Clean, extensible configuration using `WithCompleter`, `WithMemoryHistory`, etc.
- **Cross-platform terminal support**: Enhanced Windows compatibility via mattn/go-colorable, native Unix support
- **Resource management**: Proper cleanup with Close() method and defer patterns to prevent file descriptor leaks
- **Error recovery mechanisms**: Fixed critical divide-by-zero panics and improved error handling
- **Comprehensive testing framework**: Test-driven development with >80% coverage target
- **Multi-language documentation**: Support for Chinese (zh-cn) documentation
- **Sponsor integration**: GitHub Sponsors support for project sustainability

### Fixed
- **Divide by zero panics** in terminal rendering logic that plagued original go-prompt
- **File descriptor leaks** in /dev/tty handling through proper resource management
- **Windows terminal compatibility issues** with ANSI escape sequences
- **Terminal color reset issues** on application exit
- **Memory leaks and race conditions** through improved concurrency design

### Changed
- **Simplified API design**: Reduced from 50+ public APIs to 5 core types for better usability
- **Modernized architecture**: Clear separation of concerns between input, output, rendering, and completion
- **Interface-based design**: Enhanced testability and extensibility through proper abstractions
- **Performance optimizations**: Efficient diff-based terminal updates and minimal memory allocations

### Technical Details
- **Thread Safety**: Library is explicitly NOT thread-safe by design for performance
- **Platform Support**: Linux, macOS, Windows with native terminal capabilities
- **Unicode Support**: Full UTF-8 character handling including wide characters
- **Development Tools**: Makefile with test, lint, clean, and tools targets

---

## Project Context

This project is a modern replacement for the unmaintained go-prompt library (github.com/c-bata/go-prompt), addressing 286 open issues and critical bugs that have existed since March 2021.

### Migration from go-prompt
- **Drop-in replacement**: Designed for easy migration from original go-prompt
- **API compatibility**: Maintains familiar patterns while improving reliability
- **Performance improvements**: Better memory usage and rendering efficiency
- **Enhanced cross-platform support**: Robust Windows, macOS, and Linux compatibility

### Sponsors
Support this project: https://github.com/sponsors/nao1215
