#!/usr/bin/env bash

# Installs VS Code extensions and copies settings and keybindings into place.
# Existing settings and keybindings are backed up first, because local-only
# settings (tokens and the like) aren't tracked in this repo.

set -euo pipefail

cd "$(dirname "${BASH_SOURCE[0]}")"

if ! command -v code > /dev/null; then
	echo "The \`code\` command isn’t installed. Install VS Code (brew.sh does this) and try again." >&2
	exit 1
fi

if [ "$(uname)" = "Darwin" ]; then
	user_dir="${HOME}/Library/Application Support/Code/User"
else
	user_dir="${XDG_CONFIG_HOME:-${HOME}/.config}/Code/User"
fi
mkdir -p "${user_dir}"

timestamp="$(date +%Y%m%d%H%M%S)"
for file in settings.json keybindings.json; do
	target="${user_dir}/${file}"
	if [ -f "${target}" ] && ! cmp -s "${file}" "${target}"; then
		cp "${target}" "${target}.${timestamp}.bak"
		echo "Backed up ${target} to ${target}.${timestamp}.bak"
	fi
	cp "${file}" "${target}"
done

installed="$(code --list-extensions | tr '[:upper:]' '[:lower:]')"
while read -r extension; do
	[ -z "${extension}" ] && continue
	if ! grep -qx "$(echo "${extension}" | tr '[:upper:]' '[:lower:]')" <<< "${installed}"; then
		code --install-extension "${extension}"
	fi
done < extensions.txt
