class Ekphos < Formula
  desc "Terminal-based markdown research tool inspired by Obsidian"
  homepage "https://ekphos.nostacks.xyz/"
  url "https://github.com/nostacks/ekphos/archive/refs/tags/v0.60.40.tar.gz"
  sha256 "e968d1aadb2acc372503611a4870a145713771fa0a902f4b442c1695aa080621"
  license "MIT"
  head "https://github.com/nostacks/ekphos.git", branch: "main"

  bottle do
    manifest_sha256 "173ecef3def63337bbde8639c02a28dd1eb2a691fbab196bf641a2bc5db81a94"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "5dc7f37a599f099e7dc2d26db12ade37cc31ea57cb9d9b9e65deff1b3368fca4"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "95fc82cdb067178dcecef3b68052554beb5eefe8e9d42ba0ae65ecbb0ea2e501"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "63f2d0c6b2ba456d7d56ac387c071bd862d8651e4f9705c2fd6d5f25a4636899"
    sha256 cellar: :any,                 arm64_linux:       "85569c92a424e5de24030010089dcb40def9b3650c6cc321dc2533ee92527712"
    sha256 cellar: :any,                 x86_64_linux:      "ae961e54e74f2905e332a977d45bcd40f2a5aafe0fb8a59d0a67c44347690778"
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
