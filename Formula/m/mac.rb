class Mac < Formula
  desc "Monkey's Audio lossless codec"
  homepage "https://www.monkeysaudio.com"
  url "https://monkeysaudio.com/files/MAC_1351_SDK.zip"
  version "13.51"
  sha256 "0b00d993181bf75be0c279e9532c038680ad70b737f8ca19c5825762ef1b1705"
  license "BSD-3-Clause"

  livecheck do
    url "https://www.monkeysaudio.com/versionhistory.html"
    regex(%r{<div\s+class="release">Version\s+(.*)\s+\(.*\)</div>}i)
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "8b3714429bb8d09fa361fd1ef158e573fccd9310fe0b33fe79730244e4863835"
    sha256 cellar: :any, arm64_golden_gate: "c622bb2b6dd552486de8ceac81ca9440532524dcc1a953fcf77e6bb549cf2c29"
    sha256 cellar: :any, arm64_tahoe:       "9b793d80093896219f5ea6610c8a7dacd7fdc780bc42449849c9cdb5956b2d29"
    sha256 cellar: :any, arm64_sequoia:     "2b33395895977679d3cc7251aee70c318cc6c044312776d22c199025f0b279a1"
    sha256 cellar: :any, arm64_linux:       "b367692f6bba1abed5ab98336c71bc1389c78219835e41da7110b10c61a197a6"
    sha256 cellar: :any, x86_64_linux:      "4d2af4523b1c263a1f77ff444f260cfb093a050b3fcc2e843bacac85a8040d2c"
  end

  depends_on "cmake" => :build

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build", "-DCMAKE_INSTALL_RPATH=#{rpath}", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"mac", test_fixtures("test.wav"), "test.ape", "-c2000"
    system bin/"mac", "test.ape", "-V"
    system bin/"mac", "test.ape", "test.wav", "-d"
    assert_equal Digest::SHA256.hexdigest(test_fixtures("test.wav").read),
                 Digest::SHA256.hexdigest((testpath/"test.wav").read)
  end
end
