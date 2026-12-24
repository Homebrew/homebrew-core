class Ncmdump < Formula
  desc "Convert Netease Cloud Music ncm files to mp3/flac files"
  homepage "https://github.com/taurusxin/ncmdump"
  url "https://github.com/taurusxin/ncmdump/archive/refs/tags/v2.0.1.tar.gz"
  sha256 "67edd1183eafec96ca84ddbfebbbf91e3687052b0697fdca4ec86627bb5e9b0d"
  license "MIT"
  head "https://github.com/taurusxin/ncmdump.git", branch: "main"

  bottle do
    manifest_sha256 "6b43f3ff7a91707a36e7aaa2bd43dec618dcc85fc3a542d865794d8f0374c9f8"
    sha256 cellar: :any, arm64_golden_gate: "ebf51a2701c3c521eb8e26f4744369854c54ee6f036846d300d84ab53c18e0fa"
    sha256 cellar: :any, arm64_tahoe:       "2433a61b7d95afd3a0323dac079ccc8242903938018e7f214100c4a5cdbc03c7"
    sha256 cellar: :any, arm64_sequoia:     "5fb1fb9039b2129d0ac2298899f59f2eed2517dedc25ba79022d51d038f71df2"
    sha256 cellar: :any, arm64_linux:       "cbda2fffb1f52fbe8f07927d71fb74a6ec8957b3f6d2cbdb956017a041c815a6"
    sha256 cellar: :any, x86_64_linux:      "b35ba25b8e7cc8b88fe0fae354098dec153072c06bad66ce8f90c387a5ccb81e"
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
