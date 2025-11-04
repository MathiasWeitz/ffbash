#!/bin/bash

scriptDir=$( cd -- "$( dirname -- "${BASH_SOURCE[0]}" )" &> /dev/null && pwd )

rm $scriptDir/*.png

../audioThumb.sh "/home/mathias/Music/freeLoops_01/Disco/Disco_Guitar_116BPM/DiscoGuitar_Rhythm_A/DiscoGuitar_Rhythm03_A .wav"
