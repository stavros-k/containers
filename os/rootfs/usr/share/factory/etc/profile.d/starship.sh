# The Starship prompt (build/programs/starship.sh) in every interactive bash,
# login or not: Fedora's /etc/bashrc reads this folder for the shells a
# terminal opens. Its settings: ~/.config/starship.toml.
if [ -n "${BASH_VERSION-}" ] && [[ $- == *i* ]] && [ "${TERM-}" != dumb ] &&
  command -v starship >/dev/null; then
  eval "$(starship init bash)"
fi
