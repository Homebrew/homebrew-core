class Mpdas < Formula
  desc "C++ client to submit tracks to audioscrobbler"
  homepage "https://www.50hz.ws/mpdas/"
  url "https://www.50hz.ws/mpdas/mpdas-0.4.5.tar.gz"
  sha256 "c9103d7b897e76cd11a669e1c062d74cb73574efc7ba87de3b04304464e8a9ca"
  license "BSD-3-Clause"
  head "https://github.com/hrkfdn/mpdas.git", branch: "master"

  livecheck do
    url :homepage
    regex(/href=.*?mpdas[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "7630e4e5dce728fd6dbd2f5b2016a6f550a17201e4586a5a6ec93174d93f56b4"
    sha256 arm64_golden_gate: "5fae906f7ed849255844347dd4b6a141703ed2166ff8d0b779cf5a653caec093"
    sha256 arm64_tahoe:       "42aa6fe164c3cd7c89bff4e7cbbe3b6488a6588067997a33b05b8e8b2f3673dc"
    sha256 arm64_sequoia:     "df5684e5298c02319fea93f70ecad6210c12b66bd1ca2686ec9758dcbeeba20d"
    sha256 arm64_sonoma:      "432d575a1263ee85112c5c4c9d20781507ee5c95245d3978f686ca272df74adc"
    sha256 arm64_ventura:     "a33d1f587e538bbc81db4d3bf60dc7c37c82ee462400c6051785e4338f1c46e1"
    sha256 arm64_monterey:    "89b5e45abcb88c8df236dea703162ed9d7f372c0872c3af23630c56e18e31c8e"
    sha256 arm64_big_sur:     "a7fd32d05844b78fb8eede1ff4a1285e531250919e296166f0eb74d6a9f0cd39"
    sha256 sonoma:            "3c7355b55c373345b08f0fae9382e5800903a8380dc9f2b0a59b98af3013a311"
    sha256 ventura:           "559fcd0228ecbdcca8fd8147e611c05d6e71e071823090e669da2985140bbf5b"
    sha256 monterey:          "25dd98ffb770fa018112f3014ae2574ab346b2d54d542b4feab516f264f30ced"
    sha256 big_sur:           "1f41b8a297270de980e814104f1a74d9437777caa9443686fb251cac6625494b"
    sha256 arm64_linux:       "c0b4ba425325dd627b3b62d9c90d7d10a6b5edf54414b4a56bcd1fe5b752d215"
    sha256 x86_64_linux:      "863be659b7b2e9ee5e61c73d284d0a753430f438fbf1225efcee4120850883d2"
  end

  depends_on "pkgconf" => :build
  depends_on "libmpdclient"

  uses_from_macos "curl"

  deny_network_access!

  def install
    system "make", "PREFIX=#{prefix}", "MANPREFIX=#{man1}", "CONFIG=#{etc}", "install"
    etc.install "mpdasrc.example"
  end

  service do
    run opt_bin/"mpdas"
    keep_alive true
    working_dir HOMEBREW_PREFIX
  end

  test do
    system bin/"mpdas", "-v"
  end
end
