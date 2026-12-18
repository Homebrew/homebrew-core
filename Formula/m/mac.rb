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
    manifest_sha256 "526fe6afae77b0d5442b25d5bbabe0cde1783672259abc7593956be5430595ca"
    sha256 cellar: :any, arm64_golden_gate: "035cb1b3e57ca6ad08e8c9a6e50b126acca1e2216e3077dd1e0cf0ed651293da"
    sha256 cellar: :any, arm64_tahoe:       "bd07b40909ff55d894b672544d4a5e8955831a252d51aa7709070a4dc320f0ac"
    sha256 cellar: :any, arm64_sequoia:     "ddb6999124239340e693382ce167639519725fe6376fde6e59c0add28e929816"
    sha256 cellar: :any, arm64_linux:       "d7e2e7ed3e271906f350eebb3bb0cadb62ae906231103c331ee3b5960e3aebe1"
    sha256 cellar: :any, x86_64_linux:      "28885b53f5c3cd4ff0911a86deaabaaca140ba2b7275fb034496892cbdb05dfc"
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
