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

The following applications are included in this toolbox:

| Name           | Version  | Summary                                                                               |
|---|---|---|
| atuin          | 18.12.1  | Magical shell history                                                                 |
| autoconf       | 2.73     | A GNU tool for automatically configuring source code                                  |
| bat            | 0.26.1   | Cat(1) clone with wings                                                               |
| cargo          | 1.100.0  | Rust's package manager and build tool                                                 |
| cargo-binstall | 1.30.0   | binary installer for cargo crates                                                     |
| elixir         | v1.20.5  | elixir programming language                                                           |
| Erlang/OTP     | 29.2     | erlang programming language and runtime system                                        |
| eza            | 0.23.5   | Modern replacement for ls                                                             |
| fd-find        | 10.5.2   | Fd is a simple, fast and user-friendly alternative to find                            |
| fzf            | 0.75.0   | A command-line fuzzy finder written in Go                                             |
| gcc            | 16.2.1   | Various compilers (C, C++, Objective-C, ...)                                          |
| gcc-c++        | 16.2.1   | C++ support for GCC                                                                   |
| gh             | 2.104.0  | GitHub's official command line tool                                                   |
| gleam          | 1.19.2   | Gleam programming language                                                            |
| golang         | 1.27.5   | The Go Programming Language                                                           |
| host-spawn     | 1.6.2    | Run commands on your host from inside your toolbox or flatpak sandbox                 |
| jq             | 1.8.2    | Command-line JSON processor                                                           |
| ledger         | 3.4.1    | A powerful command-line double-entry accounting system                                |
| make           | 4.4.1    | A GNU tool which simplifies the build process for users                               |
| mix            | 1.20.5   | a build tool that ships with Elixir                                                   |
| neovim         | 0.14.0   | Neovim text editor                                                                    |
| nodejs         | 22.23.4  | Node.js JavaScript runtime \xe2\x80\x93 rolling stream                                |
| pcre2          | 10.49    | Perl-compatible regular expression library                                            |
| pkgconf        | 2.5.1    | Package compiler and linker metadata toolkit                                          |
| rebar3         | 3.28.1   | a tool for working with Erlang projects                                               |
| ripgrep        | 15.2.0   | Line-oriented search tool                                                             |
| rust           | 1.100.0  | The Rust Programming Language                                                         |
| sqlite         | 3.54.1   | Library that implements an embeddable SQL database engine                             |
| stow           | 2.4.1    | Manage the installation of software packages from source                              |
| uv             | 0.13.13  | An extremely fast Python package installer and resolver, written in Rust              |
| wasmtime       | 51.0.1   | fast and secure runtime for WebAssembly                                               |
| wl-clipboard   | 2.3.0    | Command-line copy/paste utilities for Wayland                                         |
| zoxide         | 0.9.9    | Smarter cd command for your terminal                                                  |
