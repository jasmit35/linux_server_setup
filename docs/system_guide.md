# Linux Server Setup - System User\'s Guide

$toc$

## Hardware specific setup

### Raspberry Pi

Select an SD card to use.

Label it and add it to the document \~/Computing/Storage/SD Catalog.

Use the Raspberry Pi Imager software on enki to install the latest Raspberry OS onto the seleted SD card. Select either the lite image or the full install which ever is more approrate.


### Finish configuring the SD card

Mount the card in the PI then power it up.

Allow it to reboot a few times, eventually ariving at the login prompt.

Login with the account created in the previous step.

Run raspi-config to continue the configuration.

Note that the options sometimes change from release to release so use the following as GUIDELINES.


```
sudo raspi-config
8 - Update raspi-config

1 - S5 Boot to command line
1 - S9 Firefox browser
    
3 - I1 Enable ssh
3 - I3 Enable VNC

5 - L1 EN_US.utf8
5 - L2 US / Central
5 - L4 US

6 - A1 Expand the file system
6 - A2 Enable predictable interface names
6 - A12 VPU sleep mode
```

Reboot to ensure all good.

## All Servers

### Change to the static IP address

```
sudo nmtui

Edit a connection
Wired Connection 1 - Edit


IPV4 Configuration <Manual>
Addresses <Add>
Addresses 192.168.1.11
Gateway 192.168.1.254
DNS Servers 8.8.8.8
            9.9.9.9
Search domains
   local
    
[X] Never use this network for default route
[ ] Ignore automatically obtained routes
[ ] Ignore automatically obtained DNS parameters
 
[x] Require IP v4 .......

- IPv6 CONFIGURATION <Disabled>

[X] Automatically connect
[X] Available to all users
```

Reboot to ensure we are still good.

Check the IP to make sure it's correct.

```
ip a

```

### Upgrade the OS software to the current version

On enki:

```
cd /Users/jeff/devl/other_computer_projects/ansible
make PLAYBOOK=apt_upgrade.yaml HOSTS=babyblue02, run-on-hosts
```

### Set up the encrypted storage

Follow my "SecureStorage - System Guide" to set it up.

### Setup NFS storage to Synology


## Appendix A - Bugs 

## Appendix B - New Features

### In progress

#### 2026.0.2 NFS Client
Add a new ansible role to set the server up with NFS access to Synology.



# New Features

## 26.0.1 Automate setup of NFS storage on Synology.






