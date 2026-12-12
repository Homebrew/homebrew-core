class Chawan < Formula
  desc "TUI web browser with CSS, inline image and JavaScript support"
  homepage "https://sr.ht/~bptato/chawan/"
  url "https://git.sr.ht/~bptato/chawan/archive/v0.5.4.tar.gz"
  sha256 "2be3e06668664e981569c22167543e61cd6ed1a3b114dbcbda6679020eb82ef9"
  license "Unlicense"
  head "https://git.sr.ht/~bptato/chawan", branch: "master"

  bottle do
    manifest_sha256 "52001f26477ac4d3e5db5608b6076cfc99bc378edc18e195b2c8c6ec92bd2481"
    sha256 cellar: :any, arm64_golden_gate: "351bbd422250cf400bb738661f063ab5a84698e512a7b7d0eb05a666949f77b6"
    sha256 cellar: :any, arm64_tahoe:       "ad5c97abdea697bffbe7c1aeb15d2d680492282a55869b12c7a22e5fc46b33d1"
    sha256 cellar: :any, arm64_sequoia:     "dee69498a13c662481a1bcc58b091fe587faf1a0e198a03a374e0de27e8cc378"
    sha256 cellar: :any, arm64_linux:       "d7f92dd16a1fa6eafbd5f8f3baea0645b6c0d8b8e5c9deccce0fc8ad4db30076"
    sha256 cellar: :any, x86_64_linux:      "efa0cea56be7f616ddc15b7d72d2073d7e9e288988b021b5cfbb7866128a4f29"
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
