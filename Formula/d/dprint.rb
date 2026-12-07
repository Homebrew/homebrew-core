class Dprint < Formula
  desc "Pluggable and configurable code formatting platform written in Rust"
  homepage "https://dprint.dev/"
  url "https://github.com/dprint/dprint/archive/refs/tags/0.66.2.tar.gz"
  sha256 "7c900386a06e9b7bf57741015e5cbbac62d5454bafea8ca52df8d667cd4e593d"
  license "MIT"
  head "https://github.com/dprint/dprint.git", branch: "main"

  bottle do
    manifest_sha256 "737baae4b945c3bd6c189b7bdfde4893eab0f10418fae9db0cf86e2cdb4c21de"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "636c4788326c62b36304801786d9e79294faee8454e9764f6bc05f93374ad4ba"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "54ded7dcbac31932dbe1ecc79cd4dcbeac41efd29a7b261141180d714f3b781c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "df0c014dbaddf60e4dbb974d0a6031c39e58a1fd9aee6c6daa382d3991902f1e"
    sha256 cellar: :any,                 arm64_linux:       "30a0711712bc76c5b34fd953391fd987b512044490c45207dab7dca0ef19eb22"
    sha256 cellar: :any,                 x86_64_linux:      "b23a12c84b543f7ce122b063a5a8f92edda86dcb6d1b6b93a8d75e30cd080348"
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
