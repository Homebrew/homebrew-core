class Ryl < Formula
  desc "Fast YAML linter and formatter written in Rust"
  homepage "https://ryl-docs.pages.dev"
  url "https://github.com/owenlamont/ryl/archive/refs/tags/v0.30.1.tar.gz"
  sha256 "91eca1ba45b2694cb0f499e1962329b2cd32a7a4227c6d71cc7e4ef1669853dd"
  license "MIT"

  bottle do
    manifest_sha256 "3b7685214462491aef38fe2430097cf86ff128d340183853670ba03e798f44c4"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "183f9ec627ccbdcf44863b090365f472a478e9c889dd964663c40cfc7f326586"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c21022bfc7c17b3ae014ee3f63349f45a696e935759b3a6d4ab335940eab57d8"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8ed171d5cfb9731b7e524ffa13a388b8a06b53bfe6d46caa8da74865edb15b0a"
    sha256 cellar: :any,                 arm64_linux:       "91de74d4a5cf585eaef6f6822b83d0ae04c4008fb338abf34a48c7822e10d290"
    sha256 cellar: :any,                 x86_64_linux:      "6461782844944f3854d278f5714b5b5880056071385c1471c4e6eb910cd851b5"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
    generate_completions_from_executable(bin/"ryl", "--generate-completions")
  end

  test do
    (testpath/"valid.yaml").write <<~YAML
      %YAML 1.2
      ---
      ...
    YAML
    system bin/"ryl", "check", "--enable", "ALL", "valid.yaml"
  end
end
