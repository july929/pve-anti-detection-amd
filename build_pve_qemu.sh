#!/bin/bash
apt-get install -y libacl1-dev libaio-dev libattr1-dev libcap-ng-dev libcurl4-gnutls-dev libepoxy-dev libfdt-dev libgbm-dev libgnutls28-dev libiscsi-dev libjpeg-dev libnuma-dev libpci-dev libpixman-1-dev libproxmox-backup-qemu0-dev librbd-dev libsdl1.2-dev libseccomp-dev libslirp-dev libspice-protocol-dev libspice-server-dev libsystemd-dev liburing-dev libusb-1.0-0-dev libusbredirparser-dev libvirglrenderer-dev meson patch python3-sphinx python3-sphinx-rtd-theme quilt xfslibs-dev
ls
df -h
git clone git://git.proxmox.com/git/pve-qemu.git
cd pve-qemu
# pve9 11.1.1-1
git reset --hard fa71af3c796c51f68679fa835eeeff2e7094e5e5
# pve9 11.0.0-4
#git reset --hard f72b7ffaa3d401e09dd03fdea968d6b23c339555
sudo apt install devscripts -y
yes | mk-build-deps --install
git submodule update --init --recursive
#cp ../ACPI-SMBIOS.patch qemu/
#cd qemu
#patch -p1 < ACPI-SMBIOS.patch
#cd ..
cp ../sedPatch-pve-qemu-kvm11-anti-dection-amd.sh qemu/
cd qemu
meson subprojects download
chmod +x sedPatch-pve-qemu-kvm11-anti-dection-amd.sh
bash sedPatch-pve-qemu-kvm11-anti-dection-amd.sh
# 在现有品牌替换之后叠加 ACPI/PCI 身份修正（QEMU 11.1.1）。
# 补丁会清理 VMAware 2.8.x 的 DRAC/PNP0A06/PRTP/PRTA/IQST/HPET/_S5 等
# ACPI 指纹，并把 Red Hat/QEMU PCI ID 和 ICH9 北桥厂商改为 AMD 风格。
patch -p1 < ../../qemu-acpi-pci-hardening.patch || {
    echo "qemu-acpi-pci-hardening.patch 应用失败；请确认 pve-qemu 的 qemu 子模块仍为 11.1.1" >&2
    exit 1
}
cp ../../smbios.h include/hw/firmware/smbios.h
cp ../../smbios.c hw/smbios/smbios.c
cp ../../bootsplash.jpg pc-bios/bootsplash.jpg # modify seabios bootsplash.jpg
sed -i "s/vgabios.bin/vgabios.bin',\n\t'bootsplash.jpg/g" pc-bios/meson.build # modify seabios bootsplash.jpg
sed -i 's/current_machine->boot_config.splash;/"\/usr\/share\/kvm\/bootsplash.jpg";/g' hw/nvram/fw_cfg.c # modify seabios bootsplash.jpg
sed -i 's/!object_dynamic_cast/object_dynamic_cast/g' hw/vfio/igd.c
git diff --submodule=diff > qemu-autoGenPatch.patch
cp qemu-autoGenPatch.patch ../
cd ..
make clean
make
cd qemu/
git checkout .
cd ..
