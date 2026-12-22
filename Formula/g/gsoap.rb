class Gsoap < Formula
  desc "SOAP stub and skeleton compiler for C and C++"
  homepage "https://www.genivia.com/products.html"
  url "https://downloads.sourceforge.net/project/gsoap2/gsoap_2.8.149.zip"
  sha256 "72ed7d98d0b61a8e64705115cbe4da26d1a2d5358cc65b68f7d9ca40fb88bf0f"
  # Parts of the software are alternatively licensed under gSOAP-1.3b, but this
  # license is considered non-free by Debian and Fedora due to section 3.2:
  #
  # 3.2. Availability of Source Code.
  # Any Modification created by You will be provided to the Initial Developer in
  # Source Code form and are subject to the terms of the License.
  #
  # Ref: https://salsa.debian.org/ellert/gsoap/-/blob/master/debian/copyright#L7-26
  license "GPL-2.0-or-later" => { with: "openvpn-openssl-exception" }

  livecheck do
    url :stable
    regex(%r{url=.*?/gsoap[._-]v?(\d+(?:\.\d+)+)\.zip}i)
  end

  bottle do
    manifest_sha256 "b15f399b02f6157a92192fae8c8c46555c8b255c072b3696d748bd65ec549897"
    sha256 arm64_golden_gate: "e5ad9c07f9955742f35742bca9d40a44ab05407418e544f681082a453943f83d"
    sha256 arm64_tahoe:       "d20635859ea18431a68ae878acd2e43080783eb6a86b0183433a15f463c08ab7"
    sha256 arm64_sequoia:     "32441ad519cb5879128953f2f8231b0d5471bf4787a3769c307626304cfe48c3"
    sha256 arm64_linux:       "40a1963eeeb242aa7b060c82aecf23d3c115c2bca8b22d33f162efd9219a1b40"
    sha256 x86_64_linux:      "41b538df9a0a72c70d6e4a0cc0f3cad0ea36f63d39d1dd63af1c52e44778b2d1"
  end

  depends_on "autoconf" => :build
  depends_on "openssl@4"

  uses_from_macos "bison" => :build
  uses_from_macos "flex" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  allow_network_access! :test

  def install
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make"
    system "make", "install"
  end

  test do
    system bin/"wsdl2h", "-o", "calc.h", "https://www.genivia.com/calc.wsdl"
    system bin/"soapcpp2", "calc.h"
    assert_path_exists testpath/"calc.add.req.xml"
  end
end
