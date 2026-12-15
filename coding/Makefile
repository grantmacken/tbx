include ../inc/meta.mk
WORKING_CONTAINER := tbx-working-container
include ../inc/define.mk

## LIST OF PACKAGES TO INSTALL
DNF_LIST     :=  ShellCheck shfmt
BIN_LIST    :=  lua-language-server
NPM_LIST     :=  pi-coding-agent

default: init $(BIN_LIST) $(NPM_LIST)

init: 
	buildah from "ghcr.io/grantmacken/tbx:latest"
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
	buildah commit $(WORKING_CONTAINER) ghcr.io/grantmacken/tbx:latest
	buildah push ghcr.io/grantmacken/tbx:latest
	printf '✅ Image pushed to ghcr.io/grantmacken/tbx:latest\n'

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
	# echo '##[ $(basename $(notdir $@)) ]##'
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



pi-coding-agent: info/pi-coding-agent.md
info/pi-coding-agent.md:
	# echo '##[ $(basename $(notdir $@)) ]##'
	JSON=$$($(RUN) npm view --json @earendil-works/pi-coding-agent | jq '.')
	npm view --json @earendil-works/pi-coding-agent | jq '.name'
	# extract 'name', 'version', 'description' into to a table row
	NAME=$(basename $(notdir $@))
	VER=$$(echo $$JSON | jq -r '."dist-tags".latest')
	SUM='minimal agent harness'
	$(NPM_INSTALL) --ignore-scripts @earendil-works/pi-coding-agent
	# success|failure check
	$(RUN) pi --version &> /dev/null
	$(call to_info,$${NAME},$${VER},$${SUM})
	printf '✅ Installed %s version %s\n' "$${NAME}" "$${VER}"
