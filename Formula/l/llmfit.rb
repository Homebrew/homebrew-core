class Llmfit < Formula
  desc "Find what models run on your hardware"
  homepage "https://github.com/AlexsJones/llmfit"
  url "https://static.crates.io/crates/llmfit/llmfit-1.1.28.crate"
  sha256 "73a9ba19f2f6a23d272c05da8aac62beb9c38da263536c10cdf341dd93f7844e"
  license "MIT"
  head "https://github.com/AlexsJones/llmfit.git", branch: "main"

  bottle do
    manifest_sha256 "7454d0241af3dc4a382cf8f21c8ad92af11fd18cd039f50bbed471bf3e24bbab"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "26e98662a199857efb5887a1bcc4a33cd2e0bcbabbef06f9eb74728f1eb018ef"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "239fb667d75c277d571583e8f48d65c9bfdeeb19139a8ce53d8f55315f60ebdf"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "2cdf41e641bcc064a5c850a78c02319a8fbde77750d49c9f5da4ba020427b720"
    sha256 cellar: :any,                 arm64_linux:       "897fa65d5f9cfcdcb9e2dfb903123e9404103c252d7d1538acc40d6321ee8e71"
    sha256 cellar: :any,                 x86_64_linux:      "d3560a95bfff38271e307ead9b454aeb1c7f17f94538c8eecb4fc82023ca942d"
  end

  depends_on "rust" => :build

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", "--locked"
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/llmfit --version")
    assert_match(/Found \d+ model\(s\)/i, shell_output("#{bin}/llmfit search llama"))
  end
end
