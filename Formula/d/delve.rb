class Delve < Formula
  desc "Debugger for the Go programming language"
  homepage "https://github.com/go-delve/delve"
  url "https://github.com/go-delve/delve/archive/refs/tags/v1.28.0.tar.gz"
  sha256 "44cb6f1a7a4163b1f7782eeaa8ad98747c8d3067cd4ee97fb6128ee1c227dcda"
  license "MIT"
  head "https://github.com/go-delve/delve.git", branch: "master"

  bottle do
    manifest_sha256 "b9b595b0c5455d414d6f4a8547afb569c89c9aafcb4a0abbb5d41e398d09c187"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "979dab83ba77f0d09faf4ed93a8ffaf36c99a7ac347df31acae73a012403f586"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "979dab83ba77f0d09faf4ed93a8ffaf36c99a7ac347df31acae73a012403f586"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "979dab83ba77f0d09faf4ed93a8ffaf36c99a7ac347df31acae73a012403f586"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "b343f8989e05094c030efddbebe46aedeecf278d351f1bd89804eecb930ab4eb"
    sha256 cellar: :any,                 x86_64_linux:      "8fba395f3f5571af08cd8c787b6960bde7e56c187bfdc2c31628b034e1766610"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args(output: bin/"dlv"), "./cmd/dlv"

    generate_completions_from_executable(bin/"dlv", shell_parameter_format: :cobra)
  end

  test do
    assert_match(/^Version: #{version}$/, shell_output("#{bin}/dlv version"))
  end
end
