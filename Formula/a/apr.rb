class Apr < Formula
  desc "Apache Portable Runtime library"
  homepage "https://apr.apache.org/"
  url "https://www.apache.org/dyn/closer.lua?path=apr/apr-1.7.6.tar.bz2"
  mirror "https://archive.apache.org/dist/apr/apr-1.7.6.tar.bz2"
  sha256 "49030d92d2575da735791b496dc322f3ce5cff9494779ba8cc28c7f46c5deb32"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    rebuild 1
    manifest_sha256 "e42fc3edd63690cfccaa6a2dda7a0063529f3303d74580ab1e10ddefbe308841"
    sha256 cellar: :any, arm64_golden_gate: "1798244782c9b06ca10d721a4af77f5cc496ae552ea1c4501d6fa3be57e1821c"
    sha256 cellar: :any, arm64_tahoe:       "4bab13afe969b21c0287bb7711e4c2b56e31fee8b614ad3d4777a45616d1735f"
    sha256 cellar: :any, arm64_sequoia:     "b479efae64d8daabe5d0fc7788fb578f2ddb413e90254fb64a3858795fd6bab9"
    sha256 cellar: :any, arm64_linux:       "bceaa96dc7554eb738b90bdf0d65eb5e96880f2e2e1606ea04c36c7cf1617b1e"
    sha256 cellar: :any, x86_64_linux:      "e1f0bb5153fc2f45e03e350e9bb18a0f23657776f33a28392fa7f02fbe703583"
  end

  keg_only :provided_by_macos, "Apple's CLT provides apr"

  on_linux do
    depends_on "libuuid"
  end

  deny_network_access!

  def install
    # https://bz.apache.org/bugzilla/show_bug.cgi?id=57359
    # The internal libtool throws an enormous strop if we don't do...
    ENV.deparallelize

    system "./configure", *std_configure_args
    system "make", "install"

    rm lib.glob("*.{la,exp}")

    # No need for this to point to the versioned path.
    inreplace bin/"apr-#{version.major}-config", prefix, opt_prefix

    # Avoid references to the Homebrew shims directory
    inreplace prefix/"build-#{version.major}/libtool", Superenv.shims_path, "/usr/bin" if OS.linux?
  end

  test do
    assert_match opt_prefix.to_s, shell_output("#{bin}/apr-#{version.major}-config --prefix")
    (testpath/"test.c").write <<~C
      #include <stdio.h>
      #include <apr-#{version.major}/apr_version.h>
      int main() {
        printf("%s", apr_version_string());
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lapr-#{version.major}", "-o", "test"
    assert_equal version.to_s, shell_output("./test")
  end
end
