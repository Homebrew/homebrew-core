class Ip2location < Formula
  desc "C library and CLI to geolocate IP addresses"
  homepage "https://github.com/ip2location/IP2Location-C-Library"
  url "https://github.com/ip2location/IP2Location-C-Library/archive/refs/tags/8.7.1.tar.gz"
  sha256 "f03ae60590d5d4358696fb1b7c31ab3ed48262d4d964e642dbb96a40fa83d24c"
  license "MIT"
  head "https://github.com/ip2location/IP2Location-C-Library.git", branch: "master"

  bottle do
    manifest_sha256 "3853d5fe799d7535635054bb234fd2f63422c2e94231f3ad6979e37a8f7ac93f"
    sha256 cellar: :any, arm64_golden_gate: "0d0548ee9a5b8cae84357bfda0267f67b68fceec0de8de348085e534014b66f1"
    sha256 cellar: :any, arm64_tahoe:       "fb09b9f3944fd4e3f7c8e30a03bb819e49c4ef8f6004f267aa175c05c243bac3"
    sha256 cellar: :any, arm64_sequoia:     "bb02bf81fb291f05cc01e202abcb4c76ea8618ec2adb8363fae53898b9414596"
    sha256 cellar: :any, arm64_linux:       "9dc0a259f16da1b80f6baf55922b1647d0c161a803d6b6f0ee0eb00c99e12c5a"
    sha256 cellar: :any, x86_64_linux:      "434dfdab6931028d3bbbb117ed470dafc3a6d1f95be210188c694e56a2074ee6"
  end

  depends_on "autoconf" => :build
  depends_on "automake" => :build
  depends_on "libtool" => :build

  uses_from_macos "perl" => :build

  allow_network_access! :test

  def install
    system "autoreconf", "--force", "--install", "--verbose"
    system "./configure", *std_configure_args, "--disable-silent-rules"
    system "make"
    system "make", "install"

    # Generate a sample IPv4 country database from the bundled CSV so the
    # library and CLI can be exercised against real data in the test block
    cd "data" do
      system "perl", "ip-country.pl"
      pkgshare.install "IP-COUNTRY.BIN"
    end
  end

  test do
    (testpath/"test.c").write <<~C
      #include <IP2Location.h>
      #include <stdio.h>

      int main(void)
      {
        printf("%s", IP2Location_api_version_string());
        return 0;
      }
    C
    system ENV.cc, "test.c", "-I#{include}", "-L#{lib}", "-lIP2Location", "-o", "test"
    assert_equal version.to_s, shell_output("./test")

    assert_match "AU", shell_output("#{bin}/ip2location --data-file #{pkgshare}/IP-COUNTRY.BIN " \
                                    "--ip 1.1.1.1 --field country_code --no-heading")
  end
end
