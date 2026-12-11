class Ekphos < Formula
  desc "Terminal-based markdown research tool inspired by Obsidian"
  homepage "https://ekphos.nostacks.xyz/"
  url "https://github.com/nostacks/ekphos/archive/refs/tags/v0.60.50.tar.gz"
  sha256 "b5a0726978cebe61744152c64255880e38fb30259b95ff30f78e6b2026bccf46"
  license "MIT"
  head "https://github.com/nostacks/ekphos.git", branch: "main"

  bottle do
    manifest_sha256 "6a09e62819026b9600800e95b916a40b511cdbac3c627ca91dc0253205111681"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "39a28a66e5fce7d47845724a95a23dc9b3bb623f5517e5a9eabdc4154d3e93d3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "29cd8426e72bd8ea594a002fcf4615a701c6c45dadd08bc4ea6ba7f7aa39c5ae"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f0eb4214a097a7d82a1746cc801eaa002dc5ae7ddcaac56b1d19ff40f6d0506c"
    sha256 cellar: :any,                 arm64_linux:       "91423a5e007eb1a109ae27f20a6f3db88449fa99c3bb4432ac3a3b62cfde9d7a"
    sha256 cellar: :any,                 x86_64_linux:      "6a2b3a1a352bd8619a1cbfc5e46bed2aaa20ba0e8ddf0cb80d43bea448741e2d"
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
    # ekphos is a TUI application
    assert_match version.to_s, shell_output("#{bin}/ekphos --version")

    assert_match "Resetting ekphos configuration...", shell_output("#{bin}/ekphos --reset")
  end
end
