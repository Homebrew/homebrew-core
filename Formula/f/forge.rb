class Forge < Formula
  desc "High Performance Visualization"
  homepage "https://github.com/arrayfire/forge"
  url "https://github.com/arrayfire/forge/archive/refs/tags/v1.0.8.tar.gz"
  sha256 "77d2581414d6392aa51748454b505a747cd63404f63d3e1ddeafae6a0664419c"
  license "BSD-3-Clause"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    rebuild 1
    manifest_sha256 "42bc0ec7c060bd9d99179095c0ddcb58f58100ec583099b7729f715084779d10"
    sha256 cellar: :any,                 arm64_golden_gate: "ebbf580fa578fffc3f2ab4a6998e917ee85a0398bb2fed5f531faf0a89751264"
    sha256 cellar: :any,                 arm64_tahoe:       "881a8e394fc90cf10ed91fd8cdec8b046805feabe9872cfe657faeab2281f2a7"
    sha256 cellar: :any,                 arm64_sequoia:     "8c0915cfdc9484eebbe0252e8738eb16ae63b7c190a81b601488f1d8b7bad1f5"
    sha256 cellar: :any,                 arm64_sonoma:      "64fad9bd021d5d62a6242e6d5779ce8ae9d99b287507807289fce8ce6a77fce8"
    sha256 cellar: :any,                 sonoma:            "4dd5af8ea60cb6b21df5db738bd2f4da9197f31a6c57858a0915533d0d26cf2c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "f457ab3e2f70eb0b2b4c98fb9fd7ce6714c99c2d05088f9568d1f350718557ef"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "36ab3de65058a78ead732348764aae2bfbc0c3d30c0ad36c4969ff91f5fe8775"
  end

  depends_on "boost" => :build
  depends_on "cmake" => :build
  depends_on "doxygen" => :build
  depends_on "pkgconf" => :build

  depends_on "fontconfig"
  depends_on "freetype"
  depends_on "glfw"
  depends_on "glm"
  depends_on "libx11"

  on_linux do
    depends_on "mesa"
  end

  resource "glad" do
    url "https://github.com/arrayfire/glad/archive/b94680aee5b8ce01ae1644c5f2661769366c765a.tar.gz"
    version "b94680aee5b8ce01ae1644c5f2661769366c765a"
    sha256 "3bf535e7556f8ca95847c06fd3a7bb433a06c9d4b451c47ff5a8b11390ebcaf2"

    livecheck do
      url "https://api.github.com/repos/arrayfire/glad/branches/obj_lib"
      strategy :json do |json|
        json.dig("commit", "sha")
      end
    end
  end

  deny_network_access!

  def install
    (buildpath/"extern/fg_glad-src").install resource("glad")

    # Building in-tree with the FG_INTERNAL_DOWNLOAD_FLAG so that CMake doesn't
    # try to checkout the latest revision of obj_lib branch.
    system "cmake", "-S", ".", "-B", ".",
                    "-DFG_INTERNAL_DOWNLOAD_FLAG=ON",
                    "-DFG_BUILD_EXAMPLES=OFF",
                    "-DFG_WITH_FREEIMAGE=OFF",
                    *std_cmake_args
    system "cmake", "--build", "."
    system "cmake", "--install", "."

    pkgshare.install "examples"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <forge.h>
      #include <iostream>

      int main()
      {
          std::cout << fg_err_to_string(FG_ERR_NONE) << std::endl;
      }
    CPP
    system ENV.cxx, "-std=c++11", "test.cpp", "-L#{lib}", "-lforge", "-o", "test"
    assert_match "Success", shell_output("./test")
  end
end
