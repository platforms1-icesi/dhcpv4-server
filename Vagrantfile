# -*- mode: ruby -*-
# vi: set ft=ruby :

Vagrant.configure("2") do |config|
  # DHCP Server Configuration
  config.vm.define "dhcp-server" do |server|
    # Base box Ubuntu 24.04 LTS
    server.vm.box = "ubuntu/jammy64"
    
    # Hostname
    server.vm.hostname = "dhcp-server"
    
    server.vm.network "public_network", 
                      ip: "192.168.20.50", 
                      netmask: "255.255.255.0",
                      gateway: "192.168.20.1",
                      bridge: "Intel(R) Gigabit ET Dual Port Server Adapter"
    
    # VirtualBox Configuration
    server.vm.provider "virtualbox" do |vb|
      vb.name = "DHCP-Server-Plataformas"
      vb.memory = "1024"
      vb.cpus = 1
      
      # Enable promiscuous mode to allow DHCP relay
      vb.customize ["modifyvm", :id, "--nicpromisc2", "allow-all"]
    end
    
    # Provisioning Script
    server.vm.provision "shell", path: "scripts/provision_dhcp_server.sh"
  end
end