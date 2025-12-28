OS_NAME=$(grep '^NAME=' /etc/os-release | cut -d '=' -f 2 | tr -d '"')
echo "Still using $OS_NAME in 2066 lol, guys see this child"

if [ ! -d "whats4linux" ]; then
    git clone https://github.com/lugvitc/whats4linux.git
fi
cd whats4linux || exit

GO_VERSION=$(go version 2>/dev/null | grep -oP 'go1\.\K\d+' || echo 0)
NODE_VERSION=$(node -v 2>/dev/null | grep -oP '^v\K\d+' || echo 0)

if [[ $GO_VERSION -lt 23 || $NODE_VERSION -lt 20 ]]; then
    echo "HEEHEHEHEHEHEEHHHEEEE"
    
    if [[ "$OS_NAME" == *"openSUSE"* || "$OS_NAME" == *"SUSE"* ]]; then
        [[ $NODE_VERSION -lt 20 ]] && curl -fsSL https://rpm.nodesource.com/setup_20.x | sudo bash - && sudo zypper install -y nodejs20
        [[ $GO_VERSION -lt 23 ]] && sudo zypper install -y go1.23
        
    elif [[ "$OS_NAME" == *"Ubuntu"* || "$OS_NAME" == *"Debian"* ]]; then
        [[ $NODE_VERSION -lt 20 ]] && curl -fsSL https://deb.nodesource.com/setup_20.x | sudo -E bash - && sudo apt-get install -y nodejs
        if [[ $GO_VERSION -lt 23 ]]; then
            sudo add-apt-repository ppa:longsleep/golang-backports -y
            sudo apt update && sudo apt install -y golang-go
        fi

    elif [[ "$OS_NAME" == *"Arch"* || "$OS_NAME" == *"Manjaro"* ]]; then
        sudo pacman -S --noconfirm --needed go nodejs-lts-iron npm

    elif [[ "$OS_NAME" == *"Fedora"* || "$OS_NAME" == *"Red Hat"* ]]; then
        [[ $NODE_VERSION -lt 20 ]] && curl -fsSL https://rpm.nodesource.com/setup_20.x | sudo bash -
        sudo dnf install -y nodejs golang
    fi
fi

if [[ $(go version 2>/dev/null | grep -oP 'go1\.\K\d+' || echo 0) -lt 23 ]]; then
    echo "Installing Go 1.23.5 manually..."
    if [ ! -f "go1.23.5.linux-amd64.tar.gz" ]; then
        wget go.dev
    fi
    sudo rm -rf /usr/local/go && sudo tar -C /usr/local -xzf go1.23.5.linux-amd64.tar.gz
    export PATH=$PATH:/usr/local/go/bin
    [[ ":$PATH:" != *":$HOME/go/bin:"* ]] && echo 'export PATH=$PATH:/usr/local/go/bin' >> ~/.bashrc
    rm go1.23.5.linux-amd64.tar.gz
fi

GOPATH_BIN=$(go env GOPATH)/bin
if [[ ":$PATH:" != *":$GOPATH_BIN:"* ]]; then
    export PATH="$PATH:$GOPATH_BIN"
    echo "export PATH=\$PATH:$GOPATH_BIN" >> ~/.bashrc
fi

cd frontend || exit
if [ ! -d "node_modules" ]; then
    echo "Installing node stuffs takes lot of time..."
    sleep 2
    npm install
else
    echo "Just Miss else u have to install stuffs"
fi
cd ..

if command -v wails &> /dev/null; then
    wails doctor
else
    echo "Wails not found. Installing Wails..."
    #go install github.com
    go install github.com/wailsapp/wails/v2/cmd/wails@latest
    wails doctor
fi
echo "Now follow me on github \033[0;31m"
echo -e "Star my \e]8;;https://github.com/UniversalUnknown/dotfile\adotfile\e]8;;\a"
