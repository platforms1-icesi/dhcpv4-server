# -*- mode: ruby -*-
# vi: set ft=ruby :

Vagrant.configure("2") do |config|
  # DHCP Server Configuration
  config.vm.define "dhcp-server" do |server|
    # Base box Ubuntu 24.04 LTS
    server.vm.box = "ubuntu/jammy64"
    
    # Hostname
    server.vm.hostname = "dhcp-server"
    
    # Network Configuration
    # Private network to connect with relay/switch (where the server will be)
    server.vm.network "public_network", 
                      ip: "192.168.100.10", 
                      netmask: "255.255.255.0",
                      bridge: "Intel(R) Gigabit ET Dual Port Server Adapter"
    
    # VirtualBox Configuration
    server.vm.provider "virtualbox" do |vb|
      vb.name = "DHCP-Server-Icesi"
      vb.memory = "1024"
      vb.cpus = 1
      
      # Enable promiscuous mode to capture network traffic
      vb.customize ["modifyvm", :id, "--nicpromisc2", "allow-all"]
      vb.customize ["modifyvm", :id, "--nicpromisc3", "allow-all"]
    end
    
    # Provisioning Script
    server.vm.provision "shell", path: "scripts/provision_dhcp_server.sh"
  end
end