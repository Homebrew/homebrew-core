class Msktutil < Formula
  desc "Active Directory keytab management"
  homepage "https://github.com/msktutil/msktutil"
  url "https://github.com/msktutil/msktutil/releases/download/2.0.0/msktutil-2.0.0.tar.bz2"
  sha256 "1e1d036bc21598adb8bd22c2d1077ec63606dffeafc897f38dbbd482847ac494"
  license "GPL-2.0-or-later"
  revision 1

  bottle do
    manifest_sha256 "fae55c7ce3eb352ec091857c747f8db42a8e625bdf5d354bac4017a1838b8193"
    sha256 cellar: :any, arm64_golden_gate: "80495ccfd2b6edf8b2c43f4658a7d73cd08fc8613a1167aa8b7fe8d42a182f8f"
    sha256 cellar: :any, arm64_tahoe:       "17642f6a9f96fe218e3deb97603e43aae6833b3724349d4fe2560ce79004e0df"
    sha256 cellar: :any, arm64_sequoia:     "6d195a0aa271f626437e3e22d4946464b28cd7ec320a87eda2d01a1c04b4064c"
    sha256 cellar: :any, arm64_linux:       "e843d234695af1a1e0073346d353ce929b4dfa3d3f0b4166e46ee335bc60bc0f"
    sha256 cellar: :any, x86_64_linux:      "519e3bb2f73210321087726ed8cf62bc05ad5c350a442aa59e54d33294a139d1"
  end

  # macos builtin krb5 has `krb5-config reports unknown vendor Apple MITKerberosShim` error
  depends_on "krb5"

  uses_from_macos "cyrus-sasl"
  uses_from_macos "openldap"

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules",
                          "--mandir=#{man}",
                          *std_configure_args
    system "make", "install"
  end

  test do
    assert_match version.to_s, shell_output("#{sbin}/msktutil --version")
  end
end
