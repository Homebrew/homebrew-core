class Gleam < Formula
  desc "Statically typed language for the Erlang VM"
  homepage "https://gleam.run"
  url "https://github.com/gleam-lang/gleam/archive/refs/tags/v1.20.0.tar.gz"
  sha256 "cf0478f158bf724638497f04bc1fe533793f67b7c799d9f39f683263b4b91a39"
  license "Apache-2.0"
  head "https://github.com/gleam-lang/gleam.git", branch: "main"

  livecheck do
    url :stable
    strategy :github_latest
  end

  bottle do
    manifest_sha256 "3717884d4bac9f71b6c9648627b9c0ad313aa97f510a2263f600017643750522"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "96d81297644490ee3ee4c376737fe6e2d66bde639c61c602db939f1d4b6f55fe"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "4ae9ab98aec540508638c9a4bbe93d954114e4208633a0a2d3ea2d0c1feb8b0c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "4da3ea96cdac8af702b53c9a22a21875e684e735b4941e590a9cea4865c8020e"
    sha256 cellar: :any,                 arm64_linux:       "5dae1b39a7b9e5a845e7bf6b15f76411e81c7632434238726ffd406376308682"
    sha256 cellar: :any,                 x86_64_linux:      "366e69c522ff40747f6c142550c004d2645d40339d3493e5eec0a4487879ffe7"
  end

  depends_on "pkgconf" => :build
  depends_on "rust" => :build
  depends_on "erlang"
  depends_on "rebar3"

  allow_network_access! :test

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "gleam-bin")
  end

  test do
    system bin/"gleam", "new", "test_project"
    Dir.chdir "test_project"
    system bin/"gleam", "test"
  end
end
