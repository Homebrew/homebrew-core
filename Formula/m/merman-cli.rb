class MermanCli < Formula
  desc "Mermaid.js, but headless, in Rust"
  homepage "https://frankorz.com/merman/"
  url "https://github.com/Latias94/merman/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "665dbb14494ab7c039b884fd930ca375651d205463376b3d8813a09b67a19c49"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "6b81506279520992eb1e656ea358acbc887001806eda67db8153d41b5f7e5d0f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5330e43ccdb0743986641283b9714236c012e99f50aa38570c1023098278c51a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a49df79b8ebd490fc239e74215b38fe54b3d163b71d59cebbc8f494ba5db73fb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cd638620aaec33c68532f3afbad05dfa08e172fe42718baa273c744a82cbc120"
    sha256 cellar: :any,                 arm64_linux:       "64401712f8b355707851e610602de9de11631e3549d1ee5bc6bf9b76e3298744"
    sha256 cellar: :any,                 x86_64_linux:      "e00b2d13df8bfd4d0b3b8bb909a8fe9d61ea6097e75882400f2d2f2ce0d62208"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/merman-cli")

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
