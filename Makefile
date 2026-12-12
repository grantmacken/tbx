include inc/meta.mk
WORKING_CONTAINER := fedora-toolbox-working-container
include inc/define.mk

RUST_TOOLS := atuin bat eza fd-find ripgrep zoxide
GO_TOOLS := fzf gh
MISC_TOOLS := jq ledger stow wl-clipboard host-spawn
TOOLS := $(RUST_TOOLS) $(GO_TOOLS) $(MISC_TOOLS)
BUILD := gcc gcc-c++ pcre2 make autoconf pkgconf
DEVEL := libicu gettext-devel glibc-devel libevent-devel ncurses-devel openssl-devel perl-devel readline-devel zlib-devel
RUNTIMES := rust cargo golang nodejs uv 
DB := sqlite
# - these are listed in the README.md table
# packages installed via dnf excluse devlopment packages
DNF_LIST := $(TOOLS) $(RUNTIMES) $(DB) $(BUILD) 
# other installed apps that write to the info dir
INFO_LIST := neovim # erlang elixir erlang-rebar3 gleam
.PHONY: default init push dnf_install neovim_install otp_install cargo-install FORCE

default: init # install neovim otp bininstall README.md
	printf '✅ %s toolbox built from: %s\n' $@ $(WORKING_CONTAINER)
	buildah commit $(WORKING_CONTAINER) ghcr.io/grantmacken/tbx:latest &>/dev/null
	buildah push ghcr.io/grantmacken/tbx:latest &>/dev/null
	printf '✅ Image pushed to ghcr.io/grantmacken/tbx:latest\n'

push:
	buildah commit $(WORKING_CONTAINER) ghcr.io/grantmacken/tbx:latest
	buildah push ghcr.io/grantmacken/tbx:latest
	printf '✅ Image pushed to ghcr.io/grantmacken/tbx:latest\n'

