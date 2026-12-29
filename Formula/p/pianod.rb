class Pianod < Formula
  desc "Pandora client with multiple control interfaces"
  homepage "https://deviousfish.com/pianod/"
  url "https://deviousfish.com/Downloads/pianod2/pianod2-425.tar.gz"
  sha256 "9d31efcc0b62649c473ca60462106ee76ab76fa4f070739972c95607f647a066"
  license "MIT"

  livecheck do
    url "https://deviousfish.com/Downloads/pianod2/"
    regex(/href=.*?pianod2[._-]v?(\d+(?:\.\d+)*)\.t/i)
  end

  bottle do
    manifest_sha256 "6802709c9eacc54906a45eab2fc76676f2c0cb008fc3d78b487d41c26218ba0c"
    sha256 arm64_golden_gate: "569087956bc33a63b2a0577315734c679534c39ea1e959b536dbf8e14488ad06"
    sha256 arm64_tahoe:       "17f7e59d68df5840098fbfaa12893fa2dae252363cb881da02a77b1ca3b06e3f"
    sha256 arm64_sequoia:     "47cd9800e3174d6b28a4561da26b9bbf07eb653af8de3b11adbbada1f209f3f4"
    sha256 arm64_linux:       "491ccd4aacdd44b180a225de193a0fd0b9dedd235012eb11ce71fd4fd2fa6305"
    sha256 x86_64_linux:      "bc4af7f6d5b1f51dd0c25d92da7425cfc4de388ea78e42abc348b96366fc9c8b"
  end

  depends_on "pkgconf" => :build
  depends_on "glib"
  depends_on "gnutls"
  depends_on "gstreamer"
  depends_on "taglib"

  uses_from_macos "curl"
  uses_from_macos "libxcrypt"

  on_macos do
    depends_on "gettext"
  end

  on_linux do
    depends_on "libbsd"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    system bin/"pianod", "-v"
  end
end
