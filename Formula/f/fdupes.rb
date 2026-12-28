class Fdupes < Formula
  desc "Identify or delete duplicate files"
  homepage "https://github.com/adrianlopezroche/fdupes"
  url "https://github.com/adrianlopezroche/fdupes/releases/download/v2.5.2/fdupes-2.5.2.tar.gz"
  sha256 "6348b11315381125360a8b9d212926de696142066bd1ddd3fd88cd080d13a18f"
  license "MIT"
  version_scheme 1

  bottle do
    manifest_sha256 "e5593abbdde2f0d4a5c96a7bc878895499bfae8f0121d022322c74c6471cb3ae"
    sha256 cellar: :any, arm64_golden_gate: "b23b172e03a296d36add962942be4edf290f1160c31da2762b77ada306883681"
    sha256 cellar: :any, arm64_tahoe:       "6465dab44a30390f4cbe5be9f45c219412e582eb0a69f3ec241768f549a88af4"
    sha256 cellar: :any, arm64_sequoia:     "46760b34c2ddc90c541a3a9fcb1e04bd57cb179682ea3884fd3d58241fc015b3"
    sha256 cellar: :any, arm64_linux:       "e4e878281dd765aca34f50fe8d4d190cc9ff00590670fb940b0de27725318252"
    sha256 cellar: :any, x86_64_linux:      "fc8e5b39829ea4af746370136fd67f7472ec212d24c44be6238664695d7e710c"
  end

  depends_on "pcre2"

  uses_from_macos "ncurses"
  uses_from_macos "sqlite"

  deny_network_access!

  def install
    system "./configure", *std_configure_args.reject { |s| s["--disable-debug"] }
    system "make"
    system "make", "install"
  end

  test do
    touch "a"
    touch "b"

    dupes = shell_output("#{bin}/fdupes .").strip.split("\n").sort
    assert_equal ["./a", "./b"], dupes
  end
end
