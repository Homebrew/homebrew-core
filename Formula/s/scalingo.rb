class Scalingo < Formula
  desc "CLI for working with Scalingo's PaaS"
  homepage "https://doc.scalingo.com/cli"
  url "https://github.com/Scalingo/cli/archive/refs/tags/1.55.0.tar.gz"
  sha256 "a3bf54e2ed9aa3e8e30078bcd669395ce08a5c271cdef75f95801c809e936efb"
  license "BSD-4-Clause"

  bottle do
    manifest_sha256 "b75c0aa6c7b59e3de23be15bca2391cb94e392fbc369e314105d73565fd9837d"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "133054d1cdea2147d04f8b8243df3e1cbe2c7c229248cd6b42cc7b065519c81c"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "133054d1cdea2147d04f8b8243df3e1cbe2c7c229248cd6b42cc7b065519c81c"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "133054d1cdea2147d04f8b8243df3e1cbe2c7c229248cd6b42cc7b065519c81c"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "a1393d0f4c6e804fe9fee01e2ac1ba012d191bf95dbee1ab36a0eb7eed1d8856"
    sha256 cellar: :any,                 x86_64_linux:      "aec03f96c95b63f782978bc29dc8b03b5d3f3686ce455a699f48d3d6ae5f0cce"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    system "go", "build", *std_go_args, "scalingo/main.go"

    bash_completion.install "cmd/autocomplete/scripts/scalingo_complete.bash" => "scalingo"
    zsh_completion.install "cmd/autocomplete/scripts/scalingo_complete.zsh" => "_scalingo"
  end

  test do
    expected = <<~END
      ┌───────────────────┬───────┐
      │ CONFIGURATION KEY │ VALUE │
      ├───────────────────┼───────┤
      │ region            │       │
      └───────────────────┴───────┘
    END
    assert_equal expected, shell_output("#{bin}/scalingo config")
  end
end
