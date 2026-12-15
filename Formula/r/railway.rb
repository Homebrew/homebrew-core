class Railway < Formula
  desc "Develop and deploy code with zero configuration"
  homepage "https://railway.com/"
  url "https://github.com/railwayapp/cli/archive/refs/tags/v5.89.2.tar.gz"
  sha256 "6de75212a07ae7a0f5c0f17f7164dca7534028b0296c83f266198ad036b447a2"
  license "MIT"
  head "https://github.com/railwayapp/cli.git", branch: "master"

  bottle do
    manifest_sha256 "72793197c3fa212eef9d43e392c0b96e493e192b6736dee4ca467eeee16438f9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7776b3402978262b19ac35ccc92232d1629d0efd6bfdbb2bbdafd6b5a9682f44"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "0a5c569c50c550bdca81be479a373a21ce4a20f0eea124c72bae72913b803a15"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "fb20f87053010fa58115304dabc934dc41634b8d3e70480a48326017ab74e1f5"
    sha256 cellar: :any,                 arm64_linux:       "8d9265fa6d70ab20420b07735a2448990213e1b870f27a2d164724d744473ef2"
    sha256 cellar: :any,                 x86_64_linux:      "933248ce27b78feaa20705e24fc4e574e735a75b516183771dee0b0c9ce4b8c6"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"railway", "completion")
  end

  test do
    output = shell_output("#{bin}/railway init 2>&1", 1).chomp
    assert_match "Unauthorized. Please login with `railway login`", output

    assert_equal "railway #{version}", shell_output("#{bin}/railway --version").strip
  end
end
