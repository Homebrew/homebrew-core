class Rgbds < Formula
  desc "Rednex GameBoy Development System"
  homepage "https://rgbds.gbdev.io"
  url "https://github.com/gbdev/rgbds/archive/refs/tags/v1.0.5.tar.gz"
  sha256 "740a67aa89c127f5c282b80f38fcc047cdcd3c43142f50793b431e33984652c4"
  license "MIT"
  head "https://github.com/gbdev/rgbds.git", branch: "master"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "a70e885fc9feb2c2ef9ebf8c6b71b97b44d050eb180a22d3f1f4afedf047da50"
    sha256 cellar: :any, arm64_golden_gate: "2ffa00ba5de5928bb72da0496a46e5149ae98e2bc8c74df3561a974344d7f6cb"
    sha256 cellar: :any, arm64_tahoe:       "94b61e2cb2834f1a4b7e3e774214746ab90dcca1f2378d975741ff2f28b0dbec"
    sha256 cellar: :any, arm64_sequoia:     "4441b5b129782e7731364590b81f09ac77944bf3df3991c9039d9832976986fb"
    sha256 cellar: :any, arm64_linux:       "2d2bccd8f96b162cd9b4ac5c29437f56146102397d7f5d2edef53958390c4bc1"
    sha256 cellar: :any, x86_64_linux:      "c4f2b7a3abc6f54d26d32184fc6b98a65621542f415cf818e81d16202e4e02f2"
  end

  depends_on "bison" => :build
  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "libpng"

  on_linux do
    depends_on "zlib-ng-compat" => :build
  end

  resource "rgbobj" do
    url "https://github.com/gbdev/rgbobj/archive/refs/tags/v1.0.0.tar.gz"
    sha256 "9078bfff174b112efa55fa628cbbddaa2aea740f6b2f75a1debe2f35534f424e"
  end

  deny_network_access!

  def fetch
    resource("rgbobj").stage do
      system "cargo", "fetch", *std_cargo_fetch_args
    end
  end

  def install
    args = %w[
      -DHOMEBREW_ALLOW_FETCHCONTENT=ON
      -DFETCHCONTENT_FULLY_DISCONNECTED=ON
      -DFETCHCONTENT_TRY_FIND_PACKAGE_MODE=ALWAYS
    ]
    system "cmake", "-S", ".", "-B", "build", *args, *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"
    resource("rgbobj").stage do
      system "cargo", "install", *std_cargo_args
      man1.install "rgbobj.1"
    end
    zsh_completion.install Dir["contrib/zsh_compl/_*"]
    bash_completion.install Dir["contrib/bash_compl/_*"]
  end

  test do
    # Based on https://github.com/gbdev/rgbds/blob/HEAD/test/asm/assert-const.asm
    (testpath/"source.asm").write <<~ASM
      SECTION "rgbasm passing asserts", ROM0[0]
      Label:
        db 0
        assert @
    ASM
    system bin/"rgbasm", "-o", "output.o", "source.asm"
    system bin/"rgbobj", "-A", "-s", "data", "-p", "data", "output.o"
    system bin/"rgbgfx", test_fixtures("test.png"), "-o", testpath/"test.2bpp"
    assert_path_exists testpath/"test.2bpp"
  end
end
