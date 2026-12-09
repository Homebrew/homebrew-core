class Mac < Formula
  desc "Monkey's Audio lossless codec"
  homepage "https://www.monkeysaudio.com"
  url "https://monkeysaudio.com/files/MAC_1360_SDK.zip"
  version "13.60"
  sha256 "27d9cc5d6b5ab9dce9655f3eb24b96082409869f5f2bbb363937d0c84a18654d"
  license "BSD-3-Clause"

  livecheck do
    url "https://www.monkeysaudio.com/versionhistory.html"
    regex(%r{<div\s+class="release">Version\s+(.*)\s+\(.*\)</div>}i)
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "b7bdf85e2c8aa549d0e3197ec5e8f0746c28fa98dd3f7ad389a8532cbef17cb3"
    sha256 cellar: :any, arm64_golden_gate: "e4cc07771982ef28bd95654216b2f90ed77c0d12aab6f2fb0ac1957d3979e34d"
    sha256 cellar: :any, arm64_tahoe:       "d0a4f14da782a7d6016d57ff8fddb26a7819664fce159604c8f73ccf8794fa12"
    sha256 cellar: :any, arm64_sequoia:     "ef9d49a4ee058b8710a54cf563da70ab12147c2733346a8e9f53e793bc1db09a"
    sha256 cellar: :any, arm64_linux:       "3e5effa3db361740d59d80b1417905e593573dfb52e64912f18cd95de555fe4d"
    sha256 cellar: :any, x86_64_linux:      "2b61ee993b01f77a13b40dafd20824fddcc75e7af3f6198d057c256d933e3165"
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
