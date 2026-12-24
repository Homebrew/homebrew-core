class Nickel < Formula
  desc "Better configuration for less"
  homepage "https://nickel-lang.org/"
  url "https://github.com/nickel-lang/nickel/archive/refs/tags/1.19.0.tar.gz"
  sha256 "0217961804fe514c1fd2fb4bb4811a4ea750a571184271dfe682258961eaa02f"
  license "MIT"
  head "https://github.com/nickel-lang/nickel.git", branch: "master"

  livecheck do
    url :stable
    regex(/^v?((?!9\.9\.9)\d+(?:\.\d+)+)$/i)
  end

  bottle do
    manifest_sha256 "e3c7551891c884490fd3fa8f0f44866b750d4dff627ef1fea0dd604d7d68d2b3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "e2df9c10b41f3b3764894dcfc0292a00a9661bc59bb160dbcc2a2c97cadb57cc"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "413d8450001829d5349b170c654b79847ef32cc3150f5c057fb7dc5fedca3503"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "cefded1ceba6df6d14ca4e4a4751bfb2057c70ba2c0b79eb4d5374e167ac6cc0"
    sha256 cellar: :any,                 arm64_linux:       "e2157ecab3b07a4e5caef1296e4af919356ce0d3091cc12c2f679ffaa918e9ac"
    sha256 cellar: :any,                 x86_64_linux:      "7ec38320126b1a4d913e706a077a16b1e6ebefef390aa289ea7889dc9c101c2c"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    ENV["NICKEL_NIX_BUILD_REV"] = tap.user.to_s

    system "cargo", "install", *std_cargo_args(path: "cli")

    generate_completions_from_executable(bin/"nickel", "gen-completions")
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/nickel --version")

    (testpath/"program.ncl").write <<~NICKEL
      let s = "world" in "Hello, " ++ s
    NICKEL

    output = shell_output("#{bin}/nickel eval program.ncl")
    assert_match "Hello, world", output
  end
end
