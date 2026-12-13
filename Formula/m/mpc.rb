class Mpc < Formula
  desc "Command-line music player client for mpd"
  homepage "https://www.musicpd.org/clients/mpc/"
  url "https://www.musicpd.org/download/mpc/0/mpc-0.36.tar.xz"
  sha256 "5994b855611f1dcd40f91791a2c3e29214d77e5726bc57625eea4e68aa774c88"
  license "GPL-2.0-or-later"

  livecheck do
    url "https://www.musicpd.org/download/mpc/0/"
    regex(/href=.*?mpc[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "f1db5148d8ff7def11f028b3182e5e9e6153687ae0be874cb9d8945c597a9120"
    sha256 cellar: :any, arm64_golden_gate: "3ce77e9e25d9f88373138fcb82614773b080f521c40047cc207c566617348692"
    sha256 cellar: :any, arm64_tahoe:       "a5c0657d474228c0343666487da079349f1b039ca4be175c9dc1e4dd2202c86d"
    sha256 cellar: :any, arm64_sequoia:     "da519cad07ad3d2ae4cc4a0da23891a0e4ed87dc7daeccd6cdea7b5130129bab"
    sha256 cellar: :any, arm64_linux:       "5cfff43e0fb2ce27758fd0e476300ad5ec6eb9d1ae3534ea174818c95f4fc3a8"
    sha256 cellar: :any, x86_64_linux:      "02312127c3031585025fa9ba53cf6be407e4f441f4b202b2d02939bd25a99d88"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build
  depends_on "pkgconf" => :build
  depends_on "libmpdclient"

  deny_network_access!

  def install
    system "meson", "setup", "_build", *std_meson_args
    system "meson", "compile", "-C", "_build", "--verbose"
    system "meson", "install", "-C", "_build"

    bash_completion.install "contrib/mpc-completion.bash" => "mpc"
    rm share/"doc/mpc/contrib/mpc-completion.bash"
  end

  test do
    assert_match "query", shell_output("#{bin}/mpc list 2>&1", 1)
    assert_match "-F _mpc", shell_output("bash -c 'source #{bash_completion}/mpc && complete -p mpc'")
  end
end
