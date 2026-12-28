class Scooter < Formula
  desc "Interactive find and replace in the terminal"
  homepage "https://github.com/thomasschafer/scooter"
  url "https://github.com/thomasschafer/scooter/archive/refs/tags/v0.11.0.tar.gz"
  sha256 "e2768b73ca145b908afd9c0299f0883144b9b38afaa638466e2fa2db3becd988"
  license "MIT"
  head "https://github.com/thomasschafer/scooter.git", branch: "main"

  bottle do
    manifest_sha256 "31d7e4b1f801e417e3b1f39d94c445ee12d37feb1ebbfaefe8748dd75f3a4a3f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "537b0f3adeebba7eafbbbb161d43723665bb6987202e362615b4247c2e1d590c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "5a5fd9a25aaa2b533ecacfb4bc915b5a9917407dda144f3e4d1f8c04d6e51f0b"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "012e94d1be24594af92e0eaf05e90946168aa641ef28f3299798c76493559e40"
    sha256 cellar: :any,                 arm64_linux:       "2f8c886cf2c5a4e0ddcfb1ec28456d69016ce8dd84bdde62bb417426787af7e5"
    sha256 cellar: :any,                 x86_64_linux:      "9517b07e56cddcc5be5538c7d4a2d1e30691668761aaaf4c33cee00110914adb"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "scooter")
  end

  test do
    # scooter is a TUI application
    assert_match "Interactive find and replace TUI.", shell_output("#{bin}/scooter -h")
  end
end
