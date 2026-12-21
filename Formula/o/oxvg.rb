class Oxvg < Formula
  desc "Fastest SVG toolchain for optimisation, minification, linting, and actions"
  homepage "https://github.com/noahbald/oxvg"
  url "https://github.com/noahbald/oxvg/archive/refs/tags/v0.0.11.tar.gz"
  sha256 "7f4c1c65fc7e4db82b66cc9960afc7df0b3e0a1eb26bfc6870683756462bfbda"
  license "MIT"

  bottle do
    manifest_sha256 "ad02545f1f8875eda1440df3657ae156d5dbbf9e74bc4397c4e2c9a44b1d872b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "9ea417ad0d8bba290a314d08761b6cfd93fd8887a234eb5bb43ba7517ca0e825"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "58fa854638cec0d1cbc8e31de0610fd2047154c3b0adc6fb4433798342f760d6"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "04b19d8a499b6f3b6c93fa022c3c1883ccf6816cb6392884e50cfe5b4643acb2"
    sha256 cellar: :any,                 arm64_linux:       "b2fbbb05c3d08eaa93114f7ea319382ef17cf4902bcfb462fccad7c38f20c92d"
    sha256 cellar: :any,                 x86_64_linux:      "68cd4e15a70e0acad6cb0dfba0533da4568a282fac0fcf552922d4367dd711d9"
  end

  depends_on "rust" => :build

  deny_network_access!

  def fetch
    system "cargo", "fetch", *std_cargo_fetch_args
  end

  def install
    system "cargo", "install", *std_cargo_args(path: "crates/oxvg")
  end

  test do
    input = '<svg><path d="m0 0l0 1"/></svg>'
    assert_equal '<svg><path d="M0 0v1"/></svg>', pipe_output("#{bin}/oxvg optimise", input, 0)
  end
end
