class LinuxPam < Formula
  desc "Pluggable Authentication Modules for Linux"
  homepage "https://github.com/linux-pam/linux-pam"
  url "https://github.com/linux-pam/linux-pam/releases/download/v1.7.4/Linux-PAM-1.7.4.tar.xz"
  sha256 "c343f85891c6fbdd039599612a63144a4c6ebc1b74cad7cfd1e49315d67c0ab2"
  license any_of: ["BSD-3-Clause", "GPL-1.0-only"]
  compatibility_version 1
  head "https://github.com/linux-pam/linux-pam.git", branch: "master"

  bottle do
    manifest_sha256 "14cad233033fbbe429ade96c312737cc7f08973b8b74ff3a01e54602f5e90221"
    sha256 arm64_linux:  "2b092083ac1f799281c4c774b95e9d198490226d112009c4f715e8242cce1b8d"
    sha256 x86_64_linux: "42a4a5e0fa4f0c3e5a2ee90b2e4ff0ef6efecf76691eb9c48d8d7274359dc203"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "libnsl"
  depends_on "libtirpc"
  depends_on "libxcrypt"
  depends_on :linux

  deny_network_access!

  def install
    system "meson", "setup", "build", "--sysconfdir=#{etc}", "-Dvendordir=#{pkgshare}/security",
"-Dsecuredir=#{lib}/security", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    assert_match "Usage: #{sbin}/mkhomedir_helper <username>",
                 shell_output("#{sbin}/mkhomedir_helper 2>&1", 14)
  end
end
