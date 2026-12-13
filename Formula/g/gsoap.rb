class Gsoap < Formula
  desc "SOAP stub and skeleton compiler for C and C++"
  homepage "https://www.genivia.com/products.html"
  url "https://downloads.sourceforge.net/project/gsoap2/gsoap_2.8.148.zip"
  sha256 "c3e1ff43df91f2d3915706fa6d756013010d854a751dc80f7f91719ee1e47526"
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
    manifest_sha256 "7988c5026f3c27b77b769525988a76fc001340ccc2501e0b46349accd26ab52e"
    sha256 arm64_golden_gate: "643650d58d07a01386de9ba345ac42a144646e44c193e6fe509cf74db4e01d5b"
    sha256 arm64_tahoe:       "7d0d6b42a0c3fe7b51f20eee7a28afc16129d2e1aaea5670294c77f9faad6672"
    sha256 arm64_sequoia:     "6677c69c548cb0db590b87f859e67ef6e06001764eb7ac5717d9dac2ed3f8919"
    sha256 arm64_linux:       "fec73ee47bb2da87acaf4647679645a9728c46a0a3182367598161152880cad8"
    sha256 x86_64_linux:      "e8ac0533b0a1f3f5f846dd718cba6796f65ceffd176258ee481d86440d710371"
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
