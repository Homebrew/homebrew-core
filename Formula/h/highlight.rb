class Highlight < Formula
  desc "Convert source code to formatted text with syntax highlighting"
  homepage "http://andre-simon.de/doku/highlight/en/highlight.php"
  url "https://gitlab.com/saalen/highlight/-/archive/v4.23/highlight-v4.23.tar.gz"
  sha256 "478c2c8768940731f2a9c7bb84d2358db15350e93c47ce8c2c2855fcc4f3b8a1"
  license "GPL-3.0-or-later"
  head "https://gitlab.com/saalen/highlight.git", branch: "master"

  livecheck do
    url "http://andre-simon.de/zip/download.php"
    regex(/href=.*?highlight[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "c7c2ba19bc076bc1837148c5105db85f4d82e3ce000898648ced3b21cbe18861"
    sha256 arm64_golden_gate: "9694befe6593c45d19afdd592569817c7c61de5d9677eecb86073be010322274"
    sha256 arm64_tahoe:       "d1320ebbe73329ff79aa331d2ccb88f8c339f4689ef5ee943d3560bafd10f1a5"
    sha256 arm64_sequoia:     "30c35cb81c46bb8c9508c354a006accb4f3fd25552e75e1ea08568e96568ffe5"
    sha256 arm64_linux:       "7be164987ddcdea1ea1a54b5cdd5263a211956dd06b7abecb450f1f0c91742da"
    sha256 x86_64_linux:      "abcbf1ccf2022000b130c73f618d2d4c2d6b6496f02020de9d5f0ce022a9900c"
  end

  depends_on "boost" => :build
  depends_on "pkgconf" => :build
  depends_on "lua"

  deny_network_access!

  def install
    conf_dir = etc/"highlight/" # highlight needs a final / for conf_dir
    system "make", "PREFIX=#{prefix}", "conf_dir=#{conf_dir}"
    system "make", "PREFIX=#{prefix}", "conf_dir=#{conf_dir}", "install"
  end

  test do
    system bin/"highlight", doc/"extras/highlight_pipe.php"
  end
end
