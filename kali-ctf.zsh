# Kali side. Save as ~/.kali-ctf.zsh and add: source ~/.kali-ctf.zsh to ~/.zshrc
# `ctf new` / `ctf use` on the Mac writes ~/.ctf-env, so $IP and $CTF are always current.
_ctf_env() { [[ -r ~/.ctf-env ]] && source ~/.ctf-env }
autoload -Uz add-zsh-hook && add-zsh-hook precmd _ctf_env

# r CMD...   run a command, see it live, log it.  e.g.  r nmap -sCV $IP
r() {
  [[ -n $CTF ]] || { print -u2 "no active challenge"; return 1 }
  local base=~/ctf/$CTF/logs/$(date +%Y%m%d-%H%M%S)-${${1:t}//[^A-Za-z0-9._-]/_}-$RANDOM rc
  mkdir -p ${base:h}
  print -r -- "\$ $*" > $base.part
  {
    "$@" 2>&1 | tee >(sed -u 's/\x1b\[[0-9;?]*[A-Za-z]//g' | tr -d '\r' >> $base.part)
    rc=$pipestatus[1]
  } always {
    sleep 0.2; mv $base.part $base.log      # runs on Ctrl-C too
  }
  return $rc
}

# rs CMD...  record an interactive session.  e.g.  rs nc -lvnp 4444
rs() {
  [[ -n $CTF ]] || { print -u2 "no active challenge"; return 1 }
  local base=~/ctf/$CTF/logs/$(date +%Y%m%d-%H%M%S)-session-$RANDOM
  mkdir -p ${base:h}
  script -qefc "${(j: :)${(q)@}}" $base.raw.part
  local rc=$?
  { print -r -- "\$ $*"; sed 's/\x1b\[[0-9;?]*[A-Za-z]//g; 1d; $d' $base.raw.part | tr -d '\r' } > $base.log
  rm -f $base.raw.part
  return $rc
}
