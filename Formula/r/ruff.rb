class Ruff < Formula
  desc "Extremely fast Python linter, written in Rust"
  homepage "https://docs.astral.sh/ruff/"
  url "https://github.com/astral-sh/ruff/archive/refs/tags/0.17.8.tar.gz"
  sha256 "53c5da87b7e8741be2d75889d4ad9481518e2877194fec9454d6f50446fe6965"
  license "MIT"
  compatibility_version 1
  head "https://github.com/astral-sh/ruff.git", branch: "main"

  bottle do
    manifest_sha256 "dbe28a9a450c5e5fa73af6428e9da051f00601b1bed37dd2f295eba911a52ad3"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "6b1577d837183d0beadb9f0033c9f88721bd112d081930df28a381f6e1d7b825"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "95930ddd82b6019c8e1e0648110e665d5807f41399c83f037765f8cd9cd2b1ed"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "c0b2a36de4336a873c683e6097ea9cb2dee3fa08cdd2f76be84c7af1b55852c5"
    sha256 cellar: :any,                 arm64_linux:       "e3a33749593dae12cc05cd36a401694914b3c734b561a7ccc884adbdc38ef35d"
    sha256 cellar: :any,                 x86_64_linux:      "f19d6cfeae6a19d50b9ab0bf638500b09522fa5fcd7078191b152ed94d5120de"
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
