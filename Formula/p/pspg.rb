class Pspg < Formula
  desc "Unix pager optimized for psql"
  homepage "https://github.com/okbob/pspg"
  url "https://github.com/okbob/pspg/archive/refs/tags/5.9.2.tar.gz"
  sha256 "f86494dfef4f8d8961ea663a746d17dc3aed5fdf8cc79a566423d3b81a1ab857"
  license "BSD-2-Clause"
  head "https://github.com/okbob/pspg.git", branch: "master"

  bottle do
    manifest_sha256 "a106f7056679c4ced21e6f9af0d6239e728ef04005778b8d6f579519decd978e"
    sha256 cellar: :any, arm64_golden_gate: "6e38442ed6719f2da63bd4910ba22473633c1aece02e19c17b636feadbd9d1ff"
    sha256 cellar: :any, arm64_tahoe:       "2659cffde4a04e623e3ac330ad7f10c143ff60086c75f968c167bb5756ad0433"
    sha256 cellar: :any, arm64_sequoia:     "f80384dcaafe685ca0a0ea847755f24c5357251e9ad12df44d0fc66b5a6ddc5a"
    sha256 cellar: :any, arm64_linux:       "94e081093fa23a4932d09580eb8794076f06ffb5b29671d9bcaed02e1f02b839"
    sha256 cellar: :any, x86_64_linux:      "e2c65cfd7bb892354155e46cbf28e545d0673687e470d2b4ff7b62fd27c00c21"
  end

  depends_on "pkgconf" => :build
  depends_on "libpq"
  depends_on "ncurses"
  depends_on "readline"

  deny_network_access!

  def install
    system "./configure", "--disable-debug",
                          "--prefix=#{prefix}"
    system "make", "install"
  end

  def caveats
    <<~EOS
      Add the following line to your psql profile (e.g. ~/.psqlrc)
        \\setenv PAGER pspg
        \\pset border 2
        \\pset linestyle unicode
    EOS
  end

  test do
    assert_match "pspg-#{version}", shell_output("#{bin}/pspg --version")
  end
end
