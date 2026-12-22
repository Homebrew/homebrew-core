class Ncmdump < Formula
  desc "Convert Netease Cloud Music ncm files to mp3/flac files"
  homepage "https://github.com/taurusxin/ncmdump"
  url "https://github.com/taurusxin/ncmdump/archive/refs/tags/v2.0.0.tar.gz"
  sha256 "300eafe4a420ed0fb8ac4a4a9416ee3d595459b106871834230b919202a834a6"
  license "MIT"
  head "https://github.com/taurusxin/ncmdump.git", branch: "main"

  bottle do
    manifest_sha256 "5a52c2fb3109c37e12ef125b1d3f710da1309f114651e18856e72df1419442a7"
    sha256 cellar: :any, arm64_golden_gate: "3e653b08331dd0e61fb1609e394de344f32121590c8003d1d7696abfab4fbb89"
    sha256 cellar: :any, arm64_tahoe:       "ee683b90fefb2f274288c2d0f023bc3753c658d9e36132b6582f06db5aa3bfcd"
    sha256 cellar: :any, arm64_sequoia:     "bb47c6691143d7991d91b4ef18527804b69560cba7e5b686561615ad5f10b91f"
    sha256 cellar: :any, arm64_linux:       "8aef15cbf97207c4a4ff924b01c31d5bf481d739f2aeeff4aa127206140178b2"
    sha256 cellar: :any, x86_64_linux:      "332ff8fd085a5224f01d6babdb13ddef741e90a3c2832c7a96832775160174ec"
  end

  depends_on "cmake" => :build
  depends_on "cxxopts" => :build
  depends_on "nlohmann-json" => :build
  depends_on "taglib"

  resource "homebrew-test", :test do
    url "https://raw.githubusercontent.com/taurusxin/ncmdump/516b31ab68f806ef388084add11d9e4b2253f1c7/test/test.ncm"
    sha256 "a1586bbbbad95019eee566411de58a57c3a3bd7c86d97f2c3c82427efce8964b"
  end

  allow_network_access! :test

  def install
    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    resource("homebrew-test").stage(testpath)
    system bin/"ncmdump", testpath/"test.ncm"
    assert_path_exists testpath/"test.flac"
  end
end
