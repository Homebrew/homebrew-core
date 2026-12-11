class Wasmer < Formula
  desc "Universal WebAssembly Runtime"
  homepage "https://wasmer.io"
  url "https://github.com/wasmerio/wasmer.git",
    tag:      "v7.6.0",
    revision: "5684dea91d0d2d70d13ba667b77dcb2ff5ea123c"
  license "MIT"
  head "https://github.com/wasmerio/wasmer.git", branch: "main"

  bottle do
    manifest_sha256 "ee4054ddfb740bab4786430ff02df9b262d3e081a69529871cfbe22b6190eacd"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a7cf4ca8a679b5adc397c5ce08375258dd5712ddd2a035e02e49621fa4fbc846"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "d1aeac60212fb071c49e660b469e5f97cb85a97920f845f800c6a92b5549c5e5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "92b286eb74614c22a02496518fe5517ed6a8b3cc283cf6da29438228107afa3e"
    sha256 cellar: :any,                 arm64_linux:       "39ef1c795b5104d26283beafbc5c76546f554e9a35f0949e47f07775c07eea94"
    sha256 cellar: :any,                 x86_64_linux:      "126a9c036c147c30d26fbb18d477980c2155d3e27630b52c7528a634a810c322"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "wabt" => :build

  on_linux do
    depends_on "libxkbcommon"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "lib/cli", features: "cranelift")

    generate_completions_from_executable(bin/"wasmer", "gen-completions")
  end

  test do
    wasm = ["0061736d0100000001070160027f7f017f030201000707010373756d00000a09010700200020016a0b"].pack("H*")
    (testpath/"sum.wasm").write(wasm)
    assert_equal "3\n",
      shell_output("#{bin}/wasmer run #{testpath}/sum.wasm --invoke sum 1 2")
  end
end
