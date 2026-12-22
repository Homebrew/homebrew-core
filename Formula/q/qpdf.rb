class Qpdf < Formula
  desc "Tools for and transforming and inspecting PDF files"
  homepage "https://qpdf.sourceforge.io/"
  url "https://github.com/qpdf/qpdf/releases/download/v12.4.4/qpdf-12.4.4.tar.gz"
  sha256 "a01a144904e591f075ffb9e9e559efb52996279badd88ac46d662d3bbc5e36ef"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "c364f3418a8a0d53072dff43f7ca528502cf9789e76a9611ec56859a4e1bbfc3"
    sha256 cellar: :any, arm64_golden_gate: "cf5470c949ccdaa56a624dd41d8690f26354d5b40dd5dbedf8a6dee431f1ab15"
    sha256 cellar: :any, arm64_tahoe:       "96af22d3ea53d471bc39b4e5f67db562cf3ad99264b99c54cdc159e35df48df5"
    sha256 cellar: :any, arm64_sequoia:     "358d1a0a7f0f14a33dad1bf90f5cebac51a6498a1d454c7d99b13777b6c33e6b"
    sha256 cellar: :any, arm64_linux:       "7fa9539771679ccaa357d26d68b3f923b4f29381608d4e4ef7d9781aafc9e77c"
    sha256 cellar: :any, x86_64_linux:      "dd8a32a302ae3bd1ad1cfbf675ec6a558f4bebf08bb6c51f85568ff33389c12d"
  end

  depends_on "cmake" => :build
  depends_on "jpeg-turbo"
  depends_on "openssl@4"

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def install
    system "cmake", "-S", ".", "-B", "build",
                    "-DUSE_IMPLICIT_CRYPTO=0",
                    "-DREQUIRE_CRYPTO_OPENSSL=1",
                    "-DCMAKE_INSTALL_RPATH=#{rpath}",
                    *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
  end

  test do
    system bin/"qpdf", "--version"
  end
end
