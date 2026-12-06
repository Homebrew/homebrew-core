class MermanCli < Formula
  desc "Mermaid.js, but headless, in Rust"
  homepage "https://frankorz.com/merman/"
  url "https://github.com/Latias94/merman/archive/refs/tags/v0.12.1.tar.gz"
  sha256 "0a42effa0bdf138fa40aa001a93da8c43086a674cd153eae4fd2f53370c7f97d"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "834f7404051b4f657812a4d7994bb14ecf7141e0ed1b477c96283f61b2a74045"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "55e82372f09bc3ebc55be99d2e85458c47ac9f3fa644df00f861b559bed9cd60"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4646a25304b7dbb7da88e98c2237d0c00d24e0e2118cc2639cca0ca35ce6e0f2"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "5d5d74103dc6e24e0ce963598710542aa10b8c56ddf25babb81e572bc8e6a9f5"
    sha256 cellar: :any,                 arm64_linux:       "19d8b52bac92797b0e36bc4ca5527967088727e7e31d308b17b5a8e8a0effea3"
    sha256 cellar: :any,                 x86_64_linux:      "4b869a22176df04862e06571378c5f7f675f1518235a5eabca82f9405b5e8236"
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
