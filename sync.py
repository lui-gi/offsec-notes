# my python script for easy syncing of notes
# i have a start and sync flag, and have added this script to path

import subprocess

cmd = "git add ."
cmd = cmd.split()
subprocess.call(cmd)

cmd = "git commit -m sync"
cmd = cmd.split()
subprocess.call(cmd)

cmd = "git push"
cmd = cmd.split()
subprocess.call(cmd)
#result = subprocess.call(a)
#print(result)
