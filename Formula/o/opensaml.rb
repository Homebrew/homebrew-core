class Opensaml < Formula
  desc "Library for Security Assertion Markup Language"
  homepage "https://wiki.shibboleth.net/confluence/display/OpenSAML/Home"
  url "https://shibboleth.net/downloads/c++-opensaml/3.3.2/opensaml-3.3.2.tar.bz2"
  sha256 "632a9cc9dea72479a3d8be539875457d12fb5ea2b63a3204272da3380eca5d1f"
  license "Apache-2.0"
  compatibility_version 1

  livecheck do
    url "https://shibboleth.net/downloads/c++-opensaml/latest/"
    regex(/href=.*?opensaml[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "ce0755f05604cdad00f3a9a7266dd59b8c83a3559fae0056fd25a7f1f1288a3b"
    sha256 cellar: :any, arm64_golden_gate: "e38be827d70f951133335f1bb681a9a479789ac1d1cb2b9c2a4e270b540cfddf"
    sha256 cellar: :any, arm64_tahoe:       "eae7d569a24303b04353ade874738b020a8fa509ef6f6e01d051c04147184222"
    sha256 cellar: :any, arm64_sequoia:     "82c6ee7696a9d408dba0ff2c92404ceb18feaaa59a24014c274e9b1e965f2d76"
    sha256 cellar: :any, arm64_linux:       "d7e7723fde4e707aee8108846a41768e1da31768afcc7d9b84d6d72d25745d41"
    sha256 cellar: :any, x86_64_linux:      "c59c72f4a75671434723517d8e183f4d30de66125e1907e582ff6d7e4241f26b"
  end

  depends_on "pkgconf" => :build
  depends_on "log4shib"
  depends_on "xerces-c"
  depends_on "xml-security-c"
  depends_on "xml-tooling-c"

  deny_network_access!

  def install
    ENV.cxx11

    system "./configure", *std_configure_args
    system "make", "install"

    inreplace lib/"pkgconfig/opensaml.pc", prefix, opt_prefix
  end

  test do
    assert_match "see documentation for usage", shell_output("#{bin}/samlsign 2>&1", 255)
  end
end
