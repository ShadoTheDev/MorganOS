#!/usr/bin/env bash
# shellcheck disable=SC2034

iso_name="morganos"
iso_label="MORGANOS_$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y%m)"
iso_publisher="MorganOS Project <https://github.com/morganos-project/MorganOS>"
iso_application="MorganOS Live/Install Medium"
iso_version="$(date --date="@${SOURCE_DATE_EPOCH:-$(date +%s)}" +%Y.%m.%d)"
install_dir="arch"
buildmodes=('iso')
bootmodes=('bios.syslinux.mbr' 'bios.syslinux.eltorito'
           'uefi-ia32.systemd-boot.esp' 'uefi-x64.systemd-boot.esp'
           'uefi-ia32.systemd-boot.eltorito' 'uefi-x64.systemd-boot.eltorito')
arch="x86_64"
pacman_conf="pacman.conf"
airootfs_image_type="squashfs"
airootfs_image_tool_options=('-comp' 'xz' '-Xbcj' 'x86' '-b' '1M' '-Xdict-size' '1M')
bootstrap_tarball_compression=('zstd' '-c' '-T0' '--auto-threads=logical' '--long' '-19')
file_permissions=(
  ["/etc/shadow"]="0:0:0400"
  ["/etc/gshadow"]="0:0:0400"
  ["/etc/sudoers.d/wheel"]="0:0:0440"
  ["/root"]="0:0:0750"
  ["/home/morgan"]="1000:1000:0750"
  ["/home/morgan/Desktop/morganos-diagnostics.desktop"]="1000:1000:0755"
  ["/usr/share/morganos/apply-theme.sh"]="0:0:0755"
)
