class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.15.7.tar.gz"
  sha256 "f71cc3c2691fe8dd976ce8e7ccce07483bf7e294276c605d0124817a56a2045b"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "bf824df8d75282e24ce31dc8227194e4d8797394f688f11cdca155d5b849a3a2"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "930aef2053561911a5d053b8ace2808f636b1532f3e79eca946919e2066b5bc9"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "930aef2053561911a5d053b8ace2808f636b1532f3e79eca946919e2066b5bc9"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "930aef2053561911a5d053b8ace2808f636b1532f3e79eca946919e2066b5bc9"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "dfc143597d3fee57b2ee7a8344721d4fadbfd2f57bb5eda3fd4cc5e8239c5698"
    sha256 cellar: :any,                 x86_64_linux:      "4d09f0f2132c2dcce4b97b28ae06a9aa436dc3fac84efd441cdbb947753f9a1e"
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
