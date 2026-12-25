# my python script for easy syncing of notes
# end goal: should have a start + end flag (one for user and one for the cronjob/task scheduler), then also add to path to remove verbosity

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
