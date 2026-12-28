class Montage < Formula
  desc "Toolkit for assembling FITS images into custom mosaics"
  homepage "http://montage.ipac.caltech.edu"
  url "https://distfiles.macports.org/montage/Montage_v6.0.tar.gz"
  mirror "http://montage.ipac.caltech.edu/download/Montage_v6.0.tar.gz"
  sha256 "1f540a7389d30fcf9f8cd9897617cc68b19350fbcde97c4d1cdc5634de1992c6"
  license "BSD-3-Clause"
  revision 2
  head "https://github.com/Caltech-IPAC/Montage.git", branch: "main"

  livecheck do
    url "http://montage.ipac.caltech.edu/docs/download2.html"
    regex(/href=.*?Montage[._-]v?(\d+(?:\.\d+)+)\.t.*?/i)
  end

  bottle do
    manifest_sha256 "465e31080137b513d5aad4259bd21180425bb914f746c0a8c6ea1af0d5107fe9"
    sha256 cellar: :any, arm64_golden_gate: "9cb343b09545d5bcc518bf3c7617f109c02995a9ab9845a054fa4e2008aa24ab"
    sha256 cellar: :any, arm64_tahoe:       "4e10e08a6a091347d9e03099f67321b27353b8c8449ba49c139c0bd2b155c837"
    sha256 cellar: :any, arm64_sequoia:     "c8a3a23d7841322fcc9fdd1312b3b9331b0d4d5c266a578e2b8af02a09e2db1a"
    sha256 cellar: :any, arm64_linux:       "84763f6bddc8c2be6a971186aceb19919df24c30eba2d6dcf0b54bbf00796686"
    sha256 cellar: :any, x86_64_linux:      "b205d0c7758ead65bb64069c815788fa8933fba7c78b76da7005dc5deb9d57a1"
  end

  depends_on "cfitsio"
  depends_on "freetype"
  depends_on "jpeg-turbo"

  uses_from_macos "bzip2"

  on_linux do
    depends_on "libnsl"
  end

  conflicts_with "wdiff", because: "both install an `mdiff` executable"

  allow_network_access! :test

  def install
    # Work around multiple definition of `fstatus'. Remove in the next release.
    # Ref: https://github.com/Caltech-IPAC/Montage/commit/f5358e2152f301ecc44dd2d7fb33ee5daecc39f5
    makefiles = %w[lib/src/coord/Makefile Montage/Makefile.LINUX]
    inreplace makefiles, /^CC\s*=.*$/, "\\0 -fcommon" if OS.linux? && build.stable?

    # Avoid building bundled libraries
    libs = %w[bzip2 cfitsio freetype jpeg]
    rm_r buildpath.glob("lib/src/{#{libs.join(",")}}*")
    inreplace "lib/src/Makefile", /^[ \t]*\(cd (?:#{libs.join("|")}).*\)$/, ""
    inreplace "MontageLib/Makefile", %r{^.*/lib/src/(?:#{libs.join("|")}).*$\n}, ""
    inreplace "MontageLib/Viewer/Makefile.#{OS.kernel_name.upcase}",
              "-I../../lib/freetype/include/freetype2",
              "-I#{formula_opt_include("freetype")}/freetype2"

    ENV.deparallelize # Build requires targets to be built in specific order
    system "make"
    bin.install Dir["bin/m*"]
  end

  def caveats
    <<~EOS
      Montage is under the Caltech/JPL non-exclusive, non-commercial software
      licence agreement available at:
        http://montage.ipac.caltech.edu/docs/download.html
    EOS
  end

  test do
    system bin/"mHdr", "m31", "1", "template.hdr"
  end
end
