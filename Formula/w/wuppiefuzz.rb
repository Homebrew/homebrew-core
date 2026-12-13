class Wuppiefuzz < Formula
  desc "Coverage-guided REST API fuzzer developed on top of LibAFL"
  homepage "https://github.com/TNO-S3/WuppieFuzz"
  url "https://github.com/TNO-S3/WuppieFuzz/releases/download/v1.8.1/source.tar.gz"
  sha256 "2b16baf2344f23cbcbbcdb3f1546c838c99ea76634c691d3cace2e6542014d38"
  license "Apache-2.0"
  revision 2

  bottle do
    manifest_sha256 "2342498a7b61810c637a5c1faeca8e1e846c91954454b76a62c0f95b7625bc92"
    sha256 cellar: :any, arm64_golden_gate: "96c55153d46f1d950aaab93d213fe81e1ba84a63bf8bde74853df7e2e8bd4b53"
    sha256 cellar: :any, arm64_tahoe:       "826a4b1b7939662a2af8559e5a1b589c9026e4243a6e8fbaac395fd5e6ee5bf4"
    sha256 cellar: :any, arm64_sequoia:     "0e4f7c9f4fb7f31389a437af71ec8cda2f2affa4cc79bcd56235d9e8e4062054"
    sha256 cellar: :any, arm64_linux:       "f22285903ecf8ef0eb9f659f89318ca415c6861a396d3c55a75bd5894e53d52c"
    sha256 cellar: :any, x86_64_linux:      "e2dbeac2713953daf58057f3ba9a10c3f78ea5f8d6a7a3df99a3c4971b4405c5"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "z3"

  uses_from_macos "llvm" => :build # for libclang
  uses_from_macos "sqlite"

  on_linux do
    depends_on "openssl@4" => :build
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
    system "cargo", "metadata", "--locked", "--format-version=1"
  end

  def install
    rm ".cargo/config.toml" # macOS `-stack_size` flag breaks proc-macro linking
    ENV["Z3_LIBRARY_PATH_OVERRIDE"] = formula_opt_lib("z3")
    ENV["Z3_SYS_Z3_HEADER"] = formula_opt_include("z3")/"z3.h"
    system "cargo", "install", "--no-default-features", *std_cargo_args(features: ["std"])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/wuppiefuzz version")

    (testpath/"openapi.yaml").write <<~YAML
      openapi: 3.0.0
    YAML

    output = shell_output("#{bin}/wuppiefuzz fuzz openapi.yaml 2>&1", 1)
    assert_match "Error: Could not extract server URL from API spec", output
  end
end
