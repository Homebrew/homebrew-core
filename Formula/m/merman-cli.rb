class MermanCli < Formula
  desc "Mermaid.js, but headless, in Rust"
  homepage "https://frankorz.com/merman/"
  url "https://github.com/Latias94/merman/archive/refs/tags/v0.12.3.tar.gz"
  sha256 "e6793afabd8ac8fec0e70045d816855d98f10f8be9d3ff95705226ea68a474ea"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "c8be8ebe62f46a232e981808ef621c2a6b86900e69aff5ec5bd103012f997536"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "cbad7cdc110efc9c769527f57a1f83a67957e087ec5b8fefa86e3eab067ae3b3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "030a040c8b7b6c727fbbc060a995723686c9e35b7d9560ea75a84ea194663efa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "093050ddd0772308936b9e0b22f00a3e7292667be3d95cd7710869d803ff6987"
    sha256 cellar: :any,                 arm64_linux:       "71693171caf910a4e950717a46ae9f990d0598bfa02ce21864a1dced60418236"
    sha256 cellar: :any,                 x86_64_linux:      "5f38d0081437f9fd00ac4316606c0fff84aa540a2f72334d520dd9a723151672"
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
