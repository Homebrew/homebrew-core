class Recutils < Formula
  desc "Tools to work with human-editable, plain text data files"
  homepage "https://www.gnu.org/software/recutils/"
  url "https://ftpmirror.gnu.org/recutils/recutils-1.9.tar.gz"
  mirror "https://ftp.gnu.org/gnu/recutils/recutils-1.9.tar.gz"
  sha256 "6301592b0020c14b456757ef5d434d49f6027b8e5f3a499d13362f205c486e0e"
  license "GPL-3.0-or-later"

  bottle do
    rebuild 1
    manifest_sha256 "e7b144ba6138c713e57eed468d091bc7d17a447ce7aa54ba205f5b9f58f372bf"
    sha256 cellar: :any, arm64_golden_gate: "3fa012f616ffd044f68247e149d143f54497444e7ae24c2f08337d56c1b9850d"
    sha256 cellar: :any, arm64_tahoe:       "9781b706614300a962f85904927e648be871a7ae6ee39d422753fb09106d3efa"
    sha256 cellar: :any, arm64_sequoia:     "0be5d48369b7d7e74157d7c05b03b20898c6ec27a78e0f2583d5eed84c642f12"
    sha256               arm64_linux:       "2e49f0359f6dacdea6a1764f01c8c5e19d5ee6b0117fb679da7b1f6679660b6c"
    sha256               x86_64_linux:      "fa79e62a829a4b9b9f9ae0eff7819b5db7c20b1b9f6bb25c914c77c952493ffb"
  end

  on_linux do
    depends_on "libgcrypt"
  end

  # Fix -flat_namespace being used on Big Sur and later.
  patch do
    file "Patches/libtool/configure-big_sur.diff"
    type :unofficial
  end

  deny_network_access!

  def install
    # Fix compile with newer Clang. Remove in the next release.
    # Ref: http://git.savannah.gnu.org/cgit/recutils.git/commit/?id=e154822aeec19cb790f8618ee740875c048859e4
    ENV.append_to_cflags "-Wno-implicit-function-declaration" if DevelopmentTools.clang_build_version >= 1403

    system "./configure", "--datarootdir=#{elisp}",
                          "--disable-silent-rules",
                          *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.csv").write <<~CSV
      a,b,c
      1,2,3
    CSV
    system bin/"csv2rec", "test.csv"

    (testpath/"test.rec").write <<~EOS
      %rec: Book
      %mandatory: Title

      Title: GNU Emacs Manual
    EOS
    system bin/"recsel", "test.rec"
  end
end
