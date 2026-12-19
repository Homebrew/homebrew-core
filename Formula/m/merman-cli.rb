class MermanCli < Formula
  desc "Mermaid.js, but headless, in Rust"
  homepage "https://frankorz.com/merman/"
  url "https://github.com/Latias94/merman/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "2eea75e3ac54577a36a07a019c11e2cdf0d7ab4a5acc47714a76bf91321a1df2"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "29a4d32ecc83aa3d6df8339797bb41ce739f870111c505ea890d56ca8d5d7a51"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "ee98c8a9bde7900f2f4ded93bba4c4de3fce3f7ac1c93b26d04d812678ad28c6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5108ad74ef8029f63db7e52d8447200cd8b8dc61d86aa67acdc09d3ed8b83df5"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e5c4e25f6c28cc36dd3e5271b57422ec8a8b430c6824ee3ff7c1b9ab60985e6d"
    sha256 cellar: :any,                 arm64_linux:       "3e0036e2a4a4e1d4aca9803abdbd2d6a24dc256bc6776b17d02be7acee6dbefe"
    sha256 cellar: :any,                 x86_64_linux:      "97c7248dbe16bfe977e66db698dcdc688122477d290d33cbe65ed2df14e8b9a2"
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
