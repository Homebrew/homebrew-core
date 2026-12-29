class Libvirt < Formula
  desc "C virtualization API"
  homepage "https://libvirt.org/"
  url "https://download.libvirt.org/libvirt-12.10.0.tar.xz"
  sha256 "1971a88810afa93f9b82699e6c4a948664edef5aa91b19f1ffacb98b7093c588"
  license all_of: ["LGPL-2.1-or-later", "GPL-2.0-or-later"]
  compatibility_version 1
  head "https://gitlab.com/libvirt/libvirt.git", branch: "master"

  livecheck do
    url "https://download.libvirt.org"
    regex(/href=.*?libvirt[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "f37fcefdf859778e94796255758175d0c3b1732bfbbe9595b3e90c78b5d5ee10"
    sha256 arm64_golden_gate: "3b3beb9d52e9c881e2c46fd8c926be742b9d1c8c18b9b3b181616c6ec52a691c"
    sha256 arm64_tahoe:       "0c5daa608d6c878ef9806822a814483e456b0e99500d0594a45f568ea07ae8bb"
    sha256 arm64_sequoia:     "3d8ec21506618e6d7006e95655b1205aed199a5c0116e2951ec8c741fd69b4e9"
    sha256 arm64_linux:       "24b6a241d7b182742c17c5fbe76205d30be25c846effccfcf3e7e2101008ece8"
    sha256 x86_64_linux:      "7f3349157bbbd2ac726072d54e61d1b73c6eeb41c5942948d1e9bba3eef97887"
  end

  depends_on "docutils" => :build
  depends_on "gettext" => :build
  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build

  depends_on "cyrus-sasl"
  depends_on "glib"
  depends_on "gnutls"
  depends_on "json-c"
  depends_on "libiscsi"
  depends_on "libssh2"
  depends_on "readline" # Possible opportunistic linkage. TODO: Check if this can be removed.

  uses_from_macos "libxslt" => :build
  uses_from_macos "perl" => :build
  uses_from_macos "curl"
  uses_from_macos "libxml2"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "acl"
    depends_on "libnl"
    depends_on "libtirpc"
    depends_on "util-linux" # for libblkid
  end

  deny_network_access!

  def install
    args = %W[
      --localstatedir=#{var}
      --mandir=#{man}
      --sysconfdir=#{etc}
      -Ddriver_esx=enabled
      -Ddriver_qemu=enabled
      -Ddriver_network=enabled
      -Dinit_script=none
      -Dqemu_datadir=#{Formula["qemu"].opt_pkgshare}
      -Drunstatedir=#{var}/run
      -Dsasl=enabled
    ]
    system "meson", "setup", "build", *args, *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  service do
    run [opt_sbin/"libvirtd", "-f", etc/"libvirt/libvirtd.conf"]
    keep_alive true
    environment_variables PATH: HOMEBREW_PREFIX/"bin"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/virsh -v")
  end
end
