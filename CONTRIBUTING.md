# Contributing

## Add your reminder file

The useful part of this repo is `reminders/`. Real rules that real people use
are worth more than any example I could invent.

1. Add one markdown file to `reminders/`. Name it for what it does, not for
   yourself: `rust-strict.md`, `no-marketing-copy.md`, `security-review.md`.
2. Start it with two lines: what it is for, and who it suits.
3. Open a pull request.

Keep it to rules you have actually used for a while. A rule you wrote today and
have not tested is a guess.

## Change the script

`reminder-injector.sh` is 30 lines and should stay small. Before you send a
change, run the test in `INSTALL.md` and paste the three results in the pull
request: it fires, it stays silent, it fires again.

The script runs on Linux and macOS. `stat -c` is GNU and fails on macOS, so the
size line tries GNU first and BSD second. Keep both.

## Report a problem

Open an issue with:

- your operating system
- the output of `bash ~/.claude/hooks/reminder-injector.sh < /dev/null; echo $?`
- whether `~/.claude/reminder.md` exists

The most common cause is a silent failure in the size check. If the hook fires
once and never again, that is the one to look at first.
