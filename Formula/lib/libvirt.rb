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
    rebuild 1
    manifest_sha256 "fa3c145f8a0776fb22d57dd17c1e4ad271c6d2c97c0ac15ce97b87f37f5f7a2b"
    sha256 arm64_golden_gate: "d3383804bd643829f9151113ae436e00093293d116cd20335bfd42137ba94d8b"
    sha256 arm64_tahoe:       "d6dabd557713d61d540f71ba1d5cea7b8be53118cddd622d5dd827c1a7b0a84e"
    sha256 arm64_sequoia:     "156f2735408212b3f42ff991b12d923ba297fa8a76c97a6187711600be4ddea5"
    sha256 arm64_linux:       "70b6974112022894f03eeda75b6fa7ac9f2c070d303537f79c9a4288863d9693"
    sha256 x86_64_linux:      "51cc5d0599f283ad8ffbf92b318e5b8e0415cec111be54f2ddcaff38a761c0eb"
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
    depends_on "libblkid"
    depends_on "libnl"
    depends_on "libtirpc"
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
