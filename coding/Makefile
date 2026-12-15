include ../inc/meta.mk
WORKING_CONTAINER := tbx-working-container
include ../inc/define.mk

DNF_LIST     :=  ShellCheck shfmt # 

default: init lua-language-server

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

lua-language-server: info/lua-language-server.md

latest/lua-language-server.json:
	mkdir -p $(dir $@)
	$(WGET) https://api.github.com/repos/LuaLS/lua-language-server/releases/latest -O- | jq '.' > $@

info/lua-language-server.md: latest/lua-language-server.json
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
	$(RUN) which $${PKG} &> /dev/null
	$(RUN) whereis $${PKG} &> /dev/null
	$(RUN) $${PKG} --version &> /dev/null
	# extract 'name', 'version', 'summary'
	# get version from the binary
	VER=$$($(RUN) lua-language-server --version)
	$(call to_info,$${PKG},$${VER},'Lua language server')

