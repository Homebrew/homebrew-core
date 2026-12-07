class MermanCli < Formula
  desc "Mermaid.js, but headless, in Rust"
  homepage "https://frankorz.com/merman/"
  url "https://github.com/Latias94/merman/archive/refs/tags/v0.12.2.tar.gz"
  sha256 "ba077563ddbb9da06f6822311a40bcc066446fd6277e83ffc1cf931702c1a90c"
  license any_of: ["MIT", "Apache-2.0"]

  bottle do
    manifest_sha256 "88756b464b2abb80b2fc0a9db99ae00914842bcbb5a5b1bb58df2b475a18b12d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "65c8b02e1eaae4c9ca3a20e16ea2798e1a395e00c5cffb2f8af8db548935fb5d"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "16809583bad62bc23b94aaa4bf70563d482c4594c3af0ba0c0f9bc100bebf249"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0b6fdb7a3a9de752f80776fb1deb96d5fc30b6e1dad9ecd39a6ee4166623dcb3"
    sha256 cellar: :any,                 arm64_linux:       "d2065d3c6d9eb5342ce704791a536159ae6d140c5a11b65c9cfcf894536af210"
    sha256 cellar: :any,                 x86_64_linux:      "2f51c35ee15072a5c62236df111424bc6be0c17fd58eeb010b50dc972f17c834"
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
