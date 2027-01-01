DIR:=$(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))

clean:
	-rm ~/.gitconfig
	-rm ~/.ssh/rc
	-rm ~/.ssh/config.d
	-rm ~/.vim
	-rm ~/.vimrc
	-rm ~/.zsh
	-rm ~/.zshrc
	-rm ~/.tmux.conf
	-rm ~/.tmux-insert-window.sh
	-rm ~/.config/git/ignore
	-rm ~/.config/nudge-lamp/terminals.json
	-rm ~/.claude/CLAUDE.md
	-rm ~/.claude/settings.json
	-rm ~/.claude/hooks
ifeq ($(shell uname),Darwin)
	-defaults delete com.googlecode.iterm2 PrefsCustomFolder
	-defaults delete com.googlecode.iterm2 LoadPrefsFromCustomFolder
endif

install: clean
	ln -s $(DIR)/tmux.conf ~/.tmux.conf
	ln -s $(DIR)/tmux-insert-window.sh ~/.tmux-insert-window.sh
	mkdir -p ~/.config/git ~/.ssh
	ln -s $(DIR)/gitignore ~/.config/git/ignore
	mkdir -p ~/.config/nudge-lamp
	ln -s $(DIR)/nudge-lamp/terminals.json ~/.config/nudge-lamp/terminals.json
	ln -s $(DIR)/gitconfig ~/.gitconfig
	ln -s $(DIR)/sshrc ~/.ssh/rc
	ln -s $(DIR)/ssh/config.d/ ~/.ssh/config.d
	ln -s $(DIR)/vim/ ~/.vim
	ln -s $(DIR)/vimrc ~/.vimrc
	ln -s $(DIR)/zsh/ ~/.zsh
	ln -s $(DIR)/zshrc ~/.zshrc
	mkdir -p ~/.claude
	ln -s $(DIR)/agents/AGENTS.md ~/.claude/CLAUDE.md
	ln -s $(DIR)/claude/settings.json ~/.claude/settings.json
	ln -s $(DIR)/claude/hooks/ ~/.claude/hooks
ifeq ($(shell uname),Darwin)
	defaults write com.googlecode.iterm2 PrefsCustomFolder -string $(DIR)/iterm
	defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
endif
	vim +BundleInstall +qall
	vim +GoInstallBinaries +qall
