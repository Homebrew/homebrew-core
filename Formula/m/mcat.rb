class Mcat < Formula
  desc "Terminal image, video, directory, and Markdown viewer"
  homepage "https://github.com/Skardyy/mcat"
  url "https://github.com/Skardyy/mcat/archive/refs/tags/v0.8.0.tar.gz"
  sha256 "6e8f859205cdb4aab962f9514a438a63b23c2f2ac6aa141cdb10a7e6bf95900c"
  license "MIT"
  head "https://github.com/Skardyy/mcat.git", branch: "main"

  bottle do
    manifest_sha256 "4c86fa550f2d230c6499dd2183bd711904a70329eb811fc52ab77cc46d5c0616"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "57577022b6b371175c1d7efa61c93c13d03dca2dc33293e9547de8df393efcb6"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "c5f6e43b2c6379043757bae125aec8ce78f6ab581a1e99c429973a3fa1d8d5f1"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "20063cea8896ea2597fb2c50d5555a8a2e1bf84f858920f579ef227863842b62"
    sha256 cellar: :any,                 arm64_linux:       "a2bc892dec5bca168a699b0c23ad2cb266e5ac475dd9e871500c6d20ee390fbe"
    sha256 cellar: :any,                 x86_64_linux:      "6a077334dedfb87e8a57aac74e554a540473224e6ec5da4eed0aadde244b31fa"
  end

  depends_on "rust" => :build

  conflicts_with "mtools", because: "both install `mcat` binaries"

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/core")

    generate_completions_from_executable(bin/"mcat", "--generate", shells: [:bash, :zsh, :fish, :pwsh])
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/mcat --version")

    (testpath/"test.md").write <<~MD
      # Hello World

      This is a **test** of _mcat_!
    MD

    output = shell_output("#{bin}/mcat #{testpath}/test.md")
    assert_match "# Hello World\n\nThis is a **test** of _mcat_!", output
  end
end
