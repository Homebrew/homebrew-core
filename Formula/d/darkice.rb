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
    manifest_sha256 "9114cad4d7b7e45d782a1f5c5ce0369655ef0f0277da2635d1c8701062e575cd"
    sha256 cellar: :any, arm64_golden_gate: "84627e82f8093800763fa2e162c74eff02dbf9282df242ede6280e655634a7e8"
    sha256 cellar: :any, arm64_tahoe:       "21f7b16cbf4fbca01acc9bd5e34effbe1b21efddaedaf1e3b67ec09d66139e44"
    sha256 cellar: :any, arm64_sequoia:     "f36aa6435e60cdc4019d0660b93e82dc50e2da4801d2b02b179cd3544d0109fe"
    sha256 cellar: :any, arm64_linux:       "15717d2f85ecdd823260e756a5c066ac7f6731e693ed2b8c464ab6f0e944e1d9"
    sha256 cellar: :any, x86_64_linux:      "6935aa704fb69dfda621d7f7368f0597a7a772e2fa4c6c642af8a5919f568007"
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
