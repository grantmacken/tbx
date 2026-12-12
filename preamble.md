## tbx toolbox

A Fedora [toolbox](https://containertoolbx.org/) image built by this repo's
`Makefile`: CLI tools, language runtimes and Neovim in one container, published
to `ghcr.io/grantmacken/tbx`.

```
podman pull ghcr.io/grantmacken/tbx:latest
toolbox list --containers
toolbox rm tbx -f || true
toolbox create --image ghcr.io/grantmacken/tbx:latest tbx
toolbox enter tbx
```

