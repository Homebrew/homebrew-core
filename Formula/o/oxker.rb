class Oxker < Formula
  desc "Terminal User Interface (TUI) to view & control docker containers"
  homepage "https://github.com/mrjackwills/oxker"
  url "https://github.com/mrjackwills/oxker/archive/refs/tags/v0.14.0.tar.gz"
  sha256 "d4da96238dd8769cfebb56537ceb51de70638637fc2efbe480cf3abe84480ace"
  license "MIT"
  head "https://github.com/mrjackwills/oxker.git", branch: "main"

  bottle do
    manifest_sha256 "6c1a3784c66da2229d00b95e7552bc1a67f72111918837c4fafc31870bb5aca3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fc2b1bda0d02c6a189b4dc39cc3573b026918d19b7343440b0e5ac51a2afe874"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "fef2013b03ba4f0312dbdfd5dbb238872f6c7581ab6b2357cb9d2db00e8a5d75"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "93c4e35a92ed48a1b3273db91b317c0fff6b2423ad0043bf0c859f559b8f7f21"
    sha256 cellar: :any,                 arm64_linux:       "872b954191ba5bf34c3a31a839f3834840e30daccc554f58d0e77ab64ccc7c3b"
    sha256 cellar: :any,                 x86_64_linux:      "168c1ea85d191046706bfae77daa6e431a2b11380472ef62a23ef721457c21f7"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/oxker --version")

    assert_match "a value is required for '--host <HOST>' but none was supplied",
      shell_output("#{bin}/oxker --host 2>&1", 2)
  end
end
