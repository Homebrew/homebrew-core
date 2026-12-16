class Rtk < Formula
  desc "CLI proxy to minimize LLM token consumption"
  homepage "https://www.rtk-ai.app/"
  url "https://github.com/rtk-ai/rtk/archive/refs/tags/v1.4.0.tar.gz"
  sha256 "e0cebcabff4696de03e3cb2426d6d44ba23c045358cbdb0a4ef42005638c4966"
  license "Apache-2.0"
  compatibility_version 1
  head "https://github.com/rtk-ai/rtk.git", branch: "develop"

  bottle do
    manifest_sha256 "1cceef184357876b52febd84695037301b54092d7e289c74c7139316727bfc9e"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7913472ef6d3618b7cdf1740e3f025a315894905c90e2241cc01d40d2d130c95"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "e01b252442ccaac0336b55856e90329d2a57609590ab90bda3b019ac3b51b973"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "37cbec0940f4f8e747a90cecdd3b334a1a0c4568202fe83dedcb1e3e53f9f5e8"
    sha256 cellar: :any,                 arm64_linux:       "5478d40101cfa270ff01b19c6708e3731aa43bcd05414551f57cdcec8a5ce529"
    sha256 cellar: :any,                 x86_64_linux:      "8c9eb31b134332ad1351a4cbf402bb4048a0a71ef28cb7db2b7a7a04b97b9f3d"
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
    assert_match version.to_s, shell_output("#{bin}/rtk --version")

    (testpath/"homebrew.txt").write "hello from homebrew\n"
    output = shell_output("#{bin}/rtk ls #{testpath}")
    assert_match "homebrew.txt", output
  end
end
