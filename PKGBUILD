pkgname="sddm-theme-axos"
pkgver="5.2"
pkgrel="2"
pkgdesc="sddm theme for AxOS"
arch=("x86_64")
depends=("sddm" "sleex-ui-kit" "quickshell")

package(){
   mkdir -p ${pkgdir}/usr/share/sddm/themes/axos
   cp -r ${srcdir}/* ${pkgdir}/usr/share/sddm/themes/axos

   install -dm755 "${pkgdir}/usr/lib/tmpfiles.d"
   printf 'd /var/lib/axos-sddm 1777 root root -\n' > "${pkgdir}/usr/lib/tmpfiles.d/axos-sddm.conf"
}
