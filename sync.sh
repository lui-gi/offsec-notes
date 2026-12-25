#!/bin/bash

# script for automating git syncing this repository to remote; in testing

git add .; git commit -m "sync via script"; git push

: '
if [[ "$1" == "" ]]; then
	git add .; git commit -m "sync via script"; git push
else
	echo "testing"
fi
if [[ $# -eq 0 ]]; t


while getopts 'us' OPTION; do
	case "$OPTION" in
	u)
		echo "you have supplied the -u flag"
		;;
	s)
		echo "you have supplied the -s flag"
		;;
	*) 
		echo "script usage: ./sync.sh [-u] [-s]" >&2
		exit 1
		;;
	esac
done
shift "$(($OPTIND -1))"
'	
