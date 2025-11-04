#!/bin/bash

# create a png-thumb of a music-file
# with a visualization of the wave and the duration
#
# as parameter use the full filename
# the result is an png with the same name in the current working directory

source=""
target=$(pwd)

# getting the file-name
while [[ "$#" -gt 0 ]]; do
	isPathArg=true
	if $isPathArg ; then
		source="$1"
		if [[ ! "$1" = /* ]]; then
			# relative path, make it absolute
			source=$(pwd)"/$1"
		fi
		if [[ $source =~ \.(wav|ac3)$ ]] ; then
			# echo "isFile"
			source=$(realpath -s "$source")
		fi
	fi
	shift
done

if [[ -e "$source" ]]; then
	# create the image
	nametarget=$(basename $source)
	nameTarget=$(pwd)"/"${nametarget%.*}".png"
	sec=$(ffprobe -v error -of default=nokey=1:noprint_wrappers=1 -select_streams a:0 -show_entries stream=duration "$source")
	sec=$(LC_ALL=C printf "%.*f\n" 2 $sec)
	text="drawtext=fontfile=/usr/share/fonts/truetype/oxygen/OxygenMono-Regular.ttf:text='$sec':x=520:y=5:fontsize=36:fontcolor=red:borderw=1:bordercolor=#ffffff"
	cmd="ffmpeg -i \"$source\" -filter_complex \"aformat=channel_layouts=mono,compand=gain=-6,showwavespic=size=640x120:scale=cbrt:colors=black,$text\" -frames:v 1 -update 1 -y \"$nameTarget\""
	echo "$cmd"
	eval $cmd
fi

