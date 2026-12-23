class Darkice < Formula
  desc "Live audio streamer"
  homepage "http://www.darkice.org/"
  url "https://github.com/rafael2k/darkice/releases/download/v1.7/darkice-1.7.tar.gz"
  sha256 "d39265668a9b19d3a9f9942ad8be3990b4b39bc43b7090ebcbb6846a58d56e70"
  license "GPL-3.0-or-later"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "bfdd5ffa2a726f5b3d58e3db91b7979ed32472f9f19ad3ecd9eca6b97d040399"
    sha256 cellar: :any, arm64_golden_gate: "3e2ad7ac7851fe290c44dc0ddd56e5cc10fbe1b97a29cde85b9b524506624947"
    sha256 cellar: :any, arm64_tahoe:       "97caade664f97a8c060a7a73d77ff6dfa85b3ec238236057fd8ec181b8efebbf"
    sha256 cellar: :any, arm64_sequoia:     "0441a7852c8c5eee8c632d6e914951751bcd745200cc17c92ac0f7a5ded5d1fe"
    sha256 cellar: :any, arm64_linux:       "c6d36958c48b40c4a7fc12efa6e593208ad93866a0dd9940c1fa82125d4a8753"
    sha256 cellar: :any, x86_64_linux:      "483b6169faca771fb387d6d51afdd95428b20ee6b5ab89507c803976e54c5d4d"
  end

  depends_on "pkgconf" => :build

  depends_on "faac"
  depends_on "jack"
  depends_on "lame"
  depends_on "libogg"
  depends_on "libsamplerate"
  depends_on "libvorbis"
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
