#!/usr/bin/env bash
###############################################################################
# MA READER TERMUX  (Ebook Reader engine)  -  installer for Termux   edition: v3.52
#
# repo: MA_READER_TERMUX_MACOS
#
# v3 is the first version with two engines in it, and the first where the
# pause between words is an actual pause. It needs nothing new installed:
# the whole Speechify side is stdlib, so the dependency list is unchanged.
#
#
# THREE CONTROLS, NOT TWO
#
# The bar under the text used to carry speed and one pause. It carries three
# things now, arranged the way a hand wants them rather than the way they were
# added: the two pauses sit together on the left, because they are the same
# idea at two scales, silence between words and silence between sentences.
# Play stays in the middle. Speed is alone on the right.
#
# The right hand stepper used to say WORDS and did not really work. It says
# SPEED now. The pause between sentences, hidden in Settings since v26, is on
# the bar where it belongs, and it says SENTENCES.
#
#
# THE PAUSE BETWEEN WORDS IS A PAUSE NOW
#
# The old one changed playbackRate to race through the quiet the voice leaves
# between words. Every rate change was audible: clicks on the joins, chirping
# consonants, and on several Android webviews the audio muted outright below
# about a quarter speed. It was the wrong mechanism for the job.
#
# Rate is no longer touched anywhere on that path. The server already measures,
# once per clip, exactly where each between-word silence falls, using the same
# two-band envelope the word highlight is built on, and pulls each run inward
# by 18 ms at both ends so its edges are certainly quiet and never sit on the
# tail of an s or an f. The player now does the one honest thing available to
# it: inside one of those measured silences it PAUSES the mp3, waits the time
# you asked for, and plays it again. A pause inside silence cannot be heard.
# Nothing is re-recorded, nothing is resampled, no word is clipped, and no
# consonant is cut in half.
#
# It runs from 0.00 up to 2.00 seconds and no lower, because lengthening a
# silence is free while shortening one would mean cutting audio, and there is
# no way to have less silence than the voice actually recorded.
#
#
# TWO ENGINES
#
# Settings opens on two buttons, Edge and Speechify, and the cards below them
# follow whichever is chosen, so neither engine ever has to look at the other
# one's knobs. Speed, the two pauses, the text and the colours belong to both.
#
#   Edge      free, keyless, thirteen languages, two voices each. Its reported
#             word times are guesses, so every Edge clip is decoded after it
#             is made and every word re-pinned to the real waveform.
#
#   Speechify keyed, English only. It returns speech marks whose character
#             offsets land exactly on the text it was given and whose times
#             are measured from the audio it just made, so on this engine the
#             highlight needs no guessing at all.
#
# Speechify has no Croatian and no other Slavic voice, so the engine offers the
# two English accents and nothing else. Choosing one fills the four seats at
# the top of the reader with that accent's voices, two female and two male, in
# pairs. Four is the whole picker; there is no room for a fifth.
#
# The voice list is fetched by walking the cursor to the end rather than
# reading the first page. This matters: /v1/voices is paginated and defaults to
# fifty, and fifty alphabetically is all A names, which is one single British
# voice out of the thirty three that are really there.
#
#
# THE KEY RING, AND WHY IT IS LAZY
#
# One file, one key per line, with a name above each saying whose it is.
# Anything that is not sk_ followed by a long tail is read as a label, so a
# heading or a note in the file is never mistaken for a credential.
#
# Nothing is tested in advance. The obvious ring tests every key at startup and
# picks a winner, which with twenty keys spends twenty round trips to learn
# what it could have learned by simply trying. This one takes the first key not
# already known to be dead and just uses it. Only when a real request comes
# back 401 or 403 is that key condemned - written to a dead list on disk,
# permanently - and only then does the ring roll forward and repeat the very
# sentence that failed. A dead key costs one wasted request in its whole life,
# and a healthy ring costs none at all.
#
# The dead list survives restarts, so a revoked key is never paid for twice.
# Settings shows it, named and dated, with two ways out: Retry, which clears
# the mark in case an account was only suspended, and Remove, which strikes the
# key out of the file for good.
#
# 429 is not condemnation. A throttled key is valid, so it is stood down for a
# few minutes and tried again rather than thrown away, and a key is never
# blamed for the network being down.
#
# Keys are never printed, never logged, and never sent back to the browser.
# Nothing but the first six and last four characters is ever shown, and the
# dead list stores a SHA-256 fingerprint rather than the key, so that file can
# be read by anyone and gives up nothing.
#
#
# WHAT CAME BEFORE
#
# v26 split the gap in two, because it was never one thing.
#
# The knob on the player called GAP moved the silence between one sentence and
# the next. That is a real setting and it stays, but it is not the silence you
# notice while you are actually listening. The one you notice is the quiet
# INSIDE a sentence, between one word and the next, and there was no way to
# touch it. So there are two now. The gap between sentences moved into
# Settings, under Playback, where a set-once setting belongs. The right hand
# stepper on the player, beside play, is now the gap between WORDS.
#
# It does not re-record anything. The voice has already spoken the sentence
# with its pauses baked into one clip, and building a new clip per setting
# would cost a synthesis and would break the immutable cache the flow depends
# on. Instead the server measures, once per clip, exactly where the quiet
# between words falls, using the same two-band envelope the word highlight is
# built on, so a fricative tail is never mistaken for silence. The player then
# crosses that quiet differently: below zero it runs fast through it, above
# zero it stops inside it and waits. Speech is never touched at any setting, so
# no word is clipped and no consonant is cut in half. Clips cached before v26
# get their map measured once, on first touch, with no re-synthesis.
#
# v25 is a handful of small things that were wrong in the hand rather than on
# paper, plus a settings sheet you can navigate by colour.
#
# Tap the number. Speed and the gap sit between a minus and a plus on the player,
# and holding a button travels a long way quickly, which left no cheap way
# back. The number between them is a button now: tapping it returns that
# control to its resting value, 1.00 for speed and 0.00 for the gap.
#
# The swipe was backwards. Dragging left moved forwards, which reads as the
# text sliding the wrong way under the finger. Dragging RIGHT now brings the
# next sentence in from the right, the way a hand turns a page, and dragging
# left goes back. Anyone who had learnt the old direction can put it back with
# Reverse swipe in Settings, remembered like everything else.
#
# Settings are five cards instead of eight bare headings, each tinted and
# edged in its own colour so the block you want is findable by colour before
# you have read a word of it: Playback green, Text orange, Colour purple,
# Voices blue, Advanced teal. Text now holds letter size, line spacing and
# typeface together; Colour holds the page theme and the whole word highlight
# section. The order inside is still how often a thing is touched, not how
# important it sounds.
#
# v24 closed the seam between sentences, and moved speed and gap onto the
# player itself.
#
# The reading used to catch between one sentence and the next, which is fatal
# to a train of thought. Three separate causes were stacked on top of each
# other. The prefetch fetched each clip ahead of time and then threw the bytes
# away, trusting the browser cache to still hold them, while the audio route
# sent no Cache-Control at all, so the browser cached heuristically and often
# revalidated: a round trip of unpredictable length between every pair of
# sentences. The player then reused the same audio element, so setting src
# forced a fresh load and decode before the first sample. And the advance
# waited on the browser's 'ended' event, which arrives late by an amount that
# differs on every clip. That last one is what the ear reads as the break.
#
# All three are gone. Fetched clips are kept as blob URLs, so src touches no
# network and no disk. Three sentences are held ready at all times rather than
# two. There are three audio elements instead of two, one speaking and one
# holding the next sentence already decoded, so the handover is a swap and a
# play() on the same tick. And the handover is made by us, a hair before the
# clip ends, rather than waited for. Measured on a two second clip under a
# virtual clock: sentence starts now fall 1960 ms apart at gap zero, exactly
# the clip length minus the 40 ms lead, on every step including the first.
#
# The gap now runs into the minus, down to a whole second. A negative gap is a
# real overlap: the next sentence begins that much before the current one has
# finished and the two clips speak together, which closes the seam completely.
# Verified as two elements sounding at once. If a clip is genuinely slow to
# arrive the early handover simply does not fire and the old 'ended' path
# carries the run, so nothing stalls and nothing is skipped.
#
# The four outer transport buttons are replaced by two controls, one either
# side of play: speed on the left, gap on the right, each a minus, the number
# and a plus. Both step in twentieths so a press is a nudge, and both repeat
# while held. A double tap in the middle of the page now opens immersive
# reading and starts speaking; a double tap in the same place closes it and
# pauses, so you stop where you were reading. Settings are reordered with the
# most used first. The server picks the first free port at or above 8081 and
# writes it to a portfile, and o opens the page from the terminal.
#
# v23 rebuilt the timing measurement and adds a quick-turnaround workflow.
#
# One real bug first. edge-tts 7.x changed the default boundary type from
# WordBoundary to SentenceBoundary, so on any current install the app was
# receiving no word events at all and every clip was falling back to spreading
# words evenly across the audio. synth_unit now asks for WordBoundary
# explicitly, with a fallback for older edge-tts.
#
# Then the timing itself. Measured against hand-checked word onsets on a
# 15-clip, 6-language corpus, v22 put the highlight 50 ms late on average and
# up to 190 ms late on words starting with s, sh or f. The cause: a word was
# being pinned to its loudest moment, which is the vowel, not to where it
# actually starts. Three changes fix it. The envelope is now measured in two
# bands, broadband plus a pre-emphasised band that makes fricatives visible, at
# 16 kHz on a 5 ms hop instead of 8 kHz on 10 ms. Every detected onset is then
# walked back down its own energy slope to the foot of the rise. And the anchor
# solver's skip price went from 0.18 to 0.35, so a measured onset is no longer
# thrown away in favour of a badly placed engine guess. Result on the same
# corpus: RMS error 80 ms -> 18 ms, a 77% reduction, and the systematic
# lateness is gone (+50 ms -> -7 ms). Old cached clips upgrade themselves once,
# on first touch, with no re-synthesis, under the new engine tag "pcm2".
#
# Workflow: paste now reads. The Paste button, and the new P shortcut, replace
# whatever was in the box and start playing immediately, so a new text is one
# keystroke. Clicking or tapping a sentence jumps there and reads from it;
# clicking the sentence already playing pauses it. A mouse drag across the text
# moves a sentence, the same gesture as a touch swipe, so previous/next is
# reachable without a touchscreen. The timing nudge slider now steps in 5 ms
# instead of 20 ms and reads out in milliseconds.
#
# v22 shows the gap between sentences as a bare number, nothing else: no unit,
# no word at zero, just the figure.
#
# v21 is mostly about the silence between sentences. The old prefetch built a
# throwaway Audio element that the browser was free to collect before it ever
# finished loading, and it only ever looked one sentence ahead, so the player
# often sat waiting while the next sentence was still being synthesised. Now
# each sentence is fetched properly and kept, the reader runs two sentences
# ahead of itself, and it starts warming the opening sentences the moment a text
# is loaded, so playback should flow without stalling.
#
# The transport changes with it. The left button is now Home: it jumps back to
# the first sentence instead of stepping back one. Tapping the text pauses and
# resumes rather than jumping to that sentence, and moving between sentences is
# a swipe: left for the next one, right for the previous. The gap between
# sentences is now a plain 0 to 3 seconds in Settings, in tenths, so you can
# find the spacing that suits you.
#
# v20 adds a fourth RGB colour: the default reading font colour, the plain text
# of the reader when nothing is highlighted. Like the other three it is typed as
# R, G and B from 0 to 255. Left alone it follows the theme, so it stays right
# in night, sepia and day; type your own values to override it everywhere, and
# an Auto button hands it back to the theme whenever you want.
#
# v19 simplifies the highlight settings to three plain RGB colours you type by
# hand. Under Word highlight there are now three rows, each with an R, G and B
# box you fill from 0 to 255: the sentence highlight background, the word
# highlight background, and the font colour of the highlighted word. The
# sentence's own text stays readable on its own (light or dark is chosen for
# you from the colour you enter), and a live sample shows a highlighted word
# inside a highlighted sentence so you see all three at once. Remembered across
# themes; the old colour, intensity and font chips are gone.
#
# v18 adds a font colour to the word highlight, sitting right beside the colour
# and intensity rows. You can now set the highlighted word's own letters to
# white, middle grey or black, independently of the background behind them. The
# live sample updates as you choose, so you can dial in a pairing you like.
#
# v17 lets you dress the highlighted word to taste. In Settings, under Word
# highlight, there are now two little rows: a base colour (red, yellow or grey)
# and an intensity (muted, middle or screaming). The colour is the background
# that sits behind the word as it is spoken; muted is a soft tint, middle is a
# firmer wash, and screaming is a full solid block with readable text on top. A
# small live sample shows the pairing before you leave the sheet. Whatever you
# pick is remembered, and it holds across all three themes.
#
# v16 restyles the player controls in the flat, monochrome spirit of the Tidal
# transport bar. The controls are now solid filled icons on no background: the
# play and pause is the brightest, a clean white triangle and two rounded bars;
# the previous and next are the classic filled triangle with a bar; and the
# outer full screen and last controls sit dimmer, the way Tidal keeps shuffle
# and repeat quieter than the middle. No circles, no coloured fill, just a calm
# grey to white hierarchy that reads at a glance.
#
# v15 cleans up the top and the transport, and lets the picker be empty. A bare
# X sits next to Help; tapping it closes whatever is playing, wipes the current
# text and drops you back to a fresh paste box. The gear and the X are now plain
# icons with no circle around them. The two sentence skip controls beside the
# play button lost their coloured fill and are now simple hollow arrows on no
# background. And in Settings you may now untick every language: with zero
# languages the voice strip at the top disappears entirely, and the reader just
# uses the last voice you picked, remembered quietly in the background.
#
# v14 tidies the language list down to real languages only. The borrowed
# "Dalmatian", "Istrian" and "Sanskrit" language buttons are gone; instead the
# languages that can stand in for them now carry a plain "Can be used for:" line
# in the Settings language list. Croatian shows "Can be used for: Dalmatian,
# Čakavština", and Hindi (now a real language of its own, Swara and Madhur)
# shows "Can be used for: Sanskrit". So the picker only ever offers genuine
# neural voices, and the dialect uses are written underneath the voice that
# reads them. Thirteen languages, twenty six voices.
#
# v13 opens the reader to many more languages. Fifteen language groups are now
# built in, each with two top tier neural voices, one female and one male, at
# the same quality as Sonia and Ryan for English or Gabrijela and Srecko for
# Croatian: Croatian, Dalmatian (cakavian), Istrian (cakavian), Bosnian,
# Serbian, Macedonian, Albanian, Slovenian, German, French, Italian, Tamil,
# Sanskrit and Spanish, alongside the original English. Because that is a long
# list, Settings now carries a full Languages panel with a checkbox per
# language; whatever you tick shows up as a voice button at the top of the
# reader, so the picker stays short and personal. Three of these have no native
# neural voice anywhere (Microsoft ships none for cakavian Croatian or for
# Sanskrit), so they use the closest engine: Dalmatian and Istrian read through
# the standard Croatian voice, and Sanskrit reads through the Hindi voice, which
# speaks Devanagari. Those three are marked as such in the Languages panel.
#
# v12 adds live keyboard control to the running server. Press q to quit at once
# with no Enter, or b to detach and keep serving in the background so you get
# your terminal back. The background copy holds its own wake lock and logs to
# ~/.maread-web/server.log.
#
# v11 replaces the word-highlight timing with a WAVEFORM ENGINE. The old way
# trusted the voice engine's reported word times, but those live on a different
# clock than the finished mp3 (encoder padding, pause stretching), so the red
# word drifted off the speech. Caption tools like DaVinci Resolve stay glued to
# the voice because they analyse the actual audio; v11 does the same: after
# every sentence is synthesized, the app decodes that clip with ffmpeg,
# measures where speech really starts, ends and rises after each pause, and
# pins every word to the real waveform. The players also run a smoothed clip
# clock, so the highlight lands on each word exactly as it is spoken, online
# and offline alike. Clips cached before v11 are repaired automatically the
# first time they are used, with no re-synthesis.
#
# v10 added Select / Delete-all management to the Archive and Offline lists.
# v9 made the offline reader speak one sentence-clip at a time. Exporting a
# text writes, into Downloads/MA Reader Audio:
#     name.txt         the plain text
#     name.json        the manifest (sentence list + per clip word timing)
#     name/ sNNNN.mp3  one small mp3 per sentence, played in order
#
#
# Install:  bash 3sh_i_ma_reader_v3_macos.sh        Run:  maread
#           then open  http://localhost:8081  in any browser on the phone.
###############################################################################
set -e

APPDIR="$HOME/.maread-web"
LIBDIR="$HOME/.maread"
BIN="$HOME/.local/bin"
CMD="$BIN/maread"

# ------------------------------------------------------------------ palette --
# MA Reader is Fire | the Word, so the installer wears fire: light lands on the
# top of the letterform and cools into ember at its foot, the way it falls on a
# page. Removal wears the same shape in ash and violet, cold instead of warm, so
# the two operations are told apart by temperature before a word is read.
# NO 24-BIT COLOUR. This terminal does not do it, and a 38;2;r;g;b escape comes
# out as literal rubbish across the screen. Three tiers, decided by asking
# rather than assuming: 256 colours where tput says there are 256, the basic
# eight where there are fewer, and nothing at all when this is not a terminal.
NCOL=0
if [ -t 1 ]; then
  NCOL="$(tput colors 2>/dev/null || echo 8)"
  case "$NCOL" in ''|*[!0-9]*) NCOL=8 ;; esac
  B=$'\033[1m'; OFF=$'\033[0m'
else
  B=''; OFF=''
fi
if [ "$NCOL" -ge 256 ] 2>/dev/null; then
  c() { printf '\033[38;5;%sm' "$1"; }
  GLOW="$(c 223)"; GOLD="$(c 222)"; AMBER="$(c 214)"
  FLAME="$(c 208)"; EMBER="$(c 166)"; COAL="$(c 131)"
  VIOLET="$(c 141)"; CYAN="$(c 87)"
  GREEN="$(c 114)"; RED="$(c 203)"; DIM="$(c 245)"
  ASH1="$(c 252)"; ASH2="$(c 247)"; ASH3="$(c 243)"; ASH4="$(c 240)"
elif [ -t 1 ]; then
  GLOW=$'\033[1;33m'; GOLD=$'\033[1;33m'; AMBER=$'\033[0;33m'
  FLAME=$'\033[0;33m'; EMBER=$'\033[0;31m'; COAL=$'\033[0;31m'
  VIOLET=$'\033[0;35m'; CYAN=$'\033[0;36m'
  GREEN=$'\033[0;32m'; RED=$'\033[0;31m'; DIM=$'\033[0;37m'
  ASH1=$'\033[0;37m'; ASH2=$'\033[0;37m'; ASH3=$'\033[0;37m'; ASH4=$'\033[0;37m'
else
  GLOW=''; GOLD=''; AMBER=''; FLAME=''; EMBER=''; COAL=''
  VIOLET=''; CYAN=''; GREEN=''; RED=''; DIM=''
  ASH1=''; ASH2=''; ASH3=''; ASH4=''
fi
KEY="$B$GLOW"; F="$AMBER"; OK="$GREEN"
RULE="─────────────────────────────────────────────"

logo() {   # six row colours, top light to bottom ember
  printf '\n'
  printf '   %s███╗   ███╗ █████╗ %s\n' "$1" "$OFF"
  printf '   %s████╗ ████║██╔══██╗%s\n' "$2" "$OFF"
  printf '   %s██╔████╔██║███████║%s\n' "$3" "$OFF"
  printf '   %s██║╚██╔╝██║██╔══██║%s\n' "$4" "$OFF"
  printf '   %s██║ ╚═╝ ██║██║  ██║%s\n' "$5" "$OFF"
  printf '   %s╚═╝     ╚═╝╚═╝  ╚═╝%s\n' "$6" "$OFF"
}
banner_fire() {
  logo "$GLOW" "$GOLD" "$AMBER" "$FLAME" "$EMBER" "$COAL"
  printf '   %sR E A D E R%s  %sv3.52%s\n' "$KEY" "$OFF" "$VIOLET" "$OFF"
  printf '   %sFire | the Word, the MA ecosystem%s\n\n' "$DIM" "$OFF"
}
banner_ash() {
  logo "$ASH1" "$ASH2" "$ASH3" "$ASH4" "$ASH4" "$ASH4"
  printf '   %sR E A D E R%s  %sremove%s\n' "$B$ASH1" "$OFF" "$VIOLET" "$OFF"
  printf '   %sputting the fire out%s\n\n' "$DIM" "$OFF"
}
rule() { printf '   %s%s%s\n' "$DIM" "$RULE" "$OFF"; }
row()  { printf '    %s%-10s%s %s%s%s\n' "$DIM" "$1" "$OFF" "$3" "$2" "$OFF"; }

MODE=""
WIPEFLAG=0
for a in "$@"; do
  case "$a" in
    --online|--full|--deps) MODE="online" ;;
    --offline)              MODE="offline" ;;
    --wipe)                 WIPEFLAG=1 ;;
    --uninstall|--remove)   MODE="remove" ;;
    --purge)                MODE="purge" ;;
  esac
done

# ---------------------------------------------------------------- removal --
# The uninstaller used to be a second file. It was small, it drifted out of step
# with the installer, and worst of all its name sat next to the installer's in a
# file list where the only difference was a word at the far end. One file now
# does both: the same script you ran to put it here takes it away again.
lib_note() {
  local n sz
  if [ -d "$LIBDIR" ]; then
    n="$(ls -1 "$LIBDIR/library" 2>/dev/null | wc -l | tr -d ' ')"
    sz="$(du -sh "$LIBDIR" 2>/dev/null | cut -f1)"
    printf '%s, %s texts' "$sz" "$n"
  else
    printf 'none'
  fi
}
do_remove() {
  local want="$1" pids ans
  banner_ash
  rule
  if [ -d "$APPDIR" ]; then
    row "app" "$APPDIR" "$ASH1"
  else
    row "app" "not installed" "$DIM"
  fi
  if [ -f "$CMD" ]; then row "command" "$CMD" "$ASH1"; else row "command" "not installed" "$DIM"; fi
  row "library" "$LIBDIR  ($(lib_note))" "$VIOLET"
  rule
  printf '\n'

  # stop it first, or we delete the server out from under itself
  pids="$(pgrep -f "$APPDIR/server.py" 2>/dev/null || true)"
  if [ -n "$pids" ]; then
    printf '   %sstopping the running server%s\n' "$CYAN" "$OFF"
    kill $pids 2>/dev/null || true
    sleep 1
    pids="$(pgrep -f "$APPDIR/server.py" 2>/dev/null || true)"
    if [ -n "$pids" ]; then kill -9 $pids 2>/dev/null || true; fi
  fi
  kill "$CAFF" 2>/dev/null || true

  # The one and only question this script ever asks, and only on the path that
  # cannot be undone. Every clip in the library cost a synthesis to make.
  if [ "$want" = "purge" ] && [ -d "$LIBDIR" ]; then
    printf '   %sThe library holds every text you have read and every clip that%s\n' "$RED" "$OFF"
    printf '   %swas synthesised for it. Removing it cannot be undone.%s\n\n' "$RED" "$OFF"
    printf '   %stype%s %sYES%s %sto destroy it. Anything else keeps it.%s\n' \
      "$DIM" "$OFF" "$B$RED" "$OFF" "$DIM" "$OFF"
    printf '\n   %s>%s ' "$RED" "$OFF"
    IFS= read -r ans || ans=""
    if [ "$ans" != "YES" ]; then
      want="remove"
      printf '   %slibrary kept%s\n' "$DIM" "$OFF"
    fi
  fi

  if [ -d "$APPDIR" ] || [ -f "$CMD" ]; then
    # all three commands, not just the launcher: leaving maread-update behind
    # means an uninstalled app can still be told to reinstall itself
    rm -f "$CMD" "$BIN/maread-update" "$BIN/maread-adb" 2>/dev/null || true
    rm -rf "$APPDIR" 2>/dev/null || true
    printf '   %sapp removed%s\n' "$GREEN" "$OFF"
  else
    printf '   %snothing was installed here%s\n' "$DIM" "$OFF"
  fi
  if [ "$want" = "purge" ]; then
    rm -rf "$LIBDIR" 2>/dev/null || true
    printf '   %slibrary removed%s\n' "$GREEN" "$OFF"
  else
    printf '   %slibrary kept at %s, reinstalling will find it%s\n' "$DIM" "$LIBDIR" "$OFF"
  fi
  printf '\n   %sExported books in MA Reader Audio are never touched by this%s\n' "$DIM" "$OFF"
  printf '   %sscript. Remove them by hand if you want them gone.%s\n' "$DIM" "$OFF"
  printf '\n   %sdone%s\n\n' "$GREEN" "$OFF"
}

if [ "$MODE" = "remove" ] || [ "$MODE" = "purge" ]; then
  do_remove "$MODE"
  exit 0
fi
banner_fire
# On a Mac the app owns a VENV and never touches the system Python, which on
# recent macOS refuses pip outright with "externally-managed-environment".
# PYBIN is the interpreter used to BUILD the venv; PYRUN is what actually runs
# the server. Once the venv exists they are different, and that is the point.
# Ported from his own 26sh_i_ma_reader_v26_macos.sh, which solved this already.
PYBIN="$(command -v python3 2>/dev/null || command -v python 2>/dev/null)"
VENV="$APPDIR/venv"
if [ -x "$VENV/bin/python" ]; then PYRUN="$VENV/bin/python"; else PYRUN="$PYBIN"; fi

# --------------------------------------------------------- dependency check --
# Shown before the install prompt so the decision is informed rather than a
# guess: all green means Enter is enough, any red means y is worth the wait.
dep_row() {
  # $1 label, $2 "ok"|"missing", $3 detail
  local mark colour
  if [ "$2" = "ok" ]; then
    mark="ok     "; colour="$GREEN"
  else
    mark="MISSING"; colour="$RED"
  fi
  printf '    %s%-9s%s %s%-7s%s  %s%s%s\n' \
    "$DIM" "$1" "$OFF" "$colour" "$mark" "$OFF" "$DIM" "$3" "$OFF"
}

have_cmd() { command -v "$1" >/dev/null 2>&1; }

check_deps() {
  DEPS_OK=1
  printf '   %sdependencies%s\n' "$B$GOLD" "$OFF"
  rule
  local v

  if [ -n "$PYBIN" ]; then
    v="$("$PYBIN" -c 'import sys;print("%d.%d.%d"%sys.version_info[:3])' 2>/dev/null)"
    dep_row "python3" "ok" "$v  $PYBIN"
  else
    dep_row "python3" "no" "required, everything else needs it"
    DEPS_OK=0
  fi

  if have_cmd ffmpeg; then
    v="$(ffmpeg -version 2>/dev/null | head -1 | awk '{print $3}')"
    dep_row "ffmpeg" "ok" "$v"
  else
    dep_row "ffmpeg" "no" "brew install ffmpeg"
    DEPS_OK=0
  fi

  if have_cmd ffprobe; then
    dep_row "ffprobe" "ok" "ships with ffmpeg"
  else
    dep_row "ffprobe" "no" "ships with ffmpeg"
    DEPS_OK=0
  fi

  for m in flask; do
    if [ -n "$PYRUN" ] && "$PYRUN" -c "import $m" >/dev/null 2>&1; then
      v="$("$PYRUN" -c "
import $m, importlib.metadata as md
n={'edge_tts':'edge-tts'}.get('$m','$m')
print(getattr($m,'__version__','') or md.version(n))" 2>/dev/null)"
      dep_row "$m" "ok" "$v"
    else
      dep_row "$m" "no" "python package"
      DEPS_OK=0
    fi
  done
  if [ -n "$PYRUN" ] && "$PYRUN" -c "import numpy" >/dev/null 2>&1; then
    dep_row "numpy" "ok" "optional, only speeds up the word timing"
  else
    printf '    %s%-9s%s %s%-7s%s  %s%s%s\n' "$DIM" "numpy" "$OFF" "$DIM" "absent" \
      "$OFF" "$DIM" "optional, timing is identical without it" "$OFF"
  fi

  rule
  if [ "$DEPS_OK" = "1" ]; then
    printf '   %severything is here%s\n\n' "$GREEN" "$OFF"
  else
    printf '   %ssomething is missing, choose y below%s\n\n' "$RED" "$OFF"
  fi
}
# The old inline check printed its own table, and the standard dependency
# table below says the same thing in the agreed shape. Two tables is one too
# many, so this one only runs when a flag skipped the menu entirely.
if [ -n "$MODE" ]; then check_deps; fi
# ------------------------------------------------------------- progress -----
# One line, redrawn in place, with a real percentage against the real steps.
# Silent when this is not a terminal, so a log file does not fill with bars.
prog() {   # $1 percent, $2 what is happening
  [ -t 1 ] || return 0
  _w=22; _f=$(( $1 * _w / 100 )); _b=""; _i=0
  while [ "$_i" -lt "$_w" ]; do
    if [ "$_i" -lt "$_f" ]; then _b="$_b#"; else _b="$_b."; fi
    _i=$((_i+1))
  done
  printf '\r   %s[%s]%s %3d%%  %s%-26s%s' "$AMBER" "$_b" "$OFF" "$1" "$DIM" "$2" "$OFF"
  [ "$1" -ge 100 ] && printf '\n'
  return 0
}

# ----------------------------------------------------- the dependency table --
# Before anything is installed, one row per dependency: what it is, what it is
# needed for, and a green + if it is here or a red - if it is not. Optional
# pieces say so and never block anything.
dep_have() { command -v "$1" >/dev/null 2>&1; }
PYBIN="$(command -v python3 || command -v python || echo python)"
[ -x "$HOME/.maread-web/venv/bin/python" ] && PYBIN="$HOME/.maread-web/venv/bin/python"
dep_pymod() { "$PYBIN" -c "import $1" >/dev/null 2>&1; }

dep_table() {
  HAVE=0; MISS=0; MISSREQ=0
  printf '   %sdependencies%s\n' "$B$GOLD" "$OFF"
  rule
  row() {  # name, needed-for, present(0/1), optional(0/1)
    if [ "$3" = "1" ]; then
      printf '    %s+%s  %-13s %s%s%s\n' "$GREEN" "$OFF" "$1" "$DIM" "$2" "$OFF"
      HAVE=$((HAVE+1))
    else
      printf '    %s-%s  %-13s %s%s%s\n' "$RED" "$OFF" "$1" "$DIM" "$2" "$OFF"
      MISS=$((MISS+1)); [ "$4" = "1" ] || MISSREQ=$((MISSREQ+1))
    fi
  }
  dep_have python3 && P1=1 || P1=0
  row "python"   "runs the server"                      "$P1" 0
  dep_pymod flask && P2=1 || P2=0
  row "flask"    "serves the page"                      "$P2" 0
  P3=1
  dep_have ffmpeg && P4=1 || P4=0
  row "ffmpeg"    "exact clip lengths, optional"        "$P4" 1
  dep_have curl && P5=1 || P5=0
  row "curl"      "one word updates, optional"          "$P5" 1
  dep_have am && P6=1 || P6=0
  row "am"        "opens Chrome by name, optional"      "$P6" 1
  rule
  printf '    %s%s of %s present   %s missing%s\n' "$DIM" "$HAVE" "$((HAVE+MISS))" "$MISS" "$OFF"
  echo ""
}

# one keypress, no Enter, exactly like every other tool here
# ---------------------------------------------------- the echo guarantee ----
# READING ONE KEY MEANS TURNING ECHO OFF. If the script then dies between
# turning it off and turning it back on, the terminal is left deaf: the person
# types and nothing appears. Ctrl+C during a menu does exactly that, and so
# does closing the app, and the damage outlives the script.
#
# So the terminal's state is saved ONCE, before anything touches it, and a
# trap puts it back on EVERY way out: normal exit, Ctrl+C, TERM, HUP. The trap
# is armed BEFORE the first stty, because a trap armed afterwards is a trap
# with a hole in it exactly where the bug lives.
TTY_SAVED=""
[ -t 0 ] && TTY_SAVED="$(stty -g 2>/dev/null || true)"
tty_restore() {
  [ -n "$TTY_SAVED" ] && stty "$TTY_SAVED" 2>/dev/null || true
  # a second belt: sane puts echo back even if the saved string is unusable
  [ -t 0 ] && stty echo 2>/dev/null || true
}
trap 'tty_restore' EXIT
trap 'tty_restore; exit 130' INT
trap 'tty_restore; exit 143' TERM
trap 'tty_restore; exit 129' HUP

getkey() {
  if [ -t 0 ]; then
    old="$(stty -g 2>/dev/null)"
    # -icanon -echo, NOT raw. Full raw mode also turns OFF signals, so Ctrl+C
    # stops being a signal and becomes a plain byte: the trap never fires and
    # the terminal is left deaf. This reads one key AND leaves Ctrl+C working.
    stty -icanon -echo min 1 time 0 2>/dev/null
    k="$(dd bs=1 count=1 2>/dev/null)"
    stty "$old" 2>/dev/null
    printf '%s' "$k"
  else
    IFS= read -r k || k=""
    printf '%s' "$k"
  fi
}

if [ -z "$MODE" ]; then
  dep_table
  if [ "$MISSREQ" -gt 0 ]; then
    printf '   %s%s required piece(s) missing%s\n' "$RED" "$MISSREQ" "$OFF"
    printf '    %s[D]%s %sinstall them now, then carry on%s\n' "$KEY" "$OFF" "$DIM" "$OFF"
    printf '    %s[C]%s %scarry on anyway%s\n' "$KEY" "$OFF" "$DIM" "$OFF"
    printf '    %s[Q]%s %sback%s\n' "$KEY" "$OFF" "$DIM" "$OFF"
    printf '\n   %s>%s ' "$AMBER" "$OFF"
    K="$(getkey)"; echo ""
    case "$K" in
      d|D) MODE="online" ;;
      c|C) MODE="offline" ;;
      *)   echo ""; exit 0 ;;
    esac
  fi
fi

FROMMENU=0
while [ -z "$MODE" ]; do
  FROMMENU=1
  printf '   %swhat now%s\n' "$B$GOLD" "$OFF"
  rule
  printf '    %s[I]%s %sinstall or update, add whatever is missing%s\n' "$KEY" "$OFF" "$DIM" "$OFF"
  printf '    %s[D]%s %sdependencies only, add what the table says%s\n' "$KEY" "$OFF" "$DIM" "$OFF"
  printf '    %s[U]%s %suninstall%s\n' "$KEY" "$OFF" "$DIM" "$OFF"
  printf '    %s[\xe2\x86\xb5]%s %soffline, replace only the code already here%s\n' "$KEY" "$OFF" "$DIM" "$OFF"
  printf '    %s[Q]%s %squit%s\n' "$KEY" "$OFF" "$DIM" "$OFF"
  rule
  printf '\n   %s>%s ' "$AMBER" "$OFF"
  K="$(getkey)"; echo ""
  case "$K" in
    i|I)  MODE="online" ;;
    d|D)  MODE="deps" ;;
    u|U)
      printf '\n    %s[A]%s %sthe app only, keep my texts and keys%s\n' "$KEY" "$OFF" "$DIM" "$OFF"
      printf '    %s[E]%s %severything, the library as well%s\n' "$B$RED" "$OFF" "$DIM" "$OFF"
      printf '    %s[Q]%s %sback%s\n' "$KEY" "$OFF" "$DIM" "$OFF"
      printf '\n   %s>%s ' "$AMBER" "$OFF"
      K2="$(getkey)"; echo ""
      case "$K2" in
        a|A) MODE="remove" ;;
        e|E) MODE="purge" ;;
        *)   MODE="" ;;
      esac ;;
    q|Q)  echo ""; exit 0 ;;
    "")   MODE="offline" ;;
    *)    MODE="" ;;
  esac
done

if [ "$MODE" = "deps" ]; then
  printf '   %sfetching what is missing%s\n' "$AMBER" "$OFF"
  ( pkg update -y || true ) >/dev/null 2>&1 || true
  brew install python ffmpeg curl >/dev/null 2>&1 || true
  "$PYRUN" -m pip install --upgrade flask >/dev/null 2>&1 || true
  echo ""
  dep_table
  exit 0
fi
if [ "$MODE" = "remove" ] || [ "$MODE" = "purge" ]; then
  do_remove "$MODE"
  exit 0
fi
printf '\n   %s%s%s\n\n' "$DIM" "$MODE" "$OFF"

# ---------------------------------------------------------- hard reinstall --
# Installing over the top of a previous version was the wrong idea. A file that
# moved or got renamed between versions simply stayed behind, and worse, a
# server still running from the last install keeps serving the page out of the
# process that is already in memory, so the browser shows the old app and the
# update looks like it did nothing at all. That is exactly what happened.
#
# So installing now means: stop whatever is running, put the things worth
# keeping somewhere safe, delete the whole app folder, write it fresh, and put
# the kept things back. Keys and settings survive. Nothing else does.
#
# The library at ~/.maread is never touched by any of this. Texts and their
# clips live there and are not part of the app.

# things that must survive a wipe. Keys above all: typing them again every
# update is the kind of small friction that makes a person stop updating.
# NOT speechify_voices.json: that is a cache of the voice catalogue, it costs
# a single request to rebuild, and carrying a stale one across an update is
# how the picker got stuck showing four voices out of nine hundred.
KEEP="adb_port.txt speechify_api.txt speechify_failed.json speechify_usage.json groq_api.txt groq_failed.json groq_model.json web_state.json web_state.json.bak voice_prefs.json browser.txt"

# --------------------------------------------------- is it running already? --
# A live server holds the old code in memory and keeps serving it after every
# file underneath it has changed, so an install over the top looks like it did
# nothing at all. It also has the files open while they are being replaced.
#
# The last version killed it silently. That was the wrong call: the person at
# the keyboard may be in the middle of listening to something. So it is
# detected, said plainly, and killed only when asked.
# Finding the server, without finding things that merely MENTION it.
#
# A bare "pgrep -f $APPDIR/server.py" matches far too much: an editor with the
# file open, a tail on it, and worst of all any shell whose command line
# happens to contain that path, which includes the installer itself in some
# invocations. It would then refuse to run because it had detected itself.
#
# The server is always started as: python <appdir>/server.py
# So require BOTH: the path is in the command line, AND the first token is a
# python. A shell is /bin/sh or /bin/bash and is excluded by that alone.
srv_pids() {
  for p in $(pgrep -f "$APPDIR/server.py" 2>/dev/null); do
    [ "$p" = "$$" ] && continue
    [ "$p" = "$PPID" ] && continue
    c="$(tr '\0' ' ' < "/proc/$p/cmdline" 2>/dev/null)"
    [ -z "$c" ] && continue
    first="${c%% *}"
    case "${first##*/}" in
      python|python2|python2.*|python3|python3.*) ;;
      *) continue ;;
    esac
    case "$c" in *"$APPDIR/server.py"*) echo "$p" ;; esac
  done
}

srv_stop() {   # returns 0 if nothing is running afterwards
  P="$(srv_pids)"
  [ -z "$P" ] && return 0
  kill $P 2>/dev/null || true
  n=0
  while [ "$n" -lt 20 ]; do
    sleep 0.25
    [ -z "$(srv_pids)" ] && return 0
    n=$((n+1))
  done
  P="$(srv_pids)"
  [ -n "$P" ] && kill -9 $P 2>/dev/null || true
  n=0
  while [ "$n" -lt 12 ]; do
    sleep 0.25
    [ -z "$(srv_pids)" ] && return 0
    n=$((n+1))
  done
  [ -z "$(srv_pids)" ]
}

RUNNING="$(srv_pids)"
if [ -n "$RUNNING" ]; then
  NPID="$(printf '%s\n' "$RUNNING" | wc -l | tr -d ' ')"
  PORTNOW=""
  [ -s "$APPDIR/port.txt" ] && PORTNOW="$(cat "$APPDIR/port.txt" 2>/dev/null)"
  echo ""
  printf '   %sMA Reader is running right now%s\n' "$B$AMBER" "$OFF"
  rule
  if [ -n "$PORTNOW" ]; then
    printf '    %sserving on%s   %shttp://localhost:%s%s\n' "$DIM" "$OFF" "$ASH1" "$PORTNOW" "$OFF"
  fi
  printf '    %sprocess%s      %s%s%s\n' "$DIM" "$OFF" "$ASH1" "$(printf '%s' "$RUNNING" | tr '\n' ' ')" "$OFF"
  printf '    %sthe files cannot be replaced underneath it, and it would go on%s\n' "$DIM" "$OFF"
  printf '    %sserving the old app out of memory even after they changed.%s\n' "$DIM" "$OFF"
  rule
  printf '    %s[K]%s %skill it and install%s\n' "$KEY" "$OFF" "$DIM" "$OFF"
  printf '    %s[Q]%s %sleave it alone, change nothing%s\n' "$KEY" "$OFF" "$DIM" "$OFF"
  echo ""
  if [ -t 0 ]; then
    printf '   %s>%s ' "$AMBER" "$OFF"
    KK="$(getkey)"; echo ""
  else
    # not a terminal, so this is maread-update or a script. Nobody is there to
    # answer, and it was asked to install, so take that as the answer.
    KK="K"
    printf '   %snot a terminal, so stopping it and carrying on%s\n' "$DIM" "$OFF"
  fi
  case "$KK" in
    k|K)
      printf '   %sstopping it%s\n' "$CYAN" "$OFF"
      if srv_stop; then
        printf '   %sstopped%s\n' "$GREEN" "$OFF"
      else
        echo ""
        printf '   %sit will not stop. Nothing has been changed.%s\n' "$B$RED" "$OFF"
        printf '   %sClose the Termux session that is running it, or reboot,%s\n' "$DIM" "$OFF"
        printf '   %sand run this again.%s\n' "$DIM" "$OFF"
        echo ""
        exit 1
      fi ;;
    *)
      echo ""
      printf '   %sleft running. Nothing has been changed.%s\n' "$DIM" "$OFF"
      echo ""
      exit 0 ;;
  esac
  kill "$CAFF" 2>/dev/null || true
fi

STASH=""
if [ -d "$APPDIR" ]; then

  # 2. keep or wipe?
  # Settings gain and lose keys as the app changes, and a file written by a
  # much older version can leave the app in a state nobody designed. So when
  # there is one, say so and let it be thrown away deliberately. Keys are
  # never part of this question: they are always kept.
  # Asked only when the menu was used, never on maread-update. An update runs
  # in the same terminal, so the tty test alone would put this question in
  # front of him on every single update, which is friction he did not ask for.
  WIPESET=0
  # asked for outright by maread-update, which has already put the question
  if [ "$WIPEFLAG" = "1" ] && [ -f "$APPDIR/web_state.json" ]; then
    WIPESET=1
    printf '   %ssettings will be wiped%s\n' "$CYAN" "$OFF"
  fi
  if [ "$WIPESET" = "0" ] && [ -f "$APPDIR/web_state.json" ] && [ -t 0 ] && [ "$FROMMENU" = "1" ]; then
    echo ""
    printf '   %syou have saved settings%s\n' "$B$GOLD" "$OFF"
    rule
    printf '    %s[K]%s %skeep them%s\n' "$KEY" "$OFF" "$DIM" "$OFF"
    printf '    %s[W]%s %swipe them, start at the factory settings%s\n' "$KEY" "$OFF" "$DIM" "$OFF"
    printf '    %s(your keys are kept either way)%s\n' "$DIM" "$OFF"
    rule
    printf '\n   %s>%s ' "$AMBER" "$OFF"
    KS="$(getkey)"; echo ""
    case "$KS" in
      w|W) WIPESET=1
           printf '   %ssettings will be wiped%s\n' "$CYAN" "$OFF" ;;
      *)   printf '   %ssettings kept%s\n' "$DIM" "$OFF" ;;
    esac
  fi

  # 3. carry the keys and settings out
  STASH="$(mktemp -d "${TMPDIR:-/tmp}/maread-keep.XXXXXX")"
  SAVED=0
  for f in $KEEP; do
    case "$f" in
      web_state.json|web_state.json.bak)
        [ "$WIPESET" = "1" ] && continue ;;   # deliberately left behind
    esac
    if [ -f "$APPDIR/$f" ]; then
      cp -p "$APPDIR/$f" "$STASH/$f" 2>/dev/null && SAVED=$((SAVED+1))
    fi
  done
  [ "$SAVED" -gt 0 ] && printf '   %skeeping %s file(s): keys and settings%s\n' "$DIM" "$SAVED" "$OFF"

  # 3. wipe. Not an upgrade, a clean slate.
  printf '   %sremoving the old version%s\n' "$DIM" "$OFF"
  rm -rf "$APPDIR"
fi

# only now, once installing is certain, does anything appear on disk
# a previous run that died between writing and renaming would leave these
for _c in maread maread-update maread-adb; do
  rm -f "$BIN/$_c.new" 2>/dev/null || true
done
prog 20 "making room"
# On Termux $PREFIX/bin always exists. On a Mac ~/.local/bin very often does
# not, and cat > into a missing folder fails silently enough that the install
# looks fine and leaves no commands behind.
mkdir -p "$BIN"
mkdir -p "$APPDIR/static"
SETUP_LOG="$APPDIR/install.log"; : > "$SETUP_LOG"

# a plain gold M on near black, so the home screen entry is not a blank square
cat > "$APPDIR/static/icon.svg" << 'ICONEOF'
<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 64 64" role="img"
     aria-label="MA Reader">
  <!-- Three lines of text with the one being read lit. That is the whole app
       in one glyph, and it is the only shape that survives 16 pixels: an
       earlier version broke the middle line into separate words and they
       merged into mush in a browser tab. -->
  <rect width="64" height="64" rx="14" fill="#0a0d14"/>
  <rect x="11" y="15" width="42" height="6" rx="3" fill="#3f4557"/>
  <rect x="11" y="28" width="30" height="9" rx="4.5" fill="#ebcd2d"/>
  <rect x="11" y="44" width="34" height="6" rx="3" fill="#3f4557"/>
</svg>
ICONEOF

if [ "$MODE" = "online" ]; then
  printf '   %sfetching python, ffmpeg and flask%s\n' "$AMBER" "$OFF"
  ( pkg update -y || true ) >>"$SETUP_LOG" 2>&1 || true
  brew install python ffmpeg >>"$SETUP_LOG" 2>&1 || true
  # build the venv first, then fill it. Never the system Python.
  if [ -n "$PYBIN" ] && [ ! -x "$VENV/bin/python" ]; then
    "$PYBIN" -m venv "$VENV" >>"$SETUP_LOG" 2>&1 || true
  fi
  [ -x "$VENV/bin/python" ] && PYRUN="$VENV/bin/python"
  "$PYRUN" -m pip install --no-cache-dir --upgrade pip >>"$SETUP_LOG" 2>&1 || true
  "$PYRUN" -m pip install --no-cache-dir --upgrade flask >>"$SETUP_LOG" 2>&1 || true
  # numpy only makes the waveform measurement faster; the engine has a pure
  # Python path that produces bit-identical times without it, so a failed
  # build here is harmless.
  printf '   %sffmpeg lets the app listen to each clip and pin every word to%s\n' "$DIM" "$OFF"
  printf '   %sthe real waveform; without it timing falls back to edge%s\n' "$DIM" "$OFF"
  printf '   %swriting the app%s\n' "$GOLD" "$OFF"
else
  printf '   %sskipping the dependency check%s\n' "$DIM" "$OFF"
  printf '   %sif flask turns out to be missing, run again and press y%s\n' "$DIM" "$OFF"
  printf '   %swriting the app%s\n' "$GOLD" "$OFF"
fi

prog 35 "the server"
cat > "$APPDIR/server.py" << 'PYEOF'
#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
MA READER WEB - Flask engine for the browser front end.

Text is cleaned, split into sentences and kept in the library. Reading aloud is
the Ebook Reader (Mantra)'s own speech engine (static/engine, unchanged); its
messages are answered by voice_host.py.

The library lives at ~/.maread/library, shared with the terminal app.
"""
import os, re, json, sys, time, shutil, threading, subprocess
from flask import (Flask, request, jsonify, send_file, abort,
                   send_from_directory)

# ---------- storage (shared with the terminal MA Reader) ----------
HOME = os.path.expanduser("~")
BASE = os.path.join(HOME, ".maread")
LIB_DIR = os.path.join(BASE, "library")
STATE_FILE = os.path.join(HOME, ".maread-web", "web_state.json")
WEB_DIR = os.path.join(HOME, ".maread-web")
STATIC_DIR = os.path.join(HOME, ".maread-web", "static")
os.makedirs(LIB_DIR, exist_ok=True)

BASE_PORT = int(os.environ.get("MAREAD_WEB_PORT", "8081"))
PORT = BASE_PORT          # the real one is picked at startup by _pick_port
HOST = os.environ.get("MAREAD_WEB_HOST", "127.0.0.1")
PORT_FILE = os.path.join(HOME, ".maread-web", "port.txt")
UNIT_CAP = 320

# ---------- text -> sentences -> units ----------
_SENT_RE = re.compile(r"(?<=[.!?\u2026])\s+")

def split_sentences(text, lo=0, hi=None):
    if hi is None:
        hi = len(text)
    spans, start = [], lo
    for m in _SENT_RE.finditer(text, lo, hi):
        spans.append((start, m.start())); start = m.end()
    if start < hi:
        spans.append((start, hi))
    return [(a, b) for a, b in spans if text[a:b].strip()]

# A blank line in the RENDERED text is a real boundary: a heading, a list item,
# a table row, a paragraph. The sentence splitter only breaks on . ! and ?, so
# without this a heading is glued to the paragraph under it and every list item
# runs into the next one. Only ever applied to Markdown, never to plain text,
# where a blank line means only that someone pressed return twice.
_BLOCK_RE = re.compile(r"\n{2,}")

def split_units(text, cap=UNIT_CAP, blocks=False):
    text = text.replace("\r\n", "\n").replace("\r", "\n")
    if blocks:
        ranges, start = [], 0
        for m in _BLOCK_RE.finditer(text):
            ranges.append((start, m.start())); start = m.end()
        ranges.append((start, len(text)))
        ranges = [(a, b) for a, b in ranges if text[a:b].strip()]
    else:
        ranges = [(0, len(text))]
    units = []
    for ra, rb in ranges:
        for a, b in split_sentences(text, ra, rb):
            s = a
            while b - s > cap:
                cut = text.rfind(" ", s, s + cap)
                if cut <= s:
                    cut = s + cap
                if text[s:cut].strip():
                    units.append((s, cut))
                s = cut
                while s < b and text[s] in " \n\t":
                    s += 1
            if b > s and text[s:b].strip():
                units.append((s, b))
    return units

# ---------- clean: strip links + Markdown so only plain words are read ----------
_FENCE_RE   = re.compile(r"^\s*(?:```+|~~~+).*$", re.M)
_IMG_RE     = re.compile(r"!\[[^\]]*\]\([^)]*\)")
_AUTOLINK_RE= re.compile(r"<((?:https?|ftp|mailto):[^>\s]+)>", re.I)
_LINK_RE    = re.compile(r"\[([^\]]*)\]\([^)]*\)")
_REFLINK_RE = re.compile(r"\[([^\]]+)\]\[[^\]]*\]")
_REFDEF_RE  = re.compile(r"^\s{0,3}\[[^\]]+\]:\s+\S.*$", re.M)
_URL_RE     = re.compile(r"(?:(?:https?|ftp)://|www\.)[^\s<>)\]}\"']+", re.I)
_MAILTO_RE  = re.compile(r"\bmailto:[^\s<>)\]}\"']+", re.I)
_HTML_RE    = re.compile(r"</?[A-Za-z][^>]*>")
_CODE_RE    = re.compile(r"`+([^`]*)`+")
_EMPH_AST_RE= re.compile(r"(\*\*|\*|~~)(?=\S)(.+?)(?<=\S)\1", re.S)
_EMPH_US_RE = re.compile(r"(?<![\w])(__|_)(?=\S)(.+?)(?<=\S)\1(?![\w])", re.S)
_HEADING_RE = re.compile(r"^\s{0,3}#{1,6}\s*")
_QUOTE_RE   = re.compile(r"^\s{0,3}>+\s?")
_BULLET_RE  = re.compile(r"^(\s*)(?:[-*+]|\d+[.)])\s+")
_RULE_RE    = re.compile(r"^\s{0,3}(?:(?:[-*_]\s*){3,}|=+)\s*$")

def clean_text(text):
    if not text:
        return ""
    text = text.replace("\r\n", "\n").replace("\r", "\n")
    text = _FENCE_RE.sub("", text)
    text = _IMG_RE.sub("", text)
    text = _AUTOLINK_RE.sub("", text)
    text = _LINK_RE.sub(r"\1", text)
    text = _REFLINK_RE.sub(r"\1", text)
    text = _REFDEF_RE.sub("", text)
    text = _URL_RE.sub("", text)
    text = _MAILTO_RE.sub("", text)
    text = _HTML_RE.sub("", text)
    text = _CODE_RE.sub(r"\1", text)
    for _ in range(3):
        new = _EMPH_AST_RE.sub(r"\2", text)
        new = _EMPH_US_RE.sub(r"\2", new)
        if new == text:
            break
        text = new
    out = []
    for ln in text.split("\n"):
        if _RULE_RE.match(ln):
            continue
        ln = _HEADING_RE.sub("", ln)
        ln = _QUOTE_RE.sub("", ln)
        ln = _BULLET_RE.sub(r"\1", ln)
        if "|" in ln:
            stripped = ln.strip()
            if stripped and set(stripped) <= set("|:- "):
                continue
            ln = ln.replace("|", " ")
        out.append(ln)
    text = "\n".join(out)
    text = re.sub(r"\(\s*\)", "", text)
    text = re.sub(r"\[\s*\]", "", text)
    text = re.sub(r"[ \t]+", " ", text)
    text = re.sub(r"\s+([.,;:!?])", r"\1", text)
    text = re.sub(r" *\n", "\n", text)
    text = re.sub(r"\n{3,}", "\n\n", text)
    return text.strip()

# ---------- library ----------
def _slug(title):
    s = "".join(c if c.isalnum() else "-" for c in title.lower())
    s = re.sub(r"-+", "-", s).strip("-")[:40] or "text"
    return "%s-%d" % (s, int(time.time()))

def lib_spoken(tid):
    """The RENDERED text, as the browser built it out of the word spans. Empty
    for a plain text and for anything saved before v3.12."""
    try:
        return open(os.path.join(LIB_DIR, tid, "spoken.txt"),
                    encoding="utf-8").read()
    except Exception:
        return ""

def lib_save(raw, spoken=""):
    """text.txt holds what was PASTED, markers and all. It used to hold the
    cleaned text, which threw the Markdown away at the door and left nothing
    to format later.

    spoken.txt holds what the VOICE is given. For Markdown that is the string
    the browser built by walking the rendered text nodes, so the words spoken
    and the words highlighted come from one place. For plain text it is not
    written at all and the old cleaner still decides."""
    text = spoken if spoken.strip() else clean_text(raw)
    title = next((ln.strip()[:48] for ln in text.splitlines() if ln.strip()),
                 "Untitled")
    tid = _slug(title)
    d = os.path.join(LIB_DIR, tid)
    os.makedirs(d, exist_ok=True)
    open(os.path.join(d, "text.txt"), "w", encoding="utf-8").write(raw)
    if spoken.strip():
        open(os.path.join(d, "spoken.txt"), "w", encoding="utf-8").write(spoken)
    meta = {"title": title, "created": int(time.time()),
            "chars": len(text),
            "units": len(split_units(text, blocks=bool(spoken.strip())))}
    json.dump(meta, open(os.path.join(d, "meta.json"), "w", encoding="utf-8"),
              ensure_ascii=False)
    return tid

def lib_list():
    out = []
    for tid in (os.listdir(LIB_DIR) if os.path.isdir(LIB_DIR) else []):
        mf = os.path.join(LIB_DIR, tid, "meta.json")
        if not os.path.isfile(mf):
            continue
        try:
            meta = json.load(open(mf, encoding="utf-8"))
        except Exception:
            continue
        meta["id"] = tid
        meta.setdefault("summary", "")
        out.append(meta)
    # Recently opened first (v3.51): a text Marko opened yesterday sits above
    # one he pasted last month and never came back to.
    out.sort(key=lambda m: max(m.get("opened", 0), m.get("created", 0)),
             reverse=True)
    return out

def lib_text(tid):
    try:
        return open(os.path.join(LIB_DIR, tid, "text.txt"),
                    encoding="utf-8").read()
    except Exception:
        return ""

def lib_delete(tid):
    shutil.rmtree(os.path.join(LIB_DIR, tid), ignore_errors=True)

def text_payload(tid):
    """Everything the front end needs to render and play a text.

    `source` is what was pasted. `spoken` is the exact string the voice is
    given, and `spans` are the character ranges of each sentence INSIDE it.
    Those offsets are how the page finds which word spans belong to which
    sentence; matching by text would be guesswork, and matching against the
    Markdown source would be wrong, because the source is never spoken.

    For a plain text `spoken` is simply the cleaned text, exactly as before.
    Texts saved before v3.12 have no spoken.txt and fall back to the cleaner,
    so nothing already on the phone changes meaning."""
    src = lib_text(tid)
    sp = lib_spoken(tid)
    rendered = bool(sp.strip())
    text = sp if rendered else clean_text(src)
    units = split_units(text, blocks=rendered)
    title = ""
    try:
        title = json.load(open(os.path.join(LIB_DIR, tid, "meta.json"),
                               encoding="utf-8")).get("title", "")[:64]
    except Exception:
        title = (text.strip().splitlines() or ["Untitled"])[0][:64]
    sentences = [text[a:b].strip() for a, b in units]
    return {"id": tid, "title": title, "sentences": sentences,
            "count": len(sentences), "source": src,
            "spoken": text, "spans": [[a, b] for a, b in units]}


_DEFAULT_STATE = {"volume": 100, "floatPaste": True, "floatFull": True, "ffX": 0.82, "ffY": 0.58,
                  "floatSwap": True, "swapIsPlay": True, "fsX": 0.82, "fsY": 0.44, "fpX": 0.82, "fpY": 0.72,
                  "adbMode": True, "fullOnPaste": False, "hideTabs": True, "mode": "read", "resume": True,
                  "loop": False, "autoplay": False, "size": 13, "focus": False,
                  "theme": "night", "font": "sans", "lineheight": 3, "wordhl": True,
                  "rgbSent": [255, 217, 59], "rgbWord": [226, 59, 78],
                  "rgbFont": [255, 255, 255], "rgbText": None}

def load_state():
    st = dict(_DEFAULT_STATE)
    got = False
    for path in (STATE_FILE, STATE_FILE + ".bak"):
        try:
            data = json.load(open(path, encoding="utf-8"))
            if isinstance(data, dict):
                st.update(data)
                got = True
                break
        except Exception:
            continue
    del got
    if not st.get("_wseed4"):           # word highlight is on by default now
        st["wordhl"] = True
        st["_wseed4"] = True
    # Everything that reaches this comes from a browser, and a browser can be
    # a corrupted beacon or somebody with the console open. A negative speed
    # is not a preference, it is a broken player.
    def _num(key, lo, hi, default, nd=2):
        try:
            v = round(float(st.get(key, default)), nd)
        except (TypeError, ValueError):
            v = default
        st[key] = max(lo, min(hi, v))
    # the same limits the player itself uses, or the server would quietly
    # shrink a size the browser considers perfectly legal
    _num("volume", 0, 100, 100, 0)
    # two decimals, not zero: a pinch leaves the size between two steps,
    # and rounding it here would undo the gesture on the next page load
    # while looking, from the browser, as though it had worked.
    _num("size", 1, 14, 2, 2)
    _num("lineheight", 1.0, 3.0, 1.6)
    st["volume"] = int(st["volume"])
    # Both floaters: the switch is a yes or no, and the remembered corner is a
    # FRACTION of the screen. Anything else arriving here would be placed by
    # the browser as a pixel offset of NaN, which puts the button nowhere at
    # all and there is no way to drag back something you cannot see.
    st["floatFull"] = bool(st.get("floatFull", True))
    st["floatPaste"] = bool(st.get("floatPaste", True))
    st["floatSwap"] = bool(st.get("floatSwap", True))
    st["adbMode"] = bool(st.get("adbMode", True))
    # Only what the page still uses is kept: how the voice reads belongs to the
    # speech engine, which remembers it itself (voice_prefs.json).
    st = {k: v for k, v in st.items() if k in _DEFAULT_STATE or k == "_wseed4"}
    for _k, _d in (("ffX", 0.82), ("ffY", 0.58), ("fpX", 0.82), ("fpY", 0.72),
                   ("fsX", 0.82), ("fsY", 0.44)):
        try:
            _v = float(st.get(_k, _d))
        except (TypeError, ValueError):
            _v = _d
        if _v != _v:                      # NaN is never equal to itself
            _v = _d
        st[_k] = max(0.0, min(1.0, _v))
    if st.get("font") not in ("sans", "book", "serif", "mono"):
        st["font"] = "sans"
    # read is the only mode; text and edit were removed with their buttons
    if st.get("mode") != "read":
        st["mode"] = "read"          # edit is never restored
    def _clamp_rgb(v, d):
        if not (isinstance(v, list) and len(v) == 3):
            return list(d)
        out = []
        for x in v:
            try:
                x = int(x)
            except (TypeError, ValueError):
                x = 0
            out.append(max(0, min(255, x)))
        return out
    st["rgbSent"] = _clamp_rgb(st.get("rgbSent"), [255, 217, 59])
    st["rgbWord"] = _clamp_rgb(st.get("rgbWord"), [226, 59, 78])
    st["rgbFont"] = _clamp_rgb(st.get("rgbFont"), [255, 255, 255])
    rt = st.get("rgbText")
    st["rgbText"] = _clamp_rgb(rt, None) if isinstance(rt, list) and len(rt) == 3 else None
    return st

def save_state(st):
    """Write the settings so that being interrupted cannot destroy them.

    Opening the file "w" truncates it immediately, so a phone that freezes or
    is killed mid-write leaves a half a file, which parses as nothing, which
    reads back as factory defaults. That is precisely what "my settings are
    not remembered" looks like. So: write a temporary file, flush it to the
    disk, and rename it over the top, which is atomic. The previous good copy
    is kept beside it as .bak for load_state to fall back on."""
    cur = load_state(); cur.update(st or {})
    try:
        os.makedirs(os.path.dirname(STATE_FILE), exist_ok=True)
        tmp = STATE_FILE + ".part"
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump(cur, f)
            f.flush()
            os.fsync(f.fileno())
        if os.path.exists(STATE_FILE):
            try:
                shutil.copy2(STATE_FILE, STATE_FILE + ".bak")
            except Exception:
                pass
        os.replace(tmp, STATE_FILE)
    except Exception:
        pass
    return cur
import voice_host

app = Flask(__name__, static_folder=None)
voice_host.mount(app)      # reading aloud: the Ebook Reader engine's own messages

@app.after_request
def _no_cache_html(resp):
    if resp.mimetype == "text/html":
        resp.headers["Cache-Control"] = "no-store"
    return resp

@app.route("/")
def index():
    return send_file(os.path.join(STATIC_DIR, "index.html"))

@app.route("/static/<path:fn>")
def static_files(fn):
    return send_from_directory(STATIC_DIR, fn)


def _mk_ok(p):
    """Exit zero is not enough. A denied `cmd` still exits zero on some builds
    and prints the refusal instead, so read what came back."""
    if p.returncode != 0:
        return False
    blob = ((p.stdout or b"") + (p.stderr or b"")).decode("utf-8", "replace").lower()
    for bad in ("exception", "permission deni", "security", "not allowed",
                "error:", "no devices", "device unauthorized", "must be root"):
        if bad in blob:
            return False
    return True


def _mk_try(name, argv):
    try:
        p = subprocess.run(argv, capture_output=True, timeout=8)
        return _mk_ok(p), None
    except FileNotFoundError:
        return False, "not installed"
    except subprocess.TimeoutExpired:
        return False, "timed out"
    except Exception as e:
        return False, str(e)[:40]


APPSWITCH_KEY = "187"          # KEYCODE_APP_SWITCH, the recents square


def sw_deps():
    """What this phone can offer, WITHOUT sending anything.

    Asked before the first switch rather than after it fails, so a refusal
    names its cause instead of being a button that quietly does nothing."""
    have = {"rish": bool(shutil.which("rish")),
            "adb": bool(shutil.which("adb")),
            "input": bool(shutil.which("input"))}
    ready = have["rish"] or have["adb"] or have["input"]
    how = ("Shizuku" if have["rish"] else
           "ADB" if have["adb"] else
           "the plain shell, which usually needs root" if have["input"] else "")
    return {"ready": ready, "have": have, "how": how,
            "missing": [k for k in ("rish", "adb") if not have[k]],
            "hint": ("" if ready else
                     "No adb and no rish. Turn on Wireless debugging, or run "
                     "maread-adb once to pair this phone.")}


def _sw_routes():
    """Two taps of the recents key, sent close together.

    Android has no "previous app" keycode. What it has is the recents square,
    and tapping it TWICE lands on the app you were in before, which is what
    the thumb gesture does. The pause matters: too fast and the system reads
    one press, too slow and it leaves you looking at the recents screen."""
    k = APPSWITCH_KEY
    twice = "input keyevent %s; sleep 0.12; input keyevent %s" % (k, k)
    return [("shizuku", ["rish", "-c", twice]),
            ("adb",     ["adb", "shell", twice]),
            ("shell",   ["sh", "-c", twice])]


BROWSER_FILE = os.path.join(WEB_DIR, "browser.txt")


def browser_pref():
    """chrome, or auto for whatever the phone decided. Kept as a plain line in
    a file rather than inside the state json, because the launcher is a shell
    script and has to read it before Python is even running."""
    try:
        v = open(BROWSER_FILE, encoding="utf-8").read().strip().lower()
    except Exception:
        return "chrome"
    return "auto" if v == "auto" else "chrome"


@app.route("/manifest.webmanifest")
def api_manifest():
    """The only truly bulletproof way to be rid of the browser furniture.

    The Fullscreen API hides the address bar while the page asks for it, but
    Chrome puts it back on any hint of a scroll or a gesture, and some skins
    keep a sliver of it no matter what. Installed to the home screen with
    display standalone, there is no browser interface at all, because there is
    no browser tab: it opens as its own window. Nothing can pin a bar to a
    window that has none."""
    return jsonify({
        "name": "MA Reader", "short_name": "MA Reader",
        "start_url": "/", "scope": "/",
        "display": "standalone", "display_override": ["fullscreen", "standalone"],
        "orientation": "any",
        "background_color": "#080a10", "theme_color": "#080a10",
        "icons": [{"src": "/static/icon.svg", "sizes": "any",
                   "type": "image/svg+xml", "purpose": "any"}]
    })


@app.route("/api/browser", methods=["GET", "POST"])
def api_browser():
    if request.method == "POST":
        data = request.get_json(force=True, silent=True) or {}
        v = "auto" if str(data.get("mode", "chrome")).lower() == "auto" else "chrome"
        try:
            os.makedirs(WEB_DIR, exist_ok=True)
            with open(BROWSER_FILE, "w", encoding="utf-8") as f:
                f.write(v + "\n")
        except Exception as e:
            return jsonify({"error": str(e)}), 400
    return jsonify({"mode": browser_pref()})

@app.route("/api/appswitch/status")
def api_appswitch_status():
    return jsonify(sw_deps())


@app.route("/api/appswitch", methods=["POST"])
def api_appswitch():
    """Back to the app you were in before this one.

    A web page cannot switch Android apps: there is no API for it and there
    should not be. This goes through the privileged shell, and it CHECKS
    FIRST, so a refusal names its cause."""
    d = sw_deps()
    if not d["ready"]:
        return jsonify({"ok": False, "error": d["hint"],
                        "missing": d["missing"], "tried": []})
    tried = []
    for name, argv in _sw_routes():
        ok, why = _mk_try(name, argv)
        tried.append("%s: %s" % (name, "ok" if ok else (why or "refused")))
        if ok:
            return jsonify({"ok": True, "route": name, "tried": tried})
    return jsonify({"ok": False, "tried": tried,
                    "error": "The shell is there but refused. Run maread-adb "
                             "in Termux to check the connection."})


@app.route("/api/state", methods=["GET", "POST"])
def api_state():
    if request.method == "POST":
        return jsonify(save_state(request.get_json(force=True, silent=True) or {}))
    return jsonify(load_state())

@app.route("/api/prepare", methods=["POST"])
def api_prepare():
    data = request.get_json(force=True, silent=True) or {}
    raw = data.get("text", "")
    # The browser sends `spoken` when it has rendered Markdown: the string it
    # built by walking the rendered text nodes. It is NOT cleaned again here,
    # because it has no markers left in it and cleaning would move every
    # offset out from under the word spans that were numbered against it.
    spoken = data.get("spoken", "") or ""
    if not isinstance(spoken, str):
        spoken = ""
    spoken = spoken.replace("\r\n", "\n").replace("\r", "\n")
    text = spoken if spoken.strip() else clean_text(raw)
    if not text.strip():
        return jsonify({"error": "Paste some text first."}), 400
    tid = lib_save(raw, spoken)
    return jsonify(text_payload(tid))

@app.route("/api/library")
def api_library():
    return jsonify(lib_list())

@app.route("/api/library/<tid>")
def api_library_open(tid):
    if not os.path.isdir(os.path.join(LIB_DIR, tid)):
        abort(404)
    p = text_payload(tid)
    m = lib_meta_touch(tid, opened=int(time.time()))
    p["pos"] = int(m.get("pos", 0) or 0)
    return jsonify(p)

def lib_meta_touch(tid, **kw):
    """Write "opened" (when it was last opened) or "pos" (the sentence he
    stopped at) into the text's meta.json, so the library can list the
    recently opened first and a text continues where it was left."""
    mf = os.path.join(LIB_DIR, tid, "meta.json")
    try:
        m = json.load(open(mf, encoding="utf-8"))
    except Exception:
        return {}
    m.update(kw)
    try:
        tmp = mf + ".tmp"
        json.dump(m, open(tmp, "w", encoding="utf-8"), ensure_ascii=False)
        os.replace(tmp, mf)
    except Exception:
        pass
    return m

@app.route("/api/library/<tid>/pos", methods=["POST"])
def api_library_pos(tid):
    if not os.path.isdir(os.path.join(LIB_DIR, tid)):
        abort(404)
    data = request.get_json(silent=True) or {}
    try:
        pos = max(0, int(data.get("pos", 0)))
    except Exception:
        pos = 0
    lib_meta_touch(tid, pos=pos)
    return jsonify({"ok": True, "pos": pos})

@app.route("/api/library/<tid>/delete", methods=["POST"])
def api_library_delete(tid):
    lib_delete(tid)
    return jsonify({"ok": True})

@app.route("/api/library/delete_bulk", methods=["POST"])
def api_library_delete_bulk():
    data = request.get_json(force=True, silent=True) or {}
    ids = data.get("ids") or []
    n = 0
    for tid in ids:
        tid = os.path.basename(str(tid))       # block path traversal
        if tid and os.path.isdir(os.path.join(LIB_DIR, tid)):
            lib_delete(tid); n += 1
    return jsonify({"ok": True, "deleted": n})

@app.route("/api/library/delete_all", methods=["POST"])
def api_library_delete_all():
    n = 0
    for m in lib_list():
        lib_delete(m["id"]); n += 1
    return jsonify({"ok": True, "deleted": n})

def _bg_wake_lock():
    # when running detached in the background, hold our own wake lock so the
    # server keeps serving after the foreground launcher releases its lock.
    try:
        subprocess.Popen(["termux-wake-lock"],
                         stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
    except Exception:
        pass


def _pick_port(host, start, span=40):
    """Take the first free port at or above the base one.

    Marko runs many small servers at once, so binding a fixed port means one
    of them silently loses. Test-bind upward instead, then write the winner to
    a portfile so the launcher knows where to point the browser.
    """
    import socket
    probe = host if host not in ("0.0.0.0", "") else ""
    for p in range(start, start + span):
        s = socket.socket(socket.AF_INET, socket.SOCK_STREAM)
        try:
            s.setsockopt(socket.SOL_SOCKET, socket.SO_REUSEADDR, 1)
            s.bind((probe, p))
            s.close()
            return p
        except OSError:
            try:
                s.close()
            except Exception:
                pass
    return start


def _write_port(p):
    try:
        os.makedirs(WEB_DIR, exist_ok=True)
        with open(PORT_FILE, "w", encoding="utf-8") as f:
            f.write(str(p))
    except Exception:
        pass


def _open_page():
    """Open the reader in whatever browser this machine has."""
    url = "http://localhost:%d" % PORT
    if shutil.which("termux-open-url"):     # Chrome first, whatever the default browser (13.9.2026)
        try:
            subprocess.Popen(["termux-open-url", url, "com.android.chrome"],
                             stdout=subprocess.DEVNULL, stderr=subprocess.DEVNULL)
            return True
        except Exception:
            pass
    for cmd in ("termux-open-url", "xdg-open", "open"):
        if shutil.which(cmd):
            try:
                subprocess.Popen([cmd, url],
                                 stdout=subprocess.DEVNULL,
                                 stderr=subprocess.DEVNULL)
                return True
            except Exception:
                pass
    return False


def _app_version():
    """The version lives in index.html and nowhere else. Read it, do not
    repeat it, or the banner and the Help tab drift apart."""
    try:
        with open(os.path.join(STATIC_DIR, "index.html"), encoding="utf-8") as f:
            m = re.search(r'id="appVer">([^<]+)<', f.read())
        if m:
            return m.group(1).strip()
    except Exception:
        pass
    return "unknown"


def _banner():
    """A terminal is a place too, so it gets a proper front page."""
    tty_ok = False
    try:
        import sys as _s
        tty_ok = _s.stdout.isatty()
    except Exception:
        pass

    def c(code, text):
        return ("\033[%sm%s\033[0m" % (code, text)) if tty_ok else text

    # NO 24-BIT COLOUR here either: 256 where the terminal has 256, the
    # basic eight otherwise, nothing when this is not a terminal.
    ncol = 0
    if tty_ok:
        try:
            import curses
            curses.setupterm()
            ncol = curses.tigetnum("colors") or 0
        except Exception:
            ncol = 8
    # Gold for the name, dim for labels, white for values. The same three
    # the launcher and the updater use, because it is one app. No red: red
    # says something is wrong, and a server that started is not wrong.
    if ncol >= 256:
        fire, ember, ash, ink = "1;38;5;222", "38;5;222", "38;5;245", "38;5;252"
    else:
        fire, ember, ash, ink = "1;33", "0;33", "0;37", "0;37"
    art = [
        "   __  __   _     ___ ___   _   ___  ___ ___ ",
        "  |  \\/  | /_\\   | _ \\ __| /_\\ |   \\| __| _ \\",
        "  | |\\/| |/ _ \\  |   / _| / _ \\| |) | _||   /",
        "  |_|  |_/_/ \\_\\ |_|_\\___/_/ \\_\\___/|___|_|_\\",
    ]
    print("")
    for i, line in enumerate(art):
        print(c(fire if i < 2 else ember, line))
    print(c(ash, "        Fire | the Word, the MA ecosystem"))
    print("")
    rows = [("version", _app_version()),
            ("address", "http://localhost:%d" % PORT),
            ("port", "%d  (base %d)" % (PORT, BASE_PORT)),
            ("library", "~/.maread/library")]
    w = max(len(k) for k, _ in rows)
    bar = "   " + "-" * 42
    print(c(ash, bar))
    for k, v in rows:
        print("  " + c(ash, k.ljust(w)) + "  " + c(ink, v))
    print(c(ash, bar))
    print("   " + c(fire, "[Q]") + " " + c(ash, "stop"))
    print("   " + c(fire, "[O]") + " " + c(ash, "open the page"))
    print("   " + c(fire, "[B]") + " " + c(ash, "keep serving in the background"))
    print(c(ash, bar))
    print("")


def _serve_with_keys():
    """Serve Flask in a background thread and watch raw keyboard input.

    q / Q  -> quit the server right away, no Enter needed
    o / O  -> open the reader in the browser, for a tab closed by mistake
    b / B  -> detach and keep serving in the background, freeing the terminal
    Ctrl-C -> quit as well
    """
    import sys, termios, tty, select
    from werkzeug.serving import make_server

    srv = make_server(HOST, PORT, app, threaded=True)
    t = threading.Thread(target=srv.serve_forever, daemon=True)
    t.start()

    fd = sys.stdin.fileno()
    old = termios.tcgetattr(fd)
    quiet = "\033[0;90m"; off = "\033[0m"
    try:
        tty.setcbreak(fd)
        while True:
            r, _, _ = select.select([fd], [], [], 0.3)
            if not r:
                if not t.is_alive():
                    break
                continue
            ch = os.read(fd, 1).decode(errors="ignore")
            if ch in ("q", "Q", "\x03", "\x04"):
                break
            if ch in ("o", "O"):
                if not _open_page():
                    print(f"  {quiet}no browser opener found; visit "
                          f"http://localhost:{PORT}{off}", flush=True)
                continue
            if ch in ("b", "B"):
                termios.tcsetattr(fd, termios.TCSADRAIN, old)
                # release the port, then relaunch a detached copy that keeps
                # serving without reading keys.
                srv.shutdown()
                try:
                    srv.server_close()
                except Exception:
                    pass
                t.join(timeout=3)
                logf = os.path.join(WEB_DIR, "server.log")
                env = dict(os.environ, MA_NO_KEYS="1", MA_BG="1",
                           MAREAD_WEB_PORT=str(PORT))
                try:
                    lf = open(logf, "ab")
                except Exception:
                    lf = subprocess.DEVNULL
                subprocess.Popen(
                    [sys.executable, os.path.abspath(__file__)],
                    stdin=subprocess.DEVNULL, stdout=lf, stderr=lf,
                    start_new_session=True, env=env)
                print(f"  {quiet}MA Reader is now running in the background "
                      f"on http://localhost:{PORT}{off}", flush=True)
                os._exit(0)
    finally:
        try:
            termios.tcsetattr(fd, termios.TCSADRAIN, old)
        except Exception:
            pass
    srv.shutdown()
    try:
        srv.server_close()
    except Exception:
        pass
    os._exit(0)


if __name__ == "__main__":
    import logging
    logging.getLogger("werkzeug").setLevel(logging.ERROR)
    try:
        import werkzeug.serving as _ws
        _ws.show_server_banner = lambda *a, **k: None
    except Exception:
        pass
    try:                      # flask prints its own line too; we have a banner
        import flask.cli as _fc
        _fc.show_server_banner = lambda *a, **k: None
    except Exception:
        pass
    if os.environ.get("MA_BG") == "1":
        _bg_wake_lock()
    else:
        PORT = _pick_port(HOST, BASE_PORT)
    _write_port(PORT)
    interactive = (sys.stdin.isatty()
                   and os.environ.get("MA_NO_KEYS") != "1")
    if interactive:
        _banner()
    if interactive:
        try:
            _serve_with_keys()
        except Exception:
            # if anything about the raw-key path fails, fall back to plain run
            app.run(host=HOST, port=PORT, threaded=True)
    else:
        app.run(host=HOST, port=PORT, threaded=True)
PYEOF
printf '    %s\xe2\x9c\x93%s %sserver.py%s\n' "$GREEN" "$OFF" "$DIM" "$OFF"
prog 55 "the page"
cat > "$APPDIR/static/index.html" << 'HTMLEOF'
<!DOCTYPE html>
<html lang="en">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1, viewport-fit=cover">
<meta name="theme-color" content="#080a10">
<link rel="manifest" href="/manifest.webmanifest">
<meta name="mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-capable" content="yes">
<meta name="apple-mobile-web-app-status-bar-style" content="black-translucent">
<link rel="icon" type="image/svg+xml" href="/static/icon.svg">
<link rel="mask-icon" href="/static/icon.svg" color="#ebcd2d">
<link rel="apple-touch-icon" href="/static/icon.svg">
<title>MA Reader</title>
<style>


/* ---------- themes (Night is the default house look) ---------- */
body[data-theme="night"]{
  --bg:#080a10; --bg2:#0b0e15; --panel:#11141d; --line:#1d2230;
  --text:#cdd0d6; --dim:#7c8294; --faint:#565d6e;
  --page:#080a10; --page-text:#cdd0d6;
  --sent:#ffd93b; --sent-fg:#10120a; --sent-soft:rgba(255,217,59,.34);
  --wordbg:#e23b4e; --wordfg:#ffffff;     /* the word being read, in red */
}
body[data-theme="sepia"]{
  --bg:#efe3cc; --bg2:#ece0c6; --panel:#e6d9bd; --line:#d6c5a1;
  --text:#4a3f2e; --dim:#8a7a5c; --faint:#a99a78;
  --page:#f4ead4; --page-text:#43392a;
  --sent:#e7b53f; --sent-fg:#2a2113; --sent-soft:rgba(231,181,63,.40);
  --wordbg:#c0392b; --wordfg:#ffffff;
}
body[data-theme="day"]{
  --bg:#f6f7fa; --bg2:#eef0f5; --panel:#ffffff; --line:#e1e4ea;
  --text:#1c2026; --dim:#5a616e; --faint:#9aa0ac;
  --page:#ffffff; --page-text:#1b1f25;
  --sent:#ffd93b; --sent-fg:#10120a; --sent-soft:rgba(245,196,0,.30);
  --wordbg:#d62828; --wordfg:#ffffff;
}
:root{
  --screen:#4696e6; --play:#37c878; --tune:#ebcd2d;
  --mode:#be82eb; --act:#f09646; --exit:#e15f5f; --teal:#3fb9c8;
  --read:21px; --col:680px; --read-lh:1.72;
  --read-font:Georgia,"Times New Roman",serif;
}
*{box-sizing:border-box}
html,body{margin:0;height:100%}
body{
  background:var(--bg); color:var(--text);
  font-family:system-ui,-apple-system,"Segoe UI",Roboto,sans-serif;
  -webkit-text-size-adjust:100%;
  display:flex; flex-direction:column; min-height:100%;
  transition:background .25s,color .25s;
}
button{font-family:inherit; cursor:pointer; color:inherit}
.hidden{display:none !important}

/* ---------- top bar ---------- */
header{
  position:sticky; top:0; z-index:20;
  background:var(--bg2); border-bottom:1px solid var(--line);
  padding:calc(10px + env(safe-area-inset-top)) 12px 10px 12px;
}
.appver{position:absolute; top:calc(6px + env(safe-area-inset-top)); right:10px;
  font-size:10px; color:var(--faint); letter-spacing:.04em; opacity:.7}
.brand{display:flex; align-items:center; gap:10px; margin-bottom:8px}
.brand .dot{width:10px;height:10px;border-radius:50%;
  background:var(--play); box-shadow:0 0 10px var(--play)}
.brand b{font-size:15px; letter-spacing:.18em; font-weight:700;
  color:var(--text); text-transform:uppercase}
.brand .sub{font-size:11px; color:var(--faint); letter-spacing:.04em;
  margin-left:auto}

/* the picker is a horizontal strip: one tidy row you swipe through, so any
   number of enabled languages stays out of the way. The right padding keeps
   the last chip clear of the gear button in the corner. */
.voices{display:flex; gap:6px; margin-bottom:8px; flex-wrap:nowrap;
  overflow-x:auto; overflow-y:hidden; padding:1px 46px 3px 1px;
  -webkit-overflow-scrolling:touch; scrollbar-width:none}
.voices::-webkit-scrollbar{display:none}
/* Both engines at once. The strip becomes a column of two strips, each one
   scrolling on its own, so Speechify on top and Edge underneath never fight
   over the same sideways swipe. */
.voices.dual{flex-direction:column; gap:5px; overflow-x:hidden;
  padding-right:1px}
.vrow{display:flex; gap:6px; flex-wrap:nowrap; overflow-x:auto;
  overflow-y:hidden; padding:1px 46px 2px 1px;
  -webkit-overflow-scrolling:touch; scrollbar-width:none}
.vrow::-webkit-scrollbar{display:none}
.voice{flex:0 0 auto; min-width:96px; padding:7px 10px; border-radius:9px;
  border:1px solid var(--line); background:var(--panel);
  color:var(--dim); font-size:12px; line-height:1.15; text-align:center}
.voice b{display:block; color:var(--text); font-size:12.5px; white-space:nowrap}
.voice small{font-size:10px; color:var(--faint); white-space:nowrap}
.voice.on{border-color:var(--screen); background:rgba(70,150,230,.16);
  color:var(--text)}
.voice.on b{color:var(--text)}
.voices-empty{flex:0 0 auto; color:var(--faint); font-size:12px;
  padding:9px 4px; white-space:nowrap}

/* ---------- Languages panel (Settings) ---------- */
.langhint{font-size:11.5px; color:var(--faint); line-height:1.5; margin:2px 0 10px}
.lang-tools{display:flex; gap:8px; margin-bottom:10px}
.lang-tools button{border:1px solid var(--line); background:var(--bg2);
  color:var(--dim); border-radius:9px; padding:6px 12px; font-size:12.5px}
.langlist{display:flex; flex-direction:column; gap:7px}
.langrow{display:flex; align-items:flex-start; gap:11px; padding:10px 12px;
  border:1px solid var(--line); border-radius:11px; background:var(--panel);
  text-align:left; width:100%; color:inherit}
.langrow .box{flex:0 0 auto; width:22px; height:22px; margin-top:1px;
  border-radius:6px; border:1.5px solid var(--faint); background:transparent;
  display:flex; align-items:center; justify-content:center;
  font-size:14px; color:transparent; line-height:1}
.langrow.on{border-color:var(--screen); background:rgba(70,150,230,.12)}
.langrow.on .box{border-color:var(--screen); background:var(--screen);
  color:#fff}
.langrow .meta{flex:1 1 auto; min-width:0}
.langrow .name{font-size:14px; color:var(--text); font-weight:600}
.langrow .name em{font-style:normal; color:var(--dim); font-weight:400;
  font-size:12.5px; margin-left:6px}
.langrow .vv{font-size:11.5px; color:var(--faint); margin-top:2px}
.langrow .usetxt{font-size:11.5px; color:var(--dim); line-height:1.45;
  margin-top:5px}
.langrow .usetxt::before{content:""}

/* ---------- views ---------- */
main{flex:1; display:flex; flex-direction:column; min-height:0}
.view{flex:1; display:flex; flex-direction:column; min-height:0}

/* ---------- home ---------- */
.home{padding:14px 12px 22px}
.home h2{font-size:12px; letter-spacing:.14em; text-transform:uppercase;
  color:var(--faint); margin:2px 0 8px; font-weight:600}
textarea{width:100%; min-height:148px; resize:vertical;
  background:var(--panel); color:var(--text);
  border:1px solid var(--line); border-radius:12px; padding:12px 13px;
  font-size:15px; line-height:1.5; font-family:inherit}
textarea::placeholder{color:var(--faint)}
.home-actions{display:flex; gap:8px; margin-top:10px; align-items:center}
.btn{border:1px solid var(--line); background:var(--panel); color:var(--text);
  padding:11px 16px; border-radius:11px; font-size:14px; font-weight:600}
.btn:active{transform:translateY(1px)}
.btn.primary{border-color:var(--play); background:rgba(55,200,120,.18);
  color:var(--text)}
.btn.ghost{background:transparent; color:var(--dim)}
.hint{font-size:12px; color:var(--faint); margin-left:auto; text-align:right}

.lib{margin-top:22px}
.lib-row{display:flex; align-items:center; gap:10px; padding:11px 12px;
  border:1px solid var(--line); border-radius:11px; background:var(--panel);
  margin-bottom:8px}
.lib-row .meta{flex:1; min-width:0}
.lib-row .meta b{display:block; font-size:14px; color:var(--text);
  white-space:nowrap; overflow:hidden; text-overflow:ellipsis}
.lib-row .meta small{font-size:11px; color:var(--faint)}
.iconbtn{border:1px solid var(--line); background:var(--bg2); border-radius:9px;
  padding:7px 10px; font-size:12px; color:var(--dim); font-weight:600}
.iconbtn.open{color:var(--screen); border-color:rgba(70,150,230,.4)}
.iconbtn.exp{color:var(--act); border-color:rgba(240,150,70,.4)}
.iconbtn.del{color:var(--exit); border-color:rgba(225,95,95,.4)}
.empty{color:var(--faint); font-size:13px; padding:14px 2px}

/* ---------- reader (the page follows the chosen theme) ---------- */
.reader-scroll{flex:1; overflow-y:auto; padding:18px 16px 24px;
  background:var(--page); -webkit-overflow-scrolling:touch;
  transition:background .25s;
  /* ONE FINGER PANS, TWO FINGERS ARE OURS.
     This one word is what makes the pinch possible at all. Without it the
     browser owns any two-finger gesture and magnifies the whole page, and
     asking it to stop later - with preventDefault on the first touchmove -
     is too late: by then Chrome has committed to a scroll and the events
     arrive with cancelable already false. touch-action is the only way to
     say so BEFORE the first finger lands. pan-y, not none, because the
     ordinary one-finger scroll must keep its native feel. */
  touch-action:pan-y}

/* The number two fingers are changing, while they change it. It sits at the
   top, clear of the hand, ignores touches, and leaves on its own. */
.pinch-pill{position:fixed; left:50%; z-index:96; pointer-events:none;
  top:calc(env(safe-area-inset-top, 0px) + 14px);
  transform:translateX(-50%) scale(.96);
  background:var(--panel); border:1px solid var(--line); color:var(--text);
  border-radius:999px; padding:7px 16px; font-size:13px; font-weight:600;
  letter-spacing:.04em; box-shadow:0 4px 18px rgba(0,0,0,.45);
  opacity:0; transition:opacity .16s, transform .16s}
.pinch-pill.on{opacity:1; transform:translateX(-50%) scale(1)}

.reader-title{font-size:12px; letter-spacing:.08em; color:var(--faint);
  text-transform:uppercase; margin:0 0 14px}
.doc{font-family:var(--read-font); font-size:var(--read);
  line-height:var(--read-lh); color:var(--page-text);
  max-width:var(--col); margin:0 auto;
  /* Room after the last word, so the LAST sentence can also travel to the
     top. Without it the document runs out, the scroll clamps, and the
     reading line drifts down the screen for the final few sentences, which
     is precisely the wandering the teleprompter rule exists to stop. The
     space is blank page, not content, and only ever seen at the very end. */
  padding-bottom:78vh}
.sent{padding:1px 2px; border-radius:5px; transition:background .12s,color .12s}
.sent.active{background:var(--sent); color:var(--sent-fg); font-weight:600;
  box-shadow:0 0 0 3px var(--sent)}
.sent.paused{background:var(--sent-soft); color:var(--page-text);
  box-shadow:0 0 0 3px var(--sent-soft)}
.sent .w{border-radius:4px}
/* the single word being read right now, highlighted in red */
body.wordhl .sent.active .w.now,
body.wordhl .sent.paused .w.now{
  background:var(--wordbg); color:var(--wordfg);
  padding:0 2px; margin:0 -2px;
  -webkit-box-decoration-break:clone; box-decoration-break:clone}
.sent:hover{cursor:pointer}
.focus .reader-title{display:none}
.focus .sent:not(.active):not(.paused){opacity:.45}

/* ---------- Markdown in the reader ----------
   Every size is an em, so the reader's own font-size setting still governs
   the page and a heading stays a RATIO of the body text rather than a fixed
   number of pixels that ignores it.

   Colour is deliberately restrained. Body text stays var(--page-text) and
   headings are told apart by size and weight, not by ink, because the
   sentence highlight is a solid yellow block and anything coloured
   underneath it would have to fight it. Links are blue, which is the one
   colour on the page the highlight never uses. */
.doc.md > :first-child{margin-top:0}
.doc.md > :last-child{margin-bottom:0}
.doc.md p{margin:0 0 .7em}
.doc.md h1,.doc.md h2,.doc.md h3,
.doc.md h4,.doc.md h5,.doc.md h6{
  color:var(--page-text); font-weight:700; line-height:1.25;
  margin:1.1em 0 .4em}
.doc.md h1{font-size:1.5em}
.doc.md h2{font-size:1.3em}
.doc.md h3{font-size:1.15em}
.doc.md h4,.doc.md h5,.doc.md h6{font-size:1em; letter-spacing:.03em}
.doc.md strong{font-weight:700}
.doc.md em{font-style:italic}
.doc.md del{opacity:.6}
.doc.md a{color:var(--screen); text-decoration:underline;
  text-underline-offset:.15em}
.doc.md ul,.doc.md ol{margin:0 0 .7em; padding-left:1.4em}
.doc.md li{margin:.15em 0}
.doc.md li > ul,.doc.md li > ol{margin:.15em 0}
.doc.md blockquote{margin:.7em 0; padding:.1em 0 .1em .9em;
  border-left:3px solid var(--line); color:var(--dim)}
.doc.md hr{border:0; border-top:1px solid var(--line); margin:1.1em 0}
.doc.md code{font-family:ui-monospace,"SF Mono",Menlo,Consolas,monospace;
  font-size:.88em; background:var(--panel); border:1px solid var(--line);
  border-radius:4px; padding:.05em .3em}
/* A fenced block scrolls sideways rather than forcing the whole page wide. */
.doc.md pre{margin:.7em 0; padding:.7em .8em; background:var(--panel);
  border:1px solid var(--line); border-radius:8px;
  overflow-x:auto; -webkit-overflow-scrolling:touch;
  touch-action:pan-x pan-y}
.doc.md pre code{background:none; border:0; padding:0; font-size:.85em;
  white-space:pre}
.doc.md img{max-width:100%; height:auto; border-radius:6px}
.doc.md table{border-collapse:collapse; margin:.7em 0; display:block;
  overflow-x:auto; font-size:.92em}
.doc.md th,.doc.md td{border:1px solid var(--line); padding:.3em .55em;
  text-align:left}
.doc.md th{font-weight:700}

/* ---------- the highlight, over the formatting ----------
   A sentence is a RANGE of spans, not one box, so the band is painted on the
   words AND on the spaces between them. Without the gaps lit the sentence
   would read as a row of separate yellow blocks with pale stripes between. */
.doc.md .w,.doc.md .g{padding:1px 0; border-radius:0;
  transition:background .12s,color .12s}
.doc.md .w.lit,.doc.md .g.lit{background:var(--sent); color:var(--sent-fg)}
.doc.md .w.litp,.doc.md .g.litp{background:var(--sent-soft); color:var(--page-text)}
/* Round only the two ends of the band, which are the first and last thing lit
   on each line, so it reads as one ribbon rather than many tiles. */
.doc.md .lit:not(.g) + .g.lit{border-radius:0}
.doc.md .w.lit:first-child,.doc.md .w.litp:first-child{
  border-top-left-radius:5px; border-bottom-left-radius:5px; padding-left:2px}
.doc.md .w.lit:last-child,.doc.md .w.litp:last-child{
  border-top-right-radius:5px; border-bottom-right-radius:5px; padding-right:2px}
/* the single word being spoken, same red as everywhere else */
body.wordhl .doc.md .w.lit.now,
body.wordhl .doc.md .w.litp.now{
  background:var(--wordbg); color:var(--wordfg);
  padding:0 2px; margin:0 -2px;
  -webkit-box-decoration-break:clone; box-decoration-break:clone}
/* THE COLOURS MUST NOT FIGHT THE FORMATTING. A link is blue and the band is
   yellow, and blue on yellow is unreadable, so a lit word takes the band's
   ink whatever its element wanted. The underline is moved onto the word span
   itself so it follows that colour instead of staying blue underneath. */
.doc.md a{text-decoration:none}
.doc.md a .w{text-decoration:underline; text-underline-offset:.15em}
/* An inline code chip has its own background and border; under the band they
   would box the highlight in. :has is a nicety - where it is missing the
   chip simply keeps its frame, which is untidy but perfectly readable. */
.doc.md code:has(.w.lit),.doc.md code:has(.w.litp){
  background:none; border-color:transparent}
.doc.md pre:has(.w.lit),.doc.md pre:has(.w.litp){border-color:var(--sent)}
/* Focus mode dims what is not being read, the same as it does for plain text */
.focus .doc.md .w:not(.lit):not(.litp),
.focus .doc.md .g:not(.lit):not(.litp){opacity:.45}

/* ---------- TEXT mode: plain white, no formatting at all ----------
   Not "formatting with the colours off": every heading back to body size,
   every chip, border, rule and underline gone, one ink. */
body.mode-text .doc.md,
body.mode-text .doc.md *{background:none !important; color:#fff !important;
  border-color:transparent !important; box-shadow:none !important;
  font-size:inherit !important; font-weight:400 !important;
  font-style:normal !important; text-decoration:none !important;
  opacity:1 !important}
body.mode-text .doc.md hr{border-top:1px solid #444 !important}
body.mode-text .doc.md img{display:none}

/* ---------- EDIT mode edits the MARKDOWN SOURCE ----------
   Not the rendered HTML. Editing the rendering would silently throw the
   formatting away the moment it was committed, because what came back out of
   the page would be flat text with the markers already consumed. */
.md-edit{display:none; width:100%; min-height:60vh; box-sizing:border-box;
  background:var(--page); color:var(--page-text); border:1px solid var(--line);
  border-radius:8px; padding:10px 12px; resize:none; outline:none;
  font-family:ui-monospace,"SF Mono",Menlo,Consolas,monospace;
  font-size:calc(var(--read) * .8); line-height:1.55;
  caret-color:var(--tune); -webkit-text-size-adjust:100%}
body.mode-edit .md-edit.on{display:block}
body.mode-edit .md-edit.on ~ .doc,
body.mode-edit .doc.mdhidden{display:none}

/* ---------- transport / controls ---------- */
.controls{border-top:1px solid var(--line); background:var(--bg2);
  padding:10px 12px calc(10px + env(safe-area-inset-bottom))}
.progress{display:flex; align-items:center; gap:10px; margin-bottom:9px}
.bar{flex:1; height:5px; border-radius:3px; background:var(--line); overflow:hidden}
.bar > i{display:block; height:100%; width:0;
  background:linear-gradient(90deg,var(--teal),var(--play))}
/* The counter is a button now. It says how far in you are and how long is
   left, and pressing it clears the session and puts the time back to zero.
   That is what replaced the small cross in the corner: a wide target that
   says what it does, instead of a tiny one that looked like danger. */
.counter{font-size:12px; color:var(--dim); min-width:108px; text-align:right;
  font-variant-numeric:tabular-nums; border:1px solid transparent;
  background:transparent; border-radius:9px; padding:5px 8px; line-height:1.2}
.counter b{color:var(--text); font-weight:600; margin-left:5px}
.counter:active{border-color:var(--line); color:var(--text)}

/* An empty paste box is a paste button the size of the screen. When there is
   text in it, it goes back to being an ordinary box. */
#pasteBox.port{border-style:dashed; border-color:var(--tune);
  background:color-mix(in srgb, var(--tune) 6%, var(--panel)); cursor:copy}

.transport{display:flex; align-items:center; justify-content:center; gap:7px}
.tbtn{border:1px solid var(--line); background:var(--panel); border-radius:12px;
  width:48px; height:46px; font-size:17px; display:flex; align-items:center;
  justify-content:center; color:var(--text)}
.tbtn.play{width:70px; border-color:var(--play); background:rgba(55,200,120,.18);
  font-size:20px}
.tbtn.on{border-color:var(--play); background:rgba(55,200,120,.18)}
.tbtn.aa{font-family:Georgia,serif; font-weight:700; font-size:18px}
.tbtn:active{transform:translateY(1px)}

.tune{display:flex; gap:8px; margin-top:9px; flex-wrap:wrap; justify-content:center}
.stepper{display:flex; align-items:center; gap:2px; border:1px solid var(--line);
  border-radius:10px; background:var(--panel); padding:2px; flex:1 1 132px;
  min-width:118px}
.stepper > span{flex:1; text-align:center; font-size:12px; color:var(--dim);
  font-variant-numeric:tabular-nums}
.stepper > span b{color:var(--text); font-weight:600}
.stepper button{width:34px; height:32px; border:none; background:transparent;
  color:var(--tune); font-size:16px; border-radius:8px; font-weight:700}
.stepper button:active{background:var(--line)}
.stepper.size button{color:var(--act)}
.stepper.size .a-sm{font-size:12px} .stepper.size .a-lg{font-size:18px}
.volwrap{flex:1 1 100%; display:flex; align-items:center; gap:9px;
  border:1px solid var(--line); border-radius:10px; background:var(--panel);
  padding:7px 11px}
.volwrap label{font-size:12px; color:var(--dim); min-width:46px}
.volwrap input[type=range]{flex:1; accent-color:var(--tune)}
.volwrap .pct{font-size:12px; color:var(--text); min-width:40px; text-align:right;
  font-variant-numeric:tabular-nums}

.toggles{display:flex; gap:8px; margin-top:9px; justify-content:center}
.toggle{flex:1; border:1px solid var(--line); background:var(--panel);
  border-radius:10px; padding:8px 6px; font-size:12px; color:var(--dim);
  text-align:center; font-weight:600}
.toggle.on{border-color:var(--mode); background:rgba(190,130,235,.16);
  color:var(--text)}

.status{display:none}

/* ---------- reading-settings sheet (the "Aa" panel) ---------- */
.backdrop{position:fixed; inset:0; background:rgba(0,0,0,.5); z-index:40;
  opacity:0; pointer-events:none; transition:opacity .2s}
.backdrop.show{opacity:1; pointer-events:auto}
.sheet{position:fixed; left:0; right:0; bottom:0; z-index:45;
  background:var(--bg2); border-top:1px solid var(--line);
  border-radius:18px 18px 0 0; padding:14px 16px calc(18px + env(safe-area-inset-bottom));
  transform:translateY(110%); transition:transform .26s cubic-bezier(.2,.7,.2,1);
  box-shadow:0 -10px 40px rgba(0,0,0,.45); max-height:82vh; overflow-y:auto}
.sheet.show{transform:translateY(0)}
.sheet .grab{width:38px; height:4px; border-radius:2px; background:var(--line);
  margin:2px auto 14px}
/* Every group is a card with its own tint and a coloured edge, so scrolling
   the sheet you find the block you want by colour before you have read a word
   of it. The tint is a flat wash laid over the panel colour rather than a
   blend function, so it behaves the same on old Android webviews and in all
   three themes. */
.sheet .group{margin-bottom:14px; padding:13px 13px 15px;
  border:1px solid var(--line); border-left:3px solid var(--gc,var(--line));
  border-radius:14px; background:var(--panel)}
.sheet h3{margin:0 0 11px; font-size:11px; letter-spacing:.14em;
  text-transform:uppercase; color:var(--gc,var(--faint)); font-weight:700;
  display:flex; align-items:center; gap:9px}
.sheet h3::after{content:""; flex:1; height:1px; background:var(--line)}
.group.g-play{--gc:var(--play);
  background:linear-gradient(rgba(55,200,120,.07),rgba(55,200,120,.07)),var(--panel)}
.group.g-text{--gc:var(--act);
  background:linear-gradient(rgba(240,150,70,.07),rgba(240,150,70,.07)),var(--panel)}
.group.g-colour{--gc:var(--mode);
  background:linear-gradient(rgba(190,130,235,.07),rgba(190,130,235,.07)),var(--panel)}
.group.g-voice{--gc:var(--screen);
  background:linear-gradient(rgba(70,150,230,.07),rgba(70,150,230,.07)),var(--panel)}
.keylist{display:flex; flex-direction:column; gap:6px; margin-top:4px}
.keyrow{display:flex; align-items:center; gap:8px; padding:8px 10px;
  border:1px solid var(--line); border-radius:10px; background:var(--panel)}
.keyrow .kp{flex:0 0 auto; font-size:9px; letter-spacing:.08em;
  text-transform:uppercase; color:var(--faint); min-width:62px}
.keyrow .km{flex:0 0 auto; font-family:ui-monospace,monospace; font-size:11px;
  color:var(--text)}
.keyrow .kl{flex:1; min-width:0; font-size:11px; color:var(--faint);
  overflow:hidden; text-overflow:ellipsis; white-space:nowrap}
.keyrow .ks{flex:0 0 auto; font-size:9px; letter-spacing:.06em;
  text-transform:uppercase; color:var(--good)}
.keyrow.dead{opacity:.55}
.keyrow.dead .ks{color:var(--bad)}
.keyrow .kn{flex:0 0 auto; font-size:10px; color:var(--faint); min-width:16px}
.group.g-adv{--gc:var(--teal);
  background:linear-gradient(rgba(63,185,200,.06),rgba(63,185,200,.06)),var(--panel)}
/* inside a card the rows sit on the sheet colour, one step back from the card,
   so a row still reads as a row and not as part of the tint */
.sheet .group .rowctl,
.sheet .group .langrow,
.sheet .group .exp,
.sheet .group .keybox,
.sheet .group .gem-usage,
.sheet .group .chip{background:var(--bg2)}
.sheet .group .chip.on{background:rgba(70,150,230,.16)}
.sheet .group .chip.theme-day{background:#ffffff}
.sheet .group .chip.theme-sepia{background:#f4ead4}
.sheet .group .chip.theme-night{background:#0c0f16}
.sheet .group > .wsub:first-of-type{margin-top:0}
.chips{display:flex; gap:8px; flex-wrap:wrap}
/* word highlight colour + intensity pickers */
.wcolor{margin-top:12px}
.wsub{font-size:11px; color:var(--dim); letter-spacing:.06em;
  text-transform:uppercase; margin:12px 0 7px}
.wsub:first-child{margin-top:0}
.rgbrow{display:flex; align-items:center; gap:10px}
.rgbsw{flex:0 0 auto; width:30px; height:30px; border-radius:7px;
  border:1px solid var(--line)}
.rgbrow label{display:flex; align-items:center; gap:5px; font-size:12px;
  color:var(--dim)}
.rgbrow input{width:58px; padding:8px 6px; border-radius:8px;
  border:1px solid var(--line); background:var(--bg2); color:var(--text);
  font-size:15px; text-align:center; -moz-appearance:textfield}
.rgbrow input::-webkit-outer-spin-button,
.rgbrow input::-webkit-inner-spin-button{-webkit-appearance:none; margin:0}
.rgbauto{margin-left:2px; border:1px solid var(--line); background:var(--bg2);
  color:var(--dim); border-radius:8px; padding:7px 12px; font-size:12.5px}
.rgbauto.on{color:var(--text); border-color:var(--screen)}
.wprev{margin-top:16px; font-size:13px; color:var(--dim)}
.docprev{display:block; margin-top:6px; font-size:15px; color:var(--page-text)}
.sentprev{background:var(--sent); color:var(--sent-fg); padding:2px 6px;
  border-radius:6px}
.wprevword{background:var(--wordbg); color:var(--wordfg); padding:1px 4px;
  border-radius:4px; -webkit-box-decoration-break:clone;
  box-decoration-break:clone}
.chip{flex:1 1 0; min-width:64px; border:1px solid var(--line);
  background:var(--panel); color:var(--dim); border-radius:11px;
  padding:11px 8px; font-size:13px; font-weight:600; text-align:center}
.chip.on{border-color:var(--screen); background:rgba(70,150,230,.16);
  color:var(--text)}
.chip.f-serif{font-family:Georgia,"Times New Roman",serif}
.chip.f-sans{font-family:system-ui,sans-serif}
.chip.f-book{font-family:"Iowan Old Style","Palatino Linotype",Palatino,Georgia,serif}
.chip.f-mono{font-family:ui-monospace,"DejaVu Sans Mono",Menlo,Consolas,monospace}
.chip.theme-day{background:#ffffff;color:#1c2026;border-color:#d8dbe2}
.chip.theme-sepia{background:#f4ead4;color:#43392a;border-color:#d6c5a1}
.chip.theme-night{background:#0c0f16;color:#cdd0d6;border-color:#272d3b}
.chip.theme-day.on,.chip.theme-sepia.on,.chip.theme-night.on{
  outline:2px solid var(--screen); outline-offset:1px}
/* ---------- v9: multi-select + delete-all toolbar for the lists ---------- */
.listbar{display:flex; gap:8px; align-items:center; margin:0 0 10px;
  flex-wrap:wrap}
.minibtn{border:1px solid var(--line); background:var(--panel); color:var(--dim);
  padding:8px 12px; border-radius:9px; font-size:12.5px; font-weight:600}
.minibtn:active{transform:translateY(1px)}
.minibtn.on{color:var(--text); border-color:var(--screen);
  background:rgba(70,150,230,.16)}
.minibtn.danger{color:var(--exit); border-color:rgba(225,95,95,.4)}
.minibtn.hidden{display:none !important}
.selcount{margin-left:auto; font-size:12px; color:var(--faint);
  font-variant-numeric:tabular-nums}
.selbox{width:24px; height:24px; flex:0 0 auto; border-radius:7px;
  border:2px solid var(--line); display:none; align-items:center;
  justify-content:center; color:#fff; font-size:15px; font-weight:800}
#libList.selecting .selbox, #offList.selecting .selbox{display:flex}
.selbox.sel{background:var(--screen); border-color:var(--screen)}
/* in select mode the per-row action buttons step aside; the whole row toggles */
#libList.selecting .iconbtn, #offList.selecting .iconbtn{display:none}
#libList.selecting .lib-row, #offList.selecting .off-row{cursor:pointer}
.rowctl{display:flex; align-items:center; gap:10px;
  border:1px solid var(--line); background:var(--panel); border-radius:11px;
  padding:6px 8px}
.rowctl .lab{flex:1; font-size:13px; color:var(--text)}
.rowctl button{width:42px; height:38px; border:1px solid var(--line);
  background:var(--bg2); border-radius:9px; color:var(--act); font-weight:700;
  font-size:16px}
.rowctl .val{min-width:30px; text-align:center; font-size:13px; color:var(--text);
  font-variant-numeric:tabular-nums}
.rowctl .a-sm{font-size:13px} .rowctl .a-lg{font-size:19px}
.exp{display:flex; align-items:flex-start; gap:12px; border:1px solid var(--line);
  background:var(--panel); border-radius:11px; padding:12px 12px}
.exp .check{width:26px; height:26px; flex:0 0 auto; border-radius:7px;
  border:2px solid var(--line); display:flex; align-items:center;
  justify-content:center; color:transparent; font-size:16px; font-weight:800}
.exp.on .check{background:var(--wordbg); border-color:var(--wordbg); color:#fff}
.exp .txt b{display:block; font-size:13px; color:var(--text)}
.exp .txt small{font-size:11.5px; color:var(--faint); line-height:1.4}
.exp .tag{font-size:9.5px; letter-spacing:.1em; color:var(--act);
  border:1px solid var(--act); border-radius:5px; padding:1px 5px; margin-left:6px;
  vertical-align:middle; text-transform:uppercase}
.synctop{display:flex; justify-content:space-between; align-items:center;
  margin:14px 2px 4px; font-size:13px; color:var(--text)}
.synctop em{font-style:normal; color:var(--faint); font-size:11px;
  letter-spacing:.04em}
.synctop .val{color:var(--act); font-variant-numeric:tabular-nums}
#syncRange{width:100%; accent-color:var(--act)}
.syncends{display:flex; justify-content:space-between; font-size:11px;
  color:var(--faint); margin-top:2px}
/* One X and nothing else. The version sits in the corner beside it, so it
   costs no row of its own. */
/* The head carries three things now: the two toggles on the left, the X in
   the middle, and the version in the corner. The X stays centred because it
   is the thing a thumb reaches for blind. */
.headtogs{position:absolute; left:16px; top:50%; transform:translateY(-50%);
  display:flex; gap:6px}
.htog{border:1px solid var(--line); background:var(--panel);
  color:var(--text); border-radius:11px; padding:9px 11px;
  font-size:11px; font-weight:700; letter-spacing:.06em; line-height:1}
.htog.sp{border-color:var(--tune);
  background:color-mix(in srgb, var(--tune) 16%, var(--panel))}
.htog.auto b{font-size:10px}
.sheet-head{position:sticky; top:0; z-index:6; background:var(--bg2);
  display:flex; align-items:center; justify-content:center;
  margin:0 -16px 12px; padding:2px 16px 10px; border-bottom:1px solid var(--line)}
.sheet-ver{position:absolute; right:70px; top:50%; transform:translateY(-60%);
  font-size:11px; color:var(--faint); letter-spacing:.02em}
/* One X, in the middle, pinned to the top of the sheet. It does not scroll
   away and it says nothing, because there is nothing to say. */
/* The X sat in the middle, where the dashboard now is, and the floater
   switches covered it. It goes to the far right, which is also where a
   thumb expects a close button, and the dashboard gets the whole left. */
.sheet-x{position:absolute; right:14px; top:50%; transform:translateY(-50%);
  width:46px; height:46px; margin:0; padding:0;
  border:1px solid var(--line); background:var(--panel); color:var(--dim);
  border-radius:50%; font-size:19px; line-height:1;
  display:flex; align-items:center; justify-content:center}
.sheet-x:active{color:var(--text); border-color:var(--tune)}

.toast{position:fixed; left:50%; bottom:calc(18px + env(safe-area-inset-bottom));
  transform:translateX(-50%); background:var(--panel); color:var(--text);
  border:1px solid var(--line); border-radius:10px; padding:10px 16px;
  font-size:13px; z-index:60; box-shadow:0 6px 24px rgba(0,0,0,.5);
  max-width:90%; opacity:0; transition:opacity .2s; pointer-events:none}
.toast.show{opacity:1}

/* ---------- v2: tabs, offline reader, help ---------- */
.topbar{display:flex; align-items:center; gap:6px; margin-bottom:8px}
nav.tabs{display:flex; gap:6px; flex:1}
.tab{border:1px solid var(--line); background:var(--panel); color:var(--dim);
  border-radius:11px; padding:7px 13px; font-size:14px; font-weight:600}
.tab.on{color:var(--text); border-color:var(--screen);
  background:rgba(70,150,230,.14)}
body:not(.inreader):not(.onhome) .voices{display:none}
.sub{color:var(--dim); font-size:13.5px; line-height:1.5; margin:-2px 0 12px}
.searchbox{width:100%; box-sizing:border-box; border:1px solid var(--line);
  background:var(--panel); color:var(--text); border-radius:11px;
  padding:11px 14px; font-size:15px; margin-bottom:12px}
.off-row{display:flex; align-items:center; gap:10px; border:1px solid var(--line);
  background:var(--panel); border-radius:12px; padding:12px; margin-bottom:10px}
.off-row .ometa{flex:1; min-width:0}
.off-row .ometa b{display:block; font-size:15px; white-space:nowrap;
  overflow:hidden; text-overflow:ellipsis}
.off-row .ometa small{color:var(--faint); font-size:12px}
.off-row .osum{color:var(--dim); font-size:12.5px; margin-top:3px;
  display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden}
.off-row.pending{opacity:.55}
.seek{flex:1; accent-color:var(--play)}
.help h3{margin:18px 0 6px; font-size:16px; color:var(--text)}
.help p{color:var(--dim); font-size:14px; line-height:1.62; margin:6px 0}
.help code{background:var(--panel); border:1px solid var(--line);
  border-radius:6px; padding:1px 6px; font-size:13px; color:var(--text)}
.help .lead{color:var(--text)}
.keybox{border:1px solid var(--line); background:var(--panel);
  border-radius:11px; padding:12px}
.keyhead{font-weight:600; display:flex; justify-content:space-between;
  align-items:center; gap:8px}
.keystate{font-size:12px; color:var(--faint)}
.keystate.ok{color:#39d98a}
.keybtn{display:inline-block; margin-top:10px; margin-right:8px;
  border:1px solid var(--line); background:var(--bg2); color:var(--text);
  border-radius:10px; padding:8px 14px; font-size:14px; cursor:pointer}
.keybtn.ghost{color:var(--dim)}
.keyerr{color:#ff6b6b; font-size:13px; margin-top:9px; min-height:1px}
.lib-row .lsum{color:var(--dim); font-size:12px; margin-top:2px;
  display:-webkit-box; -webkit-line-clamp:2; -webkit-box-orient:vertical; overflow:hidden}

/* ---------- v3: bottom player, corner gear, spend readout ---------- */
.off-gear{position:absolute; top:10px; right:12px; z-index:6; width:42px;
  height:42px; border-radius:50%; border:1px solid var(--line);
  background:var(--panel); color:var(--text); font-size:19px; line-height:1}
.off-controls{padding-bottom:16px}
/* v3: three controls, not two. The two pauses live together on the left
   because they are the same idea at two scales - silence between words and
   silence between sentences - and the hand learns them as a pair. Speed sits
   alone on the right. Play stays in the middle, where it always was. */
.yt-bar{display:flex; align-items:center; justify-content:center; gap:2px;
  margin-top:4px}
.ytgroup{display:flex; align-items:center; gap:2px}
/* a hairline between the two pauses, so the pair reads as two controls and
   not one wide smear of buttons */
.ytgroup .ytstep + .ytstep{border-left:1px solid var(--line); padding-left:3px;
  margin-left:1px}
/* Named ytstep, not stepper: an older dead .stepper rule is still in this
   sheet and would drop a panel border round these. */
.ytstep{display:flex; align-items:center; gap:0}
.yt-mini{width:27px; height:46px; border:none; background:transparent;
  color:var(--dim); font-size:20px; line-height:1; padding:0}
.yt-mini:active{color:var(--text)}
/* the number is a button too: tap it to send that control back to its
   resting value, 1.00 for speed and 0.00 for the word gap */
.yt-num{min-width:39px; display:flex; flex-direction:column; align-items:center;
  line-height:1.1; border:none; background:transparent; padding:2px 0}
.yt-num:active b{color:var(--tune)}
.yt-num b{font-size:13.5px; font-weight:600; color:var(--text);
  font-variant-numeric:tabular-nums}
.yt-num i{font-size:7.5px; font-style:normal; letter-spacing:.06em;
  text-transform:uppercase; color:var(--faint); margin-top:3px}
/* play/pause: brightest, flat, no circle or coloured fill */
.yt-dl{flex:0 0 auto; width:44px; height:44px; padding:0; border-radius:50%;
  border:1px solid var(--line); background:transparent; color:var(--dim)}
.yt-dl svg{width:21px; height:21px; display:block; margin:0 auto}
.yt-dl:active{border-color:var(--tune); color:var(--tune)}
.yt-dl.busy{color:var(--tune); border-color:var(--tune); opacity:.7}
.yt-dl[disabled]{opacity:.3}
.yt-play{width:52px; height:52px; border:none; background:transparent;
  color:var(--text); display:flex; align-items:center; justify-content:center;
  padding:0; margin:0 2px}
.yt-play svg{width:38px; height:38px; display:block}
.yt-play:active{opacity:.55}
/* previous/next: filled, a step softer than the play */
.yt-skip{width:46px; height:46px; border:none; background:transparent;
  color:var(--text); opacity:.85; display:flex; align-items:center;
  justify-content:center; padding:0}
.yt-skip svg{width:25px; height:25px; display:block}
.yt-skip:active{opacity:.5}
/* outer controls (full screen, last): dimmer, flat, like shuffle/repeat */
.yt-side{min-width:44px; height:50px; padding:0 6px; border:none;
  background:transparent; color:var(--dim); font-size:18px; line-height:1}
.yt-side.fs{font-size:20px}
.yt-side.on{color:var(--text)}
.gem-usage{border:1px solid var(--line); background:var(--panel);
  border-radius:11px; padding:11px; margin-top:12px; font-size:13px; color:var(--dim)}
.gem-usage b{color:var(--text)}
.gem-usage .note{margin-top:6px; font-size:11.5px; color:var(--faint); line-height:1.5}
.gem-reset{margin-top:8px; border:1px solid var(--line); background:var(--bg2);
  color:var(--dim); border-radius:9px; padding:6px 12px; font-size:12.5px}
.timing-help{font-size:11.5px; color:var(--faint); line-height:1.5; margin-top:8px}

/* ---------- v4: global gear, player jump, fullscreen, paste ---------- */
/* gear is a plain icon now, no circle around it */
.gear-corner{position:absolute; top:calc(6px + env(safe-area-inset-top));
  right:10px; z-index:30; width:34px; height:34px; border:none;
  background:transparent; color:var(--dim); font-size:22px; line-height:1;
  padding:0}
.gear-corner:active{color:var(--text)}
/* the X reset: a bare icon in the tab row, no circle */
.tab-x{border:none; background:transparent; color:var(--dim); font-size:19px;
  line-height:1; padding:6px 8px; margin-left:2px}
.tab-x:active{color:var(--text)}
/* with zero languages the voice strip is gone, so the gear drops onto the tab
   row line; reserve room on the right so tabs never slide under it */
body.novoice nav.tabs{padding-right:40px}
/* The tab row can go, leaving only the gear. Nothing else is lost: the reader
   is where the app already is, and the gear brings the row back. */
body.notabs .topbar{display:none !important}
/* The floating P has no business sitting on top of Settings. It would cover
   the panel and, now that a tap outside closes the sheet, a stray press of it
   would both close Settings and paste. */
body.sheetopen .floatp{display:none !important}
/* The strip switched off by hand. Same result as having no voices at all,
   so it borrows the same rule and gives the reader back that whole band. */
body.nobar .voices{display:none !important}
body.nobar nav.tabs{padding-right:40px}
.tab.player{color:var(--play); border-color:var(--play); display:none}
body.hassession .tab.player{display:block}
.paste-top{display:flex; gap:8px; margin-bottom:8px}
.pastebtn{border:1px solid var(--line); background:var(--panel); color:var(--text);
  border-radius:11px; padding:9px 16px; font-size:14.5px; font-weight:600}
.fs-btn{position:sticky; top:0; z-index:5; float:left; width:40px; height:40px;
  margin:0 8px 4px 0; border-radius:50%; border:1px solid var(--line);
  background:var(--panel); color:var(--text); font-size:17px; line-height:1;
  opacity:1; transition:opacity .25s; }
.fs-btn.faded{opacity:0; pointer-events:none}
/* ---------- the two engines ----------
   Settings used to be one long column with every knob in it. Two engines
   would have made that twice as long, so instead there are two buttons at the
   top and the cards below them are filtered: a card marked for one engine is
   simply not there while the other is chosen. Anything unmarked - speed, the
   pauses, the text, the colours - belongs to both and always shows. */
.engtabs{display:flex; gap:8px; margin:2px 0 14px; align-items:stretch}
/* The language button is an engtab like the others, but it names a state
   rather than a destination, so it is always lit. */
#langBtn{min-width:52px}
#langBtn.on b{letter-spacing:.06em}
.engtab{flex:1; border:1px solid var(--line); background:var(--panel);
  color:var(--dim); border-radius:13px; padding:11px 8px 9px; text-align:center;
  line-height:1.25}
.engtab b{display:block; font-size:15px; font-weight:700}
.engtab small{display:block; font-size:10.5px; color:var(--faint);
  margin-top:3px; letter-spacing:.02em}
.engtab.on{color:var(--text); border-color:var(--tune);
  background:color-mix(in srgb, var(--tune) 12%, var(--panel))}
.engtab.on small{color:var(--dim)}
/* One row per voice: a radio, a name, a detail line, and a play button that
   speaks the voice's own name. Nothing to page through, nothing to hunt. */
.radios{display:flex; flex-direction:column; margin:2px 0 14px}
.rrow{display:flex; align-items:center; gap:12px; padding:12px 4px;
  border:none; background:none; width:100%; text-align:left;
  border-bottom:1px solid color-mix(in srgb, var(--line) 55%, transparent)}
.rrow:last-child{border-bottom:none}
.rdot{flex:0 0 auto; width:22px; height:22px; border-radius:50%;
  border:2px solid var(--faint); position:relative}
.rrow.on .rdot{border-color:var(--tune)}
.rrow.on .rdot::after{content:""; position:absolute; inset:4px;
  border-radius:50%; background:var(--tune)}
.rtxt{flex:1; min-width:0}
.rtxt b{display:block; font-size:15px; color:var(--text); font-weight:600}
.rtxt small{display:block; font-size:11.5px; color:var(--faint); margin-top:3px}
.rplay{flex:0 0 auto; width:40px; height:40px; padding:0; border-radius:50%;
  border:1px solid var(--line); background:transparent; color:var(--tune);
  font-size:13px; line-height:1}
.crogrid{display:flex; flex-direction:column; gap:8px; margin:2px 0 6px}
.crorow{display:flex; align-items:center; gap:10px; padding:10px 12px;
  border:1px solid var(--line); border-radius:12px; background:var(--panel)}
.crorow.on{box-shadow:0 0 0 2px var(--tune);
  background:color-mix(in srgb, var(--tune) 12%, var(--panel))}
.crorow .cropick{flex:1; min-width:0; text-align:left; background:none;
  border:none; padding:0; color:inherit}
.crorow .cropick b{display:block; font-size:14px; color:var(--text);
  font-weight:600}
.crorow .cropick small{display:block; font-size:10.5px; color:var(--faint);
  margin-top:2px}
.crorow .croplay{flex:0 0 auto; width:38px; height:38px; padding:0;
  border:1px solid var(--line); border-radius:50%; background:transparent;
  color:var(--tune); font-size:14px; line-height:1}
.crorow .croplay:active{border-color:var(--tune)}
.accrow{display:flex; gap:8px; margin-bottom:12px}
.accbtn{flex:1; border:1px solid var(--line); background:var(--panel);
  color:var(--dim); border-radius:11px; padding:10px 8px; font-size:14px;
  font-weight:600}
.accbtn.on{color:var(--text); border-color:var(--tune);
  background:color-mix(in srgb, var(--tune) 12%, var(--panel))}
/* Sex is read by colour before a name is read at all: deep pink for the
   women, deep blue for the men. The colour IS the frame. No stripe, no extra
   element, nothing added to the box that was already there, because the
   border was sitting there doing nothing anyway.

   Selection is then shown by the gold tint inside plus a gold ring drawn
   outside the frame, so the two meanings sit one within the other rather
   than fighting over the same edge. */
:root{--femme:#8E3358; --homme:#274C7C}
.spgrid{display:grid; grid-template-columns:1fr 1fr; gap:7px; margin:10px 0 4px}
.spcell{border:2px solid var(--line); background:var(--panel);
  border-radius:11px; padding:9px 10px; text-align:left; line-height:1.3}
.spcell.f{border-color:var(--femme)}
.spcell.m{border-color:var(--homme)}
.spcell b{display:block; font-size:14px; color:var(--text); font-weight:600}
.spcell small{display:block; font-size:10.5px; color:var(--faint); margin-top:2px}
.spcell.on{background:color-mix(in srgb, var(--tune) 12%, var(--panel));
  box-shadow:0 0 0 2px var(--tune)}
/* Two things in one cell, with their own hit areas: the box on the left says
   whether this voice appears on top, the rest of the cell chooses it and
   plays it. */
.spcell{display:flex; align-items:center; gap:10px}
.spbox{flex:0 0 auto; width:26px; height:26px; border-radius:7px;
  border:2px solid var(--line); background:transparent; color:var(--tune);
  display:flex; align-items:center; justify-content:center; font-size:16px;
  line-height:1; padding:0}
.spbox.ticked{border-color:var(--tune);
  background:color-mix(in srgb, var(--tune) 18%, transparent)}
.spname{flex:1; min-width:0; text-align:left; background:transparent;
  border:none; padding:0; color:inherit}
.spname b{display:block; font-size:14px; color:var(--text); font-weight:600;
  white-space:nowrap; overflow:hidden; text-overflow:ellipsis}
.spname small{display:block; font-size:10.5px; color:var(--faint); margin-top:2px}
/* the same frame on the four buttons at the top of the reader */
.voice.f{border-color:var(--femme)}
.voice.m{border-color:var(--homme)}
.voice.on.f, .voice.on.m{box-shadow:0 0 0 2px var(--tune)}
/* paging: two arrows with the count between them, then a row of numbers */
.setbar{display:flex; align-items:center; gap:8px; margin:10px 0 8px}
.setarrow{flex:0 0 auto; width:52px; height:40px; border:1px solid var(--line);
  background:var(--panel); color:var(--text); border-radius:11px; font-size:19px;
  line-height:1; padding:0}
.setarrow:disabled{color:var(--faint); opacity:.4}
.setarrow:active:not(:disabled){border-color:var(--tune)}
.setcount{flex:1; text-align:center; font-size:13.5px; color:var(--dim);
  font-variant-numeric:tabular-nums}
.setcount b{color:var(--text); font-weight:600}
.setnums{display:flex; flex-wrap:wrap; gap:6px; margin-bottom:4px}
.setnum{min-width:34px; height:34px; border:1px solid var(--line);
  background:var(--panel); color:var(--dim); border-radius:9px; font-size:13px;
  padding:0 6px; font-variant-numeric:tabular-nums}
.setnum.on{color:var(--text); border-color:var(--tune);
  background:color-mix(in srgb, var(--tune) 14%, var(--panel))}
.setnum:active{color:var(--text)}
.setlegend{display:flex; gap:14px; font-size:11px; color:var(--faint);
  margin:2px 0 10px; align-items:center}
/* the first row: two switches and the sentence pause, sharing the width */
.toprow{display:flex; flex-wrap:wrap; gap:8px; align-items:center}
.toprow .chip{flex:1 1 auto}
.setstep{flex:0 0 auto; border:1px solid var(--line); border-radius:12px;
  padding:0 2px; background:var(--panel)}
/* The three modes, in the space the two pauses used to take. Same small
   uppercase lettering as the labels under the steppers, because they sit in
   the same row and should read as the same kind of thing. */
.modes{gap:2px}
.modebtn{border:none; background:transparent; color:var(--faint);
  font-size:8.5px; letter-spacing:.09em; text-transform:uppercase;
  padding:10px 9px; line-height:1; border-radius:8px}
.modebtn.on{color:var(--text); font-weight:700}
.modebtn:active{color:var(--dim)}
/* TEXT mode: nothing but the words. No sentence tinting, no word marker, no
   colour at all, so it can simply be read with the eye. */
body.mode-text .sent, body.mode-text .sent *{background:none !important;
  color:#fff !important; box-shadow:none !important; border-radius:0 !important}
body.mode-text .doc, body.mode-text #offDoc{color:#fff; padding-bottom:78vh}
/* EDIT mode: the text becomes a real editable field. */
body.mode-edit .reader-scroll .doc{outline:none; caret-color:var(--tune);
  -webkit-user-select:text; user-select:text; white-space:pre-wrap}
body.mode-edit .sent, body.mode-edit .sent *{background:none !important;
  color:#fff !important; box-shadow:none !important}
body.mode-edit .yt-play, body.mode-edit .yt-skip{opacity:.3; pointer-events:none}
body.mode-text .yt-play, body.mode-text .yt-skip{opacity:.3; pointer-events:none}
.setlegend i{display:inline-block; width:12px; height:12px; border-radius:4px;
  margin-right:5px; vertical-align:-2px; border:2px solid; background:none}
.spstate{font-size:12px; color:var(--faint); margin:8px 0 2px; line-height:1.5}
.deadhead{font-size:11px; letter-spacing:.08em; text-transform:uppercase;
  color:var(--faint); margin:14px 0 6px}
.deadrow{display:flex; align-items:center; gap:8px; padding:8px 10px;
  border:1px solid var(--line); border-radius:10px; margin-bottom:6px;
  background:var(--panel)}
.deadrow .dmeta{flex:1; min-width:0; line-height:1.3}
.deadrow .dname{font-size:13.5px; color:var(--text); font-weight:600;
  white-space:nowrap; overflow:hidden; text-overflow:ellipsis}
.deadrow .dsub{font-size:10.5px; color:var(--faint); font-variant-numeric:tabular-nums}
.deadbtn{border:1px solid var(--line); background:transparent; color:var(--dim);
  border-radius:8px; padding:6px 10px; font-size:12px; flex:0 0 auto}
.deadbtn.warn{color:#f87171; border-color:#f8717155}
.deadbtn:active{color:var(--text)}
.spstate b{color:var(--text); font-weight:600}
.spstate.bad{color:#f87171}
/* the fullscreen pair: a button on the player strip to go in, and a faint
   one in the corner to come back out, which is the only thing on screen once
   everything else has gone */
.fsbtn{flex:0 0 auto; width:38px; height:32px; border:1px solid var(--line);
  background:var(--panel); color:var(--dim); border-radius:9px; padding:0;
  display:flex; align-items:center; justify-content:center}
.fsbtn svg{width:17px; height:17px; display:block}
.fsbtn:active{color:var(--text); border-color:var(--tune)}
/* ---------- the floating P ----------
   Dragged anywhere, pressed to paste. It sits above everything because the
   whole point is that it is reachable without looking for it. */
.floatp{position:fixed; z-index:80; width:56px; height:56px; border-radius:50%;
  border:1px solid var(--line); background:var(--panel); color:var(--text);
  font-size:23px; font-weight:600; line-height:1; padding:0; display:none;
  align-items:center; justify-content:center; touch-action:none;
  box-shadow:0 3px 14px rgba(0,0,0,.45); opacity:.88}
.floatp svg{width:24px; height:24px; display:block}
/* in full screen it is the only control on the screen, so it earns its keep */
body.fullread .floatp{opacity:.72; background:rgba(127,127,127,.16);
  border-color:transparent}
body.fullread .floatp:active{opacity:1}
body.hasfloat .floatp{display:flex}
.floatp:active{border-color:var(--tune); opacity:1}
.floatp.moving{opacity:1; border-color:var(--tune); transform:scale(1.06)}

/* The full-screen floater. Same size, same weight, same drag, so the two read
   as a pair rather than as two unrelated buttons that happen to be round. */
.floatf{position:fixed; z-index:80; width:56px; height:56px; border-radius:50%;
  border:1px solid var(--line); background:var(--panel); padding:0; display:none;
  align-items:center; justify-content:center; touch-action:none;
  box-shadow:0 3px 14px rgba(0,0,0,.45); opacity:.88}
.floatf .fdot{width:14px; height:14px; border-radius:50%; background:#fff;
  display:block; transition:width .12s, height .12s}
body.hasfloatf .floatf{display:flex}
.floatf:active{border-color:var(--tune); opacity:1}
.floatf.moving{opacity:1; border-color:var(--tune); transform:scale(1.06)}
/* in full screen it dims with everything else, and the dot shrinks so the
   ring reads as "you are inside it" without adding a second glyph */
body.fullread .floatf{opacity:.72; background:rgba(127,127,127,.16);
  border-color:transparent}
body.fullread .floatf:active{opacity:1}
body.fullread .floatf .fdot{width:8px; height:8px}
body.sheetopen .floatf{display:none !important}

/* Play and pause. Same size and drag as the other two. */
.floats{position:fixed; z-index:80; width:56px; height:56px; border-radius:50%;
  border:1px solid var(--line); background:var(--panel); color:var(--text);
  padding:0; display:none; align-items:center; justify-content:center;
  touch-action:none; box-shadow:0 3px 14px rgba(0,0,0,.45); opacity:.88}
.floats svg{width:23px; height:23px; display:block}
body.hasfloats .floats{display:flex}
.floats:active{border-color:var(--tune); opacity:1}
.floats.moving{opacity:1; border-color:var(--tune); transform:scale(1.06)}
body.fullread .floats{opacity:.72; background:rgba(127,127,127,.16);
  border-color:transparent}
body.fullread .floats:active{opacity:1}
body.sheetopen .floats{display:none !important}

/* The catcher. Some browsers will not hand a page the clipboard at all, and
   no amount of asking changes that. So when the quick way is refused, this
   opens: a real text field, already focused, that the phone will happily
   paste into by long press or by a keyboard. The moment anything lands in it
   the reading starts, so it costs one extra press and never a typed word. */
.catchwrap{position:fixed; inset:0; z-index:90; display:none;
  background:rgba(0,0,0,.62); align-items:center; justify-content:center;
  padding:18px}
.catchwrap.on{display:flex}
.catchbox{width:100%; max-width:520px; background:var(--panel);
  border:1px solid var(--line); border-radius:16px; padding:15px}
.catchbox h4{margin:0 0 4px; font-size:16px; color:var(--text)}
.catchbox p{margin:0 0 11px; font-size:12.5px; color:var(--faint); line-height:1.5}
.catchbox textarea{width:100%; min-height:110px; border-radius:11px;
  border:2px dashed var(--tune); background:var(--bg); color:var(--text);
  padding:11px; font-size:15px; line-height:1.4}
.catchrow{display:flex; gap:8px; margin-top:10px}
.catchrow button{flex:1; border:1px solid var(--line); background:transparent;
  color:var(--dim); border-radius:11px; padding:11px; font-size:14px}
.catchrow button.go{color:var(--text); border-color:var(--tune)}
.fsout{position:fixed; z-index:60; display:none;
  top:calc(8px + env(safe-area-inset-top)); right:10px;
  width:44px; height:44px; border:none; border-radius:50%;
  background:rgba(127,127,127,.13); color:var(--dim);
  align-items:center; justify-content:center; padding:0}
.fsout svg{width:20px; height:20px; display:block}
.fsout:active{background:rgba(127,127,127,.26); color:var(--text)}
body.fullread .fsout{display:none !important}
/* ...unless the floating P has been switched off, in which case the corner
   button is the ONLY way out and must come back. Full screen with no exit is
   a trap, and this app promises he is never stuck in that view. */
body.fullread:not(.hasfloat):not(.hasfloatf) > .fsout{display:flex !important}
/* while the text is a paste target, say so with the cursor and kill the
   text selection that a tap would otherwise start */
/* ---------- FULL SCREEN MEANS FULL SCREEN ----------
   The old rules named the things to hide: header, controls, gear. That is a
   list, and a list goes stale the moment anything is added, which is exactly
   what happened; the player and the voice strip were still sitting there.

   So this is turned inside out. Hide EVERY direct child of the body, then name
   the few that are allowed to stay. Anything added to this app in future is
   hidden by default in full screen and has to argue its way back on, which is
   the right way round.

   What stays: the text, and the one floating button to get out. That is all.
   The toast stays too, because a message you cannot see is worse than useless,
   and the paste catcher stays because it only opens when it is wanted. */
body.fullread > *{display:none !important}
body.fullread > main{display:block !important}
body.fullread > .floatp{display:flex !important}
body.fullread > .floatf{display:flex !important}
body.fullread > .floats{display:flex !important}
body.fullread > .toast{display:block !important}
body.fullread > .catchwrap.on{display:flex !important}

/* Inside the reader, the same idea again: only the scrolling text survives.
   The progress row, the player bar, the status line, anything else, gone. */
body.fullread .view > *:not(.reader-scroll){display:none !important}

/* and the text takes the whole screen, not the space the player left behind */
body.fullread .reader-scroll{position:fixed; inset:0; max-height:none;
  height:auto; overflow-y:auto; -webkit-overflow-scrolling:touch;
  padding:calc(20px + env(safe-area-inset-top)) 17px
          calc(28px + env(safe-area-inset-bottom))}
.voicebar{display:flex; gap:10px; align-items:center; justify-content:center; padding:4px 0 2px; flex-wrap:wrap}
.voicebar .eng{background:none; border:0; padding:4px 6px; color:var(--page-text); font:600 12px system-ui,sans-serif; cursor:pointer}
.eng.chosen,.chip.eng.chosen{color:#33D17A !important; border-color:#33D17A} .eng.off{opacity:.35}
#liveVoice{background:none; color:var(--page-text); border:0; border-bottom:1px solid var(--line); font:500 13px system-ui,sans-serif; padding:4px 2px}
body:not([data-voice="live"]) #liveVoice, body[data-voice="live"] #footVoiceWrap{display:none}
#rstatus a{color:#33D17A; cursor:pointer; text-decoration:underline} #speedWrap{position:relative}
.yt-num b,#speedBtn b{white-space:nowrap}
.fl-wrap{position:relative; display:inline-flex}
.fl-btn{display:inline-flex; align-items:center; gap:6px; max-width:300px; background:none; border:0; border-bottom:1px solid var(--line); padding:4px 2px; color:var(--page-text); font:500 13px system-ui,sans-serif; cursor:pointer}
.fl-btn .fl-name{overflow:hidden; text-overflow:ellipsis; white-space:nowrap}
.fl-list{position:absolute; top:calc(100% + 6px); left:0; min-width:120px; max-height:50vh; overflow:auto; background:#1e1a16; border:1px solid #444; border-radius:6px; padding:4px 0; z-index:60; display:none; text-align:left}
.fl-list.show{display:block} .fl-list.up{top:auto; bottom:calc(100% + 6px)}
.fl-list div{display:flex; gap:8px; padding:5px 12px 5px 8px; font:12.5px system-ui,sans-serif; color:#eee; white-space:nowrap; cursor:pointer}
.fl-list div b{flex:none; width:12px; font-weight:400; color:#33D17A; font-size:12px} .fl-list div:hover{background:#ffffff12}
</style>
<style id="litCss"></style>
</head>
<body data-theme="night">
<header>
  <button class="gear-corner" id="gearCorner" title="Settings">&#9881;</button>
  <div class="topbar">
    <nav class="tabs" id="tabs">
      <button class="tab on" data-tab="home">Read</button>
      <button class="tab" id="pasteTab">Paste</button>
      <button class="tab player" id="playerJump" title="Jump to the player">Player</button>
      <button class="tab" data-tab="help">Help</button>
    </nav>
  </div>
</header>

<main>
  <!-- HOME -->
  <section class="view home" id="homeView">
    <h2>Paste a text to read</h2>
    <textarea id="pasteBox" placeholder="Tap here to paste and start reading. Or type. Links and Markdown are stripped automatically, so only the words are read."></textarea>
    <div class="home-actions">
      <button class="btn primary" id="pasteRead">Read it</button>
      <button class="btn ghost" id="clearBtn">Clear</button>
      <span class="hint" id="pasteHint"></span>
    </div>
    <div class="lib">
      <h2>Archive</h2>
      <input class="searchbox" id="libSearch" placeholder="Search your archive">
      <div class="listbar" id="libBar">
        <button class="minibtn" id="libSelToggle">Select</button>
        <button class="minibtn hidden" id="libSelAll">Select all</button>
        <button class="minibtn danger hidden" id="libDelSel">Delete (0)</button>
        <button class="minibtn danger" id="libDelAll">Delete all</button>
        <span class="selcount hidden" id="libSelCount"></span>
      </div>
      <div id="libList"></div>
    </div>
  </section>

  <!-- READER -->
  <section class="view hidden" id="readerView">
    <div class="reader-scroll" id="readerScroll">
      <p class="reader-title" id="readerTitle"></p>
      <div class="doc" id="doc"></div>
      <!-- EDIT mode for a Markdown text edits the SOURCE, markers and all -->
      <textarea class="md-edit" id="mdEdit" spellcheck="false"
                autocapitalize="off" autocorrect="off"></textarea>
    </div>
    <div class="controls off-controls">
      <div class="progress">
        <button class="fsbtn" id="fsBtn" title="Full screen"><svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round"><path d="M8 3H5a2 2 0 0 0-2 2v3M16 3h3a2 2 0 0 1 2 2v3M8 21H5a2 2 0 0 1-2-2v-3M16 21h3a2 2 0 0 0 2-2v-3"/></svg></button>
        <div class="bar"><i id="barFill"></i></div>
        <button class="counter" id="counter"
          title="How much is left. Press to clear and start again.">0 / 0</button>
      </div>
      <div class="yt-bar">
        <button class="yt-skip back" id="prevBtn" title="Previous sentence"><svg viewBox="0 0 24 24" fill="currentColor"><g transform="matrix(-1 0 0 1 24 0)"><path d="M5 6A1.2 1.2 0 0 1 6.85 4.99L14.7 10.99A1.25 1.25 0 0 1 14.7 13.01L6.85 19.01A1.2 1.2 0 0 1 5 18Z"/><rect x="16.1" y="5" width="2.9" height="14" rx="1.45"/></g></svg></button>
        <button class="yt-play" id="playBtn" title="Play / Pause"><svg viewBox="0 0 24 24" fill="currentColor"><path d="M7 5.5v13a1 1 0 0 0 1.53.85l10.2-6.5a1 1 0 0 0 0-1.7L8.53 4.65A1 1 0 0 0 7 5.5z"/></svg></button>
        <div class="ytstep" id="speedWrap">
          <button class="yt-mini" id="slower" title="Slower">&#8722;</button>
          <button class="yt-num" id="speedBtn" title="Reading speed: the whole scale"><b id="speedNow">1.0×</b><i>speed</i></button>
          <button class="yt-mini" id="faster" title="Faster">+</button>
        </div>
        <button class="yt-skip" id="nextBtn" title="Next sentence">
          <svg viewBox="0 0 24 24" fill="currentColor"><path d="M5 6A1.2 1.2 0 0 1 6.85 4.99L14.7 10.99A1.25 1.25 0 0 1 14.7 13.01L6.85 19.01A1.2 1.2 0 0 1 5 18Z"/><rect x="16.1" y="5" width="2.9" height="14" rx="1.45"/></svg>
        </button>
      </div>
      <div class="voicebar" id="voiceBar">
        <button class="eng" data-engine="live">LIVE</button><button class="eng" data-engine="local">LOCAL</button><button class="eng" data-engine="edge">EDGE</button>
        <select id="liveVoice" title="The Speechify voice"></select>
        <span id="footVoiceWrap"><select id="footVoice" title="The voice"></select></span>
      </div>
      <div class="status" id="rstatus"></div>
      <div class="status" id="status"></div>
    </div>
  </section>

  <!-- HELP -->
  <section class="view hidden" id="helpView">
    <div class="help">
      <h2>How MA Reader works</h2>
      <p class="sub">MA Reader <span id="appVer">v3.52 &middot; Ebook Reader engine</span></p>
      <p class="lead">MA Reader turns any text into speech and lights up each
        word as it is spoken. </p>

      <h3>Read</h3>
      <p>Paste text and press Read it. The app speaks it sentence by sentence
        with the voice you pick and highlights the word being read. Everything
        you read is saved to your Archive so you can open it again.</p>

      <h3>The voice</h3>
      <p>Reading aloud is the speech engine of Ebook Reader (Mantra). LIVE is Speechify, LOCAL a cloned voice of this
        Mac, EDGE the free Microsoft voices. The buttons under the player choose; Settings has the rest.</p>

      <h3>Fastest way to read something</h3>
      <p>Copy any text, come back to this page and tap <b>Paste</b>. The
        clipboard replaces whatever was here and starts reading immediately.
        Tap the text to step on to the next sentence. That is the only gesture
        on the text; otherwise you simply scroll it with a finger, and a finger
        that moved was scrolling, so scrolling never skips anything.</p>

      <h3>The player</h3>
      <p>Play in the middle, the sentence before and the next one beside it, and the speed: minus, plus, or press the
        number for the whole scale, 0.8 to 4 times. Space plays and pauses, the arrows step a sentence.</p>

      <h3>Tapping and scrolling</h3>
      <p>Scroll the text with a finger, the way you would any page. A tap on it
        &mdash; anywhere on it, on a word or in the margin beside it &mdash;
        steps on to the <b>next sentence</b>, and carries on reading if it was
        reading. That is the only gesture on the text, and it means the same
        thing everywhere, so there is nowhere you have to be careful where you
        touch.</p>
      <p>A finger that moved was scrolling and nothing happens when you lift
        it. Play and pause are not on the text at all: they are on the floating
        button, which is also the only control that stays with you while you
        are immersive.</p>

      <h3>Immersive reading</h3>
      <p>Double tap the middle of the page and everything except the text goes
        away, like an ebook, and it starts speaking. Double tap the middle again
        and the controls come back and it pauses, so you always stop exactly
        where you were reading. While immersive, a single tap anywhere steps on
        to the next sentence, exactly as it does outside; the floating button is
        how you pause without leaving.</p>

      <h3>Why it does not stutter between sentences</h3>
      <p>Each sentence is its own small clip, so there is a join between every
        pair of them. Three sentences ahead are always fetched and kept in
        memory, the next one is loaded into a second player and left decoded and
        waiting, and the changeover is made a fraction before the current clip
        ends rather than after the browser gets round to reporting it. Nothing
        is fetched, opened or decoded at the moment of the handover, so the
        reading runs on without a break.</p>

    </div>
  </section>
</main>

<!-- reading settings sheet -->
<div class="backdrop" id="backdrop"></div>
<div class="sheet" id="sheet">
  <div class="sheet-head">
    <button class="sheet-x" id="sheetX" title="Close">&#10005;</button>
    <span class="sheet-ver" id="appVerTop"></span>
  </div>

  <div class="chips toprow" id="bothWrap" style="margin:0 0 14px">
    <button class="chip" id="fullPasteTog">Go full screen</button>
    <button class="chip" id="hideTabsTog">Hide the tabs</button>
    <!-- The three floating buttons, each switched on its own. They were in
         the sheet head, where they sat on top of the version and the close
         button; a row that already holds switches is where a switch belongs. -->
    <button class="chip" id="flP">Floating paste</button>
    <button class="chip" id="flF">Floating full screen</button>
    <button class="chip" id="flS">Floating play/pause</button>
  </div>
  <div class="group g-voice">
    <h3>Voice</h3>
    <div class="chips"><button class="chip eng" data-engine="live">LIVE · Speechify</button><button class="chip eng" data-engine="local">LOCAL · this Mac</button><button class="chip eng" data-engine="edge">EDGE · Microsoft, free</button></div>
    <div class="wsub">Edge voice</div>
    <div class="chips"><select id="edgeSel"></select><button class="chip" id="edgeSample">Sample</button></div>
    <div class="langhint" id="edgeVer"></div>
    <div class="wsub">Local voice</div>
    <div class="chips"><select id="voiceSel"></select><button class="chip eng" data-model="pocket">FAST</button><button class="chip eng" data-model="qwen06">QUALITY</button></div>
    <div class="wsub">Speechify key file</div>
    <div class="chips"><span class="langhint" id="keyFile"></span><button class="chip" id="chooseKey">Choose key file</button></div>
    <div class="langhint" id="keyLine"></div>
    <div class="wsub">Sentences already read, never made twice</div>
    <div class="langhint" id="cachePath"></div>
    <div class="chips"><span class="langhint" id="cacheSize"></span><button class="chip" id="showCache">Show</button><button class="chip" id="clearCache">Clear</button></div>
  </div>
  <!-- the engine's own buttons this page draws in its own way -->
  <div id="settings" hidden><button id="settingsLink"></button><button id="closeSettings"></button><button id="readBtn"></button><button id="prevSent"></button><button id="nextSent"></button></div>

  <!-- Then the rest, ordered by how often a thing is touched, not how
       important it sounds. Each card is tinted so the block you want is
       findable by colour. -->
  <div class="group g-text">
    <h3>Text</h3>
    <div class="wsub">Letter size</div>
    <div class="rowctl">
      <span class="lab">Size of the letters</span>
      <button class="a-sm" data-step="size" data-d="-1">A&#8722;</button>
      <span class="val" id="sizeVal2">21</span>
      <button class="a-lg" data-step="size" data-d="1">A+</button>
    </div>
    <div class="wsub">Line spacing</div>
    <div class="rowctl">
      <span class="lab">Space between lines</span>
      <button data-step="lh" data-d="-1">&#8722;</button>
      <span class="val" id="lhVal">3</span>
      <button data-step="lh" data-d="1">+</button>
    </div>
    <div class="wsub">Typeface</div>
    <div class="chips">
      <button class="chip f-sans"  data-font="sans">Sans</button>
      <button class="chip f-book"  data-font="book">Book</button>
      <button class="chip f-serif" data-font="serif">Serif</button>
      <button class="chip f-mono"  data-font="mono">Mono</button>
    </div>
  </div>

  <div class="group g-play">
    <h3>Playback</h3>
    <div class="synctop" style="margin-top:10px">
      <span>Volume</span><span class="val" id="volVal">100%</span>
    </div>
    <input type="range" id="volRange" min="0" max="100" step="5" value="100">
    <div class="chips" id="playToggles" style="margin-top:12px">
      <button class="chip" id="autoplayTog">Auto-play on open</button>
      <button class="chip" id="resumeTog">Remember position</button>
      <button class="chip" id="focusTog">Focus mode</button>
      <button class="chip" id="loopBtn">Loop</button>
      <button class="chip" id="adbTog">ADB mode on start</button>
    </div>
    <div class="langhint"><b>Floating paste button.</b> Drag it anywhere. Press: paste, full screen, read. In full screen it is the way out.</div>
    <div class="langhint"><b>Floating play/pause.</b> Drag it anywhere. It is the only transport control that survives immersive, and since a tap on the text now means next sentence, it is where pause lives. It used to switch Android apps; that job is gone.</div>

  </div>

  <div class="group g-colour">
    <h3>Colour</h3>
    <div class="wsub">Page theme</div>
    <div class="chips" id="themeChips">
      <button class="chip theme-day"   data-theme="day">Day</button>
      <button class="chip theme-sepia" data-theme="sepia">Sepia</button>
      <button class="chip theme-night" data-theme="night">Night</button>
    </div>
    <div class="wsub">Word highlight</div>
    <button class="exp on" id="wordExp">
      <span class="check">&#10003;</span>
      <span class="txt">
        <b>Highlight the word being read</b>
        <small>Lights up the exact word as it is spoken, on top of the
        sentence highlight. Pick its colour and intensity below.</small>
      </span>
    </button>
    <div class="wcolor">
      <div class="wsub">Sentence highlight background</div>
      <div class="rgbrow"><span class="rgbsw" id="swSent"></span>
        <label>R<input type="number" min="0" max="255" data-rgb="sent" data-i="0" inputmode="numeric"></label>
        <label>G<input type="number" min="0" max="255" data-rgb="sent" data-i="1" inputmode="numeric"></label>
        <label>B<input type="number" min="0" max="255" data-rgb="sent" data-i="2" inputmode="numeric"></label>
      </div>
      <div class="wsub">Word highlight background</div>
      <div class="rgbrow"><span class="rgbsw" id="swWord"></span>
        <label>R<input type="number" min="0" max="255" data-rgb="word" data-i="0" inputmode="numeric"></label>
        <label>G<input type="number" min="0" max="255" data-rgb="word" data-i="1" inputmode="numeric"></label>
        <label>B<input type="number" min="0" max="255" data-rgb="word" data-i="2" inputmode="numeric"></label>
      </div>
      <div class="wsub">Highlighted word font colour</div>
      <div class="rgbrow"><span class="rgbsw" id="swFont"></span>
        <label>R<input type="number" min="0" max="255" data-rgb="font" data-i="0" inputmode="numeric"></label>
        <label>G<input type="number" min="0" max="255" data-rgb="font" data-i="1" inputmode="numeric"></label>
        <label>B<input type="number" min="0" max="255" data-rgb="font" data-i="2" inputmode="numeric"></label>
      </div>
      <div class="wsub">Default reading font colour</div>
      <div class="rgbrow"><span class="rgbsw" id="swText"></span>
        <label>R<input type="number" min="0" max="255" data-rgb="text" data-i="0" inputmode="numeric"></label>
        <label>G<input type="number" min="0" max="255" data-rgb="text" data-i="1" inputmode="numeric"></label>
        <label>B<input type="number" min="0" max="255" data-rgb="text" data-i="2" inputmode="numeric"></label>
        <button class="rgbauto" id="textAuto" title="Follow the theme">Auto</button>
      </div>
      <div class="wprev">Sample
        <span class="docprev">A plain reading line, then <span class="sentprev">the <span class="wprevword" id="wPrevWord">word</span> being read</span>, then more.</span>
      </div>
    </div>
  </div>

  <div class="group g-adv">
    <h3>Advanced</h3>
    <div class="chips">
      <button class="chip" id="chromeTog">Open in Chrome</button>
    </div>
    <div class="langhint">Ask for Chrome by name instead of the phone default.</div>
  </div>
</div>

<button class="floatp" id="floatP" title="Paste and read. Drag to move.">P</button>
<!-- The second floater. One job and one job only: full screen on, full screen
     off. A ring with a dot, because it is a state rather than an action and a
     glyph that changes would be a third thing to learn. -->
<button class="floatf" id="floatF" title="Full screen on and off. Drag to move.">
  <span class="fdot"></span>
</button>
<!-- The third floater: play and pause. It used to switch Android apps, which
     needed a privileged shell and was wanted about once an hour. Pause is
     wanted every minute, and a tap on the text now means "next sentence", so
     pause had nowhere else to live. It is also the only transport control
     that survives immersive, which makes it the one way to stop the reading
     without first leaving the view you are reading in. -->
<button class="floats" id="floatS" title="Play and pause. Drag to move."></button>

<div class="catchwrap" id="catchWrap">
  <div class="catchbox">
    <h4>Paste here</h4>
    <p>This browser will not hand the page your clipboard by itself. Long press
      the box below and choose Paste, and reading starts the moment it lands.</p>
    <textarea id="catchBox" placeholder="Long press, then Paste"></textarea>
    <div class="catchrow">
      <button id="catchCancel">Cancel</button>
      <button class="go" id="catchGo">Read it</button>
    </div>
  </div>
</div>

<button class="fsout" id="fsOut" title="Leave full screen">
  <svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2"
       stroke-linecap="round" stroke-linejoin="round">
    <path d="M4 9h3a2 2 0 0 0 2-2V4M20 9h-3a2 2 0 0 1-2-2V4M4 15h3a2 2 0 0 1 2 2v3M20 15h-3a2 2 0 0 0-2 2v3"/>
  </svg></button>
<div class="toast" id="toast"></div>

<!-- marked, vendored whole. No build step, no CDN, no network: the phone is
     often offline and this is a local server. If the file is missing or fails
     to parse, `marked` is simply undefined and every text is treated as plain,
     which is exactly the behaviour of every version before this one. -->
<script src="/static/marked.umd.js"></script>
<script>
"use strict";
const $ = s => document.querySelector(s);
const api = (u,o)=>fetch(u,o);

/* ---------- typography options ---------- */
/* In Baba's order: sans first, because that is what he reads with. */
const FONTS = {
  sans :'system-ui,-apple-system,"Segoe UI",Roboto,sans-serif',
  book :'"Iowan Old Style","Palatino Linotype",Palatino,Georgia,serif',
  serif:'Georgia,"Times New Roman",serif',
  mono :'ui-monospace,"DejaVu Sans Mono",Menlo,Consolas,monospace',
};
const LH = {1:1.35, 2:1.5, 3:1.72, 4:1.95, 5:2.2};
const SIZE_MIN = 1, SIZE_MAX = 14;
const THEMES = ["day","sepia","night"];

/* ---------- app state ---------- */
const ST = {
  /* What was pasted, markers and all, as opposed to `sentences`, which is the
     cleaned text the voice is given. Not a setting and never persisted: it
     belongs to whichever text is open. */
  source: "",
  floatPaste: true, fpX: 0.82, fpY: 0.72,
  floatFull: true, ffX: 0.82, ffY: 0.58,
  floatSwap: true, swapIsPlay: false, fsX: 0.82, fsY: 0.44,
  adbMode: true, browser: "chrome",
  fullOnPaste: false, hideTabs: true,
  mode: "read",
  tid: "", title: "", sentences: [],
  idx: 0, playing: false,
  volume: 100, loop: false,
  size: 4, autoplay: false, focus: false,
  theme: "night", font: "serif", lineheight: 3, wordhl: true,
  rgbSent: [255,217,59], rgbWord: [226,59,78], rgbFont: [255,255,255],
  rgbText: null,
  resume:true,
};

/* ---------- helpers ---------- */
function toast(msg){
  const t = $("#toast"); t.textContent = msg; t.classList.add("show");
  clearTimeout(toast._t); toast._t = setTimeout(()=>t.classList.remove("show"),2600);
}
/* A STAND-IN IS SAID ONCE, NOT ON EVERY SENTENCE.
   When an engine fails the server reads the sentence with the next one and
   marks its timing file with fb (who spoke) and fbFrom (who should have).
   Say so when that starts, and again when the real voice is back. */





function clampIdx(i){ return Math.max(0, Math.min(i, ST.sentences.length-1)); }





















/* ---------- hearing a voice ----------
   A name says nothing about a sound. Tapping a voice in Settings has it say
   its own name, so 963 of them can be told apart by ear rather than by
   guessing from a word.

   If the reader was speaking, it is paused for the sample and started again
   afterwards, so a preview never talks over the article and never leaves the
   reading abandoned halfway. */













/* ---------- the two engines ---------- */


/* THE BUTTON IS PAINTED IN EXACTLY ONE PLACE.
   It used to be painted inside applyEngineCards, which setPane calls and
   setLang does not. So the language changed, the toast fired, and the button
   went on showing the old word. One painter, called by everyone who can
   change the language, is the whole fix. */

/* The three floater switches live on the dashboard now. They were buried in
   Advanced, which is a poor home for something toggled several times a day. */
function renderFloatTogs(){
  const rows = [["#flP","floatPaste","hasfloat",placeFloat],
                ["#flF","floatFull","hasfloatf",placeFloatF],
                ["#flS","floatSwap","hasfloats",placeFloatS]];
  rows.forEach(([sel,key])=>{
    const b = $(sel); if(!b) return;
    b.classList.toggle("on", !!ST[key]);
  });
}
function wireFloatTogs(){
  const rows = [["#flP","floatPaste",placeFloat,"paste button"],
                ["#flF","floatFull",placeFloatF,"full screen button"],
                ["#flS","floatSwap",placeFloatS,"play/pause button"]];
  rows.forEach(([sel,key,place,label])=>{
    const b = $(sel); if(!b) return;
    b.onclick = ()=>{
      ST[key] = !ST[key];
      refreshToggles(); renderFloatTogs(); persistNow();
      if(ST[key]){ try{ place(); }catch(e){} }
      toast(label + (ST[key] ? " shown" : " hidden"));
    };
  });
}












/* Every key, not only the dead ones, and what each has spent. Shared files
   get used unevenly and there is no other way to see whose account is
   carrying everyone. */
/* The Croatian rows. Two hit areas, as with the voice tick boxes: the name
   chooses the voice, the round button speaks one fixed Croatian sentence so
   the two can be compared by ear without leaving Settings. */



















/* ---------- Markdown, phase 1: detect, parse once, sanitise ----------
   The reader shows formatted Markdown. It is parsed ONCE into HTML and never
   re-parsed while reading; highlighting later works by toggling classes on
   spans inside that HTML, exactly as it always has for plain text.

   Raw Markdown is never displayed, so the absence of a highlight syntax in
   Markdown does not matter. Formatting and highlight are separate layers. */

/* WHEN IS IT MARKDOWN.
   Plain text must come through completely untouched, so a single weak hint is
   never enough. A hyphen list or an emphatic *word* appears in ordinary prose
   and in pasted articles all the time.

   STRONG signals essentially never occur in prose that was not meant as
   Markdown: a # heading, a fence, a [text](url) link, a table delimiter row.
   One of those decides it.

   WEAK signals are common in plain writing on their own but rare in
   combination: bullets, > quotes, **bold**, *italic*, `code`, --- rules,
   setext underlines. TWO different weak signals decide it; one does not.

   They are grouped into FAMILIES and each family counts at most once, because
   two hints drawn from the same construct are not two hints. "The end.\n---"
   is one dash rule, and it reads as both a thematic break and a setext
   underline; counted separately it would carry a plain paragraph over the
   line on its own. */
const MD_STRONG = [
  /^ {0,3}#{1,6}[ \t]+\S/m,                       /* # heading            */
  /^ {0,3}(?:```|~~~)/m,                          /* fenced code block    */
  /!?\[[^\]\n]*\]\([^()\s]*\)/,                   /* [link](url), image   */
  /^ {0,3}\|?[ \t]*:?-{3,}:?[ \t]*(\|[ \t]*:?-+:?[ \t]*)+\|?[ \t]*$/m
];
const MD_WEAK = [
  [ /^ {0,3}[-*+][ \t]+\S/m,                        /* - bullet           */
    /^ {0,3}\d{1,9}[.)][ \t]+\S/m ],                /* 1. numbered        */
  [ /^ {0,3}>[ \t]?\S/m ],                          /* > block quote      */
  [ /(\*\*|__)(?=\S)[\s\S]+?(?<=\S)\1/ ],           /* **bold**           */
  [ /(?<![\w*])\*(?=\S)[^*\n]+?(?<=\S)\*(?![\w*])/ ],/* *italic*          */
  [ /`[^`\n]+`/ ],                                  /* `code`             */
  [ /^ {0,3}([-*_])[ \t]*(?:\1[ \t]*){2,}$/m,       /* --- rule, and the  */
    /^[^\s>#|=-][^\n]*\n {0,3}(?:={2,}|-{2,})[ \t]*$/m ] /* setext twin   */
];
function looksLikeMarkdown(text){
  if(!text || text.length < 3) return false;
  for(const re of MD_STRONG){ if(re.test(text)) return true; }
  let weak = 0;
  for(const fam of MD_WEAK){
    if(fam.some(re => re.test(text)) && ++weak >= 2) return true;
  }
  return false;
}

/* WHAT MAY SURVIVE THE PARSE.
   marked emits a small, known set of tags. Anything outside it is either
   dropped whole (it carries no reading matter) or unwrapped (it might).
   No DOMPurify: this is a fixed allowlist over one known producer, and the
   parse happens in a detached document that has no browsing context, so
   nothing in it can run or fetch while it is being cleaned. */
const MD_OK_TAGS = new Set(["p","br","hr","h1","h2","h3","h4","h5","h6",
  "strong","em","b","i","del","s","code","pre","blockquote","ul","ol","li",
  "a","img","table","thead","tbody","tfoot","tr","th","td","span","div","sup","sub"]);
/* Dropped with everything inside them. Script and style are obvious; the rest
   either execute, load, or draw something that is not text. */
const MD_KILL_TAGS = new Set(["script","style","iframe","object","embed",
  "svg","math","form","input","button","textarea","select","option","link",
  "meta","base","noscript","template","title","audio","video","source",
  "track","canvas","applet","frame","frameset","portal","dialog"]);
/* Per tag, the only attributes allowed through. Everything else goes,
   which covers every on* handler in one rule rather than by name. */
const MD_OK_ATTRS = {
  a:    new Set(["href","title"]),
  img:  new Set(["src","alt","title"]),
  ol:   new Set(["start"]),
  td:   new Set(["colspan","rowspan","align"]),
  th:   new Set(["colspan","rowspan","align"]),
  code: new Set(["class"]),
  pre:  new Set(["class"])
};
/* A URL is safe if it is plainly relative, or http/https/mailto. Anything
   whose scheme cannot be read is refused rather than guessed at. Control
   characters are stripped first: "java\tscript:" is a real evasion. */
function mdSafeUrl(u){
  if(!u) return false;
  const s = String(u).replace(/[\u0000-\u0020\u007f]/g, "").toLowerCase();
  if(/^(https?:|mailto:|#|\/|\.\/|\.\.\/)/.test(s)) return true;
  return !/^[a-z][a-z0-9+.-]*:/.test(s);   /* no scheme at all is fine */
}
/* class is allowed on code/pre only for marked's own language-xxx label. */
function mdSafeClass(v){
  return String(v).split(/\s+/).filter(c => /^language-[\w+#.-]+$/.test(c)).join(" ");
}
function mdSanitize(html){
  const doc = new DOMParser().parseFromString(
    "<body>" + String(html) + "</body>", "text/html");
  const body = doc.body;
  /* Snapshot first: the tree is about to be rewritten underneath us. */
  Array.prototype.slice.call(body.querySelectorAll("*")).forEach(el => {
    if(!el.parentNode) return;                 /* already taken with a parent */
    const tag = (el.tagName || "").toLowerCase();
    if(MD_KILL_TAGS.has(tag)){ el.remove(); return; }
    if(!MD_OK_TAGS.has(tag)){                  /* unknown: keep the words */
      const p = el.parentNode;
      while(el.firstChild) p.insertBefore(el.firstChild, el);
      el.remove(); return;
    }
    const ok = MD_OK_ATTRS[tag] || null;
    Array.prototype.slice.call(el.attributes).forEach(at => {
      const n = at.name.toLowerCase();
      if(!ok || !ok.has(n)){ el.removeAttribute(at.name); return; }
      if(n === "href" || n === "src"){
        if(!mdSafeUrl(at.value)) el.removeAttribute(at.name);
      }else if(n === "class"){
        const keep = mdSafeClass(at.value);
        if(keep) el.setAttribute("class", keep); else el.removeAttribute("class");
      }
    });
    /* A link that lost its href is still a link to nowhere; leave the text. */
    if(tag === "a" && !el.getAttribute("href")){
      const p = el.parentNode;
      while(el.firstChild) p.insertBefore(el.firstChild, el);
      el.remove();
    }
  });
  return body.innerHTML;
}
/* One call: source in, safe HTML out. Parsed ONCE, here, and never again. */
function mdRender(src){
  if(typeof marked === "undefined") return null;
  try{
    return mdSanitize(marked.parse(String(src), {gfm:true, breaks:false}));
  }catch(e){ return null; }
}

/* ---------- phase 2: one source of truth ----------
   Walk the rendered text nodes, wrap every word in a span, and build the
   string the voice receives FROM THOSE SPANS. Speech and highlight then share
   one coordinate system by construction rather than by careful agreement.

   Sentences are split on the RENDERED TEXT. The Markdown source is never
   split, never sent to a voice, and never seen by the reader.

   The DOM and the spoken string deliberately DIFFER in their whitespace: the
   page keeps whatever spacing it needs to look right, while the spoken string
   collapses runs to a single space. That is not a mismatch, because nothing
   maps by comparing text - every word span carries its own [s,e) offsets into
   the spoken string, recorded as the string is built. */
/* A block ends a line in the spoken string, and the server turns that into a
   sentence break. TD and TH are NOT here: a table reads far better as one row
   per sentence with the cells separated inside it than as one sentence per
   cell, which would make "Stage" and "Cost" two things to listen to. */
const MD_BLOCKS = new Set(["P","DIV","H1","H2","H3","H4","H5","H6","UL","OL",
  "LI","BLOCKQUOTE","PRE","HR","TABLE","THEAD","TBODY","TFOOT","TR"]);
/* Tags that hold other blocks and never hold prose of their own. Whitespace
   sitting directly inside one of these is the parser's own line breaks. */
const MD_CONTAINERS = new Set(["TABLE","THEAD","TBODY","TFOOT","TR","UL","OL",
  "DIV","BLOCKQUOTE"]);

function mdBuild(root){
  const spans = [], gaps = [];
  let out = "";
  /* A block boundary becomes a blank line, which is what the sentence
     splitter and the old cleaner both expect to see between paragraphs. */
  function gap(){
    if(!out) return;
    if(/\n\n$/.test(out)) return;
    out += /\n$/.test(out) ? "\n" : "\n\n";
  }
  /* Returns true when a space was actually added, which is how the caller
     knows whether this whitespace is worth a span of its own. */
  function space(){
    if(out && !/\s$/.test(out)){ out += " "; return true; }
    return false;
  }
  /* Whitespace INSIDE a sentence gets a span too, so the sentence highlight
     is a continuous band rather than a row of separately lit words with pale
     gaps between them. Gaps are kept apart from the word spans: the word
     spans are the contract phase 2 established and nothing else may enter
     that list. Structural whitespace BETWEEN blocks never becomes a gap,
     because the block boundary has already ended the line. */
  function gapSpan(tn, s){
    const g = tn.ownerDocument.createElement("span");
    g.className = "g";
    g.textContent = tn.nodeValue;
    gaps.push({el: g, s: s, e: out.length});
    return g;
  }
  function wrapText(tn){
    const text = tn.nodeValue;
    if(!text) return;
    const doc = tn.ownerDocument;
    if(!/\S/.test(text)){
      /* Whitespace between two BLOCK-level siblings is structural, not a word
         gap: the newlines a parser leaves between <th> cells or between <li>
         items are formatting of the HTML, not spacing of the prose. Spoken as
         a space they produce "Stage , Cost " with a gap before the comma.
         The block boundary has already done the separating. */
      const par = (tn.parentNode && tn.parentNode.tagName || "").toUpperCase();
      if(MD_CONTAINERS.has(par)) return;
      const s = out.length;
      if(space()){
        const g = gapSpan(tn, s);
        tn.parentNode.replaceChild(g, tn);
      }
      return;
    }
    const frag = doc.createDocumentFragment();
    const re = /\S+/g;
    let m, last = 0;
    function emitGap(a, b){
      const piece = doc.createTextNode(text.slice(a, b));
      const s = out.length;
      if(space()){
        const g = doc.createElement("span");
        g.className = "g"; g.textContent = text.slice(a, b);
        gaps.push({el: g, s: s, e: out.length});
        frag.appendChild(g);
      }else{
        frag.appendChild(piece);
      }
    }
    while((m = re.exec(text)) !== null){
      if(m.index > last) emitGap(last, m.index);
      const s = out.length;
      const w = doc.createElement("span");
      w.className = "w";
      w.textContent = m[0];
      frag.appendChild(w);
      out += m[0];
      spans.push({el: w, s: s, e: out.length});
      last = m.index + m[0].length;
    }
    if(last < text.length) emitGap(last, text.length);
    tn.parentNode.replaceChild(frag, tn);
  }
  function walk(node){
    /* A snapshot, because wrapText replaces the very node being visited and
       a live childNodes list would skip half the document. */
    const kids = Array.prototype.slice.call(node.childNodes);
    for(let i = 0; i < kids.length; i++){
      const c = kids[i];
      if(c.nodeType === 3){ wrapText(c); continue; }
      if(c.nodeType !== 1) continue;
      const tag = c.tagName.toUpperCase();
      if(tag === "BR"){ if(out && !/\n$/.test(out)) out += "\n"; continue; }
      /* AN IMAGE SPEAKS NOTHING, not even its alt text. Alt text has no text
         node and therefore no span, and a word with no span is a word the
         highlight cannot follow and the reader cannot see coming. Speaking it
         would break the one rule phase 2 exists to keep. The picture is on
         the screen; it does not need narrating. */
      if(tag === "IMG"){ continue; }
      /* A FENCED CODE BLOCK IS NOT READ ALOUD. Thirty lines of Python spoken
         by a voice is not reading, it is noise, and it is the single fastest
         way to make a long article unlistenable. It stays fully VISIBLE and
         is simply stepped over. Inline `code` is different and is still
         spoken, because it is usually one word inside a sentence. */
      if(tag === "PRE"){ gap(); continue; }
      /* Cells inside a row are separated rather than broken apart, so a row
         reads as one thing: "Stage, Cost". The separator is two characters
         nobody typed, so it owns no span and lights nothing, which is the
         same treatment whitespace already gets. */
      if(tag === "TD" || tag === "TH"){
        if(out && !/\n$/.test(out) && !/,\s$/.test(out)) out += ", ";
        walk(c);
        continue;
      }
      const block = MD_BLOCKS.has(tag);
      if(block) gap();
      walk(c);
      if(block) gap();
    }
  }
  walk(root);
  /* No carriage returns, ever: the server normalises \r\n to \n before it
     splits, and that would move every offset out from under the spans. */
  out = out.replace(/\r/g, "");
  return {spoken: out.trim(), spans: spans, gaps: gaps, raw: out};
}

/* Parse once, wrap once. Returns a DETACHED root whose nodes are moved into
   the page later - moved, not re-parsed, so there is exactly one parse per
   text no matter how often the view is rebuilt. */
function mdPrepare(src){
  if(!src || !looksLikeMarkdown(src)) return null;
  const html = mdRender(src);
  if(html === null) return null;
  const root = document.createElement("div");
  root.innerHTML = html;
  const built = mdBuild(root);
  if(!built.spoken.trim()) return null;
  /* mdBuild trims the ends; the spans were numbered against the untrimmed
     string, so shift them back onto the trimmed one. */
  const lead = built.raw.length - built.raw.replace(/^\s+/, "").length;
  if(lead){
    for(let i = 0; i < built.spans.length; i++){
      built.spans[i].s -= lead; built.spans[i].e -= lead;
    }
    for(let i = 0; i < built.gaps.length; i++){
      built.gaps[i].s -= lead; built.gaps[i].e -= lead;
    }
  }
  return {root: root, spoken: built.spoken, spans: built.spans,
          gaps: built.gaps};
}



const MD = {on:false, root:null, spans:[], gaps:[], spoken:"",
            pending:null, mapped:false};

/* ---------- rendering the document ---------- */
function renderDoc(){
  const doc = $("#doc"); doc.innerHTML = ""; 
  /* BACK TO THE TOP, ALWAYS. The reader keeps 78vh of blank page after the
     last word so the final sentence can also travel to the top. Nothing reset
     the scroll when a new text arrived, so a reader left scrolled down showed
     the new text's EMPTY TAIL: a black screen with nothing on it, which is
     exactly what a broken app looks like. A new text starts at its beginning. */
  try{ const sc = $("#readerScroll"); if(sc) sc.scrollTop = 0; }catch(e){}
  /* PHASE 2. The Markdown was parsed ONCE, before /api/prepare was called,
     and its words were wrapped in spans then. Those very nodes are MOVED into
     the page here - not parsed again, not re-serialised - so there is exactly
     one parse per text however often the view is rebuilt.

     Reading never re-renders. Highlighting is a class on a span.

     The plain path below is untouched: a text that is not Markdown takes the
     same road it always has, one .sent span per sentence. */
  let pre = MD.pending; MD.pending = null;
  MD.on = false; MD.root = null; MD.spans = []; MD.gaps = [];
  MD.spoken = ""; MD.mapped = false;
  /* A source editor left holding the PREVIOUS text would commit that text
     over this one the moment EDIT was left. */
  const _ta = $("#mdEdit"); if(_ta){ _ta.value = ""; _ta.classList.remove("on"); }
  doc.classList.remove("mdhidden");
  /* Opened from the Archive there is no pending parse, so build one now from
     the source the payload carried. */
  if(!pre && ST.source && looksLikeMarkdown(ST.source)) pre = mdPrepare(ST.source);
  if(pre){
    MD.on = true; MD.root = pre.root; MD.spans = pre.spans;
    MD.at = new Map(pre.spans.map(x=>[x.el, x.s]));
    MD.gaps = pre.gaps || []; MD.spoken = pre.spoken;
    /* The spans were numbered against OUR string. The sentence offsets came
       from the server, numbered against ITS string. If the two are not the
       same string the offsets mean nothing, so the text is still shown
       formatted but nothing is mapped, rather than mapped wrongly. That can
       only happen if the parser changed under a text already in the library. */
    MD.mapped = (typeof ST.spoken === "string" && ST.spoken === pre.spoken);
    while(pre.root.firstChild) doc.appendChild(pre.root.firstChild);
    doc.classList.add("md");
    return;
  }
  doc.classList.remove("md");
  ST.sentences.forEach((s,i)=>{
    const span = document.createElement("span");
    span.className = "sent"; span.dataset.i = i;
    span.textContent = s + "\n";      /* a line end closes a sentence for the engine */
    /* No handler of its own any more. THE GESTURE ON THE TEXT IS ONE THING
       and it belongs to the whole reading area, not to a sentence: see
       wireCenterTaps. A span that also answered taps would mean the same
       finger got a different answer depending on whether it landed on a word
       or in the margin beside it. */
    doc.appendChild(span);
  });
}










function fmtTime(s){
  s = Math.round(s);
  if(s < 1) return "0:00";
  const h = Math.floor(s / 3600), m = Math.floor((s % 3600) / 60), q = s % 60;
  const pad = v => String(v).padStart(2, "0");
  return h ? (h + ":" + pad(m) + ":" + pad(q)) : (m + ":" + pad(q));
}
/* a rough clock: 14.5 letters a second at 1x */
function secondsLeft(){
  let n = 0; for(let i=ST.idx;i<ST.sentences.length;i++) n += ST.sentences[i].length;
  return n / 14.5 / (window.MAV ? MAV.speedNow() : 1);
}

/* ---------- reading aloud: the Ebook Reader engine, through window.MAV (ma_voice.js) ---------- */
function togglePlay(){ window.MAV && MAV.toggle(); }
function resume(){ window.MAV && MAV.play(); }
function pause(){ window.MAV && MAV.pause(); }
function stop(){ pause(); }
function next(){ window.MAV && MAV.step(1); }
function prev(){ window.MAV && MAV.step(-1); }
/* The library counts sentences as the server cut them, so his saved places keep their meaning: a place in the page
   becomes the server's sentence number, and back. */
function sentenceOf(node){
  let e = node.nodeType === 3 ? node.parentElement : node;
  if(!MD.on){ const x = e.closest(".sent"); return x ? +x.dataset.i : 0; }
  const w = MD.at.get(e.closest(".w"));
  if(w === undefined || !MD.mapped) return 0;
  let i = 0; while(i+1 < ST.spans.length && ST.spans[i+1][0] <= w) i++;
  return i;
}
function nodeOf(i){
  if(!i) return null;
  let e = null;
  if(!MD.on) e = $(`#doc .sent[data-i="${i}"]`);
  else if(MD.mapped && ST.spans[i]){ const x = MD.spans.find(x=>x.s >= ST.spans[i][0]); e = x && x.el; }
  return e ? document.createTreeWalker(e, NodeFilter.SHOW_TEXT).nextNode() : null;
}
const voicePage = {
  place(r){ ST.idx = sentenceOf(r.startContainer); updateCounter(); savePos(ST.idx); },
  loop: ()=> ST.loop,
  changed(on){ if(on !== ST.playing){ ST.playing = on; setPlayIcon(on); if(on) setStatus(""); } updateCounter(); },
};
function updateCounter(){
  const n = ST.sentences.length, el = $("#counter");
  if(el){
    el.innerHTML = (n ? (ST.idx + 1) : 0) + " / " + n +
                   "<b>" + (n ? fmtTime(secondsLeft()) : "0:00") + "</b>";
  }
  $("#barFill").style.width = (n? ((ST.idx)/(n))*100 : 0) + "%";
}



const ICON_PLAY = '<svg viewBox="0 0 24 24" fill="currentColor"><path d="M7 5.5v13a1 1 0 0 0 1.53.85l10.2-6.5a1 1 0 0 0 0-1.7L8.53 4.65A1 1 0 0 0 7 5.5z"/></svg>';
const ICON_PAUSE = '<svg viewBox="0 0 24 24" fill="currentColor"><rect x="6.4" y="4.8" width="3.9" height="14.4" rx="1.95"/><rect x="13.7" y="4.8" width="3.9" height="14.4" rx="1.95"/></svg>';
function setPlayIcon(on){ $("#playBtn").innerHTML = on ? ICON_PAUSE : ICON_PLAY;
  audioState(on); syncFloatPlay(); }

/* ---------- what the rest of the phone sees ----------
   Both readers funnel through setPlayIcon and offSetPlayIcon, so this is the
   one place that knows whether sound is coming out of this app, and it is
   where everything to do with the rest of the phone belongs.

   Two things happen here. The media session is kept honest, so the lock
   screen and a headphone button show and control the reader rather than
   something stale. And when playing stops, the background music can be handed
   back. See the note on /api/mediakey for why stopping the music is free and
   starting it again is not. */
let _bgWas = null;

function audioState(on){
  on = !!on;
  try{
    if("mediaSession" in navigator){
      navigator.mediaSession.playbackState = on ? "playing" : "paused";
    }
  }catch(e){}
  if(_bgWas === on) return;
  const first = (_bgWas === null);
  _bgWas = on;
  /* only on the falling edge, and never on the very first paint */
}

function mediaSetup(){
  if(!("mediaSession" in navigator)) return;
  const ms = navigator.mediaSession;
  const bind = (name, fn)=>{ try{ ms.setActionHandler(name, fn); }catch(e){} };
  bind("play", togglePlay); bind("pause", togglePlay);
  bind("previoustrack", prev); bind("nexttrack", next);
  bind("stop", stop);
}

function mediaTitle(t, sub){
  if(!("mediaSession" in navigator)) return;
  try{
    navigator.mediaSession.metadata = new MediaMetadata({
      title: (t || "MA Reader").slice(0, 90),
      artist: sub || "MA Reader",
      album: "MA Reader"
    });
  }catch(e){}
}
function setText(sel, t){ const e=$(sel); if(e) e.textContent = t; }

function applyVolume(){
  $("#volVal").textContent = ST.volume+"%"; $("#volRange").value = ST.volume;
  if(window.MAV) MAV.player.volume = ST.volume/100;
}



/* A size that is not a number used to arrive exactly as it was found. The
   reader's state file is written by the browser and read back with no
   arithmetic in between, so a corrupted file, an older build, or somebody
   with the console open could put a string in it - and a string made
   --read into "NaNpx", which a browser discards WITHOUT SAYING SO. The text
   then sat at the 21px in the stylesheet, the readout said NaN, and the
   letter size could not be moved by the stepper or by a pinch, because every
   sum starting at NaN ends at NaN. Nothing anywhere reported a fault.

   So every route into ST.size goes past here first. parseFloat, because a
   number that arrived as text is still a number; the NaN test written as
   n === n, because that is the one comparison NaN fails; and the same two
   limits the stepper uses, so the file can never hold a size the buttons
   could not have produced. */
function sizeOf(v, dflt){
  const n = parseFloat(v);
  return (n === n) ? Math.max(SIZE_MIN, Math.min(SIZE_MAX, n)) : dflt;
}

/* ST.size was a whole step for as long as a stepper was the only thing that
   moved it. A pinch moves it continuously, so it is a real number now and
   every consumer has to survive 7.3 as well as 7. The pixels are rounded to
   a tenth: fine enough that growth looks smooth, coarse enough that two
   frames a hair apart do not each pay for a reflow. The readouts still print
   whole pixels, because nobody wants to read 23.4. */
function applySize(){
  const fs = Math.round((13 + ST.size*2)*10)/10;   // 15..41 px
  const col = Math.round(400 + ST.size*46);
  document.documentElement.style.setProperty("--read", fs+"px");
  document.documentElement.style.setProperty("--col", col+"px");
  const sv=$("#sizeVal"); if(sv) sv.textContent = Math.round(fs);
  const sv2=$("#sizeVal2"); if(sv2) sv2.textContent = Math.round(fs);
}

/* ---------- PINCH: TWO FINGERS CHANGE THE LETTER SIZE ----------

   This is NOT the browser's zoom, and the difference is the whole point.
   Zoom magnifies the page as a picture: the line breaks stay where they
   were, the column keeps its old width in old pixels, and the right-hand
   edge of every line goes off the screen, so reading turns into dragging
   sideways once per line. What two fingers do here is the A- / A+ stepper
   from Settings, run continuously - the type grows and the text REFLOWS into
   the same column, so nothing ever leaves the screen.

   Three things had to be true before it felt like a gesture rather than a
   trick.

   THE BROWSER MUST BE TOLD FIRST. See touch-action on .reader-scroll above.

   THE TEXT MUST STAY UNDER THE FINGERS. Growing type from the top of the
   document pushes the line you were reading downward and off the bottom, and
   the gesture becomes a hunt for your place. So the line under the middle of
   the pinch is remembered before anything moves, and after every resize the
   scroll is corrected so that line has not shifted a pixel. You resize
   around the sentence you are looking at, which is the only one you care
   about.

   IT MUST NOT COST A SENTENCE. A tap in the reading area skips forward one
   sentence, and letting go of a pinch can arrive as a click. Any click
   within 400 ms of the end of a pinch is swallowed at the document, in the
   capture phase, so it never reaches the tap handler at all - stopping it at
   the scroller would be too late, because that handler is on the scroller.

   Resizing does not touch the audio. The clip that is playing goes on
   playing, and the highlight lands on the same words in their new places,
   because the highlight has always been spans in the text rather than
   coordinates on the screen. */
const PINCH = { live:false, d0:1, size0:4, sc:null, anchor:null, anchorY:0,
                pending:0, raf:0, guard:0, hideT:null };

function pinchDist(t){
  const dx = t[0].clientX - t[1].clientX, dy = t[0].clientY - t[1].clientY;
  return Math.sqrt(dx*dx + dy*dy) || 1;     /* never zero: it is a divisor */
}

/* What is under the middle of the pinch, and how far down the window it sits.
   elementFromPoint can hand back a word span, a paragraph, the .doc itself,
   or nothing at all when the middle falls in the margin. Any of those is a
   good enough anchor as long as it belongs to this scroller; when it is
   none of them, the first child of the scroller is a stand-in that at least
   keeps the top of the text still. */
function pinchAnchor(sc, x, y){
  let el = document.elementFromPoint(x, y);
  if(!el || !sc.contains(el)) el = sc.firstElementChild;
  PINCH.anchor  = el || null;
  PINCH.anchorY = el ? el.getBoundingClientRect().top : 0;
}

/* Put the anchor back where it was. An element that has been re-rendered
   under us is no longer in the document and reports a rectangle of zeroes,
   which would throw the scroll to the top of the text - so notice that and
   stop anchoring, rather than anchor to nothing. */
function pinchKeepPlace(){
  const el = PINCH.anchor, sc = PINCH.sc;
  if(!el || !sc) return;
  if(el.isConnected === false){ PINCH.anchor = null; return; }
  sc.scrollTop += el.getBoundingClientRect().top - PINCH.anchorY;
}

function pinchPill(){
  let p = document.getElementById("pinchPill");
  if(!p){
    p = document.createElement("div");
    p.id = "pinchPill"; p.className = "pinch-pill";
    document.body.appendChild(p);
  }
  return p;
}
function pinchShow(){
  const p = pinchPill();
  p.textContent = Math.round(13 + ST.size*2) + " px";
  p.classList.add("on");
  clearTimeout(PINCH.hideT); PINCH.hideT = null;
}
function pinchFade(){
  const p = document.getElementById("pinchPill"); if(!p) return;
  clearTimeout(PINCH.hideT);
  PINCH.hideT = setTimeout(()=>{ p.classList.remove("on"); }, 700);
}

function pinchApply(size){
  if(!(size === size)) return;              /* NaN, from a degenerate pinch */
  ST.size = Math.max(SIZE_MIN, Math.min(SIZE_MAX, size));
  applySize();
  pinchKeepPlace();
  pinchShow();
}

/* A long text reflows on every size change, and fingers deliver touchmove far
   faster than a page can lay out. Only the newest size is worth anything, so
   hold it and spend one layout per frame. */
function pinchQueue(size){
  PINCH.pending = size;
  if(PINCH.raf) return;
  PINCH.raf = requestAnimationFrame(()=>{
    PINCH.raf = 0; pinchApply(PINCH.pending);
  });
}

function wirePinch(){
  document.addEventListener("touchstart", (e)=>{
    if(e.touches.length !== 2) return;
    const t = e.target;
    const sc = (t && t.closest) ? t.closest(".reader-scroll") : null;
    if(!sc) return;
    /* Editing the Markdown source is typing, and two fingers in a text field
       belong to the field and its own selection handles. */
    if(document.body.classList.contains("mode-edit")) return;
    PINCH.live  = true;
    PINCH.sc    = sc;
    PINCH.d0    = pinchDist(e.touches);
    PINCH.size0 = ST.size;
    pinchAnchor(sc, (e.touches[0].clientX + e.touches[1].clientX)/2,
                    (e.touches[0].clientY + e.touches[1].clientY)/2);
  }, true);

  document.addEventListener("touchmove", (e)=>{
    if(!PINCH.live || e.touches.length !== 2) return;
    if(e.cancelable) e.preventDefault();
    /* The ratio is measured against where the fingers STARTED, not against
       the last frame. Frame to frame, the rounding of each step would
       compound, and a slow pinch would end up somewhere different from a
       fast one across the same distance. */
    const fs0 = 13 + PINCH.size0*2;
    pinchQueue(((fs0 * (pinchDist(e.touches) / PINCH.d0)) - 13) / 2);
  }, {passive:false, capture:true});

  const done = ()=>{
    if(!PINCH.live) return;
    PINCH.live = false;
    /* A queued frame that never ran would lose the last of the gesture, so
       spend it now rather than cancelling it. */
    if(PINCH.raf){
      cancelAnimationFrame(PINCH.raf); PINCH.raf = 0;
      pinchApply(PINCH.pending);
    }
    PINCH.anchor = null; PINCH.sc = null;
    PINCH.guard  = Date.now() + 400;
    pinchFade();
    persist();
  };
  /* Either finger leaving ends it. The one still down goes back to scrolling,
     which is what it would have been doing on its own. */
  document.addEventListener("touchend", done, true);
  document.addEventListener("touchcancel", done, true);

  /* The same gesture on a trackpad. A Mac reports a pinch as a wheel event
     with ctrl held down - it is not held down, the system says so on the
     pinch's behalf - and a desktop browser reads a real ctrl+wheel as zoom.
     Both mean "resize this", and neither should scroll or zoom the page.
     exp() rather than a fixed step, so the same roll of the fingers moves
     the same proportion at 15 px as at 40. */
  document.addEventListener("wheel", (e)=>{
    if(!e.ctrlKey) return;
    const t = e.target;
    const sc = (t && t.closest) ? t.closest(".reader-scroll") : null;
    if(!sc) return;
    if(e.cancelable) e.preventDefault();
    PINCH.sc = sc;
    pinchAnchor(sc, e.clientX, e.clientY);
    pinchApply((((13 + ST.size*2) * Math.exp(-e.deltaY/220)) - 13) / 2);
    PINCH.anchor = null; PINCH.sc = null;
    pinchFade();
    persist();                 /* debounced 250 ms: a roll writes once */
  }, {passive:false});

  /* The swallowed click. Capture at the document runs before capture at the
     scroller, so stopping it here means the tap handler never sees it. */
  document.addEventListener("click", (e)=>{
    if(Date.now() < PINCH.guard){ e.stopPropagation(); e.preventDefault(); }
  }, true);
}
function applyFont(){
  document.documentElement.style.setProperty("--read-font", FONTS[ST.font]||FONTS.serif);
  document.querySelectorAll("#fontChips .chip").forEach(c=>
    c.classList.toggle("on", c.dataset.font===ST.font));
}
function applySpacing(){
  document.documentElement.style.setProperty("--read-lh", LH[ST.lineheight]||1.72);
  $("#lhVal").textContent = ST.lineheight;
}
function applyTheme(){
  document.body.dataset.theme = ST.theme;
  document.querySelector('meta[name=theme-color]').setAttribute("content",
    ST.theme==="day" ? "#f6f7fa" : ST.theme==="sepia" ? "#efe3cc" : "#080a10");
  document.querySelectorAll("#themeChips .chip").forEach(c=>
    c.classList.toggle("on", c.dataset.theme===ST.theme));
  if(typeof applyHiColors==="function") applyHiColors();
}
// three typed RGB colours drive the highlight: the sentence background, the
// word background, and the word's font colour. The active sentence's own text
// colour is chosen automatically (dark on a light highlight, light on a dark
// one) so the sentence always stays readable without a fourth control.
function clamp255(n){ n=parseInt(n,10); if(isNaN(n)) n=0; return Math.max(0,Math.min(255,n)); }
function rgbStr(a){ return "rgb("+a[0]+","+a[1]+","+a[2]+")"; }
function rgbaStr(a,al){ return "rgba("+a[0]+","+a[1]+","+a[2]+","+al+")"; }
function relLum(a){ return (0.299*a[0]+0.587*a[1]+0.114*a[2])/255; }
function rgbArr(k){ return k==="sent"?ST.rgbSent : k==="word"?ST.rgbWord : k==="font"?ST.rgbFont : ST.rgbText; }
function hexToRgb(h){
  h=(h||"").trim().replace("#","");
  if(h.length===3) h=h.split("").map(c=>c+c).join("");
  if(h.length!==6 || /[^0-9a-fA-F]/.test(h)) return null;
  return [parseInt(h.slice(0,2),16),parseInt(h.slice(2,4),16),parseInt(h.slice(4,6),16)];
}
// the reader text colour that the current theme would use, read live
function themeTextRgb(){
  return hexToRgb(getComputedStyle(document.body).getPropertyValue("--page-text")) || [205,208,214];
}
function syncRgbInputs(){
  const textVals = Array.isArray(ST.rgbText) ? ST.rgbText : themeTextRgb();
  [["sent",ST.rgbSent,"swSent"],["word",ST.rgbWord,"swWord"],
   ["font",ST.rgbFont,"swFont"],["text",textVals,"swText"]]
  .forEach(([k,a,sw])=>{
    document.querySelectorAll('input[data-rgb="'+k+'"]').forEach(inp=>{
      const i=+inp.dataset.i;
      if(document.activeElement!==inp) inp.value = a[i];
    });
    const el=document.getElementById(sw); if(el) el.style.background=rgbStr(a);
  });
  const ab=document.getElementById("textAuto");
  if(ab) ab.classList.toggle("on", !Array.isArray(ST.rgbText));
}
function applyHiColors(){
  const s=ST.rgbSent, w=ST.rgbWord, f=ST.rgbFont, b=document.body.style;
  // default reading text: explicit override, or leave it to the theme
  if(Array.isArray(ST.rgbText)) b.setProperty("--page-text", rgbStr(ST.rgbText));
  else b.removeProperty("--page-text");
  b.setProperty("--sent", rgbStr(s));
  b.setProperty("--sent-soft", rgbaStr(s,.34));
  b.setProperty("--sent-fg", relLum(s)>0.55 ? "#14160c" : "#f4f6ee");
  b.setProperty("--wordbg", rgbStr(w));
  b.setProperty("--wordfg", rgbStr(f));
  $("#litCss").textContent = "::highlight(mantra-sent){background-color:"+rgbStr(s)+";color:"+(relLum(s)>0.55?"#14160c":"#f4f6ee")+"}" +
    (ST.wordhl ? "::highlight(mantra-word){background-color:"+rgbStr(w)+";color:"+rgbStr(f)+"}" : "");
  syncRgbInputs();
}
function applyWordHl(){
  document.body.classList.toggle("wordhl", ST.wordhl);
  $("#wordExp").classList.toggle("on", ST.wordhl);
  applyHiColors();
}

function step(kind, d){
  if(kind==="size"){
    /* A pinch can leave the size between two steps. A+ and A- put it back
       on one: round first, then move, or the buttons would carry the
       fraction forever and never land on the number they print. */
    ST.size = Math.max(SIZE_MIN, Math.min(SIZE_MAX, Math.round(ST.size) + d));
    applySize();
  } else if(kind==="lh"){
    ST.lineheight = Math.max(1, Math.min(5, ST.lineheight + d)); applySpacing();
  }
  persist();
}

/* ---------- modes / sheet ---------- */
function refreshToggles(){
  { const b=$("#fullPasteTog"); if(b) b.classList.toggle("on", !!ST.fullOnPaste); }
  { const b=$("#hideTabsTog"); if(b) b.classList.toggle("on", !!ST.hideTabs); }
  document.body.classList.toggle("notabs", !!ST.hideTabs);
  { const b=$("#adbTog"); if(b) b.classList.toggle("on", !!ST.adbMode); }
  { const b=$("#chromeTog"); if(b) b.classList.toggle("on", ST.browser !== "auto"); }
  document.body.classList.toggle("hasfloat", !!ST.floatPaste);
  document.body.classList.toggle("hasfloatf", !!ST.floatFull);
  document.body.classList.toggle("hasfloats", !!ST.floatSwap);

  $("#autoplayTog").classList.toggle("on", ST.autoplay);
  { const r=$("#resumeTog"); if(r) r.classList.toggle("on", ST.resume); }
  $("#focusTog").classList.toggle("on", ST.focus);
  $("#readerView").classList.toggle("focus", ST.focus);
  $("#loopBtn").classList.toggle("on", ST.loop);
}
function openSheet(){
  $("#backdrop").classList.add("show"); $("#sheet").classList.add("show");
  document.body.classList.add("sheetopen");
}
/* Closing a sheet SAVES. There is no Done button any more, so every way out,
   the X, a tap outside, the back gesture, has to be a commit. Waiting for the
   250 ms timer would be a quarter second in which the phone can be put away
   and the change lost, which has happened before. */
function closeSheet(){
  $("#backdrop").classList.remove("show"); $("#sheet").classList.remove("show");
  document.body.classList.remove("sheetopen");
  try{ persistNow(); }catch(e){}
}

function setStatus(s){ $("#status").textContent = s || ""; }

/* ---------- views ---------- */
const V2_VIEWS = ["homeView","readerView","helpView"];
function hideAllViews(){ setFullread(false);
  V2_VIEWS.forEach(id=>{ const e=$("#"+id);
  if(e) e.classList.add("hidden"); }); }
function setTab(name){ document.querySelectorAll("#tabs .tab").forEach(t=>
  t.classList.toggle("on", t.dataset.tab===name)); }
function showHome(){ hideAllViews(); $("#homeView").classList.remove("hidden");
  document.body.classList.remove("inreader");
  document.body.classList.add("onhome"); setTab("home"); loadLibrary(); }
function showReader(){ hideAllViews(); $("#readerView").classList.remove("hidden");
  document.body.classList.remove("onhome");
  document.body.classList.add("inreader"); setTab("home"); syncFloatPlay(); }


/* Done: stop everything, wipe the current reading session from memory, close
   any open settings, and drop back to the paste screen ready for fresh text.
   Settings (voice, speed, theme, fonts, etc.) are kept, only the text is reset. */
function doneReset(){
  if(window.MAV) MAV.close();
  ST.playing = false; setPlayIcon(false);
  ST.tid=""; ST.title=""; ST.sentences=[]; ST.idx=0;
  $("#doc").innerHTML=""; $("#readerTitle").textContent="";
  $("#barFill").style.width="0%"; updateCounter(); setStatus("");
  markSession();
  closeSheet();
  $("#pasteBox").value=""; updatePasteHint();
  showHome();
  $("#pasteBox").focus();
  toast("Ready for a new text.");
}

/* ---------- open / prepare ---------- */
/* One place decides what /api/prepare is told. If the text is Markdown it is
   parsed and its words wrapped FIRST, and the string built from those spans
   travels with the request as `spoken`. The server splits THAT into sentences,
   so the voice and the highlight can never be reading two different texts.
   The parse is stashed for renderDoc, which moves the nodes into the page. */
function prepareBody(text){
  const pre = mdPrepare(text);
  MD.pending = pre;
  return JSON.stringify(pre ? {text: text, spoken: pre.spoken} : {text: text});
}
function openPayload(p, autoplay){
  if(window.MAV) MAV.close();
  ST.tid = p.id; ST.title = p.title || "Untitled";
  ST.sentences = p.sentences || []; ST.idx = 0;
  /* What was pasted, markers and all. Older texts were saved already cleaned,
     so their source is plain and the detector will say so. */
  ST.source = p.source || "";
  /* The exact string the voice is given, and where each sentence sits inside
     it. Speech and highlight share these coordinates. */
  ST.spoken = (typeof p.spoken === "string") ? p.spoken : "";
  ST.spans  = Array.isArray(p.spans) ? p.spans : [];
  $("#readerTitle").textContent = ST.title;
  renderDoc(); markSession(); updateCounter(); showReader();
  /* Continue where it was left (v3.51), like a film in a player. "Remember
     position" off, or a text never opened before, starts at the top. */
  let at = (ST.resume && p.pos>0 && p.pos<ST.sentences.length-1) ? Math.round(p.pos) : 0;
  POS_SENT = at;
  ST.idx = at; updateCounter();
  if(window.MAV) MAV.open(p.id, nodeOf(at));
  if(autoplay) resume();
  else setStatus(at ? "Continues from sentence "+(at+1)+" of "+ST.sentences.length+". Press play."
                    : "Press play to start.");
  loadLibrary();
}
let POS_SENT = -1, POS_TIMER = 0;
function savePos(i){
  if(!ST.tid || i===POS_SENT) return;
  const tid = ST.tid; POS_SENT = i;
  clearTimeout(POS_TIMER);
  POS_TIMER = setTimeout(()=>{
    api("/api/library/"+tid+"/pos",{method:"POST",headers:{"Content-Type":"application/json"},
        body:JSON.stringify({pos:i})}).catch(()=>{});
  }, 600);
}
function readPasted(){
  const text = $("#pasteBox").value;
  if(!text.trim()){ toast("Paste some text first."); return; }
  setStatus("Preparing...");
  api("/api/prepare", {method:"POST", headers:{"Content-Type":"application/json"},
       body: prepareBody(text)})
    .then(r=>r.json().then(j=>({ok:r.ok,j})))
    .then(({ok,j})=>{
      if(!ok){ toast(j.error||"Could not prepare."); return; }
      $("#pasteBox").value=""; updatePasteHint(); openPayload(j, ST.autoplay);
    }).catch(()=>toast("Server error."));
}

/* ---------- library ---------- */
let LIB_CACHE = [];
let LIB_SELECTING=false; const LIB_SEL=new Set();
function mkSelbox(sel){ const s=document.createElement("div");
  s.className="selbox"+(sel?" sel":""); s.innerHTML=sel?"&#10003;":""; return s; }
function libFiltered(){
  const q=($("#libSearch").value||"").trim().toLowerCase();
  return !q ? LIB_CACHE : LIB_CACHE.filter(m=>
    ((m.title||"")+" "+(m.summary||"")).toLowerCase().includes(q));
}
function renderLibrary(){
  const box = $("#libList"); box.innerHTML="";
  box.classList.toggle("selecting", LIB_SELECTING);
  const list = libFiltered();
  if(!LIB_CACHE.length){
    box.innerHTML = '<div class="empty">No saved texts yet. Paste something above and read it.</div>';
    libPaintBar(); return;
  }
  if(!list.length){ box.innerHTML = '<div class="empty">Nothing matches that search.</div>'; libPaintBar(); return; }
  list.forEach(m=>{
    const row = document.createElement("div"); row.className="lib-row"; row.dataset.id=m.id;
    const opened = (m.opened||0) > (m.created||0);
    const when = (opened ? "opened " : "") + new Date((opened?m.opened:(m.created||0))*1000)
      .toLocaleDateString(undefined,{day:"2-digit",month:"short"})
      + (m.pos>0 && m.units ? " &middot; at sentence " + Math.min(m.pos+1,m.units) : "");
    const sum = m.summary ? `<div class="lsum"></div>` : "";
    row.innerHTML =
      `<div class="meta"><b></b><small>${when} &middot; ${m.units||0} sentences</small>${sum}</div>`;
    row.querySelector("b").textContent = m.title || m.id;
    if(m.summary) row.querySelector(".lsum").textContent = m.summary;
    row.insertBefore(mkSelbox(LIB_SEL.has(m.id)), row.firstChild);
    const btns = [
      mkBtn("Open","iconbtn open",()=>openText(m.id))];
    btns.push(mkBtn("Delete","iconbtn del",()=>delText(m.id,m.title)));
    row.append(...btns);
    if(LIB_SELECTING) row.onclick=()=>libToggleOne(m.id);
    box.appendChild(row);
  });
  libPaintBar();
}
function libPaintBar(){
  const on=LIB_SELECTING, list=libFiltered(), selN=LIB_SEL.size;
  const t=$("#libSelToggle"); if(t){ t.textContent=on?"Cancel":"Select"; t.classList.toggle("on",on); }
  $("#libSelAll").classList.toggle("hidden",!on);
  $("#libDelSel").classList.toggle("hidden",!on);
  $("#libDelAll").classList.toggle("hidden",on);
  const cnt=$("#libSelCount"); cnt.classList.toggle("hidden",!on);
  $("#libDelSel").textContent="Delete ("+selN+")";
  const allSel=list.length && list.every(m=>LIB_SEL.has(m.id));
  $("#libSelAll").textContent=allSel?"Clear":"Select all";
  if(on) cnt.textContent=selN+" selected";
}
function libToggleOne(id){ if(LIB_SEL.has(id)) LIB_SEL.delete(id); else LIB_SEL.add(id); renderLibrary(); }
function libSelectToggle(){ LIB_SELECTING=!LIB_SELECTING; if(!LIB_SELECTING) LIB_SEL.clear(); renderLibrary(); }
function libSelectAll(){
  const list=libFiltered(); const allSel=list.length && list.every(m=>LIB_SEL.has(m.id));
  list.forEach(m=> allSel?LIB_SEL.delete(m.id):LIB_SEL.add(m.id)); renderLibrary();
}
function libDeleteSelected(){
  const ids=[...LIB_SEL]; if(!ids.length){ toast("Nothing selected."); return; }
  if(!confirm("Delete "+ids.length+" text"+(ids.length>1?"s":"")+"?")) return;
  api("/api/library/delete_bulk",{method:"POST",headers:{"Content-Type":"application/json"},
      body:JSON.stringify({ids})}).then(r=>r.json()).then(j=>{
    if(ids.includes(ST.tid)){ stop(); ST.tid=""; }
    LIB_SEL.clear(); LIB_SELECTING=false; loadLibrary();
    toast("Deleted "+(j.deleted||ids.length)+".");
  }).catch(()=>toast("Could not delete."));
}
function libDeleteAll(){
  const n=LIB_CACHE.length; if(!n){ toast("Archive is empty."); return; }
  if(!confirm("Delete ALL "+n+" saved text"+(n>1?"s":"")+"? This cannot be undone.")) return;
  api("/api/library/delete_all",{method:"POST"}).then(r=>r.json()).then(j=>{
    stop(); ST.tid=""; LIB_SEL.clear(); LIB_SELECTING=false; loadLibrary();
    toast("Deleted all "+(j.deleted||n)+".");
  }).catch(()=>toast("Could not delete."));
}
function loadLibrary(){
  LIB_SELECTING=false; LIB_SEL.clear();
  api("/api/library").then(r=>r.json()).then(list=>{
    LIB_CACHE = list||[]; renderLibrary();
  });
}
function mkBtn(txt,cls,fn){ const b=document.createElement("button");
  b.className=cls; b.textContent=txt; b.onclick=fn; return b; }
function openText(tid){ api("/api/library/"+tid).then(r=>r.json())
  .then(p=>openPayload(p, ST.autoplay)); }
function delText(tid,title){
  if(!confirm('Delete "'+(title||"this text")+'" ?')) return;
  api("/api/library/"+tid+"/delete",{method:"POST"}).then(()=>{
    if(tid===ST.tid){ stop(); ST.tid=""; } loadLibrary(); toast("Deleted.");
  });
}


function updatePasteHint(){
  { const b=$("#pasteBox");
    if(b) b.classList.toggle("port", !(b.value||"").trim()); }
  const n = $("#pasteBox").value.length;
  $("#pasteHint").textContent = n ? (n+" chars") : "";
}

/* ---------- persist settings ---------- */
/* ---------- keeping settings ----------
   The saving was debounced by a quarter second, which is right for a slider
   being dragged and wrong for everything else, because on Android a tab that
   goes to the background is FROZEN. Pending timers do not run. Switch away
   from Chrome, or lock the phone, within that quarter second and the change
   is simply gone, which is exactly what "my settings are not remembered"
   looks like from the outside.

   So: the timer still coalesces a burst of changes, but the state is also
   flushed the moment the page is hidden or closed, and that flush uses
   sendBeacon, which exists for precisely this and is delivered by the browser
   even as the page is being torn down. A normal fetch at that moment is
   allowed to be abandoned; a beacon is not.

   The settings live in one file, ~/.maread-web/web_state.json, inside Termux
   private storage. Nothing else on the phone can read or write it, and it is
   carried out and put back whenever the app is reinstalled. */
let persistT=null, persistDue=null;

/* NOTHING may be saved until the saved settings have been read back and put
   into ST. This is not a nicety, it was the bug.
   bind() makes every control live at the very top of boot, but ST is not
   filled in until five requests have come back, one of which asks Speechify
   for its catalogue and can take seconds on a poor connection. In that window
   the interface is running on FACTORY DEFAULTS, and any of the thirty four
   places that call persist() would write those defaults straight over the
   file. Change your settings, restart, touch one thing while it is still
   loading, and everything is back to how it shipped.
   So: the gate stays shut until boot has finished restoring. */
let booted = false;
function stateBody(){
  return JSON.stringify({volume:ST.volume, loop:ST.loop, size:ST.size, autoplay:ST.autoplay,
        focus:ST.focus, theme:ST.theme, font:ST.font, lineheight:ST.lineheight, wordhl:ST.wordhl,
        rgbSent:ST.rgbSent, rgbWord:ST.rgbWord, rgbFont:ST.rgbFont, rgbText:ST.rgbText,
        resume:ST.resume, fullOnPaste:!!ST.fullOnPaste, hideTabs:!!ST.hideTabs, mode:ST.mode||"read",
        floatPaste:!!ST.floatPaste, fpX:ST.fpX, fpY:ST.fpY,
        floatFull:!!ST.floatFull, ffX:ST.ffX, ffY:ST.ffY,
        floatSwap:!!ST.floatSwap, swapIsPlay:!!ST.swapIsPlay,
        fsX:ST.fsX, fsY:ST.fsY, adbMode:!!ST.adbMode});
}

/* Send it now, whatever else was pending. */
function persistNow(){
  if(!booted) return Promise.resolve();
  clearTimeout(persistT); persistT = null;
  const body = stateBody();
  persistDue = null;
  return api("/api/state", {method:"POST",
      headers:{"Content-Type":"application/json"}, body: body}).catch(()=>{});
}

/* The last chance saloon: the page is going away, so use the one transport
   that is guaranteed to leave. sendBeacon takes a Blob and needs no response,
   which is why it survives an unload when a fetch does not. */
function persistBeacon(){
  if(!booted || !persistDue) return;
  const body = persistDue;
  persistDue = null;
  clearTimeout(persistT); persistT = null;
  try{
    if(navigator.sendBeacon){
      const blob = new Blob([body], {type:"application/json"});
      if(navigator.sendBeacon("/api/state", blob)) return;
    }
  }catch(e){}
  /* no beacon, or it refused: a keepalive fetch is the next best thing */
  try{
    fetch("/api/state", {method:"POST", body: body, keepalive: true,
      headers:{"Content-Type":"application/json"}}).catch(()=>{});
  }catch(e){}
}

function persist(){
  if(!booted) return;                /* see the note above: this is the bug */
  persistDue = stateBody();          /* remember it BEFORE the timer, so a
                                        freeze cannot lose what was pending */
  clearTimeout(persistT);
  persistT = setTimeout(()=>{
    persistT = null;
    const body = persistDue; persistDue = null;
    if(!body) return;
    api("/api/state",{method:"POST",headers:{"Content-Type":"application/json"},
      body: body}).catch(()=>{ persistDue = body; });
  }, 250);
}

/* Every way a phone can take the page away. visibilitychange is the reliable
   one on Android; pagehide covers the tab actually closing; blur catches the
   app switcher on some builds. All three are cheap and idempotent. */
function wirePersistFlush(){
  document.addEventListener("visibilitychange", ()=>{
    if(document.visibilityState === "hidden") persistBeacon();
  });
  window.addEventListener("pagehide", persistBeacon);
  window.addEventListener("beforeunload", persistBeacon);
  window.addEventListener("blur", persistBeacon);
}

/* ---------- wire up ---------- */
/* press and hold on a stepper: wait a moment so a plain tap stays a tap, then
   repeat, quickening after the first second */
function holdRepeat(btn, fn){
  let start=null, tick=null, n=0;
  const stop = ()=>{ clearTimeout(start); clearInterval(tick);
                     start=null; tick=null; n=0; };
  btn.addEventListener("pointerdown", ()=>{
    stop();
    start = setTimeout(()=>{
      tick = setInterval(()=>{ n++; fn(); if(n===12){ clearInterval(tick);
        tick = setInterval(fn, 45); } }, 95);
    }, 420);
  });
  ["pointerup","pointerleave","pointercancel"].forEach(ev=>
    btn.addEventListener(ev, stop));
}

function bind(){
  $("#pasteRead").onclick = readPasted;
  $("#clearBtn").onclick = ()=>{ $("#pasteBox").value=""; updatePasteHint(); };
  $("#pasteBox").addEventListener("input", updatePasteHint);

  /* Pressing the time clears the session and puts it back to zero. Nothing is
     lost by it: every text that was read is already in the Archive below. */
  { const clearIt = ()=>{ doneReset(); toast("Cleared. The text is in your Archive."); };
    const a=$("#counter");
    if(a) a.onclick = clearIt;
  }

  /* The empty box IS the paste button. A tap on it, when there is nothing in
     it, takes the clipboard and starts reading, and the keyboard is kept out
     of the way because typing was plainly not the intention. Once there is
     text in the box it behaves like any other box again. */
  { const box=$("#pasteBox");
    if(box) box.addEventListener("click", (e)=>{
      if((box.value||"").trim()) return;         /* has text: leave it alone */
      e.preventDefault();
      try{ box.blur(); }catch(_){}
      pasteFromClipboard();
    });
  }

  $("#playBtn").onclick = togglePlay;
  { const b=$("#nextBtn"); if(b) b.onclick = next; }
  $("#prevBtn").onclick = prev;
  /* the text is scrolled, not swiped */
  $("#loopBtn").onclick = ()=>{ ST.loop=!ST.loop; refreshToggles(); persist();
      toast("Loop "+(ST.loop?"on":"off")); };

  /* every stepper repeats while held down, so a long way is one press, not
     twenty, while a single tap stays a single fine nudge */
  document.querySelectorAll("[data-step]").forEach(b=>{
    const go = ()=> step(b.dataset.step, parseInt(b.dataset.d,10));
    b.onclick = go;
    holdRepeat(b, go);
  });
  wireFloatTogs();
  $("#volRange").addEventListener("input", e=>{
    ST.volume = parseInt(e.target.value,10); applyVolume(); persist();
  });

  { const b=$("#fsBtn"), x=$("#fsOut");
    if(b) b.onclick = ()=> enterFull(false);
    if(x) x.onclick = leaveFull;
  }
  { const b=$("#chromeTog");
    if(b) b.onclick = ()=>{
      const mode = (ST.browser === "auto") ? "chrome" : "auto";
      api("/api/browser", {method:"POST",
          headers:{"Content-Type":"application/json"},
          body: JSON.stringify({mode: mode})})
        .then(r=>r.json()).then(d=>{
          ST.browser = d.mode || mode; refreshToggles();
          toast(ST.browser === "chrome" ? "Chrome from now on"
                                        : "Whatever the phone prefers");
        }).catch(()=> toast("Could not save that."));
    };
  }
  { const b=$("#adbTog");
    if(b) b.onclick = ()=>{
      ST.adbMode = !ST.adbMode;
      refreshToggles(); persistNow();
      /* persistNow, not persist: this is read by the LAUNCHER on the next
         run, out of the settings file, so it has to be on disk before the
         app is closed rather than a quarter second later. */
      toast(ST.adbMode ? "ADB comes up on the next start"
                       : "ADB will be left alone on the next start");
    };
  }
  { const c=$("#catchGo"), x=$("#catchCancel"), b=$("#catchBox");
    if(c) c.onclick = catcherTake;
    if(x) x.onclick = closeCatcher;
    if(b){
      /* the instant something lands, go. No second press. */
      b.addEventListener("paste", ()=> setTimeout(catcherTake, 30));
      b.addEventListener("input", ()=>{ if((b.value||"").length > 40) catcherTake(); });
    }
    const w=$("#catchWrap");
    if(w) w.addEventListener("click",(e)=>{ if(e.target===w) closeCatcher(); });
  }
  document.querySelectorAll("#modeRow .modebtn, #offModeRow .modebtn")
    .forEach(b => { b.onclick = ()=> setMode(b.dataset.mode); });
  { const b=$("#hideTabsTog");
    if(b) b.onclick = ()=>{
      ST.hideTabs = !ST.hideTabs;
      refreshToggles(); persist();
      toast(ST.hideTabs ? "Tabs hidden, the gear stays" : "Tabs back");
    };
  }
  { const b=$("#fullPasteTog");
    if(b) b.onclick = ()=>{
      ST.fullOnPaste = !ST.fullOnPaste;
      refreshToggles(); persist();
      toast(ST.fullOnPaste ? "A paste goes full screen"
                           : "A paste stays in the normal view");
    };
  }
  $("#autoplayTog").onclick = ()=>{ ST.autoplay=!ST.autoplay; refreshToggles(); persist(); };
  $("#focusTog").onclick = ()=>{ ST.focus=!ST.focus; refreshToggles(); persist(); };

  $("#backdrop").onclick = closeSheet;
  { const x=$("#sheetX"); if(x) x.onclick = closeSheet; }
  document.querySelectorAll("#themeChips .chip").forEach(c=>
    c.onclick = ()=>{ ST.theme=c.dataset.theme; applyTheme(); persist(); });
  document.querySelectorAll("#fontChips .chip").forEach(c=>
    c.onclick = ()=>{ ST.font=c.dataset.font; applyFont(); persist(); });
  $("#wordExp").onclick = ()=>{ ST.wordhl=!ST.wordhl; applyWordHl(); persist();
      toast(ST.wordhl ? "Word highlight on" : "Word highlight off"); };
  document.querySelectorAll('.rgbrow input[data-rgb]').forEach(inp=>{
    const key=inp.dataset.rgb, i=+inp.dataset.i;
    const ensure = ()=>{ if(key==="text" && !Array.isArray(ST.rgbText)) ST.rgbText = themeTextRgb().slice(); };
    inp.oninput = ()=>{
      if(inp.value==="") return;            // let the field be empty mid-typing
      ensure(); rgbArr(key)[i] = clamp255(inp.value);
      applyHiColors(); persist();
    };
    inp.onchange = ()=>{                     // on blur, normalise the field
      ensure(); const v = clamp255(inp.value); rgbArr(key)[i] = v; inp.value = v;
      applyHiColors(); persist();
    };
  });
  { const ta=$("#textAuto"); if(ta) ta.onclick = ()=>{ ST.rgbText=null; applyHiColors(); persist(); }; }
  document.addEventListener("keydown", e=>{
    if(e.target.tagName==="TEXTAREA"||e.target.tagName==="INPUT") return;
    const k = e.key.toLowerCase();
    /* P works in every view, including Home: take the clipboard, replace the
       box, start reading. Play/pause is the spacebar now that P is taken.
       Cmd-P and Ctrl-P are left alone so Print still works. */
    if(k==="p" && !e.metaKey && !e.ctrlKey && !e.altKey){
      e.preventDefault(); pasteFromClipboard(); return;
    }
    if($("#readerView").classList.contains("hidden")) return;
    if(k===" "){ e.preventDefault(); togglePlay(); }
    else if(k===","||k==="arrowleft"){ prev(); }
    else if(k==="."||k==="arrowright"){ next(); }
    else if(k==="s"){ stop(); }
    else if(k==="z"){ ST.loop=!ST.loop; refreshToggles(); persist(); }
    else if(k==="-"||k==="_"){ step("size",-1); }     // shrink text
    else if(k==="="||k==="+"){ step("size",1); }      // enlarge text
    else if(k==="["){ window.MAV && MAV.speed(-1); }
    else if(k==="]"){ window.MAV && MAV.speed(1); }
    else if(k==="0"){ const on=ST.playing; window.MAV && MAV.step(-1e9); if(on) resume(); }        // back to the first sentence
    else if(k==="enter"){ toggleImmersive(false); }   // same as a centre double tap
    else if(k==="f"){ ST.focus=!ST.focus; refreshToggles(); persist(); }
    else if(k==="t"){ const i=(THEMES.indexOf(ST.theme)+1)%THEMES.length;
                      ST.theme=THEMES[i]; applyTheme(); persist(); }
    else if(k==="a"||k==="g"){ openSheet(); }
    else if(k==="h"){ doneReset(); }
  });
}

/* ---------- boot ---------- */

/* ================= v4: exclusive playback, fullscreen, player jump ========= */
/* Only one thing may speak at a time. Starting either player silences the
   other; opening a new text stops whatever was playing before. */
function markSession(){
  const has = !!(ST.sentences && ST.sentences.length);
  document.body.classList.toggle("hassession", has);
}
function jumpToPlayer(){
  if((ST.sentences||[]).length){ showReader(); return; }
  toast("Nothing is loaded yet.");
}
/* ---------- fullscreen reading ---------- */
/* ---------- read, text, edit ----------
   READ is the app as it has always been: it speaks, and the word lights up.
   TEXT strips every colour and marker so the page can simply be read with the
   eye, scrolling like any article.
   EDIT makes the text itself editable, to cut a header off or fix a mistype
   before reading it.
   Play belongs to READ alone: in the other two there is nothing to follow,
   and a voice talking over an edit is a nuisance rather than a feature. */
function setMode(m){
  /* READ IS THE ONLY MODE NOW. The buttons are gone, so nothing can ask for
     text or edit any more, but a settings file written by an older version
     still can, and it would arrive in a mode with no way out of it. Anything
     that is not read becomes read, here, once, at the door. */
  m = "read";
  if(m !== "read" && ST.playing){ try{ pause(); }catch(e){} }
  if(ST.mode === "edit" && m !== "edit") commitEdit();
  ST.mode = m;
  document.body.classList.toggle("mode-text", m === "text");
  document.body.classList.toggle("mode-edit", m === "edit");
  document.querySelectorAll("#modeRow .modebtn, #offModeRow .modebtn")
    .forEach(b => b.classList.toggle("on", b.dataset.mode === m));
  applyEditable();
  persist();
}
function applyEditable(){
  const on = (ST.mode === "edit");
  const box = $("#mdEdit"), doc = $("#doc");
  /* A Markdown text is edited AS MARKDOWN. Making the rendered HTML
     contentEditable would let a heading be typed into and then, on commit,
     read back as flat text with every marker already consumed - the
     formatting would quietly disappear the first time anything was fixed. */
  const mdEdit = on && MD.on;
  if(box){
    box.classList.toggle("on", mdEdit);
    if(mdEdit && box.value !== ST.source) box.value = ST.source || "";
  }
  if(doc) doc.classList.toggle("mdhidden", mdEdit);
  ["#doc"].forEach(sel => {
    const el = $(sel); if(!el) return;
    try{
      /* Only ever the PLAIN document becomes editable in place. */
      el.contentEditable = (on && !(sel === "#doc" && MD.on)) ? "true" : "false";
      el.spellcheck = false;
    }catch(e){}
  });
}
/* Leaving EDIT keeps what was typed: the text is read back out of the page,
   saved as a new text, and re-split into sentences so it can be spoken. */
function commitEdit(){
  /* Markdown: what was edited is the SOURCE, so that is what is committed,
     and it goes back through the same road a paste takes - parsed, wrapped,
     re-split - so the formatting and the highlight both come back. */
  if(MD.on){
    const ta = $("#mdEdit"); if(!ta) return;
    const t = (ta.value || "").replace(/\u00a0/g, " ");
    if(!t.trim()) return;
    if(t === (ST.source || "")) return;    /* nothing was actually changed */
    const box = $("#pasteBox"); if(box) box.value = t;
    readTextNow(t);
    return;
  }
  const el = $("#doc"); if(!el) return;
  const t = (el.innerText || "").replace(/\u00a0/g, " ").trim();
  if(!t) return;
  const was = (ST.sentences || []).join(" ").trim();
  if(t === was) return;                    /* nothing was actually changed */
  const box = $("#pasteBox"); if(box) box.value = t;
  readTextNow(t);
}

function setFullread(on){
  document.body.classList.toggle("fullread", !!on);
  paintFloat();
}

/* ---------- real full screen ----------
   Hiding our own header was never going to be enough: the browser's own
   furniture is not ours to hide. The Fullscreen API is, and it must be asked
   for inside the gesture that wanted it, which is why the request goes out
   before the clipboard is read rather than after.

   It is still not bulletproof, because Chrome will put its bar back on a
   gesture it does not like. The one thing that truly cannot be undone is
   installing to the home screen: a standalone window has no browser interface
   to pin anything to. The manifest is there for that, and Settings says so. */
function fsElement(){
  return document.fullscreenElement || document.webkitFullscreenElement || null;
}
/* Installed to the home screen there is no browser tab, so there is nothing
   to hide and no reason to ask for full screen at all. That matters for one
   reason above all: asking is what makes Chrome throw up its own banner
   saying how to leave full screen, and that banner belongs to the browser,
   sits above the page, and cannot be touched or dismissed from here. No
   request, no banner. In a plain tab the request is still needed, and the
   banner comes with it whether we like it or not. */
function isStandalone(){
  try{
    if(window.navigator && window.navigator.standalone) return true;
    return window.matchMedia("(display-mode: standalone)").matches ||
           window.matchMedia("(display-mode: fullscreen)").matches ||
           window.matchMedia("(display-mode: minimal-ui)").matches;
  }catch(e){ return false; }
}
function reqFull(){
  if(isStandalone()) return true;      /* already our own window */
  const el = document.documentElement;
  const f = el.requestFullscreen || el.webkitRequestFullscreen ||
            el.webkitRequestFullScreen || el.mozRequestFullScreen ||
            el.msRequestFullscreen;
  if(!f) return false;
  try{
    const r = f.call(el, {navigationUI: "hide"});
    if(r && r.catch) r.catch(()=>{});
    return true;
  }catch(e){
    try{ const r2 = f.call(el); if(r2 && r2.catch) r2.catch(()=>{}); return true; }
    catch(_){ return false; }
  }
}
function dropFull(){
  const f = document.exitFullscreen || document.webkitExitFullscreen ||
            document.webkitCancelFullScreen || document.mozCancelFullScreen ||
            document.msExitFullscreen;
  if(!f) return;
  try{ const r = f.call(document); if(r && r.catch) r.catch(()=>{}); }catch(e){}
}

/* Full screen IS reading. Going in starts the voice, coming out stops it,
   because that is the one gesture the whole workflow turns on. */
function enterFull(play){
  reqFull();
  setFullread(true);
  if(play !== false && !ST.playing && ST.sentences && ST.sentences.length){
    try{ resume(); }catch(e){}
  }
}
function leaveFull(){
  dropFull();
  setFullread(false);
  if(ST.playing){ try{ pause(); }catch(e){} }
}
/* The system can drop us out of full screen on its own: the back gesture, a
   notification, a swipe Chrome decided it liked. Treat that exactly like
   pressing the button, or the app would carry on reading into a page the
   person has already left. */
function wireFsWatch(){
  const onChange = ()=>{
    const on = !!fsElement();
    if(!on && document.body.classList.contains("fullread")){
      setFullread(false);
      if(ST.playing){ try{ pause(); }catch(e){} }
    } else if(on){
      setFullread(true);
    }
  };
  ["fullscreenchange","webkitfullscreenchange","mozfullscreenchange",
   "MSFullscreenChange"].forEach(e=> document.addEventListener(e, onChange));
}
function isFullread(){ return document.body.classList.contains("fullread"); }
/* The gesture that opens the book also closes it. A double tap in the middle
   of the page strips away every control and starts speaking; a double tap in
   the same place puts the controls back and pauses, so you always finish
   where you stopped reading. */
function inCenterZone(x, y){
  const w = window.innerWidth, h = window.innerHeight;
  return x > w*0.27 && x < w*0.73 && y > h*0.30 && y < h*0.70;
}
function toggleImmersive(){
  const on = !isFullread();
  setFullread(on);
  if(on) resume(); else pause();
}
function toggleFullread(){ toggleImmersive(false); }
/* ---------- THE ONE GESTURE ON THE TEXT ----------
   A tap steps one sentence on. Anywhere on the reading area, immersive or
   not, on a word or in the margin beside it, in either reader.

   It used to mean three different things at once - jump to THIS sentence out
   at the edges, play/pause on the sentence already speaking, play/pause
   everywhere once immersive - and you could not perform it without first
   working out which of the three you were about to get. One text, one tap,
   one meaning. Play and pause moved out to the floating button, which is the
   only control that survives immersive and so is reachable from wherever the
   tap is now busy.

   Two things still have to be told apart from it.

   A DOUBLE tap in the middle still opens and closes immersive, so a tap that
   lands in the centre is held back a quarter of a second in case a second one
   follows; it must not also skip a sentence on the way in. A tap anywhere
   else fires at once, because nothing is waiting on it.

   And a finger that MOVED was scrolling, not tapping. That guard is the whole
   reason a tap is allowed to mean something everywhere: without it, every
   flick of a long text would skip a sentence, which is the accident the old
   code went out of its way to avoid by claiming as little of the screen as it
   could. Claim the screen, then be strict about what counts as a tap. */
const TAP_SLOP = 12;          /* px a finger may drift and still be a tap */
const TAP_WAIT = 260;         /* ms a centre tap waits for its twin */
function wireCenterTaps(scrollSel, isOffline){
  const sc=$(scrollSel); if(!sc) return;
  let tapT=null, downX=0, downY=0, moved=false;
  sc.addEventListener("pointerdown", (e)=>{
    downX=e.clientX; downY=e.clientY; moved=false;
  }, true);
  sc.addEventListener("pointermove", (e)=>{
    if(moved) return;
    if(Math.abs(e.clientX-downX) > TAP_SLOP ||
       Math.abs(e.clientY-downY) > TAP_SLOP) moved=true;
  }, true);
  sc.addEventListener("click", (e)=>{
    const step = next;
    /* Editing the source is typing, not reading, and a thing that is itself a
       control answers for itself. Neither is our gesture. */
    if(document.body.classList.contains("mode-edit")) return;
    if(e.target && e.target.closest &&
       e.target.closest("textarea, input, select, button, a")) return;
    if(moved){ moved=false; return; }      /* that was a scroll */

    e.stopPropagation(); e.preventDefault();
    const inZ = inCenterZone(e.clientX, e.clientY);
    if(tapT){                              /* second tap inside the window */
      clearTimeout(tapT); tapT=null;
      if(inZ){ toggleImmersive(isOffline); return; }
    }
    if(!inZ){ step(); return; }            /* nothing waits on an edge tap */
    tapT=setTimeout(()=>{ tapT=null; step(); }, TAP_WAIT);
  }, true);
}
/* ---------- clipboard paste ---------- */
/* Quick turnaround: a new text should cost one action, not four. Paste
   REPLACES whatever was in the box (it used to append) and starts reading
   straight away, so pasting is the whole gesture. Reachable three ways: the
   Paste button, the P key from anywhere, and Read for text typed by hand. */
function readTextNow(text){
  if(!text || !text.trim()){ toast("Nothing to read."); return; }
  setStatus("Preparing...");
  api("/api/prepare", {method:"POST", headers:{"Content-Type":"application/json"},
       body: prepareBody(text)})
    .then(r=>r.json().then(j=>({ok:r.ok,j})))
    .then(({ok,j})=>{
      if(!ok){ toast(j.error||"Could not prepare."); return; }
      $("#pasteBox").value=""; updatePasteHint();
      openPayload(j, true);          /* always play: that is the point */
    }).catch(()=>toast("Server error."));
}
/* Whatever arrives, from whichever route, ends the same way: it REPLACES
   what was loaded and starts speaking from the beginning. */
function acceptPaste(t){
  if(!t || !t.trim()) return false;
  const box=$("#pasteBox");
  if(box){ box.value = t; }
  if(typeof updatePasteHint==="function") updatePasteHint();
  readTextNow(t);
  return true;
}
/* If the clipboard came back empty, or the catcher was cancelled, we are
   sitting in a full screen we asked for and never used. Come back out. */
function unwindFull(){
  if(document.body.classList.contains("fullread") &&
     !(ST.sentences && ST.sentences.length)){
    dropFull(); setFullread(false);
  }
}

/* The catcher: the path that cannot fail, because it is only a text field.
   Opened whenever the quick way is refused. */
function openCatcher(){
  const w=$("#catchWrap"), b=$("#catchBox");
  if(!w || !b) { toast("Paste into the box on the Read tab."); return; }
  b.value = "";
  w.classList.add("on");
  setTimeout(()=>{ try{ b.focus(); }catch(e){} }, 40);
}
function closeCatcher(){
  const w=$("#catchWrap"); if(w) w.classList.remove("on");
  const b=$("#catchBox"); if(b){ try{ b.blur(); }catch(e){} }
  unwindFull();
}
function catcherTake(){
  const b=$("#catchBox"); if(!b) return;
  const t=b.value;
  if(!t || !t.trim()){ toast("Nothing there yet."); return; }
  closeCatcher(); acceptPaste(t);
}

/* One press, the quick way first. If the browser will not give up the
   clipboard, fall through to the catcher instead of shrugging. */
function pasteFromClipboard(){
  if(!(navigator.clipboard && navigator.clipboard.readText)){
    openCatcher(); return;
  }
  let settled = false;
  const fallback = ()=>{ if(!settled){ settled = true; openCatcher(); } };
  try{
    navigator.clipboard.readText().then(t=>{
      if(settled) return;
      settled = true;
      if(!acceptPaste(t)) openCatcher();
    }).catch(fallback);
  }catch(e){ fallback(); return; }
  /* Some browsers neither resolve nor reject: they simply never answer,
     which is what makes a press feel like nothing happened at all. */
  setTimeout(fallback, 1200);
}

/* ---------- the floating P ---------- */
/* Both floaters share the drag, the clamp and the remembering. The only
   things that differ are which element, which two numbers it stores, and what
   a press does, so those are the only things passed in. */
function clampFloatEl(el, x, y){
  const s=(el&&el.offsetWidth)||56;
  const w=window.innerWidth, h=window.innerHeight;
  return [Math.max(4, Math.min(w-s-4, x)), Math.max(4, Math.min(h-s-4, y))];
}
function wireDrag(el, onPress, save){
  if(!el) return;
  let sx=0, sy=0, ox=0, oy=0, moved=false, id=null;
  el.addEventListener("pointerdown",(e)=>{
    id=e.pointerId; moved=false; sx=e.clientX; sy=e.clientY;
    const r=el.getBoundingClientRect(); ox=sx-r.left; oy=sy-r.top;
    try{ el.setPointerCapture(id); }catch(_){}
    el.classList.add("moving");
  });
  el.addEventListener("pointermove",(e)=>{
    if(id===null || e.pointerId!==id) return;
    if(!moved && Math.abs(e.clientX-sx)+Math.abs(e.clientY-sy) < 7) return;
    moved=true;
    const [x,y]=clampFloatEl(el, e.clientX-ox, e.clientY-oy);
    el.style.left=x+"px"; el.style.top=y+"px";
  });
  const done=(e)=>{
    if(id===null) return;
    try{ el.releasePointerCapture(id); }catch(_){}
    id=null; el.classList.remove("moving");
    if(moved){
      const r=el.getBoundingClientRect();
      save(r.left/Math.max(1,window.innerWidth),
           r.top/Math.max(1,window.innerHeight));
      persist();
    } else {
      onPress();
    }
  };
  el.addEventListener("pointerup", done);
  el.addEventListener("pointercancel", done);
}
function placeFloatF(){
  const el=$("#floatF"); if(!el) return;
  const fx=(typeof ST.ffX==="number")?ST.ffX:0.82;
  const fy=(typeof ST.ffY==="number")?ST.ffY:0.58;
  const [x,y]=clampFloatEl(el, fx*window.innerWidth, fy*window.innerHeight);
  el.style.left=x+"px"; el.style.top=y+"px";
}
/* ITS ONLY JOB. In full screen it leaves and pauses, exactly as the P does,
   so the two never disagree about what leaving means. Out of full screen it
   asks for the browser's full screen inside the gesture, which is the only
   moment the request is allowed. */
function floatFullPress(){
  if(document.body.classList.contains("fullread")){ leaveFull(); return; }
  reqFull();
  setFullread(true);
}
function wireFloatF(){
  const el=$("#floatF"); if(!el) return;
  placeFloatF();
  wireDrag(el, floatFullPress, (x,y)=>{ ST.ffX=x; ST.ffY=y; });
}
function placeFloatS(){
  const el=$("#floatS"); if(!el) return;
  const fx=(typeof ST.fsX==="number")?ST.fsX:0.82;
  const fy=(typeof ST.fsY==="number")?ST.fsY:0.44;
  const [x,y]=clampFloatEl(el, fx*window.innerWidth, fy*window.innerHeight);
  el.style.left=x+"px"; el.style.top=y+"px";
}

/* Play and pause, for whichever reader is showing. */
function floatPlayPress(){
  togglePlay();
}
/* The button wears the state it will put you in, the same way the one on the
   player bar does: a triangle while it is silent, two bars while it speaks.
   Both readers funnel their icon through here, so the floater and the bar can
   never disagree about whether sound is coming out. */
function syncFloatPlay(){
  const el=$("#floatS"); if(!el) return;
  const on = !!ST.playing;
  el.innerHTML = on ? ICON_PAUSE : ICON_PLAY;
  el.title = (on ? "Pause" : "Play") + ". Drag to move.";
}
function wireFloatS(){
  const el=$("#floatS"); if(!el) return;
  placeFloatS();
  wireDrag(el, floatPlayPress, (x,y)=>{ ST.fsX=x; ST.fsY=y; });
  syncFloatPlay();
}
function clampFloat(x, y){
  const el=$("#floatP"); const s=(el&&el.offsetWidth)||56;
  const w=window.innerWidth, h=window.innerHeight;
  return [Math.max(4, Math.min(w-s-4, x)), Math.max(4, Math.min(h-s-4, y))];
}
function placeFloat(){
  const el=$("#floatP"); if(!el) return;
  const w=window.innerWidth, h=window.innerHeight;
  const fx=(typeof ST.fpX==="number")?ST.fpX:0.82, fy=(typeof ST.fpY==="number")?ST.fpY:0.72;
  const [x,y]=clampFloat(fx*w, fy*h);
  el.style.left=x+"px"; el.style.top=y+"px";
}
const FS_GLYPH = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor"' +
  ' stroke-width="2" stroke-linecap="round" stroke-linejoin="round">' +
  '<path d="M8 3H5a2 2 0 0 0-2 2v3M16 3h3a2 2 0 0 1 2 2v3' +
  'M8 21H5a2 2 0 0 1-2-2v-3M16 21h3a2 2 0 0 0 2-2v-3"/></svg>';

/* One button, two faces, because it is one loop: paste, read, come back out,
   paste the next. Out of full screen it offers the clipboard. In full screen
   the clipboard is not what you want, leaving is. */
function paintFloat(){
  const el=$("#floatP"); if(!el) return;
  /* P STAYS P. It used to become the exit glyph inside full screen, which
     made two buttons that both left full screen and no way to paste a second
     article without leaving first. Leaving is the dot's one job; pasting is
     P's one job; neither borrows the other's. */
  el.innerHTML = "P";
  el.title = "Paste and read. Drag to move.";
}
function floatPress(){
  /* No early return for full screen any more: pasting a fresh article while
     already in full screen is the whole point of reading this way. */
  /* The app always opens normal. Full screen is a consequence of PASTING, not
     of launching, and only when asked for: reading a fresh article is the
     moment the furniture stops helping, and it is a moment he chose.

     When it is wanted, ask HERE, inside the gesture, before anything async.
     Requested after the clipboard resolves it would be refused, because the
     user activation is spent by then. */
  if(ST.fullOnPaste && !document.body.classList.contains("fullread")){
    reqFull();
    setFullread(true);
  }
  pasteFromClipboard();
}
function wireFloat(){
  const el=$("#floatP"); if(!el) return;
  paintFloat();
  let sx=0, sy=0, ox=0, oy=0, moved=false, id=null;
  el.addEventListener("pointerdown",(e)=>{
    id=e.pointerId; moved=false;
    sx=e.clientX; sy=e.clientY;
    const r=el.getBoundingClientRect(); ox=sx-r.left; oy=sy-r.top;
    try{ el.setPointerCapture(id); }catch(_){}
    el.classList.add("moving");
  });
  el.addEventListener("pointermove",(e)=>{
    if(id===null || e.pointerId!==id) return;
    if(!moved && Math.abs(e.clientX-sx)+Math.abs(e.clientY-sy) < 7) return;
    moved=true;
    const [x,y]=clampFloat(e.clientX-ox, e.clientY-oy);
    el.style.left=x+"px"; el.style.top=y+"px";
  });
  const done=(e)=>{
    if(id===null) return;
    try{ el.releasePointerCapture(id); }catch(_){}
    id=null; el.classList.remove("moving");
    if(moved){
      /* remember where the thumb wants it, as a fraction so it survives a
         turn of the phone */
      const r=el.getBoundingClientRect();
      ST.fpX = r.left/Math.max(1,window.innerWidth);
      ST.fpY = r.top/Math.max(1,window.innerHeight);
      persist();
    } else {
      floatPress();               /* a press, not a drag */
    }
  };
  el.addEventListener("pointerup", done);
  el.addEventListener("pointercancel", done);
  window.addEventListener("resize", ()=>{ placeFloat(); placeFloatF(); placeFloatS(); });
  placeFloat();
}






function bindV2(){
  document.querySelectorAll("#tabs .tab").forEach(t=>{
    if(t.id==="playerJump"){ t.onclick=jumpToPlayer; return; }
    t.onclick=()=>goTab(t.dataset.tab); });
  $("#gearCorner").onclick=openSheet;
  $("#pasteTab").onclick=()=>{ showHome(); pasteFromClipboard(); };
  wireCenterTaps("#readerScroll", false);
  /* One handler for both reading views and for the trackpad. It finds its own
     scroller from the target, so a third reading surface would be covered by
     the day it exists, without a line here. */
  wirePinch();
  $("#libSearch").addEventListener("input", renderLibrary);

  $("#libSelToggle").onclick=libSelectToggle;
  $("#libSelAll").onclick=libSelectAll;
  $("#libDelSel").onclick=libDeleteSelected;
  $("#libDelAll").onclick=libDeleteAll;

  const rt=$("#resumeTog"); if(rt) rt.onclick=()=>{ ST.resume=!ST.resume;
    refreshToggles(); persist(); };
}

function boot(){
  bind();
  /* one source of truth for the version: the Help span, copied up into
     the Settings sheet so the number is never typed twice */
  const _v = $("#appVer"), _vt = $("#appVerTop");
  if(_v && _vt) _vt.textContent = _v.textContent;
  Promise.all([
    api("/api/state").then(r=>r.json()),
    api("/api/browser").then(r=>r.json()).catch(()=>({mode:"chrome"})),
  ]).then(([st, br])=>{
    ST.browser = (br && br.mode) || "chrome";
    ST.fullOnPaste = (st.fullOnPaste === undefined) ? true : !!st.fullOnPaste;
    ST.hideTabs = !!st.hideTabs;
    /* EDIT is never restored: coming back into a text editor you did not ask
       for is a surprise, and an unsaved edit from a previous session is not
       something to pretend to remember. */
    ST.mode = (st.mode === "text") ? "text" : "read";
    ST.floatPaste = (st.floatPaste === undefined) ? true : !!st.floatPaste;
    ST.floatFull = (st.floatFull !== false);
    if(typeof st.ffX === "number") ST.ffX = st.ffX;
    if(typeof st.ffY === "number") ST.ffY = st.ffY;
    ST.floatSwap = (st.floatSwap !== false);
    /* ONE-TIME MIGRATION. This floater used to switch Android apps: a job
       that needed a privileged shell, so plenty of people met it as a dim
       button that did nothing and switched it off. It is play and pause now,
       and since a tap on the text means "next sentence" it is the only pause
       there is once you are immersive. So it comes back on once, for anyone
       who turned the OLD job off, and the flag then stops us ever overruling
       the choice again - after this, off means off.

       Nothing is saved from here: persist() is deaf until boot finishes. It
       does not need to be. The flag rides out on the next save of anything,
       and switching this button off is itself a save, so the one action that
       would make a second migration wrong is the very action that prevents
       it. */
    if(!st.swapIsPlay){ ST.floatSwap = true; }
    ST.swapIsPlay = true;
    ST.adbMode = (st.adbMode !== false);
    if(typeof st.fsX === "number") ST.fsX = st.fsX;
    if(typeof st.fsY === "number") ST.fsY = st.fsY;
    if(typeof st.fpX === "number") ST.fpX = st.fpX;
    if(typeof st.fpY === "number") ST.fpY = st.fpY;
    ST.volume = st.volume??100;
    ST.loop = !!st.loop;
    ST.size = sizeOf(st.size, 13); ST.autoplay = (st.autoplay!==false); ST.focus = !!st.focus;
    ST.theme = THEMES.includes(st.theme) ? st.theme : "night";
    ST.font = FONTS[st.font] ? st.font : "sans";
    ST.lineheight = st.lineheight || 3;
    ST.wordhl = st.wordhl!==false;
    const okRgb = (v,d)=> (Array.isArray(v)&&v.length===3) ? v.map(clamp255) : d.slice();
    ST.rgbSent = okRgb(st.rgbSent, [255,217,59]);
    ST.rgbWord = okRgb(st.rgbWord, [226,59,78]);
    ST.rgbFont = okRgb(st.rgbFont, [255,255,255]);
    ST.rgbText = (Array.isArray(st.rgbText) && st.rgbText.length===3) ? st.rgbText.map(clamp255) : null;
    mediaSetup(); wireFloat(); wireFloatF(); wireFloatS(); wireFsWatch(); wirePersistFlush();
    applyVolume(); applySize();
    applyFont(); applySpacing(); applyTheme(); applyWordHl(); applyHiColors();
    ST.resume = (st.resume!==false);
    /* Everything is restored. From here it is safe to write. */
    booted = true;
    bindV2(); refreshToggles(); setMode(ST.mode); showHome();
    const go = ()=> MAVstart(voicePage).then(applyVolume);
    if(window.MAVstart) go(); else addEventListener("mav-ready", go, {once:true});
    /* Deliberately nothing about full screen here. The app always opens in
       the normal view, whatever the setting says. Full screen belongs to the
       act of pasting, which is a gesture, which is also the only thing the
       browser will accept a full screen request from. Doing it at load would
       have been both unwanted and, in a tab, impossible. */
  }).catch(()=>{ setStatus("Could not reach the server."); });
}
boot();
</script>
<script type="module" src="/static/ma_voice.js"></script>
</body>
</html>
HTMLEOF

# marked, vendored whole and served from disk. 43 KB, self contained, no
# build step and no CDN: the phone is often offline and this is a local
# server. If this file were missing the page would simply find no parser
# and treat every text as plain, which is what every version before did.
# reading aloud: the Ebook Reader (Mantra) engine, copied unchanged into static/engine (tests/engine_test.py compares), and its host
mkdir -p "$APPDIR/static/engine"
cat > "$APPDIR/voice_host.py" << 'MAV_VOICE_HOST_EOF'
"""voice_host.py: the Mac side of the Ebook Reader's speech engine, for a page in a browser.

static/engine/speech.js is the Ebook Reader (Mantra)'s own file, unchanged. In that app Swift answers its messages
(app/Speech.swift); here this file does, message for message, with the same two sources and nothing else:
  live         Speechify, simba-3.2, Edmund or Beatrice (liveVoice), keys read from the key file, the next key when one is at its limit
  local, edge  the Voice Engine of this Mac, http://127.0.0.1:8837 POST /say (the one voice API; no engine lives here)
Each sentence is kept as mp3 + word marks, so nothing is made twice. A key is never logged and never sent to the page.
"""
import base64, hashlib, json, os, re, shutil, subprocess, threading, urllib.error, urllib.request
from concurrent.futures import ThreadPoolExecutor, TimeoutError as NotYet

SPEECHIFY = "https://api.sws.speechify.com/v1/audio/speech"
MODEL = "simba-3.2"
LIVE = [{"id": "edmund_32", "name": "Edmund"}, {"id": "beatrice_32", "name": "Beatrice"}]    # LIVE's voice, a setting of this host
ENGINE = os.environ.get("MANTRA_VOICE_URL", "http://127.0.0.1:8837")
ALL_SPENT = "Every Speechify key is at its limit."
HOME = os.path.expanduser("~")
CACHE = os.path.join(HOME, "Library", "Caches", "maread-web", "speech")
PREFS = os.path.join(HOME, ".maread-web", "voice_prefs.json")
KEY_FILE = os.path.join(HOME, ".maread-web", "speechify_api.txt")      # until he chooses another

_lock = threading.Lock()
_keys, _spent, _from = [], set(), None
_pool, _jobs = ThreadPoolExecutor(16), {}


def _http(url, body=None, headers=None, timeout=300):
    """(status, bytes); status 0 = nobody answered."""
    data = json.dumps(body).encode("utf-8") if body is not None else None
    req = urllib.request.Request(url, data=data, headers=dict({"Content-Type": "application/json"}, **(headers or {})))
    try:
        with urllib.request.urlopen(req, timeout=timeout) as r:
            return r.status, r.read()
    except urllib.error.HTTPError as e:
        return e.code, e.read()
    except Exception:
        return 0, b""


def _json(raw):
    try:
        return json.loads(raw)
    except Exception:
        return {}


# ---------- what is remembered ----------
def _saved():
    try:
        with open(PREFS, encoding="utf-8") as f:
            return json.load(f)
    except Exception:
        return {}


def _save(**kw):
    with _lock:
        d = dict(_saved(), **kw)
        tmp = PREFS + ".part"
        with open(tmp, "w", encoding="utf-8") as f:
            json.dump(d, f)
        os.replace(tmp, PREFS)


def live_voice():
    v = _saved().get("liveVoice")
    return v if v in [x["id"] for x in LIVE] else LIVE[0]["id"]


# ---------- the keys ----------
def key_file():
    return _saved().get("keyFile") or KEY_FILE


def _load_keys():                               # call with _lock held
    global _keys, _spent, _from
    path = key_file()
    try:
        mark = (path, os.path.getmtime(path))
    except OSError:
        mark = (path, 0)
    if mark == _from:
        return
    _from, _spent = mark, set()
    try:
        with open(path, encoding="utf-8", errors="ignore") as f:
            _keys = list(dict.fromkeys(re.findall(r"\bsk_[A-Za-z0-9_-]{40,}", f.read())))
    except OSError:
        _keys = []


def key_status():
    with _lock:
        _load_keys()
        left = [i for i in range(len(_keys)) if i not in _spent]
        use = left[0] if left else max(0, len(_keys) - 1)
        return {"file": os.path.basename(key_file()) if _keys else "", "path": key_file(), "count": len(_keys),
                "left": len(left), "inUse": use + 1 if _keys else 0, "last4": _keys[use][-4:] if _keys else ""}


def choose_key_file():
    """The Mac's own Open panel (as in the app). Cancelled: nothing changes."""
    r = subprocess.run(["osascript", "-e", 'POSIX path of (choose file with prompt "Choose the Speechify key file")'],
                       capture_output=True, text=True)
    if r.returncode == 0 and r.stdout.strip():
        _save(keyFile=r.stdout.strip())
    return key_status()


# ---------- the voices ----------
def _speechify(text, voice):
    while True:
        with _lock:
            _load_keys()
            i = next((k for k in range(len(_keys)) if k not in _spent), None)
            if i is None:
                return None, (ALL_SPENT if _keys else "No Speechify key found.")
            key = _keys[i]
        code, raw = _http(SPEECHIFY, {"input": text, "voice_id": voice, "model": MODEL, "audio_format": "mp3"},
                          {"Authorization": "Bearer " + key}, 120)
        if code in (401, 402, 403, 429):
            with _lock:
                _spent.add(i)
            continue
        j = _json(raw)
        audio = base64.b64decode(j.get("audio_data") or "") if code == 200 else b""
        if not audio:
            return None, "Speechify answered %d." % code if code else "Speechify cannot be reached."
        return (audio, flat_marks(j.get("speech_marks"), len(text))), None


def flat_marks(marks, n):
    """Speechify's nested marks to [{s, e, t}]: character offsets, start in seconds (Speech.swift flatMarks)."""
    flat = []

    def walk(x):
        if isinstance(x, list):
            for y in x:
                walk(y)
        elif isinstance(x, dict):
            kids = x.get("chunks") or x.get("nestedChunks")
            if kids:
                walk(kids)
            elif "start_time" in x or "startTime" in x:
                flat.append(x)
    walk(marks)
    out = []
    for o in flat:
        s, t = o.get("start", o.get("startOffset")), o.get("start_time", o.get("startTime"))
        if s is None or t is None:
            continue
        s = max(0, min(n, s))
        e = max(s, min(n, o.get("end", o.get("endOffset", s))))
        if e > s:
            out.append({"s": s, "e": e, "t": t / 1000})
    return sorted(out, key=lambda m: (m["t"], m["s"]))


def _say(body):
    code, raw = _http(ENGINE + "/say", body)
    j = _json(raw)
    if code == 400 and j.get("error"):
        return None, j["error"]
    audio = _http(ENGINE + j["url"], timeout=60)[1] if code == 200 and j.get("url") else b""
    if not audio:
        return None, ("The Voice Engine answered %d." % code if code else
                      "The Voice Engine is not running (127.0.0.1:8837).")
    return (audio, [{"s": t["s"], "e": t["e"], "t": t["t"]} for t in j.get("tokens") or []
                    if all(k in t for k in "set")]), None


def _make(text, engine, voice, model):
    if engine == "live":
        return _speechify(text, voice)
    if engine == "edge":
        got, err = _say(dict({"text": text, "engine": "edge"}, **({"voice": voice} if voice else {})))
        return got, ("EDGE: " + err if err and "not running" not in err else err)
    return _say(dict({"text": text, "engine": "clone", "model": model, "exact": True}, **({"voice": voice} if voice else {})))


def _h(s, n):
    return hashlib.sha256(s.encode("utf-8")).hexdigest()[:n]


def sentence(m):
    text, engine = m.get("text") or "", m.get("engine") or "live"
    voice, model = m.get("voice") or "", m.get("model") or "pocket"
    if engine == "live":
        voice = live_voice()
    if not text.strip():
        return {"ok": False, "error": "empty sentence"}
    who = {"live": "live|%s|%s" % (voice, MODEL), "edge": "edge2|" + voice}.get(engine, "local2|%s|%s" % (voice, model))
    rel = _h(m.get("book") or "book", 16) + "/" + _h(who + "\n" + text, 24)
    base, url = os.path.join(CACHE, rel), "/api/voice/clip/" + rel + ".mp3"
    if os.path.exists(base + ".mp3") and os.path.exists(base + ".json"):
        with open(base + ".json", encoding="utf-8") as f:
            return {"ok": True, "file": url, "marks": json.load(f), "cached": True}
    got, err = _make(text, engine, voice, model)
    if not got:
        return {"ok": False, "error": err or "no audio", "allSpent": err == ALL_SPENT}
    os.makedirs(os.path.dirname(base), exist_ok=True)
    tag = ".%d.part" % threading.get_ident()
    for ext, data in ((".json", json.dumps(got[1]).encode("utf-8")), (".mp3", got[0])):
        with open(base + ext + tag, "wb") as f:
            f.write(data)
        os.replace(base + ext + tag, base + ext)
    return {"ok": True, "file": url, "marks": got[1], "cached": False}


def sentence_soon(m):
    """A sentence can take seconds, and a browser holds six connections to one address: held open, they would stop his
    texts from opening and his place from being saved. So the answer is {"pending"} until the clip is ready; the page
    (engine_host.js) asks again. The same sentence asked twice is made once."""
    k = json.dumps(m, sort_keys=True)
    with _lock:
        job = _jobs.get(k) or _jobs.setdefault(k, _pool.submit(sentence, m))
    try:
        r = job.result(timeout=0.2)
    except NotYet:
        return {"pending": True}
    except Exception as e:
        r = {"ok": False, "error": "The voice failed: %s" % type(e).__name__}
    with _lock:
        _jobs.pop(k, None)
    return r


def status():
    code, raw = _http(ENGINE + "/voices", timeout=2)
    j = _json(raw)
    s = {"keys": key_status(), "cache": CACHE,
         "cacheBytes": sum(os.path.getsize(os.path.join(d, f)) for d, _, fs in os.walk(CACHE) for f in fs),
         "engine": {"up": code == 200, "voices": [v["name"] for v in j.get("voices") or [] if v.get("name")],
                    "current": (j.get("current") or {}).get("voice") or ""}}
    code, raw = _http(ENGINE + "/edge/voices", timeout=6)
    j = _json(raw)
    s["edge"] = {"up": code == 200, "version": j.get("version") or "", "repair": j.get("repair") or "",
                 "voices": [{"name": v["name"], "label": v.get("label") or v["name"], "lang": v.get("lang") or ""}
                            for v in j.get("voices") or [] if v.get("name")]}
    return s


def answer(m):
    """One message of speech.js, one reply: the switch of Speech.swift."""
    t = m.get("type")
    if t == "sentence":
        return sentence_soon(m)
    if t == "getPrefs":
        return {"prefs": _saved().get("prefs") or {}}
    if t == "setPrefs":
        if isinstance(m.get("prefs"), dict):
            _save(prefs=m["prefs"])
        return {}
    if t == "status":
        return status()
    if t == "liveVoice":                        # Ma Reader's own question, not the engine's
        if m.get("id") in [x["id"] for x in LIVE]:
            _save(liveVoice=m["id"])
        return {"voice": live_voice(), "voices": LIVE}
    if t == "chooseKeyFile":
        return choose_key_file()
    if t == "clearCache":
        shutil.rmtree(CACHE, ignore_errors=True)
        return status()
    if t == "showCache":
        os.makedirs(CACHE, exist_ok=True)
        subprocess.Popen(["open", CACHE])
        return {}
    return None


def mount(app):
    from flask import abort, jsonify, request, send_from_directory

    @app.route("/api/voice", methods=["POST"])
    def api_voice():
        r = answer(request.get_json(force=True, silent=True) or {})
        return jsonify(r) if r is not None else (jsonify({"error": "unknown message"}), 400)

    @app.route("/api/voice/clip/<book>/<name>.mp3")
    def api_voice_clip(book, name):
        if not re.fullmatch(r"[0-9a-f]{16}", book) or not re.fullmatch(r"[0-9a-f]{24}", name):
            abort(404)
        return send_from_directory(os.path.join(CACHE, book), name + ".mp3", mimetype="audio/mpeg",
                                   conditional=True, max_age=31536000)
MAV_VOICE_HOST_EOF
cat > "$APPDIR/static/engine_host.js" << 'MAV_ENGINE_HOST_EOF'
// engine_host.js: what the Ebook Reader app gives its page (window.webkit.messageHandlers), given here by a browser.
// 'speech' goes to voice_host.py (POST /api/voice); 'audio' is one <audio> element that ticks as app/Audio.swift does.
const el = new Audio()
el.id = 'mantraVoice'; el.preload = 'auto'
document.body.append(el)
export const player = el
const tick = ended => window.__mantraAudio?.tick(el.currentTime, 0, !el.paused && !ended, ended)
setInterval(() => { if (!el.paused) tick(false) }, 33)
el.addEventListener('ended', () => tick(true))
const play = async () => { try { await el.play(); return { ok: true } } catch (e) { return e.name === 'AbortError' ? { ok: true } : { ok: false, error: e.message } } }
const post = f => ({ postMessage: f })
const once = m => fetch('/api/voice', { method: 'POST', headers: { 'Content-Type': 'application/json' }, body: JSON.stringify(m) })
  .then(r => r.json()).catch(() => ({ ok: false, error: 'Ma Reader is not running.' }))
export async function ask(m) {
  let r
  while ((r = await once(m)).pending) await new Promise(f => setTimeout(f, 150))     // not ready: asked again, no connection held
  return r
}
const handlers = {
  speech: post(ask),
  audio: post(async m => {
    if (m.type === 'play') { el.src = m.file; el.defaultPlaybackRate = el.playbackRate = m.rate; return play() }
    if (m.type === 'resume') return play()
    if (m.type === 'rate') el.defaultPlaybackRate = el.playbackRate = m.rate
    if (m.type === 'pause') el.pause()
    if (m.type === 'stop') { el.pause(); el.removeAttribute('src') }
  }),
}
Object.defineProperty(window, 'webkit', { value: { messageHandlers: handlers }, configurable: true })
MAV_ENGINE_HOST_EOF
cat > "$APPDIR/static/ma_voice.js" << 'MAV_MA_VOICE_EOF'
// ma_voice.js: Ma Reader's text shown to the Ebook Reader's speech engine (engine/speech.js, that app's own file, unchanged)
// as the 'view' it expects from foliate: one section, scrolled instead of paged. window.MAV is all the page uses.
import { ask, player } from './engine_host.js'
import * as engine from './engine/speech.js'

const $ = s => document.querySelector(s)
const TOP = 12, BOTTOM = 70
let doc = null, index = 0, page = null           // page = { place(range), ended(), loop(), changed(playing) }, from index.html

const newDoc = () => ({
  body: { classList: { contains: () => false }, style: { setProperty() {} } },     // the engine repaints a book's page; not ours
  documentElement: { lang: 'en' }, defaultView: window,
  createTreeWalker: (_, what, filter) => document.createTreeWalker($('#doc'), what, filter),
  createRange: () => document.createRange(),
})
const box = r => { const a = r.getClientRects(); return a.length ? a[0] : r.getBoundingClientRect() }
function scrollTo(r) {
  const sc = $('#readerScroll'), d = box(r).top - sc.getBoundingClientRect().top - TOP
  if (Math.abs(d) > 2) sc.scrollBy({ top: d, behavior: 'auto' })
}
const view = {
  book: { sections: [] },
  getCFI: (_, r) => r,
  get lastLocation() {
    if (!doc) return null
    return { range: { startContainer: { ownerDocument: doc }, comparePoint(node, off) {
      const r = document.createRange(), n = node.nodeValue?.length ?? 0
      r.setStart(node, Math.max(0, Math.min(off, n - 1))); r.setEnd(node, Math.min(n, Math.max(off, 1)))
      const b = box(r), s = $('#readerScroll').getBoundingClientRect()
      return b.bottom < s.top + 4 ? -1 : b.top > s.bottom - BOTTOM ? 1 : 0
    } } }
  },
  renderer: {
    getContents: () => doc ? [{ doc, index }] : [],
    scrollToAnchor: async r => scrollTo(r),
    nextSection: async () => { if (page?.loop()) { doc = newDoc(); index++ } },
  },
}
const lit = () => { const h = window.CSS?.highlights?.get('mantra-sent'); return h ? [...h][0] : null }
const at = () => engine.doorState().sentence
const told = () => { const r = lit(); if (r) page?.place(r) }

// paused before its clip was ready, the engine starts at the first sentence on the page; here many are on it, so the lit one is held
function hold() {
  const r = lit(), last = engine.doorState().events.filter(e => / sound /.test(e)).pop()
  if (r && !last?.includes(` s${at()} `) && view.lastLocation.range.comparePoint(r.startContainer, r.startOffset) === 0) engine.step(0)
}

window.MAV = {
  player,
  playing: () => engine.doorState().playing,
  state: engine.doorState,
  // a new text, standing at the sentence that holds (node, 0), or at its beginning
  open(id, node) {
    engine.reset(); doc = newDoc(); index = 0; bookId = id
    engine.step(0)
    if (node && lit()) {
      engine.step(1e9)
      let lo = 0, hi = at()
      while (lo < hi) {                           // the last sentence that starts at or before the node
        const mid = (lo + hi + 1) >> 1
        engine.step(mid - at())
        if (lit().comparePoint(node, 0) >= 0) lo = mid; else hi = mid - 1
      }
      engine.step(lo - at())
    }
    const r = lit(); if (r) scrollTo(r)
    engine.warm()
  },
  close() { engine.reset(); doc = null },
  toggle() { if (doc) { if (!this.playing()) hold(); engine.toggle() } },
  play() { if (doc && !this.playing()) this.toggle() },
  pause() { if (this.playing()) engine.toggle() },
  step(d) { if (!doc) return; engine.step(d); told() },
  speed: d => engine.stepSpeed(d),
  speedNow: () => engine.doorState().speed,
}
let bookId = ''

// LIVE's voice is a setting of the host (Edmund here); the engine's own label knows only Beatrice, so ours stands there
async function live(id) {
  const s = await ask({ type: 'liveVoice', id })
  const sel = $('#liveVoice')
  sel.replaceChildren(...s.voices.map(v => new Option(v.name, v.id, false, v.id === s.voice)))
}
$('#liveVoice').onchange = async e => { MAV.pause(); await live(e.target.value); const r = lit(); if (r && bookId) MAV.open(bookId, r.startContainer) }

const paint = () => {
  page?.changed(engine.doorState().playing)
  document.body.dataset.voice = engine.doorState().engine
}
new MutationObserver(paint).observe($('#readBtn'), { attributes: true })
new MutationObserver(paint).observe($('#speedNow'), { childList: true })
new MutationObserver(paint).observe($('#footVoice'), { childList: true })
export async function start(p) {
  page = p
  await Promise.all([engine.initSpeech(() => doc ? view : null, () => bookId, () => { const r = lit(); if (r) { scrollTo(r); page.place(r) } })     // the lit sentence: the range given is empty and ends in the one before
    , live()])
  paint()
}
window.MAVstart = start
window.dispatchEvent(new Event('mav-ready'))
MAV_MA_VOICE_EOF
cat > "$APPDIR/static/engine/speech.js" << 'MAV_SPEECH_EOF'
// speech.js (v3): the book that reads to you. Three engines, chosen with the LIVE / LOCAL / EDGE switch and remembered:
//   live  = Speechify, Beatrice; local = a cloned voice of the Voice Engine on this Mac (127.0.0.1:8837), gwyneth by default;
//   edge  = (v10, R8) Microsoft Edge's neural voices through the same Voice Engine: free, no key, light. Refused -> LOCAL, said.
// The Swift side (app/Speech.swift) makes or finds each sentence (audio + word marks, cached per book); this page cuts the
// section into sentences, plays them one after another, prepares the next ones ahead, and lights the text exactly like
// MA Reader Web: the sentence a yellow band #ffd93b with dark ink, the word being said a red block #e23b4e with white ink,
// whole words (CSS Custom Highlight API: no element is added, so the paginated layout never moves). The page turns by itself
// to the word being read; foliate's relocate then saves the place.
// Word timing (MANTRA_MANIFEST modules/word-timing.md): match by POSITION, never by text; never scale by the speed.
// v4: on a scanned page (scan.js, page view) the same ranges light boxes drawn over the picture instead (scanLight).
import { scanLight } from './scan.js'
import { flatSelect, flatList } from './flatselect.js'
import { SPEEDS, onScale, label, next } from './speeds.js'

const $ = s => document.querySelector(s)
const native = window.webkit?.messageHandlers?.speech
const ask = m => native ? native.postMessage(m) : Promise.resolve({ ok: false, error: 'Reading aloud works in the app.' })

const BLOCKS = 'p,div,h1,h2,h3,h4,h5,h6,li,blockquote,td,th,dd,dt,figcaption,pre,section,article,tr,caption,header,footer,aside'
const MAX = 900                                   // a sentence longer than this is read in parts, cut at a word

let getView = () => null, getBook = () => '', savePlace = () => {}
let prefs = { engine: 'live', voice: 'gwyneth', model: 'pocket', speed: 1, edgeVoice: 'en-US-AvaMultilingualNeural' }   // LOCAL = gwyneth (Marko, 19.12.2026)
const ENGINES = { live: 'Speechify', local: 'local', edge: 'Edge' }
const voiceOf = e => e === 'edge' ? prefs.edgeVoice : prefs.voice
let st = { playing: false, sents: [], idx: 0, doc: null, section: -1, token: 0, made: new Map(), chain: Promise.resolve(),
           marks: [], w: -1, raf: 0, turning: false, loaded: false, stepped: false }
let status = { keys: { count: 0 }, engine: { up: false, voices: [] }, edge: { up: false, voices: [] } }
// v9 (R9): the sound is played by the app itself on the output device chosen in the top bar (app/Audio.swift), not by the
// page: a web view's sound cannot be routed. This object keeps the old <audio> calls; its clock is the native player's
// time (30 updates a second), smoothed between updates. In a plain browser (tests) it falls back to <audio>.
const nativeAudio = window.webkit?.messageHandlers?.audio
const audio = nativeAudio ? (() => {
  const a = { file: '', started: false, playing: false, t: 0, at: 0, rate: 1, level: 0, onended: null }
  window.__mantraAudio = {
    tick(t, level, playing, ended) {
      a.t = t; a.at = performance.now(); a.level = level; a.playing = playing
      if (ended && a.onended) { a.started = false; a.onended() }
      window.dispatchEvent(new CustomEvent('mantra-level', { detail: level }))
    },
  }
  return {
    get currentTime() { return a.playing ? a.t + (performance.now() - a.at) / 1000 * a.rate : a.t },
    set playbackRate(r) { a.rate = r; nativeAudio.postMessage({ type: 'rate', rate: r }) },
    get playbackRate() { return a.rate },
    set onended(f) { a.onended = f },
    load(file, rate) { a.file = file; a.rate = rate; a.started = false; a.t = 0; a.at = performance.now() },
    get src() { return a.file },
    async play() {
      if (!a.file) throw new Error('nothing loaded')
      const r = await nativeAudio.postMessage(a.started ? { type: 'resume' } : { type: 'play', file: a.file, rate: a.rate })
      if (r && r.ok === false) throw new Error(r.error || 'the sound could not start')
      a.started = true; a.playing = true; a.at = performance.now()
    },
    pause() { a.playing = false; nativeAudio.postMessage({ type: 'pause' }) },
    removeAttribute() { a.file = ''; a.started = false; a.playing = false; a.t = 0; nativeAudio.postMessage({ type: 'stop' }) },
  }
})() : (() => { const x = new Audio(); x.preservesPitch = true; x.load2 = true; return x })()

// ---------- the text of a section, cut into sentences, with a way back to the page (ranges) ----------
function build(doc) {
  const out = { str: '', nodes: [], sents: [] }
  if (!doc?.body) return out
  const walker = doc.createTreeWalker(doc.body, NodeFilter.SHOW_TEXT, {
    acceptNode: n => !n.nodeValue || !n.parentElement || n.parentElement.closest('script,style,noscript,rt,rp')
      ? NodeFilter.FILTER_REJECT : NodeFilter.FILTER_ACCEPT,
  })
  let last = null, n
  while ((n = walker.nextNode())) {
    const b = n.parentElement.closest(BLOCKS) || doc.body
    if (last && b !== last) out.str += '\n'
    last = b
    out.nodes.push({ node: n, start: out.str.length })
    out.str += n.nodeValue
  }
  const lang = doc.documentElement.lang || 'en'
  const seg = new Intl.Segmenter(lang, { granularity: 'sentence' })
  for (const { segment, index } of seg.segment(out.str)) {
    let s = index, e = index + segment.length
    while (s < e && /\s/.test(out.str[s])) s++
    while (e > s && /\s/.test(out.str[e - 1])) e--
    if (e <= s || !/[\p{L}\p{N}]/u.test(out.str.slice(s, e))) continue
    // a very long "sentence" (a list, a table run together) is read in parts, cut after a word
    while (e - s > MAX) {
      let cut = out.str.lastIndexOf(' ', s + MAX)
      if (cut <= s) cut = s + MAX
      out.sents.push(sentence(out.str, s, cut))
      s = cut; while (s < e && /\s/.test(out.str[s])) s++
    }
    out.sents.push(sentence(out.str, s, e))
  }
  return out
}

// the text the voice gets (soft hyphens out, line breaks as spaces) and a map from its characters back to the section's
// v5 (R6): whitespace runs become ONE space, exactly as the Voice Engine does (' '.join(text.split())) before it counts
// its word offsets: before, a line break with spaces around it shifted every later red word by a letter or more.
function sentence(str, s, e) {
  let text = '', map = []
  for (let i = s; i < e; i++) {
    const c = str[i]
    if (c === '\u00AD') continue
    if (/\s/.test(c)) {
      if (!text.length || text[text.length - 1] === ' ') continue
      text += ' '; map.push(i); continue
    }
    text += c
    map.push(i)
  }
  if (text.endsWith(' ')) { text = text.slice(0, -1); map.pop() }
  map.push(e)
  return { s, e, text, map }
}

function point(nodes, off, isEnd) {
  let lo = 0, hi = nodes.length - 1
  while (lo < hi) {                               // the last node starting at or before off (end: strictly before)
    const mid = (lo + hi + 1) >> 1
    if (isEnd ? nodes[mid].start < off : nodes[mid].start <= off) lo = mid; else hi = mid - 1
  }
  const { node, start } = nodes[lo]
  return [node, Math.max(0, Math.min(node.nodeValue.length, off - start))]
}

function range(off0, off1) {
  const r = st.doc.createRange()
  r.setStart(...point(st.built.nodes, off0, false))
  r.setEnd(...point(st.built.nodes, off1, true))
  return r
}

// ---------- the highlight ----------
function light(name, r) {
  if (st.doc?.body?.classList.contains('scan') && scanLight(st.doc, name, r)) return
  const w = st.doc?.defaultView
  if (!w?.CSS?.highlights) return
  if (r) w.CSS.highlights.set(name, new w.Highlight(r)); else w.CSS.highlights.delete(name)
}
function unlight() { light('mantra-sent'); light('mantra-word') }

// v3 leftover 1: WebKit left a dark box where the old sentence band was (same line as the new one). A new sentence repaints
// the whole page: the body's background flips between two colours no eye can tell apart.
let flip = false
function repaint() {
  const b = st.doc?.body
  if (!b || b.classList.contains('scan')) return
  flip = !flip
  b.style.setProperty('background-color', flip ? '#1e1a17' : '#1e1a16', 'important')
}

export const highlightCSS = `
  ::highlight(mantra-sent) { background-color: #ffd93b; color: #10120a; }
  ::highlight(mantra-word) { background-color: #e23b4e; color: #ffffff; }
`

// the page follows the word: when the word is not on the page shown, turn to it
async function follow(r) {
  const view = getView()
  const loc = view?.lastLocation
  if (!loc?.range || loc.range.startContainer.ownerDocument !== st.doc) return
  let where = 0
  try { where = loc.range.comparePoint(r.startContainer, r.startOffset) } catch { return }
  if (where === 0) return
  st.turning = true
  try { await view.renderer.scrollToAnchor(r) } finally { st.turning = false }
}

function onPage(r) {
  const loc = getView()?.lastLocation
  if (!loc?.range || loc.range.startContainer.ownerDocument !== st.doc) return false
  try { return loc.range.comparePoint(r.endContainer, r.endOffset) >= 0 && loc.range.comparePoint(r.startContainer, r.startOffset) <= 0 } catch { return false }
}

// the reading place is the sentence being read (not the page's first line, which can be half a hyphenated word)
function place(s) {
  try { savePlace(getView().getCFI(st.section, range(s.s, s.s))) } catch {}
}
export const reading = () => st.playing || st.loaded

// v22 (R6): the last 30 things the player did, with the reason of every stop, in the door's /state (events)
const events = []
const ev = (what, more = '') => { events.push(`${new Date().toISOString().slice(11, 23)} ${what} p${st.section + 1} s${st.idx}${more ? ' ' + more : ''}`); if (events.length > 30) events.shift() }

// ---------- the player ----------
function current() {
  const view = getView()
  const c = view?.renderer?.getContents?.()?.[0]
  return c ? { doc: c.doc, index: c.index } : null
}

function prepare() {
  const c = current()
  if (!c) return false
  if (c.doc !== st.doc) {
    // v21 (R6 bug of p. 320): a new page forgets the old page's place AND its clip. Before, st.idx / st.loaded stayed, so
    // Play "resumed" the old page's half-played clip while it lit the new page's sentence of the same number; the real
    // start came only when that clip ended (Play -> sound 3.4-11 s, and a stop/restart when the old clip was already over)
    const had = st.doc
    st.doc = c.doc; st.section = c.index
    st.built = build(c.doc); st.sents = st.built.sents
    st.made = new Map(); st.jobs = new Map(); st.gen = (st.gen || 0) + 1    // v29: queued pre-makes of the old page drop
    st.idx = 0; st.loaded = false; st.stepped = false; st.clipOf = null
    if (had && audio.src) audio.removeAttribute('src')
  }
  return st.sents.length > 0
}

// the first sentence that is still on the page shown (not ended before it)
function firstOnPage() {
  const vis = getView()?.lastLocation?.range
  if (!vis || vis.startContainer.ownerDocument !== st.doc) return 0
  for (let i = 0; i < st.sents.length; i++) {
    const s = st.sents[i], [n, o] = point(st.built.nodes, s.e, true)
    try { if (vis.comparePoint(n, o) >= 0) return i } catch {}
  }
  return 0
}

// v29 (R6): made-ahead sentences wait their turn here, at most PRE_MAX asked at once; one asked for a page that is no
// longer the one read (st.gen changed) is dropped before it starts. Before, every page opened left 6-10 Edge requests
// running, the app allowed 6 at a time to the Voice Engine, and Play's own sentence waited behind them (8.9 s on p. 412,
// nothing at all 16 s after Play on p. 299). The sentence Play needs never waits in this queue (urgent).
const PRE_MAX = 6
let preRunning = 0
const preQueue = []
function preRun(job) {
  if (job.started) return
  job.started = true; preRunning++
  ask(job.req).then(job.resolve, e => job.resolve({ ok: false, error: String(e?.message || e) }))
    .finally(() => { preRunning--; prePump() })
}
function prePump() {
  while (preRunning < PRE_MAX && preQueue.length) {
    const j = preQueue.shift()
    if (j.started) continue
    if (j.gen !== null && j.gen !== st.gen) { j.started = true; j.resolve({ ok: false, skipped: true, error: 'left behind' }); continue }
    preRun(j)
  }
}
function preAsk(req, urgent, keep = false) {
  const job = { req, gen: keep ? null : st.gen, started: false }   // keep: the next page's, wanted after the turn
  job.promise = new Promise(r => { job.resolve = r })
  if (urgent) preRun(job); else { preQueue.push(job); prePump() }
  return job
}

function make(i, urgent = false) {
  const key = prefs.engine + '|' + voiceOf(prefs.engine) + '|' + prefs.model + '|' + i
  const old = st.jobs?.get(key)
  if (urgent && old && !old.started) preRun(old)                   // v29: Play needs it now: out of the queue
  if (st.made.has(key) && urgent) {                                 // a pre-make that was dropped is asked again
    const was = st.made.get(key)
    st.made.set(key, was.then(r => r?.skipped ? ask(old?.req) : r))
  }
  if (!st.made.has(key)) {
    const text = st.sents[i].text
    const req = { type: 'sentence', text, engine: prefs.engine, voice: voiceOf(prefs.engine), model: prefs.model, book: getBook() }   // v5: text already squeezed
    // LOCAL: one at a time, in reading order (the engine makes one clip at a time anyway). v10: EDGE and LIVE are network
    // calls that wait on the service (Edge: 2.5-7 s before its first byte), so they are asked side by side, not chained
    const local = req.engine === 'local'
    const job = local ? null : preAsk(req, urgent)
    if (job) { st.jobs = st.jobs || new Map(); st.jobs.set(key, job) }
    const p = (local ? st.chain.catch(() => {}) : Promise.resolve()).then(async () => {
      const t0 = performance.now()
      const r = await (job ? job.promise : ask(req))
      // v3 leftover 3: LOCAL slower than the voice (made in more than 70 % of the clip's length): make 6 ahead, not 3
      if (r?.ok && !r.cached && req.engine === 'local') {
        const dur = (r.marks?.length ? r.marks[r.marks.length - 1].t : 0) + 0.6
        if ((performance.now() - t0) / 1000 > dur * 0.7) aheadLocal = 6
      }
      return r
    })
    if (local) st.chain = p
    st.made.set(key, p)
  }
  return st.made.get(key)
}

// v43: a failed answer is not kept: the next ask for this sentence goes to the engine again
function forget(i) {
  const key = prefs.engine + '|' + voiceOf(prefs.engine) + '|' + prefs.model + '|' + i
  st.made.delete(key); st.jobs?.delete(key)
}

let aheadLocal = 3
function ahead(i) {
  if (st.edgeBack) return                         // v43: LOCAL stands in for one sentence; nothing LOCAL is made ahead
  // v29: EDGE ahead by length, not by count: about 25 s of speech (400 letters), at most 12 sentences. Edge now takes 6-9 s
  // a clip; 4 short index entries (1.5 s each) were less than that and left 4-6 s silences
  // v45: at 4x the same text is over in a quarter of the time, so more of it is made ahead
  const fast = Math.max(1, Math.ceil(prefs.speed))
  let k = 1
  if (prefs.engine === 'edge') {
    for (let chars = 0; k <= 12 * fast && i + k < st.sents.length && chars < 400 * fast; k++) { make(i + k); chars += st.sents[i + k].text.length }
  } else {
    const n = (prefs.engine === 'local' ? aheadLocal : 2) * fast
    for (; k <= n && i + k < st.sents.length; k++) make(i + k)
  }
  if (i + k >= st.sents.length - 1) warmNext()
}

// v23 (R6): the next page's first sentences are made while this page is still read (a page turn was 0.2-0.9 s of silence:
// its second sentence was made only after the turn). The next section's text comes from its own document (same HTML as
// the one foliate will show, so the same sentences); the app's cache is keyed by the text, so they are found at the turn.
// EDGE and LIVE only: LOCAL makes one clip at a time and is already behind.
// v31 (R6, strategy 19:05: "the first two sentences of the NEXT page, the PREVIOUS page and the page where he LAST
// STOPPED"): one warm-up for any section, each section warmed once per book + engine + voice. Every made sentence stays
// in the app's cache (keyed by text + voice per book, cleared only by Settings > Clear), so a page read once starts at
// once for ever.
const warmed = new Set()
function preMake(texts) {
  for (const t of texts)
    preAsk({ type: 'sentence', text: t, engine: prefs.engine, voice: voiceOf(prefs.engine), model: prefs.model, book: getBook() }, false, true)
}
async function warmSection(k, n, what) {
  const sections = getView()?.book?.sections
  if (!sections || prefs.engine === 'local' || !native) return
  const step = what === 'previous' ? -1 : 1
  while (k >= 0 && k < sections.length && sections[k]?.linear === 'no') k += step
  const key = getBook() + '|' + prefs.engine + '|' + voiceOf(prefs.engine) + '|' + k
  if (k < 0 || k >= sections.length || k === st.section || warmed.has(key) || !sections[k]?.createDocument) return
  warmed.add(key)
  try {
    const sents = build(await sections[k].createDocument()).sents
    preMake(sents.slice(0, n).map(x => x.text))
    ev(what + ' page pre-made', `${Math.min(n, sents.length)} sentences of p${k + 1}`)
  } catch (e) { warmed.delete(key); ev(what + ' page not pre-made', e.message || '') }
}
// v23: the next page's first 3 while this page is read (a page turn finds them); v31: the previous page's first 2
function warmNext() { warmSection(st.section + 1, 3, 'next') }
function warmPrev() { warmSection(st.section - 1, 2, 'previous') }
// v31: the sentence where reading last stopped and the one after it, again whenever another page opens (a jump back to
// it starts at once; a cache hit costs nothing)
function warmStopped() {
  const l = st.lastStop
  if (!l || l.book !== getBook() || l.section === st.section || prefs.engine === 'local' || !native) return
  preMake(l.texts)
  ev('last stop pre-made', `p${l.section + 1} s${l.idx}`)
}
function noteStop() {
  const s = st.sents?.[st.idx]
  if (!s || !st.doc) return
  st.lastStop = { book: getBook(), section: st.section, idx: st.idx, texts: st.sents.slice(st.idx, st.idx + 2).map(x => x.text) }
}

async function playAt(i) {
  const my = ++st.token
  audio.pause()
  cancelAnimationFrame(st.raf)
  if (i >= st.sents.length) return nextSection(my)
  if (i < 0) i = 0
  if (st.edgeBack && st.edgeBack.i !== i) { prefs.engine = 'edge'; st.edgeBack = null; paint() }   // v43: LOCAL was for one sentence
  st.idx = i; st.loaded = false; st.stepped = false
  const s = st.sents[i]
  light('mantra-word')
  light('mantra-sent')
  repaint()
  light('mantra-sent', range(s.s, s.e))
  await follow(range(s.s, Math.min(s.e, s.s + 1)))
  place(s)
  const made = make(i, true)                    // this sentence first (v29: never queued), then the ones after it
  ahead(i)
  // v5 (R6): an honest clock while the voice is made, never a frozen line
  const t0 = performance.now()
  const wait = setInterval(() => {
    if (my !== st.token) return
    const secs = Math.round((performance.now() - t0) / 1000)
    say(`${edgeNote ? 'EDGE was refused, so LOCAL reads. ' : ''}making the ${ENGINES[prefs.engine] || prefs.engine} voice… ${secs} s`)
    // the local engine can be slow when the Mac is short of memory: offer the voice that is ready now
    if (prefs.engine === 'local' && secs >= 4 && status.keys.count) {
      const b = document.createElement('a'); b.className = 'mp-link'; b.textContent = 'Read with LIVE now'
      b.onclick = () => { setPref('engine', 'live'); playAt(st.idx) }
      $('#rstatus').append(' ', b)
    }
  }, 1000)
  let r
  try { r = await made } finally { clearInterval(wait) }
  if (my !== st.token) return
  const took = (performance.now() - t0) / 1000
  if (took > 0.3) console.log(`[speech] sentence ${i} ready in ${took.toFixed(2)} s (${prefs.engine}${r?.cached ? ', cache' : ''})`)
  // v10 (R8): EDGE refused (Microsoft changed or refused its service): read on with LOCAL and say so
  // v43 (R6, measured 21.12.2026): one Edge time-out (receive 30 s) switched the SAVED engine to LOCAL, and LOCAL on a
  // Mac with full swap took 40-50 s a sentence: the reading went silent for minutes, even after a restart. Now Edge is
  // asked once more; only a second refusal reads THIS sentence with LOCAL (not saved), and the next one is EDGE again.
  if (!r?.ok && prefs.engine === 'edge' && status.engine.up && !/not running/.test(r?.error || '')) {
    forget(i)
    if (st.edgeRetry !== i) { st.edgeRetry = i; ev('edge retry', (r?.error || '').slice(0, 80)); return playAt(i) }
    st.edgeRetry = null; prefs.engine = 'local'; st.edgeBack = { i }; edgeNote = true; paint()
    ev('edge refused twice, LOCAL for one sentence')
    say(`${r?.error || 'EDGE did not answer.'} This sentence with LOCAL.`)
    return playAt(i)
  }
  if (r?.ok && st.edgeRetry === i) st.edgeRetry = null
  if (!r?.ok) return failed(r)
  if (!edgeNote) say('')
  edgeNote = false
  st.marks = (r.marks || []).map(m => ({ t: m.t, a: s.map[Math.min(m.s, s.map.length - 1)], b: s.map[Math.min(m.e, s.map.length - 1)] }))
  st.w = -1
  if (nativeAudio) audio.load(r.file, prefs.speed)            // v9: the clip's file, played by the app on the chosen device
  else {
    const bytes = Uint8Array.from(atob(r.audio), c => c.charCodeAt(0))
    if (audio.src) URL.revokeObjectURL(audio.src)
    audio.src = URL.createObjectURL(new Blob([bytes], { type: 'audio/mpeg' }))
    audio.playbackRate = prefs.speed
  }
  const doc = st.doc
  audio.onended = () => { clipDone(i, my); if (st.idx === i && st.doc === doc && st.playing && my === st.token) playAt(i + 1) }
  st.loaded = true; st.clipOf = { doc, i }
  if (!st.playing) return                       // paused while it was being made: Space plays it
  try { await audio.play() } catch (e) { if (my === st.token) return failed({ error: 'The sound could not start: ' + e.message }) }
  if (st.asked && st.p2s == null) {
    st.p2s = Math.round(performance.now() - st.asked); st.p2sFrom = r.cached ? 'cache' : took < 0.05 ? 'pre-made' : 'made now'
    console.log(`[speech] Play -> sound ${st.p2s} ms (${st.p2sFrom})`)
  }
  ev('sound', `${r.cached ? 'cache' : took < 0.05 ? 'pre-made' : 'made ' + took.toFixed(1) + ' s'}`)
  st.clip = { t0: performance.now(), speed: prefs.speed, late: 0 }
  tick(my)
}

// v45: the last whole clip, measured, for the door: its seconds by the wall clock, and how late a word was lit at worst
function clipDone(i, my) {
  const c = st.clip
  if (!c || my !== st.token) return
  st.lastClip = { page: st.section + 1, sentence: i, speed: c.speed, seconds: +((performance.now() - c.t0) / 1000).toFixed(3),
                  words: st.marks.length, lit: st.w + 1, word_late_ms: Math.round(c.late) }
}

// the word whose start the playhead has passed, by position (never by its letters)
function tick(my) {
  if (my !== st.token || !st.playing) return
  const t = audio.currentTime
  let w = st.w
  while (w + 1 < st.marks.length && st.marks[w + 1].t <= t) w++
  if (w !== st.w && w >= 0) {
    st.w = w
    if (st.clip) st.clip.late = Math.max(st.clip.late, (t - st.marks[w].t) / prefs.speed * 1000)
    const m = st.marks[w], r = range(m.a, m.b)
    light('mantra-word', r)
    follow(r)
  }
  st.raf = requestAnimationFrame(() => tick(my))
}

async function nextSection(my) {
  const view = getView()
  const before = st.section
  st.turning = true
  try { await view?.renderer?.nextSection?.() } finally { st.turning = false }
  if (my !== st.token) return
  const c = current()
  if (!c || c.index === before) return stop('The end of the book.')
  ev('next page')
  st.doc = null
  if (!prepare()) return playAt(st.sents.length)       // an empty section (a picture): on to the next
  playAt(0)
}

let edgeNote = false
function failed(r) {
  ev('FAILED', r?.error || '')
  st.playing = false; paint()
  if (r?.allSpent) say('Every Speechify key is at its limit.', true)
  else say(r?.error || 'The voice did not answer.', false)
}

function stop(msg, why) {
  ev('STOP', why || msg || '')
  if (st.playing) noteStop()
  st.token++
  st.playing = false
  audio.pause()
  cancelAnimationFrame(st.raf)
  light('mantra-word')
  paint()
  if (msg) say(msg)
}

export function toggle() {
  if (st.playing) {                     // pause: the sentence band stays, softly; Space again goes on from here
    ev('pause'); noteStop(); st.playing = false; st.clip = null; st.waiting = false; audio.pause(); paint(); return
  }
  if (!getView()) return say('Open a book first.')
  st.asked = performance.now(); st.p2s = null; st.p2sFrom = 'resume'           // v19 (R6): Play -> sound, measured here, given to the door
  if (prefs.engine === 'live' && !status.keys.count) return say('No Speechify key found. Choose the key file in Settings, or read with LOCAL.', true)
  st.playing = true; paint()
  // v24 (R6, the real stop of p. 320): Play while a page is still opening (a scanned page waits for its OCR) read the OLD
  // page, and the new page's load then stopped the reading after one sentence. Now Play waits for that page, says so,
  // and its load does not count as a page turned by hand
  if (navWait) {
    ev('play waits for the page'); say('opening the page…'); st.waiting = true
    navWait.then(() => { if (!st.waiting) return; st.waiting = false; if (st.playing) begin() })
    return
  }
  begin()
}

function begin() {
  if (!prepare()) { st.playing = false; paint(); return say('Nothing to read on this page.') }
  const s = st.sents[st.idx]
  // go on where it paused: only the clip made for THIS sentence of THIS page (v21)
  ev('play')
  if (st.loaded && s && st.clipOf?.doc === st.doc && st.clipOf?.i === st.idx && onPage(range(s.s, s.e))) {
    const my = st.token
    audio.play().then(() => { if (st.p2s == null) st.p2s = Math.round(performance.now() - st.asked) }, () => playAt(st.idx))
    tick(my); return
  }
  playAt(st.stepped ? st.idx : firstOnPage())
}

// the app's --read (tests): the engine named, then read from the page shown
export function start(engine) {
  if (engine === 'live' || engine === 'local' || engine === 'edge') setPref('engine', engine)
  if (!st.playing) setTimeout(toggle, 600)
}

// v37: AUDIO mode, a click in the text reads from the word clicked. The sentence it is in is cut at that word (the first
// half stays a sentence of its own, so ⏮ still finds it); what was made for this page is asked again (the app's cache is
// keyed by the text, so nothing already made is made twice)
export function readFrom(doc, x, y) {
  if (!getView() || !prepare() || doc !== st.doc) return false
  const c = doc.caretRangeFromPoint?.(x, y)
  if (!c || c.startContainer.nodeType !== 3) return false
  const k = st.built.nodes.findIndex(n => n.node === c.startContainer)
  if (k < 0) return false
  const str = st.built.str
  let off = st.built.nodes[k].start + c.startOffset
  while (off > 0 && /[\p{L}\p{N}'’\u00AD-]/u.test(str[off - 1])) off--     // back to the start of the clicked word
  let i = st.sents.findIndex(t => off < t.e)
  if (i < 0) return false
  const t = st.sents[i]
  if (off > t.s) {
    while (off < t.e && /\s/.test(str[off])) off++
    if (off < t.e) {
      st.sents.splice(i, 1, sentence(str, t.s, off), sentence(str, off, t.e)); i++
      st.made = new Map(); st.jobs = new Map(); st.gen = (st.gen || 0) + 1
    }
  }
  if (prefs.engine === 'live' && !status.keys.count) { say('No Speechify key found. Choose the key file in Settings, or read with LOCAL.', true); return true }
  ev('play from the word clicked', JSON.stringify(st.sents[i].text.split(' ').slice(0, 3).join(' ')))
  st.asked = performance.now(); st.p2s = null; st.p2sFrom = 'click'
  st.playing = true; st.waiting = false; paint()
  playAt(i)
  return true
}

export function step(d) {
  if (!getView() || !prepare()) return
  const i = Math.max(0, Math.min(st.sents.length - 1, st.idx + d))
  if (st.playing) playAt(i)
  else { st.idx = i; st.stepped = true; st.loaded = false; const s = st.sents[i]; light('mantra-word'); light('mantra-sent', range(s.s, s.e)); follow(range(s.s, s.s + 1)); audio.removeAttribute('src') }
}

// a new book, or the reader moved to another chapter by hand: reading stops
export function reset() {
  stop('', 'a new book or view'); unlight(); st.doc = null; st.sents = []; st.idx = 0; st.loaded = false; st.stepped = false; st.made = new Map(); audio.removeAttribute('src')
}
// v18 (R6, strategy 19.12: "cache the first sentences of the page the moment a book or page opens (EDGE is free), so
// Play starts at once"): half a second after the page settles, its first three sentences are made (EDGE only: LIVE costs
// credit, LOCAL would load a Mac that is short of memory). They land in the app's cache; Play then finds them ready.
let warmTimer = 0
// v20: also on the new section's load (relocate can come while the old page is still the one shown), and again a
// second later while the page has no sentences yet (a scanned page still being laid out)
export function warm(tries = 8) {
  clearTimeout(warmTimer)
  warmTimer = setTimeout(() => {
    if (st.playing || prefs.engine !== 'edge' || !native || !getView()) return
    if (!prepare()) { if (tries > 0) warm(tries - 1); return }
    const i = firstOnPage()
    for (let k = 0; k < 3 && i + k < st.sents.length; k++) make(i + k)
    warmNext()                                    // v24: and the next page's first sentences (a page turn finds them)
    warmPrev(); warmStopped()                     // v31: the previous page's first 2, the last stop's 2
  }, 150)                                         // v24: 150 ms, not 500: Edge needs 2.5 s+ itself, start sooner
}

export function onLoad() {
  if (!st.turning && st.playing && !st.waiting) stop('', 'a page was loaded by hand')
  if (navWait) { navLoaded = true; clearTimeout(navTimer); navTimer = setTimeout(endNav, 1500) }   // relocate ends it sooner
}
export function onRelocate() { if (navLoaded) endNav() }

// v24: a page being opened, from any path (keys, contents, the door, the page bar): every section's load() is watched,
// the wait ends at the relocate after its load (the page is laid out and its place known), or when the load failed
let navWait = null, navDone = null, navLoaded = false, navTimer = 0
function endNav() { clearTimeout(navTimer); navLoaded = false; const d = navDone; navWait = null; navDone = null; d?.() }
export function watchNav(view) {
  for (const sec of view?.book?.sections || []) {
    if (!sec?.load || sec.__watched) continue
    const load = sec.load.bind(sec); sec.__watched = true
    sec.load = (...a) => {
      if (!navWait) navWait = new Promise(r => { navDone = r })
      navLoaded = false
      const p = Promise.resolve(load(...a))
      p.catch(() => endNav())
      return p
    }
  }
}

// ---------- the controls ----------
function say(text, offerLocal) {
  const el = $('#rstatus')
  el.textContent = text || ''
  if (offerLocal && prefs.engine === 'live') {
    const b = document.createElement('a'); b.className = 'mp-link'; b.textContent = 'Read with LOCAL'
    b.onclick = () => { setPref('engine', 'local'); toggle() }
    el.append(' ', b)
  }
}

function paint() {
  const b = $('#readBtn')
  b.classList.toggle('on', st.playing)
  b.setAttribute('aria-label', st.playing ? 'pause reading' : 'read aloud')
  $('#speedNow').textContent = label(prefs.speed)
  $('#slower').classList.toggle('end', prefs.speed === SPEEDS[0]); $('#faster').classList.toggle('end', prefs.speed === SPEEDS.at(-1))
  const noKey = !status.keys.count
  for (const e of document.querySelectorAll('[data-engine]')) {
    e.classList.toggle('chosen', e.dataset.engine === prefs.engine)
    if (e.dataset.engine === 'live') { e.classList.toggle('off', noKey); e.title = noKey ? 'no Speechify key found' : 'Speechify, Beatrice' }
    if (e.dataset.engine === 'local') { e.classList.toggle('off', !status.engine.up); e.title = status.engine.up ? 'Voice Engine on this Mac' : 'the Voice Engine is not running' }
    if (e.dataset.engine === 'edge') { e.classList.toggle('off', !status.edge?.up); e.title = status.edge?.up ? 'Microsoft Edge voice, free: ' + prefs.edgeVoice : 'the Voice Engine is not running' }
  }
  // settings
  const k = status.keys
  $('#keyFile').textContent = k.file || 'no key file chosen'
  $('#keyLine').textContent = k.count ? `${k.count} keys, key ${k.inUse} in use (…${k.last4})` + (k.left < k.count ? `, ${k.count - k.left} at the limit` : '')
    : (k.file ? 'no Speechify key found in this file' : 'no Speechify key found')
  const sel = $('#voiceSel')
  const voices = status.engine.voices || []
  sel.innerHTML = ''
  for (const v of voices) sel.append(new Option(v, v, false, v === (prefs.voice || status.engine.current)))
  if (!voices.length) sel.append(new Option('the Voice Engine is not running', ''))
  for (const e of document.querySelectorAll('[data-model]')) e.classList.toggle('chosen', e.dataset.model === prefs.model)
  // v10 (R8): the Edge voices, the picks first (Croatian among them), then every other one by language
  const es = $('#edgeSel'), ev = status.edge?.voices || []
  es.innerHTML = ''
  for (const v of ev) es.append(new Option(v.label, v.name, false, v.name === prefs.edgeVoice))
  if (!ev.length) es.append(new Option('the Voice Engine is not running', ''))
  if (ev.length && !ev.some(v => v.name === prefs.edgeVoice)) es.append(new Option(prefs.edgeVoice, prefs.edgeVoice, false, true))
  // v33: the footer's voice, for the engine in use (LIVE has one voice: Beatrice)
  const fv = $('#footVoice')
  fv.innerHTML = ''
  if (prefs.engine === 'edge') for (const o of es.options) fv.append(new Option(o.text, o.value, false, o.selected))
  else if (prefs.engine === 'local') for (const o of sel.options) fv.append(new Option(o.text, o.value, false, o.selected))
  else fv.append(new Option('Beatrice', '', false, true))
  fv.disabled = prefs.engine === 'live'
  $('#edgeVer').textContent = status.edge?.version ? `edge-tts ${status.edge.version}` + (status.edge.repair ? ` · ${status.edge.repair}` : '') : ''
  $('#cachePath').textContent = status.cache || ''
  $('#cacheSize').textContent = mb(status.cacheBytes || 0)
}
const mb = n => n < 1e6 ? Math.round(n / 1e3) + ' KB' : (n / 1e6).toFixed(1) + ' MB'

function setPref(k, v, quiet) {
  if (k === 'engine') { st.edgeBack = null; st.edgeRetry = null }   // v43: his own choice ends a one-sentence stand-in
  if (prefs[k] === v) return
  const restart = !quiet && st.playing && (k === 'engine' || k === 'voice' || k === 'model' || (k === 'edgeVoice' && prefs.engine === 'edge'))
  prefs[k] = v
  ask({ type: 'setPrefs', prefs })
  if (k === 'speed') { audio.playbackRate = v; st.clip = null; if (st.playing && st.loaded) ahead(st.idx) }   // v45: faster needs more made ahead
  paint()
  if (restart) playAt(st.idx)
}

// v45: the speed, step by step or from the one menu with the whole scale
let speedMenu = null
export function openSpeed() { speedMenu.open(SPEEDS.map(s => ({ label: label(s), value: s, on: s === prefs.speed })), s => setPref('speed', s)) }
export function stepSpeed(d) { setPref('speed', next(prefs.speed, d)); return true }
export function setSpeed(v) { const s = onScale(v); if (s == null) return false; setPref('speed', s); return true }

async function refresh() {
  const s = await ask({ type: 'status' })
  if (s?.keys) status = s
  paint()
}

export function settings(show = true) {
  $('#settings').classList.toggle('show', show)
  if (show) refresh()
}

export async function initSpeech(viewGetter, bookGetter, placeSaver) {
  getView = viewGetter; getBook = bookGetter; savePlace = placeSaver
  $('#readBtn').onclick = toggle
  $('#prevSent').onclick = () => step(-1)
  $('#nextSent').onclick = () => step(1)
  speedMenu = flatList($('#speedWrap'), $('#speedBtn'))
  $('#speedBtn').onclick = e => { e.stopPropagation(); speedMenu.shown ? speedMenu.close() : openSpeed() }
  $('#slower').onclick = () => stepSpeed(-1)
  $('#faster').onclick = () => stepSpeed(1)
  for (const e of document.querySelectorAll('[data-engine]')) e.onclick = () => setPref('engine', e.dataset.engine)
  for (const e of document.querySelectorAll('[data-model]')) e.onclick = () => setPref('model', e.dataset.model)
  $('#voiceSel').onchange = e => setPref('voice', e.target.value)
  flatSelect($('#voiceSel')); flatSelect($('#edgeSel')); flatSelect($('#footVoice'))
  $('#footVoice').onchange = e => e.target.value && setPref(prefs.engine === 'edge' ? 'edgeVoice' : 'voice', e.target.value)
  $('#edgeSel').onchange = e => e.target.value && setPref('edgeVoice', e.target.value)
  $('#edgeSample').onclick = sample
  $('#chooseKey').onclick = async () => { const k = await ask({ type: 'chooseKeyFile' }); if (k) status.keys = k; paint() }
  $('#clearCache').onclick = async () => { const s = await ask({ type: 'clearCache' }); if (s?.keys) status = s; paint() }
  $('#showCache').onclick = () => ask({ type: 'showCache' })
  $('#settingsLink').onclick = () => settings(true)
  $('#closeSettings').onclick = () => settings(false)
  window.mantraRead = { toggle, settings, step, start }
  const p = await ask({ type: 'getPrefs' })
  if (p?.prefs) prefs = { ...prefs, ...p.prefs }
  prefs.speed = onScale(prefs.speed) ?? 1
  await refresh()
}

// v10 (R8): hear an Edge voice before choosing it: one sentence in its language, made and cached like any other
async function sample() {
  const v = $('#edgeSel').value
  if (!v) return
  if (st.playing) { st.playing = false; audio.pause(); paint() }
  const hr = v.startsWith('hr-')
  const text = hr ? 'Dobar dan. Ovo je glas koji će vam čitati knjigu.' : 'Hello. This is the voice that will read your book to you.'
  const note = $('#edgeVer'), was = note.textContent
  note.textContent = 'making the sample…'
  const r = await ask({ type: 'sentence', text, engine: 'edge', voice: v, model: '', book: 'samples' })
  note.textContent = r?.ok ? was : (r?.error || 'no answer')
  if (!r?.ok) return
  st.loaded = false; st.token++
  if (nativeAudio) { audio.load(r.file, 1); audio.onended = null; audio.play().catch(() => {}) }
}

// v9 (R9): for the API door (reader.js window.mantraDoor)
export function doorState() { return { playing: st.playing, engine: prefs.engine, voice: voiceOf(prefs.engine), model: prefs.model, speed: prefs.speed, sentence: st.idx, last_clip: st.lastClip ?? null, play_to_sound_ms: st.p2s ?? null, play_from: st.p2sFrom ?? null, events: events.slice(-30) } }
export function setEngine(e) { if (!['live', 'local', 'edge'].includes(e)) return false; setPref('engine', e); return true }
export function setVoice(v) { if (!v) return false; setPref(prefs.engine === 'edge' ? 'edgeVoice' : 'voice', v); return true }
MAV_SPEECH_EOF
cat > "$APPDIR/static/engine/speeds.js" << 'MAV_SPEEDS_EOF'
// speeds.js (v45, Marko 23.12.2026: "up to the 4x speed step by step or quickly by ... one pop-up menu"): the ONE scale of
// reading speeds. − / + (buttons, keys, the door's step) walk it; the menu on the speed shows it whole. app/Audio.swift plays up to 4.
export const SPEEDS = [0.8, 0.9, 1, 1.1, 1.2, 1.4, 1.6, 1.8, 2, 2.2, 2.5, 2.8, 3, 3.2, 3.5, 3.8, 4]
export const onScale = v => SPEEDS.find(s => Math.abs(s - v) < 0.001) ?? null
export const label = v => v.toFixed(1) + '×'
export function next(v, dir) {
  const i = Math.max(0, SPEEDS.indexOf(onScale(v) ?? 1))
  return SPEEDS[Math.max(0, Math.min(SPEEDS.length - 1, i + dir))]
}
MAV_SPEEDS_EOF
cat > "$APPDIR/static/engine/scan.js" << 'MAV_SCAN_EOF'
// scan.js (v4): a scanned book. The app (app/Scan.swift) gives every page as the Mac's OCR saw it (Apple Vision, or the
// PDF's own text layer when the page has one): { w, h, lines: [{ t, x, y, w, h, words: [{ t, x, y, w, h }] }] } in the
// picture's pixels, top-left origin. Here: the reading order (columns, two-page spreads), running headers, footers and page
// numbers dropped when they repeat, hyphenated line ends joined for the voice, paragraphs. Then a foliate book object with
// one section per page, in one of two views:
//   page = the scanned picture itself, every word a transparent SVG <text> fitted to its box (select and copy work), and two
//          layers under the words where speech.js draws the sentence band and the spoken word;
//   text = the recognised words as paragraphs, with the normal highlight and font size.
// Both views put the SAME text nodes in the same order, so speech.js cuts the same sentences in either.

const esc = s => String(s).replace(/[&<>"]/g, c => ({ '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;' })[c])
const median = a => { if (!a.length) return 0; const b = [...a].sort((x, y) => x - y); return b[b.length >> 1] }

// ---------- running headers, footers, page numbers ----------
const PAGE_NO = /^[\s\-–—.|•·()[\]]*([0-9]{1,4}|[ivxlcdm]{1,7})[\s\-–—.|•·()[\]]*$/i
const norm = t => t.toLowerCase().replace(/[^\p{L}]+/gu, '')
const topBand = (p, l) => l.y + l.h / 2 < p.h * 0.12
const bottomBand = (p, l) => l.y + l.h / 2 > p.h * 0.86          // v7: Trail Guide's footer sits at 0.89

// the text at the top and the bottom of a page (to compare with its neighbours)
function edges(p) {
  const out = new Set()
  const ls = p?.lines ?? []
  if (!ls.length) return out
  const mh = median(ls.map(l => l.h)) || 20
  const top = Math.min(...ls.map(l => l.y)), bottom = Math.max(...ls.map(l => l.y + l.h))
  // v7b: only the neighbour's outermost lines count (its figure label "Hamate" made p. 130's title vanish)
  for (const l of ls) if ((topBand(p, l) && l.y - top < mh * 1.5) || (bottomBand(p, l) && bottom - (l.y + l.h) < mh * 1.5)) {
    const n = norm(l.t); if (n.length >= 4) out.add(n)
  }
  return out
}

export function dropEdges(page, neighbours = []) {
  const seen = new Set()
  for (const n of neighbours) for (const e of edges(n)) seen.add(e)
  const kept = [], dropped = []
  // v7b: only the outermost lines can be a running header or footer (the list "Anterior / Middle / Posterior" under a title
  // near the top was dropped because the next pages had the same words as figure labels)
  const ls = page.lines, mh = median(ls.map(l => l.h)) || 20
  const top = Math.min(...ls.map(l => l.y)), bottom = Math.max(...ls.map(l => l.y + l.h))
  const outer = l => l.y - top < mh * 1.5 || bottom - (l.y + l.h) < mh * 1.5
  for (const l of page.lines) {
    // a big title repeated on the facing page ("Bony Landmark Trails") is a title, not a running header
    const folio = bottomBand(page, l) && outer(l) && /^\d{1,4}\s+\S|\S\s+\d{1,4}$/.test(l.t.trim()) && l.t.trim().split(/\s+/).length <= 7
    const edge = (topBand(page, l) || bottomBand(page, l)) && (PAGE_NO.test(l.t) || folio || (outer(l) && l.h < mh * 1.4))
    // a short phrase with the page number at one end ("398 Trail Guide to the Body", "Shoulder & Arm 67") is a footer even
    // when the neighbours cannot confirm it (index pages, whose last lines are long columns)
    if (edge && (PAGE_NO.test(l.t) || seen.has(norm(l.t)) || folio)) dropped.push(l); else kept.push(l)
  }
  return { kept, dropped }
}

// ---------- reading order ----------
const byY = (a, b) => {
  const dy = (a.y + a.h / 2) - (b.y + b.h / 2)
  return Math.abs(dy) < Math.min(a.h, b.h) * 0.5 ? a.x - b.x : dy
}

// the widest empty vertical gap near the middle of [x0, x1] that has text on both sides: the gutter between columns
function findGap(lines, x0, x1) {
  const span = x1 - x0
  if (span <= 0) return null
  const narrow = lines.filter(l => l.w < span * 0.62)
  if (narrow.length < 6 || narrow.length < lines.length * 0.6) return null
  const N = 240, bins = new Uint16Array(N)
  for (const l of narrow) {
    const a = Math.max(0, Math.floor((l.x - x0) / span * N)), b = Math.min(N - 1, Math.floor((l.x + l.w - x0) / span * N))
    for (let k = a; k <= b; k++) bins[k]++
  }
  let best = null
  for (let k = Math.floor(N * 0.25); k < Math.ceil(N * 0.75); k++) {
    if (bins[k]) continue
    let e = k; while (e + 1 < N && !bins[e + 1]) e++
    let s = k; while (s - 1 >= 0 && !bins[s - 1]) s--
    if (!best || e - s > best.e - best.s) best = { s, e }
    k = e
  }
  if (!best || (best.e - best.s + 1) < N * 0.008) return null
  const gap = x0 + (best.s + best.e + 1) / 2 / N * span
  const left = narrow.filter(l => l.x + l.w <= gap).length, right = narrow.filter(l => l.x >= gap).length
  return left >= 3 && right >= 3 ? gap : null
}

export function order(lines, x0, x1, depth = 0) {
  const sorted = [...lines].sort(byY)
  const gap = depth < 3 ? findGap(lines, x0, x1) : null
  if (gap == null) return sorted
  // a line across the gutter (a title over both columns) cuts the page into bands, read top to bottom
  const out = []
  let band = []
  const flush = () => {
    const L = band.filter(l => l.x + l.w / 2 < gap), R = band.filter(l => l.x + l.w / 2 >= gap)
    out.push(...order(L, x0, gap, depth + 1), ...order(R, gap, x1, depth + 1))
    band = []
  }
  for (const l of sorted) {
    if (l.x < gap - 4 && l.x + l.w > gap + 4) { flush(); out.push(l) } else band.push(l)
  }
  flush()
  return out
}

// ---------- v7 (R7, Trail Guide to the Body): pieces, blocks, labels, captions, XY order ----------
// Marko, 19.12.2026: "Trail Guide Book ... is very challenging to be read ... check if it reads in logical order."
// Found on its pages: (1) Vision joins a line of the left column and the line beside it in the right column into ONE line,
// so no gutter was ever seen and the columns were read interleaved; (2) figure labels ("First rib (cut)") were read as text;
// (3) a box under two columns was glued to the columns above it. Now: a line is cut where its words are far apart, the
// pieces are stacked into blocks, small loose blocks without a sentence are labels (seen on the picture, not read),
// "(0.27) ..." / "Figure 2.1 ..." blocks are captions ("Figure 0.27. ..."), and the blocks are read by an XY cut: a wide empty
// band across the page first, then the gutter between columns, top to bottom inside each.
const CAPTION = /^\(?\s*(?:fig(?:ure)?\.?\s*)?(\d{1,2}\.\d{1,3}[a-z]?)\)?\s*/i

// v44 (Marko's poster of 23.12.2026: "it reads from one column to the other and coming back to the first"): columns set so
// close that their lines touch leave no empty strip between them, and Vision joins two neighbours with an ordinary word gap.
// What still shows the column is its LEFT EDGE: many lines start there, and the lines on its left end there. An edge is
// { x, y0, y1 }: where it is, and from which to which height its column runs. Only columns of running text count (20 letters
// a line), not a figure's labels or the cells of a table.
function columnEdges(lines, mh) {
  const ls = lines.filter(l => l.words?.length).sort((a, b) => a.x - b.x), out = []
  if (ls.length < 10) return out
  const mid = l => l.y + l.h / 2, isText = a => median(a.map(l => l.t.length)) >= 20
  for (let i = 0; i < ls.length;) {
    const own = ls.filter((l, k) => k >= i && l.x - ls[i].x <= mh)               // the lines that start here
    const x = ls[i].x, y0 = Math.min(...own.map(mid)), y1 = Math.max(...own.map(mid))
    const left = ls.filter(l => l.x < x - mh * 2 && mid(l) >= y0 && mid(l) <= y1)
    const over = left.filter(l => l.x + l.w > x + mh * 0.5).length, end = left.length - over
    if (own.length >= 5 && end >= 5 && over <= end * 0.25 && isText(own) && isText(left)) { out.push({ x, y0, y1 }); i += own.length } else i++
  }
  return out
}

function pieces(lines, mh, edges = []) {
  const out = []
  const starts = lines.map(l => l.x)
  const at = (e, w) => w.x > e.x - mh * 0.3 && w.x < e.x + mh * 0.6
  const beside = (e, my) => {
    const near = lines.filter(n => n.words?.length && Math.abs(n.y + n.h / 2 - my) < mh * 2)
    return near.some(n => n.x > e.x - mh * 0.3 && n.x <= e.x + mh) && !near.some(n => n.x < e.x - mh * 2 && n.x + n.w > e.x + mh * 0.6 && !n.words.some(w => at(e, w)))
  }
  for (const l of lines) {
    const ws = l.words || []
    if (!ws.length) continue
    // v44: a line that starts where other lines start, and has a word exactly on the edge of a column running beside it, is
    // two lines joined. In a paragraph as wide as the page a word can stand there by chance: then the lines right above or
    // below run over the edge too, with no word on it, and nothing is cut
    const my = l.y + l.h / 2, lined = starts.filter(x => Math.abs(x - l.x) < mh * 0.5).length >= 4
    const cuts = !lined ? [] : edges.filter(e => l.x < e.x - mh * 2 && my >= e.y0 && my <= e.y1 && beside(e, my))
    const onEdge = w => cuts.some(e => at(e, w))
    let cur = [ws[0]]
    const push = () => {
      const x0 = Math.min(...cur.map(w => w.x)), y0 = Math.min(...cur.map(w => w.y))
      const x1 = Math.max(...cur.map(w => w.x + w.w)), y1 = Math.max(...cur.map(w => w.y + w.h))
      out.push({ t: cur.map(w => w.t).join(' '), x: x0, y: y0, w: x1 - x0, h: Math.max(l.h, y1 - y0) || l.h, words: cur })
    }
    for (let k = 1; k < ws.length; k++) {
      const a = ws[k - 1], b = ws[k]
      if (b.x - (a.x + a.w) > Math.max(mh * 1.15, l.h * 1.15) || onEdge(b)) { push(); cur = [b] } else cur.push(b)
    }
    push()
  }
  return out
}

// how wide a letter of a line is: a title's letters are wider than the body's, and unlike the OCR box height (drawn 40 px
// tall on an ordinary line on pp. 106 and 213) this does not wobble
const cw = l => l.w / Math.max(1, l.t.replace(/\s+/g, ' ').length)

function blocks(ps, mh) {
  const body = median(ps.filter(l => l.t.length >= 20).map(cw)) || median(ps.map(cw)) || 10
  const sorted = [...ps].sort((a, b) => a.y - b.y || a.x - b.x)
  const bs = []
  for (const p of sorted) {
    let best = null
    for (const b of bs) {
      const last = b.lines[b.lines.length - 1]
      const gap = p.y - (last.y + last.h)
      // overlapping boxes still follow on when the piece's middle is below the last line's middle (OCR boxes overlap)
      if (gap > mh * 0.95 || (gap < -mh * 0.6 && p.y + p.h / 2 <= last.y + last.h / 2 + mh * 0.3)) continue
      const ov = Math.min(p.x + p.w, last.x + last.w) - Math.max(p.x, last.x)
      if (ov < Math.min(p.w, last.w) * 0.3 && Math.abs(p.x - last.x) > mh * 1.5) continue
      // a title never joins the text under it; a title is short (an OCR box drawn too tall on a long line is not one)
      const big = l => cw(l) > body * 1.3 && l.h > mh * 1.15 && l.words.length <= 8 && !/[.,;]$/.test(l.t.trim())
      if (big(p) !== big(last)) continue
      if (!best || gap < best.gap) best = { b, gap }
    }
    if (best) best.b.lines.push(p); else bs.push({ lines: [p] })
  }
  for (const b of bs) {
    b.x = Math.min(...b.lines.map(l => l.x)); b.y = Math.min(...b.lines.map(l => l.y))
    b.x1 = Math.max(...b.lines.map(l => l.x + l.w)); b.y1 = Math.max(...b.lines.map(l => l.y + l.h))
    b.words = b.lines.reduce((n, l) => n + l.words.length, 0)
  }
  // v7b: a heading is big AND has something starting right under it at its left edge, unless it is very big (a chapter title);
  // a slanted bold label in a drawing ("Pronator teres") has a tall box too, but nothing aligned under it
  const pageTop = Math.min(...bs.map(b => b.y))
  for (const b of bs) {
    const h = median(b.lines.map(l => l.h)), c = median(b.lines.map(cw))
    b.heading = b.lines.length <= 2 && c > body * 1.25 && h > mh * 1.15 && b.words <= 10
      && (c > body * 2.2 || b.y - pageTop < mh || bs.some(t => t !== b && t.y - b.y1 > -mh * 0.5 && t.y - b.y1 < mh * 2 && Math.abs(t.x - b.x) < mh * 2))
  }
  for (const b of bs) {
    const words = b.words
    const text = b.lines.map(l => l.t).join(' ')
    b.caption = CAPTION.test(b.lines[0].t) && /\d\.\d/.test(b.lines[0].t.slice(0, 12))
    const heading = b.heading
    const ends = /[.!?:;]["”’)]?$/.test(text.trim())
    b.letters = /\p{L}{2}/u.test(text)
    // three or more rows, left edges together, each starting with a capital: a list ("Extension / Triceps brachii / Anconeus")
    const rows = b.lines.length >= 3 && b.lines.every(l => /^[\p{Lu}\d•(]/u.test(l.t.trim()) && Math.abs(l.x - b.lines[0].x) < mh * 0.5)
    b.text = !b.caption && !heading && ((b.lines.length >= 2 && (words >= 12 || ends)) || rows)
    b.label = !b.letters || (!b.caption && !heading && !rows && ((words <= 12 && !ends && words / b.lines.length < 5)
      || (words <= 10 && b.lines.length <= 3 && !ends)
      || (words <= 3 && b.lines.length === 1)))
  }
  // a short block right above or under real text in the same column is part of it (a list row, a subtitle), not a label;
  // a label floats alone beside a picture
  for (const b of bs) {
    if (!b.label || !b.letters) continue
    const w = b.x1 - b.x
    b.label = !bs.some(t => (t.text || t.heading) && t !== b
      && Math.min(b.x1, t.x1) - Math.max(b.x, t.x) >= w * 0.5
      && Math.max(t.y - b.y1, b.y - t.y1) < mh * 1.5)
  }
  // v7b: a list is text: three or more short lines stacked with the same left edge and tight spacing (a contents list, the
  // "Anterior / Middle / Posterior" under a title); and a short block right under a heading, aligned with it
  const cand = bs.filter(b => b.letters && !b.text && !b.caption).sort((a, b) => a.y - b.y)
  const used = new Set()
  for (const b of cand) {
    if (used.has(b)) continue
    const chain = [b]
    for (const c of cand) {
      const last = chain[chain.length - 1]
      if (c === last || used.has(c) || c.y <= last.y) continue
      if (Math.abs(c.x - b.x) < mh && c.y - last.y1 >= -mh * 0.3 && c.y - last.y1 < mh * 1.6) chain.push(c)
    }
    // a contents list: every row has its page number to the right on the same line
    const numbered = chain.every(c => c.lines.some(r => bs.some(n => !n.letters && n.lines.some(l => /\d/.test(l.t) && l.x > r.x + r.w
      && Math.abs(l.y + l.h / 2 - (r.y + r.h / 2)) < mh * 0.6))))
    // or the list starts right under a heading or text, aligned with it
    const under = bs.some(t => (t.heading || t.text) && b.y - t.y1 > -mh * 0.5 && b.y - t.y1 < mh * 2 && Math.abs(b.x - t.x) < mh * 2.5)
    if (chain.length >= 3 && (numbered || under)) chain.forEach(c => { c.label = false; c.list = true; used.add(c) })
  }
  // v7b: a short block on the left edge of a text column, close under (or over) the column's blocks, is in that column:
  // the Action / Origin / Insertion / Nerve rows of every muscle page ("O Posterior iliac crest")
  const inCol = new Set(bs.filter(b => b.text || b.list || (!b.label && !b.caption && b.letters && b.lines.length >= 2)))
  for (let again = true; again;) {
    again = false
    for (const b of bs) {
      if (!b.label || !b.letters || b.caption) continue
      if ([...inCol].some(t => Math.abs(b.x - t.x) < mh * 2 && Math.max(b.y - t.y1, t.y - b.y1) < mh * 2.2)) {
        b.label = false; b.list = true; inCol.add(b); again = true
      }
    }
  }
  for (let again = true; again;) {
    again = false
    for (const b of bs) {
      if (!b.label || !b.letters) continue
      if (bs.some(t => !t.label && (t.heading || t.list) && t !== b && b.y - t.y1 > -mh * 0.5 && b.y - t.y1 < mh * 1.5
        && Math.abs(b.x - t.x) < mh * 1.5)) { b.label = false; b.list = true; again = true }
    }
  }
  return bs
}

function bands(bs, mh) {
  const ys = [...bs].sort((a, b) => a.y - b.y), out = []
  let cur = [], reach = -1e9
  for (const b of ys) {
    if (cur.length && b.y - reach > mh * 2.2) { out.push(cur); cur = [] }
    cur.push(b); reach = Math.max(reach, b.y1)
  }
  if (cur.length) out.push(cur)
  return out
}

function xycut(bs, mh, edges = [], depth = 0) {
  if (bs.length <= 1 || depth > 12) return bs
  const ys = [...bs].sort((a, b) => a.y - b.y)
  // 1. a wide empty band across everything: top part first
  let reach = ys[0].y1
  for (let k = 1; k < ys.length; k++) {
    if (ys[k].y - reach > mh * 2.2) return [...xycut(ys.slice(0, k), mh, edges, depth + 1), ...xycut(ys.slice(k), mh, edges, depth + 1)]
    reach = Math.max(reach, ys[k].y1)
  }
  // 2. a gutter: an x where no block lies, with text on both sides; a block across it (a title) cuts the band
  const xs = [...bs].sort((a, b) => a.x - b.x)
  let right = xs[0].x1
  for (let k = 1; k < xs.length; k++) {
    if (xs[k].x - right > mh * 0.8) return [...xycut(xs.slice(0, k), mh, edges, depth + 1), ...xycut(xs.slice(k), mh, edges, depth + 1)]
    right = Math.max(right, xs[k].x1)
  }
  // 2b. v44: no empty strip, but the left edge of a column, and no block runs over it
  for (const e of edges) {
    const isR = b => b.x > e.x - mh * 0.3, L = bs.filter(b => !isR(b)), R = bs.filter(isR)
    if (L.length && R.length && L.every(b => b.x1 < e.x + mh * 0.5)) return [...xycut(L, mh, edges, depth + 1), ...xycut(R, mh, edges, depth + 1)]
  }
  // 3. a block that spans the others (a title over columns): it and what is above it first, then the rest
  for (let k = 1; k < ys.length; k++) {
    const above = ys.slice(0, k), below = ys.slice(k)
    if (Math.max(...above.map(b => b.y1)) <= Math.min(...below.map(b => b.y)) + mh * 0.3)
      return [...xycut(above, mh, edges, depth + 1), ...xycut(below, mh, edges, depth + 1)]
  }
  return ys
}

// the lines of a page in reading order; each line knows when it ends a block (end) and whether it begins a caption
export function readingOrder(page, kept) {
  const mh = median(kept.map(l => l.h)) || 20
  // a loose letter or two ("b", "a)") beside a list is its marker, never a line of its own (it broke the list on p. 59)
  const edges = columnEdges(kept, mh)
  const bs = blocks(pieces(kept, mh, edges).filter(p => !/^[\p{L}][.)]?$/u.test(p.t.trim())), mh)
  // v44: on a page of columns, the band above all of them, clear of everything below it, is the page's header: what stands on
  // the row of its title is a title too ("DUO - 2 configurations in 1" and "Solo" beside "Sound Life"), not a figure's label (a
  // drawing at the top has labels on other rows too: then none of them is a title)
  const head = edges.length ? bands(bs, mh)[0] : [], loose = head.filter(b => b.label && b.letters)
  const titled = b => head.some(h => h.heading && Math.min(b.y1, h.y1) - Math.max(b.y, h.y) > (b.y1 - b.y) * 0.3)
  if (loose.every(titled) && head.every(b => edges.every(e => b.y1 < e.y0))) for (const b of loose) b.label = false
  // the page in wide bands first; in each band the text, and its captions after it (body text flows first)
  const read = []
  for (const band of bands(bs.filter(b => !b.label), mh)) {
    const o = xycut(band, mh, edges)
    read.push(...o.filter(b => !b.caption), ...o.filter(b => b.caption))
  }
  const out = []
  for (const b of read) {
    b.lines.sort((a, c) => a.y - c.y || a.x - c.x)
    b.lines.forEach((l, k) => out.push(Object.assign(l, { end: k === b.lines.length - 1, caption: b.caption && k === 0 })))
  }
  return { lines: out, labels: bs.filter(b => b.label), blocks: read }
}

// ---------- words, separators, paragraphs ----------
// every word: { t (as printed), say (what the voice gets), x, y, w, h, line, sep }; sep follows the word: ' ', '' or '\n'
export function layout(page, neighbours = []) {
  const { kept, dropped } = dropEdges(page, neighbours)
  const { lines, labels } = readingOrder(page, kept.filter(l => l.words?.length))   // v7: blocks, labels out, XY order
  const mh = median(lines.map(l => l.h)) || 20
  const words = []
  let prev = null
  lines.forEach((l, li) => {
    if (prev) {
      const last = words[words.length - 1]
      const gapY = l.y - (prev.y + prev.h)
      const jumped = l.y + l.h / 2 < prev.y + prev.h / 2 - mh * 0.3 || l.x > prev.x + prev.w   // a new column or band
      const indent = l.x - prev.x > mh * 0.6 && /[.!?:"”’)]$/.test(last.say)
      const shortPrev = prev.w < l.w * 0.75                          // a heading, or the last line of a paragraph
      const lower = /^\p{Ll}/u.test(l.words[0].t)
      // v30 (R5): a sentence running from the foot of one column (the left page of a spread) to the top of the next
      // is one sentence: no sentence end before the jump and a lower-case start after it
      const carried = jumped && lower && !l.caption && !/[.!?:]["”’)\]]*$/.test(last.say)
      if (!carried && (prev.end || jumped || gapY > mh * 0.8 || indent || shortPrev)) last.sep = '\n'
      else if (/[A-Za-z\u00C0-\u024F][-\u00AC\u00AD]$/.test(last.say) && lower) {
        last.say = last.say.slice(0, -1); last.sep = ''                                       // dra- / matically
      } else last.sep = ' '
    }
    l.words.forEach((w, k) => words.push({ t: w.t, say: w.t, x: w.x, y: w.y, w: w.w, h: w.h, line: li, sep: k < l.words.length - 1 ? ' ' : '\n' }))
    if (l.caption) {                                  // v7: "(0.27) Anterior view" is said "Figure 0.27. Anterior view"
      const f = words[words.length - l.words.length], m = CAPTION.exec(l.t)
      if (f && m && f.t.includes(m[1])) f.say = 'Figure ' + m[1] + '.'
    }
    prev = l
  })
  if (words.length) words[words.length - 1].sep = '\n'
  return { words, dropped, labels, lines: lines.length }
}

// ---------- the two views ----------
const STYLE_PAGE = `
  html, body { margin: 0 !important; padding: 0 !important; }
  svg.scan { display: block; width: 100%; height: auto; margin: 0 auto; }
  svg.scan text { fill: transparent; white-space: pre; font-family: system-ui, -apple-system, sans-serif; cursor: text; }
  svg.scan text::selection { fill: transparent; background: #e9853b66; }
`
const STYLE_TEXT = `
  .pg { text-align: center; opacity: .45; font: 600 .7em ui-monospace, monospace; letter-spacing: .2em; margin: 1.2em 0 .6em; }
  .pg::before { content: attr(data-n); }
  .scanned-empty { opacity: .5; font-style: italic; text-align: center; }
`

export function pageHTML({ page, words, img, lang, n }) {
  const W = page.w, H = page.h
  let svg = `<svg class="scan" xmlns="http://www.w3.org/2000/svg" viewBox="0 0 ${W} ${H}" preserveAspectRatio="xMidYMid meet">`
    + `<image href="${esc(img)}" x="0" y="0" width="${W}" height="${H}"/>`
    + `<g id="hl-sent" fill="#ffd93b" fill-opacity=".45"></g><g id="hl-word" fill="#e23b4e" fill-opacity=".55"></g>`
  for (const w of words) {
    const fs = Math.max(4, w.h * 0.78)
    svg += `<text x="${w.x.toFixed(1)}" y="${(w.y + w.h * 0.8).toFixed(1)}" font-size="${fs.toFixed(1)}" textLength="${Math.max(1, w.w).toFixed(1)}"`
      + ` lengthAdjust="spacingAndGlyphs" data-b="${w.x.toFixed(1)},${w.y.toFixed(1)},${w.w.toFixed(1)},${w.h.toFixed(1)}" data-l="${w.line}">`
      + esc(w.say) + '</text>' + w.sep
  }
  svg += '</svg>'
  return `<!DOCTYPE html><html lang="${esc(lang)}"><head><meta charset="utf-8"><title>${n}</title><style>${STYLE_PAGE}</style></head>`
    + `<body class="scan">${svg}</body></html>`
}

export function textHTML({ words, lang, n }) {
  let body = `<div class="pg" data-n="${n}"></div><p>`
  for (const w of words) body += esc(w.say) + (w.sep === '\n' ? '</p>\n<p>' : w.sep)
  body += '</p>'
  if (!words.length) body += `<p class="scanned-empty"></p>`
  return `<!DOCTYPE html><html lang="${esc(lang)}"><head><meta charset="utf-8"><title>${n}</title><style>${STYLE_TEXT}</style></head>`
    + `<body>${body.replace(/<p><\/p>\n?/g, '')}</body></html>`
}

// ---------- the book foliate opens ----------
// getPage(i) -> the page as recognised (waits for the OCR); peek(i) -> the page if it is already recognised, else null;
// image(i) -> a URL of the page picture (blob)
export function makeScanBook({ count, title, lang, view, getPage, peek, image }) {
  const urls = new Map()
  const html = async i => {
    const page = await getPage(i)
    if (!page) throw new Error(`page ${i + 1} could not be read`)
    const near = (await Promise.all([i - 2, i - 1, i + 1, i + 2].filter(k => k >= 0 && k < count).map(peek))).filter(Boolean)
    const { words } = layout(page, near)
    return view === 'text' ? textHTML({ words, lang, n: i + 1 })
      : pageHTML({ page, words, img: await image(i), lang, n: i + 1 })
  }
  const sections = Array.from({ length: count }, (_, i) => ({
    id: String(i), linear: 'yes', size: 4000,
    load: async () => {
      const u = URL.createObjectURL(new Blob([await html(i)], { type: 'text/html' }))
      urls.set(i, u)
      return u
    },
    unload: () => { const u = urls.get(i); if (u) { URL.revokeObjectURL(u); urls.delete(i) } },
    createDocument: async () => new DOMParser().parseFromString(await html(i), 'text/html'),
  }))
  return {
    metadata: { title, language: lang },
    rendition: { layout: 'reflowable' },
    dir: 'ltr',
    sections,
    toc: sections.map((s, i) => ({ label: 'Page ' + (i + 1), href: s.id })),
    resolveHref: href => ({ index: Math.max(0, Math.min(count - 1, parseInt(href, 10) || 0)), anchor: () => 0 }),
    splitTOCHref: href => [href, null],
    getTOCFragment: () => null,
    isExternal: () => false,
  }
}

// ---------- the highlight on a scanned page (speech.js calls this instead of CSS highlights) ----------
// sentence: one band per printed line, from the first to the last of its words in the range; word: a block per box
export function scanLight(doc, name, r) {
  const g = doc.getElementById(name === 'mantra-word' ? 'hl-word' : 'hl-sent')
  if (!g) return false
  g.replaceChildren()
  if (!r) return true
  const ns = 'http://www.w3.org/2000/svg'
  const boxes = new Map()
  for (const t of doc.querySelectorAll('svg.scan text')) {
    const node = t.firstChild
    if (!node) continue
    let hit = false
    try { hit = r.intersectsNode(node) && !(r.endContainer === node && r.endOffset === 0) && !(r.startContainer === node && r.startOffset >= node.length) } catch {}
    if (!hit) continue
    const [x, y, w, h] = t.dataset.b.split(',').map(Number)
    const k = name === 'mantra-word' ? boxes.size : t.dataset.l
    const b = boxes.get(k)
    if (!b) boxes.set(k, { x0: x, y0: y, x1: x + w, y1: y + h })
    else { b.x0 = Math.min(b.x0, x); b.y0 = Math.min(b.y0, y); b.x1 = Math.max(b.x1, x + w); b.y1 = Math.max(b.y1, y + h) }
  }
  for (const b of boxes.values()) {
    const pad = (b.y1 - b.y0) * 0.12
    const e = doc.createElementNS(ns, 'rect')
    e.setAttribute('x', (b.x0 - pad).toFixed(1)); e.setAttribute('y', (b.y0 - pad).toFixed(1))
    e.setAttribute('width', (b.x1 - b.x0 + 2 * pad).toFixed(1)); e.setAttribute('height', (b.y1 - b.y0 + 2 * pad).toFixed(1))
    e.setAttribute('rx', (pad).toFixed(1))
    g.append(e)
  }
  return true
}
MAV_SCAN_EOF
cat > "$APPDIR/static/engine/flatselect.js" << 'MAV_FLATSELECT_EOF'
// flatselect.js (v14, R10): ONE flat dropdown for every choice in the reader (rule no-serif-no-glass, Marko 19.12.2026: "Serif
// fonts ... and this glass 3D look. Ban it completely."). The App Audio Mixer's dropdown is the model: the chosen name in the
// kit's sans with a small chevron, no bezel, no system pop-up; the list a flat dark panel, a checkmark on the chosen one.
// The <select> stays in the page, hidden, as the value: code that fills it, reads .value or listens to 'change' is unchanged.
const lists = new Set()
export function closeAll() { for (const l of lists) l.close() }
document.addEventListener('click', closeAll)
document.addEventListener('keydown', e => { if (e.key === 'Escape') closeAll() })

// a flat list under `anchor`: rows [{label, value, on}] or 'line'; pick(value) when one is clicked
export function flatList(wrap, anchor) {
  const box = document.createElement('div')
  box.className = 'fl-list'; box.dataset.noDrag = ''
  wrap.append(box)
  const me = {
    box,
    open(rows, pick) {
      closeAll()
      box.replaceChildren(...rows.map(r => {
        if (r === 'line') return document.createElement('hr')
        const d = document.createElement('div')
        d.innerHTML = '<b></b><span></span>'
        d.firstChild.textContent = r.on ? '✓' : ''
        d.lastChild.textContent = r.label
        d.onclick = e => { e.stopPropagation(); me.close(); pick(r.value) }
        return d
      }))
      box.classList.remove('up'); box.style.maxHeight = ''; box.classList.add('show'); anchor.classList.add('open')
      // the room it has: inside the Settings card (which scrolls) or the window; below if it fits, else the larger side
      const a = anchor.getBoundingClientRect(), c = anchor.closest('.mp-card')?.getBoundingClientRect()
      const top = Math.max(0, c ? c.top : 0), bottom = Math.min(window.innerHeight, c ? c.bottom : window.innerHeight)
      const below = bottom - a.bottom - 12, above = a.top - top - 12, need = box.scrollHeight
      const up = need > below && above > below
      if (up) box.classList.add('up')
      box.style.maxHeight = Math.max(120, Math.min(window.innerHeight * 0.5, up ? above : below)) + 'px'
      const on = box.querySelector('div b:not(:empty)')?.parentElement          // the chosen row in view, the card not moved
      if (on) box.scrollTop = Math.max(0, on.offsetTop - box.clientHeight / 2)
    },
    close() { box.classList.remove('show'); anchor.classList.remove('open') },
    get shown() { return box.classList.contains('show') },
  }
  lists.add(me)
  return me
}

export function flatSelect(sel) {
  if (!sel || sel.dataset.flat) return
  sel.dataset.flat = '1'
  sel.hidden = true
  const wrap = document.createElement('span'); wrap.className = 'fl-wrap'
  const btn = document.createElement('button'); btn.type = 'button'; btn.className = 'fl-btn'
  btn.innerHTML = '<span class="fl-name"></span><span class="fl-chev">⌄</span>'
  sel.after(wrap); wrap.append(btn)
  const list = flatList(wrap, btn)
  const label = () => { btn.firstChild.textContent = sel.selectedOptions[0]?.textContent || sel.options[0]?.textContent || '' }
  new MutationObserver(label).observe(sel, { childList: true, subtree: true, attributes: true })
  sel.addEventListener('change', label)
  // code that sets sel.value itself (reader.js puts the OCR language back) repaints the name too
  const d = Object.getOwnPropertyDescriptor(HTMLSelectElement.prototype, 'value')
  Object.defineProperty(sel, 'value', { get() { return d.get.call(this) }, set(v) { d.set.call(this, v); label() } })
  btn.onclick = e => {
    e.stopPropagation()
    if (list.shown) return list.close()
    const rows = [...sel.options].map(o => ({ label: o.textContent, value: o.value, on: o.value === sel.value }))
    list.open(rows, v => { sel.value = v; label(); sel.dispatchEvent(new Event('change', { bubbles: true })) })
  }
  label()
  return { btn, label }
}
MAV_FLATSELECT_EOF
cat > "$APPDIR/static/marked.umd.js" << 'MARKEDEOF'
/**
 * marked v18.0.10 - a markdown parser
 * Copyright (c) 2018-2026, MarkedJS. (MIT License)
 * Copyright (c) 2011-2018, Christopher Jeffrey. (MIT License)
 * https://github.com/markedjs/marked
 */

/**
 * DO NOT EDIT THIS FILE
 * The code in this file is generated from files in ./src/
 */
(function(g,f){if(typeof exports=="object"&&typeof module<"u"){module.exports=f()}else if("function"==typeof define && define.amd){define("marked",f)}else {g["marked"]=f()}}(typeof globalThis < "u" ? globalThis : typeof self < "u" ? self : this,function(){var exports={};var __exports=exports;var module={exports};
"use strict";var j=Object.defineProperty;var we=Object.getOwnPropertyDescriptor;var ye=Object.getOwnPropertyNames;var Pe=Object.prototype.hasOwnProperty;var Se=(l,e)=>{for(var t in e)j(l,t,{get:e[t],enumerable:!0})},_e=(l,e,t,n)=>{if(e&&typeof e=="object"||typeof e=="function")for(let s of ye(e))!Pe.call(l,s)&&s!==t&&j(l,s,{get:()=>e[s],enumerable:!(n=we(e,s))||n.enumerable});return l};var $e=l=>_e(j({},"__esModule",{value:!0}),l);var Lt={};Se(Lt,{Hooks:()=>P,Lexer:()=>x,Marked:()=>D,Parser:()=>b,Renderer:()=>y,TextRenderer:()=>_,Tokenizer:()=>w,defaults:()=>R,getDefaults:()=>z,lexer:()=>$t,marked:()=>g,options:()=>Ot,parse:()=>St,parseInline:()=>Pt,parser:()=>_t,setOptions:()=>wt,use:()=>Re,walkTokens:()=>yt});module.exports=$e(Lt);function z(){return{async:!1,breaks:!1,extensions:null,gfm:!0,hooks:null,pedantic:!1,renderer:null,silent:!1,tokenizer:null,walkTokens:null}}var R=z();function F(l){R=l}var E={exec:()=>null};function A(l){let e=[];return t=>{let n=Math.max(0,Math.min(3,t-1)),s=e[n];return s||(s=l(n),e[n]=s),s}}function d(l,e=""){let t=typeof l=="string"?l:l.source,n={replace:(s,r)=>{let i=typeof r=="string"?r:r.source;return i=i.replace(m.caret,"$1"),t=t.replace(s,i),n},getRegex:()=>new RegExp(t,e)};return n}var Le=((l="")=>{try{return!!new RegExp("(?<=1)(?<!1)"+l)}catch{return!1}})(),m={codeRemoveIndent:/^(?: {1,4}| {0,3}\t)/gm,outputLinkReplace:/\\([\[\]])/g,indentCodeCompensation:/^(\s+)(?:```)/,beginningSpace:/^\s+/,endingHash:/#$/,startingSpaceChar:/^ /,endingSpaceChar:/ $/,nonSpaceChar:/[^ ]/,newLineCharGlobal:/\n/g,tabCharGlobal:/\t/g,multipleSpaceGlobal:/\s+/g,blankLine:/^[ \t]*$/,doubleBlankLine:/\n[ \t]*\n[ \t]*$/,blockquoteStart:/^ {0,3}>/,blockquoteSetextReplace:/\n {0,3}((?:=+|-+) *)(?=\n|$)/g,blockquoteSetextReplace2:/^ {0,3}>[ \t]?/gm,listReplaceNesting:/^ {1,4}(?=( {4})*[^ ])/g,listIsTask:/^\[[ xX]\] +\S/,listReplaceTask:/^\[[ xX]\] +/,listTaskCheckbox:/\[[ xX]\]/,anyLine:/\n.*\n/,hrefBrackets:/^<(.*)>$/,tableDelimiter:/[:|]/,tableAlignChars:/^\||\| *$/g,tableRowBlankLine:/\n[ \t]*$/,tableAlignRight:/^ *-+: *$/,tableAlignCenter:/^ *:-+: *$/,tableAlignLeft:/^ *:-+ *$/,startATag:/^<a /i,endATag:/^<\/a>/i,startPreScriptTag:/^<(pre|code|kbd|script)(\s|>)/i,endPreScriptTag:/^<\/(pre|code|kbd|script)(\s|>)/i,startAngleBracket:/^</,endAngleBracket:/>$/,pedanticHrefTitle:/^([^'"]*[^\s])\s+(['"])(.*)\2/,unicodeAlphaNumeric:/[\p{L}\p{N}]/u,escapeTest:/[&<>"']/,escapeReplace:/[&<>"']/g,escapeTestNoEncode:/[<>"']|&(?!(#\d{1,7}|#[Xx][a-fA-F0-9]{1,6}|\w+);)/,escapeReplaceNoEncode:/[<>"']|&(?!(#\d{1,7}|#[Xx][a-fA-F0-9]{1,6}|\w+);)/g,caret:/(^|[^\[])\^/g,percentDecode:/%25/g,findPipe:/\|/g,splitPipe:/ \|/,slashPipe:/\\\|/g,carriageReturn:/\r\n|\r/g,spaceLine:/^ +$/gm,notSpaceStart:/^\S*/,endingNewline:/\n$/,listItemRegex:l=>new RegExp(`^( {0,3}${l})((?:[	 ][^\\n]*)?(?:\\n|$))`),nextBulletRegex:A(l=>new RegExp(`^ {0,${l}}(?:[*+-]|\\d{1,9}[.)])((?:[ 	][^\\n]*)?(?:\\n|$))`)),hrRegex:A(l=>new RegExp(`^ {0,${l}}((?:- *){3,}|(?:_ *){3,}|(?:\\* *){3,})(?:\\n+|$)`)),fencesBeginRegex:A(l=>new RegExp(`^ {0,${l}}(?:\`\`\`|~~~)`)),headingBeginRegex:A(l=>new RegExp(`^ {0,${l}}#`)),htmlBeginRegex:A(l=>new RegExp(`^ {0,${l}}<(?:[a-z].*>|!--)`,"i")),blockquoteBeginRegex:A(l=>new RegExp(`^ {0,${l}}>`))},Me=/^(?:[ \t]*(?:\n|$))+/,ze=/^((?: {4}| {0,3}\t)[^\n]+(?:\n(?:[ \t]*(?:\n|$))*)?)+/,Ee=/^ {0,3}(`{3,}(?=[^`\n]*(?:\n|$))|~{3,})([^\n]*)(?:\n|$)(?:|([\s\S]*?)(?:\n|$))(?: {0,3}\1[~`]* *(?=\n|$)|$)/,v=/^ {0,3}((?:-[\t ]*){3,}|(?:_[ \t]*){3,}|(?:\*[ \t]*){3,})(?:\n+|$)/,Ce=/^ {0,3}(#{1,6})(?=\s|$)(.*)(?:\n+|$)/,K=/ {0,3}(?:[*+-]|\d{1,9}[.)])/,ae=/^(?!bull |blockCode|fences|blockquote|heading|html|table)((?:.|\n(?!\s*?\n|bull |blockCode|fences|blockquote|heading|html|table))+?)\n {0,3}(=+|-+) *(?:\n+|$)/,le=d(ae).replace(/bull/g,K).replace(/blockCode/g,/(?: {4}| {0,3}\t)/).replace(/fences/g,/ {0,3}(?:`{3,}|~{3,})/).replace(/blockquote/g,/ {0,3}>/).replace(/heading/g,/ {0,3}#{1,6}(?:\s|$)/).replace(/html/g,/ {0,3}<[^\n>]+>\n/).replace(/\|table/g,"").getRegex(),Ae=d(ae).replace(/bull/g,K).replace(/blockCode/g,/(?: {4}| {0,3}\t)/).replace(/fences/g,/ {0,3}(?:`{3,}|~{3,})/).replace(/blockquote/g,/ {0,3}>/).replace(/heading/g,/ {0,3}#{1,6}(?:\s|$)/).replace(/html/g,/ {0,3}<[^\n>]+>\n/).replace(/table/g,/ {0,3}\|?(?:[:\- ]*\|)+[\:\- ]*\n/).getRegex(),W=/^([^\n]+(?:\n(?!hr|heading|lheading|blockquote|fences|list|html|table|[ \t]+\n)[^\n]+)*)/,Ie=/^[^\n]+/,X=/(?!\s*\])(?:\\[\s\S]|[^\[\]\\])+/,Be=d(/^ {0,3}\[(label)\]: *(?:\n[ \t]*)?([^<\s][^\s]*|<.*?>)(?:(?: +(?:\n[ \t]*)?| *\n[ \t]*)(title))? *(?:\n+|$)/).replace("label",X).replace("title",/(?:"(?:\\"?|[^"\\])*"|'[^'\n]*(?:\n[^'\n]+)*\n?'|\([^()]*\))/).getRegex(),De=d(/^(bull)([ \t][^\n]*?)?(?:\n|$)/).replace(/bull/g,K).getRegex(),Q="address|article|aside|base|basefont|blockquote|body|caption|center|col|colgroup|dd|details|dialog|dir|div|dl|dt|fieldset|figcaption|figure|footer|form|frame|frameset|h[1-6]|head|header|hr|html|iframe|legend|li|link|main|menu|menuitem|meta|nav|noframes|ol|optgroup|option|p|param|search|section|summary|table|tbody|td|tfoot|th|thead|title|tr|track|ul",J=/<!--(?:-?>|[\s\S]*?(?:-->|$))/,qe=d("^ {0,3}(?:<(script|pre|style|textarea)[\\s>][\\s\\S]*?(?:</\\1>[^\\n]*\\n*|$)|comment[^\\n]*(\\n+|$)|<\\?[\\s\\S]*?(?:\\?>[^\\n]*\\n*|$)|<![A-Z][\\s\\S]*?(?:>[^\\n]*\\n*|$)|<!\\[CDATA\\[[\\s\\S]*?(?:\\]\\]>[^\\n]*\\n*|$)|</?(tag)(?: +|\\n|/?>)[\\s\\S]*?(?:(?:\\n[ 	]*)+\\n|$)|<(?!script|pre|style|textarea)([a-z][\\w-]*)(?:attribute)*? */?>(?=[ \\t]*(?:\\n|$))[\\s\\S]*?(?:(?:\\n[ 	]*)+\\n|$)|</(?!script|pre|style|textarea)[a-z][\\w-]*\\s*>(?=[ \\t]*(?:\\n|$))[\\s\\S]*?(?:(?:\\n[ 	]*)+\\n|$))","i").replace("comment",J).replace("tag",Q).replace("attribute",/ +[a-zA-Z:_][\w.:-]*(?: *= *"[^"\n]*"| *= *'[^'\n]*'| *= *[^\s"'=<>`]+)?/).getRegex(),pe=l=>d(W).replace("hr",v).replace("heading"," {0,3}#{1,6}(?:\\s|$)").replace("|lheading","").replace("|table","").replace("blockquote"," {0,3}>").replace("fences"," {0,3}(?:`{3,}(?=[^`\\n]*(?:\\n|$))|~~~)[^\\n]*(?:\\n|$)").replace("list",l).replace("html","</?(?:tag)(?: +|\\n|/?>)|<(?:script|pre|style|textarea|!--)").replace("tag",Q).getRegex(),ve=pe(/ {0,3}(?:[*+-]|1[.)])[ \t]+[^ \t\n]/),He=pe(/ {0,3}(?:[*+-]|\d{1,9}[.)])(?:[ \t]|\n|$)/),Ze=d(/^( {0,3}> ?(paragraph|[^\n]*)(?:\n|$))+/).replace("paragraph",He).getRegex(),V={blockquote:Ze,code:ze,def:Be,fences:Ee,heading:Ce,hr:v,html:qe,lheading:le,list:De,newline:Me,paragraph:ve,table:E,text:Ie},ie=d("^ *([^\\n ].*)\\n {0,3}((?:\\| *)?:?-+:? *(?:\\| *:?-+:? *)*(?:\\| *)?)(?:\\n((?:(?! *\\n|hr|heading|blockquote|code|fences|list|html).*(?:\\n|$))*)\\n*|$)").replace("hr",v).replace("heading"," {0,3}#{1,6}(?:\\s|$)").replace("blockquote"," {0,3}>").replace("code","(?: {4}| {0,3}	)[^\\n]").replace("fences"," {0,3}(?:`{3,}(?=[^`\\n]*(?:\\n|$))|~~~)[^\\n]*(?:\\n|$)").replace("list"," {0,3}(?:[*+-]|1[.)])[ \\t]").replace("html","</?(?:tag)(?: +|\\n|/?>)|<(?:script|pre|style|textarea|!--)").replace("tag",Q).getRegex(),Ge={...V,lheading:Ae,table:ie,paragraph:d(W).replace("hr",v).replace("heading"," {0,3}#{1,6}(?:\\s|$)").replace("|lheading","").replace("table",ie).replace("blockquote"," {0,3}>").replace("fences"," {0,3}(?:`{3,}(?=[^`\\n]*(?:\\n|$))|~~~)[^\\n]*(?:\\n|$)").replace("list"," {0,3}(?:[*+-]|1[.)])[ \\t]+[^ \\t\\n]").replace("html","</?(?:tag)(?: +|\\n|/?>)|<(?:script|pre|style|textarea|!--)").replace("tag",Q).getRegex()},Qe={...V,html:d(`^ *(?:comment *(?:\\n|\\s*$)|<(tag)[\\s\\S]+?</\\1> *(?:\\n{2,}|\\s*$)|<tag(?:"[^"]*"|'[^']*'|\\s[^'"/>\\s]*)*?/?> *(?:\\n{2,}|\\s*$))`).replace("comment",J).replace(/tag/g,"(?!(?:a|em|strong|small|s|cite|q|dfn|abbr|data|time|code|var|samp|kbd|sub|sup|i|b|u|mark|ruby|rt|rp|bdi|bdo|span|br|wbr|ins|del|img)\\b)\\w+(?!:|[^\\w\\s@]*@)\\b").getRegex(),def:/^ *\[([^\]]+)\]: *<?([^\s>]+)>?(?: +(["(][^\n]+[")]))? *(?:\n+|$)/,heading:/^(#{1,6})(.*)(?:\n+|$)/,fences:E,lheading:/^(.+?)\n {0,3}(=+|-+) *(?:\n+|$)/,paragraph:d(W).replace("hr",v).replace("heading",` *#{1,6} *[^
]`).replace("lheading",le).replace("|table","").replace("blockquote"," {0,3}>").replace("|fences","").replace("|list","").replace("|html","").replace("|tag","").getRegex()},Ne=/^\\([!"#$%&'()*+,\-./:;<=>?@\[\]\\^_`{|}~])/,je=/^(`+)([^`]|[^`][\s\S]*?[^`])\1(?!`)/,ue=/^( {2,}|\\)\n(?!\s*$)/,Fe=/^(`+|[^`])(?:(?= {2,}\n)|[\s\S]*?(?:(?=[\\<!\[`*_]|\b_|$)|[^ ](?= {2,}\n)))/,$=/[\p{P}\p{S}]/u,I=/[\s\p{P}\p{S}]/u,H=/[^\s\p{P}\p{S}]/u,Ue=d(/^((?![*_])punctSpace)/,"u").replace(/punctSpace/g,I).getRegex(),Ke=/[\p{Pi}\p{Ps}"']/u,ce=/(?!~)[\p{P}\p{S}]/u,We=/(?!~)[\s\p{P}\p{S}]/u,Xe=/(?:[^\s\p{P}\p{S}]|~)/u,Je=d(/link|precode-code|html/,"g").replace("link",/\[(?:[^\[\]`]|(?<a>`+)[^`]+\k<a>(?!`))*?\]\((?:\\[\s\S]|[^\\\(\)]|\((?:\\[\s\S]|[^\\\(\)])*\))*\)/).replace("precode-",Le?"(?<!`)()":"(^^|[^`])").replace("code",/(?<b>`+)[^`]+\k<b>(?!`)/).replace("html",/<(?! )[^<>]*?>/).getRegex(),he=/^(?:\*+(?:((?!\*)punct)|([^\s*]))?)|^_+(?:((?!_)punct)|([^\s_]))?/,Ve=d(he,"u").replace(/punct/g,$).getRegex(),Ye=d(he,"u").replace(/punct/g,ce).getRegex(),et=/^(?:\*+(?:((?!\*)(?!openQuote)punct)|([^\s*]))?)|^_+(?:((?!_)(?!openQuote)punct)|([^\s_]))?/,tt=d(et,"u").replace(/openQuote/g,Ke).replace(/punct/g,$).getRegex(),de="^[^_*]*?__[^_*]*?\\*[^_*]*?(?=__)|[^*]+(?=[^*])|(?!\\*)punct(\\*+)(?=[\\s]|$)|notPunctSpace(\\*+)(?!\\*)(?=punctSpace|$)|(?!\\*)punctSpace(\\*+)(?=notPunctSpace)|[\\s](\\*+)(?!\\*)(?=punct)|(?!\\*)punct(\\*+)(?!\\*)(?=punct)|notPunctSpace(\\*+)(?=notPunctSpace)",nt=d(de,"gu").replace(/notPunctSpace/g,H).replace(/punctSpace/g,I).replace(/punct/g,$).getRegex(),rt=d(de,"gu").replace(/notPunctSpace/g,Xe).replace(/punctSpace/g,We).replace(/punct/g,ce).getRegex(),st="^[^_*]*?__[^_*]*?\\*[^_*]*?(?=__)|[^*]+(?=[^*])|(?!\\*)punct(\\*+)(?=[\\s]|$)|notPunctSpace(\\*+)(?!\\*)(?=punctSpace|$)|(?!\\*)[\\s](\\*+)(?=notPunctSpace)|[\\s](\\*+)(?!\\*)(?=punct)|(?!\\*)punct(\\*+)(?!\\*)(?=punct)|(?:(?!\\*)punct|notPunctSpace)(\\*+)(?!\\*)(?=notPunctSpace)",it=d(st,"gu").replace(/notPunctSpace/g,H).replace(/punctSpace/g,I).replace(/punct/g,$).getRegex(),ot=d("^[^_*]*?\\*\\*[^_*]*?_[^_*]*?(?=\\*\\*)|[^_]+(?=[^_])|(?!_)punct(_+)(?=[\\s]|$)|notPunctSpace(_+)(?!_)(?=punctSpace|$)|(?!_)punctSpace(_+)(?=notPunctSpace)|[\\s](_+)(?!_)(?=punct)|(?!_)punct(_+)(?!_)(?=punct)","gu").replace(/notPunctSpace/g,H).replace(/punctSpace/g,I).replace(/punct/g,$).getRegex(),at="^[^_*]*?\\*\\*[^_*]*?_[^_*]*?(?=\\*\\*)|[^_]+(?=[^_])|(?!_)punct(_+)(?=[\\s]|$)|notPunctSpace(_+)(?!_)(?=punctSpace|$)|(?!_)[\\s](_+)(?=notPunctSpace)|[\\s](_+)(?!_)(?=punct)|(?!_)punct(_+)(?!_)(?=punct)|(?:(?!_)punct|notPunctSpace)(_+)(?!_)(?=notPunctSpace)",lt=d(at,"gu").replace(/notPunctSpace/g,H).replace(/punctSpace/g,I).replace(/punct/g,$).getRegex(),pt=d(/^~~?(?:((?!~)punct)|[^\s~])/,"u").replace(/punct/g,$).getRegex(),ut="^[^~]+(?=[^~])|(?!~)punct(~~?)(?=[\\s]|$)|notPunctSpace(~~?)(?!~)(?=punctSpace|$)|(?!~)punctSpace(~~?)(?=notPunctSpace)|[\\s](~~?)(?!~)(?=punct)|(?!~)punct(~~?)(?!~)(?=punct)|notPunctSpace(~~?)(?=notPunctSpace)",ct=d(ut,"gu").replace(/notPunctSpace/g,H).replace(/punctSpace/g,I).replace(/punct/g,$).getRegex(),ht=d(/\\(punct)/,"gu").replace(/punct/g,$).getRegex(),dt=d(/^<(scheme:[^\s\x00-\x1f<>]*|email)>/).replace("scheme",/[a-zA-Z][a-zA-Z0-9+.-]{1,31}/).replace("email",/[a-zA-Z0-9.!#$%&'*+/=?^_`{|}~-]+(@)[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?(?:\.[a-zA-Z0-9](?:[a-zA-Z0-9-]{0,61}[a-zA-Z0-9])?)+(?![-_])/).getRegex(),kt=d(J).replace("(?:-->|$)","-->").getRegex(),gt=d("^comment|^</[a-zA-Z][\\w:-]*\\s*>|^<[a-zA-Z][\\w-]*(?:attribute)*?\\s*/?>|^<\\?[\\s\\S]*?\\?>|^<![a-zA-Z]+\\s[\\s\\S]*?>|^<!\\[CDATA\\[[\\s\\S]*?\\]\\]>").replace("comment",kt).replace("attribute",/\s+[a-zA-Z:_][\w.:-]*(?:\s*=\s*"[^"]*"|\s*=\s*'[^']*'|\s*=\s*[^\s"'=<>`]+)?/).getRegex(),G=/(?:\[(?:\\[\s\S]|[^\[\]\\])*\]|\\[\s\S]|`+(?!`)[^`]*?`+(?!`)|``+(?=\])|[^\[\]\\`])*?/,ft=d(/^!?\[(label)\]\(\s*(href)(?:(?:[ \t]+(?:\n[ \t]*)?|\n[ \t]*)(title))?\s*\)/).replace("label",G).replace("href",/<(?:\\.|[^\n<>\\])+>|[^ \t\n\x00-\x1f]+|(?=\))/).replace("title",/"(?:\\"?|[^"\\])*"|'(?:\\'?|[^'\\])*'|\((?:\\\)?|[^)\\])*\)/).getRegex(),ke=d(/^!?\[(label)\]\[(ref)\]/).replace("label",G).replace("ref",X).getRegex(),ge=d(/^!?\[(ref)\](?:\[\])?/).replace("ref",X).getRegex(),mt=d("reflink|nolink(?!\\()","g").replace("reflink",ke).replace("nolink",ge).getRegex(),oe=/[hH][tT][tT][pP][sS]?|[fF][tT][pP]/,Y={_backpedal:E,anyPunctuation:ht,autolink:dt,blockSkip:Je,br:ue,code:je,del:E,delLDelim:E,delRDelim:E,emStrongLDelim:Ve,emStrongRDelimAst:nt,emStrongRDelimUnd:ot,escape:Ne,link:ft,nolink:ge,punctuation:Ue,reflink:ke,reflinkSearch:mt,tag:gt,text:Fe,url:E},xt={...Y,emStrongLDelim:tt,emStrongRDelimAst:it,emStrongRDelimUnd:lt,link:d(/^!?\[(label)\]\((.*?)\)/).replace("label",G).getRegex(),reflink:d(/^!?\[(label)\]\s*\[([^\]]*)\]/).replace("label",G).getRegex()},U={...Y,emStrongRDelimAst:rt,emStrongLDelim:Ye,delLDelim:pt,delRDelim:ct,url:d(/^((?:protocol):\/\/|www\.)(?:[a-zA-Z0-9\-]+\.?)+[^\s<]*|^email/).replace("protocol",oe).replace("email",/[A-Za-z0-9._+-]+(@)[a-zA-Z0-9-_]+(?:\.[a-zA-Z0-9-_]*[a-zA-Z0-9])+(?![-_])/).getRegex(),_backpedal:/(?:[^?!.,:;*_'"~()&]+|\([^)]*\)|&(?![a-zA-Z0-9]+;$)|[?!.,:;*_'"~)]+(?!$))+/,del:/^(~~?)(?=[^\s~])((?:\\[\s\S]|[^\\])*?(?:\\[\s\S]|[^\s~\\]))\1(?=[^~]|$)/,text:d(/^(`+|~+|[^`~])(?:(?=[`~])|(?= {2,}\n)|(?=[a-zA-Z0-9.!#$%&'*+\/=?_`{\|}~-]+@)|[\s\S]*?(?:(?=[\\<!\[`*~_]|\b_|protocol:\/\/|www\.|$)|[^ ](?= {2,}\n)|[^a-zA-Z0-9.!#$%&'*+\/=?_`{\|}~-](?=[a-zA-Z0-9.!#$%&'*+\/=?_`{\|}~-]+@)))/).replace("protocol",oe).getRegex()},bt={...U,br:d(ue).replace("{2,}","*").getRegex(),text:d(U.text).replace("\\b_","\\b_| {2,}\\n").replace(/\{2,\}/g,"*").getRegex()},Z={normal:V,gfm:Ge,pedantic:Qe},B={normal:Y,gfm:U,breaks:bt,pedantic:xt};var Rt={"&":"&amp;","<":"&lt;",">":"&gt;",'"':"&quot;","'":"&#39;"},fe=l=>Rt[l];function O(l,e){if(e){if(m.escapeTest.test(l))return l.replace(m.escapeReplace,fe)}else if(m.escapeTestNoEncode.test(l))return l.replace(m.escapeReplaceNoEncode,fe);return l}function ee(l){try{l=encodeURI(l).replace(m.percentDecode,"%")}catch{return null}return l}function te(l,e){let t=l.replace(m.findPipe,(r,i,o)=>{let p=!1,a=i;for(;--a>=0&&o[a]==="\\";)p=!p;return p?"|":" |"}),n=t.split(m.splitPipe),s=0;if(n[0].trim()||n.shift(),n.length>0&&!n.at(-1)?.trim()&&n.pop(),e)if(n.length>e)n.splice(e);else for(;n.length<e;)n.push("");for(;s<n.length;s++)n[s]=n[s].trim().replace(m.slashPipe,"|");return n}function L(l,e,t){let n=l.length;if(n===0)return"";let s=0;for(;s<n;){let r=l.charAt(n-s-1);if(r===e&&!t)s++;else if(r!==e&&t)s++;else break}return l.slice(0,n-s)}function ne(l){let e=l.split(`
`),t=e.length-1;for(;t>=0&&m.blankLine.test(e[t]);)t--;return e.length-t<=2?l:e.slice(0,t+1).join(`
`)}function me(l,e){if(l.indexOf(e[1])===-1)return-1;let t=0;for(let n=0;n<l.length;n++)if(l[n]==="\\")n++;else if(l[n]===e[0])t++;else if(l[n]===e[1]&&(t--,t<0))return n;return t>0?-2:-1}function xe(l,e=0){let t=e,n="";for(let s of l)if(s==="	"){let r=4-t%4;n+=" ".repeat(r),t+=r}else n+=s,t++;return n}function be(l,e,t,n,s){let r=e.href,i=e.title||null,o=l[1].replace(s.other.outputLinkReplace,"$1");n.state.inLink=!0;let p={type:l[0].charAt(0)==="!"?"image":"link",raw:t,href:r,title:i,text:o,tokens:n.inlineTokens(o)};return n.state.inLink=!1,p}function Tt(l,e,t){let n=l.match(t.other.indentCodeCompensation);if(n===null)return e;let s=n[1];return e.split(`
`).map(r=>{let i=r.match(t.other.beginningSpace);if(i===null)return r;let[o]=i;return o.length>=s.length?r.slice(s.length):r}).join(`
`)}var w=class{options;rules;lexer;constructor(e){this.options=e||R}space(e){let t=this.rules.block.newline.exec(e);if(t&&t[0].length>0)return{type:"space",raw:t[0]}}code(e){let t=this.rules.block.code.exec(e);if(t){let n=this.options.pedantic?t[0]:ne(t[0]),s=n.replace(this.rules.other.codeRemoveIndent,"");return{type:"code",raw:n,codeBlockStyle:"indented",text:s}}}fences(e){let t=this.rules.block.fences.exec(e);if(t){let n=t[0],s=Tt(n,t[3]||"",this.rules);return{type:"code",raw:n,lang:t[2]?t[2].trim().replace(this.rules.inline.anyPunctuation,"$1"):t[2],text:s}}}heading(e){let t=this.rules.block.heading.exec(e);if(t){let n=t[2].trim();if(this.rules.other.endingHash.test(n)){let s=L(n,"#");(this.options.pedantic||!s||this.rules.other.endingSpaceChar.test(s))&&(n=s.trim())}return{type:"heading",raw:L(t[0],`
`),depth:t[1].length,text:n,tokens:this.lexer.inline(n)}}}hr(e){let t=this.rules.block.hr.exec(e);if(t)return{type:"hr",raw:L(t[0],`
`)}}blockquote(e){let t=this.rules.block.blockquote.exec(e);if(t){let n=L(t[0],`
`).split(`
`),s="",r="",i=[];for(;n.length>0;){let o=!1,p=[],a;for(a=0;a<n.length;a++)if(this.rules.other.blockquoteStart.test(n[a]))p.push(n[a]),o=!0;else if(!o)p.push(n[a]);else break;n=n.slice(a);let u=p.join(`
`),c=u.replace(this.rules.other.blockquoteSetextReplace,`
    $1`).replace(this.rules.other.blockquoteSetextReplace2,"");s=s?`${s}
${u}`:u,r=r?`${r}
${c}`:c;let h=this.lexer.state.top;if(this.lexer.state.top=!0,this.lexer.blockTokens(c,i,!0),this.lexer.state.top=h,n.length===0)break;let k=i.at(-1);if(k?.type==="code")break;if(k?.type==="blockquote"){let T=k,f=n.join(`
`),S=T.raw+`
`+f.replace(this.rules.other.blockquoteSetextReplace2,""),M=this.blockquote(S);i[i.length-1]=M,s=`${s}
${f}`,r=r.substring(0,r.length-T.text.length)+M.text;break}else if(k?.type==="list"){let T=k,f=T.raw+`
`+n.join(`
`),S=this.list(f);i[i.length-1]=S,s=s.substring(0,s.length-k.raw.length)+S.raw,r=r.substring(0,r.length-T.raw.length)+S.raw,n=f.substring(i.at(-1).raw.length).split(`
`);continue}}return{type:"blockquote",raw:s,tokens:i,text:r}}}list(e){let t=this.rules.block.list.exec(e);if(t){let n=t[1].trim(),s=n.length>1,r={type:"list",raw:"",ordered:s,start:s?+n.slice(0,-1):"",loose:!1,items:[]};n=s?`\\d{1,9}\\${n.slice(-1)}`:`\\${n}`,this.options.pedantic&&(n=s?n:"[*+-]");let i=this.rules.other.listItemRegex(n),o=!1;for(;e;){let a=!1,u="",c="";if(!(t=i.exec(e))||this.rules.block.hr.test(e))break;u=t[0],e=e.substring(u.length);let h=xe(t[2].split(`
`,1)[0],t[1].length),k=e.split(`
`,1)[0],T=!h.trim(),f=0;if(this.options.pedantic?(f=2,c=h.trimStart()):T?f=t[1].length+1:(f=h.search(this.rules.other.nonSpaceChar),f=f>4?1:f,c=h.slice(f),f+=t[1].length),T&&this.rules.other.blankLine.test(k)&&(u+=k+`
`,e=e.substring(k.length+1),a=!0),!a){let S=this.rules.other.nextBulletRegex(f),M=this.rules.other.hrRegex(f),re=this.rules.other.fencesBeginRegex(f),se=this.rules.other.headingBeginRegex(f),Te=this.rules.other.htmlBeginRegex(f),Oe=this.rules.other.blockquoteBeginRegex(f);for(;e;){let N=e.split(`
`,1)[0],q;if(k=N,this.options.pedantic?(k=k.replace(this.rules.other.listReplaceNesting,"  "),q=k):q=k.replace(this.rules.other.tabCharGlobal,"    "),re.test(k)||se.test(k)||Te.test(k)||Oe.test(k)||S.test(k)||M.test(k))break;if(q.search(this.rules.other.nonSpaceChar)>=f||!k.trim())c+=`
`+q.slice(f);else{if(T||h.replace(this.rules.other.tabCharGlobal,"    ").search(this.rules.other.nonSpaceChar)>=4||re.test(h)||se.test(h)||M.test(h))break;c+=`
`+k}T=!k.trim(),u+=N+`
`,e=e.substring(N.length+1),h=q.slice(f)}}r.loose||(o?r.loose=!0:this.rules.other.doubleBlankLine.test(u)&&(o=!0)),r.items.push({type:"list_item",raw:u,task:!!this.options.gfm&&this.rules.other.listIsTask.test(c),loose:!1,text:c,tokens:[]}),r.raw+=u}let p=r.items.at(-1);if(p)p.raw=p.raw.trimEnd(),p.text=p.text.trimEnd();else return;r.raw=r.raw.trimEnd();for(let a of r.items)if(this.lexer.state.top=!1,a.tokens=this.lexer.blockTokens(a.text,[]),!r.loose){let u=a.tokens.filter(h=>h.type==="space"),c=u.length>0&&u.some(h=>this.rules.other.anyLine.test(h.raw));r.loose=c}for(let a of r.items){let u=a.tokens[0];if(a.task&&(u?.type==="text"||u?.type==="paragraph")){a.text=a.text.replace(this.rules.other.listReplaceTask,""),u.raw=u.raw.replace(this.rules.other.listReplaceTask,""),u.text=u.text.replace(this.rules.other.listReplaceTask,"");for(let h=this.lexer.inlineQueue.length-1;h>=0;h--)if(this.rules.other.listIsTask.test(this.lexer.inlineQueue[h].src)){this.lexer.inlineQueue[h].src=this.lexer.inlineQueue[h].src.replace(this.rules.other.listReplaceTask,"");break}let c=this.rules.other.listTaskCheckbox.exec(a.raw);if(c){let h={type:"checkbox",raw:c[0]+" ",checked:c[0]!=="[ ]"};a.checked=h.checked,r.loose?a.tokens[0]&&["paragraph","text"].includes(a.tokens[0].type)&&"tokens"in a.tokens[0]&&a.tokens[0].tokens?(a.tokens[0].raw=h.raw+a.tokens[0].raw,a.tokens[0].text=h.raw+a.tokens[0].text,a.tokens[0].tokens.unshift(h)):a.tokens.unshift({type:"paragraph",raw:h.raw,text:h.raw,tokens:[h]}):a.tokens.unshift(h)}}else a.task&&(a.task=!1)}if(r.loose)for(let a of r.items){a.loose=!0;for(let u of a.tokens)u.type==="text"&&(u.type="paragraph")}return r}}html(e){let t=this.rules.block.html.exec(e);if(t){let n=ne(t[0]);return{type:"html",block:!0,raw:n,pre:t[1]==="pre"||t[1]==="script"||t[1]==="style",text:n}}}def(e){let t=this.rules.block.def.exec(e);if(t){let n=t[1].toLowerCase().replace(this.rules.other.multipleSpaceGlobal," "),s=t[2]?t[2].replace(this.rules.other.hrefBrackets,"$1").replace(this.rules.inline.anyPunctuation,"$1"):"",r=t[3]?t[3].substring(1,t[3].length-1).replace(this.rules.inline.anyPunctuation,"$1"):t[3];return{type:"def",tag:n,raw:L(t[0],`
`),href:s,title:r}}}table(e){let t=this.rules.block.table.exec(e);if(!t||!this.rules.other.tableDelimiter.test(t[2]))return;let n=te(t[1]),s=t[2].replace(this.rules.other.tableAlignChars,"").split("|"),r=t[3]?.trim()?t[3].replace(this.rules.other.tableRowBlankLine,"").split(`
`):[],i={type:"table",raw:L(t[0],`
`),header:[],align:[],rows:[]};if(n.length===s.length){for(let o of s)this.rules.other.tableAlignRight.test(o)?i.align.push("right"):this.rules.other.tableAlignCenter.test(o)?i.align.push("center"):this.rules.other.tableAlignLeft.test(o)?i.align.push("left"):i.align.push(null);for(let o=0;o<n.length;o++)i.header.push({text:n[o],tokens:this.lexer.inline(n[o]),header:!0,align:i.align[o]});for(let o of r)i.rows.push(te(o,i.header.length).map((p,a)=>({text:p,tokens:this.lexer.inline(p),header:!1,align:i.align[a]})));return i}}lheading(e){let t=this.rules.block.lheading.exec(e);if(t){let n=t[1].trim();return{type:"heading",raw:L(t[0],`
`),depth:t[2].charAt(0)==="="?1:2,text:n,tokens:this.lexer.inline(n)}}}paragraph(e){let t=this.rules.block.paragraph.exec(e);if(t){let n=t[1].charAt(t[1].length-1)===`
`?t[1].slice(0,-1):t[1];return{type:"paragraph",raw:t[0],text:n,tokens:this.lexer.inline(n)}}}text(e){let t=this.rules.block.text.exec(e);if(t)return{type:"text",raw:t[0],text:t[0],tokens:this.lexer.inline(t[0])}}escape(e){let t=this.rules.inline.escape.exec(e);if(t)return{type:"escape",raw:t[0],text:t[1]}}tag(e){let t=this.rules.inline.tag.exec(e);if(t)return!this.lexer.state.inLink&&this.rules.other.startATag.test(t[0])?this.lexer.state.inLink=!0:this.lexer.state.inLink&&this.rules.other.endATag.test(t[0])&&(this.lexer.state.inLink=!1),!this.lexer.state.inRawBlock&&this.rules.other.startPreScriptTag.test(t[0])?this.lexer.state.inRawBlock=!0:this.lexer.state.inRawBlock&&this.rules.other.endPreScriptTag.test(t[0])&&(this.lexer.state.inRawBlock=!1),{type:"html",raw:t[0],inLink:this.lexer.state.inLink,inRawBlock:this.lexer.state.inRawBlock,block:!1,text:t[0]}}link(e){let t=this.rules.inline.link.exec(e);if(t){let n=t[2].trim();if(!this.options.pedantic&&this.rules.other.startAngleBracket.test(n)){if(!this.rules.other.endAngleBracket.test(n))return;let i=L(n.slice(0,-1),"\\");if((n.length-i.length)%2===0)return}else{let i=me(t[2],"()");if(i===-2)return;if(i>-1){let p=(t[0].indexOf("!")===0?5:4)+t[1].length+i;t[2]=t[2].substring(0,i),t[0]=t[0].substring(0,p).trim(),t[3]=""}}let s=t[2],r="";if(this.options.pedantic){let i=this.rules.other.pedanticHrefTitle.exec(s);i&&(s=i[1],r=i[3])}else r=t[3]?t[3].slice(1,-1):"";return s=s.trim(),this.rules.other.startAngleBracket.test(s)&&(this.options.pedantic&&!this.rules.other.endAngleBracket.test(n)?s=s.slice(1):s=s.slice(1,-1)),be(t,{href:s&&s.replace(this.rules.inline.anyPunctuation,"$1"),title:r&&r.replace(this.rules.inline.anyPunctuation,"$1")},t[0],this.lexer,this.rules)}}reflink(e,t){let n;if((n=this.rules.inline.reflink.exec(e))||(n=this.rules.inline.nolink.exec(e))){let s=(n[2]||n[1]).replace(this.rules.other.multipleSpaceGlobal," "),r=t[s.toLowerCase()];if(!r){let i=n[0].charAt(0);return{type:"text",raw:i,text:i}}return be(n,r,n[0],this.lexer,this.rules)}}emStrong(e,t,n=""){let s=this.rules.inline.emStrongLDelim.exec(e);if(!s||!s[1]&&!s[2]&&!s[3]&&!s[4]||s[4]&&n.match(this.rules.other.unicodeAlphaNumeric))return;if(!(s[1]||s[3]||"")||!n||this.rules.inline.punctuation.exec(n)){let i=[...s[0]].length-1,o,p,a=i,u=0,c=s[0][0],h=n===c,k=c==="*"?this.rules.inline.emStrongRDelimAst:this.rules.inline.emStrongRDelimUnd;for(k.lastIndex=0,t=t.slice(-1*e.length+i);(s=k.exec(t))!==null;){if(o=s[1]||s[2]||s[3]||s[4]||s[5]||s[6],!o)continue;if(p=[...o].length,s[3]||s[4]){a+=p;continue}else if(s[5]||s[6]){if(i%3&&!((i+p)%3)){u+=p;continue}if(h)break}if(a-=p,a>0)continue;p=Math.min(p,p+a+u);let T=[...s[0]][0].length,f=e.slice(0,i+s.index+T+p);if(Math.min(i,p)%2){let M=f.slice(1,-1);return{type:"em",raw:f,text:M,tokens:this.lexer.inlineTokens(M)}}let S=f.slice(2,-2);return{type:"strong",raw:f,text:S,tokens:this.lexer.inlineTokens(S)}}}}codespan(e){let t=this.rules.inline.code.exec(e);if(t){let n=t[2].replace(this.rules.other.newLineCharGlobal," "),s=this.rules.other.nonSpaceChar.test(n),r=this.rules.other.startingSpaceChar.test(n)&&this.rules.other.endingSpaceChar.test(n);return s&&r&&(n=n.substring(1,n.length-1)),{type:"codespan",raw:t[0],text:n}}}br(e){let t=this.rules.inline.br.exec(e);if(t)return{type:"br",raw:t[0]}}del(e,t,n=""){let s=this.rules.inline.delLDelim.exec(e);if(!s)return;if(!(s[1]||"")||!n||this.rules.inline.punctuation.exec(n)){let i=[...s[0]].length-1,o,p,a=i,u=this.rules.inline.delRDelim;for(u.lastIndex=0,t=t.slice(-1*e.length+i);(s=u.exec(t))!==null;){if(o=s[1]||s[2]||s[3]||s[4]||s[5]||s[6],!o||(p=[...o].length,p!==i))continue;if(s[3]||s[4]){a+=p;continue}if(a-=p,a>0)continue;p=Math.min(p,p+a);let c=[...s[0]][0].length,h=e.slice(0,i+s.index+c+p),k=h.slice(i,-i);return{type:"del",raw:h,text:k,tokens:this.lexer.inlineTokens(k)}}}}autolink(e){let t=this.rules.inline.autolink.exec(e);if(t){let n,s;return t[2]==="@"?(n=t[1],s="mailto:"+n):(n=t[1],s=n),{type:"link",raw:t[0],text:n,href:s,tokens:[{type:"text",raw:n,text:n}]}}}url(e){let t;if(t=this.rules.inline.url.exec(e)){let n,s;if(t[2]==="@")n=t[0],s="mailto:"+n;else{let r;do r=t[0],t[0]=this.rules.inline._backpedal.exec(t[0])?.[0]??"";while(r!==t[0]);n=t[0],t[1]==="www."?s="http://"+t[0]:s=t[0]}return{type:"link",raw:t[0],text:n,href:s,tokens:[{type:"text",raw:n,text:n}]}}}inlineText(e){let t=this.rules.inline.text.exec(e);if(t){let n=this.lexer.state.inRawBlock;return{type:"text",raw:t[0],text:t[0],escaped:n}}}};var x=class l{tokens;options;state;inlineQueue;tokenizer;constructor(e){this.tokens=[],this.tokens.links=Object.create(null),this.options=e||R,this.options.tokenizer=this.options.tokenizer||new w,this.tokenizer=this.options.tokenizer,this.tokenizer.options=this.options,this.tokenizer.lexer=this,this.inlineQueue=[],this.state={inLink:!1,inRawBlock:!1,top:!0};let t={other:m,block:Z.normal,inline:B.normal};this.options.pedantic?(t.block=Z.pedantic,t.inline=B.pedantic):this.options.gfm&&(t.block=Z.gfm,this.options.breaks?t.inline=B.breaks:t.inline=B.gfm),this.tokenizer.rules=t}static get rules(){return{block:Z,inline:B}}static lex(e,t){return new l(t).lex(e)}static lexInline(e,t){return new l(t).inlineTokens(e)}lex(e){e=e.replace(m.carriageReturn,`
`),this.blockTokens(e,this.tokens);for(let t=0;t<this.inlineQueue.length;t++){let n=this.inlineQueue[t];this.inlineTokens(n.src,n.tokens)}return this.inlineQueue=[],this.tokens}blockTokens(e,t=[],n=!1){this.tokenizer.lexer=this,this.options.pedantic&&(e=e.replace(m.tabCharGlobal,"    ").replace(m.spaceLine,""));let s=1/0;for(;e;){if(e.length<s)s=e.length;else{this.infiniteLoopError(e.charCodeAt(0));break}let r;if(this.options.extensions?.block?.some(o=>(r=o.call({lexer:this},e,t))?(e=e.substring(r.raw.length),t.push(r),!0):!1))continue;if(r=this.tokenizer.space(e)){e=e.substring(r.raw.length);let o=t.at(-1);r.raw.length===1&&o!==void 0?o.raw+=`
`:t.push(r);continue}if(r=this.tokenizer.code(e)){e=e.substring(r.raw.length);let o=t.at(-1);o?.type==="paragraph"||o?.type==="text"?(o.raw+=(o.raw.endsWith(`
`)?"":`
`)+r.raw,o.text+=`
`+r.text,this.inlineQueue.at(-1).src=o.text):t.push(r);continue}if(r=this.tokenizer.fences(e)){e=e.substring(r.raw.length),t.push(r);continue}if(r=this.tokenizer.heading(e)){e=e.substring(r.raw.length),t.push(r);continue}if(r=this.tokenizer.hr(e)){e=e.substring(r.raw.length),t.push(r);continue}if(r=this.tokenizer.blockquote(e)){e=e.substring(r.raw.length),t.push(r);continue}if(r=this.tokenizer.list(e)){e=e.substring(r.raw.length),t.push(r);continue}if(r=this.tokenizer.html(e)){e=e.substring(r.raw.length),t.push(r);continue}if(r=this.tokenizer.def(e)){e=e.substring(r.raw.length);let o=t.at(-1);o?.type==="paragraph"||o?.type==="text"?(o.raw+=(o.raw.endsWith(`
`)?"":`
`)+r.raw,o.text+=`
`+r.raw,this.inlineQueue.at(-1).src=o.text):this.tokens.links[r.tag]||(this.tokens.links[r.tag]={href:r.href,title:r.title},t.push(r));continue}if(r=this.tokenizer.table(e)){e=e.substring(r.raw.length),t.push(r);continue}if(r=this.tokenizer.lheading(e)){e=e.substring(r.raw.length),t.push(r);continue}let i=e;if(this.options.extensions?.startBlock){let o=1/0,p=e.slice(1),a;this.options.extensions.startBlock.forEach(u=>{a=u.call({lexer:this},p),typeof a=="number"&&a>=0&&(o=Math.min(o,a))}),o<1/0&&o>=0&&(i=e.substring(0,o+1))}if(this.state.top&&(r=this.tokenizer.paragraph(i))){let o=t.at(-1);n&&o?.type==="paragraph"?(o.raw+=(o.raw.endsWith(`
`)?"":`
`)+r.raw,o.text+=`
`+r.text,this.inlineQueue.pop(),this.inlineQueue.at(-1).src=o.text):t.push(r),n=i.length!==e.length,e=e.substring(r.raw.length);continue}if(r=this.tokenizer.text(e)){e=e.substring(r.raw.length);let o=t.at(-1);o?.type==="text"?(o.raw+=(o.raw.endsWith(`
`)?"":`
`)+r.raw,o.text+=`
`+r.text,this.inlineQueue.pop(),this.inlineQueue.at(-1).src=o.text):t.push(r);continue}if(e){this.infiniteLoopError(e.charCodeAt(0));break}}return this.state.top=!0,t}inline(e,t=[]){return this.inlineQueue.push({src:e,tokens:t}),t}inlineTokens(e,t=[]){this.tokenizer.lexer=this;let n=e;if(this.tokens.links){let o=Object.keys(this.tokens.links);o.length>0&&(n=n.replace(this.tokenizer.rules.inline.reflinkSearch,p=>o.includes(p.slice(p.lastIndexOf("[")+1,-1))?"["+"a".repeat(p.length-2)+"]":p))}n=n.replace(this.tokenizer.rules.inline.anyPunctuation,o=>"+".repeat(o.length)),n=n.replace(this.tokenizer.rules.inline.blockSkip,(o,p,a)=>{let u=a?a.length:0;return o.slice(0,u)+"["+"a".repeat(o.length-u-2)+"]"}),n=this.options.hooks?.emStrongMask?.call({lexer:this},n)??n;let s=!1,r="",i=1/0;for(;e;){if(e.length<i)i=e.length;else{this.infiniteLoopError(e.charCodeAt(0));break}s||(r=""),s=!1;let o;if(this.options.extensions?.inline?.some(a=>(o=a.call({lexer:this},e,t))?(e=e.substring(o.raw.length),t.push(o),!0):!1))continue;if(o=this.tokenizer.escape(e)){e=e.substring(o.raw.length),t.push(o);continue}if(o=this.tokenizer.tag(e)){e=e.substring(o.raw.length),t.push(o);continue}if(o=this.tokenizer.link(e)){e=e.substring(o.raw.length),t.push(o);continue}if(o=this.tokenizer.reflink(e,this.tokens.links)){e=e.substring(o.raw.length);let a=t.at(-1);o.type==="text"&&a?.type==="text"?(a.raw+=o.raw,a.text+=o.text):t.push(o);continue}if(o=this.tokenizer.emStrong(e,n,r)){e=e.substring(o.raw.length),t.push(o);continue}if(o=this.tokenizer.codespan(e)){e=e.substring(o.raw.length),t.push(o);continue}if(o=this.tokenizer.br(e)){e=e.substring(o.raw.length),t.push(o);continue}if(o=this.tokenizer.del(e,n,r)){e=e.substring(o.raw.length),t.push(o);continue}if(o=this.tokenizer.autolink(e)){e=e.substring(o.raw.length),t.push(o);continue}if(!this.state.inLink&&(o=this.tokenizer.url(e))){e=e.substring(o.raw.length),t.push(o);continue}let p=e;if(this.options.extensions?.startInline){let a=1/0,u=e.slice(1),c;this.options.extensions.startInline.forEach(h=>{c=h.call({lexer:this},u),typeof c=="number"&&c>=0&&(a=Math.min(a,c))}),a<1/0&&a>=0&&(p=e.substring(0,a+1))}if(o=this.tokenizer.inlineText(p)){e=e.substring(o.raw.length),o.raw.slice(-1)!=="_"&&(r=o.raw.slice(-1)),s=!0;let a=t.at(-1);a?.type==="text"?(a.raw+=o.raw,a.text+=o.text):t.push(o);continue}if(e){this.infiniteLoopError(e.charCodeAt(0));break}}return t}infiniteLoopError(e){let t="Infinite loop on byte: "+e;if(this.options.silent)console.error(t);else throw new Error(t)}};var y=class{options;parser;constructor(e){this.options=e||R}space(e){return""}code({text:e,lang:t,escaped:n}){let s=(t||"").match(m.notSpaceStart)?.[0],r=e.replace(m.endingNewline,"")+`
`;return s?'<pre><code class="language-'+O(s)+'">'+(n?r:O(r,!0))+`</code></pre>
`:"<pre><code>"+(n?r:O(r,!0))+`</code></pre>
`}blockquote({tokens:e}){return`<blockquote>
${this.parser.parse(e)}</blockquote>
`}html({text:e}){return e}def(e){return""}heading({tokens:e,depth:t}){return`<h${t}>${this.parser.parseInline(e)}</h${t}>
`}hr(e){return`<hr>
`}list(e){let t=e.ordered,n=e.start,s="";for(let o=0;o<e.items.length;o++){let p=e.items[o];s+=this.listitem(p)}let r=t?"ol":"ul",i=t&&n!==1?' start="'+n+'"':"";return"<"+r+i+`>
`+s+"</"+r+`>
`}listitem(e){return`<li>${this.parser.parse(e.tokens)}</li>
`}checkbox({checked:e}){return"<input "+(e?'checked="" ':"")+'disabled="" type="checkbox"> '}paragraph({tokens:e}){return`<p>${this.parser.parseInline(e)}</p>
`}table(e){let t="",n="";for(let r=0;r<e.header.length;r++)n+=this.tablecell(e.header[r]);t+=this.tablerow({text:n});let s="";for(let r=0;r<e.rows.length;r++){let i=e.rows[r];n="";for(let o=0;o<i.length;o++)n+=this.tablecell(i[o]);s+=this.tablerow({text:n})}return s&&(s=`<tbody>${s}</tbody>`),`<table>
<thead>
`+t+`</thead>
`+s+`</table>
`}tablerow({text:e}){return`<tr>
${e}</tr>
`}tablecell(e){let t=this.parser.parseInline(e.tokens),n=e.header?"th":"td";return(e.align?`<${n} align="${e.align}">`:`<${n}>`)+t+`</${n}>
`}strong({tokens:e}){return`<strong>${this.parser.parseInline(e)}</strong>`}em({tokens:e}){return`<em>${this.parser.parseInline(e)}</em>`}codespan({text:e}){return`<code>${O(e,!0)}</code>`}br(e){return"<br>"}del({tokens:e}){return`<del>${this.parser.parseInline(e)}</del>`}link({href:e,title:t,tokens:n}){let s=this.parser.parseInline(n),r=ee(e);if(r===null)return s;e=r;let i='<a href="'+e+'"';return t&&(i+=' title="'+O(t)+'"'),i+=">"+s+"</a>",i}image({href:e,title:t,text:n,tokens:s}){s&&(n=this.parser.parseInline(s,this.parser.textRenderer));let r=ee(e);if(r===null)return O(n);e=r;let i=`<img src="${e}" alt="${O(n)}"`;return t&&(i+=` title="${O(t)}"`),i+=">",i}text(e){return"tokens"in e&&e.tokens?this.parser.parseInline(e.tokens):"escaped"in e&&e.escaped?e.text:O(e.text)}};var _=class{strong({text:e}){return e}em({text:e}){return e}codespan({text:e}){return e}del({text:e}){return e}html({text:e}){return e}text({text:e}){return e}link({text:e}){return""+e}image({text:e}){return""+e}br(){return""}checkbox({raw:e}){return e}};var b=class l{options;renderer;textRenderer;constructor(e){this.options=e||R,this.options.renderer=this.options.renderer||new y,this.renderer=this.options.renderer,this.renderer.options=this.options,this.renderer.parser=this,this.textRenderer=new _}static parse(e,t){return new l(t).parse(e)}static parseInline(e,t){return new l(t).parseInline(e)}parse(e){this.renderer.parser=this;let t="";for(let n=0;n<e.length;n++){let s=e[n];if(this.options.extensions?.renderers?.[s.type]){let i=s,o=this.options.extensions.renderers[i.type].call({parser:this},i);if(o!==!1||!["space","hr","heading","code","table","blockquote","list","checkbox","html","def","paragraph","text"].includes(i.type)){t+=o||"";continue}}let r=s;switch(r.type){case"space":{t+=this.renderer.space(r);break}case"hr":{t+=this.renderer.hr(r);break}case"heading":{t+=this.renderer.heading(r);break}case"code":{t+=this.renderer.code(r);break}case"table":{t+=this.renderer.table(r);break}case"blockquote":{t+=this.renderer.blockquote(r);break}case"list":{t+=this.renderer.list(r);break}case"checkbox":{t+=this.renderer.checkbox(r);break}case"html":{t+=this.renderer.html(r);break}case"def":{t+=this.renderer.def(r);break}case"paragraph":{t+=this.renderer.paragraph(r);break}case"text":{t+=this.renderer.text(r);break}default:{let i='Token with "'+r.type+'" type was not found.';if(this.options.silent)return console.error(i),"";throw new Error(i)}}}return t}parseInline(e,t=this.renderer){this.renderer.parser=this;let n="";for(let s=0;s<e.length;s++){let r=e[s];if(this.options.extensions?.renderers?.[r.type]){let o=this.options.extensions.renderers[r.type].call({parser:this},r);if(o!==!1||!["escape","html","link","image","checkbox","strong","em","codespan","br","del","text"].includes(r.type)){n+=o||"";continue}}let i=r;switch(i.type){case"escape":{n+=t.text(i);break}case"html":{n+=t.html(i);break}case"link":{n+=t.link(i);break}case"image":{n+=t.image(i);break}case"checkbox":{n+=t.checkbox(i);break}case"strong":{n+=t.strong(i);break}case"em":{n+=t.em(i);break}case"codespan":{n+=t.codespan(i);break}case"br":{n+=t.br(i);break}case"del":{n+=t.del(i);break}case"text":{n+=t.text(i);break}default:{let o='Token with "'+i.type+'" type was not found.';if(this.options.silent)return console.error(o),"";throw new Error(o)}}}return n}};var P=class{options;block;constructor(e){this.options=e||R}static passThroughHooks=new Set(["preprocess","postprocess","processAllTokens","emStrongMask"]);static passThroughHooksRespectAsync=new Set(["preprocess","postprocess","processAllTokens"]);preprocess(e){return e}postprocess(e){return e}processAllTokens(e){return e}emStrongMask(e){return e}provideLexer(e=this.block){return e?x.lex:x.lexInline}provideParser(e=this.block){return e?b.parse:b.parseInline}};var D=class{defaults=z();options=this.setOptions;parse=this.parseMarkdown(!0);parseInline=this.parseMarkdown(!1);Parser=b;Renderer=y;TextRenderer=_;Lexer=x;Tokenizer=w;Hooks=P;constructor(...e){this.use(...e)}walkTokens(e,t){let n=[];for(let s of e)switch(n=n.concat(t.call(this,s)),s.type){case"table":{let r=s;for(let i of r.header)n=n.concat(this.walkTokens(i.tokens,t));for(let i of r.rows)for(let o of i)n=n.concat(this.walkTokens(o.tokens,t));break}case"list":{let r=s;n=n.concat(this.walkTokens(r.items,t));break}default:{let r=s;this.defaults.extensions?.childTokens?.[r.type]?this.defaults.extensions.childTokens[r.type].forEach(i=>{let o=r[i].flat(1/0);n=n.concat(this.walkTokens(o,t))}):r.tokens&&(n=n.concat(this.walkTokens(r.tokens,t)))}}return n}use(...e){let t=this.defaults.extensions||{renderers:{},childTokens:{}};return e.forEach(n=>{let s={...n};if(s.async=this.defaults.async||s.async||!1,n.extensions&&(n.extensions.forEach(r=>{if(!r.name)throw new Error("extension name required");if("renderer"in r){let i=t.renderers[r.name];i?t.renderers[r.name]=function(...o){let p=r.renderer.apply(this,o);return p===!1&&(p=i.apply(this,o)),p}:t.renderers[r.name]=r.renderer}if("tokenizer"in r){if(!r.level||r.level!=="block"&&r.level!=="inline")throw new Error("extension level must be 'block' or 'inline'");let i=t[r.level];i?i.unshift(r.tokenizer):t[r.level]=[r.tokenizer],r.start&&(r.level==="block"?t.startBlock?t.startBlock.push(r.start):t.startBlock=[r.start]:r.level==="inline"&&(t.startInline?t.startInline.push(r.start):t.startInline=[r.start]))}"childTokens"in r&&r.childTokens&&(t.childTokens[r.name]=r.childTokens)}),s.extensions=t),n.renderer){let r=this.defaults.renderer||new y(this.defaults);for(let i in n.renderer){if(!(i in r))throw new Error(`renderer '${i}' does not exist`);if(["options","parser"].includes(i))continue;let o=i,p=n.renderer[o],a=r[o];r[o]=(...u)=>{let c=p.apply(r,u);return c===!1&&(c=a.apply(r,u)),c||""}}s.renderer=r}if(n.tokenizer){let r=this.defaults.tokenizer||new w(this.defaults);for(let i in n.tokenizer){if(!(i in r))throw new Error(`tokenizer '${i}' does not exist`);if(["options","rules","lexer"].includes(i))continue;let o=i,p=n.tokenizer[o],a=r[o];r[o]=(...u)=>{let c=p.apply(r,u);return c===!1&&(c=a.apply(r,u)),c}}s.tokenizer=r}if(n.hooks){let r=this.defaults.hooks||new P;for(let i in n.hooks){if(!(i in r))throw new Error(`hook '${i}' does not exist`);if(["options","block"].includes(i))continue;let o=i,p=n.hooks[o],a=r[o];P.passThroughHooks.has(i)?r[o]=u=>{if(this.defaults.async&&P.passThroughHooksRespectAsync.has(i))return(async()=>{let h=await p.call(r,u);return a.call(r,h)})();let c=p.call(r,u);return a.call(r,c)}:r[o]=(...u)=>{if(this.defaults.async)return(async()=>{let h=await p.apply(r,u);return h===!1&&(h=await a.apply(r,u)),h})();let c=p.apply(r,u);return c===!1&&(c=a.apply(r,u)),c}}s.hooks=r}if(n.walkTokens){let r=this.defaults.walkTokens,i=n.walkTokens;s.walkTokens=function(o){let p=[];return p.push(i.call(this,o)),r&&(p=p.concat(r.call(this,o))),p}}this.defaults={...this.defaults,...s}}),this}setOptions(e){return this.defaults={...this.defaults,...e},this}lexer(e,t){return x.lex(e,t??this.defaults)}parser(e,t){return b.parse(e,t??this.defaults)}parseMarkdown(e){return(n,s)=>{let r={...s},i={...this.defaults,...r},o=this.onError(!!i.silent,!!i.async);if(this.defaults.async===!0&&r.async===!1)return o(new Error("marked(): The async option was set to true by an extension. Remove async: false from the parse options object to return a Promise."));if(typeof n>"u"||n===null)return o(new Error("marked(): input parameter is undefined or null"));if(typeof n!="string")return o(new Error("marked(): input parameter is of type "+Object.prototype.toString.call(n)+", string expected"));if(i.hooks&&(i.hooks.options=i,i.hooks.block=e),i.async)return(async()=>{let p=i.hooks?await i.hooks.preprocess(n):n,u=await(i.hooks?await i.hooks.provideLexer(e):e?x.lex:x.lexInline)(p,i),c=i.hooks?await i.hooks.processAllTokens(u):u;i.walkTokens&&await Promise.all(this.walkTokens(c,i.walkTokens));let k=await(i.hooks?await i.hooks.provideParser(e):e?b.parse:b.parseInline)(c,i);return i.hooks?await i.hooks.postprocess(k):k})().catch(o);try{i.hooks&&(n=i.hooks.preprocess(n));let a=(i.hooks?i.hooks.provideLexer(e):e?x.lex:x.lexInline)(n,i);i.hooks&&(a=i.hooks.processAllTokens(a)),i.walkTokens&&this.walkTokens(a,i.walkTokens);let c=(i.hooks?i.hooks.provideParser(e):e?b.parse:b.parseInline)(a,i);return i.hooks&&(c=i.hooks.postprocess(c)),c}catch(p){return o(p)}}}onError(e,t){return n=>{if(n.message+=`
Please report this to https://github.com/markedjs/marked.`,e){let s="<p>An error occurred:</p><pre>"+O(n.message+"",!0)+"</pre>";return t?Promise.resolve(s):s}if(t)return Promise.reject(n);throw n}}};var C=new D;function g(l,e){return C.parse(l,e)}g.options=g.setOptions=function(l){return C.setOptions(l),g.defaults=C.defaults,F(g.defaults),g};g.getDefaults=z;g.defaults=R;function Re(...l){return C.use(...l),g.defaults=C.defaults,F(g.defaults),g}g.use=Re;g.walkTokens=function(l,e){return C.walkTokens(l,e)};g.parseInline=C.parseInline;g.Parser=b;g.parser=b.parse;g.Renderer=y;g.TextRenderer=_;g.Lexer=x;g.lexer=x.lex;g.Tokenizer=w;g.Hooks=P;g.parse=g;var Ot=g.options,wt=g.setOptions,yt=g.walkTokens,Pt=g.parseInline,St=g,_t=b.parse,$t=x.lex;

if(__exports != exports)module.exports = exports;return module.exports}));
//# sourceMappingURL=marked.umd.js.map
MARKEDEOF
printf '    %s\xe2\x9c\x93%s %sindex.html%s\n' "$GREEN" "$OFF" "$DIM" "$OFF"
prog 78 "the page furniture"

prog 90 "the commands"

# ------------------------------------------- replacing a running command ----
# maread-update is a shell script that runs THIS installer, so while this is
# writing, the old updater is still alive and bash is still reading it. A
# plain "cat >" truncates the file the running shell is reading from, and it
# then carries on at the old byte offset into whatever is there now, which is
# either nothing or the middle of a different line. Small files survive by
# luck, because bash had already buffered the whole thing. Luck is not a
# mechanism.
#
# So every command is written beside its own name and renamed over the top.
# A rename swaps the directory entry; the running shell keeps its open file
# and reads it to the end undisturbed. Nothing half written is ever reachable
# under the real name either, because the real name only appears when the file
# behind it is complete.
put_cmd() {   # $1 = final path
  chmod +x "$1.new" 2>/dev/null || true
  mv -f "$1.new" "$1"
}

cat > "$BIN/maread.new" << 'LAUNCHEOF'
#!/usr/bin/env bash
# MA Reader Web (Fire | the Word). Serves on 0.0.0.0 so any device on your
# Wi-Fi can open it. Ctrl-C stops it.
APPDIR="$HOME/.maread-web"
PORT="${MAREAD_WEB_PORT:-8081}"
HOST="${MAREAD_WEB_HOST:-0.0.0.0}"
PORTFILE="$APPDIR/port.txt"
caffeinate -dimsu -w $$ >/dev/null 2>&1 &
CAFF=$!

# ---------------------------------------------------------- which browser --
# Android's default browser is whatever the phone decided, and this app is
# built and tested against Chrome. So Chrome is asked for by name, and the
# phone's own default is the fallback rather than the rule. One line in
# browser.txt overrides it, and Settings writes that line, so the choice can
# be made from inside the app without touching the terminal.
# $'...' so the escapes become real bytes; a plain single quoted string
# would print the characters \033[38;5;245m at you instead of colouring.
# The same palette maread-update wears, because this is one app and it
# should look like one. Gold for a key, dim for a label, white for a value.
# No red anywhere: red means something is wrong, and nothing here is wrong.
DIMC=$'\033[38;5;245m'; KEYC=$'\033[1;38;5;222m'; OFFC=$'\033[0m'
WHTC=$'\033[38;5;252m'; GRNC=$'\033[38;5;114m'
ruleC(){ printf '   %s%s%s\n' "$DIMC" "------------------------------------------" "$OFFC"; }
BROWSERFILE="$APPDIR/browser.txt"
read_pref(){
  [ -f "$BROWSERFILE" ] || { echo chrome; return; }
  case "$(tr -d ' \r\n' < "$BROWSERFILE" | tr A-Z a-z)" in
    auto) echo auto ;;
    *)    echo chrome ;;
  esac
}

# On a Mac the browser is opened by NAME, and `open` reports a missing
# application with a non-zero exit, so its result can simply be believed.
# No package list, no reading the output for the word Error.
open_chrome(){ open -a "Google Chrome" "$1" >/dev/null 2>&1; }
open_default(){ open "$1" >/dev/null 2>&1; }

open_url(){   # $1 url, $2 chrome|auto
  if [ "$2" = "chrome" ]; then
    open_chrome "$1" && return 0
    printf '   %sChrome not found, using the phone default%s\n' "$DIMC" "$OFFC"
  fi
  open_default "$1"
}


lan_ip(){
  # ipconfig is the macOS way; ip route is Linux only. en0 is Wi-Fi on every
  # Mac made this decade.
  for i in en0 en1 en2; do
    a="$(ipconfig getifaddr "$i" 2>/dev/null)"
    [ -n "$a" ] && { echo "$a"; return 0; }
  done
  return 0
}

# ------------------------------------------------------------ [U] update ----
# The updater REPLACES the running server, so the server has to go first. It
# is stopped here, on purpose and in view, rather than being found and killed
# by the installer while this loop still waits on a pid that has gone.
#
# exec hands the terminal over: the updater then owns the screen, asks its own
# questions and keeps its own exit code, and this launcher does not linger
# behind it holding a wake lock or a stale menu.
do_update(){
  if ! command -v maread-update >/dev/null 2>&1; then
    printf '   %smaread-update is not installed%s\n' "$DIMC" "$OFFC"
    return 0
  fi
  printf '   %sstopping the server first%s\n' "$DIMC" "$OFFC"
  cleanup
  echo ""
  exec maread-update
}

show_head(){   # $1 = the port actually in use
  IP="$(lan_ip)"
  echo ""
  printf '   %sMA READER%s  %sserver%s\n' "$KEYC" "$OFFC" "$DIMC" "$OFFC"
  ruleC
  printf '    %s%-14s%s %s%s%s\n' "$DIMC" "on this phone" "$OFFC" \
    "$WHTC" "http://127.0.0.1:$1" "$OFFC"
  if [ -n "$IP" ]; then
    printf '    %s%-14s%s %s%s%s\n' "$DIMC" "on Wi-Fi" "$OFFC" \
      "$WHTC" "http://$IP:$1" "$OFFC"
  fi
  printf '    %s%-14s%s %s%s%s\n' "$DIMC" "library" "$OFFC" \
    "$WHTC" "~/.maread" "$OFFC"
  ruleC
  printf '    %s[O]%s %sopen in Chrome%s\n' "$KEYC" "$OFFC" "$DIMC" "$OFFC"
  printf '    %s[A]%s %sopen in the default browser%s\n' "$KEYC" "$OFFC" "$DIMC" "$OFFC"
  printf '    %s[U]%s %supdate the app%s\n' "$KEYC" "$OFFC" "$DIMC" "$OFFC"
  printf '    %s[Q]%s %sstop%s\n' "$KEYC" "$OFFC" "$DIMC" "$OFFC"
  ruleC
  echo ""
}

# The server takes the first free port at or above the base one and writes the
# winner to a portfile, so wait for that rather than guessing; otherwise a
# second copy of the app would open the browser on the first copy's page.
# ---------------------------------------------------- the shell, if wanted --
# One command. maread brings the privileged shell up by itself, so there is
# nothing else to remember and nothing else to type.
#
# It is read from the SETTINGS FILE, which is the same file the sheet writes,
# so the switch in Settings decides what the NEXT run does. A launcher cannot
# ask the running app, and should not: the app may not be running yet.
#
# Nothing here ever blocks or prompts. If Shizuku is there it already works
# and there is nothing to do. If adb is there it is nudged into connecting,
# quietly, with one line of report either way. Any failure is reported and
# the app starts anyway, because reading is the point and switching apps is a
# convenience on top of it.
adb_wanted() {
  python - "$APPDIR/web_state.json" <<'PYADB' 2>/dev/null || echo 1
import json, sys
try:
    with open(sys.argv[1], encoding="utf-8") as f:
        print(0 if json.load(f).get("adbMode", True) else 1)
except Exception:
    print(0)          # no settings yet: on, which is the shipped default
PYADB
}

adb_bring_up() {
  # Nothing to bring up on a Mac. Cmd+Tab is already there; it only needs
  # Accessibility permission, which is asked for once and then remembered,
  # and which no script may grant itself.
  [ "$(adb_wanted)" = "0" ] || return 0
  if osascript -e 'tell application "System Events" to get name' >/dev/null 2>&1; then
    printf '   %sapp switching is ready%s\n' "$DIMC" "$OFFC"
  else
    printf '   %sapp switching needs Accessibility for this terminal%s\n' "$DIMC" "$OFFC"
    printf '   %srun maread-adb to open the right pane%s\n' "$DIMC" "$OFFC"
  fi
}

adb_bring_up

rm -f "$PORTFILE"
(
  n=0
  while [ "$n" -lt 40 ]; do
    if [ -s "$PORTFILE" ]; then
      open_url "http://localhost:$(cat "$PORTFILE")" "$(read_pref)"
      exit 0
    fi
    sleep 0.25; n=$((n+1))
  done
  open_url "http://localhost:$PORT" "$(read_pref)"
) &

# The VENV python, never the system one: the system Python has no Flask and
# on recent macOS may not be allowed to get it.
PYRUN="$APPDIR/venv/bin/python"
[ -x "$PYRUN" ] || PYRUN="$(command -v python3 2>/dev/null || command -v python 2>/dev/null || echo python3)"
MAREAD_WEB_HOST="$HOST" MAREAD_WEB_PORT="$PORT" "$PYRUN" "$APPDIR/server.py" &
SRV=$!
# The launcher reads single keys too, so it carries the same guarantee. Its
# cleanup now puts the terminal back before anything else, because a person
# whose terminal has gone deaf cannot even see whether the server stopped.
TTY_SAVED=""
[ -t 0 ] && TTY_SAVED="$(stty -g 2>/dev/null || true)"
tty_restore() {
  [ -n "$TTY_SAVED" ] && stty "$TTY_SAVED" 2>/dev/null || true
  [ -t 0 ] && stty echo 2>/dev/null || true
}
cleanup(){ tty_restore; kill "$SRV" 2>/dev/null; kill "$CAFF" 2>/dev/null; }
trap 'cleanup' EXIT
trap 'cleanup; exit 130' INT
trap 'cleanup; exit 143' TERM
trap 'cleanup; exit 129' HUP

# ------------------------------------------------------------- hotkeys -----
# While it runs, one key reopens the page. Useful when the browser was closed,
# or when a page has gone stale and you want a second opinion from the other
# browser without stopping the server.
url_port(){
  if [ -s "$PORTFILE" ]; then cat "$PORTFILE"; else echo "$PORT"; fi
}
url_now(){ echo "http://localhost:$(url_port)"; }
if [ -t 0 ]; then
  # wait for the real port before drawing, so the address shown is the one
  # that is actually being served
  n=0
  while [ "$n" -lt 40 ] && [ ! -s "$PORTFILE" ]; do sleep 0.1; n=$((n+1)); done
  show_head "$(url_port)"
  while kill -0 "$SRV" 2>/dev/null; do
    if IFS= read -rsn1 -t 1 K 2>/dev/null; then
      case "$K" in
        o|O) printf '   %sopening in Chrome%s\n' "$DIMC" "$OFFC"
             open_url "$(url_now)" chrome ;;
        a|A) printf '   %sopening in the default browser%s\n' "$DIMC" "$OFFC"
             open_default "$(url_now)" ;;
        u|U) do_update ;;
        q|Q) break ;;
      esac
    fi
  done
  cleanup
  ST=0
else
  wait "$SRV"; ST=$?
  kill "$CAFF" 2>/dev/null || true
fi
exit $ST
LAUNCHEOF
put_cmd "$BIN/maread"

# ------------------------------------------------------------ put keys back --
if [ -n "$STASH" ] && [ -d "$STASH" ]; then
  BACK=0
  for f in $KEEP; do
    if [ -f "$STASH/$f" ]; then
      cp -p "$STASH/$f" "$APPDIR/$f" 2>/dev/null && BACK=$((BACK+1))
    fi
  done
  chmod 600 "$APPDIR/speechify_api.txt" 2>/dev/null || true
  rm -rf "$STASH"
  [ "$BACK" -gt 0 ] && printf '   %s%s file(s) put back: you do not have to enter a key again%s\n' \
    "$GREEN" "$BACK" "$OFF"
fi

# leave behind the one word update command, so this is the last time anyone
# has to remember a URL
cat > "$BIN/maread-update.new" << 'UPDEOF'
#!/usr/bin/env bash
# Update MA Reader. Nothing is installed until it is asked for.
A=$'\033[38;5;214m'; G=$'\033[38;5;114m'; R=$'\033[38;5;203m'
D=$'\033[38;5;245m'; K=$'\033[1;38;5;222m'; W=$'\033[38;5;252m'; O=$'\033[0m'
RAW="https://raw.githubusercontent.com/markoboskoauroville/MA_READER_TERMUX_MACOS/main"
FILE="3sh_i_ma_reader_v3_macos.sh"
APPDIR="$HOME/.maread-web"

rule(){ printf '   %s%s%s\n' "$D" "------------------------------------------" "$O"; }

# ---------------------------------------------------- the echo guarantee ----
# READING ONE KEY MEANS TURNING ECHO OFF. If the script then dies between
# turning it off and turning it back on, the terminal is left deaf: the person
# types and nothing appears. Ctrl+C during a menu does exactly that, and so
# does closing the app, and the damage outlives the script.
#
# So the terminal's state is saved ONCE, before anything touches it, and a
# trap puts it back on EVERY way out: normal exit, Ctrl+C, TERM, HUP. The trap
# is armed BEFORE the first stty, because a trap armed afterwards is a trap
# with a hole in it exactly where the bug lives.
TTY_SAVED=""
[ -t 0 ] && TTY_SAVED="$(stty -g 2>/dev/null || true)"
tty_restore() {
  [ -n "$TTY_SAVED" ] && stty "$TTY_SAVED" 2>/dev/null || true
  # a second belt: sane puts echo back even if the saved string is unusable
  [ -t 0 ] && stty echo 2>/dev/null || true
}
trap 'tty_restore' EXIT
trap 'tty_restore; exit 130' INT
trap 'tty_restore; exit 143' TERM
trap 'tty_restore; exit 129' HUP

getkey() {
  if [ -t 0 ]; then
    old="$(stty -g 2>/dev/null)"
    # see the note in the installer: -icanon -echo, never full raw, so that
    # Ctrl+C remains a signal and the trap can put the terminal back
    stty -icanon -echo min 1 time 0 2>/dev/null
    k="$(dd bs=1 count=1 2>/dev/null)"; stty "$old" 2>/dev/null
    printf '%s' "$k"
  else
    IFS= read -r k || k=""; printf '%s' "$k"
  fi
}

bar(){   # $1 percent, $2 label
  [ -t 1 ] || return 0
  w=22; f=$(( $1 * w / 100 )); b=""; i=0
  while [ "$i" -lt "$w" ]; do
    if [ "$i" -lt "$f" ]; then b="$b#"; else b="$b."; fi; i=$((i+1))
  done
  printf '\r   %s[%s]%s %3d%%  %s%-22s%s' "$A" "$b" "$O" "$1" "$D" "$2" "$O"
  [ "$1" -ge 100 ] && printf '\n'
  return 0
}

have_ver(){
  [ -f "$APPDIR/static/index.html" ] || { echo "none"; return; }
  v="$(grep -o 'appVer">v[0-9.]*' "$APPDIR/static/index.html" 2>/dev/null | head -1 | sed 's/.*>v//')"
  [ -n "$v" ] && echo "v$v" || echo "unknown"
}

TMP="$(mktemp -d)"; trap 'rm -rf "$TMP"' EXIT

# ---------------------------------------------------------------- fetch ----
# Downloaded first so the version can be named before anything is asked. The
# file lands in a temporary folder and touches nothing until you say so.
printf '\n   %sMA READER%s  %supdate%s\n' "$K" "$O" "$D" "$O"
rule
TOTAL="$(curl -sIL --connect-timeout 20 "$RAW/$FILE" 2>/dev/null \
         | tr -d '\r' | awk 'tolower($1)=="content-length:"{n=$2} END{print n}')"
case "$TOTAL" in ''|*[!0-9]*) TOTAL=0 ;; esac

curl -fsSL --retry 3 --connect-timeout 20 -o "$TMP/$FILE" "$RAW/$FILE" &
CURL=$!
while kill -0 "$CURL" 2>/dev/null; do
  if [ "$TOTAL" -gt 0 ] && [ -f "$TMP/$FILE" ]; then
    NOW="$(wc -c < "$TMP/$FILE" 2>/dev/null || echo 0)"
    P=$(( NOW * 100 / TOTAL )); [ "$P" -gt 99 ] && P=99
    bar "$P" "downloading"
  else
    bar 0 "downloading"
  fi
  sleep 0.2
done
wait "$CURL"; RC=$?
if [ "$RC" != "0" ] || [ ! -s "$TMP/$FILE" ]; then
  printf '\r   %scould not reach GitHub. Nothing was changed.%s\n\n' "$R" "$O"; exit 1
fi
bar 100 "downloaded"

SIZE="$(wc -c < "$TMP/$FILE")"
if [ "$SIZE" -lt 100000 ] || ! head -1 "$TMP/$FILE" | grep -q '^#!' \
   || ! bash -n "$TMP/$FILE" 2>/dev/null; then
  printf '   %sthat download looks wrong (%s bytes). Nothing was changed.%s\n\n' "$R" "$SIZE" "$O"
  exit 1
fi

NEW="v$(grep -m1 'edition: v' "$TMP/$FILE" | sed 's/.*edition: v//')"
OLD="$(have_ver)"

echo ""
printf '    %sinstalled%s   %s%s%s\n' "$D" "$O" "$W" "$OLD" "$O"
printf '    %savailable%s   %s%s%s   %s(%s bytes)%s\n' "$D" "$O" "$K" "$NEW" "$O" "$D" "$SIZE" "$O"
if [ "$OLD" = "$NEW" ]; then
  printf '    %syou already have this one%s\n' "$D" "$O"
fi
rule
printf '    %s[U]%s %supdate, keep my settings%s\n' "$K" "$O" "$D" "$O"
printf '    %s[W]%s %supdate, wipe my settings%s   %s(keys are kept)%s\n' "$K" "$O" "$D" "$O" "$D" "$O"
printf '    %s[D]%s %supdate and fetch dependencies too%s\n' "$K" "$O" "$D" "$O"
printf '    %s[Q]%s %squit, change nothing%s\n' "$K" "$O" "$D" "$O"
rule
printf '\n   %s>%s ' "$A" "$O"
KEYP="$(getkey)"; echo ""

case "$KEYP" in
  u|U) ARGS="--offline" ;;
  w|W) ARGS="--offline --wipe" ;;
  d|D) ARGS="--online" ;;
  *)   printf '\n   %snothing was changed.%s\n\n' "$D" "$O"; exit 0 ;;
esac

echo ""
bash "$TMP/$FILE" $ARGS
UPDEOF
put_cmd "$BIN/maread-update"

# ---------------------------------------------------------- maread-adb -----
# Opens a privileged shell for the media commands. Menu driven, one keypress,
# no switches to remember.
cat > "$BIN/maread-adb.new" << 'ADBEOF'
#!/usr/bin/env bash
# MA READER, macOS: app switching.
# Nothing to pair and nothing to install. macOS already has Cmd+Tab; it only
# needs permission to press it for you.
A=$'\033[38;5;214m'; G=$'\033[38;5;114m'; R=$'\033[38;5;203m'
D=$'\033[38;5;245m'; K=$'\033[1;38;5;222m'; O=$'\033[0m'
say(){ printf '%s%s%s\n' "$1" "$2" "$O"; }
echo ""
say "$K" "  MA READER, app switching on macOS"
printf '   %s%s%s\n' "$D" "----------------------------------------" "$O"
if osascript -e 'tell application "System Events" to get name' >/dev/null 2>&1; then
  say "$G" "  Ready. The arrows button in the reader presses Cmd+Tab."
else
  say "$A" "  Your terminal needs Accessibility permission."
  say "$D" "  System Settings, Privacy and Security, Accessibility,"
  say "$D" "  then switch on the terminal you run maread from."
  say "$D" "  Opening that pane now."
  open "x-apple.systempreferences:com.apple.preference.security?Privacy_Accessibility" \
    >/dev/null 2>&1 || true
fi
echo ""
ADBEOF
put_cmd "$BIN/maread-adb"

prog 100 "done"
echo ""
case ":$PATH:" in
  *":$BIN:"*) ;;
  *) printf '\n   %s~/.local/bin is not on your PATH. Add this line to ~/.zshrc:%s\n' "$AMBER" "$OFF"
     printf '   %sexport PATH="$HOME/.local/bin:$PATH"%s\n' "$KEY" "$OFF" ;;
esac
printf '\n   %sinstalled%s   type %smaread%s to run it\n' "$B$GREEN" "$OFF" "$KEY" "$OFF"
printf '   %snext time, one word updates everything:%s %smaread-update%s\n' \
  "$DIM" "$OFF" "$KEY" "$OFF"
printf '   %sto let it start your music again:%s %smaread-adb%s\n' \
  "$DIM" "$OFF" "$KEY" "$OFF"
printf '   %sif the page still looks old, pull down to reload the browser tab%s\n' "$DIM" "$OFF"
echo "  serves on port 8081 upward, the first free one, across your Wi-Fi"
echo ""
echo " Read tab:    paste text, pick a voice, it speaks and highlights each word."
echo " Engines:     Settings opens on two buttons, Edge and Speechify, and the"
echo "              cards below follow whichever you pick."
echo "              Edge      free, no key, English and Croatian."
echo "              Speechify keyed, English only, UK or US, four voices."
echo " Languages:   Edge has a checkbox list of its 13 language groups. Tick the"
echo "              ones you want and they appear at the top of the reader."
echo " Speechify:   load a key file in Settings, one key per line with a name"
echo "              above each. Keys are tried only by being used; a rejected"
echo "              one is marked dead there and never tried again."
echo " Timing:      Edge is measured off the real audio waveform, DaVinci style."
echo "              Speechify brings its own word times and needs no measuring."
echo " Export:      writes one mp3 per sentence + txt + json into MA Reader Audio."
echo " Offline tab: reads one sentence at a time, highlights it, then plays it."
echo " Quick read:  copy text, tap Paste; it replaces the box and starts"
echo "              reading. Tap a sentence to read from it, swipe to step."
echo " Player:      three controls. The two pauses sit together on the LEFT,"
echo "              words then sentences; play is in the middle; speed is on"
echo "              the RIGHT. Tap any number to send it back to rest."
echo " Word pause:  a real pause. The clip stops inside the quiet the voice"
echo "              already leaves between two words, waits, and starts again."
echo "              Nothing is re-recorded, resampled or sped up. 0 to 2 s."
echo " Sentences:   the pause between sentences goes down to minus one second,"
echo "              where the next sentence overlaps the one still finishing."
echo " Swipe:       drag right for the next sentence, left to go back."
echo "              Settings has Reverse swipe if you want it the other way."
echo " Immersive:   double tap the middle of the page to strip the controls"
echo "              away and start reading; double tap again to stop."
echo " Terminal:    q quits, o opens the page again, b goes to background."
echo " Help tab:    explains the folders, created automatically."
echo ""
echo " Exports land in ~/Downloads."
echo " Optional: 'brew install ffmpeg' gives exact clip lengths (a frame parser"
echo " is used otherwise)."
printf '\n   %sTo remove it later, run this same file and press %su%s%s, or %sU%s %sto take\n' \
  "$DIM" "$B$GLOW" "$OFF" "$DIM" "$B$RED" "$OFF" "$DIM"
printf '   the library with it. There is no second script to lose.%s\n\n' "$OFF"
