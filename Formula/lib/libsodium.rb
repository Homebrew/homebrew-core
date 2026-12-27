class Libsodium < Formula
  desc "NaCl networking and cryptography library"
  homepage "https://libsodium.org/"
  url "https://download.libsodium.org/libsodium/releases/libsodium-1.0.23.tar.gz"
  sha256 "7a43b97568d3a6b6dbfe1ccef8f13a7a0a04d8ec06499c0353014d5bfe47adf4"
  license "ISC"
  compatibility_version 1

  livecheck do
    url "https://download.libsodium.org/libsodium/releases/"
    regex(/href=.*?libsodium[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "41338677b89a55700e7ba8aaf0b2b6d46efd003e51192b616146090d65f622c1"
    sha256 cellar: :any, arm64_golden_gate: "515f465e7137dc54b0d3b6dd3784c7410cfe0870d68b7e51def0cb762472b7e5"
    sha256 cellar: :any, arm64_tahoe:       "8fa68db733f22c1c6893ac9a066cf44757f7b1f6ede54ffc0addf3611aaac80e"
    sha256 cellar: :any, arm64_sequoia:     "ce52f643febb24f169cbeccaaa66bee6020e1133a342bd15ef33b8064a6a4777"
    sha256 cellar: :any, arm64_linux:       "6a2b9b8899c9fde3f1615a687b1d2828e774e5f83b9de8340dbd674179b358f1"
    sha256 cellar: :any, x86_64_linux:      "8bb2c368a4f622b5034a1f1f3f97bc690609dcbf613f690456ac1a97234f3afd"
  end

  head do
    url "https://github.com/jedisct1/libsodium.git", branch: "master"

    depends_on "autoconf" => :build
    depends_on "automake" => :build
    depends_on "libtool" => :build
  end

  deny_network_access!

  def install
    # Allow type conversion between vectors on Arm Linux
    ENV.append_to_cflags "-flax-vector-conversions" if OS.linux? && Hardware::CPU.arm?

    system "./autogen.sh", "-sb" if build.head?
    system "./configure", "--disable-debug", "--disable-dependency-tracking",
                          "--prefix=#{prefix}"
    system "make", "check"
    system "make", "install"
  end

  test do
    (testpath/"test.c").write <<~C
      #include <assert.h>
      #include <sodium.h>

      int main()
      {
        assert(sodium_init() != -1);
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}",
                   "-lsodium", "-o", "test"
    system "./test"
  end
end
