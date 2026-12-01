DIR:=$(shell dirname $(realpath $(firstword $(MAKEFILE_LIST))))

clean:
	-rm ~/.ackrc
	-rm ~/.ctags
	-rm ~/.gitconfig
	-rm ~/.screenrc
	-rm ~/.ssh/rc
	-rm ~/.vim
	-rm ~/.vimrc
	-rm ~/.zsh
	-rm ~/.zshrc
	-rm ~/.zprofile
	-rm ~/.tmux.conf
	-rm ~/.tmux-insert-window.sh
	-rm ~/.config/nvim/init.vim
	-rm ~/.config/git/ignore
	-rm ~/.config/nudge-lamp/terminals.json

install: clean
	git -C $(DIR) submodule init
	git -C $(DIR) submodule update
	mkdir -p ~/.config/nvim ~/.config/git
	ln -s $(DIR)/zprofile ~/.zprofile
	ln -s $(DIR)/tmux.conf ~/.tmux.conf
	ln -s $(DIR)/tmux-insert-window.sh ~/.tmux-insert-window.sh
	ln -s $(DIR)/nvim/init.vim ~/.config/nvim/init.vim
	ln -s $(DIR)/gitignore ~/.config/git/ignore
	mkdir -p ~/.config/nudge-lamp
	ln -s $(DIR)/nudge-lamp/terminals.json ~/.config/nudge-lamp/terminals.json
	ln -s $(DIR)/ackrc ~/.ackrc
	ln -s $(DIR)/ctags ~/.ctags
	ln -s $(DIR)/gitconfig ~/.gitconfig
	ln -s $(DIR)/screenrc ~/.screenrc
	ln -s $(DIR)/sshrc ~/.ssh/rc
	ln -s $(DIR)/vim/ ~/.vim
	ln -s $(DIR)/vimrc ~/.vimrc
	ln -s $(DIR)/zsh/ ~/.zsh
	ln -s $(DIR)/zshrc ~/.zshrc
	vim +BundleInstall +qall
	vim +GoInstallBinaries +qall
