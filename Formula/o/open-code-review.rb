class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.15.5.tar.gz"
  sha256 "0e3506ee92322e01250fc66046b221879da3b30f84aa0b5182a6ffd39662df32"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "2d86252176411e646f3af25e76374d37e8cf9054674da408bc865ca65bc1125b"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "8d67a5238cc12f3512b8e6448b6863b3dcb6aad7f165da59e27e3bc70766cf31"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "8d67a5238cc12f3512b8e6448b6863b3dcb6aad7f165da59e27e3bc70766cf31"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "8d67a5238cc12f3512b8e6448b6863b3dcb6aad7f165da59e27e3bc70766cf31"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "78d61bb75a127cf2c2ce7d421e019463ba6de6daf157c838a508fab8fda45beb"
    sha256 cellar: :any,                 x86_64_linux:      "6281c832a919cf2bf706596d6bac511b8aee51f9ebc99900a94bba05be76da2b"
  end

  depends_on "go" => :build

  deny_network_access!

  def fetch
    system "go", "mod", "download"
  end

  def install
    ldflags = "-X main.Version=#{version}"
    system "go", "build", *std_go_args(ldflags:, output: bin/"ocr"), "./cmd/opencodereview"
    generate_completions_from_executable(bin/"ocr", shell_parameter_format: :cobra)
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/ocr --version")

    # "rules check" resolves which built-in review rule applies to a file.
    # It runs fully offline but expects to sit inside a git repo.
    system "git", "init", testpath
    (testpath/"main.go").write "package main\n"
    output = shell_output("#{bin}/ocr rules check main.go")
    assert_match "File: main.go", output
    assert_match "Pattern: **/*.go", output
    assert_match "Source: System built-in", output
  end
end
