class Starship < Formula
  desc "Cross-shell prompt for astronauts"
  homepage "https://starship.rs/"
  url "https://github.com/starship/starship/archive/refs/tags/v1.28.2.tar.gz"
  sha256 "80cdadb9e462d1abe7b588fd9112cce54f5f0b0977251fabfcae71e9adf87e30"
  license "ISC"
  head "https://github.com/starship/starship.git", branch: "main"

  bottle do
    manifest_sha256 "25125c694784a22f5ee1d339d3684d349b11d2cc14f8eac773b392fcda98ec02"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "311a77d58880a4a067eb7f78c0d588c6301af172fd16faff6ab245728e58dcd8"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "cda906bab27049d0b292b7baf3af1dbeb4ce5777a4b3640aa5193ea6ab4844cd"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "dec1cbff45f7f596b451798626d743c7d43279e763ebc68ad65bc8bce9ceca74"
    sha256 cellar: :any,                 arm64_linux:       "e6962e13eb9f40034fddb8493160fc4a8bd0269c1d7da01caf306fcb8289cb61"
    sha256 cellar: :any,                 x86_64_linux:      "6fa2a32249a2cdc4bae847f48ed5d6ae22d62e9c579b0acb3642ff8e2b144e8c"
  end

  depends_on "cmake" => :build
  depends_on "pkgconf" => :build
  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args

    generate_completions_from_executable(bin/"starship", "completions")
  end

  test do
    ENV["STARSHIP_CONFIG"] = ""
    assert_equal "[1;32m❯[0m ", shell_output("#{bin}/starship module character")
  end
end
