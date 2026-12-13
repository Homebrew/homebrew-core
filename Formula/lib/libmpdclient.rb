class Libmpdclient < Formula
  desc "Library for MPD in the C, C++, and Objective-C languages"
  homepage "https://www.musicpd.org/libs/libmpdclient/"
  url "https://www.musicpd.org/download/libmpdclient/2/libmpdclient-2.28.tar.xz"
  sha256 "3b744c991c2ae9ba80e09a8b73cdbbfe50ef01fa396303757aefe07ccf600d9a"
  license "BSD-3-Clause"
  compatibility_version 1
  head "https://github.com/MusicPlayerDaemon/libmpdclient.git", branch: "master"

  livecheck do
    url :homepage
    regex(/href=.*?libmpdclient[._-]v?(\d+(?:\.\d+)+)\.t/i)
  end

  bottle do
    manifest_sha256 "b5a9e5715788436fedd9f5781b7f1d822a7904121c607d2a986662618afa191d"
    sha256 cellar: :any, arm64_golden_gate: "128088a3c2238b2cb7860deef2545f9a9d269933e0c93a698de49429b52f89e0"
    sha256 cellar: :any, arm64_tahoe:       "23c514ebb62c636ebeab8845bda99a7615e1443df587e5dd4765440faa9afe0e"
    sha256 cellar: :any, arm64_sequoia:     "f9e738ac5f146673f55325074189eefc68567c6719e5da125b64d89b8ffb5ebc"
    sha256 cellar: :any, arm64_linux:       "05ad8e97a471cc54145403b8b79e450ca7b813ad69e37846e82046ad1a60261b"
    sha256 cellar: :any, x86_64_linux:      "1bdebf2decf1951e3af1b95668b5b0fde8bbb9646b6c21a11ad0c04aa72c731e"
  end

  depends_on "meson" => :build
  depends_on "ninja" => :build

  deny_network_access!

  def install
    system "meson", "setup", "build", *std_meson_args
    system "meson", "compile", "-C", "build", "--verbose"
    system "meson", "install", "-C", "build"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <mpd/client.h>
      int main() {
        mpd_connection_new(NULL, 0, 30000);
        return 0;
      }
    CPP
    system ENV.cc, "test.cpp", "-L#{lib}", "-lmpdclient", "-o", "test"
    system "./test"
  end
end
