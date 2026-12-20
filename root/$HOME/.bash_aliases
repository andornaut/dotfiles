# shellcheck shell=bash
# Sourced by .bashrc rather than executed, so it carries no shebang and names
# its shell here instead.

alias agyyolo='agy --dangerously-skip-permissions'
alias allstop="pkill -f 'play .*whitenoise'"
alias bc='bc -l'
alias claudeyolo='claude --dangerously-skip-permissions'
alias codexyolo='codex --dangerously-bypass-approvals-and-sandbox'
alias commit='claudeyoloapi "Run \`git start\` to pull changes, Git add and commit with a good but succint message, then Git push. Never force push. Never delete files."'
alias cursoryolo='cursor-agent --yolo'
alias engage='nohup play -n -c1 -t alsa synth whitenoise lowpass -1 120 lowpass -1 120 lowpass -1 120 gain +20 >/dev/null &'
alias f='filectrl'
alias gogclaude='gogstart && claudeyoloapi gog'
alias google-chrome-root='sudo google-chrome --no-sandbox --no-first-run --no-default-browser-check'
alias halt=poweroff
alias koff='keylight --host keylight --power off'
alias kon='keylight --host keylight --power on'
alias o='xdg-open'
# opencode registers --dangerously-skip-permissions on `run` only, not on the
# bare TUI, so this goes through `run -i` for an interactive session.
alias opencodeyolo='opencode run -i --dangerously-skip-permissions'
alias pipeclip='xclip -selection c'
alias scratch='code --new-window ~/scratch.md'
alias serve='echo "Serving ${PWD}" && docker run --network host --volume ${PWD}:/var/www/html:ro joshix/caddy'
alias sfw='sudo faramir sudo watch'
alias til='code --new-window ~/src/github.com/andornaut/til'
alias todo='code --new-window ~/todo.md'
alias upgrade='sudo apt-get -y update && sudo apt-get -y dist-upgrade && sudo apt-get autoremove --purge -qq; command -v flatpak >/dev/null 2>&1 && sudo flatpak --noninteractive --system upgrade && flatpak --noninteractive --user upgrade && sudo flatpak --noninteractive --system uninstall --unused && flatpak --noninteractive --user uninstall --unused'
alias vibeyolo='vibe --yolo'
alias vol='pavolume -v'
alias xreset='~/.config/bspwm/bspwmrc'

# Flatpak
alias cb='flatpak run --user app.getclipboard.Clipboard'
alias gimp='flatpak run --user org.gimp.GIMP'
alias steam='flatpak run com.valvesoftware.Steam'
alias vlc='flatpak run --user org.videolan.VLC'

# Wayland
alias code='code --ozone-platform-hint=auto'
alias cursor='cursor --ozone-platform-hint=auto'

# tmux
alias si=tmuxirssi
alias sr=tmuxrtorrent

# TODO
# Sometimes you want a program, like tmux, dtach or similar, to persist when the parent process exits.
# To do this, run it in a transient systemd scope:
# systemd-run --user --scope tmux new-session
alias t=tmuxdefault
alias tmuxdefault='tmux new-session -As default -n main -c ~/'
alias tmuxirssi='tmux new-session -As irssi -n irssi -c ~/ irssi'
# rtorrent.service owns this session, on a private socket. Attach only: -A would start a
# second rtorrent outside systemd, which then fights the service for the session lock.
alias tmuxrtorrent='tmux -L rtorrent attach -t rtorrent'
