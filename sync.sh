#!/bin/bash

# script for automating git syncing this repository to remote; in testing

# git add .; git commit -m "sync via script"; git push

if [[ "$1" == "" ]]; then
	git add .; git commit -m "sync via script"; git push
else
	echo "testing"
fi

