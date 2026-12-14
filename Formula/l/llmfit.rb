class Llmfit < Formula
  desc "Find what models run on your hardware"
  homepage "https://github.com/AlexsJones/llmfit"
  url "https://static.crates.io/crates/llmfit/llmfit-1.1.24.crate"
  sha256 "877494d1b165090b1cfc19cfb4cc02008761fb7fe6d00297d550ea9d7439f62a"
  license "MIT"
  head "https://github.com/AlexsJones/llmfit.git", branch: "main"

  bottle do
    manifest_sha256 "378f67bddb54c595e6273965f50242efed2b1694780a7e222bdf11f9edc6a63a"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "a366a9412040dcce63ce7aee6f6eaeb97db60e2f09588ba72e14f666eff750b0"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "3d3c6bb0562db2cecea6e56fa3124de38b1d627c3c6af0f75d8881d7178d825d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0d24c6fc54c7b43a441af4e371c37a651aec5ac84b648d66cb7698ce473758b9"
    sha256 cellar: :any,                 arm64_linux:       "4e2ddd28a30085aa350587546c6b4cbf7525012f77a86a903bcf17969081a3b0"
    sha256 cellar: :any,                 x86_64_linux:      "ad1dd623ab928c4b6fb7719506f450c192a2b7693d2a4adf54dcc23d4ceb6be8"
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
