class Dtop < Formula
  desc "Terminal dashboard for Docker monitoring across multiple hosts"
  homepage "https://dtop.dev/"
  url "https://github.com/amir20/dtop/archive/refs/tags/v0.12.0.tar.gz"
  sha256 "4ca286fb6e1362ea2964876fc43c9f8a850ad47228a4b4926cc5a37278a8a3ce"
  license "MIT"
  head "https://github.com/amir20/dtop.git", branch: "main"

  bottle do
    manifest_sha256 "11cec04fbe53b5c52cdd7b6ff8393461e2d2f7d5785ea310abd24aaebd81ca62"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0ec0f6d8f8c7e4acbf1885d61a50f496c289d4fe32b9144b44a3358886ded903"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "197fd2f100e3ab6feded1db1637e5348518ddd609773d27bf5154c7f61336801"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f11eb519d0583980a1a61d8b87688a7ed6cc403085db805419d4f6f44867e754"
    sha256 cellar: :any,                 arm64_linux:       "2c852a7a4dcfd455c82651f1bfdaeb9b3b907a61a5a6dec3cc1306469aa8f5e3"
    sha256 cellar: :any,                 x86_64_linux:      "3564ba2ef079a95216e7807b04e0927394cd10e80663e744f19ab185d8121f18"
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
    ENV["DOCKER_HOST"] = "unix://#{testpath}/invalid.sock"

    assert_match version.to_s, shell_output("#{bin}/dtop --version")

    output = shell_output("#{bin}/dtop 2>&1", 1)
    assert_match "Socket not found: #{testpath}/invalid.sock", output
  end
end
