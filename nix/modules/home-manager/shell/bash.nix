{config, ...}: {
  programs.bash = {
    enable = true;
    enableCompletion = true;
    historySize = 100000;
    historyFileSize = 100000;
    # don't put duplicate lines or lines starting with space in the history.
    historyControl = ["ignoreboth"];
    bashrcExtra = ''
      source ${./aliases.sh}
      source ${./functions.sh}

      PS1='\[\033[01;32m\]\u@\h\[\033[00m\]:\[\033[01;34m\]\w\[\033[00m\]\$ '

      # start typing a command and use up/down arrows to search through history
      bind '"\e[A": history-search-backward'
      bind '"\e[B": history-search-forward'

      set -o vi

      [ -f ~/.fzf.bash ] && source ~/.fzf.bash
    '';
  };
}
