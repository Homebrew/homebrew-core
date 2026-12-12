class Darkice < Formula
  desc "Live audio streamer"
  homepage "http://www.darkice.org/"
  url "https://github.com/rafael2k/darkice/archive/refs/tags/v1.6.tar.gz"
  sha256 "52807d887d60646776110b63543d3845ebe9ed52d3eea44bed7c4bdd95b6575e"
  license "GPL-3.0-or-later"
  revision 4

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

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build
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

  # Support faac 2.0 API
  patch :p2 do
    url "https://github.com/rafael2k/darkice/commit/af8c0ad5904bf7bc97ec2d4dfb8f883397009c9d.patch?full_index=1"
    sha256 "c599afb642d374332d63220c80914d3e369400cda3b60068183460d1120fec35"
    directory "darkice/trunk"
    type :unofficial
    resolves "https://github.com/rafael2k/darkice/pull/216"
  end

  # Support faac 2.2 `faac_params_init` signature
  patch :p2 do
    url "https://github.com/rafael2k/darkice/commit/e4f1e83b6582cd4602b6387f02882d72490b7854.patch?full_index=1"
    sha256 "76b2b310d5052bff7902391e6676bf3e46f64dff3828773ca3f804bb6a99097d"
    directory "darkice/trunk"
    type :unofficial
    resolves "https://github.com/rafael2k/darkice/pull/216"
  end

  # Support faac 3 ABI (`faac_params` renames, whole-stream bit rate)
  patch :p2 do
    url "https://github.com/rafael2k/darkice/commit/65d7f14c05702d021f1f2e70d51ff5e2fec5454f.patch?full_index=1"
    sha256 "00e9e73ee41e9bc7cd17fb9d334728f2c25ee0ccaaaa24fc67cfcca5f030390c"
    directory "darkice/trunk"
    type :unofficial
    resolves "https://github.com/rafael2k/darkice/pull/219"
  end

  deny_network_access!

  def install
    # TODO: Remove when source is back to the release tarball
    cd "darkice/trunk" do
      system "autoreconf", "--install", "--force", "--verbose"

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
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/darkice -h", 1)
  end
end
