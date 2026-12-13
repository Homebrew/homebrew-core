class Mac < Formula
  desc "Monkey's Audio lossless codec"
  homepage "https://www.monkeysaudio.com"
  url "https://monkeysaudio.com/files/MAC_1361_SDK.zip"
  version "13.61"
  sha256 "b733abc63555d5ae1cc70075a07d2ab1bd6527a6093c820382f82dd6a9dbd10c"
  license "BSD-3-Clause"

  livecheck do
    url "https://www.monkeysaudio.com/versionhistory.html"
    regex(%r{<div\s+class="release">Version\s+(.*)\s+\(.*\)</div>}i)
  end

  no_autobump! because: :incompatible_version_format

  bottle do
    manifest_sha256 "7f9af467a0920cded5e175e02969c2bad0f15880db4b4fb393f049bc1005e187"
    sha256 cellar: :any, arm64_golden_gate: "089ba8d73e5888092ec7f5de91f3cdb75d1c257a3ed54822545d7f041380f4b7"
    sha256 cellar: :any, arm64_tahoe:       "ccff58c44ebf161948b74c5d9a03a8b16de43838519db2efae16b62cf129fa25"
    sha256 cellar: :any, arm64_sequoia:     "21f04eeb4ced68d65642f53b1bf25c1f48e15c995c4bb13ebbdfc3eac45ec2dd"
    sha256 cellar: :any, arm64_linux:       "cde2eae463cd1477d3ad554e27efe692e99f9ed0841f730a8e72d1b73fb6776e"
    sha256 cellar: :any, x86_64_linux:      "b2e4524db42e2f8b57eea00dda41032fadd60f3410df93a98f9123672ed1408f"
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
