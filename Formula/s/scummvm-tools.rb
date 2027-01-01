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
    manifest_sha256 "27f5c5072a7268a5b7cb74281d049624672af2a5fa82cf71058c871a53f6fc72"
    sha256 cellar: :any, arm64_golden_gate: "38fcb981eaca97bc1b0d4d57a7cbadf9fcc543c2471663eace7395989ab34738"
    sha256 cellar: :any, arm64_tahoe:       "429818093b5757d966018f88febc9585b4746a2591855e86ac52f230ceafe881"
    sha256 cellar: :any, arm64_sequoia:     "237efd3c9573e81cddff3dad51be982ff7a06a261dd511dc931f0f533911a311"
    sha256 cellar: :any, arm64_linux:       "e220ac4bfab7ba79ef526f297694b8a7dd643487e80cedc105cbee8a9e6965dd"
    sha256 cellar: :any, x86_64_linux:      "7f142d48291c1a5f02d4c5bddc7590603bba9a445b32ad16b4312efc3abb3843"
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
