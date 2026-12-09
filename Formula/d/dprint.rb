class Dprint < Formula
  desc "Pluggable and configurable code formatting platform written in Rust"
  homepage "https://dprint.dev/"
  url "https://github.com/dprint/dprint/archive/refs/tags/0.66.3.tar.gz"
  sha256 "9c083d91886f3f57b241630579193c431f08c1928e8d2cb0b02120e27a5b3cfc"
  license "MIT"
  head "https://github.com/dprint/dprint.git", branch: "main"

  bottle do
    manifest_sha256 "fe15a0bf8cf5dc67819b1b3eb91de731755a21bcdf55128aa06d6b2b3bd11586"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ef39c63854256f19529d1046171db7ad76524324bf3e852b7b7657b65cd2374d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "7c93104a9cc2fc326ee8e05b0197019547fca563ffb508bcb39e67dff84278ec"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "015f8ca6f6212221e556e1980cad57fd32a2c5ae2d503fcf4053b8cd2db135f5"
    sha256 cellar: :any,                 arm64_linux:       "929187383e65fb983614ea92ae4f6d47eca6d2d0539606e69c5d08cf13f4603d"
    sha256 cellar: :any,                 x86_64_linux:      "2edc15da91bdcf252b6321a76683e4d0c09b1de0c667043ee15be4302775f89c"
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
