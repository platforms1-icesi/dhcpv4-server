#!/bin/bash

echo "=== Updating system ==="
apt-get update
apt-get upgrade -y

echo "=== Installing required packages ==="
# Configurar entorno no interactivo
export DEBIAN_FRONTEND=noninteractive

# Preconfigurar respuestas para prompts
echo "wireshark-common wireshark-common/install-setuid boolean true" | debconf-set-selections

# Instalar paquetes con opciones para evitar prompts
apt-get install -y -o Dpkg::Options::="--force-confold" \
    kea-dhcp4-server \
    kea-ctrl-agent \
    wireshark-common \
    tcpdump \
    net-tools \
    curl \
    wget

# Restaurar configuración por defecto
unset DEBIAN_FRONTEND

echo "=== Configuring Kea DHCP Server ==="
# Create configuration directory if it doesn't exist
mkdir -p /etc/kea

# Copy configuration file
cp /vagrant/configurations/kea-dhcp4.conf /etc/kea/

echo "=== Setting up permissions and directories ==="
chown -R root:root /etc/kea/
chmod 644 /etc/kea/kea-dhcp4.conf

# Create leases directory if it doesn't exist
mkdir -p /var/lib/kea
chown kea:kea /var/lib/kea

echo "=== Enabling and starting services ==="
systemctl enable kea-dhcp4-server
systemctl start kea-dhcp4-server

echo "=== Configuring firewall ==="
# Allow DHCP traffic
ufw allow 67/udp
ufw allow 68/udp

echo "=== Configuring IP forwarding ==="
echo 'net.ipv4.ip_forward=1' >> /etc/sysctl.conf
sysctl -p

echo "=== Creating utility scripts ==="

# Script to view real-time logs
cat > /usr/local/bin/dhcp-logs << 'EOFSCRIPT'
#!/bin/bash
echo "=== Kea DHCP Server Logs ==="
echo "Press Ctrl+C to exit"
tail -f /var/log/kea-dhcp4.log
EOFSCRIPT
chmod +x /usr/local/bin/dhcp-logs

# Script to view active leases
cat > /usr/local/bin/dhcp-leases << 'EOFSCRIPT'
#!/bin/bash
echo "=== Active DHCP Leases ==="
if [ -f /var/lib/kea/dhcp4.leases ]; then
    cat /var/lib/kea/dhcp4.leases | tail -20
else
    echo "No lease file yet"
fi
EOFSCRIPT
chmod +x /usr/local/bin/dhcp-leases

# Script to restart DHCP
cat > /usr/local/bin/dhcp-restart << 'EOFSCRIPT'
#!/bin/bash
echo "=== Restarting DHCP Server ==="
systemctl restart kea-dhcp4-server
systemctl status kea-dhcp4-server
EOFSCRIPT
chmod +x /usr/local/bin/dhcp-restart

# Script to capture DHCP traffic
cat > /usr/local/bin/dhcp-capture << 'EOFSCRIPT'
#!/bin/bash
INTERFACE=${1:-enp0s8}
echo "=== Capturing DHCP traffic on $INTERFACE ==="
echo "File: /tmp/dhcp-capture-$(date +%Y%m%d-%H%M%S).pcap"
echo "Press Ctrl+C to stop"
tcpdump -i $INTERFACE -w /tmp/dhcp-capture-$(date +%Y%m%d-%H%M%S).pcap port 67 or port 68
EOFSCRIPT
chmod +x /usr/local/bin/dhcp-capture

echo "=== Verifying configuration ==="
# Verify configuration syntax
kea-dhcp4 -t /etc/kea/kea-dhcp4.conf

# Show service status
systemctl status kea-dhcp4-server

echo ""
echo "=============================================="
echo "  DHCP SERVER SUCCESSFULLY CONFIGURED"
echo "=============================================="
echo ""
echo "Useful commands:"
echo "  dhcp-logs        - View real-time logs"
echo "  dhcp-leases      - View active leases"
echo "  dhcp-restart     - Restart server"
echo "  dhcp-capture     - Capture DHCP traffic"
echo ""
echo "Important files:"
echo "  /etc/kea/kea-dhcp4.conf     - Configuration"
echo "  /var/log/kea-dhcp4.log      - Logs"
echo "  /var/lib/kea/dhcp4.leases   - Leases"
echo ""
echo "Server IP: 192.168.100.10"
echo "Configured subnets:"
echo "  - 192.168.10.0/24 (pool: .100-.200)"
echo "  - 192.168.20.0/24 (pool: .100-.200)"
echo "  - 192.168.100.0/24 (pool: .50-.99)"
echo ""