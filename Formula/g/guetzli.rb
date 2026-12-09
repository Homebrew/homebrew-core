class Guetzli < Formula
  desc "Perceptual JPEG encoder"
  homepage "https://github.com/google/guetzli"
  url "https://github.com/google/guetzli/archive/refs/tags/v1.0.1.tar.gz"
  sha256 "e52eb417a5c0fb5a3b08a858c8d10fa797627ada5373e203c196162d6a313697"
  license "Apache-2.0"
  head "https://github.com/google/guetzli.git", branch: "master"

  bottle do
    manifest_sha256 "5956d99ac1519d90e141cbfa7cc83864a75c32e8cbf58190346f11dfb5daa64f"
    sha256 cellar: :any,                 arm64_golden_gate: "9db766ee99eb62ae831c19ccb1ef572be593b44d689a231b31bba10f307c2bd5"
    sha256 cellar: :any,                 arm64_tahoe:       "848e59c5a4a60bce70dc21cfc9501bbe56f15d7d76475b7043e21cb2740f4f41"
    sha256 cellar: :any,                 arm64_sequoia:     "a9d736ee968abfde99d6ccc42c9ca5793ea9d7b1e52b7127314a1f8fcfcf32fc"
    sha256 cellar: :any,                 arm64_sonoma:      "48791444d83a6bff9ff37b33b55422cebcca2c162e0d6c8daf3bbdaf62cc5bc7"
    sha256 cellar: :any,                 arm64_ventura:     "e914138a9bf24f33e5b66a2ae0721f64551a6d0e342d2aab989417a5290da0ee"
    sha256 cellar: :any,                 arm64_monterey:    "72334c25e95e54a5c5622b1e0e3f494f32117604f7d2a151a5f3dcbe15581907"
    sha256 cellar: :any,                 arm64_big_sur:     "4337b23e3a80393c75f23df48034d14e408b72647ec918caf5ae524ee6716a99"
    sha256 cellar: :any,                 sonoma:            "93a976e44bcdb34e084bc689d4cc7ab8bb8eb1b60f7f53e6b7c379599237b552"
    sha256 cellar: :any,                 ventura:           "e6a66cebdbadbf4de6e1d54e46af1e0bdb30db3b079fe73123687a4c1265e33b"
    sha256 cellar: :any,                 monterey:          "f0e8f99a914028ca43d741d20984d44f6249e3989b9f8f9a7f068dc169d8f3be"
    sha256 cellar: :any,                 big_sur:           "9f1fb787b3b21f795dd2a5d0399bf4f1263ca0e5c28f04e4d101ac33ea22503b"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "4d4369003d405489dc3558a67898b111a977d010f343a64153eb1dfd10ff1546"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "f75d76355fa17bf7709842f7e1dab879c5cae613908bfd7196f6cc553238644f"
  end

  deprecate! date: "2026-07-14", because: :repo_archived
  disable! date: "2027-01-14", because: :repo_archived

  depends_on "pkgconf" => :build
  depends_on "libpng"

  deny_network_access!

  def install
    system "make"
    bin.install "bin/Release/guetzli"
  end

  test do
    system bin/"guetzli", test_fixtures("test.png"), "test.jpg"
  end
end
