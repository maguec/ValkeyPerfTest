echo "# Lab specific ENV vars" >> /etc/bash.bashrc
echo "export GOOGLE_CLOUD_PROJECT=${projectid}"  >> /etc/bash.bashrc
echo "export GOOGLE_CLOUD_LOCATION=${region}" >> /etc/bash.bashrc
echo "export GOOGLE_VALKEY_IP=${memorystore_ip}" >> /etc/bash.bashrc
%{ if valkey_token != "" ~}
echo "export GOOGLE_VALKEY_TOKEN=${valkey_token}" >> /etc/bash.bashrc
%{ endif ~}
%{ if valkey_ca_cert != "" ~}
cat <<'EOF' > /tmp/valkey-ca.crt
${valkey_ca_cert}
EOF
chmod 644 /tmp/valkey-ca.crt
echo "export GOOGLE_VALKEY_CA_CERT=/tmp/valkey-ca.crt" >> /etc/bash.bashrc
%{ endif ~}
echo "export GOOGLE_REDIS_IP=${redis_ip}" >> /etc/bash.bashrc
echo "export PATH=$${PATH}:/tmp/google-cloud-sdk/bin" >> /etc/bash.bashrc

echo "# Increase open files for running memtier_benchmark" >> /etc/security/limits.conf
echo "* soft nofile 65535" >> /etc/security/limits.conf
echo "* hard nofile 65535" >> /etc/security/limits.conf

# Download memtier_benchmark
cd /tmp
wget https://github.com/redis/memtier_benchmark/releases/download/2.2.1/memtier-benchmark_2.2.1.noble_amd64.deb

# Install UV
/usr/bin/curl -LsSf https://astral.sh/uv/install.sh | /usr/bin/sh
/usr/bin/cp /root/.local/bin/uv /usr/local/bin/uv
/bin/chmod 755 /usr/local/bin/uv
rm -rf  /root/.local/bin 2>/dev/null || true

# Install packages and memtier_benchmark via apt so all dependencies resolve cleanly
apt-get update
DEBIAN_FRONTEND=noninteractive apt-get install -y make valkey-tools btop git /tmp/memtier-benchmark_2.2.1.noble_amd64.deb


# Remove and update gcloud
snap remove google-cloud-cli

cd /tmp
curl -O https://dl.google.com/dl/cloudsdk/channels/rapid/downloads/google-cloud-cli-linux-x86_64.tar.gz
tar -xf google-cloud-cli-linux-x86_64.tar.gz
chgrp -R ubuntu /tmp/google-cloud-sdk/
find /tmp/google-cloud-sdk/ -type d -exec chmod g+w {} \;
