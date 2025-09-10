#!/bin/bash

if [[ $EUID -ne 0 ]]; then
    echo "Error: This script must be run as root (use sudo)"
    exit 1
fi
echo "-------------------------------------------------------"
echo "Tool installation and alias configuration"
echo "-------------------------------------------------------"
echo "Operations performed:"
echo " 1. Creating a symbolic link to k8s-plugin in /usr/local/bin (requires administrator privileges)."
echo " 2. Adding alias: alias kc='source kubectl-kc', which will be active in your shell configuration."
echo "-------------------------------------------------------"

# Determine the current folder this script is located in
current_folder=$(pwd)

# ------------------------ System part (requires sudo) ------------------------
echo ">> Removing old system files..."
rm /usr/local/bin/kubectl-kc 2> /dev/null
rm /usr/local/bin/.env_path_config 2> /dev/null
echo "Old links have been removed."
echo "-------------------------------------------------------"

echo ">> Installing new link..."
ln -s "$current_folder/k8s-plugin/kubectl-kc" /usr/local/bin/kubectl-kc
chmod +x "$current_folder/k8s-plugin/kubectl-kc"
sudo chown $SUDO_USER:admin /usr/local/bin/kubectl-kc
echo "New symbolic link created, and permissions set."
echo "-------------------------------------------------------"

ALIAS_DEFINITION="alias kc='source /usr/local/bin/kubectl-kc'"

# -------------------- User environment configuration --------------------
# Determine home directory and default shell of the original user
if [ -n "$SUDO_USER" ]; then
    USER_HOME=$(eval echo "~$SUDO_USER")
    echo "Sudo usage detected. Original user: $SUDO_USER, home directory: $USER_HOME."
    # Attempt to determine the default shell
    if command -v getent >/dev/null 2>&1; then
        USER_SHELL=$(getent passwd "$SUDO_USER" | cut -d: -f7)
    else
        # Alternative for macOS
        USER_SHELL=$(dscl . -read /Users/"$SUDO_USER" UserShell | awk '{print $2}')
    fi
    echo "User's default shell: $USER_SHELL"
else
    USER_HOME=$HOME
    USER_SHELL=$SHELL
    echo "Started without sudo. Using home directory: $USER_HOME and shell: $USER_SHELL"
fi

# Function to add alias to the specified configuration file if it does not already exist
add_alias() {
    local file="$1"
    if [ -f "$file" ]; then
        if ! grep -qF "$ALIAS_DEFINITION" "$file"; then
            echo "$ALIAS_DEFINITION" >> "$file"
            echo "Alias added to $file."
        else
            echo "Alias already exists in $file."
        fi
    else
        echo "$file does not exist. Creating file and adding alias."
        echo "$ALIAS_DEFINITION" > "$file"
        echo "Alias added to $file."
    fi
}

# Based on the detected shell, set the configuration file
case "$USER_SHELL" in
    *zsh)
        add_alias "$USER_HOME/.zshrc"
        ;;
    *bash)
        add_alias "$USER_HOME/.bashrc"
        add_alias "$USER_HOME/.bash_profile"
        ;;
    *)
        echo "Shell not recognized. Add the following alias manually to your shell configuration file:"
        echo "$ALIAS_DEFINITION"
        ;;
esac

echo "-------------------------------------------------------"
echo "Installation completed!"
echo "To activate the alias, restart the terminal or execute:"
if [[ "$USER_SHELL" =~ "zsh" ]]; then
    echo "  source $USER_HOME/.zshrc"
elif [[ "$USER_SHELL" =~ "bash" ]]; then
    echo "  source $USER_HOME/.bashrc"
fi
echo "-------------------------------------------------------"