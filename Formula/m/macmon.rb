class Macmon < Formula
  desc "Sudoless performance monitoring for Apple Silicon processors"
  homepage "https://github.com/vladkens/macmon"
  url "https://github.com/vladkens/macmon/archive/refs/tags/v0.12.2.tar.gz"
  sha256 "e9b5ee57d1b461b65f7affe91883144a8108cfa79dd143c6c5bdb40f8f6dc09b"
  license "MIT"
  head "https://github.com/vladkens/macmon.git", branch: "main"

  bottle do
    manifest_sha256 "46bc6277ff7097419d387e463a9dbceb75844d137b044dd8534e37ff5cf7be5f"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "f17a6afe1d311465fe2ac7c71169db5dbe48601ed07e7af1d4c565625b85ba43"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4d039eeb280b855d9a031c674ca65edd24421ae01c549e839970d9911f88917a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "eec64b6322d6f1e9313676d83452b45e29e8d8f0ff7f816cf0ca79cc7e0faf1a"
  end

  depends_on "rust" => :build
  depends_on arch: :arm64
  depends_on :macos

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/macmon --version")
    assert_match "hw.nperflevels", shell_output("#{bin}/macmon debug 2>&1")
  end
end
