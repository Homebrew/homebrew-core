class Libgig < Formula
  desc "Library for Gigasampler and DLS (Downloadable Sounds) Level 1/2 files"
  homepage "https://www.linuxsampler.org/libgig/"
  url "https://download.linuxsampler.org/packages/libgig-4.6.1.tar.bz2"
  sha256 "961e0fa8b306443d41b1ebbd2c6e4e9d8fb4db850450f80785c4d4590f12d8ca"
  license "GPL-2.0-or-later"

  # Using HTTP rather than HTTPS to avoid SSL connection timeout
  livecheck do
    url "http://download.linuxsampler.org/packages/"
    regex(/href=.*?libgig[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "05ed33a5415602e1f2aa39158a734fb59a0178540d5519c3ea0b7d50b1786435"
    sha256 cellar: :any, arm64_golden_gate: "29bdf9681c009966017bd02a6ac72f1554df235635a6bd76854cbec50a158724"
    sha256 cellar: :any, arm64_tahoe:       "0b7d4f88a268a3f560eeb56ba138ad0d512f660f8b684ad97c5f626fee3b2841"
    sha256 cellar: :any, arm64_sequoia:     "d63f61466a1c47ef3c0c1dcf32be445d176304480f6f4a52678327640d9547d1"
    sha256 cellar: :any, arm64_linux:       "bf63f1985dc50760709db566c5eed4decdee5c6ee66fd8dcfdbc9583dc753f22"
    sha256 cellar: :any, x86_64_linux:      "d8764aa52991b026364fb49466a683588e28ba8442cae182ebc1f46f69df8a8b"
  end

  depends_on "pkgconf" => :build
  depends_on "libsndfile"

  on_linux do
    depends_on "libuuid"
  end

  deny_network_access!

  def install
    system "./configure", "--disable-silent-rules", *std_configure_args
    system "make", "install"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <libgig/gig.h>
      #include <iostream>
      using namespace std;

      int main()
      {
        cout << gig::libraryName() << endl;
        return 0;
      }
    CPP
    args = %W[
      -L#{lib}/libgig
      -lgig
    ]
    args << "-Wl,-rpath,#{lib}/libgig" unless OS.mac?
    system ENV.cxx, "-std=c++11", "test.cpp", *args, "-o", "test"
    assert_match "libgig", shell_output("./test")
  end
end
