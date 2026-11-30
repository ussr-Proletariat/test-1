sudo apt-get install mariadb-server mariadb-client

sudo systemctl enable --now mariadb
sudo systemctl status mariadb

sudo mariadb-secure-installation
