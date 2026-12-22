class Gcli < Formula
  desc "Portable Git(hub|lab|tea)/Forgejo/Bugzilla CLI tool"
  homepage "https://herrhotzenplotz.de/gcli/"
  url "https://github.com/herrhotzenplotz/gcli/archive/refs/tags/v2.14.1.tar.gz"
  sha256 "8fcf5f2850adba50e5fb40aaf9f7b8a4d7f25685f9021d0177e109a1c54cb957"
  license "BSD-2-Clause"
  head "https://github.com/herrhotzenplotz/gcli.git", branch: "trunk"

  bottle do
    manifest_sha256 "89bf0c7e263e2ee61ddd929e0949b320d84e920e0c1fcb0bcba73093ad88d1bd"
    sha256 cellar: :any, arm64_golden_gate: "053815b58929ff4b47770c8251a64ee00585f08e8a0d45b8e00711af8143761e"
    sha256 cellar: :any, arm64_tahoe:       "1af95e26f52e9d59ee8bfcc893f45e8a872010b195397f1dcb3be2ad29523924"
    sha256 cellar: :any, arm64_sequoia:     "0f291071ec6d81c8d4474e8bc0c1972510f32d09b9b4bd702a2ed14f67708b52"
    sha256 cellar: :any, arm64_linux:       "c41a0ec1b428277bd61050f1842a8d354d5d4e01e79561f2bb3dcd7f502b2845"
    sha256 cellar: :any, x86_64_linux:      "1b1ecf5c5411e53a9af8fbfc70579534b0e4546228c0baafc3db08d3069411bd"
  end

  depends_on "pkgconf" => :build
  depends_on "readline" => :build
  depends_on "lowdown"
  depends_on "openssl@4"

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build
  uses_from_macos "curl"
  uses_from_macos "libedit"

  allow_network_access! :test

  def install
    # Do not use `*std_configure_args`, `./configure` script throws errors if unknown flag is passed
    system "./configure", "--prefix=#{prefix}", "--release"
    system "make", "install"
  end

  test do
    assert_match "gcli: error: no account specified or no default account configured",
      shell_output("#{bin}/gcli -t gitlab repos 2>&1", 1)
    assert_match(/FORK\s+VISBLTY\s+DATE\s+FULLNAME/,
      shell_output("#{bin}/gcli -t gitlab repos -o herrhotzenplotz"))
  end
end
