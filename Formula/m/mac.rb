class Mac < Formula
  desc "Monkey's Audio lossless codec"
  homepage "https://www.monkeysaudio.com"
  url "https://monkeysaudio.com/files/MAC_1373_SDK.zip"
  version "13.73"
  sha256 "5d63001d69690e5f9459d319efe294ad53c8e3c51ab4352483d5e2cf3b500e65"
  license "BSD-3-Clause"

  livecheck do
    url "https://www.monkeysaudio.com/versionhistory.html"
    regex(%r{<div\s+class="release">Version\s+(.*)\s+\(.*\)</div>}i)
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "03809a8914d172c96e74d14e8ed8a3db8d7f9f56b27e94ffc9323c017bb0de14"
    sha256 cellar: :any, arm64_golden_gate: "cdb00b235611814ee2f5b5c821387a3923e24826d7f02df317f9659e8d088549"
    sha256 cellar: :any, arm64_tahoe:       "183b2dae074741f70bb04bd442729d390d073cd1b5ef7ace60cb48b1d3fee606"
    sha256 cellar: :any, arm64_sequoia:     "57ad4d1db3802fdbb6dc9c7a41a067a5e07483ae2e6e6d0fba167cc8babe2633"
    sha256 cellar: :any, arm64_linux:       "981f7b2924112c022c725a9a31d069f9910fc3434c076b8ddf390c6fbbc67785"
    sha256 cellar: :any, x86_64_linux:      "ccce9355b8d3b290b86d0da19d16e731ce0694bb2e668a088963d8621dd6db58"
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
