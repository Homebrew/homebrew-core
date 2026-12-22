class Mac < Formula
  desc "Monkey's Audio lossless codec"
  homepage "https://www.monkeysaudio.com"
  url "https://monkeysaudio.com/files/MAC_1372_SDK.zip"
  version "13.72"
  sha256 "7a26ff8e54c402a71111373df125bd4cdf0a9aec55bae3dbebe593740d28760c"
  license "BSD-3-Clause"

  livecheck do
    url "https://www.monkeysaudio.com/versionhistory.html"
    regex(%r{<div\s+class="release">Version\s+(.*)\s+\(.*\)</div>}i)
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "e1ef82c1eec371314e3ea2298a79e2af7bafde42ceeec1a43518e16512270484"
    sha256 cellar: :any, arm64_golden_gate: "e70cc2647bc8bcec4a89b128da19b450d5542e3322b8e523ee0a5de60bd277de"
    sha256 cellar: :any, arm64_tahoe:       "e959ac970afb603930037f5a05c037877658182a6cbc7a6b5bd71b36629fa6cb"
    sha256 cellar: :any, arm64_sequoia:     "ea7e1e5423928f2f98a861f2781c80e226c8ee59fb1c67fd6950c411f9d90966"
    sha256 cellar: :any, arm64_linux:       "ab84cb3b8e3f4178d90b29118a640fddda0e9ea21ab292ddfd441ede3eaca4ef"
    sha256 cellar: :any, x86_64_linux:      "4cbd821b92a42b5e29227e4bd9b8832b06fab95aea0f2aa80a836bab9e064c55"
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