README.md: push
	rm -f "$@.rows"
	cat preamble.md > "$@"
	printf '%s\n\n' 'The following applications are included in this toolbox:' >> "$@"
	$(call tr,"Name","Version","Summary",$@)
	$(call tr_rule,$@)
	for pkg in $(sort $(DNF_LIST))
	do
	$(call dnf_to_table_row,$${pkg},"$@.rows")
	done
	for file in info/*.md
	do
	[ -e "$$file" ] || continue
	NAME=$$(grep -oP '^Name:\s+\K.+' "$$file" || true)
	VER=$$(grep -oP '^Version:\s+\K.+' "$$file" || true)
	SUM=$$(grep -oP '^Summary:\s+\K.+' "$$file" || true)
	$(call tr,$${NAME},$${VER},$${SUM},"$@.rows")
	done
	LC_ALL=C sort -f "$@.rows" | iconv -f UTF-8 -t ASCII//TRANSLIT//IGNORE >> "$@"
	rm -f "$@.rows"
	printf '✅ %s created\n' $@

latest/fedora-toolbox.json:
	mkdir -p $(dir $@)
	skopeo inspect docker://registry.fedoraproject.org/fedora-toolbox:latest 2>/dev/null | jq '.' > $@

init: latest/fedora-toolbox.json
	FROM_REGISTRY=$$(cat $< | jq -r '.Name')
	buildah from "$${FROM_REGISTRY}:latest" &>/dev/null
	buildah config \
	--label summary='a bespoke toolbox' \
	--label maintainer='Grant MacKenzie <grantmacken@gmail.com>' \
	--env lang=C.UTF-8 \
	--env ELIXIR_ERL_OPTIONS="+fnu" \
	--env CPPFLAGS="-D_DEFAULT_SOURCE" \
	--env CARGO_HOME="/usr/local/cargo" \
	$(WORKING_CONTAINER) &>/dev/null
	# --env UV_TOOL_BIN_DIR=/usr/local/bin \
	# --env UV_TOOL_DIR=/var/lib/uv_tools 
	echo '✅ Base image pulled and working container created'

dnf_install:
	$(RUN) dnf update -y &>/dev/null
	$(INSTALL) $(DEVEL) &>/dev/null
	$(INSTALL) $(BUILD) &>/dev/null
	$(INSTALL) $(TOOLS) &>/dev/null
	$(INSTALL) $(RUNTIMES) $(DB) &>/dev/null
	printf '✅ dnf installs completed \n'

neovim_install: info/neovim.md
	printf '✅  neovim installed \n'

info/neovim.md:
	mkdir -p $(dir $@)
	PKG=$(basename $(notdir $@))
	TARGET=files/$${PKG}/usr/local
	mkdir -p $${TARGET}
	SRC='https://github.com/neovim/neovim/releases/download/nightly/nvim-linux-x86_64.tar.gz'
	$(WGET) $${SRC} -O- | $(TAR) $${TARGET} &> /dev/null
	$(ADD) files/$${PKG} &> /dev/null
	# success|failure check
	$(RUN) nvim --version &> /dev/null
	$(RUN) whereis nvim &> /dev/null
	$(RUN) which nvim &> /dev/null
	# get version from the binary
	VER=$$($(RUN) nvim -v | grep -oP 'NVIM v\K\d+\.\d+\.\d+' )
	printf 'Name: %s\n' "$${PKG}" > "$@"
	printf 'Version: %s\n' "$${VER}" >> "$@"
	printf 'Summary: %s\n' 'Neovim text editor' >> "$@"

otp_install: erlang elixir erlang-rebar3 gleam
	printf '✅ OTP install completed \n'

erlang: info/erlang.md
	printf '✅ erlang install completed \n'

latest/erlang.json:
	mkdir -p $(dir $@)
	$(WGET) https://api.github.com/repos/erlang/otp/releases/latest -O $@

info/erlang.md: latest/erlang.json
	mkdir -p $(dir $@)
	mkdir -p files/otp
	TAG_NAME=$$(jq -r '.tag_name' $<)
	VER=$$(echo $${TAG_NAME} | cut -d'-' -f2)
	SRC="https://github.com/erlang/otp/releases/download/$${TAG_NAME}/otp_src_$${VER}.tar.gz"
	$(WGET) $${SRC} -O- | $(TAR) files/otp &>/dev/null
	$(ADD) files/otp /tmp/otp &>/dev/null
	$(RUN) sh -c 'cd /tmp/otp && ./configure \
		--prefix=/usr/local \
		--enable-threads \
		--enable-shared-zlib \
		--enable-ssl=dynamic-ssl-lib \
		--enable-jit \
		--enable-kernel-poll \
		--without-debugger \
		--without-observer \
		--without-wx \
		--without-et \
		--without-megaco \
		--without-cosEvent \
		--without-odbc' &>/dev/null
	$(RUN) sh -c 'cd /tmp/otp && make && make install' &>/dev/null
	# success|failure check
	$(RUN) erl -eval 'erlang:display(erlang:system_info(otp_release)), halt().'  -noshell &>/dev/null
	$(RUN) rm -fR /tmp/otp &>/dev/null
	$(call to_info,Erlang/OTP,$${VER},erlang programming language and runtime system)

##[[ ELIXIR ]]##
elixir: info/elixir.md info/mix.md
	printf '✅ elixir install completed \n'
	printf '✅ mix install completed \n'

latest/elixir.json:
	# echo '##[ $@ ]##'
	mkdir -p $(dir $@)
	$(WGET) https://api.github.com/repos/elixir-lang/elixir/releases/latest -O $@

info/elixir.md: latest/elixir.json
	# echo '##[ $@ ]##'
	mkdir -p $(dir $@)
	TAGNAME=$$(jq -r '.tag_name' $<)
	TARBALL_URL=$$(jq -r '.tarball_url' $<)
	mkdir -p files/elixir && $(WGET) $${TARBALL_URL} -O- | $(TAR) files/elixir &>/dev/null
	$(RUN) mkdir -p /tmp/elixir &>/dev/null
	$(ADD) files/elixir /tmp/elixir &>/dev/null
	$(RUN) sh -c 'cd /tmp/elixir && make && make install' &>/dev/null
	$(RUN) rm -fR /tmp/elixir &>/dev/null
	# success|failure check
	$(RUN) elixir --version &>/dev/null
	$(RUN) mix --version &>/dev/null
	$(call to_info,elixir,$${TAGNAME},elixir programming language)

info/mix.md:
	mkdir -p $(dir $@)
	VER=$$($(RUN) mix --version | grep -oP 'Mix \K(\d+\.){2}\d+')
	$(call to_info,mix,$${VER},a build tool that ships with Elixir)

erlang-rebar3: info/erlang-rebar3.md
latest/erlang-rebar3.json:
	mkdir -p $(dir $@)
	$(WGET) https://api.github.com/repos/erlang/rebar3/releases/latest -O $@

info/erlang-rebar3.md: latest/erlang-rebar3.json
	SRC=$(shell $(call bduName,rebar3,$<))
	$(ADD) $${SRC} /usr/local/bin/rebar3 &>/dev/null
	VER=$$($(RUN) rebar3 --version | awk '{print $$2}') 
	$(call to_info,rebar3,$${VER},a tool for working with Erlang projects)
	printf '✅ rebar3 install completed \n'

gleam: info/gleam.md
	printf '✅ gleam install completed \n'

latest/gleam.json:
	mkdir -p $(dir $@)
	$(WGET) https://api.github.com/repos/gleam-lang/gleam/releases/latest -O- |
	jq -r '.assets[] | select(.name | endswith("x86_64-unknown-linux-musl.tar.gz"))' > $@

files/gleam/gleam: latest/gleam.json
	mkdir -p $(dir $@)
	$(RUN) rm -f /usr/local/bin/gleam &>/dev/null
	SRC=$$(jq -r '.browser_download_url' $<)
	curl -fsSL "$${SRC}" | tar xz -C $(dir $@) &>/dev/null
	test -f $@

info/gleam.md: files/gleam/gleam
	mkdir -p $(dir $@)
	$(ADD) files/gleam/gleam /usr/local/bin/gleam &>/dev/null
	$(RUN) chmod +x /usr/local/bin/gleam &>/dev/null
	$(RUN) gleam --version &>/dev/null
	VER=$$($(RUN) gleam --version | awk '{print $$2}')
	$(call to_info,gleam,$${VER},Gleam programming language)

info/cargo-binstall.md:
	mkdir -p $(dir $@)
	$(RUN) mkdir -p /usr/local/cargo &>/dev/null
	$(RUN) cargo install cargo-binstall --root /usr/local/cargo &>/dev/null
	$(RUN) ln -sf /usr/local/cargo/bin/cargo-binstall /usr/local/bin/cargo-binstall &>/dev/null
	$(RUN) cargo --list &>/dev/null
	# cargo-binstall defines --version <VERSION>, so read the installed version from cargo's own metadata
	VER=$$($(RUN) sh -c "cargo install --list | sed -n 's/^cargo-binstall v\([^:]*\):.*/\1/p'" | head -1)
	[ -n "$${VER}" ] || VER=unknown
	$(call to_info,cargo-binstall,$${VER},binary installer for cargo crates)

info/wasmtime.md: info/cargo-binstall.md
	mkdir -p $(dir $@)
	$(RUN) cargo-binstall -y wasmtime-cli &>/dev/null
	$(RUN) ln -sf /usr/local/cargo/bin/wasmtime /usr/local/bin/wasmtime &>/dev/null
	VER=$$($(RUN) wasmtime --version | awk '{print $$2}')
	[ -n "$${VER}" ] || VER=unknown
	$(call to_info,wasmtime,$${VER},fast and secure runtime for WebAssembly)

info/treesitter.md: info/cargo-binstall.md
	mkdir -p $(dir $@)
	$(RUN) cargo-binstall -y tree-sitter-cli &>/dev/null
	$(RUN) ln -sf /usr/local/cargo/bin/tree-sitter /usr/local/bin/tree-sitter&>/dev/null
	VER=$$($(RUN)  tree-sitter --version | grep -oP 'v\K\d+\.\d+')
	[ -n "$${VER}" ] || VER=unknown
	$(call to_info,wasmtime,$${VER},fast and secure runtime for WebAssembly)


cargo-install: info/cargo-binstall.md info/wasmtime.md
	printf '✅ cargo install completed \n'
