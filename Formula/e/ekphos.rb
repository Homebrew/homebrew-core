class Ekphos < Formula
  desc "Terminal-based markdown research tool inspired by Obsidian"
  homepage "https://ekphos.nostacks.xyz/"
  url "https://github.com/nostacks/ekphos/archive/refs/tags/v0.70.20.tar.gz"
  sha256 "53b24168f810e0d5c0b3ac835961e45c22593e89c04e16e3200b87114c68b07c"
  license "MIT"
  head "https://github.com/nostacks/ekphos.git", branch: "main"

  bottle do
    manifest_sha256 "a1cbf7f1c3f4c238a3d69527ccad696506b95708d0f9f8fd982b38a9bcd0e684"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "295684f1ca6ee1ce7222019a404139de3582caa3ddb209348ba3e850d632ce0e"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "114edb9847f073e1ca8512c82d4acd66e143ff67d410437e285a63304ea75874"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "6249e8c24033fa1c3cf3f0f32c30c30d732890568f215d54665a76f0757b5a7a"
    sha256 cellar: :any,                 arm64_linux:       "a75af05aeba574e79364f678b2e41d37edd1ef31efab718b6a3f4a13b3a9bff9"
    sha256 cellar: :any,                 x86_64_linux:      "b6cce92d56e8857bc359e58aa9bd2ae07003b21756e37dfa5e6b76ad0b008789"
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
