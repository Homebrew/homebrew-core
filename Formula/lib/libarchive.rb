class Libarchive < Formula
  desc "Multi-format archive and compression library"
  homepage "https://www.libarchive.org"
  url "https://www.libarchive.org/downloads/libarchive-3.8.12.tar.xz"
  sha256 "eee4c0cd98fd69ca77fa1d8aaca8fc5ecbb93551f3f577ab4fa81cee86faa950"
  license "BSD-2-Clause"
  compatibility_version 1

  livecheck do
    url :homepage
    regex(/href=.*?libarchive[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "7e8fa8d66d8915d22783e19496d51104b6bad7e37729e12ee035cd88c8c56cc4"
    sha256 cellar: :any, arm64_golden_gate: "69a4f22be2d029b37129a498a8495591d6f824a2d054cff916ca258b5958864a"
    sha256 cellar: :any, arm64_tahoe:       "379d4f53bf19690086713d4cf7d84c6efddcbe2e9ec8729d0aa1d8fe50f6cf25"
    sha256 cellar: :any, arm64_sequoia:     "59dd5c6f3b2a0db25c166150046d517b1c64ea8c7d46c7929a2f1b067ea6febb"
    sha256 cellar: :any, arm64_linux:       "a5377c114c58c0b639188ea5d2ff25f0495d938156b5d4aba96901e8242150c8"
    sha256 cellar: :any, x86_64_linux:      "a66c07e9d28cb955a1d91b1066ccd140202457f731dccf98fd0e61f2378b3485"
  end

  keg_only :provided_by_macos

  depends_on "libb2"
  depends_on "lz4"
  depends_on "xz"
  depends_on "zstd"

  uses_from_macos "bzip2"
  uses_from_macos "expat"

  on_linux do
    depends_on "acl"
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    args = [
      "--without-lzo2",    # Use lzop binary instead of lzo2 due to GPL
      "--without-nettle",  # xar hashing option but GPLv3
      "--without-xml2",    # xar hashing option but tricky dependencies
      "--without-openssl", # mtree hashing now possible without OpenSSL
      "--with-expat",      # best xar hashing option
    ]
    system "./configure", *args, *std_configure_args
    system "make", "install"

    # Avoid hardcoding Cellar paths in dependents.
    inreplace lib/"pkgconfig/libarchive.pc", prefix.to_s, opt_prefix.to_s

    return unless OS.mac?

    # Just as apple does it.
    ln_s bin/"bsdtar", bin/"tar"
    ln_s bin/"bsdcpio", bin/"cpio"
    ln_s man1/"bsdtar.1", man1/"tar.1"
    ln_s man1/"bsdcpio.1", man1/"cpio.1"
  end

  test do
    (testpath/"test").write("test")
    system bin/"bsdtar", "-czvf", "test.tar.gz", "test"
    assert_match "test", shell_output("#{bin}/bsdtar -xOzf test.tar.gz")
  end
end
