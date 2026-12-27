class BwmNg < Formula
  desc "Console-based live network and disk I/O bandwidth monitor"
  homepage "https://www.gropp.org/?id=projects&sub=bwm-ng"
  url "https://github.com/vgropp/bwm-ng/archive/refs/tags/v0.7.1.tar.gz"
  sha256 "ba2a3e997339f06fae51b3fd298b54cbdcb65aaf648a0ccc092a9978dc8c9e03"
  license "GPL-2.0-or-later"
  head "https://github.com/vgropp/bwm-ng.git", branch: "main"

  bottle do
    manifest_sha256 "7fe8b2531bf1a56b5ce35663c3e14acd2e696bfcbad197164bb10e6e15418062"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8ab7b11ff9c3667c3e7f5d00934258862a3e87f825b3d748b82f3570b0feadd0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ba5c5bf84c6a2e0b41113267905f508dc94d95e4e4751206687245dd1dab0ee1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "70d1c696f03a95c47b5f324e086ddbe1f607200d245ca97339ecd1c76c746f81"
    sha256 cellar: :any,                 arm64_linux:       "fd7abf923403e4fbce6500eff7196f1851eb0201ef2fb3e984823ae2deb64fb5"
    sha256 cellar: :any,                 x86_64_linux:      "08db21495c361c79ef3b1e74d89982f4db3a7c6a830e0ee4aad892802ad67daa"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build

  deny_network_access!

  def install
    ENV.append "CFLAGS", "-std=gnu89"

    system "./autogen.sh"
    system "./configure", "--disable-debug", "--disable-dependency-tracking",
                          "--prefix=#{prefix}"
    system "make", "install"
  end

  test do
    assert_match "<div class=\"bwm-ng-header\">", shell_output("#{bin}/bwm-ng -o html")
  end
end
