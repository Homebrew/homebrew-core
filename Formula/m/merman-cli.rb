class MermanCli < Formula
  desc "Mermaid.js, but headless, in Rust"
  homepage "https://frankorz.com/merman/"
  url "https://github.com/Latias94/merman/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "2eea75e3ac54577a36a07a019c11e2cdf0d7ab4a5acc47714a76bf91321a1df2"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "09e5825b16f352c56c90f701c3b65a31af936ce7126cdaf4600d6cd073f83720"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "21b79ed6f51ed4011fd3286608645fd0a2b435345bc39638d130618dfecd4b71"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cecb76901d0f565829a018263e53bd5844a18d6192e2504ca2566ff45de15fa9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f682317942060da72d6302762b26322a3a6cd99451a3d6ae1602fb27c69013e5"
    sha256 cellar: :any,                 arm64_linux:       "72fefa9431be57b1e7d06475f31224991fb7911903dc520b500f02bb9bd7336e"
    sha256 cellar: :any,                 x86_64_linux:      "4d7058f0e31c2d2bcf64e099b494cb7b7939ea216279ecb7db1dac29ae7d7d9a"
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
