class WasmPack < Formula
  desc "Your favorite rust -> wasm workflow tool!"
  homepage "https://wasm-bindgen.github.io/wasm-pack/"
  url "https://github.com/wasm-bindgen/wasm-pack/archive/refs/tags/v0.15.2.tar.gz"
  sha256 "2ed51291287a3a437855cc0932b2139e3680ff5838ff0b01e0bc7a793600223b"
  license any_of: ["Apache-2.0", "MIT"]
  compatibility_version 1
  head "https://github.com/wasm-bindgen/wasm-pack.git", branch: "master"

  bottle do
    manifest_sha256 "3d5e43f89e98f83fcedf3c26daae9702c085e8f1f98a006f995a2959551cde27"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9185cf004f9e77e9a0feb07c8aba7cbd215c65c2c0c5b1a120bb0671d3ce3a94"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b659482b90a5933cc417aa3a0b474494ff2c533c2f20d70cfc50ef72681f3dae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "97cb5d3ec430aaf20cfaa08f02e7fd0ffd1614aaae2a0955699eef7c67319b0e"
    sha256 cellar: :any,                 arm64_linux:       "124ccfc82cab52d61966d3f0b1d7dbeb84d5849585674eb4edb212824ce84fb3"
    sha256 cellar: :any,                 x86_64_linux:      "387475e6035f4ffa7cdcf6eb37131a744e5d87947a9b5d22a54ea9c523e599d8"
  end

  depends_on "cmake" => :build
  depends_on "rust" => :build
  depends_on "rustup" => :test

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match "wasm-pack #{version}", shell_output("#{bin}/wasm-pack --version")

    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "stable"

    # Prevent Homebrew/CI AArch64 CPU features from bleeding into wasm32 builds
    ENV.delete "RUSTFLAGS"
    ENV.delete "CARGO_ENCODED_RUSTFLAGS"

    # Explicitly enable reference-types to resolve "failed to find intrinsics" error
    ENV.append_to_rustflags "-C target-feature=+reference-types"

    system bin/"wasm-pack", "new", "hello-wasm"
    system bin/"wasm-pack", "build", "hello-wasm"
    assert_path_exists testpath/"hello-wasm/pkg/hello_wasm_bg.wasm"
  end
end
