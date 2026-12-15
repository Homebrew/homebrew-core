class ScummvmTools < Formula
  desc "Collection of tools for ScummVM"
  homepage "https://www.scummvm.org/"
  url "https://downloads.scummvm.org/frs/scummvm-tools/2.9.0/scummvm-tools-2.9.0.tar.xz"
  sha256 "1b4bbd7a7ccf4584bfc2c0142b7c1b4e5db97c39d8d214757c72d50e0905b71d"
  license "GPL-3.0-or-later"
  revision 12
  head "https://github.com/scummvm/scummvm-tools.git", branch: "master"

  livecheck do
    url "https://www.scummvm.org/downloads/"
    regex(/href=.*?scummvm-tools[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "66c9db2eb41d13af4e9627b5a20734740d182d687d3f613c4cb9c92279c3ff0a"
    sha256 cellar: :any, arm64_golden_gate: "998b5331b64485e40b2f92ca9a6a156179572f2df13ee28679439e419e437e99"
    sha256 cellar: :any, arm64_tahoe:       "8bdee5ce284a78f3a7191b19b3b50a8e2dda3f19f7325e71a0d1c910dd8a3771"
    sha256 cellar: :any, arm64_sequoia:     "178495baaf61c9cefa64cb9ee4d96a6096b335558b5b61902b1e8abc8b657450"
    sha256 cellar: :any, arm64_linux:       "e76f4ed4b0bc38513ad9a3b8f8b6bc5982773c08cdd11b46bb525f31f85d8a15"
    sha256 cellar: :any, x86_64_linux:      "6cba0154e97d266a30b14af935a0841d38de82c124ba16216fb4eabb12386b43"
  end

  depends_on "boost"
  depends_on "flac"
  depends_on "freetype"
  depends_on "libogg"
  depends_on "libpng"
  depends_on "libvorbis"
  depends_on "mad"
  depends_on "wxwidgets"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    # configure will happily carry on even if it can't find wxwidgets,
    # so let's make sure the install method keeps working even when
    # the wxwidgets dependency version changes
    wxwidgets = dep("wxwidgets").to_formula
    wxconfig = "wx-config-#{wxwidgets.version.major_minor}"

    inreplace "configure" do |s|
      # The configure script needs a little help finding our wx-config
      s.gsub!(/^_wxconfig=wx-config$/, "_wxconfig=#{wxconfig}")
      # Building with brew Boost (since 1.93.0) needs newer C++ standard
      s.gsub! "-std=c++11", "-std=c++14"
    end

    system "./configure", "--enable-verbose-build", *std_configure_args
    system "make", "install"
  end

  test do
    assert_match <<~EOS, shell_output("#{bin}/scummvm-tools-cli --list")
      All available tools:
      \tcompress_agos:	Compresses Simon the Sorcerer and Feeble Files data files.
      \tcompress_gob:	Compresses Gobliiins! data files.
      \tcompress_kyra:	Used to compress Legend of Kyrandia games.
      \tcompress_queen:	Used to compress Flight of the Amazon Queen data files.
    EOS

    assert_match version.to_s, shell_output("#{bin}/scummvm-tools-cli --version")
  end
end
