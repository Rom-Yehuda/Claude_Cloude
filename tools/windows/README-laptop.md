# ערכת עריכה לסרטוני הדרכה

כל הכלים הותקנו ברמת משתמש (בלי הרשאות מנהל). פותחים חלון PowerShell חדש (כדי שה-PATH יתעדכן) ועובדים מתוך התיקייה הזו.

## מה מותקן

| כלי | למה | איך מריצים |
|---|---|---|
| **ffmpeg / ffprobe 9.0** | חיתוך, המרה, דחיסה, צריבת כתוביות | `ffmpeg`, `ffprobe` |
| **yt-dlp** | הורדת סרטונים ואודיו מיוטיוב ואתרים אחרים | `yt-dlp` |
| **Whisper** (whisper-ctranslate2, מנוע faster-whisper) | תמלול וכתוביות | `whisper-ctranslate2` |
| **ivrit.ai** (`whisper-large-v3-turbo-ct2`) | מודל Whisper מאומן לעברית | `_tools\models\...` |
| **Remotion** | וידאו בקוד React: אינטרו, כותרות, כתוביות מעוצבות | `06_projects\remotion-template` |
| **HyperFrames** (HeyGen) | וידאו מ-HTML, בנוי לעבודה עם Claude | `06_projects\hyperframes-template` |

המחשב בלי כרטיס NVIDIA, לכן התמלול רץ על המעבד (int8). זה עובד: סרטון של 2.5 דקות תומלל בכדקה וחצי (ההרצה הראשונה איטית יותר בגלל טעינת המודל). אם יוצא רק "תודה רבה" חוזר, זה סימן שאין דיבור באודיו.

## מבנה התיקיות

```
01_raw          הקלטות מסך מקוריות (לא נוגעים בהן)
02_audio        אודיו שחולץ לתמלול (wav)
03_subtitles    כתוביות srt / vtt / json
04_scripts      תסריטים, נקודות לסרטון, טקסטים לקריינות
05_assets       music, logos, images, fonts
06_projects     פרויקטי Remotion / HyperFrames
07_edited       גרסאות ערוכות (אחרי חיתוך ותיקונים)
08_exports      קבצים סופיים לשיתוף (דחוסים / עם כתוביות)
_tools          סקריפטים, מודלים, ffmpeg המקורי
```

שם קובץ מומלץ: `YYYY-MM-DD_נושא_v1.mp4`.

## זרימת העבודה

### 1. הקלטה
מקליטים מסך (OBS / Snagit / Xbox Game Bar) ושומרים ל-`01_raw`. מומלץ 1080p, ‏30fps, ומיקרופון קרוב: באחד הסרטונים הקיימים האודיו כמעט שקט, ובשני אין קול בכלל.

### 2. ניקוי וחיתוך מהיר (ffmpeg)
```powershell
# חיתוך בלי קידוד מחדש (מהיר, לפי keyframes)
ffmpeg -ss 00:00:05 -to 00:02:10 -i "01_raw\video.mp4" -c copy "07_edited\video_cut.mp4"

# הסרת קטע שקט/מיותר: חותכים שני חלקים ומחברים
"file 'a.mp4'`nfile 'b.mp4'" | Out-File -Encoding ascii list.txt
ffmpeg -f concat -safe 0 -i list.txt -c copy "07_edited\video_joined.mp4"

# הגברת אודיו שקט
ffmpeg -i in.mp4 -c:v copy -af loudnorm out.mp4

# בלי סאונד בכלל
ffmpeg -i in.mp4 -c:v copy -an out.mp4

# מידע על קובץ
ffprobe -hide_banner "01_raw\video.mp4"
```

### 3. תמלול לעברית (Whisper + ivrit.ai)
```powershell
.\_tools\transcribe.ps1 "07_edited\video.mp4"
```
יוצר `03_subtitles\video.srt` (וגם vtt, ו-json עם זמנים לכל מילה, שמשמש לכתוביות מונפשות ב-Remotion). כדאי לעבור על ה-srt ולתקן שמות מוצרים ומונחים באנגלית.

### 4. כתוביות
- **צרובות בתוך הסרטון:** `.\_tools\burn-subs.ps1 "07_edited\video.mp4" "03_subtitles\video.srt"` (עברית מוצגת נכון מימין לשמאל).
- **רכות (ניתן לכבות):** מעלים את ה-srt ליוטיוב/Vimeo/LMS לצד הסרטון.

### 5. גרפיקה, אינטרו ואאוטרו
**HyperFrames** (הכי נוח עם Claude):
```powershell
cd 06_projects\hyperframes-template
npm run dev      # תצוגה מקדימה בדפדפן
npm run render   # רינדור ל-MP4
```
פותחים Claude Code בתיקייה ומבקשים למשל: "Using /hyperframes, create a 5-second Hebrew intro titled 'יצירת מארז ודשבורד' with our logo". ליצירת פרויקט חדש: `npx hyperframes init שם-פרויקט`.

**Remotion** (שליטה מלאה ב-React):
```powershell
cd 06_projects\remotion-template
npm run dev              # Remotion Studio
npx remotion render      # רינדור
```
מכניסים את ההקלטה ל-`public\`, ומשתמשים ב-`<OffthreadVideo>` + `@remotion/captions` כדי לטעון את ה-srt/json ולהציג כתוביות מעוצבות, זום על אזורים במסך וכותרות. פרויקט חדש: `npx create-video@latest`.
Remotion חינמי לצוותים עד 3 אנשים; מעבר לזה צריך רישיון חברה.

### 6. ייצוא ודחיסה
```powershell
.\_tools\compress.ps1 "07_edited\video.mp4"     # CRF 28, עד 1080p, נשמר ב-08_exports
```
CRF נמוך יותר = איכות גבוהה וקובץ גדול (‏23 לאיכות טובה, ‏28 לשיתוף).

### 7. הורדת חומרים (yt-dlp)
```powershell
yt-dlp -o "05_assets\%(title)s.%(ext)s" "URL"          # וידאו
yt-dlp -x --audio-format mp3 -o "05_assets\music\%(title)s.%(ext)s" "URL"   # אודיו בלבד
```
מורידים רק תוכן שיש לך זכות להשתמש בו.

## עדכון הכלים
```powershell
uv tool upgrade yt-dlp
uv tool upgrade whisper-ctranslate2
winget upgrade Gyan.FFmpeg.Essentials
```
Remotion ו-HyperFrames מתעדכנים לפי פרויקט: `npx remotion upgrade` / `npm i hyperframes@latest`.

## מודלים נוספים של ivrit.ai
המודל המותקן: `ivrit-ai/whisper-large-v3-turbo-ct2` (מהיר, טוב לעברית). מודל מדויק יותר ואיטי יותר:
```powershell
uvx --from huggingface_hub hf download ivrit-ai/whisper-large-v3-ct2 --local-dir "_tools\models\ivrit-whisper-large-v3-ct2"
```
