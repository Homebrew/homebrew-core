class WasmBindgen < Formula
  desc "Facilitating high-level interactions between Wasm modules and JavaScript"
  homepage "https://wasm-bindgen.github.io/wasm-bindgen/"
  url "https://static.crates.io/crates/wasm-bindgen-cli/wasm-bindgen-cli-0.2.131.crate"
  sha256 "cc6df67c66b7f5a9a0194f1568fae92b9f74c6e405e2da12c083616d4f13a6fc"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/wasm-bindgen/wasm-bindgen.git", branch: "main"

  bottle do
    manifest_sha256 "22739cb3388a0e15ef5e09b50913f08e0398e4c5d0379e0fe0470940d6ceab59"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e976fd8a79c0c16772ff7def6458055f45d3543810ea57cbbd6f3b0c5406465c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c2424ca200e5410daa729507493f96fad26a789a56411505b73dfc0b79dff626"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "510761151aa4f02e5f4145cf97a20b1d8a94ef0f252f96aa1ae0104d845d5a8b"
    sha256 cellar: :any,                 arm64_linux:       "2988664392c394c299e72ab0214c98e4ecf68c7d21711e95af9bbb95d0145882"
    sha256 cellar: :any,                 x86_64_linux:      "c036da0c4a91d7543e28abbea6784e4da7b491639c7e53ecccb01e1a7e333937"
  end

  depends_on "rust" => :build
  depends_on "node" => :test
  depends_on "rustup" => :test

  allow_network_access! :test

  def fetch
    system "cargo", "generate-lockfile" if build.head?
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    path = build.head? ? "crates/cli" : "."
    system "cargo", "install", *std_cargo_args(path:)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/wasm-bindgen --version")

    (testpath/"src/lib.rs").write <<~RUST
      use wasm_bindgen::prelude::*;

      #[wasm_bindgen]
      extern "C" {
          fn alert(s: &str);
      }

      #[wasm_bindgen]
      pub fn greet(name: &str) {
          alert(&format!("Hello, {name}!"));
      }
    RUST
    (testpath/"Cargo.toml").write <<~TOML
      [package]
      authors = ["The wasm-bindgen Developers"]
      edition = "2021"
      name = "hello_world"
      publish = false
      version = "0.0.0"

      [lib]
      crate-type = ["cdylib"]

      [dependencies]
      wasm-bindgen = "#{version}"
    TOML
    (testpath/"package.json").write <<~JSON
      {
        "name": "hello_world",
        "version": "0.0.0",
        "type": "module"
      }
    JSON
    (testpath/"index.js").write <<~JS
      globalThis.alert = console.log;
      import { greet } from './pkg/hello_world.js';

      greet('World');
    JS

    # Show that we can use a different toolchain than the one provided by the `rust` formula.
    # https://github.com/Homebrew/homebrew-core/pull/134074#pullrequestreview-1484979359
    ENV.prepend_path "PATH", formula_opt_bin("rustup")
    system "rustup", "set", "profile", "minimal"
    system "rustup", "default", "stable"
    system "rustup", "target", "add", "wasm32-unknown-unknown"

    # Prevent Homebrew/CI AArch64 CPU features from bleeding into wasm32 builds
    ENV.delete "RUSTFLAGS"
    ENV.delete "CARGO_ENCODED_RUSTFLAGS"

    # Explicitly enable reference-types to resolve "failed to find intrinsics" error
    ENV.append_to_rustflags "-C target-feature=+reference-types"
    system "cargo", "build", "--target", "wasm32-unknown-unknown", "--manifest-path", "Cargo.toml"
    system bin/"wasm-bindgen", "target/wasm32-unknown-unknown/debug/hello_world.wasm",
                              "--out-dir", "pkg", "--reference-types"

    output = shell_output("node index.js")
    assert_match "Hello, World!", output.strip
  end
end
