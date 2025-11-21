### audioThumb
create a thumbnail for a audio format with running time (uses ffmpeg)

![example](./pic/audioThumb_01.png)

```
./audioThumb.sh "filename.wav"
```

### videoThumb
create a thumbnail for a video format.
this script just prints a commandline for ffmpeg, that would create the thumbnail.
the thumbnails are calculated as close as possible to fit the size, given the nature of the thumbnail algorithm of ffmpeg there might be some black frames at the end of the thumbnail.

there is no scaling of the thumbnail (like ``scale=-2:200``), you may add this to the command before you call the tile-filter. Otherwise you would end up with very big thumbs.


this script takes two parameters and a filename

``00x00``	any pair of integer. ratio of the thumb. The script calculates the thumbs as close as possible to the ratio, with the width equal or less the size needed for the ratio

``0``	any integer. Amount of rows. The ratio and the size of the video is used to calculate the amount of columns and the frames needed to fill the thumb.

ex`ample for a movie format poster with 5 rows.
```
./videoThumb.sh 8x13 5 "filename.mp4"
```
