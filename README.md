# kc
The *kc* (kubectl cluster) plugin is a helper tool that allows you to quickly access customer Kubernetes clusters using the provided command from AE. It also stores your kubeconfig files for later reuse, enabling efficient context switching across multiple clusters and terminal windows.

## Prerequisites

Already installed:
- kubernetes client

## Installing

Execute install.sh script as root or using sudo

```
$ sudo ./install.sh
```

This will:
- Create a symbolic link to k8s-plugin in /usr/local/bin (requires administrator privileges).

- Add alias: alias kc='source kubectl-kc', which will be active in one's shell configuration.


## Description

This plugin allows to access the kubernetes cluster faster and saves the file for later use. It allows to work in different windows across different clusters.

## Executing plugin

### First time
```
$ kc *AD auth command*
```
After running that command, it will access kubernetes cluster and list all the pods immediately.

### After first time
```
$ kc *AD auth command*
```
<b>OR</b>
```
$ kc 
```
This will list all saved ```.kubeconfig``` files. Then the user will be prompted with a question which of the environments to use. After choosing the number of one of the listed environments, script will export its ```.kubeconfig``` file and list all pods. The choosen cluster will now be in use.

## First run

When user runs the script for the first time, script asks for a path to store the kubeconfig files. User will be prompted with the following:
```
Please provide a path for the envs folder (e.g., 'Desktop' or 'Documents/Environments'):
```

After typing in e.g. 'Desktop', path for kubeconfig files with be saved as /User/Ixxxxxx/Desktop/envs

Envs path variable is stored in the Users/Ixxxxxx/.env_path_config directory (HOME).

*Please note, that providing e.g. 'desktop' will not use one's user 'Desktop' catalog, but will create another 'desktop' catalog next to it.*

## Old config files removal

Script checks if there are .kubeconfig files in the specified folder that are older than 3 weeks (21 days). If yes, old files are removed to keep the space clean. 

To change the day limit (default is 21):
1. Open kc/k8s-plugin/kubectl-kc.
2. Go to line 122:
```
find "$ENVIRONMENTS_PATH" -name '*.kubeconfig' -mtime +21 -type f -exec rm {} \;
```
3. "+21" is the age (in days) of a .kubeconfig file.
4. To change the day limit - adjust the number accordingly to your needs (example):
```
find "$ENVIRONMENTS_PATH" -name '*.kubeconfig' -mtime +31415 -type f -exec rm {} \;
```
6. To disable the feature completely - simply comment it:
```
# find "$ENVIRONMENTS_PATH" -name '*.kubeconfig' -mtime +21 -type f -exec rm {} \;
```
