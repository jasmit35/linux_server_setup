# Linux Server Setup - User\'s Guide

## Hardware specific setup

### Raspberry Pi

Select an SD card to use.

Label it and add it to the document \~/Computing/Storage/SD Catalog.

Use the Raspberry Pi Imager software on enki to install the latest Raspberry OS onto the selected SD card. Select either the lite image or the full install which ever is more appropriate.


### Finish configuring the SD card

Mount the card in the PI then power it up.

Allow it to reboot a few times, eventually arriving at the login prompt.

Login with the account created in the previous step.

Run raspi-config to continue the configuration.

Note that the options sometimes change from release to release so use the following as GUIDELINES.


```
sudo raspi-config
8  Update raspi-config

1  S5 Boot to command line
1  S9 Firefox browser
    
3  I1 Enable ssh
3  I3 Enable VNC (olny destop install, not lite version)

5  L1 en_US.utf8
5  L2 US / Central
5  L4 US

6  A1 Expand the file system
6  A2 Enable predictable interface names
6  A12 VPU sleep mode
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

Check the IP to make sure it\'s correct.

```
ip a

```

### Upgrade the OS software to the current version

```
sudo apt update && sudo apt full-upgrade
```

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

#### Create a boot-able USB drive with Raspberry Pi OS

Use the Raspberry Pi Imager tool to write the OS image to your USB drive. Ensure the USB drive is connected to a USB 3 port on the Raspberry Pi 5 for optimal performance.


#### Boot from USB

Remove any microSD card from the Raspberry Pi 5. Connect the prepared USB drive and power on the device.

If configured correctly, the Raspberry Pi 5 should boot from the USB drive.


## Shared storage setup

### Ansible

I use Ansible playbooks to set up the storage. You need to create a host_vars file for the host so that Ansible knows the specifics for the server.

#### Host variables setup

The variables are stored in the inventory of the \"ansible\" application. Go there, select an existing servers data and copy it for the new server.

```bash
cd /Users/jeff/devl/computer_server_projects/linux_server_setup/ansible/inventory/host_vars
mkdir <server name>
cd <server name>
cp ../babyblue01/main.yaml . 

```

Edit the new main.yaml file to set the correct values for the new server.
Switch back to this project\'s ansible directory. Edit the file to set correct values for the Makefile.


```
cd /Users/jeff/devl/computer_server_projects/linux_server_setup/ansible
vi Makefile_env

```

Use the \"make\" option to create the storage.

```
make create_shared_storage
```


### Set up the encrypted storage

Follow my \"Secure Storage - System Guide\" to set it up.

### Setup NFS storage 

This section sets up NFS to the shared storage on Synology. I use two playbooks from the "Linux Server Setup" project to accomplish this.

```bash
cd /Users/jeff/devl/other_computer_projects/linux_server_setup/ansible
vi Makefile_env
make network_config
make nfs_client
```

## Virtual disk setup

## Caution! this will entirely erase a hard disk! You have been warned!

Use the 'lsblk' command to get the name for the new device. The save it in an environment variable for latter use.

```zsh
lsblk
.
sdb                      8:16   0  4.5T  0 disk
.
export JAS_NEW_DEVICE='/dev/sdb'
```

Create a new tempory volume label on the device:

```zsh
sudo parted ${JAS_NEW_DEVICE} mklabel gpt
```

Use pvcreate to tell the virtualization system (lvm2) about the new device. It should prompt you to delete any 'signitures' it finds on the device. Reply 'Y' to all of them.

```zsh
sudo pvcreate ${JAS_NEW_DEVICE} 
sudo pvs
```

Now add the physical device to a new volume group:

```zsh
export JAS_NEW_VOL_GRP='vg01'
sudo vgcreate ${JAS_NEW_VOL_GRP} ${JAS_NEW_DEVICE}
sudo pvs
sudo vgs
```

Create a logical volume using some but not all of the space in the new volume group. The remaing space can hold another logical volume, or the first one can be expanded latter.

```zsh
export JAS_NEW_LOGICAL_VOL=lv_postgres
export JAS_NEW_LV_SIZE=250G
sudo lvcreate -n ${JAS_NEW_LOGICAL_VOL} -L ${JAS_NEW_LV_SIZE} ${JAS_NEW_VOL_GRP}
```

Format the new logical volume with a file system. I prefer ext4 at this time.

```
sudo mkfs.ext4 /dev/${JAS_NEW_VOL_GRP}/${JAS_NEW_LOGICAL_VOL}
```

Create the mount point and mount the volume;

```
sudo mkdir -p /mnt/postgres
sudo mount /dev/${JAS_NEW_VOL_GRP}/${JAS_NEW_LOGICAL_VOL} /mnt/postgres
df -hT /mnt/postgres
```

Make the mount persistent by adding it to fstab. Use the path rather than the UUID since it is clearer and does not change.

```
sudo echo "/dev/${JAS_NEW_VOL_GRP}/${JAS_NEW_LOGICAL_VOL} /mnt/postgres ext4 defaults 0 0" >>/etc/fstab
cat /etc/fstab
```

#   ---   EOD   ---





