class Maki < Formula
  desc "Efficient AI coding agent extendable by neovim-like Lua plugins"
  homepage "https://maki.sh"
  url "https://github.com/tontinton/maki/archive/refs/tags/v0.8.1.tar.gz"
  sha256 "69e8c3f64f5a0fa2d0633bec46d1519514d143f270048fe895595a20d65f8514"
  license "MIT"
  head "https://github.com/tontinton/maki.git", branch: "main"

  bottle do
    manifest_sha256 "43529637a9b6cd3eddebffeaa3b8f834b86879920798e2454f5a4b3673e456a9"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "7c22c692f05b2ef7ddbff5ca38bcd1e8f49681f45049b809588caca5f09e0dc3"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4d654b9e8c7f54e719b33d5fcc6c9fcf4d48c574610bbaf174d599acb725af83"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "a2d0433a8c305ac18c1deff82d0a468346c363e5b292a40f18ab9cbf7febf270"
    sha256 cellar: :any,                 arm64_linux:       "1100a8585df5282c17be647341e875a0daadc0b675cc3e502def269bc0a5d46f"
    sha256 cellar: :any,                 x86_64_linux:      "3e248fcf9e8d7edd75ff73192663f6160c9c065eec25def7518dd6427d41f33d"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  on_linux do
    depends_on "zlib-ng-compat"
  end

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/maki --version")

    (testpath/"test.rs").write <<~RUST
      fn greet(name: &str) -> String {
          format!("hi {name}")
      }
    RUST
    assert_match "greet(name: &str) -> String [1-3]", shell_output("#{bin}/maki index test.rs")
  end
end
