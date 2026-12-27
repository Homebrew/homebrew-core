class Darkice < Formula
  desc "Live audio streamer"
  homepage "http://www.darkice.org/"
  url "https://github.com/rafael2k/darkice/releases/download/v1.8/darkice-1.8.tar.gz"
  sha256 "386ff6acceadfb338716a3239fbd6bcad510cd5db44dc730db2b012f0e6233d1"
  license "GPL-3.0-or-later"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "e325fa728f905e87bdcc7a6d9d70708398b7f39c697cfb0c3940ab76a75e50a2"
    sha256 cellar: :any, arm64_golden_gate: "a2f6c63f8135f54f2f31a92c0dcfc98db5be947f4638fa7c023c3bfef4483a17"
    sha256 cellar: :any, arm64_tahoe:       "ad9d89cb5900ea007e57d3e643f192c5b815292fe410489fd94d120750000817"
    sha256 cellar: :any, arm64_sequoia:     "e32e73e07b9923948f1f61f6aad08d9615fe9114864e71bea9333224288b2b85"
    sha256 cellar: :any, arm64_linux:       "a36764d5d30b4f075864e6dac6011d5da5b0e409744d7ae2104d8b4857e768be"
    sha256 cellar: :any, x86_64_linux:      "6f8e534b49ba57f9d0a393dbebf9f2f2c223c0c1c282e5393f8613a33fab3711"
  end

  depends_on "pkgconf" => :build

  depends_on "faac"
  depends_on "jack"
  depends_on "lame"
  depends_on "libogg"
  depends_on "libsamplerate"
  depends_on "libvorbis"
  depends_on "openssl@4"
  depends_on "two-lame"

  on_linux do
    depends_on "alsa-lib"
  end

  deny_network_access!

  def install
    system "./configure", "--sysconfdir=#{etc}",
                          "--with-lame-prefix=#{formula_opt_prefix("lame")}",
                          "--with-faac-prefix=#{formula_opt_prefix("faac")}",
                          "--without-fdkaac",
                          "--with-twolame",
                          "--with-jack",
                          "--with-vorbis",
                          "--with-samplerate",
                          "--without-opus",
                          *std_configure_args
    system "make", "install"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/darkice -h", 1)
  end
end
