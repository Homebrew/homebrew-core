class Lmdb < Formula
  desc "Lightning memory-mapped database: key-value data store"
  homepage "https://www.symas.com/lmdb.php"
  url "https://git.openldap.org/openldap/openldap/-/archive/LMDB_1.0.4/openldap-LMDB_1.0.4.tar.bz2"
  mirror "https://ftp2.osuosl.org/pub/blfs/conglomeration/LMDB/openldap-LMDB_1.0.4.tar.bz2"
  sha256 "844c2417d258d4a525fa8072631e597366d819427d4f4a3ba949cba0b908fc3e"
  license "OLDAP-2.8"
  version_scheme 1
  compatibility_version 1
  head "https://git.openldap.org/openldap/openldap.git", branch: "mdb.master"

  livecheck do
    url :stable
    regex(/^LMDB[._-]v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "785250ca626ee26a096dfef60e14bea12d0f7d1c7595d6fd9f53f8c6d5cae19c"
    sha256 cellar: :any, arm64_golden_gate: "ad0ca4903beec482644cd667eecc75f4bdd509a45093f49631856c28c7fa3a65"
    sha256 cellar: :any, arm64_tahoe:       "3cdc7105a482e91ca92549fef002c40a021afe6c60e4f09414ad3f64fc0430c9"
    sha256 cellar: :any, arm64_sequoia:     "4878a8057e2ec8d74aaad8b82a90e5caab03db9cd308c60af1601814b26d71fc"
    sha256 cellar: :any, arm64_linux:       "ec2ba68b9d96b3c0e257b222ef2ff0c4b575b08af919d947745aff2801d1b3c1"
    sha256 cellar: :any, x86_64_linux:      "3e757a532201c260b340692d720658395aa0193f11fb78ddebbf0cb88696704f"
  end

  depends_on "pkgconf" => :test

  deny_network_access!

  def install
    cd "libraries/liblmdb" do
      args = []
      if OS.mac?
        args << "SOEXT=.dylib"
        # Apple's ld has no -soname; upstream suggests this alternative in the Makefile
        args << "VERSION_OPT=-Wl,-compatibility_version,$(LIBVER) -Wl,-current_version,$(VEREXT)"
      end
      system "make", *args
      system "make", "install", *args, "prefix=#{prefix}"
    end

    (lib/"pkgconfig/lmdb.pc").write <<~PC
      prefix=#{opt_prefix}
      exec_prefix=${prefix}
      libdir=${prefix}/lib
      includedir=${prefix}/include

      Name: lmdb
      Description: #{desc}
      URL: #{homepage}
      Version: #{version}
      Libs: -L${libdir} -llmdb
      Cflags: -I${includedir}
    PC
    (lib/"pkgconfig").install_symlink "lmdb.pc" => "liblmdb.pc"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mdb_dump -V")

    # Make sure our `lmdb.pc` can be read by `pkg-config`.
    system "pkg-config", "lmdb"
  end
end
