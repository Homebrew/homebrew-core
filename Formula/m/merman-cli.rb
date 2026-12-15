class MermanCli < Formula
  desc "Mermaid.js, but headless, in Rust"
  homepage "https://frankorz.com/merman/"
  url "https://github.com/Latias94/merman/archive/refs/tags/v0.12.4.tar.gz"
  sha256 "e00538b9e6c7362b996a2954d580e5d51c0955a3dce339c71c4f573753254e87"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "e0b092a149a611e9e31a6a30f32d32f216cd589bc3f8ac01402109a81343d767"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e637dab8d62cf6a8d7e9e8aa836481495c6c21cd998204e466a1d44b6fbc1b6b"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "6a8b7712a7bc6a5471e7c202563a1958ef5b070a9fbf422696bd3f720d6f6905"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "181e94d1f675051c505fcee1c4c7c7608773a811b85e90da26e86987360c947c"
    sha256 cellar: :any,                 arm64_linux:       "3f6ed0703dc14c4bcae6d875d7ef75adbb9b8c48aedcbb314783ed47dd5e46e0"
    sha256 cellar: :any,                 x86_64_linux:      "a835387c34087009ad14b8a3af10f71b56418fa56b4bc0a4729aacb2ba8f007f"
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
