class MermanCli < Formula
  desc "Mermaid.js, but headless, in Rust"
  homepage "https://frankorz.com/merman/"
  url "https://github.com/Latias94/merman/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "1d43ae2ad618f62df618a89744676dd72164d8cb68af6948de44b04ec90cf13d"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "45b6214afa3b2fcf676fca890c43cfd76f07a7f3943b31144a76df5dd83a3a84"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "012818dbaadcfc00e2e48625fe1040eeb66ade85e54c16cf8d7a598b4305005b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "98fdba2bba8ad98ed96b3366205a4e59e8914dff2c1459776293e7aacca9aef1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4ce3ab6b6f1657aedbf93165ce357b6ee89af899e2fb7eb001cc180cda622e51"
    sha256 cellar: :any,                 arm64_linux:       "917b4fae16c01797fcb8a752d4997e6bbbeb849e8c24b2d982d05e5bc9296bf6"
    sha256 cellar: :any,                 x86_64_linux:      "e5a912271705085d04389ab26da5abb9301f22c5d060c9b0f6fe3bcc305facc6"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/merman-cli", features: %w[math network-icons])

    generate_completions_from_executable(bin/"merman-cli", "completion", shells: [:bash, :zsh, :fish, :pwsh])
    man1.install Dir["crates/merman-cli/assets/man/*.1"]
  end

  test do
    mermaid = <<~MMD
      flowchart TD
        A[Start] --> B{Decision}
        B -->|Yes| C[Do thing]
        B -->|No| D[Do other thing]
    MMD
    testdata = testpath/"sample.mmd"
    testdata.write(mermaid)
    assert_match "svg", shell_output("#{bin}/merman-cli render --format svg --output - #{testdata}")
  end
end
