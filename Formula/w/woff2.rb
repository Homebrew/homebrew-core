class Woff2 < Formula
  desc "Utilities to create and convert Web Open Font File (WOFF) files"
  homepage "https://github.com/google/woff2"
  url "https://github.com/google/woff2/archive/refs/tags/v1.0.3.tar.gz"
  sha256 "d57762026a77a83f85f6fac7b73fbf431e3258305cdfd8497447bad5b36f36c3"
  license "MIT"
  compatibility_version 2

  bottle do
    manifest_sha256 "bb61e19eff57083dede561511b7fe27f4367a34d9cc9cadbba5bdf9b1891e6e2"
    sha256 cellar: :any, arm64_golden_gate: "c72c8afb883533fa8fef8935718644e1b1e98f862e85bf825854794a2fa4c7d8"
    sha256 cellar: :any, arm64_tahoe:       "d49490d725f628777be566ca7b21049a4e1f42adf56eb9a5c7881938befa288d"
    sha256 cellar: :any, arm64_sequoia:     "2f09668d21d91122f2acbfeb7df5b781e15f57c085f0da6ffcb0de6d32e700f6"
    sha256 cellar: :any, arm64_linux:       "b84c34c0df514ef91cc8230355a00547c38ebb3db29cf5c1da15067e54b6bb74"
    sha256 cellar: :any, x86_64_linux:      "cbe5b8f1ca5b9787ad499523e66c3f10d912fa305aba0020718b45ac947e21f3"
  end

  depends_on "cmake" => :build
  depends_on "brotli"

  resource "homebrew-roboto_1", :test do
    url "https://fonts.gstatic.com/s/roboto/v18/KFOmCnqEu92Fr1Mu4mxP.ttf"
    sha256 "466989fd178ca6ed13641893b7003e5d6ec36e42c2a816dee71f87b775ea097f"
  end

  resource "homebrew-roboto_2", :test do
    url "https://fonts.gstatic.com/s/roboto/v18/KFOmCnqEu92Fr1Mu72xKKTU1Kvnz.woff2"
    sha256 "90a0ad0b48861588a6e33a5905b17e1219ea87ab6f07ccc41e7c2cddf38967a8"
  end

  allow_network_access! :test

  def install
    args = %W[
      -DCMAKE_INSTALL_NAME_DIR=#{opt_lib}
      -DCMAKE_BUILD_WITH_INSTALL_NAME_DIR=ON
    ]
    # Workaround to build with CMake 4
    args << "-DCMAKE_POLICY_VERSION_MINIMUM=3.5"

    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # Manually install binaries not handled by `make install`
    bin.install "build/woff2_info", "build/woff2_decompress", "build/woff2_compress"
  end

  test do
    # Convert a TTF to WOFF2
    resource("homebrew-roboto_1").stage testpath
    system bin/"woff2_compress", "KFOmCnqEu92Fr1Mu4mxP.ttf"
    output = shell_output("#{bin}/woff2_info KFOmCnqEu92Fr1Mu4mxP.woff2")
    assert_match "WOFF2Header", output

    # Convert a WOFF2 to TTF
    resource("homebrew-roboto_2").stage testpath
    system bin/"woff2_decompress", "KFOmCnqEu92Fr1Mu72xKKTU1Kvnz.woff2"
    output = shell_output("file --brief KFOmCnqEu92Fr1Mu72xKKTU1Kvnz.ttf")
    assert_match(/TrueType font data/i, output)
  end
end
