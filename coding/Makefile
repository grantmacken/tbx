include ../inc/meta.mk
WORKING_CONTAINER := tbx-working-container
include ../inc/define.mk

## LIST OF PACKAGES TO INSTALL
DNF_LIST    :=  ShellCheck shfmt
BIN_LIST    :=  lua-language-server 
NPM_LIST    :=  pi-coding-agent \
				copilot-language-server \
				vscode-langservers-extracted \
				yaml-language-server \
				bash-language-server

default: init dnf $(BIN_LIST) $(NPM_LIST) 

init: 
	buildah from "ghcr.io/grantmacken/tbx:latest" &>/dev/null
	buildah config \
	--label summary='coding toolbox extras' \
	--label maintainer='Grant MacKenzie <grantmacken@gmail.com>' \
	--env lang=C.UTF-8 \
	$(WORKING_CONTAINER) &>/dev/null
	# --env ELIXIR_ERL_OPTIONS="+fnu" \
	# --env CPPFLAGS="-D_DEFAULT_SOURCE" \
	# --env CARGO_HOME="/usr/local/cargo" \
	# --env UV_TOOL_BIN_DIR=/usr/local/bin \
	# --env UV_TOOL_DIR=/var/lib/uv_tools 
	echo '✅ Base image pulled and working container created'



push: 
	buildah commit $(WORKING_CONTAINER) ghcr.io/grantmacken/tbx-coding:latest
	buildah push ghcr.io/grantmacken/tbx-coding:latest
	printf '✅ Image pushed to ghcr.io/grantmacken/tbx-coding:latest\n'

dnf:
	echo '##[ $@ ]##'
	$(INSTALL) $(DNF_LIST) &>/dev/null
	echo '✅ DNF packages installed'

lua-language-server: scripts/lua-language-server info/lua-language-server.md

scripts/lua-language-server:
	mkdir -p $(dir $@)
	printf '%s\n' '#!/usr/bin/bash' 'exec "/usr/local/lua-language-server/bin/lua-language-server" "$$@"' > $@
	chmod +x $@ 
	$(ADD) scripts/ $(DIR_BIN)/ &>/dev/null

latest/lua-language-server.json:
	mkdir -p $(dir $@)
	$(WGET) https://api.github.com/repos/LuaLS/lua-language-server/releases/latest -O- | jq '.' > $@

info/lua-language-server.md: latest/lua-language-server.json
	mkdir -p $(dir $@)
	PKG=$(basename $(notdir $@))
	# echo " - Binary Name:  $${PKG}"
	SRC=$(shell $(call bduContains,linux-x64.tar.gz,$<))
	TARGET="files/$${PKG}/usr/local/$${PKG}"
	mkdir -p "$${TARGET}"
	$(WGET) $${SRC} -O- | $(TAR_NO_STRIP) $${TARGET}
	$(ADD) files/$${PKG} &> /dev/null
	# note the lua-language-server binary is in /usr/local/$${PKG}/bin/ subdir
	# the exec script in /usr/local/bin/lua-language-server will point to it
	# these scripts are added in init target
	# # success|failure check
	$(RUN) which $${PKG}
	$(RUN) whereis $${PKG}
	$(RUN) $${PKG} --version 
	# extract 'name', 'version', 'summary'
	# get version from the binary
	VER=$$($(RUN) lua-language-server --version)
	$(call to_info,$${PKG},$${VER},'Lua language server')
	printf '✅ Installed %s version %s\n' "$${PKG}" "$${VER}"

## NPM INSTALLS

copilot-language-server: info/copilot-language-server.md
info/copilot-language-server.md:
	# echo '##[ $(basename $(notdir $@)) ]##'
	PKG=$(basename $(notdir $@))
	JSON=$$($(RUN) npm view --json @github/copilot-language-server | jq '.')
	NAME=$$(echo $$JSON | jq -r '.name')
	VER=$$(echo $$JSON | jq -r '."dist-tags".latest')
	SUM=$$(echo $$JSON | jq -r '.description')
	$(NPM_INSTALL) $${NAME}@$${VER} &> /dev/null
	# success|failure check
	# TODO
	$(call to_info,$${PKG},$${VER},$${SUM})

pi-coding-agent: info/pi-coding-agent.md
info/pi-coding-agent.md:
	# echo '##[ $(basename $(notdir $@)) ]##'
	JSON=$$($(RUN) npm view --json @earendil-works/pi-coding-agent | jq '.')
	# extract 'name', 'version', 'description' into to a table row
	NAME=$(basename $(notdir $@))
	VER=$$(echo $$JSON | jq -r '."dist-tags".latest')
	SUM='minimal agent harness'
	$(NPM_INSTALL) --ignore-scripts @earendil-works/pi-coding-agent
	# success|failure check
	$(RUN) pi --version &> /dev/null
	$(call to_info,$${NAME},$${VER},$${SUM})
	printf '✅ Installed %s version %s\n' "$${NAME}" "$${VER}"

vscode-langservers-extracted: info/vscode-langservers-extracted.md
info/vscode-langservers-extracted.md:
	# echo '##[ $(basename $(notdir $@)) ]##'
	PKG=$(basename $(notdir $@))
	JSON=$$($(RUN) npm view --json $${PKG} | jq '.')
	NAME=$$(echo $$JSON | jq -r '.name')
	VER=$$(echo $$JSON | jq -r '."dist-tags".latest')
	SUM=$$(echo $$JSON | jq -r '.description')
	$(RUN) npm install --global $${NAME}@$${VER} &> /dev/null
	# success|failure check
	#  "vscode-css-language-server": "bin/vscode-css-language-server",
	#  "vscode-eslint-language-server": "bin/vscode-eslint-language-server",
	#  "vscode-html-language-server": "bin/vscode-html-language-server",
	#  "vscode-json-language-server": "bin/vscode-json-language-server",
	#  "vscode-markdown-language-server": "bin/vscode-markdown-language-server"
	$(call to_info,vscode-langservers,$${VER},$${SUM})
	printf '✅ Installed %s version %s\n' "vscode-langservers" "$${VER}"

yaml-language-server: info/yaml-language-server.md
info/yaml-language-server.md:
	# echo '##[ $(basename $(notdir $@)) ]##'
	PKG=$(basename $(notdir $@))
	JSON=$$($(RUN) npm view --json $${PKG} | jq '.')
	NAME=$$(echo $$JSON | jq -r '.name')
	VER=$$(echo $$JSON | jq -r '."dist-tags".latest')
	SUM=$$(echo $$JSON | jq -r '.description')
	$(RUN) npm install --global $${NAME}@$${VER} &> /dev/null
	# success|failure check
	# TODO
	$(call to_info,$${NAME},$${VER},$${SUM})
	printf '✅ Installed %s version %s\n' "$${NAME}" "$${VER}"



bash-language-server: info/bash-language-server.md
info/bash-language-server.md:
	# echo '##[ $(basename $(notdir $@)) ]##'
	PKG=$(basename $(notdir $@))
	JSON=$$($(RUN) npm view --json $${PKG} | jq '.')
	# From the veiw extract 'name', 'version', 'description'
	NAME=$$(echo $$JSON | jq -r '.name')
	VER=$$(echo $$JSON | jq -r '."dist-tags".latest')
	SUM=$$(echo $$JSON | jq -r '.description')
	# install the package globally and use the latest version
	$(RUN) npm install --global $${NAME}@$${VER} &> /dev/null
	# success|failure check
	$(RUN) $${PKG} --version &> /dev/null
	$(call to_info,$${NAME},$${VER},$${SUM})
