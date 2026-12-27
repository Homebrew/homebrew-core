class Opa < Formula
  desc "Open source, general-purpose policy engine"
  homepage "https://www.openpolicyagent.org"
  url "https://github.com/open-policy-agent/opa/archive/refs/tags/v1.23.3.tar.gz"
  sha256 "7bb693a6243252a5ebc02fa3e1e96defc4a53a4f2e2d17fdeec4241b5a21d0e8"
  license "Apache-2.0"
  head "https://github.com/open-policy-agent/opa.git", branch: "main"

  bottle do
    manifest_sha256 "e9e9bbda492c56f2e4455ff548d85a797485732390ad4ba4ec03dd66bafe6fe1"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "0700f1e5da3f6a0fb4589c3cf9207da889f3b8fdc3b7bd93d0c1a2f26c74562a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "83a26d9611f542b1bb269741af6dc5750b044e1e5d4037ce7227c1e90e25cd7d"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8262bf83ad0f47437b55f277bbbe11e05fdaf48e44b5ece8da09170f171dae18"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "2594cada5b75c0061f52f745b079b4add015d2deb46a8255408d9d656314c0fb"
    sha256 cellar: :any,                 x86_64_linux:      "3ef012a6aebe02a11910018ea294174fdd805309517e9055fa8f717c9cc6dc38"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = %W[-X github.com/open-policy-agent/opa/version.Version=#{version}]
    system "go", "build", *std_go_args(ldflags:)
    system "./build/gen-man.sh", "man1"
    man.install "man1"

    generate_completions_from_executable(bin/"opa", shell_parameter_format: :cobra)
  end

  test do
    output = shell_output("#{bin}/opa eval -f pretty '[x, 2] = [1, y]' 2>&1")
    assert_equal "┌───┬───┐\n│ x │ y │\n├───┼───┤\n│ 1 │ 2 │\n└───┴───┘\n", output
    assert_match "Version: #{version}", shell_output("#{bin}/opa version 2>&1")
  end
end
