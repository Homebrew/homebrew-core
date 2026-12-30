class Libsepol < Formula
  desc "SELinux binary policy manipulation library"
  homepage "https://github.com/SELinuxProject/selinux"
  url "https://github.com/SELinuxProject/selinux/releases/download/v3.12.2/libsepol-3.12.2.tar.gz"
  sha256 "42c93c36dec41acd72061b4fe39671076e4388378af2ec50017065e9fefdfbce"
  license "LGPL-2.1-or-later"
  compatibility_version 1

  livecheck do
    url :stable
    regex(/^libsepol[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "fbb67553a46eb50e9e871174ffa8c7a444722b64f18a6b80c320f9d9614a77ea"
    sha256 cellar: :any, arm64_golden_gate: "6c266d3da4bef0fcab8604462f919f0a90b5cfb17da62c3f69d8223f51d0ee55"
    sha256 cellar: :any, arm64_tahoe:       "254931b332f64bbdfa4eac361101dca8595be262dedafbbce22b22a1f99f04dc"
    sha256 cellar: :any, arm64_sequoia:     "4c1694be722d52a9ac6081c56e808eb3c225d23e1e582684b3b3088c518b18b8"
    sha256 cellar: :any, arm64_linux:       "7df0e3daf097d15345ad863e145b0cafd908331ce41f8d11b1d04bd267cf5ca8"
    sha256 cellar: :any, x86_64_linux:      "466d33a2324bbdf08c7247062d3f098212436fee2cd18c3834e09e9afe7e829b"
  end

  uses_from_macos "flex" => :build
  uses_from_macos "libarchive" => :test

  on_macos do
    depends_on "coreutils" => :build # for GNU ln
    depends_on "zstd" => :test
  end

  resource "homebrew-example-policy", :test do
    url "https://web.archive.org/web/20250912032601/https://dl.fedoraproject.org/pub/fedora/linux/development/rawhide/Server/x86_64/os/Packages/s/selinux-policy-targeted-42.8-1.fc44.noarch.rpm"
    sha256 "f551899bec63f9496e4fda49db734a0dbd740c63537d3d4bf285cc5c742b8c2a"
  end

  deny_network_access!

  def install
    system "make", "install", "PREFIX=#{prefix}", "SHLIBDIR=#{lib}"
  end

  test do
    resource("homebrew-example-policy").stage testpath

    system "bsdtar", "-xf", "selinux-policy-targeted-42.8-1.fc44.noarch.rpm"
    policy = "etc/selinux/targeted/policy/policy.35"
    context = "system_u:object_r:httpd_sys_content_t:s0"
    output = shell_output("#{bin}/chkcon #{policy} #{context}")
    assert_equal "#{context} is valid\n", output
  end
end
