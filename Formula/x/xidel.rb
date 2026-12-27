class Xidel < Formula
  desc "XPath/XQuery 3.0, JSONiq interpreter to extract data from HTML/XML/JSON"
  homepage "https://www.videlibri.de/xidel.html"
  url "https://github.com/benibela/xidel/releases/download/Xidel_0.9.8/xidel-0.9.8.src.tar.gz"
  sha256 "72b5b1a2fc44a0a61831e268c45bc6a6c28e3533b5445151bfbdeaf1562af39c"
  license "GPL-3.0-or-later"
  revision 2

  livecheck do
    url :stable
    regex(/^(?:Xidel[-_])?v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 2
    manifest_sha256 "d6f645a2f1339b033b25191c0a2a5b7a0a6e6996ee78917ea7b8a52ef34ecb0c"
    sha256 cellar: :any, arm64_golden_gate: "029f9419d1acc8764f8333a9b8b895516a5cec4ea60e946567a9e120fb12f818"
    sha256 cellar: :any, arm64_tahoe:       "029f9419d1acc8764f8333a9b8b895516a5cec4ea60e946567a9e120fb12f818"
    sha256 cellar: :any, arm64_sequoia:     "a7259ee840036877eaef62e7c671e3e5ee0b7c6573a4da8349ae992ceb9b4d5e"
    sha256 cellar: :any, arm64_linux:       "f86f3f315d5369a816aece18caf547bc94575f2793c770ff97628c113126cc65"
    sha256 cellar: :any, x86_64_linux:      "3ef112b61d3450d82ddb46b20ce9f760098e44d7dad09906e56162a887e55058"
  end

  head do
    url "https://github.com/benibela/xidel.git", branch: "master"

    # https://github.com/benibela/xidel/blob/master/.github/download-dependencies.sh
    resource "flre" do
      url "https://github.com/benibela/flre.git", branch: "master"
    end
    resource "internettools" do
      url "https://github.com/benibela/internettools.git", branch: "master"
    end
    resource "pasdblstrutils" do
      url "https://github.com/BeRo1985/pasdblstrutils.git", branch: "master"
    end
    resource "rcmdline" do
      url "https://github.com/benibela/rcmdline.git", branch: "master"
    end
    resource "synapse" do
      url "https://github.com/benibela/ararat-synapse.git", branch: "master"
    end
  end

  depends_on "fpc" => :build
  depends_on "openssl@4"

  deny_network_access!

  def install
    resources.each do |r|
      r.stage buildpath/"import"/r.name
    end

    # fpc 3.2.4 renamed `TStringHelper` to `TAnsiStringHelper`
    # PR ref: https://github.com/benibela/internettools/pull/35
    inreplace "components/pascal/data/bbutils.pas", "(TStringHelper)", "(TAnsiStringHelper)" if build.stable?
    cd "programs/internet/xidel" if build.stable?
    openssl_lib = sh_quote dep("openssl").opt_lib.to_s
    inreplace "build.sh", "$fpc ", "$fpc -k-rpath -k#{openssl_lib} "
    system "./build.sh"
    bin.install "xidel"
    man1.install "meta/xidel.1"
  end

  test do
    assert_equal "123\n", shell_output("#{bin}/xidel -e 123")
  end
end
