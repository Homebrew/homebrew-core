class Dprint < Formula
  desc "Pluggable and configurable code formatting platform written in Rust"
  homepage "https://dprint.dev/"
  url "https://github.com/dprint/dprint/archive/refs/tags/0.66.1.tar.gz"
  sha256 "a8a8619fc9f99f3561d090b7e530c4ab6f1ce565ba51e2cd1b12083afb00bba2"
  license "MIT"
  head "https://github.com/dprint/dprint.git", branch: "main"

  bottle do
    manifest_sha256 "692e66ed721fba7152b4dbc59a9dcf7da2f1e511f34deed7312a2a8f733834f9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "519d7def727a012e897f038337255a1aa592d9b3c473806f27b120531e39d959"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "b225185ebd8719031fbde363faed3577190c449c7b9fae83c8499aad2c84c6fc"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "3332eca018e4effb4423f11442ef19557681f4479a2aef36fdf2e61615c41584"
    sha256 cellar: :any,                 arm64_linux:       "b784b2e8ee1ff8594a0406145bc11270c221b18d466563036e8840059cac34d1"
    sha256 cellar: :any,                 x86_64_linux:      "7a057331d91df96f7d2aa7a0948387d622a667d7fa9a67518f5c77d2f659e0c7"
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
