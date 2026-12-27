# Digital Photo Frame Converter

A double-click Windows script that converts a folder of `.jpg` photos, including all its subfolders, into files that budget digital photo frames can display reliably.

## Why it exists

Many digital photo frames claim to support JPEG but show a "broken image" icon for some `.jpg` files. Common reasons are:

- The photo is saved as a **progressive** JPEG, which simple frames often can't decode.
- The photo has **too many megapixels** for the frame's memory.
- The file **isn't really a JPEG**, for example a PNG that was renamed to `.jpg`.

This script was written to fix that problem on a [MiVision DP-1050WD 10" frame (1024 x 600)](https://kloppers.co.za/product/mi-vision-dp1050wd-1050-digital-photo-frame-wood/). After conversion, all the photos display correctly. It should help with other frames that have the same limitations.

## Compatibility

| System | Works? |
| --- | --- |
| Windows 10 and 11 | Yes, with nothing extra to install |
| macOS | No |
| Linux | No |

The script is Windows-only because it is a batch file that uses Windows PowerShell and the .NET `System.Drawing` image library, both of which are included with Windows.

## How to use it

1. Download `convert_photos.bat`.
2. Move it into the top folder of the photos you want to convert. **Don't run it from Downloads**, because it converts every `.jpg` in and below the folder it is saved in.
3. Double-click it. If Windows shows a SmartScreen warning, choose **More info > Run anyway**.
4. Wait for the summary showing how many photos were converted, skipped or failed.
5. Copy the contents of the new `frame_photos` folder to an empty USB stick or SD card, and plug it into the frame.

Make sure the drive has enough free space for the converted copies.

## What it does

For each `.jpg` file it finds, the script:

1. Opens the photo and rotates it upright, using the orientation stored by the camera.
2. Shrinks it so the longest side is at most 1920 pixels, keeping the proportions. Smaller photos are not enlarged.
3. Saves it as a standard, non-progressive RGB JPEG in `frame_photos`, using the same subfolder layout.

**Your original photos are never changed.** The script only writes copies.

You can run it again after adding more photos. Photos that are already converted are skipped, unless the original has changed since.

## Settings

Open `convert_photos.bat` in Notepad and look for this block near the top:

```powershell
$MaxSide = 1920            # longest side in pixels (never enlarges)
$Quality = 90              # JPEG quality, 1-100
$OutName = 'frame_photos'  # output folder, created next to this script
```

| Setting | Default | What it changes |
| --- | --- | --- |
| `$MaxSide` | `1920` | Maximum length of the longest side, in pixels. Lower it if the frame still struggles, for example to `1024` for a 1024 x 600 screen. |
| `$Quality` | `90` | JPEG quality from 1 to 100. Lower values give smaller files with less detail. |
| `$OutName` | `frame_photos` | Name of the output folder. |

After changing `$MaxSide` or `$Quality`, delete the output folder before running the script again. Otherwise, photos that are already converted are skipped and keep the old settings.

## Troubleshooting

- **Some photos failed:** they are listed in `frame_photos_failed.txt`, next to the script. They are usually corrupt, or are HEIC or WebP images renamed to `.jpg`, which the script can't read.
- **Some photos were not picked up:** only files ending in `.jpg` are converted. Files ending in `.jpeg`, `.png` or `.heic` are ignored.
- **Converted photos still don't display:** lower `$MaxSide`, or try a different USB stick or SD card, formatted as FAT32.

## Limitations

- Converted copies don't keep metadata such as the date taken, location or camera details.
- Colour profiles are not kept, so colours in some photos may look slightly different.

## Demo
To demonstrate how it works, you should:
1. clone this repository or replicate this project structure as follows:
```
photo-frame-converter/
├─ demo/
│  ├─ large_2496x3744_(pexels-gezerasph-22679280).jpg
│  ├─ small_640x960_(pexels-gezerasph-38811537).jpg
├─ convert-photos.bat
```
2. Run the `convert-photos.bat` file.
3. When the process has completed, there should be:
    - A `frame_photos/demo` folder with and two .jpg files inside:
        - large_2496x3744_(pexels-gezerasph-22679280).jpg with the new dimensions 1280x1920.
        - small_640x960_(pexels-gezerasph-38811537).jpg with the same old dimensions.

> **Image credits:**
> 
> *Credits to [Gezer Amorim](https://www.pexels.com/@512744140/) for the royalty free stock photos on [Pexels.com](https://www.pexels.com/@gezerasph/).*

## Author

Created by **Warren West** ([@warren-west](https://github.com/your-github-username))

## License

[MIT](https://choosealicense.com/licenses/mit/)