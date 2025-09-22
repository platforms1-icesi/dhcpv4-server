# DHCP Server Project

A complete DHCP server implementation using Vagrant and Kea DHCP server, designed for network infrastructure testing and educational purposes.

## Overview

This project sets up a fully functional DHCP server using Kea DHCP4 server on Ubuntu 22.04 LTS. The server is configured to serve multiple subnets and includes monitoring tools for network analysis and troubleshooting.

## Features

- **Multi-subnet support**: Serves 3 different network subnets
- **Kea DHCP4 server**: Modern, high-performance DHCP server
- **Network monitoring**: Built-in tools for capturing and analyzing DHCP traffic
- **Automated provisioning**: One-command setup using Vagrant
- **Utility scripts**: Ready-to-use commands for server management

## Prerequisites

- [VirtualBox](https://www.virtualbox.org/) 6.0 or later
- [Vagrant](https://www.vagrantup.com/) 2.2 or later
- Host machine with at least 2GB RAM available for the VM

## Network Configuration

The DHCP server is configured to serve the following subnets:

| Subnet | Pool Range | Gateway | Domain |
|--------|------------|---------|---------|
| 192.168.10.0/24 | 192.168.10.100 - 192.168.10.200 | 192.168.10.1 | icesi.edu.co |
| 192.168.20.0/24 | 192.168.20.100 - 192.168.20.200 | 192.168.20.1 | icesi.edu.co |
| 192.168.100.0/24 | 192.168.100.50 - 192.168.100.99 | 192.168.100.1 | icesi.edu.co |

**Server IP**: 192.168.100.10

## Quick Start

1. **Clone the repository**
   ```bash
   git clone https://github.com/EstebanGZam/dhcpv4-setup
   cd dhcpv4-setup
   ```

2. **Start the virtual machine**
   ```bash
   vagrant up
   ```

3. **Access the server**
   ```bash
   vagrant ssh dhcp-server
   ```

The DHCP server will be automatically configured and running after the provisioning process completes.

## Project Structure

```
dhcp-server-project/
├── .gitignore                          # Git ignore rules for Vagrant
├── Vagrantfile                         # Vagrant configuration
├── configurations/
│   └── kea-dhcp4.conf                 # Kea DHCP server configuration
└── scripts/
    └── provision_dhcp_server.sh        # Server provisioning script
```

## Management Commands

Once the server is running, you can use these built-in utility commands:

| Command | Description |
|---------|-------------|
| `dhcp-logs` | View real-time DHCP server logs |
| `dhcp-leases` | Display current active leases |
| `dhcp-restart` | Restart the DHCP service |
| `dhcp-capture [interface]` | Capture DHCP traffic to pcap file |

### Examples

```bash
# View real-time logs
sudo dhcp-logs

# Check active leases
dhcp-leases

# Restart DHCP server
sudo dhcp-restart

# Capture DHCP traffic on default interface
sudo dhcp-capture
```

## Important File Locations

| File | Purpose |
|------|---------|
| `/etc/kea/kea-dhcp4.conf` | DHCP server configuration |
| `/var/log/kea-dhcp4.log` | Server log files |
| `/var/lib/kea/dhcp4.leases` | Active lease database |
| `/tmp/dhcp-capture-*.pcap` | Network capture files |

## Configuration Details

### DHCP Options Provided

- **DNS Servers**: 8.8.8.8, 8.8.4.4 (Google DNS)
- **Domain Name**: icesi.edu.co
- **Lease Time**: 1 hour (3600 seconds)
- **Renewal Time**: 15 minutes (900 seconds)
- **Rebind Time**: 30 minutes (1800 seconds)

### Network Interface

The server listens on interface `enp0s8` (VirtualBox private network adapter).

## Troubleshooting

### Check Server Status
```bash
sudo systemctl status kea-dhcp4-server
```

### Validate Configuration
```bash
sudo kea-dhcp4 -t /etc/kea/kea-dhcp4.conf
```

### View Recent Logs
```bash
sudo tail -f /var/log/kea-dhcp4.log
```

### Restart Services
```bash
sudo systemctl restart kea-dhcp4-server
```

## Customization

To modify the DHCP configuration:

1. Edit `configurations/kea-dhcp4.conf`
2. Reload the configuration:
   ```bash
   vagrant reload --provision
   ```

Or manually copy the new configuration and restart:
```bash
sudo cp /vagrant/configurations/kea-dhcp4.conf /etc/kea/
sudo systemctl restart kea-dhcp4-server
```

## Security Considerations

- Firewall is configured to allow DHCP traffic (ports 67/UDP and 68/UDP)
- IP forwarding is enabled for relay functionality
- Promiscuous mode is enabled for network monitoring capabilities

## Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Test thoroughly
5. Submit a pull request

## License

This project is provided for educational and testing purposes. Please ensure compliance with your organization's network policies before deployment.

## Support

For issues or questions:
- Check the troubleshooting section above
- Review DHCP server logs
- Consult [Kea DHCP documentation](https://kea.readthedocs.io/)

---

**Note**: This setup is designed for laboratory and educational environments. For production use, additional security hardening and monitoring should be implemented.