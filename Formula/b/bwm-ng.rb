class BwmNg < Formula
  desc "Console-based live network and disk I/O bandwidth monitor"
  homepage "https://www.gropp.org/?id=projects&sub=bwm-ng"
  url "https://github.com/vgropp/bwm-ng/archive/refs/tags/v0.7.1.tar.gz"
  sha256 "ba2a3e997339f06fae51b3fd298b54cbdcb65aaf648a0ccc092a9978dc8c9e03"
  license "GPL-2.0-or-later"
  head "https://github.com/vgropp/bwm-ng.git", branch: "main"

  bottle do
    manifest_sha256 "789af77a52626815ccb43d231746cdbe759e8f123802265868a713047763ef8d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6a87ab0c9eec51463ba3936da1cc3928c315bcb7b5895e9614cdc468e9abd499"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a73af01058be51b5a892b71a8aa71a559890627ec2c0e804967e8c846ff537fc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "1bb611bf5ddf82d14f73b00ba43aae7e17653bb7165fb7519f7f917d75786143"
    sha256 cellar: :any,                 arm64_linux:       "016434edcc08804ab64ad873021c82880a5466b181a7f513a633c4c15e6567b6"
    sha256 cellar: :any,                 x86_64_linux:      "34a251c6cedab2b1e7e3e3817519213a953b58d26056629341fb77a10beb8b70"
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
