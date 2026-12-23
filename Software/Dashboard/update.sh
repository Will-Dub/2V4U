set -e
cd "$(dirname "$0")"

git pull
cmake -B build -G Ninja -DCMAKE_BUILD_TYPE=Release
cmake --build build -j2
sudo systemctl restart dashboard

echo "Dashboard updated"