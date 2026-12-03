class WasmTools < Formula
  desc "Low level tooling for WebAssembly in Rust"
  homepage "https://github.com/bytecodealliance/wasm-tools"
  url "https://github.com/bytecodealliance/wasm-tools/archive/refs/tags/v1.264.0.tar.gz"
  sha256 "7e5377e651a477f7353030fba84b05d1c03673cb7d3c20cba799cc6009b653f9"
  license any_of: [
    { "Apache-2.0" => { with: "LLVM-exception" } },
    "Apache-2.0",
    "MIT",
  ]
  compatibility_version 1
  head "https://github.com/bytecodealliance/wasm-tools.git", branch: "main"

  livecheck do
    url :stable
    regex(/^v?(\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "fd65eb261b185c5b99fae093e1d67f92c487e1da8e2f3c71517b14725f5aed54"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8d8f5f08823d9fdda178989dbddd7fb5bd7d24d7a001b75d0fe5e85e9b68511c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fb94d9b6922ec224ca710753e5bc65342e8f41cff4226a44a186a35c2feb9d44"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d5ec651344d8a6bdf2ef1a7cf3a2cd654a633eba409e3c14d3e8ff0a36bc268e"
    sha256 cellar: :any,                 arm64_linux:       "f54cf9c07d2be5d7ed18b6ad1a0c3bfec213ce8b77a9dc63a189f211facb9fc3"
    sha256 cellar: :any,                 x86_64_linux:      "c210764f7d6ed06088f2e4210877491b5825eda60884a122b0f5c4582e9ec0be"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"wasm-tools", "completion", shells: [:bash, :fish, :pwsh, :zsh])
  end

  test do
    wasm = ["0061736d0100000001070160027f7f017f030201000707010373756d00000a09010700200020016a0b"].pack("H*")
    (testpath/"sum.wasm").write(wasm)
    system bin/"wasm-tools", "validate", testpath/"sum.wasm"

    expected = <<~WASM
      (module
        (type (;0;) (func (param i32 i32) (result i32)))
        (export "sum" (func 0))
        (func (;0;) (type 0) (param i32 i32) (result i32)
          local.get 0
          local.get 1
          i32.add
        )
      )
    WASM
    assert_equal expected, shell_output("#{bin}/wasm-tools print #{testpath}/sum.wasm")
  end
end
