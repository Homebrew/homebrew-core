class Gambit < Formula
  desc "Software tools for game theory"
  homepage "https://www.gambit-project.org/"
  url "https://github.com/gambitproject/gambit/releases/download/v16.7.0/gambit-16.7.0.tar.gz"
  sha256 "35a2d7df4f8181cb216ce9a2b10ca820724768d8c69787a608a4a2725a745278"
  license all_of: ["GPL-2.0-or-later", "Zlib"]
  revision 2

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "cb7b00294564a5fc29a84c675fc7ef9c2349edbf35a89c74433e712394b702a3"
    sha256 cellar: :any, arm64_golden_gate: "328cf0fca238abb6531e64d4469c556b906e6ae4898d79db540d7909e20c597a"
    sha256 cellar: :any, arm64_tahoe:       "b7f4f23a9caf98011d4c5b35e962505b8126a8cd5a974ff7b04d53003203e379"
    sha256 cellar: :any, arm64_sequoia:     "338422417725ed37d2153a304b1d80eb3de7a969182c8326f0cc31ece13a7851"
    sha256 cellar: :any, arm64_linux:       "87d33d2b3bed2e2abf44e9caf0d8957b60899a9a2153a23238cd3e1e52407e1b"
    sha256 cellar: :any, x86_64_linux:      "910b32c3e094afd2503e9afe13429172fa3d8f9946b8b0447f02f2ebc32b9e40"
  end

  depends_on "wxwidgets"

  deny_network_access!

  def wxwidgets = dep("wxwidgets").to_formula

  def install
    wx_config = wxwidgets.opt_bin/"wx-config-#{wxwidgets.version.major_minor}"
    system "./configure", "--disable-silent-rules",
                          "--with-wx-config=#{wx_config}",
                          *std_configure_args
    system "make", "install"

    # Sanitise references to Homebrew shims
    rm Dir["contrib/**/Makefile*"]
    pkgshare.install "contrib"
  end

  test do
    system bin/"gambit-enumpure", pkgshare/"contrib/games/e04.efg"
    system bin/"gambit-enummixed", pkgshare/"contrib/games/e04.nfg"
    system bin/"gambit-gnm", pkgshare/"contrib/games/e04.nfg"
    system bin/"gambit-ipa", pkgshare/"contrib/games/e04.nfg"
    system bin/"gambit-lcp", pkgshare/"contrib/games/e04.efg"
    system bin/"gambit-lp", pkgshare/"contrib/games/2x2const.nfg"
    system bin/"gambit-liap", pkgshare/"contrib/games/e04.nfg"
    system bin/"gambit-simpdiv", pkgshare/"contrib/games/e04.nfg"
    system bin/"gambit-logit", pkgshare/"contrib/games/e04.efg"
    system bin/"gambit-convert", "-O", "html", pkgshare/"contrib/games/2x2.nfg"
  end
end
