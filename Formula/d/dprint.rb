class Dprint < Formula
  desc "Pluggable and configurable code formatting platform written in Rust"
  homepage "https://dprint.dev/"
  url "https://github.com/dprint/dprint/archive/refs/tags/0.66.0.tar.gz"
  sha256 "3b09ea0061bfb94ef1980a2b0a2af4383d328ccb420454a72c7b8898ef5c9c96"
  license "MIT"
  head "https://github.com/dprint/dprint.git", branch: "main"

  bottle do
    manifest_sha256 "7fa65239d8678f581e620ac3f934ce61c75e946744e93f7f968715c67061b162"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ca08b4bf7a4f252e6d1a3982e2b7270311c95c4ebfe2f88e3e9170ff4a5afc55"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "66e67052fa62325827971f4ba9b1b761fa8a1a6d57b2ceb04c1b8ef4bb4739c5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8e340c27cc65f6b0aa4c3b01b4ec90fe55716e4ab295ad051bd964b3bb94e1c6"
    sha256 cellar: :any,                 arm64_linux:       "42a1383e47bb72fc08b30580c23ba1374b732ee37fa606b101dfffa687f60898"
    sha256 cellar: :any,                 x86_64_linux:      "6ed37f056a2cea00b68cda567f0257ac54392bb82c6fef1460ad056b403f815b"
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
