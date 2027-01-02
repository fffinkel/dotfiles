
echo
if ! pgrep -x ssh-agent >/dev/null; then
  echo Starting SSH Agent;
  eval $(ssh-agent -s);
else
  echo "Found ssh-agent with these identities:";
  echo "$(ssh-add -l)";
fi

if [[ -S "$SSH_AUTH_SOCK" && ! -h "$SSH_AUTH_SOCK" ]]; then
    ln -sf "$SSH_AUTH_SOCK" ~/.ssh/auth.sock;
fi
export SSH_AUTH_SOCK=~/.ssh/auth.sock
