class WasmBindgen < Formula
  desc "Facilitating high-level interactions between Wasm modules and JavaScript"
  homepage "https://wasm-bindgen.github.io/wasm-bindgen/"
  url "https://static.crates.io/crates/wasm-bindgen-cli/wasm-bindgen-cli-0.2.132.crate"
  sha256 "75da47e7b32e4886c53c0eb1e468e7d7b268590e0d96c8a9c3a714e0618156c9"
  license any_of: ["Apache-2.0", "MIT"]
  head "https://github.com/wasm-bindgen/wasm-bindgen.git", branch: "main"

  bottle do
    manifest_sha256 "80ebd2b7183efff5e619e8ed6226b478de183f64f862159adebda56a3f74aaf7"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "44e2d29509f13c2bcda2a1905865d2f638943c4b5f6c9e7605a1de59cf40c042"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "49991736b3a5cf4e0dd6f52af5ae59f67ee608c9155f4e048d6b457e496571e1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "638ff704bb797904e35fd110ffd6a7c55236ba140868b2f5bdc4bebd1ae02a6c"
    sha256 cellar: :any,                 arm64_linux:       "15e6a5bd9a992b5dd9a7e91c18d8590caf2794fda7f96407f1231eb7f3130c19"
    sha256 cellar: :any,                 x86_64_linux:      "4931ead75d418e87cd01abc898835a5505cde8c9bd3d8636a4b600e6e2c1db30"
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
