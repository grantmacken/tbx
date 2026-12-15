include inc/meta.mk
WORKING_CONTAINER := tbx-working-container
include inc/define.mk	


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
