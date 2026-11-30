class Selene < Formula
  desc "Blazing-fast modern Lua linter"
  homepage "https://kampfkarren.github.io/selene"
  url "https://github.com/Kampfkarren/selene/archive/refs/tags/0.33.0.tar.gz"
  sha256 "918ec607f0c11023139f67b4d96185233cfc23430841697db9f54c76ad8c9355"
  license "MPL-2.0"
  head "https://github.com/Kampfkarren/selene.git", branch: "main"

  bottle do
    manifest_sha256 "f617154bc2fa609351347f596819d270ffe892a78e1a6e5ebdfd9dd2d138069b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "69b3dd13650ec07466387370616409240df847f673545b5abf5754dbc3e05a84"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "860e5759a047458ff9c855be9a843531969f7724c5a5864994777d99e2a0391c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "e2d9d356e96d61444c6356bbdb1dc29b4bfbb41fedcf3243ccbaa7c2ce2b1f71"
    sha256 cellar: :any,                 arm64_linux:       "c1460c7a7db61352d1ca1bc21e5538361d46c0ca7d861b8f3180ca46ecd230c3"
    sha256 cellar: :any,                 x86_64_linux:      "73ec4e5726a798556d03b42d7f9b72a3858887ca56cfbfbe17f822e151b4048f"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "selene")
  end

  test do
    (testpath/"selene.toml").write("std = \"lua52\"")
    (testpath/"test.lua").write("print(1 / 0)")
    assert_match "warning[divide_by_zero]", shell_output("#{bin}/selene #{testpath}/test.lua", 1)
  end
end
