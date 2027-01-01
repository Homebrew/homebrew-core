class Advancecomp < Formula
  desc "Recompression utilities for .PNG, .MNG, .ZIP, and .GZ files"
  homepage "https://www.advancemame.it/comp-readme.html"
  url "https://github.com/amadvance/advancecomp/releases/download/v3.0/advancecomp-3.0.tar.gz"
  sha256 "b06c27c39ab1c0fc76cee9bea68eaf125d904a20acafcd47dd0be837ea43f89c"
  license "GPL-3.0-only"

  bottle do
    manifest_sha256 "bef838f28b0549d0cea181de36bac8c75024f843b777e2e851611297693c3c9c"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "4145c748ffbe39fd3953880d910ea1ac60458913e47627791833cc086c92c446"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3a7158751be806254f2271a2375e92257a51bcb647b03ee1b0e1b60811c75ec2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1a986d79338db9a5c6efb0a11b9bb2c6a04780f1c12a947f328e2fb935fe15c1"
    sha256 cellar: :any,                 arm64_linux:       "17884a0e22403c5df8da639d4bf91285cee5800ee73c719107c94a3974bbc078"
    sha256 cellar: :any,                 x86_64_linux:      "7b0f8ee2f668fafb8b472db1f6817d2be75c87cd355d67211056d744d2067b54"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build

  uses_from_macos "bzip2"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", "--enable-bzip2", "--mandir=#{man}", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"advdef", "--version"

    cp test_fixtures("test.png"), "test.png"
    system bin/"advpng", "--recompress", "--shrink-fast", "test.png"

    version_string = shell_output("#{bin}/advpng --version")
    assert_includes version_string, "advancecomp v#{version}"
  end
end
