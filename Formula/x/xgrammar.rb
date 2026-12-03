class Xgrammar < Formula
  desc "Structured generation and reasoning engine for LLMs"
  homepage "https://xgrammar.mlc.ai/"
  url "https://github.com/mlc-ai/xgrammar/archive/refs/tags/v0.2.9.tar.gz"
  sha256 "a653eb2b372d4efe1ed6677b0f2be61b7606196052cc88f4c77ae0ca48f307fb"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/mlc-ai/xgrammar.git", branch: "main"

  bottle do
    rebuild 1
    manifest_sha256 "81d98227d5a97360469a9ff9bf968db2f445413cc73e3fb11eeb590dcd0b5eff"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "1739dfe34e60c2335986db947a889329a0d4e68b0dadaf1d3390dfdc51380442"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fc387a7509eded6146b4b7193c141842aae01d51aa89020d6cfee7729b4d7abf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "17ace5ecb098cd6e9088da87c73d29986c55a4b39e86fbce1ced6d2fb83dbc94"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "11291adddce5eec392fd9029f2bab8a83d2fa87423a0fa834819dd968b44da4a"
    sha256 cellar: :any_skip_relocation, x86_64_linux:      "d31712a014a85b0d8ffe8cb853b5250427f2ff4b2cded5be61c3c439d4f18878"
  end

  depends_on "cmake" => :build
  depends_on "dlpack"

  deny_network_access!

  def install
    # `cmake/config.cmake` shadows the cache options with normal variables, so ship our own
    (buildpath/"build").mkpath
    (buildpath/"build/config.cmake").write "set(XGRAMMAR_BUILD_PYTHON_BINDINGS OFF)\n"

    # Stand in for the dlpack submodule, which the tarball does not ship
    (buildpath/"3rdparty/dlpack/include").install_symlink formula_opt_include("dlpack")/"dlpack"

    system "cmake", "-S", ".", "-B", "build", *std_cmake_args
    system "cmake", "--build", "build"
    system "cmake", "--install", "build"

    # The headers are installed by the `dlpack` formula itself
    rm include/"dlpack"
  end

  test do
    (testpath/"test.cpp").write <<~CPP
      #include <xgrammar/compiler.h>
      #include <xgrammar/matcher.h>
      #include <xgrammar/tokenizer_info.h>

      #include <cassert>
      #include <string>
      #include <vector>

      int main() {
        std::vector<std::string> vocab = {"{", "}", ":", ",", "0", "1"};
        xgrammar::TokenizerInfo tokenizer(vocab);
        xgrammar::GrammarCompiler compiler(tokenizer, 1, false, -1);
        auto grammar = compiler.CompileBuiltinJSONGrammar();
        assert(grammar.MemorySizeBytes() > 0);
      }
    CPP
    system ENV.cxx, "test.cpp", "-std=c++17", "-I#{include}", "-L#{lib}", "-lxgrammar", "-o", "test"
    system "./test"
  end
end
