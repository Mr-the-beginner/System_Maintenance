sudo apt-get update &&
sudo apt-get full-upgrade &&
sudo apt-get install --fix-broken &&
sudo apt-get autoremove --purge &&
sudo apt-get clean &&
rm -rf ~/.cache &&
sudo journalctl --vacuum-time=7d &&
