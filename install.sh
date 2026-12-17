#!/bin/sh

sudo apt-get update
sudo apt-get install -y fzf nodejs npm ruby-rubygems
sudo apt-get install -y libopengl0 libxkbcommon0 libxkbcommon-x11-0 libxcb-icccm4 \
    libxcb-image0 libxcb-keysyms1 libxcb-render-util0

sudo gem install foreman

echo "fs.inotify.max_user_watches=1048576" | sudo tee /etc/sysctl.d/99-inotify.conf
sudo sysctl -p /etc/sysctl.d/99-inotify.conf

sudo npm cache clean -f
sudo npm install -g n
sudo n stable

curl -sS https://starship.rs/install.sh | sudo sh -s -- -y

curl -fsSL https://herdr.dev/install.sh | sh
curl -fsSL https://releases.herdr.dev/core/install.sh | sh

hc run --bg --name web bun dev

cd $HOME
ln -sf .config/coderv2/dotfiles/.bashrc .bashrc
ln -sf .config/coderv2/dotfiles/.bash_profile .bash_profile

git config --global alias.co "commit -a --no-verify"
git config --global alias.co-amend "commit -a --amend --no-edit --no-verify"
