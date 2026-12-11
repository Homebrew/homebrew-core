class Ekphos < Formula
  desc "Terminal-based markdown research tool inspired by Obsidian"
  homepage "https://ekphos.nostacks.xyz/"
  url "https://github.com/nostacks/ekphos/archive/refs/tags/v0.60.30.tar.gz"
  sha256 "e034129b3f1b11b47472a15af3d7ccc2cb6ad2fca72aecef41fa86e969851377"
  license "MIT"
  head "https://github.com/nostacks/ekphos.git", branch: "main"

  bottle do
    manifest_sha256 "ff96c06177a5820915c541293654721f1240c7cfdcf81b5666b396a995adb96d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "019a3bbf7fead0eb0c1dcc6293fff8b1978ffadac07739acfe9ebadd1af8e1a3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "de653947f88fb054428d5910f74537f69d0fb9e40cde0ceee03bd4745bfef628"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "61ccca36aaddd3f303429d529a6d0d22f70520a0df316f60782fb334513d70d8"
    sha256 cellar: :any,                 arm64_linux:       "3b449e199906a23acad024953df1c690a00baf95550001d7ab6668c4cc899d7e"
    sha256 cellar: :any,                 x86_64_linux:      "52c59b73263c8b57178043d2c14864e3e048b8f4374f410108fc931d42e8c5b8"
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
