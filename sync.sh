#!/bin/bash

# script for automating git syncing this repository to remote; in testing

git add .; git commit -m "sync via script"; git push

while getopts 'us' OPTION; do
	case "$OPTION" in
	u)
		echo "you have supplied the user flag"
		;;
	s)
		echo "you have supplied the system flag"
		;;
	*) 
		echo "script usage: ./sync.sh [-u] [-s]" >&2
		exit 1
		;;
	esac
done
shift "$(($OPTIND -1))"
