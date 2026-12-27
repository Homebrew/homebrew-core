class Comtrya < Formula
  desc "Configuration and dotfile management tool"
  homepage "https://comtrya.dev"
  url "https://github.com/comtrya/comtrya/archive/refs/tags/v0.13.0.tar.gz"
  sha256 "b2a7cc1b599a63bd9d47c518290019ed9529dc571763910a27e3bd1f73e80c79"
  license "MIT"
  head "https://github.com/comtrya/comtrya.git", branch: "main"

  bottle do
    manifest_sha256 "bbd5dbc0940935f8c60e1a2298a688a37ae974f604f0cffb7890d8b94a08d99b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "fd08f9222d0a8fd919714f54e5ccf276a20b0342f232295a375b33465f20d0a5"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8d6052ac563e11dd569911a2385bb26e033605d01997bb2a6a7b55594161fdbb"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "f7fc0876dfdf44c3a1bcb1e0ad888084ee631deaab48aa447029176a30d1986d"
    sha256 cellar: :any,                 arm64_linux:       "172ba2fe932212fc491ccda59082e681aa0f7b516021d72a1daa59f56eae5913"
    sha256 cellar: :any,                 x86_64_linux:      "8befb0c73b597239673fd54cc985556f1eabfb7acbe8b81a90ab524e5f54ee43"
  end

  depends_on "rust" => :build

  resource "testmanifest", :test do
    url "https://raw.githubusercontent.com/comtrya/comtrya/refs/heads/main/examples/onlyvariants/main.yaml"
    sha256 "0715e12cbbb95c8d6c36bb02ae4b49f9fa479e2f28356b8c1f3b5adfb000b93f"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "app")

    generate_completions_from_executable(bin/"comtrya", "gen-completions")
  end

  test do
    assert_match "comtrya #{version}", shell_output("#{bin}/comtrya --version")

    resource("testmanifest").stage do
      system bin/"comtrya", "-d", "main.yaml", "apply"
    end
  end
end
