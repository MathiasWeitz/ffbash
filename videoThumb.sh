#!/bin/bash

# create a png-thumb of a music-file
# with a visualization of the wave and the duration
#
# as parameter use the full filename
# the result is an png with the same name in the current working directory

source=""
target=$(pwd)
ratioX=1
ratioY=1
rows=8

# getting the file-name
while [[ "$#" -gt 0 ]]; do
	isPathArg=true
	if [[ $1 =~ ^[0-9]+$ ]]; then
		rows=$1
		isPathArg=false
	fi
	
	if [[ $1 =~ ^[0-9]+x[0-9]+$ ]]; then
		ratioX=$(echo -e "$1" | sed "s/x.*$//" | sed "s/^0\+//")
		ratioY=$(echo -e "$1" | sed "s/^.*x0*//" )
		isPathArg=false
	fi
	
	if $isPathArg ; then
		# echo "path: $1"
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

	videoData=$(ffprobe -analyzeduration 2147483647 -probesize 2147483647 -v error -of default=noprint_wrappers=1 -select_streams v:0 -show_entries stream=codec_name,width,height,avg_frame_rate:format=duration,size,bit_rate "$source")
	codec=$(echo -e "$videoData"  | sed -n 's/^codec_name[=:]//p' | head -n 1)
	widthOrig=$(echo -e "$videoData"  | sed -n 's/^width[=:]//p' | head -n 1)
	heightOrig=$(echo -e "$videoData"  | sed -n 's/^height[=:]//p' | head -n 1)
	framerate=$(echo -e "$videoData"  | sed -n 's/^avg_frame_rate[=:]//p' | head -n 1)
	duration=$(echo -e "$videoData"  | sed -n 's/^duration[=:]//p' | head -n 1)
	LC_ALL=C printf -v duration "%.*f" 2 "${duration#*=}"
	numerator=${framerate%/*}
	denominator=1
	if [[ "$framerate" =~ [0-9\.]+/[0-9\.]+ ]]; then
		numerator=${framerate%/*}
		denominator=${framerate#*/}
	fi
	
	columnsExact=$(dc -e "15 k $rows $heightOrig $ratioX * * $widthOrig $ratioY * / n")
	columns=$(dc -e "15 k $rows $heightOrig $ratioX * * $widthOrig $ratioY * 0 k / n")
	framesExact=$(dc -e "15 k $duration  $numerator * $rows $columns $denominator * * / n")
	frames=$(dc -e "15 k $duration  $numerator * $rows $columns $denominator * * / 0.99999 + 0 k 1 / n")

	filename=$(basename -- "$source")
	extension="${filename##*.}"
	filename="${filename%.*}"
	defaultFileNameTmp="$filename""_$columns""x""$rows.%03d.jpg"
	defaultFileNamePre="$filename""_$columns""x""$rows.[0-9][0-9][0-9].jpg"
	defaultFileName="$filename""_$columns""x""$rows.jpg"
	
	# Testing the Values
	# echo -e "$rows\t$widthOrig\t$heightOrig\t$ratioX\t$ratioY\t=> $columnsExact\t$columns\t$duration\t$numerator\t$denominator\t=>$framesExact\t$frames"
	
	echo "nice -n 19 ffmpeg -nostdin -i \"$source\" -hide_banner -vf \"thumbnail="$frames",tile="$columns"x"$rows"\" -vsync 0 -frame_pts 1 -q:v 5 \"$defaultFileNameTmp\" 2>/dev/null && mv $defaultFileNamePre \"$defaultFileName\""
	
	

fi

