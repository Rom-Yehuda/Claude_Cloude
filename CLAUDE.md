# Tutorial video toolkit

Hebrew tutorial (screen-recording) videos: trim, transcribe in Hebrew, subtitle, add intros/titles, compress.

## Talking to the user
- Answer in Hebrew, simple language, right-to-left friendly. Explain what you are doing in plain words.
- Ask before installing anything new.

## Where things run
- Cloud sessions (Linux): use the `.sh` scripts in `tools/`. `CLAUDE_CODE_REMOTE=true` there.
- The user's Windows laptop: the `.ps1` scripts in `tools/windows/` (see `tools/windows/README-laptop.md`).

## Getting videos in and out (cloud)
The cloud machine cannot see the laptop. Video files move through OneDrive, folder `Tutorial videos`
(override with `ONEDRIVE_FOLDER`), with the same subfolders as here:
- `tools/onedrive.sh ls` / `pull "<file>"` / `pull-all` brings recordings into `01_raw/`.
- `tools/onedrive.sh push` sends `08_exports/` and `03_subtitles/` back.
If OneDrive is not configured (no `RCLONE_ONEDRIVE_TOKEN`), say so and fall back to a URL + `yt-dlp`/`curl`.
Never commit media files; `.gitignore` blocks them. Commit only scripts, templates, scripts in `04_scripts/`, and subtitles if asked.

## Folders
```
01_raw        original recordings (never modify)
02_audio      extracted wav for transcription
03_subtitles  srt / vtt / json (word timestamps)
04_scripts    scripts and narration text
05_assets     music, logos, images, fonts
projects/     remotion-template, hyperframes-template
07_edited     edited versions
08_exports    final files to share
```
File names: `YYYY-MM-DD_topic_v1.mp4`.

## Tools
- ffmpeg/ffprobe: trim (`-ss .. -to .. -c copy`), concat, `-af loudnorm`, info.
- `tools/transcribe.sh <video>`: Hebrew transcription with the ivrit.ai model in `~/models/ivrit-whisper-large-v3-turbo-ct2` (CPU, int8). Review the srt for English product names.
- `tools/burn-subs.sh <video> <srt>`: burned-in Hebrew subtitles (font `Noto Sans Hebrew`).
- `tools/compress.sh <video> [crf]`: CRF 28 for sharing, 23 for quality.
- yt-dlp: only content the user has the right to use.
- HyperFrames (`projects/hyperframes-template`): `npm run check`, `npm run render`; use the /hyperframes skill.
- Remotion (`projects/remotion-template`): `npx remotion render`; recordings go in `public/`, captions with `@remotion/captions`. Free for teams up to 3 people.
- Previews (`npm run dev`) don't open a browser in the cloud: render to MP4 and push to OneDrive instead.

## Second-hand selling skills (`.claude/skills/negotiator`, `.claude/skills/mp-*`)
Copied from https://github.com/amichaiai/marketplace-skill (MIT, license in `negotiator/LICENSE`). They help sell used items on Facebook Marketplace and Yad2, in Hebrew.
- If these skills are not in the skill list, read `.claude/skills/<name>/SKILL.md` and follow it, with `${CLAUDE_SKILL_DIR}` replaced by that skill's absolute folder.
- In cloud threads the tool keeps its data (products, buyers, private minimum prices) in `/mnt/project-files/marketplace-he`, not on the user's computer: say so when a skill text says "on your computer". Never commit that data: this repository is public.
- Without Claude in Chrome, ask the user to paste buyer messages and asking prices, or to send screenshots. The user sends and publishes by himself.
- Attach ad files, calendar files and comparison pages to the reply, since the user can't open paths from a phone.
