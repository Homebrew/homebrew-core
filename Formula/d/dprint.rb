class Dprint < Formula
  desc "Pluggable and configurable code formatting platform written in Rust"
  homepage "https://dprint.dev/"
  url "https://github.com/dprint/dprint/archive/refs/tags/0.67.2.tar.gz"
  sha256 "222c312197aadc92e9318733376f98414d0df204f93fce2dd48280b0e6b475a6"
  license "MIT"
  head "https://github.com/dprint/dprint.git", branch: "main"

  bottle do
    manifest_sha256 "1068b5d9b9e65e434c6269d8c7bac7832a23d8180babd46b375754a8984b70fc"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c30e77e02c35df458414ffd1aa6c2a69ff9d73379da3ea5d3e192441fc69fd44"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3df3c59cb94ae23e62b879d0bea88ca071c06afeac26a5d2d11512e866348bbd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "d40ac593e9fc83c8f68e495ed66d0d1a2781fe26e70b1710ef6921d63d01020b"
    sha256 cellar: :any,                 arm64_linux:       "5fd5a7258062d13bf48abf645d412e9100a3034ea546227fc618b2873586ceb2"
    sha256 cellar: :any,                 x86_64_linux:      "cee0ac95cc5f32eb05e28d095c59df2a4a0f13641a5a4a2c72433336c0c4c79e"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "xz" # required for lzma support

  # Test downloads dprint formatter plugins
  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV.append_to_rustflags "-C link-arg=-Wl,-undefined,dynamic_lookup" if OS.mac?

    system "cargo", "install", *std_cargo_args(path: "crates/dprint")
    generate_completions_from_executable(bin/"dprint", "completions")
  end

  test do
    (testpath/"dprint.json").write <<~JSON
      {
        "$schema": "https://dprint.dev/schemas/v0.json",
        "projectType": "openSource",
        "incremental": true,
        "typescript": {
        },
        "json": {
        },
        "markdown": {
        },
        "rustfmt": {
        },
        "includes": ["**/*.{ts,tsx,js,jsx,json,md,rs}"],
        "excludes": [
          "**/node_modules",
          "**/*-lock.json",
          "**/target"
        ],
        "plugins": [
          "https://plugins.dprint.dev/typescript-0.44.1.wasm",
          "https://plugins.dprint.dev/json-0.7.2.wasm",
          "https://plugins.dprint.dev/markdown-0.4.3.wasm",
          "https://plugins.dprint.dev/rustfmt-0.3.0.wasm"
        ]
      }
    JSON

    (testpath/"test.js").write("const arr = [1,2];")
    system bin/"dprint", "fmt", testpath/"test.js"
    assert_match "const arr = [1, 2];", File.read(testpath/"test.js")

    assert_match "dprint #{version}", shell_output("#{bin}/dprint --version")
  end
end
