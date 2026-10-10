# Linux Server Setup - User's Guide

## Hardware specific setup

### Raspberry Pi

Select an SD card to use.

Label it and add it to the document ~/Computing/Storage/SD Catalog.

Use the Raspberry Pi Imager software on enki to install the latest Raspberry OS onto the seleted SD card. Select either the lite image or the full install which ever is more approrate.


### Finish configuring the SD card

Mount the card in the PI then power it up.

Allow it to reboot a few times, eventually ariving at the login prompt.

Login with the account created in the previous step.

Run raspi-config to continue the configuration.

Note that the options sometimes change from release to release so use the following as GUIDELINES.


```
sudo raspi-config
8 -> Update raspi-config

1 -> S5 Boot to command line
1 -> S9 Firefox browser
    
3 -> I1 Enable ssh
3 -> I3 Enable VNC (olny destop install, not lite version)

5 -> L1 en_US.utf8
5 -> L2 US / Central
5 -> L4 US

6 -> A1 Expand the file system
6 -> A2 Enable predictable interface names
6 -> A12 VPU sleep mode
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

═ IPv6 CONFIGURATION <Disabled>

[X] Automatically connect
[X] Available to all users
```

Reboot to ensure we are still good.

Check the IP to make sure it's correct.

```
ip a

```

### Upgrade the OS software to the current version

```
sudo apt update && sudo apt full-upgrade
```

### Set up the encrypted storage

Follow my "SecureStorage - System Guide" to set it up.


### Boot from USB

Update the software.

```
sudo apt update
sudo apt upgrade
sudo apt full-upgrade
sudo rpi-update
sudo shutdown -r now
```

Configure the boot order.

```
sudo -E rpi-eeprom-config --edit
```

Set the boot order to prioritize USB. For example, use 0xf41 to try USB first, then SD card.

#### Create a bootable USB drive with Raspberry Pi OS

Use the Raspberry Pi Imager tool to write the OS image to your USB drive. Ensure the USB drive is connected to a USB 3 port on the Raspberry Pi 5 for optimal performance.

#### Enable maximum power to the USB.

Edit the file /boot/firmware/config.txt and add the following line.

```
usb_max_current_enable=1
```

#### Boot from USB

Remove any microSD card from the Raspberry Pi 5. Connect the prepared USB drive and power on the device.

If configured correctly, the Raspberry Pi 5 should boot from the USB drive.



``