DIR:=$(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))

clean:
	-rm ~/.gitconfig
	-rm ~/.ssh/rc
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
	-rm ~/.claude/skills/calendar-timestamps
	-rm ~/.claude/skills/meeting-notes
	-defaults delete com.googlecode.iterm2 PrefsCustomFolder
	-defaults delete com.googlecode.iterm2 LoadPrefsFromCustomFolder

install: clean
	ln -s $(DIR)/tmux.conf ~/.tmux.conf
	ln -s $(DIR)/tmux-insert-window.sh ~/.tmux-insert-window.sh
	ln -s $(DIR)/gitignore ~/.config/git/ignore
	mkdir -p ~/.config/nudge-lamp
	ln -s $(DIR)/nudge-lamp/terminals.json ~/.config/nudge-lamp/terminals.json
	ln -s $(DIR)/gitconfig ~/.gitconfig
	ln -s $(DIR)/sshrc ~/.ssh/rc
	ln -s $(DIR)/vim/ ~/.vim
	ln -s $(DIR)/vimrc ~/.vimrc
	ln -s $(DIR)/zsh/ ~/.zsh
	ln -s $(DIR)/zshrc ~/.zshrc
	mkdir -p ~/.claude
	ln -s $(DIR)/agents/AGENTS.md ~/.claude/CLAUDE.md
	ln -s $(DIR)/claude/settings.json ~/.claude/settings.json
	ln -s $(DIR)/claude/hooks/ ~/.claude/hooks
	mkdir -p ~/.claude/skills
	ln -s $(DIR)/claude/skills/calendar-timestamps ~/.claude/skills/calendar-timestamps
	ln -s $(DIR)/claude/skills/meeting-notes ~/.claude/skills/meeting-notes
	defaults write com.googlecode.iterm2 PrefsCustomFolder -string $(DIR)/iterm
	defaults write com.googlecode.iterm2 LoadPrefsFromCustomFolder -bool true
	vim +BundleInstall +qall
	vim +GoInstallBinaries +qall
