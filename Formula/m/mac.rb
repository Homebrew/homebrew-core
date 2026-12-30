class Mac < Formula
  desc "Monkey's Audio lossless codec"
  homepage "https://www.monkeysaudio.com"
  url "https://monkeysaudio.com/files/MAC_1374_SDK.zip"
  version "13.74"
  sha256 "f58a62e82105ce6488d95d9beb53e8f6dd89e51a94e573bb759641a175445ad1"
  license "BSD-3-Clause"

  livecheck do
    url "https://www.monkeysaudio.com/versionhistory.html"
    regex(%r{<div\s+class="release">Version\s+(.*)\s+\(.*\)</div>}i)
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "3f16e2dd23392b3d4bd3bf98f1ba289eb4abbdc3141a7266432276b3fa4ebf2c"
    sha256 cellar: :any, arm64_golden_gate: "ed91f38473441fe4dce337cd364f9f3fc61de991d62c8428c637a30594be09ff"
    sha256 cellar: :any, arm64_tahoe:       "68f4d9b1e104563db9f46f3552be4390a2f18c9f088ee784c1fb332e118735f3"
    sha256 cellar: :any, arm64_sequoia:     "65e9fc21c43225805508bd70b998ecd61dec0ceeaa58fd60ef57fb7069d9abea"
    sha256 cellar: :any, arm64_linux:       "bbf870861af74dcca407750af7c3889817f095342becfcbaeb2cfc4984759a88"
    sha256 cellar: :any, x86_64_linux:      "ac06c0499404fe6b9862578fa5347c5ace3eac37c2615adc008b96b4d8a0c2b5"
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
