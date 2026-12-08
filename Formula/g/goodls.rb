class Goodls < Formula
  desc "CLI tool to download shared files and folders from Google Drive"
  homepage "https://github.com/tanaikech/goodls"
  url "https://github.com/tanaikech/goodls/archive/refs/tags/v3.5.0.tar.gz"
  sha256 "c59e1ef97d8e4b855aebfa6c47326d3d79efae2ca76a312e52d431adb28b681d"
  license "MIT"
  head "https://github.com/tanaikech/goodls.git", branch: "master"

  bottle do
    manifest_sha256 "be0667c9ccbdf430a8d37910fb8d34af647a4d20deae8e775ae9531ef8e59a34"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "79d3b7a44bc0b05dda43edf026bd38c681bb16db55369c1e65198c43349d99aa"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "79d3b7a44bc0b05dda43edf026bd38c681bb16db55369c1e65198c43349d99aa"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "79d3b7a44bc0b05dda43edf026bd38c681bb16db55369c1e65198c43349d99aa"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a660c5a126c7e78ab884ba8dbf4b1525f214852ddf3fba5ee6976382cde5c103"
    sha256 cellar: :any,                 x86_64_linux:      "0aec7137f52f4d31696e1babe893c2203b01555e5f5c49cb2430bdd76f019892"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "./cmd/goodls"
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/goodls --version")

    output = shell_output("#{bin}/goodls -u https://drive.google.com/file/d/1dummyURL 2>&1", 1)
    assert_match "URL is wrong", output
  end
end
