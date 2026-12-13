class Dprint < Formula
  desc "Pluggable and configurable code formatting platform written in Rust"
  homepage "https://dprint.dev/"
  url "https://github.com/dprint/dprint/archive/refs/tags/0.67.1.tar.gz"
  sha256 "65e13184be346ae3ee55044842c286dd6c9fb97df892fcd64113479307e9b69d"
  license "MIT"
  head "https://github.com/dprint/dprint.git", branch: "main"

  bottle do
    manifest_sha256 "5fcde9d2ba5fb00b90de894497464192529ffce2754aa75d19982078ba02f0c5"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "27bc5d978bc80b6d1151ccc5a9b1c1dd234392c488477698ffd33ef11d9be6f5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "ac1a613c2a210a38c72c1f9e3e166e54d88ec61c17efb340995be8dca439bada"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dacec44d8057a09b53aeb45b1ee0ce7c1535a181be2a6439d2701cc5000e07cc"
    sha256 cellar: :any,                 arm64_linux:       "4f023b76beb1cec2dd63edb62f6f73dd723c885a8c547e124c61cde65956fbf2"
    sha256 cellar: :any,                 x86_64_linux:      "4c53866988b0051a7b12e606bd54d5b60b61552194212a7a9d6a484fcace74df"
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
