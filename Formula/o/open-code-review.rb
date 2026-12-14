class OpenCodeReview < Formula
  desc "AI-powered code review tool with deterministic pipelines and an LLM agent"
  homepage "https://open-codereview.ai"
  url "https://github.com/alibaba/open-code-review/archive/refs/tags/v1.14.13.tar.gz"
  sha256 "b21c7580e79449ad74d7f328464802eaf469abc5f839751c647436b2de9d0cf1"
  license "Apache-2.0"
  head "https://github.com/alibaba/open-code-review.git", branch: "main"

  bottle do
    manifest_sha256 "d6dce1d915b635cce3b17bc4b44397072b3c3cf84b9a0bf24e7a8e1f349fce51"
    sha256 cellar: :any_skip_relocation, arm64_golden_gate: "40569f9941f63da33ab0c83455b9aae4f220074896cca7d7d9dcb57966cc809a"
    sha256 cellar: :any_skip_relocation, arm64_tahoe:       "40569f9941f63da33ab0c83455b9aae4f220074896cca7d7d9dcb57966cc809a"
    sha256 cellar: :any_skip_relocation, arm64_sequoia:     "40569f9941f63da33ab0c83455b9aae4f220074896cca7d7d9dcb57966cc809a"
    sha256 cellar: :any_skip_relocation, arm64_linux:       "844f6888e907a1abe47a4b4ddf2ec3320a5aeaf93ba4f6b61ba0104305da1f92"
    sha256 cellar: :any,                 x86_64_linux:      "a0acb22bb3cb919bef06cf3b195d086becfc9793236762d252358412825d9a6d"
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
