class Chawan < Formula
  desc "TUI web browser with CSS, inline image and JavaScript support"
  homepage "https://sr.ht/~bptato/chawan/"
  url "https://git.sr.ht/~bptato/chawan/archive/v0.5.5.tar.gz"
  sha256 "a253dd63ca00868e3a8def8c94c78567844ada8bc55d6968a99571e3c7e5c27a"
  license "Unlicense"
  head "https://git.sr.ht/~bptato/chawan", branch: "master"

  bottle do
    manifest_sha256 "2d7c7579d0cac087fc803da72dccdf0e52c115a90ec4c7e06a6ccd2b9f25ad45"
    sha256 cellar: :any, arm64_golden_gate: "786f4cb6e7b7be05c27037097538847de4f880b75515820bc018e1da9d6bc232"
    sha256 cellar: :any, arm64_tahoe:       "c7d07a5a243e8a2aa34276cf7d20dcd959f834c3de84d441889638e5be5cd7ac"
    sha256 cellar: :any, arm64_sequoia:     "c300c99fab96644b67fb03e16f0020c9564a2946cc83d971a7a84a753f49b74b"
    sha256 cellar: :any, arm64_linux:       "23ff9058db50108e265dfa4dfe54df4c37e445aacf6feb2a63172e97a515c16a"
    sha256 cellar: :any, x86_64_linux:      "856207804754aa34b45e13a237c9bb5ae31934e2d2f023ca1f15d84e3c5f12cd"
  end

  depends_on "nim" => :build
  depends_on "pkgconf" => :build

  depends_on "brotli"
  depends_on "libssh2"
  depends_on "openssl@4"

  uses_from_macos "curl"
  uses_from_macos "ncurses"

  deny_network_access!

  def install
    system "make"
    system "make", "install", "PREFIX=#{prefix}"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/cha --version")

    (testpath/"index.html").write("<h1>Hello, Homebrew!</h1>")
    assert_equal "Hello, Homebrew!", shell_output("#{bin}/cha --dump #{testpath}/index.html").strip
  end
end
