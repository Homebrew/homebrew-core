class Qpdf < Formula
  desc "Tools for and transforming and inspecting PDF files"
  homepage "https://qpdf.sourceforge.io/"
  url "https://github.com/qpdf/qpdf/releases/download/v12.4.3/qpdf-12.4.3.tar.gz"
  sha256 "c65364f01a47bdbbe3347288fcb47974138192b780827ef815fc677429733563"
  license "Apache-2.0"
  compatibility_version 1

  bottle do
    manifest_sha256 "e0183f79453118eb5447c6dfb79f1323501dcabc07cadb98f1bc0713791dc811"
    sha256 cellar: :any, arm64_golden_gate: "74ed1d40ee3c1bc20ea4c4653af5fc5fc89b98f12afd7dca1d6326d93596e2b7"
    sha256 cellar: :any, arm64_tahoe:       "979ec94e0f909d843024b8eee79643769f52b4d217cf763e5326b4c502161230"
    sha256 cellar: :any, arm64_sequoia:     "32f6aa9b5527a7e585d4e82081e8d07806ce14ac618b825bdabdbedd4e11f03a"
    sha256 cellar: :any, arm64_linux:       "96e917a0784213e6d1a1e63cd28bf72a26536ba07115e3a48211149ece6f50aa"
    sha256 cellar: :any, x86_64_linux:      "5307f47c9cc51711099fcb2301f0f373863147971300cfdca089c380c065be7f"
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
