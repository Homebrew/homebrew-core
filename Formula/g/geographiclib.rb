class Geographiclib < Formula
  desc "C++ geography library"
  homepage "https://geographiclib.sourceforge.io/"
  url "https://github.com/geographiclib/geographiclib/archive/refs/tags/r2.8.tar.gz"
  sha256 "e80ecbc81e5f1b131501c85083ecad60e0bf214069846bb0922d29036a2a405a"
  license "MIT"
  head "https://github.com/geographiclib/geographiclib.git", branch: "main"

  livecheck do
    url :stable
    regex(/^r(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "66b7d1ce2f3cef94807cc99fa9591f0ebc4ecc8765713fe628ccf350c65a827c"
    sha256 cellar: :any, arm64_golden_gate: "73fd47be62d149d79435af8f27fb2cacee7b939c2b240d013dbc7d8a3ea2457e"
    sha256 cellar: :any, arm64_tahoe:       "70a2aaa5520d9caaf714581ccead946aaa499b1bd23fa43b71655b98bb01ed17"
    sha256 cellar: :any, arm64_sequoia:     "3c4693554ea091234ef436f2f2c87692c40a52041495e4abd257cc3f9ff9c4eb"
    sha256 cellar: :any, arm64_linux:       "618e9551f1ad1231a6d013c7e1983a2dff2e375537cbbd2ff2d16828668dae4d"
    sha256 cellar: :any, x86_64_linux:      "a1b6b8eb45f928f100ecb1c6d584bc34fb384a55e06da4acfb44983fc8f53741"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    args = ["-DEXAMPLEDIR="]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"GeoConvert", "-p", "-3", "-m", "--input-string", "33.3 44.4"
  end
end
