class MermanCli < Formula
  desc "Mermaid.js, but headless, in Rust"
  homepage "https://frankorz.com/merman/"
  url "https://github.com/Latias94/merman/archive/refs/tags/v0.13.1.tar.gz"
  sha256 "1d757307a6e99aa4dd66110def278406dfd79c16c06fdfe36d0c2e440b664ec7"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "8a23e1ad39c98f6abed47948270e01c4361d149ee9033e12e9a4aa784d2c6abe"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "c7a7e7ad348a34e072c2e64691e509e18906d8e63eb5047cc000f6c03670977b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "89ca84f31f2351320cc5b0be45431eeaac5109ff2372b633bd176f51abd3c029"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "497976abdf36083ae755c711750b61ad37699c95b9aef1167f6580e29113128e"
    sha256 cellar: :any,                 arm64_linux:       "7a3191e7bf984c9403bf2ed04922144ae84871acf934a57f5cfcc86317ea5522"
    sha256 cellar: :any,                 x86_64_linux:      "243f03be897b1bef28534950fee121ca4ecb2c9d959e9bbb8c8c385096d2dd8a"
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
