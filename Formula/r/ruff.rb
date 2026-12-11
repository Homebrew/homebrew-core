class Ruff < Formula
  desc "Extremely fast Python linter, written in Rust"
  homepage "https://docs.astral.sh/ruff/"
  url "https://github.com/astral-sh/ruff/archive/refs/tags/0.17.7.tar.gz"
  sha256 "ae77a6d547743f00b3ce034dac81b6ba0cbf5382abd77e99d2f9e326936f30d0"
  license "MIT"
  compatibility_version 1
  head "https://github.com/astral-sh/ruff.git", branch: "main"

  bottle do
    manifest_sha256 "a362748954a4584d4e9b542c8e209aa338e717bf677f83aef6f32ebe30e7ad83"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "edb0dbf6b48d41b95084de032ff6eb70c6e32e3628562e2787285d3e4953154c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "a6e6b371ecc7de932b0ee7ed72d92b05d95295179f16d32cdaba3d4f092d608c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "0ebee88533b4d53df7d887bd8b586084c4fcb781d0e21e696b664779e66d85a6"
    sha256 cellar: :any,                 arm64_linux:       "2b961cf3b0d2a37b094d54ca463999abe088d38c8feef6622fd50f8dca2a7f27"
    sha256 cellar: :any,                 x86_64_linux:      "93987b3e74b73c0980ca837ff22a622f91300813b7d5bdd661d56dd4c262dc9d"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", "--no-default-features", *std_cargo_args(path: "crates/ruff")
    generate_completions_from_executable(bin/"ruff", "generate-shell-completion")
  end

  test do
    (testpath/"test.py").write <<~PYTHON
      import os
    PYTHON

    assert_match "`os` imported but unused", shell_output("#{bin}/ruff check #{testpath}/test.py", 1)
  end
end
